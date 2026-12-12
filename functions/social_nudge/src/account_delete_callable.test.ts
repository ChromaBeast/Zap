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
  failCollectionGroupQueries,
  mockDeleteUser,
  mockGetUser,
  resetHarness,
  setFirestoreValue,
  setRtdbValue,
} from "./test_harness";

import { createHash } from "crypto";
import { alphaSignupDocId } from "./alpha_signup_logic";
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
  "callable_rate",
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

describe("account delete: data held under other users", () => {
  beforeEach(() => {
    resetHarness();
    mockGetUser.mockResolvedValue({ email: "Alice@Example.com" });
  });

  test("removes RTDB friend mirrors other users keep for the account", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    addFriendEdge("alice", "bob");
    setRtdbValue("users/alice/friends/bob", true);
    // A mirror the Firestore friends list no longer knows about.
    setRtdbValue("users/alice/friends/zed", true);
    setRtdbValue("users/bob/friends/alice", true);
    setRtdbValue("users/bob/friends/carol", true);
    setRtdbValue("users/zed/friends/alice", true);

    await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(getRtdbValue("users/bob/friends/alice")).toBeUndefined();
    expect(getRtdbValue("users/zed/friends/alice")).toBeUndefined();
    expect(getRtdbValue("users/bob/friends/carol")).toBe(true);
  });

  test("removes transfer records friends sent to the account only", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    addFriendEdge("alice", "bob");
    setRtdbValue("transfers/bob/t1", { recipientUid: "alice", fileSize: 1 });
    setRtdbValue("transfers/bob/t2", { recipientUid: "carol", fileSize: 1 });

    await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(getRtdbValue("transfers/bob/t1")).toBeUndefined();
    expect(getRtdbValue("transfers/bob/t2")).toMatchObject({ recipientUid: "carol" });
  });

  test("removes block records other users hold about the account", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    setFirestoreValue("users/bob/blockedUsers/alice", {
      blockedUid: "alice",
      email: "alice@example.com",
    });
    setFirestoreValue("users/bob/blockedUsers/eve", { blockedUid: "eve" });

    await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(getFirestoreValue("users/bob/blockedUsers/alice")).toBeUndefined();
    expect(getFirestoreValue("users/bob/blockedUsers/eve")).toEqual({ blockedUid: "eve" });
  });

  test("still deletes the account when the block scan fails", async () => {
    const error = jest.spyOn(console, "error").mockImplementation(() => undefined);
    addUserProfile("alice", { email: "alice@example.com" });
    failCollectionGroupQueries(new Error("FAILED_PRECONDITION: needs index"));

    await expect(
      account_delete_v1({}, { auth: { uid: "alice" } })
    ).resolves.toEqual({ ok: true });
    expect(mockDeleteUser).toHaveBeenCalledWith("alice");
    error.mockRestore();
  });

  test("clears rate counters keyed by a hash of the uid", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    const lookupKey = Buffer.from("alice").toString("base64url");
    const availKey = createHash("sha256").update("alice").digest("hex");
    setRtdbValue(`people_lookup_rate/${lookupKey}`, { count: 3 });
    setRtdbValue(`people_lookup_rate/other`, { count: 1 });
    setRtdbValue(`handle_availability_rate/${availKey}`, { count: 3 });
    setRtdbValue("callable_rate/alice/claim_handle/day", { count: 2 });

    await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(getRtdbValue(`people_lookup_rate/${lookupKey}`)).toBeUndefined();
    expect(getRtdbValue("people_lookup_rate/other")).toEqual({ count: 1 });
    expect(getRtdbValue(`handle_availability_rate/${availKey}`)).toBeUndefined();
    expect(getRtdbValue("callable_rate/alice")).toBeUndefined();
  });

  test("removes the alpha tester entry for the account email", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    const mine = alphaSignupDocId("alice@example.com");
    const theirs = alphaSignupDocId("bob@example.com");
    setFirestoreValue(`alpha_testers/${mine}`, { email: "alice@example.com" });
    setFirestoreValue(`alpha_testers/${theirs}`, { email: "bob@example.com" });

    await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(getFirestoreValue(`alpha_testers/${mine}`)).toBeUndefined();
    expect(getFirestoreValue(`alpha_testers/${theirs}`)).toBeDefined();
  });

  test("deletes the sign-in account last, after all data is gone", async () => {
    addUserProfile("alice", { email: "alice@example.com" });
    addFriendEdge("alice", "bob");
    setRtdbValue("users/bob/friends/alice", true);
    const seen: Record<string, unknown> = {};
    mockDeleteUser.mockImplementationOnce(async () => {
      seen.profile = getFirestoreValue("users/alice");
      seen.mirror = getRtdbValue("users/bob/friends/alice");
      seen.rtdb = getRtdbValue("users/alice");
    });

    await account_delete_v1({}, { auth: { uid: "alice" } });

    expect(seen).toEqual({ profile: undefined, mirror: undefined, rtdb: undefined });
  });

  test("a failed run keeps the inputs a retry needs, and the retry completes", async () => {
    const error = jest.spyOn(console, "error").mockImplementation(() => undefined);
    addUserProfile("alice", { email: "alice@example.com" });
    addFriendEdge("alice", "bob");
    setRtdbValue("users/alice/friends/bob", true);
    setRtdbValue("users/bob/friends/alice", true);
    setFirestoreValue(`alpha_testers/${alphaSignupDocId("alice@example.com")}`, {});
    mockDeleteUser.mockRejectedValueOnce(
      Object.assign(new Error("down"), { code: "auth/internal-error" })
    );

    await expect(
      account_delete_v1({}, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "internal" });
    // The sign-in account survived, so the email is still readable.
    await expect(
      account_delete_v1({}, { auth: { uid: "alice" } })
    ).resolves.toEqual({ ok: true });
    expect(getRtdbValue("users/bob/friends/alice")).toBeUndefined();
    expect(mockDeleteUser).toHaveBeenCalledTimes(2);
    error.mockRestore();
  });
});
