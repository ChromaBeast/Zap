type JsonMap = Record<string, any>;

type BatchOperation =
  | { type: "set"; path: string; data: JsonMap; options?: JsonMap }
  | { type: "delete"; path: string };

let rtdbState: JsonMap = {};
let firestoreState: JsonMap = { users: {} };
let pushCounter = 0;
let transactionQueue: Promise<void> = Promise.resolve();
const secretValues = new Map<string, string>();

const firestoreFriendDocs = new Set<string>();
const firestoreBlockedDocs = new Set<string>();
const firestoreIncomingRequestDocs = new Set<string>();
const firestoreOutgoingRequestDocs = new Set<string>();

let collectionGroupFailure: Error | null = null;

const mockSendEachForMulticast = jest.fn();
const mockGetUser = jest.fn();
const mockDeleteUser = jest.fn().mockResolvedValue(undefined);

const batchOperations: BatchOperation[] = [];

function pathSegments(path: string): string[] {
  return path.split("/").filter(Boolean);
}

function getAtPath(root: JsonMap, path: string): any {
  let current: any = root;
  for (const segment of pathSegments(path)) {
    if (current == null || typeof current !== "object") {
      return undefined;
    }
    current = current[segment];
  }
  return current;
}

function setAtPath(root: JsonMap, path: string, value: any): void {
  const segments = pathSegments(path);
  if (segments.length === 0) {
    throw new Error("Cannot set root path");
  }

  let current: any = root;
  for (let i = 0; i < segments.length - 1; i += 1) {
    const segment = segments[i];
    if (current[segment] == null || typeof current[segment] !== "object") {
      current[segment] = {};
    }
    current = current[segment];
  }
  current[segments[segments.length - 1]] = value;
}

function removeAtPath(root: JsonMap, path: string): void {
  const segments = pathSegments(path);
  if (segments.length === 0) {
    throw new Error("Cannot remove root path");
  }

  let current: any = root;
  for (let i = 0; i < segments.length - 1; i += 1) {
    const segment = segments[i];
    if (current[segment] == null || typeof current[segment] !== "object") {
      return;
    }
    current = current[segment];
  }
  delete current[segments[segments.length - 1]];
}

function makeSnapshot(value: any): any {
  return {
    exists: () => value !== undefined && value !== null,
    val: () => value,
    data: () => value,
    get value() {
      return value;
    },
    child: (childPath: string) =>
      makeSnapshot(childValue(value, childPath)),
  };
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
    return makeSnapshot(getAtPath(rtdbState, this.path));
  }

  async once(_event: string): Promise<any> {
    return this.get();
  }

  async set(value: any): Promise<void> {
    setAtPath(rtdbState, this.path, value);
  }

  async update(value: JsonMap): Promise<void> {
    const current = getAtPath(rtdbState, this.path);
    setAtPath(rtdbState, this.path, {
      ...(current && typeof current === "object" ? current : {}),
      ...value,
    });
  }

  async remove(): Promise<void> {
    removeAtPath(rtdbState, this.path);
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
    const current = getAtPath(rtdbState, this.path);
    const next = updateFn(
      current && typeof current === "object" ? current : current ?? null
    );

    if (next === undefined) {
      return {
        committed: false,
        snapshot: makeSnapshot(current),
      };
    }

    setAtPath(rtdbState, this.path, next);
    return {
      committed: true,
      snapshot: makeSnapshot(next),
    };
  }

  orderByChild(child: string): {
    equalTo: (value: unknown) => { get: () => Promise<any> };
  } {
    return {
      equalTo: (expected: unknown) => ({
        get: async () => {
          const node = getAtPath(rtdbState, this.path);
          const matches: JsonMap = {};
          if (node && typeof node === "object") {
            for (const [key, value] of Object.entries(node)) {
              if (
                value &&
                typeof value === "object" &&
                (value as JsonMap)[child] === expected
              ) {
                matches[key] = value;
              }
            }
          }
          return makeSnapshot(
            Object.keys(matches).length === 0 ? null : matches
          );
        },
      }),
    };
  }

  onDisconnect(): { remove: () => Promise<void>; update: () => Promise<void> } {
    return {
      remove: async () => undefined,
      update: async () => undefined,
    };
  }
}

function getUserProfile(uid: string): JsonMap | undefined {
  const profile = getAtPath(firestoreState, `users/${uid}`);
  return profile && typeof profile === "object" ? profile : undefined;
}

function setUserProfile(uid: string, data: JsonMap): void {
  const existing = getUserProfile(uid) ?? {};
  setAtPath(firestoreState, `users/${uid}`, {
    ...existing,
    ...data,
  });
}

function applyBatchOperation(operation: BatchOperation): void {
  if (operation.type === "set") {
    if (operation.options?.merge === true) {
      const existing = getAtPath(firestoreState, operation.path);
      setAtPath(firestoreState, operation.path, {
        ...(existing && typeof existing === "object" ? existing : {}),
        ...operation.data,
      });
    } else {
      setAtPath(firestoreState, operation.path, operation.data);
    }
    return;
  }
  removeAtPath(firestoreState, operation.path);
}

class MockFirestoreDocument {
  constructor(public readonly path: string) {}

  async get(): Promise<any> {
    const data = getAtPath(firestoreState, this.path);
    const segments = pathSegments(this.path);
    if (
      data === undefined &&
      segments.length === 4 &&
      segments[0] === "users" &&
      (segments[2] === "friends" ||
        segments[2] === "blockedUsers" ||
        segments[2] === "incomingRequests" ||
        segments[2] === "outgoingRequests")
    ) {
      return {
        exists: false,
        id: this.id,
        data: () => undefined,
      };
    }

    return {
      exists: data !== undefined && data !== null,
      id: this.id,
      data: () => data,
    };
  }

  async set(data: JsonMap, _options?: JsonMap): Promise<void> {
    applyBatchOperation({
      type: "set",
      path: this.path,
      data,
      ...( _options ? { options: _options } : {}),
    });
  }

  async delete(): Promise<void> {
    removeAtPath(firestoreState, this.path);
  }

  collection(subcollection: string): any {
    if (
      subcollection === "friends" ||
      subcollection === "blockedUsers" ||
      subcollection === "incomingRequests" ||
      subcollection === "outgoingRequests" ||
      subcollection === "inviteRecords" ||
      subcollection === "public"
    ) {
      const subPath = `${this.path}/${subcollection}`;
      const queryObj = {
        doc: (childUid: string) =>
          new MockFirestoreDocument(`${subPath}/${childUid}`),
        limit: (limitValue: number) => queryObj,
        get: async () => {
          const subData = getAtPath(firestoreState, subPath) ?? {};
          const docs = Object.entries(subData)
            .filter(([, value]) => value !== undefined && value !== null)
            .map(([id, value]) => ({
              id,
              ref: new MockFirestoreDocument(`${subPath}/${id}`),
              data: () => value as JsonMap,
            }));
          return {
            empty: docs.length === 0,
            docs: docs,
          };
        },
      };
      return queryObj;
    }

    throw new Error(`Unexpected subcollection ${subcollection}`);
  }

  get id(): string {
    const segments = pathSegments(this.path);
    return segments.length === 0 ? "" : segments[segments.length - 1];
  }
}

class MockFirestoreQuery {
  constructor(
    private readonly filters: { field: string; op: string; value: any }[],
    private readonly limitValue = 0
  ) {}

  where(field: string, op: string, value: any): MockFirestoreQuery {
    return new MockFirestoreQuery(
      [...this.filters, { field, op, value }],
      this.limitValue
    );
  }

  limit(limitValue: number): MockFirestoreQuery {
    return new MockFirestoreQuery(this.filters, limitValue);
  }

  async get(): Promise<any> {
    const users = getAtPath(firestoreState, "users") ?? {};
    const docs = Object.entries(users)
      .filter(([, value]) => value && typeof value === "object")
      .filter(([, value]) =>
        this.filters.every(({ field, op, value: expected }) => {
          const actual = (value as JsonMap)[field];
          if (op === "==") return actual === expected;
          if (op === ">=") return typeof actual === "string" && actual >= expected;
          if (op === "<=") return typeof actual === "string" && actual <= expected;
          throw new Error(`Unexpected operator ${op}`);
        })
      )
      .map(([id, value]) => ({
        id,
        data: () => value as JsonMap,
        ref: new MockFirestoreDocument(`users/${id}`),
      }));

    const limitedDocs = this.limitValue > 0 ? docs.slice(0, this.limitValue) : docs;
    return {
      empty: limitedDocs.length === 0,
      docs: limitedDocs,
    };
  }
}

class MockFirestoreBatch {
  set(ref: MockFirestoreDocument, data: JsonMap, options?: JsonMap): void {
    batchOperations.push({
      type: "set",
      path: ref.path,
      data,
      ...(options ? { options } : {}),
    });
  }

  delete(ref: MockFirestoreDocument): void {
    batchOperations.push({
      type: "delete",
      path: ref.path,
    });
  }

  async commit(): Promise<void> {
    for (const operation of batchOperations) {
      applyBatchOperation(operation);
    }
  }
}

function firestoreApi(): any {
  const collection = (name: string) => ({
    doc: (uid: string) => new MockFirestoreDocument(`${name}/${uid}`),
    where: (field: string, op: string, value: any) => {
      if (!["==", ">=", "<="].includes(op)) {
        throw new Error(`Unexpected operator ${op}`);
      }
      return new MockFirestoreQuery([{ field, op, value }]);
    },
  });
  return {
    collection,
    runTransaction: async (callback: (transaction: any) => Promise<any>) => {
      const operation = transactionQueue.then(async () => {
        const writes: BatchOperation[] = [];
        const transaction = {
          get: (ref: MockFirestoreDocument) => ref.get(),
          set: (ref: MockFirestoreDocument, data: JsonMap, options?: JsonMap) => {
            writes.push({
              type: "set",
              path: ref.path,
              data,
              ...(options ? { options } : {}),
            });
          },
          delete: (ref: MockFirestoreDocument) => {
            writes.push({ type: "delete", path: ref.path });
          },
        };
        const result = await callback(transaction);
        writes.forEach(applyBatchOperation);
        return result;
      });
      transactionQueue = operation.then(
        () => undefined,
        () => undefined
      );
      return operation;
    },
    // Only the blockedUsers group is modelled: users/*/blockedUsers/*.
    collectionGroup: (name: string) => {
      if (name !== "blockedUsers") {
        throw new Error(`Unexpected collection group ${name}`);
      }
      return {
        where: (field: string, op: string, expected: any) => {
          if (op !== "==") throw new Error(`Unexpected operator ${op}`);
          return {
            get: async () => {
              if (collectionGroupFailure) throw collectionGroupFailure;
              const users = getAtPath(firestoreState, "users") ?? {};
              const docs: any[] = [];
              for (const [ownerId, owner] of Object.entries<any>(users)) {
                const blocked = owner?.blockedUsers;
                if (!blocked || typeof blocked !== "object") continue;
                for (const [id, value] of Object.entries<any>(blocked)) {
                  if (value && typeof value === "object" && value[field] === expected) {
                    docs.push({
                      id,
                      ref: new MockFirestoreDocument(
                        `users/${ownerId}/blockedUsers/${id}`
                      ),
                      data: () => value,
                    });
                  }
                }
              }
              return { empty: docs.length === 0, docs };
            },
          };
        },
      };
    },
    batch: () => new MockFirestoreBatch(),
    // Docs and their subcollections share one nested object here, so
    // removing the doc's path removes everything under it.
    recursiveDelete: async (ref: MockFirestoreDocument) => {
      removeAtPath(firestoreState, ref.path);
    },
  };
}

const firestoreFunction = Object.assign(
  jest.fn(() => firestoreApi()),
  {
    FieldValue: {
      serverTimestamp: jest.fn(() => ({ __type: "serverTimestamp" })),
    },
  }
);

jest.mock("firebase-admin", () => ({
  initializeApp: jest.fn(),
  messaging: jest.fn(() => ({
    sendEachForMulticast: mockSendEachForMulticast,
  })),
  auth: jest.fn(() => ({
    getUser: mockGetUser,
    deleteUser: mockDeleteUser,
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
  firestore: firestoreFunction,
}));

const mockLogger = {
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
};

class MockHttpsError extends Error {
  constructor(public code: string, message: string) {
    super(message);
    this.name = "HttpsError";
  }
}

jest.mock("firebase-functions/v2/https", () => ({
  onCall: (optsOrHandler: any, maybeHandler?: any) => {
    const handler =
      typeof optsOrHandler === "function" ? optsOrHandler : maybeHandler;
    return {
      handler: (data: any, context: any = {}) =>
        {
          const auth =
            context.auth == null
              ? undefined
              : {
                  ...context.auth,
                  token: {
                    email_verified: true,
                    firebase: { sign_in_provider: "password" },
                    ...(context.auth.token ?? {}),
                  },
                };
          return handler({
            data,
            rawRequest: {},
            ...context,
            ...(auth ? { auth } : {}),
          });
        },
    };
  },
  onRequest: (optsOrHandler: any, maybeHandler?: any) =>
    typeof optsOrHandler === "function" ? optsOrHandler : maybeHandler,
  HttpsError: MockHttpsError,
}));

jest.mock("firebase-functions/v2/database", () => ({
  onValueCreated: (_path: string, handler: any) => ({
    handler: (snapshot: any, context: any = {}) =>
      handler({
        data: snapshot,
        params: context.params ?? {},
      }),
  }),
}));

jest.mock("firebase-functions/v2/scheduler", () => ({
  onSchedule: (_schedule: unknown, handler: any) => ({ handler }),
}));

jest.mock("firebase-functions/params", () => ({
  defineSecret: (name: string) => ({
    name,
    value: () => secretValues.get(name) ?? "",
  }),
}));

jest.mock("firebase-functions/v2", () => ({
  logger: mockLogger,
  setGlobalOptions: jest.fn(),
}));

function resetHarness(): void {
  rtdbState = {};
  firestoreState = { users: {} };
  collectionGroupFailure = null;
  firestoreFriendDocs.clear();
  firestoreBlockedDocs.clear();
  firestoreIncomingRequestDocs.clear();
  firestoreOutgoingRequestDocs.clear();
  batchOperations.length = 0;
  pushCounter = 0;
  transactionQueue = Promise.resolve();
  secretValues.clear();
  mockSendEachForMulticast.mockReset();
  mockGetUser.mockReset();
  mockGetUser.mockResolvedValue({ emailVerified: true });
  mockDeleteUser.mockReset();
  mockDeleteUser.mockResolvedValue(undefined);
}

function setRtdbValue(path: string, value: unknown): void {
  setAtPath(rtdbState, path, value);
}

function setFirestoreValue(path: string, value: unknown): void {
  setAtPath(firestoreState, path, value);
}

function setSecretValue(name: string, value: string): void {
  secretValues.set(name, value);
}

function addFriendEdge(userId: string, friendUid: string): void {
  firestoreFriendDocs.add(`${userId}:${friendUid}`);
  setAtPath(firestoreState, `users/${userId}/friends/${friendUid}`, true);
  setAtPath(firestoreState, `users/${friendUid}/friends/${userId}`, true);
}

function addBlockedEdge(userId: string, blockedUid: string): void {
  firestoreBlockedDocs.add(`${userId}:${blockedUid}`);
  setAtPath(firestoreState, `users/${userId}/blockedUsers/${blockedUid}`, true);
}

function addIncomingRequestEdge(
  requesterUid: string,
  targetUid: string,
  data: JsonMap = {}
): void {
  firestoreIncomingRequestDocs.add(`${requesterUid}:${targetUid}`);
  setAtPath(
    firestoreState,
    `users/${requesterUid}/incomingRequests/${targetUid}`,
    data
  );
}

function addOutgoingRequestEdge(
  requesterUid: string,
  targetUid: string,
  data: JsonMap = {}
): void {
  firestoreOutgoingRequestDocs.add(`${requesterUid}:${targetUid}`);
  setAtPath(
    firestoreState,
    `users/${requesterUid}/outgoingRequests/${targetUid}`,
    data
  );
}

function addUserProfile(
  uid: string,
  data: JsonMap & {
    searchableEmail?: string;
    email?: string;
    displayName?: string;
    visibility?: string;
    acceptsInvites?: boolean;
  }
): void {
  setUserProfile(uid, {
    friends: getAtPath(firestoreState, `users/${uid}/friends`) ?? {},
    blockedUsers: getAtPath(firestoreState, `users/${uid}/blockedUsers`) ?? {},
    incomingRequests:
      getAtPath(firestoreState, `users/${uid}/incomingRequests`) ?? {},
    outgoingRequests:
      getAtPath(firestoreState, `users/${uid}/outgoingRequests`) ?? {},
    ...data,
  });
}

function addHandleReservation(handle: string, uid: string): void {
  setAtPath(firestoreState, `handles/${handle}`, { uid, handle });
}

function addDevice(
  uid: string,
  deviceId: string,
  options: {
    token?: string;
    localNetworkPrefix?: string;
  } = {}
): void {
  setAtPath(rtdbState, `users/${uid}/devices/${deviceId}`, {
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
  setAtPath(rtdbState, `discovery/${networkHintHash}/${options.uid}/${options.deviceId}`, {
    uid: options.uid,
    deviceId: options.deviceId,
    displayName: options.displayName,
    expiresAt: options.expiresAt,
    networkHintHash,
  });
  return networkHintHash;
}

/** Makes the next collection-group reads fail, e.g. a missing index. */
function failCollectionGroupQueries(error: Error | null): void {
  collectionGroupFailure = error;
}

function getRtdbValue(path: string): any {
  return getAtPath(rtdbState, path);
}

function getFirestoreValue(path: string): any {
  return getAtPath(firestoreState, path);
}

function getBatchOperations(): BatchOperation[] {
  return batchOperations.slice();
}

export {
  addBlockedEdge,
  addDevice,
  addDiscoveryWindow,
  addFriendEdge,
  addHandleReservation,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  failCollectionGroupQueries,
  getBatchOperations,
  getFirestoreValue,
  getRtdbValue,
  mockDeleteUser,
  mockGetUser,
  mockSendEachForMulticast,
  resetHarness,
  setFirestoreValue,
  setRtdbValue,
  setSecretValue,
};
