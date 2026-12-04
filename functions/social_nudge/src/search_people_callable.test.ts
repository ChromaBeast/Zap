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
import * as peopleLookupModule from "./people_lookup_callable";
import * as friendRequestSendModule from "./friend_request_send_callable";

const SearchPeople = (peopleLookupModule.SearchPeople as any).handler as any;
const SendFriendRequest =
  (friendRequestSendModule.SendFriendRequest as any).handler as any;

describe("unified people search", () => {
  beforeEach(() => {
    resetHarness();
    delete process.env.ENFORCE_APP_CHECK;
    delete process.env.FUNCTIONS_ENFORCE_APP_CHECK;
    setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
      emailVerified: true,
    });
  });

  test("searches handle prefixes and whole emails and returns only the matching identifier", async () => {
    addUserProfile("bob", {
      handle: "robin",
      handleNormalized: "robin",
      handleSearchEnabled: true,
      searchableEmail: "robin@example.com",
      email: "robin@example.com",
      visibility: "hidden",
      displayName: "Robin",
    });
    addUserProfile("carol", {
      handle: "carol_handle",
      handleNormalized: "carol_handle",
      handleSearchEnabled: false,
      searchableEmail: "carol@example.com",
      email: "carol@example.com",
      visibility: "discoverable_by_exact_email",
      displayName: "Carol",
    });

    const handleResult = await SearchPeople(
      { query: "@RO" },
      { auth: { uid: "alice" } }
    );
    expect(handleResult.results).toHaveLength(1);
    expect(handleResult.results[0]).toMatchObject({
      displayName: "Robin",
      identifier: "@robin",
      matchedBy: "handle",
    });
    expect(handleResult.results[0].email).toBeUndefined();

    const prefixResult = await SearchPeople(
      { query: "carol@exa" },
      { auth: { uid: "alice" } }
    );
    expect(prefixResult.results).toEqual([]);

    const emailResult = await SearchPeople(
      { query: "Carol@Example.com" },
      { auth: { uid: "alice" } }
    );
    expect(emailResult.results).toHaveLength(1);
    expect(emailResult.results[0]).toMatchObject({
      displayName: "Carol",
      identifier: "carol@example.com",
      matchedBy: "email",
      email: "carol@example.com",
    });
    expect(emailResult.results[0].identifier).not.toContain("@carol_handle");
  });

  test("does not return profiles hidden from both discovery methods", async () => {
    addUserProfile("private", {
      handleNormalized: "secret_name",
      handleSearchEnabled: false,
      searchableEmail: "secret@example.com",
      email: "secret@example.com",
      visibility: "hidden",
      displayName: "Secret Person",
    });
    const handleResult = await SearchPeople(
      { query: "@secret" },
      { auth: { uid: "alice" } }
    );
    const emailResult = await SearchPeople(
      { query: "secret@" },
      { auth: { uid: "alice" } }
    );
    expect(handleResult.results).toEqual([]);
    expect(emailResult.results).toEqual([]);
  });

  test("applies relationship, block, and invite acceptance states", async () => {
    addUserProfile("friend", {
      handleNormalized: "alex_friend",
      handleSearchEnabled: true,
      displayName: "Friend",
    });
    addUserProfile("outgoing", {
      handleNormalized: "alex_outgoing",
      displayName: "Outgoing",
    });
    addUserProfile("incoming", {
      handleNormalized: "alex_incoming",
      displayName: "Incoming",
    });
    addUserProfile("closed", {
      handleNormalized: "alex_closed",
      displayName: "Closed",
      acceptsInvites: false,
    });
    addUserProfile("blocked", {
      handleNormalized: "alex_blocked",
      displayName: "Blocked",
    });
    addFriendEdge("alice", "friend");
    addOutgoingRequestEdge("alice", "outgoing");
    addIncomingRequestEdge("alice", "incoming");
    addBlockedEdge("blocked", "alice");

    const result = await SearchPeople(
      { query: "@alex_" },
      { auth: { uid: "alice" } }
    );
    const byIdentifier = new Map<string, any>(
      result.results.map((entry: any) => [entry.identifier, entry])
    );
    expect(byIdentifier.get("@alex_friend")).toMatchObject({
      relationship: "friend",
      canRequest: false,
    });
    expect(byIdentifier.get("@alex_outgoing").relationship).toBe("outgoing");
    expect(byIdentifier.get("@alex_incoming").relationship).toBe("incoming");
    expect(byIdentifier.get("@alex_closed")).toMatchObject({
      relationship: "eligible",
      acceptsInvites: false,
      canRequest: false,
    });
    expect(byIdentifier.has("@alex_blocked")).toBe(false);
  });

  test("classifies the requester as self even when discovery is disabled", async () => {
    addUserProfile("alice", {
      handleNormalized: "alice_handle",
      handleSearchEnabled: false,
      searchableEmail: "alice@example.com",
      visibility: "hidden",
      displayName: "Alice",
    });
    const result = await SearchPeople(
      { query: "@alice" },
      { auth: { uid: "alice" } }
    );
    expect(result.results[0]).toMatchObject({
      identifier: "@alice_handle",
      relationship: "self",
      canRequest: false,
    });
  });

  test("caps combined results at ten and enforces a two-character query", async () => {
    for (let index = 0; index < 14; index += 1) {
      const handle = `ab_user_${String(index).padStart(2, "0")}`;
      addUserProfile(`user_${index}`, {
        handleNormalized: handle,
        handleSearchEnabled: true,
        displayName: `User ${index}`,
      });
    }

    const result = await SearchPeople(
      { query: "@ab" },
      { auth: { uid: "alice" } }
    );
    expect(result.results).toHaveLength(10);
    await expect(
      SearchPeople({ query: "a" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("issues an encrypted requester-bound token and sends the request by token", async () => {
    addUserProfile("bob", {
      handleNormalized: "bob_handle",
      handleSearchEnabled: true,
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      visibility: "hidden",
      displayName: "Bob",
    });

    const search = await SearchPeople(
      { query: "@bob" },
      { auth: { uid: "alice" } }
    );
    const match = search.results[0];
    expect(match.lookupToken).toBeTruthy();
    expect(match.lookupToken).not.toContain("bob");
    expect(match.lookupToken).not.toContain("example.com");
    expect(match.email).toBeUndefined();

    const sent = await SendFriendRequest(
      { lookupToken: match.lookupToken },
      { auth: { uid: "alice" } }
    );
    expect(sent).toMatchObject({ displayName: "Bob" });
    expect(sent).not.toHaveProperty("targetUid");
    expect(sent).not.toHaveProperty("email");
    expect(getFirestoreValue("users/bob/incomingRequests/alice")).toMatchObject({
      toUserId: "bob",
      toEmail: "bob@example.com",
      toIdentifier: "@bob_handle",
    });

    await expect(
      SendFriendRequest(
        { lookupToken: match.lookupToken },
        { auth: { uid: "mallory" } }
      )
    ).rejects.toMatchObject({ code: "permission-denied" });
  });

  test("never lists addresses that only start with the query", async () => {
    for (const uid of ["ann", "anna", "annie"]) {
      addUserProfile(uid, {
        searchableEmail: `${uid}@example.com`,
        email: `${uid}@example.com`,
        visibility: "discoverable_by_exact_email",
        displayName: uid,
      });
    }
    for (const query of ["an", "ann", "ann@", "ann@example"]) {
      const result = await SearchPeople({ query }, { auth: { uid: "alice" } });
      expect(result.results).toEqual([]);
    }
    const exact = await SearchPeople(
      { query: "ann@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(exact.results.map((entry: any) => entry.identifier)).toEqual([
      "ann@example.com",
    ]);
  });

  test("does not list an account under an email it has not verified", async () => {
    addUserProfile("squatter", {
      searchableEmail: "ann@example.com",
      email: "ann@example.com",
      displayName: "Not Ann",
    });
    mockGetUser.mockResolvedValue({ emailVerified: false });

    const result = await SearchPeople(
      { query: "ann@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(result.results).toEqual([]);
  });

  test("applies one requester quota across different query prefixes", async () => {
    for (let index = 0; index < 30; index += 1) {
      await SearchPeople(
        { query: `prefix${index}` },
        { auth: { uid: "alice" } }
      );
    }
    await expect(
      SearchPeople({ query: "different" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });
});
