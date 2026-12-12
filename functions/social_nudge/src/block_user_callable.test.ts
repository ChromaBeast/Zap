import {
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  getBatchOperations,
  getFirestoreValue,
  resetHarness,
  setFirestoreValue,
} from "./test_harness";

import * as blockUserModule from "./block_user_callable";

const BlockUser = (blockUserModule.BlockUser as any).handler as any;

describe("block user callable", () => {
  beforeEach(() => {
    resetHarness();
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      BlockUser({ targetUid: "bob" }, {} as { auth?: { uid: string } })
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("requires a target user and disallows self-blocking", async () => {
    await expect(
      BlockUser({} as any, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "invalid-argument",
    });

    await expect(
      BlockUser({ targetUid: "alice" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "invalid-argument",
    });
  });

  test("writes the block record and clears friend/request edges", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    setFirestoreValue("users/alice/friends/bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addIncomingRequestEdge("alice", "bob");
    addOutgoingRequestEdge("alice", "bob");

    const result = await BlockUser(
      { targetUid: "bob" },
      { auth: { uid: "alice" } }
    );

    expect(result).toEqual({
      blockedUid: "bob",
    });

    expect(getFirestoreValue("users/alice/blockedUsers/bob")).toMatchObject({
      blockedUid: "bob",
      email: "bob@example.com",
      displayName: "Bob",
    });
    expect(getFirestoreValue("users/alice/friends/bob")).toBeUndefined();
    expect(getFirestoreValue("users/bob/friends/alice")).toBeUndefined();
    expect(getFirestoreValue("users/alice/incomingRequests/bob")).toBeUndefined();
    expect(getFirestoreValue("users/alice/outgoingRequests/bob")).toBeUndefined();
    expect(getFirestoreValue("users/bob/incomingRequests/alice")).toBeUndefined();
    expect(getFirestoreValue("users/bob/outgoingRequests/alice")).toBeUndefined();

    expect(getBatchOperations()).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          type: "set",
          path: "users/alice/blockedUsers/bob",
        }),
        expect.objectContaining({
          type: "delete",
          path: "users/alice/friends/bob",
        }),
        expect.objectContaining({
          type: "delete",
          path: "users/bob/friends/alice",
        }),
      ])
    );
  });

  test("never copies the private email of someone hidden from the blocker", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      visibility: "hidden",
    });
    await BlockUser({ targetUid: "bob" }, { auth: { uid: "alice" } });
    const record = getFirestoreValue("users/alice/blockedUsers/bob");
    expect(record.email).toBe("");
    expect(record.displayName).toBe("");
  });

  test("falls back to request payload metadata when the profile is sparse", async () => {
    const result = await BlockUser(
      {
        targetUid: "bob",
        email: "bob@example.com",
        displayName: "Bobby",
      },
      { auth: { uid: "alice" } }
    );

    expect(result).toEqual({
      blockedUid: "bob",
    });
    expect(getFirestoreValue("users/alice/blockedUsers/bob")).toMatchObject({
      email: "bob@example.com",
      displayName: "Bobby",
    });
  });
});
