type JsonMap = Record<string, any>;

let dbState: JsonMap = {};
const firestoreFriendDocs = new Set<string>();
const firestoreBlockedDocs = new Set<string>();
let pushCounter = 0;

const mockSendEachForMulticast = jest.fn();
const mockGetUser = jest.fn();

function pathSegments(path: string): string[] {
  return path.split("/").filter(Boolean);
}

function getAtPath(path: string): any {
  let current: any = dbState;
  for (const segment of pathSegments(path)) {
    if (current == null || typeof current !== "object") {
      return undefined;
    }
    current = current[segment];
  }
  return current;
}

function setAtPath(path: string, value: any): void {
  const segments = pathSegments(path);
  if (segments.length === 0) {
    dbState = value ?? {};
    return;
  }

  let current: any = dbState;
  for (let i = 0; i < segments.length - 1; i += 1) {
    const segment = segments[i];
    if (current[segment] == null || typeof current[segment] !== "object") {
      current[segment] = {};
    }
    current = current[segment];
  }
  current[segments[segments.length - 1]] = value;
}

function removeAtPath(path: string): void {
  const segments = pathSegments(path);
  if (segments.length === 0) {
    dbState = {};
    return;
  }

  let current: any = dbState;
  for (let i = 0; i < segments.length - 1; i += 1) {
    const segment = segments[i];
    if (current[segment] == null || typeof current[segment] !== "object") {
      return;
    }
    current = current[segment];
  }
  delete current[segments[segments.length - 1]];
}

function childValue(value: any, childPath: string): any {
  let current = value;
  for (const segment of pathSegments(childPath)) {
    if (current == null || typeof current !== "object") {
      return undefined;
    }
    current = current[segment];
  }
  return current;
}

function makeSnapshot(value: any): any {
  return {
    exists: () => value !== undefined && value !== null,
    val: () => value,
    get value() {
      return value;
    },
    child: (childPath: string) => makeSnapshot(childValue(value, childPath)),
  };
}

class MockRef {
  constructor(readonly path: string) {}

  get key(): string | null {
    const segments = pathSegments(this.path);
    return segments.length === 0 ? null : segments[segments.length - 1];
  }

  child(segment: string): MockRef {
    return new MockRef(this.path ? `${this.path}/${segment}` : segment);
  }

  async get(): Promise<any> {
    return makeSnapshot(getAtPath(this.path));
  }

  async once(_event: string): Promise<any> {
    return this.get();
  }

  async set(value: any): Promise<void> {
    setAtPath(this.path, value);
  }

  async update(value: JsonMap): Promise<void> {
    const current = getAtPath(this.path);
    setAtPath(this.path, {
      ...(current && typeof current === "object" ? current : {}),
      ...value,
    });
  }

  async remove(): Promise<void> {
    removeAtPath(this.path);
  }

  push(): MockRef {
    pushCounter += 1;
    return this.child(`push_${pushCounter}`);
  }

  async transaction(
    updateFn: (
      current:
        | {
            windowStart?: number;
            count?: number;
            lastSentAt?: number;
          }
        | null
    ) => unknown
  ): Promise<{ committed: boolean; snapshot: any }> {
    const current = getAtPath(this.path);
    const next = updateFn(
      current && typeof current === "object" ? current : current ?? null
    );

    if (next === undefined) {
      return {
        committed: false,
        snapshot: makeSnapshot(current),
      };
    }

    setAtPath(this.path, next);
    return {
      committed: true,
      snapshot: makeSnapshot(next),
    };
  }

  onDisconnect(): { remove: () => Promise<void>; update: () => Promise<void> } {
    return {
      remove: async () => undefined,
      update: async () => undefined,
    };
  }
}

function addFriendEdge(userId: string, friendUid: string): void {
  firestoreFriendDocs.add(`${userId}:${friendUid}`);
}

function addBlockedEdge(userId: string, blockedUid: string): void {
  firestoreBlockedDocs.add(`${userId}:${blockedUid}`);
}

function addDevice(
  uid: string,
  deviceId: string,
  options: {
    token?: string;
    localNetworkPrefix?: string;
  } = {}
): void {
  setAtPath(`users/${uid}/devices/${deviceId}`, {
    private: {
      ...(options.token ? { fcmToken: options.token } : {}),
      ...(options.localNetworkPrefix
        ? { localNetworkPrefix: options.localNetworkPrefix }
        : {}),
    },
  });
}

function addDiscoveryWindow(
  hashNetworkHint: (value: string) => string,
  options: {
    uid: string;
    deviceId: string;
    displayName: string;
    localNetworkPrefix: string;
    expiresAt: number;
  }
): string {
  const networkHintHash = hashNetworkHint(options.localNetworkPrefix);
  setAtPath(
    `discovery/${networkHintHash}/${options.uid}/${options.deviceId}`,
    {
      uid: options.uid,
      deviceId: options.deviceId,
      displayName: options.displayName,
      expiresAt: options.expiresAt,
      networkHintHash,
    }
  );
  return networkHintHash;
}

jest.mock("firebase-admin", () => ({
  initializeApp: jest.fn(),
  messaging: jest.fn(() => ({
    sendEachForMulticast: mockSendEachForMulticast,
  })),
  auth: jest.fn(() => ({
    getUser: mockGetUser,
  })),
  database: Object.assign(
    jest.fn(() => ({
      ref: (path: string) => new MockRef(path),
    })),
    {
      ServerValue: {
        TIMESTAMP: { ".sv": "timestamp" },
      },
    }
  ),
  firestore: jest.fn(() => ({
    collection: (name: string) => {
      if (name !== "users") {
        throw new Error(`Unexpected collection ${name}`);
      }

      return {
        doc: (uid: string) => ({
          collection: (subcollection: string) => {
            if (subcollection === "friends") {
              return {
                doc: (friendUid: string) => ({
                  get: async () => ({
                    exists: firestoreFriendDocs.has(`${uid}:${friendUid}`),
                  }),
                }),
              };
            }

            if (subcollection === "blockedUsers") {
              return {
                doc: (blockedUid: string) => ({
                  get: async () => ({
                    exists: firestoreBlockedDocs.has(`${uid}:${blockedUid}`),
                  }),
                }),
              };
            }

            throw new Error(`Unexpected subcollection ${subcollection}`);
          },
        }),
      };
    },
  })),
}));

jest.mock("firebase-functions/v1", () => ({
  https: {
    onCall: (handler: any) => ({ handler }),
    HttpsError: class HttpsError extends Error {
      constructor(public code: string, message: string) {
        super(message);
        this.name = "HttpsError";
      }
    },
  },
  logger: {
    info: jest.fn(),
    warn: jest.fn(),
    error: jest.fn(),
  },
}));

const indexModule = require("./index");
const { hashNetworkHint } = require("./transfer_access");
const CreateTransferSession = indexModule.CreateTransferSession.handler;
const CreateTransferRequest = indexModule.CreateTransferRequest.handler;
const SocialNudge = indexModule.SocialNudge.handler;

describe("transfer authorization contract", () => {
  beforeEach(() => {
    dbState = {};
    firestoreFriendDocs.clear();
    firestoreBlockedDocs.clear();
    pushCounter = 0;
    jest.clearAllMocks();

    mockGetUser.mockResolvedValue({
      uid: "sender-uid",
      displayName: "Test Sender",
      email: "sender@example.com",
    });
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
  });

  test("CreateTransferSession returns self authorization for same-account targeted device", async () => {
    addDevice("alice", "desktop");

    const result = await CreateTransferSession(
      {
        recipientUid: "alice",
        recipientDeviceId: "desktop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      }
    );

    expect(result.authorizationMode).toBe("self");
    expect(result.transferId).toBeTruthy();
  });

  test("CreateTransferSession returns friends authorization for a mutual friend target", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop");

    const result = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      }
    );

    expect(result.authorizationMode).toBe("friends");
    expect(result.networkHintHash).toBeNull();
  });

  test("CreateTransferSession rejects blocked users before transfer setup", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addBlockedEdge("bob", "alice");
    addDevice("bob", "laptop");

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "laptop",
          senderDeviceId: "phone",
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        }
      )
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("CreateTransferSession allows nearby authorization when the target device has a matching discovery window", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    const networkHintHash = addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    const result = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      }
    );

    expect(result.authorizationMode).toBe("nearby");
    expect(result.networkHintHash).toBe(networkHintHash);
  });

  test("CreateTransferSession rejects stale nearby discovery windows", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() - 1000,
    });

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "laptop",
          senderDeviceId: "phone",
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        }
      )
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("CreateTransferSession rejects an invalid target device", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "missing-device",
          senderDeviceId: "phone",
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        }
      )
    ).rejects.toMatchObject({
      code: "not-found",
    });
  });

  test("CreateTransferSession rate-limits repeated nearby session creation per sender and target device", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    const context = {
      auth: {
        uid: "alice",
        token: {},
      },
    };
    const request = {
      recipientUid: "bob",
      recipientDeviceId: "laptop",
      senderDeviceId: "phone",
    };

    for (let i = 0; i < 6; i += 1) {
      await expect(CreateTransferSession(request, context)).resolves.toBeTruthy();
    }

    await expect(CreateTransferSession(request, context)).rejects.toMatchObject({
      code: "resource-exhausted",
    });
  });

  test("CreateTransferRequest stays friend-only", async () => {
    await expect(
      CreateTransferRequest(
        {
          recipientUid: "alice",
          fileName: "secret.pdf",
          fileSize: 123,
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        }
      )
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("SocialNudge multicasts to all friend devices", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop", { token: "token-laptop" });
    addDevice("bob", "phone", { token: "token-phone" });

    mockSendEachForMulticast.mockResolvedValue({
      successCount: 2,
      failureCount: 0,
      responses: [{ success: true }, { success: true }],
    });

    const result = await SocialNudge(
      {
        senderId: "alice",
        senderDeviceId: "sender-phone",
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        filename: "hello.txt",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      }
    );

    expect(result.authorizationMode).toBe("friends");
    expect(mockSendEachForMulticast).toHaveBeenCalledTimes(1);
    expect(mockSendEachForMulticast.mock.calls[0][0].tokens).toEqual([
      "token-laptop",
      "token-phone",
    ]);
  });

  test("SocialNudge unicasts to the targeted nearby device", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop", { token: "token-laptop" });
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    const result = await SocialNudge(
      {
        senderId: "alice",
        senderDeviceId: "phone",
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        filename: "hello.txt",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      }
    );

    expect(result.authorizationMode).toBe("nearby");
    expect(mockSendEachForMulticast).toHaveBeenCalledTimes(1);
    expect(mockSendEachForMulticast.mock.calls[0][0].tokens).toEqual([
      "token-laptop",
    ]);
  });
});
