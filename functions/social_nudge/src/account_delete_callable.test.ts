import {
  addHandleReservation,
  addBlockedEdge,
  addDevice,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  getBatchOperations,
  getFirestoreValue,
  getRtdbValue,
  mockDeleteUser,
  resetHarness,
} from "./test_harness";

import * as accountDeleteModule from "./account_delete_callable";

const account_delete_v1 = (accountDeleteModule.account_delete_v1 as any).handler as any;

describe("account delete callable", () => {
  beforeEach(() => {
    resetHarness();
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      account_delete_v1({}, {} as any)
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("deletes Firestore documents, RTDB presence, and Auth user", async () => {
    addUserProfile("alice", {
      email: "alice@example.com",
      displayName: "Alice",
      handle: "alice_one",
      handleNormalized: "alice_one",
    });
    addHandleReservation("alice_one", "alice");

    // Add friends and request edges
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addIncomingRequestEdge("alice", "charlie");
    addOutgoingRequestEdge("alice", "dave");
    addBlockedEdge("alice", "eve");

    // Add RTDB device and transfer request
    addDevice("alice", "phone1");

    const result = await account_delete_v1(
      {},
      { auth: { uid: "alice" } }
    );

    expect(result).toEqual({ ok: true });

    // Verify subcollections deletion calls exist in batch
    const batch = getBatchOperations();
    expect(batch).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          type: "delete",
          path: "users/alice/friends/bob",
        }),
        expect.objectContaining({
          type: "delete",
          path: "users/alice/incomingRequests/charlie",
        }),
        expect.objectContaining({
          type: "delete",
          path: "users/alice/outgoingRequests/dave",
        }),
        expect.objectContaining({
          type: "delete",
          path: "users/alice/blockedUsers/eve",
        }),
      ])
    );

    // Verify public profile is deleted
    expect(getFirestoreValue("users/alice/public/profile")).toBeUndefined();

    // Verify user doc is deleted
    expect(getFirestoreValue("users/alice")).toBeUndefined();
    expect(getFirestoreValue("handles/alice_one")).toBeUndefined();

    // Verify RTDB user presence and transfer requests are removed
    expect(getRtdbValue("users/alice")).toBeUndefined();
    expect(getRtdbValue("transferRequests/alice")).toBeUndefined();

    // Verify Auth user deletion was invoked
    expect(mockDeleteUser).toHaveBeenCalledWith("alice");
  });
});
