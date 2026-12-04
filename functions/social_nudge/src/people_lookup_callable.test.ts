import {
  addBlockedEdge,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  mockGetUser,
  resetHarness,
  setSecretValue,
} from "./test_harness";

import * as peopleLookupModule from "./people_lookup_callable";

const FindPeopleByEmail = (peopleLookupModule.FindPeopleByEmail as any).handler as any;

function seedLookupSecret(): void {
  setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
}

describe("people lookup callable", () => {
  beforeEach(() => {
    resetHarness();
    delete process.env.ENFORCE_APP_CHECK;
    delete process.env.FUNCTIONS_ENFORCE_APP_CHECK;
    seedLookupSecret();
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      FindPeopleByEmail(
        { email: "bob@example.com" },
        {} as { auth?: { uid: string } }
      )
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("rejects anonymous users", async () => {
    await expect(
      FindPeopleByEmail(
        { email: "bob@example.com" },
        {
          auth: {
            uid: "alice",
            token: {
              email_verified: false,
              firebase: { sign_in_provider: "anonymous" },
            },
          },
        }
      )
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "Please sign in with a verified email address to continue.",
    });
  });



  test("rejects invalid email input", async () => {
    await expect(
      FindPeopleByEmail(
        { email: "not-an-email" },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "invalid-argument",
    });
  });

  test("returns invite for unknown email", async () => {
    const result = await FindPeopleByEmail(
      { email: "new.person@example.com" },
      { auth: { uid: "alice" } }
    );

    expect(result).toEqual({
      status: "invite",
      canInvite: true,
      canRequest: false,
    });
  });

  test("returns a found user with tokenized metadata for non-self", async () => {
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "Bob@Example.com",
      displayName: "Bob",
      visibility: "discoverable_by_exact_email",
      acceptsInvites: false,
    });

    const result = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({
      status: "found",
      email: "bob@example.com",
      canInvite: true,
      canRequest: false,
      relationship: "eligible",
    });
    expect(typeof result.lookupToken).toBe("string");
    expect(result.uid).toBeUndefined();
    expect(result.displayName).toBeUndefined();
  });

  test("classifies self lookups separately", async () => {
    addUserProfile("alice", {
      searchableEmail: "alice@example.com",
      email: "alice@example.com",
      displayName: "Alice",
      visibility: "hidden",
    });

    const result = await FindPeopleByEmail(
      { email: "alice@example.com" },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({
      status: "found",
      uid: "alice",
      relationship: "self",
      visibility: "hidden",
      canInvite: true,
      canRequest: false,
    });
  });

  test("detects friend, outgoing, and incoming relationships", async () => {
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
    });
    addFriendEdge("alice", "bob");
    addOutgoingRequestEdge("alice", "bob");
    addIncomingRequestEdge("alice", "bob");

    const friendResult = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(friendResult.relationship).toBe("friend");

    resetHarness();
    seedLookupSecret();
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
    });
    addOutgoingRequestEdge("alice", "bob");

    const outgoingResult = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(outgoingResult.relationship).toBe("outgoing");

    resetHarness();
    seedLookupSecret();
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
    });
    addIncomingRequestEdge("alice", "bob");

    const incomingResult = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(incomingResult.relationship).toBe("incoming");
  });

  test("returns invite for hidden or blocked users", async () => {
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
      visibility: "hidden",
    });

    const hiddenResult = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(hiddenResult).toEqual({
      status: "invite",
      canInvite: true,
      canRequest: false,
    });

    resetHarness();
    seedLookupSecret();
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
    });
    addBlockedEdge("alice", "bob");

    const blockedResult = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(blockedResult).toEqual({
      status: "invite",
      canInvite: true,
      canRequest: false,
    });
  });

  test("does not confirm a friends_only account to a non-friend", async () => {
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
      visibility: "friends_only",
    });

    const stranger = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(stranger).toEqual({ status: "invite", canInvite: true, canRequest: false });

    addFriendEdge("alice", "bob");
    const friend = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(friend).toMatchObject({ status: "found", relationship: "friend" });
  });

  test("never matches an email its account has not verified", async () => {
    addUserProfile("squatter", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Not Bob",
    });
    mockGetUser.mockResolvedValue({ emailVerified: false });

    const result = await FindPeopleByEmail(
      { email: "bob@example.com" },
      { auth: { uid: "alice" } }
    );
    expect(result).toEqual({ status: "invite", canInvite: true, canRequest: false });
  });

  test("rate limits repeated lookups", async () => {
    addUserProfile("bob", {
      searchableEmail: "bob@example.com",
      email: "bob@example.com",
      displayName: "Bob",
    });

    for (let i = 0; i < 30; i += 1) {
      await FindPeopleByEmail(
        { email: "bob@example.com" },
        { auth: { uid: "alice" } }
      );
    }

    await expect(
      FindPeopleByEmail(
        { email: "bob@example.com" },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "resource-exhausted",
    });
  });
});
