import {
  addUserProfile,
  getFirestoreValue,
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
});
