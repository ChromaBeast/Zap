import {
  addBlockedEdge,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  getFirestoreValue,
  mockGetUser,
  resetHarness,
  setSecretValue,
} from "./test_harness";
import { createPeopleLookupToken } from "./people_lookup_token";
import * as friendRequestSendModule from "./friend_request_send_callable";

const SendFriendRequest = (friendRequestSendModule.SendFriendRequest as any)
  .handler;

function emailLookupToken(targetUid = "bob"): string {
  setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
  return createPeopleLookupToken({
    requesterUid: "alice",
    targetUid,
    email: `${targetUid}@example.com`,
    discovery: "email",
  });
}

describe("send friend request callable", () => {
  beforeEach(() => {
    resetHarness();
    delete process.env.ENFORCE_APP_CHECK;
    delete process.env.FUNCTIONS_ENFORCE_APP_CHECK;
    setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
    });
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      SendFriendRequest({ targetUid: "bob" }, {})
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("rejects unverified users", async () => {
    await expect(
      SendFriendRequest(
        { targetUid: "bob" },
        {
          auth: {
            uid: "alice",
            token: {
              email_verified: false,
              firebase: { sign_in_provider: "password" },
            },
          },
        }
      )
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "Please verify your email address to continue.",
    });
  });



  test("creates matching incoming and outgoing request docs", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: true,
    });

    const result = await SendFriendRequest(
      {
        lookupToken: createPeopleLookupToken({
          requesterUid: "alice",
          targetUid: "bob",
          email: "bob@example.com",
          discovery: "email",
        }),
      },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({
      email: "bob@example.com",
      displayName: "Bob",
    });
    expect(result).not.toHaveProperty("targetUid");
    expect(getFirestoreValue("users/bob/incomingRequests/alice")).toMatchObject({
      fromUserId: "alice",
      fromEmail: "alice@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
      toDisplayName: "Bob",
      toIdentifier: "bob@example.com",
    });
    expect(getFirestoreValue("users/alice/outgoingRequests/bob")).toMatchObject({
      fromUserId: "alice",
      fromEmail: "alice@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
      toDisplayName: "Bob",
      toIdentifier: "bob@example.com",
    });
  });

  test("accepts lookupToken as the preferred target identity input", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: true,
    });
    const lookupToken = createPeopleLookupToken({
      requesterUid: "alice",
      targetUid: "bob",
      email: "bob@example.com",
      now: Date.now(),
    });

    const result = await SendFriendRequest(
      {
        lookupToken,
      },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({ email: "bob@example.com" });
    expect(result).not.toHaveProperty("targetUid");
  });

  test("handle requests never return or store the target email in the sender copy", async () => {
    addUserProfile("bob", {
      email: "hidden@example.com",
      searchableEmail: "hidden@example.com",
      displayName: "Bob",
      handleNormalized: "bob_handle",
      handleSearchEnabled: true,
      acceptsInvites: true,
    });
    const lookupToken = createPeopleLookupToken({
      requesterUid: "alice",
      targetUid: "bob",
      discovery: "handle",
    });

    const result = await SendFriendRequest(
      { lookupToken },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({ displayName: "Bob" });
    expect(result).not.toHaveProperty("targetUid");
    expect(result).not.toHaveProperty("email");
    expect(getFirestoreValue("users/bob/incomingRequests/alice")).toMatchObject({
      toEmail: "hidden@example.com",
    });
    expect(getFirestoreValue("users/alice/outgoingRequests/bob")).toMatchObject({
      toEmail: "",
      toDisplayName: "Bob",
      toIdentifier: "@bob_handle",
    });
  });

  test("requires a signed lookup token instead of a client target UID", async () => {
    await expect(
      SendFriendRequest(
        { targetUid: "bob", email: "bob@example.com" },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("rejects blocked targets", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addBlockedEdge("bob", "alice");

    await expect(
      SendFriendRequest(
        { lookupToken: emailLookupToken() },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("rejects users who are not accepting requests", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: false,
    });

    await expect(
      SendFriendRequest(
        { lookupToken: emailLookupToken() },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "This person is not accepting new requests right now.",
    });
  });

  test("rejects duplicate or conflicting relationships", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addFriendEdge("alice", "bob");

    await expect(
      SendFriendRequest(
        { lookupToken: emailLookupToken() },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "already-exists",
      message: "Already friends with this user",
    });

    resetHarness();
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addOutgoingRequestEdge("alice", "bob");

    await expect(
      SendFriendRequest(
        { lookupToken: emailLookupToken() },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "already-exists",
      message: "Friend request already sent",
    });

    resetHarness();
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addIncomingRequestEdge("alice", "bob");

    await expect(
      SendFriendRequest(
        { lookupToken: emailLookupToken() },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "This user already sent you a friend request. Check the Requests tab.",
    });
  });
});
