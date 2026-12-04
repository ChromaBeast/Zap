import {
  assertFails,
  assertSucceeds,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import { createEnv } from "./env";

let env: RulesTestEnvironment;

beforeAll(async () => {
  env = await createEnv();
});
afterAll(async () => env.cleanup());
beforeEach(async () => env.clearFirestore());

const fs = (uid: string, email = `${uid}@example.com`) =>
  env.authenticatedContext(uid, { email }).firestore();

async function seed(fn: (db: any) => Promise<void>) {
  await env.withSecurityRulesDisabled(async (ctx) => fn(ctx.firestore()));
}

describe("users/{uid}", () => {
  it("lets owners create their profile and blocks others", async () => {
    await assertSucceeds(fs("alice").doc("users/alice").set({ name: "A" }));
    await assertFails(fs("mallory").doc("users/alice").set({ name: "A" }));
    await assertFails(env.unauthenticatedContext().firestore()
      .doc("users/alice").get());
  });

  it("rejects client-set handle identity on create", async () => {
    await assertFails(fs("alice").doc("users/alice")
      .set({ handle: "alice", handleNormalized: "alice" }));
  });

  it("rejects handle changes on update", async () => {
    await seed((db) => db.doc("users/alice").set({ handle: "a" }));
    await assertFails(fs("alice").doc("users/alice").update({ handle: "b" }));
    await assertSucceeds(fs("alice").doc("users/alice").update({ name: "B" }));
  });

  it("rejects an email that does not match the auth token", async () => {
    await assertFails(fs("alice").doc("users/alice")
      .set({ email: "someone-else@example.com" }));
    await assertSucceeds(fs("alice").doc("users/alice")
      .set({ email: "alice@example.com" }));
  });
});

describe("public profile visibility", () => {
  const profile = "users/alice/public/profile";

  it("hides hidden profiles from strangers", async () => {
    await seed(async (db) => {
      await db.doc("users/alice").set({ visibility: "hidden" });
      await db.doc(profile).set({ name: "A" });
    });
    await assertFails(fs("bob").doc(profile).get());
    await assertSucceeds(fs("alice").doc(profile).get());
  });

  it("shows hidden profiles to mutual friends only", async () => {
    await seed(async (db) => {
      await db.doc("users/alice").set({ visibility: "hidden" });
      await db.doc(profile).set({ name: "A" });
      await db.doc("users/alice/friends/bob").set({});
    });
    await assertFails(fs("bob").doc(profile).get());
    await seed((db) => db.doc("users/bob/friends/alice").set({}));
    await assertSucceeds(fs("bob").doc(profile).get());
  });

  it("keeps friends_only profiles from strangers", async () => {
    await seed(async (db) => {
      await db.doc("users/alice").set({ visibility: "friends_only" });
      await db.doc(profile).set({ name: "A" });
    });
    await assertFails(fs("bob").doc(profile).get());
    await seed(async (db) => {
      await db.doc("users/alice/friends/bob").set({});
      await db.doc("users/bob/friends/alice").set({});
    });
    await assertSucceeds(fs("bob").doc(profile).get());
  });

  it("opens a hidden profile to people it asked, not to people asking it", async () => {
    await seed(async (db) => {
      await db.doc("users/alice").set({ visibility: "hidden" });
      await db.doc(profile).set({ name: "A" });
      // mallory asked alice.
      await db.doc("users/alice/incomingRequests/mallory").set({});
      await db.doc("users/mallory/outgoingRequests/alice").set({});
    });
    await assertFails(fs("mallory").doc(profile).get());
    await seed(async (db) => {
      // alice asked bob.
      await db.doc("users/bob/incomingRequests/alice").set({});
      await db.doc("users/alice/outgoingRequests/bob").set({});
    });
    await assertSucceeds(fs("bob").doc(profile).get());
  });

  it("never stores an email on the public profile", async () => {
    await assertFails(fs("alice").doc(profile)
      .set({ displayName: "A", email: "alice@example.com" }));
    await assertFails(fs("alice").doc(profile)
      .set({ displayName: "A", searchableEmail: "alice@example.com" }));
    await assertSucceeds(fs("alice").doc(profile).set({ displayName: "A" }));
    await seed((db) => db.doc(profile).set({ email: "alice@example.com" }));
    await assertFails(fs("alice").doc(profile).set({ displayName: "B" },
      { merge: true }));
  });

  it("denies reads when either side blocked the other", async () => {
    await seed(async (db) => {
      await db.doc("users/alice").set({ visibility: "everyone" });
      await db.doc(profile).set({ name: "A" });
    });
    await assertSucceeds(fs("bob").doc(profile).get());
    await seed((db) => db.doc("users/alice/blockedUsers/bob").set({}));
    await assertFails(fs("bob").doc(profile).get());
  });
});

describe("friends and requests", () => {
  it("blocks client creation of friends and requests", async () => {
    await assertFails(fs("alice").doc("users/alice/friends/bob").set({}));
    await assertFails(fs("alice").doc("users/alice/incomingRequests/bob").set({}));
    await assertFails(fs("alice").doc("users/alice/outgoingRequests/bob").set({}));
  });

  it("only allows favourite/display fields to be updated", async () => {
    await seed((db) => db.doc("users/alice/friends/bob").set({ isFavorite: false }));
    await assertSucceeds(fs("alice").doc("users/alice/friends/bob")
      .update({ isFavorite: true }));
    await assertFails(fs("alice").doc("users/alice/friends/bob")
      .update({ role: "admin" }));
  });

  it("lets the friend remove their mirror entry", async () => {
    await seed((db) => db.doc("users/alice/friends/bob").set({}));
    await assertSucceeds(fs("bob").doc("users/alice/friends/bob").delete());
    await seed((db) => db.doc("users/alice/friends/bob").set({}));
    await assertFails(fs("mallory").doc("users/alice/friends/bob").delete());
  });
});

describe("app_config", () => {
  it("is readable by signed-in users and never writable", async () => {
    await seed((db) => db.doc("app_config/x").set({ v: 1 }));
    await assertSucceeds(fs("alice").doc("app_config/x").get());
    await assertFails(fs("alice").doc("app_config/x").set({ v: 2 }));
  });
});
