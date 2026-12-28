import {
  addUserProfile,
  getFirestoreValue,
  getRtdbValue,
  mockGetUser,
  resetHarness,
} from "./test_harness";
import * as handleCallables from "./handle_callables";

const CheckHandleAvailability =
  (handleCallables.CheckHandleAvailability as any).handler as any;
const ClaimHandle = (handleCallables.ClaimHandle as any).handler as any;

describe("handle callables", () => {
  beforeEach(() => {
    resetHarness();
    delete process.env.ENFORCE_APP_CHECK;
    delete process.env.FUNCTIONS_ENFORCE_APP_CHECK;
  });

  test("validates case-insensitive handles and permits availability checks before auth", async () => {
    const first = await CheckHandleAvailability({ handle: "  @Zap_User " }, {});
    expect(first).toMatchObject({
      available: true,
      handle: "zap_user",
      normalizedHandle: "zap_user",
    });

    await expect(
      CheckHandleAvailability({ handle: "ab" }, {})
    ).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(
      CheckHandleAvailability({ handle: "bad-name" }, {})
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("applies a separate availability check quota", async () => {
    for (let index = 0; index < 60; index += 1) {
      await CheckHandleAvailability({ handle: "checked_name" }, {});
    }
    await expect(
      CheckHandleAvailability({ handle: "another_name" }, {})
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("counts by the address Google saw, not one the caller sent", async () => {
    const check = (forwarded: string) =>
      CheckHandleAvailability(
        { handle: "checked_name" },
        {
          rawRequest: {
            headers: { "x-forwarded-for": `${forwarded}, 203.0.113.9` },
            ip: forwarded,
          },
        }
      );
    for (let index = 0; index < 60; index += 1) {
      await check(`198.51.100.${index}`);
    }
    await expect(check("198.51.100.99")).rejects.toMatchObject({
      code: "resource-exhausted",
    });
    expect(Object.keys(getRtdbValue("handle_availability_rate"))).toHaveLength(1);
  });

  test("claims and mirrors handle, name, and independent discovery setting", async () => {
    addUserProfile("alice", {
      searchableEmail: "alice@example.com",
      visibility: "hidden",
    });

    const result = await ClaimHandle(
      {
        handle: "@Alice_One",
        displayName: "Alice One",
        handleSearchEnabled: false,
      },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({ ok: true, handle: "alice_one" });
    expect(getFirestoreValue("handles/alice_one")).toMatchObject({
      uid: "alice",
      handle: "alice_one",
    });
    expect(getFirestoreValue("users/alice")).toMatchObject({
      searchableEmail: "alice@example.com",
      visibility: "hidden",
      handle: "alice_one",
      handleNormalized: "alice_one",
      displayName: "Alice One",
      handleSearchEnabled: false,
    });
    expect(getFirestoreValue("users/alice/public/profile")).toMatchObject({
      handle: "alice_one",
      handleSearchEnabled: false,
      displayName: "Alice One",
    });
    expect(getFirestoreValue("users/alice/public/profile").visibility).toBeUndefined();

    const taken = await CheckHandleAvailability(
      { handle: "ALICE_ONE" },
      {}
    );
    expect(taken.available).toBe(false);
  });

  test("rejects unauthenticated claims and allows a signed-in unverified account", async () => {
    await expect(
      ClaimHandle({ handle: "alice", displayName: "Alice" }, {})
    ).rejects.toMatchObject({ code: "unauthenticated" });

    const result = await ClaimHandle(
      { handle: "alice", displayName: "Alice" },
      {
        auth: {
          uid: "alice",
          token: {
            email_verified: false,
            firebase: { sign_in_provider: "password" },
          },
        },
      }
    );
    expect(result.ok).toBe(true);
    expect(getFirestoreValue("users/alice").handleSearchEnabled).toBe(true);
  });

  test("prevents simultaneous claims of the same normalized handle", async () => {
    const claims = await Promise.allSettled([
      ClaimHandle(
        { handle: "Quick_Name", displayName: "Alice" },
        { auth: { uid: "alice" } }
      ),
      ClaimHandle(
        { handle: "quick_name", displayName: "Bob" },
        { auth: { uid: "bob" } }
      ),
    ]);

    expect(claims.filter((claim) => claim.status === "fulfilled")).toHaveLength(1);
    expect(claims.filter((claim) => claim.status === "rejected")).toHaveLength(1);
    expect(getFirestoreValue("handles/quick_name").uid).toMatch(/^(alice|bob)$/);
  });

  test("atomically releases the old reservation on handle rename", async () => {
    await ClaimHandle(
      { handle: "first_name", displayName: "Alice" },
      { auth: { uid: "alice" } }
    );
    await ClaimHandle(
      { handle: "second_name" },
      { auth: { uid: "alice" } }
    );

    expect(getFirestoreValue("handles/first_name")).toBeUndefined();
    expect(getFirestoreValue("handles/second_name").uid).toBe("alice");
    expect(getFirestoreValue("users/alice").handle).toBe("second_name");
  });

  test("does not let another account rename to a claimed handle", async () => {
    await ClaimHandle(
      { handle: "claimed_name", displayName: "Alice" },
      { auth: { uid: "alice" } }
    );
    await expect(
      ClaimHandle(
        { handle: "claimed_name", displayName: "Bob" },
        { auth: { uid: "bob" } }
      )
    ).rejects.toMatchObject({ code: "already-exists" });
  });

  describe("unverified reservations", () => {
    const unverified = { email_verified: false };

    async function claimUnverified(uid: string, handle: string) {
      addUserProfile(uid, { displayName: uid });
      return ClaimHandle(
        { handle, displayName: uid },
        { auth: { uid, token: unverified } }
      );
    }

    afterEach(() => jest.useRealTimers());

    test("records whether the claimer was verified", async () => {
      await claimUnverified("squatter", "prime_name");
      expect(getFirestoreValue("handles/prime_name")).toMatchObject({
        uid: "squatter",
        verified: false,
      });
      addUserProfile("alice", { displayName: "Alice" });
      await ClaimHandle(
        { handle: "alice_name", displayName: "Alice" },
        { auth: { uid: "alice" } }
      );
      expect(getFirestoreValue("handles/alice_name").verified).toBe(true);
    });

    test("holds an unverified handle until the hold passes", async () => {
      await claimUnverified("squatter", "prime_name");
      mockGetUser.mockResolvedValue({ emailVerified: false });
      addUserProfile("bob", { displayName: "Bob" });
      await expect(
        ClaimHandle(
          { handle: "prime_name", displayName: "Bob" },
          { auth: { uid: "bob" } }
        )
      ).rejects.toMatchObject({ code: "already-exists" });
    });

    test("claiming the same handle again does not restart the hold", async () => {
      await claimUnverified("squatter", "prime_name");
      const first = getFirestoreValue("handles/prime_name").claimedAtMs;
      const later = Date.now() + handleCallables.UNVERIFIED_HOLD_MS - 1000;
      jest.useFakeTimers({ now: later, doNotFake: ["nextTick", "setImmediate"] });
      await claimUnverified("squatter", "prime_name");
      expect(getFirestoreValue("handles/prime_name").claimedAtMs).toBe(first);
    });

    test("releases a stale handle whose owner never verified", async () => {
      await claimUnverified("squatter", "prime_name");
      const later = Date.now() + handleCallables.UNVERIFIED_HOLD_MS + 1000;
      jest.useFakeTimers({ now: later, doNotFake: ["nextTick", "setImmediate"] });
      mockGetUser.mockResolvedValue({ emailVerified: false });

      const check = await CheckHandleAvailability(
        { handle: "prime_name" },
        { auth: { uid: "bob" } }
      );
      expect(check.available).toBe(true);

      addUserProfile("bob", { displayName: "Bob" });
      await ClaimHandle(
        { handle: "prime_name", displayName: "Bob" },
        { auth: { uid: "bob" } }
      );
      expect(getFirestoreValue("handles/prime_name")).toMatchObject({
        uid: "bob",
        verified: true,
      });
      expect(getFirestoreValue("users/squatter").handleNormalized).toBeNull();
      expect(
        getFirestoreValue("users/squatter/public/profile").handleNormalized
      ).toBeNull();
    });

    test("keeps a stale handle once its owner has verified", async () => {
      await claimUnverified("slow", "prime_name");
      const later = Date.now() + handleCallables.UNVERIFIED_HOLD_MS + 1000;
      jest.useFakeTimers({ now: later, doNotFake: ["nextTick", "setImmediate"] });
      mockGetUser.mockResolvedValue({ emailVerified: true });
      addUserProfile("bob", { displayName: "Bob" });
      await expect(
        ClaimHandle(
          { handle: "prime_name", displayName: "Bob" },
          { auth: { uid: "bob" } }
        )
      ).rejects.toMatchObject({ code: "already-exists" });
    });
  });
});
