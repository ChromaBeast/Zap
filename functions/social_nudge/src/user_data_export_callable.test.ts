import {
  addBlockedEdge,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  resetHarness,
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
      version: 1,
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
});
