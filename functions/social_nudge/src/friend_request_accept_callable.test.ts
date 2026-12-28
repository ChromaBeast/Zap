import {
  addBlockedEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  getFirestoreValue,
  mockGetUser,
  resetHarness,
  setFirestoreValue,
} from "./test_harness";
import * as friendRequestAcceptModule from "./friend_request_accept_callable";

const AcceptFriendRequest = (friendRequestAcceptModule.AcceptFriendRequest as any)
  .handler;

describe("accept friend request callable", () => {
  beforeEach(() => {
    resetHarness();
    delete process.env.ENFORCE_APP_CHECK;
    delete process.env.FUNCTIONS_ENFORCE_APP_CHECK;
    mockGetUser.mockImplementation(async (uid: string) => {
      if (uid === "bob") {
        return {
          email: "bob@example.com",
          displayName: "Bob",
        };
      }
      if (uid === "alice") {
        return {
          email: "alice@example.com",
          displayName: "Alice",
        };
      }

      return {
        email: "",
        displayName: "",
      };
    });
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      AcceptFriendRequest({ requesterUid: "alice" }, {})
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });



  test("creates mirrored friend docs and removes pending request docs", async () => {
    addUserProfile("alice", {
      email: "alice@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addIncomingRequestEdge("bob", "alice", {
      fromUserId: "alice",
      fromEmail: "alice@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
    });
    addOutgoingRequestEdge("alice", "bob", {
      fromUserId: "alice",
      fromEmail: "alice@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
    });

    const result = await AcceptFriendRequest(
      { requesterUid: "alice" },
      { auth: { uid: "bob" } }
    );

    expect(result).toMatchObject({
      requesterUid: "alice",
      email: "alice@example.com",
      displayName: "Alice",
    });
    expect(getFirestoreValue("users/bob/incomingRequests/alice")).toBeUndefined();
    expect(getFirestoreValue("users/alice/outgoingRequests/bob")).toBeUndefined();
    expect(getFirestoreValue("users/bob/friends/alice")).toMatchObject({
      userId: "alice",
      email: "alice@example.com",
      displayName: "Alice",
      isFavorite: false,
    });
    expect(getFirestoreValue("users/alice/friends/bob")).toMatchObject({
      userId: "bob",
      email: "bob@example.com",
      displayName: "Bob",
      isFavorite: false,
    });
  });

  test("records the requester's Auth email, not a planted profile email", async () => {
    addUserProfile("alice", {
      email: "ceo@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    const edge = {
      fromUserId: "alice",
      fromEmail: "ceo@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
    };
    addIncomingRequestEdge("bob", "alice", edge);
    addOutgoingRequestEdge("alice", "bob", edge);

    await AcceptFriendRequest(
      { requesterUid: "alice" },
      { auth: { uid: "bob" } }
    );

    expect(getFirestoreValue("users/bob/friends/alice")).toMatchObject({
      email: "alice@example.com",
    });
  });

  test("rejects blocked users", async () => {
    addUserProfile("alice", {
      email: "alice@example.com",
      displayName: "Alice",
    });
    addBlockedEdge("alice", "bob");

    await expect(
      AcceptFriendRequest({ requesterUid: "alice" }, { auth: { uid: "bob" } })
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test.each([
    ["a block", () => addBlockedEdge("alice", "bob"), "permission-denied"],
    [
      "a cancel",
      () => setFirestoreValue("users/alice/outgoingRequests/bob", undefined),
      "failed-precondition",
    ],
  ])("%s that lands during the call stops it", async (_name, change, code) => {
    addUserProfile("alice", { email: "alice@example.com", displayName: "Alice" });
    addUserProfile("bob", { email: "bob@example.com", displayName: "Bob" });
    addIncomingRequestEdge("bob", "alice");
    addOutgoingRequestEdge("alice", "bob");
    // The Auth lookups come after the first block check.
    mockGetUser.mockImplementation(async (uid: string) => {
      change();
      return { email: `${uid}@example.com` };
    });

    await expect(
      AcceptFriendRequest({ requesterUid: "alice" }, { auth: { uid: "bob" } })
    ).rejects.toMatchObject({ code });
    expect(getFirestoreValue("users/bob/friends/alice")).toBeUndefined();
    expect(getFirestoreValue("users/alice/friends/bob")).toBeUndefined();
  });

  test("rejects missing requests when users are not already friends", async () => {
    addUserProfile("alice", {
      email: "alice@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });

    await expect(
      AcceptFriendRequest({ requesterUid: "alice" }, { auth: { uid: "bob" } })
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "This friend request is no longer available.",
    });
  });
});
