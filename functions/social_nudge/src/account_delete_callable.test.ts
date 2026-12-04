import {
  addHandleReservation,
  addBlockedEdge,
  addDevice,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  getFirestoreValue,
  getRtdbValue,
  mockDeleteUser,
  resetHarness,
  setFirestoreValue,
  setRtdbValue,
} from "./test_harness";

import * as accountDeleteModule from "./account_delete_callable";

const account_delete_v1 = (accountDeleteModule.account_delete_v1 as any).handler as any;

const RTDB_ROOTS = [
  "users",
  "presence",
  "signaling",
  "transfers",
  "transfer_sessions",
  "transfer_request_audit",
  "transfer_request_rate",
  "nearby_audit",
  "turn_credentials_rate",
];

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

  test("lets an account with an unverified email delete itself", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    const result = await account_delete_v1(
      {},
      { auth: { uid: "alice", token: { email_verified: false } } }
    );
    expect(result).toEqual({ ok: true });
    expect(getFirestoreValue("users/alice")).toBeUndefined();
    expect(mockDeleteUser).toHaveBeenCalledWith("alice");
  });

  test("removes the account's data here and in other users' docs", async () => {
    addUserProfile("alice", {
      email: "alice@example.com",
      displayName: "Alice",
      handle: "alice_one",
      handleNormalized: "alice_one",
    });
    addHandleReservation("alice_one", "alice");
    addUserProfile("bob", { email: "bob@example.com" });
    addFriendEdge("alice", "bob");
    // charlie asked alice; alice asked dave. Each has the mirror doc.
    addIncomingRequestEdge("alice", "charlie", { fromEmail: "charlie@x.com" });
    addOutgoingRequestEdge("charlie", "alice", { toEmail: "alice@example.com" });
    addOutgoingRequestEdge("alice", "dave", { toEmail: "dave@x.com" });
    addIncomingRequestEdge("dave", "alice", { fromEmail: "alice@example.com" });
    addBlockedEdge("alice", "eve");
    setFirestoreValue("users/alice/private/notificationPrefs", { push: true });
    setFirestoreValue("users/alice/public/profile", { displayName: "Alice" });
    for (let index = 0; index < 600; index += 1) {
      setFirestoreValue(`users/alice/inviteRecords/invite${index}`, { i: index });
    }
    addDevice("alice", "phone1");
    for (const root of RTDB_ROOTS) {
      setRtdbValue(`${root}/alice/marker`, true);
    }
    setRtdbValue("presence/bob/state", "online");

    const result = await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(result).toEqual({ ok: true });
    expect(getFirestoreValue("users/alice")).toBeUndefined();
    expect(getFirestoreValue("handles/alice_one")).toBeUndefined();
    expect(getFirestoreValue("users/bob/friends/alice")).toBeUndefined();
    expect(getFirestoreValue("users/charlie/outgoingRequests/alice")).toBeUndefined();
    expect(getFirestoreValue("users/dave/incomingRequests/alice")).toBeUndefined();
    expect(getFirestoreValue("users/bob")).toMatchObject({ email: "bob@example.com" });
    for (const root of RTDB_ROOTS) {
      expect(getRtdbValue(`${root}/alice`)).toBeUndefined();
    }
    expect(getRtdbValue("presence/bob/state")).toBe("online");
    expect(mockDeleteUser).toHaveBeenCalledWith("alice");
  });

  test("reports failure when the sign-in account cannot be deleted", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    mockDeleteUser.mockRejectedValueOnce(
      Object.assign(new Error("backend down"), { code: "auth/internal-error" })
    );
    await expect(
      account_delete_v1({}, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "internal" });
  });

  test("a retry after the sign-in account is gone still succeeds", async () => {
    mockDeleteUser.mockRejectedValueOnce(
      Object.assign(new Error("gone"), { code: "auth/user-not-found" })
    );
    await expect(
      account_delete_v1({}, { auth: { uid: "alice" } })
    ).resolves.toEqual({ ok: true });
  });
});
