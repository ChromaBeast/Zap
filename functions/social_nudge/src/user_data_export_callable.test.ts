import {
  addBlockedEdge,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  resetHarness,
  setRtdbValue,
} from "./test_harness";

import * as userDataExportModule from "./user_data_export_callable";

const user_data_export_v1 = (userDataExportModule.user_data_export_v1 as any).handler as any;

describe("user data export callable", () => {
  beforeEach(() => {
    resetHarness();
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      user_data_export_v1({}, {} as any)
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("exports Firestore profile, friends, requests, and blocked users", async () => {
    addUserProfile("alice", {
      email: "alice@example.com",
      displayName: "Alice",
    });

    addFriendEdge("alice", "bob");
    addIncomingRequestEdge("alice", "charlie", { note: "hello" });
    addOutgoingRequestEdge("alice", "dave", { note: "hi" });
    addBlockedEdge("alice", "eve");

    const result = await user_data_export_v1(
      {},
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({
      version: 2,
      user: {
        email: "alice@example.com",
        displayName: "Alice",
      },
      friends: [
        { id: "bob" },
      ],
      incomingRequests: [
        { id: "charlie", note: "hello" },
      ],
      outgoingRequests: [
        { id: "dave", note: "hi" },
      ],
      blockedUsers: [
        { id: "eve" },
      ],
    });
    expect(result.generatedAt).toBeDefined();
  });

  test("limits exports and caps the database lists at their newest rows", async () => {
    // Ids run against the dates: device ids and client ids say nothing of age.
    for (let i = 0; i < 510; i += 1) {
      const id = `x${String(999 - i)}`;
      setRtdbValue(`transfers/alice/${id}`, { updatedAt: i });
      setRtdbValue(`users/alice/transfer_requests/${id}`, { timestamp: i });
      setRtdbValue(`users/alice/devices/${id}`, { lastSeen: i });
    }
    const result = await user_data_export_v1({}, { auth: { uid: "alice" } });
    for (const [list, field] of [
      ["sentTransfers", "updatedAt"],
      ["transferRequests", "timestamp"],
      ["devices", "lastSeen"],
    ]) {
      const times = result[list].map((row: any) => row[field]);
      expect(times).toHaveLength(500);
      expect(Math.min(...times)).toBe(10);
    }

    for (let i = 1; i < 5; i += 1) {
      await user_data_export_v1({}, { auth: { uid: "alice" } });
    }
    await expect(
      user_data_export_v1({}, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("exports the handle, public profile, devices and transfer records", async () => {
    addUserProfile("alice", {
      displayName: "Alice",
      handle: "alice",
      handleNormalized: "alice",
    });
    setRtdbValue("users/alice/devices/d1", {
      name: "Pixel",
      private: { fcmToken: "secret-token", lanDirectEnabled: true },
    });
    setRtdbValue("users/alice/transfer_requests/r1", {
      senderId: "bob",
      fileName: "a.txt",
    });
    setRtdbValue("transfers/alice/t1", { recipientUid: "bob", progress: 1 });

    const result = await user_data_export_v1({}, { auth: { uid: "alice" } });

    expect(result.handle).toBe("alice");
    expect(result.devices).toEqual([
      {
        id: "d1",
        name: "Pixel",
        private: { hasFcmToken: true, lanDirectEnabled: true },
      },
    ]);
    expect(JSON.stringify(result)).not.toContain("secret-token");
    expect(result.transferRequests).toEqual([
      { id: "r1", senderId: "bob", fileName: "a.txt" },
    ]);
    expect(result.sentTransfers).toEqual([
      { id: "t1", recipientUid: "bob", progress: 1 },
    ]);
    expect(Array.isArray(result.inviteRecords)).toBe(true);
  });
});
