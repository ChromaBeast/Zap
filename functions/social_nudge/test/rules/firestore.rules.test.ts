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
    await assertSucceeds(fs("alice").doc("users/alice")
      .set({ displayName: "A" }));
    await assertFails(fs("mallory").doc("users/alice")
      .set({ displayName: "A" }));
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
    await assertSucceeds(fs("alice").doc("users/alice")
      .update({ displayName: "B" }));
  });

  it("rejects an email that does not match the auth token", async () => {
    await assertFails(fs("alice").doc("users/alice")
      .set({ email: "someone-else@example.com" }));
    await assertSucceeds(fs("alice").doc("users/alice")
      .set({ email: "alice@example.com" }));
  });
});

describe("profile shape", () => {
  const verified = (uid: string) =>
    env.authenticatedContext(uid, {
      email: `${uid}@example.com`,
      email_verified: true,
    }).firestore();

  it("makes an email searchable only once it is verified", async () => {
    await assertFails(fs("alice").doc("users/alice")
      .set({ email: "alice@example.com", searchableEmail: "alice@example.com" }));
    await assertSucceeds(fs("alice").doc("users/alice")
      .set({ email: "alice@example.com", searchableEmail: null }));
    await assertSucceeds(verified("alice").doc("users/alice")
      .set({ email: "alice@example.com", searchableEmail: "alice@example.com" }));
  });

  it("rejects unknown fields and oversized values", async () => {
    await assertFails(fs("alice").doc("users/alice")
      .set({ displayName: "A", blob: "x" }));
    await assertFails(fs("alice").doc("users/alice")
      .set({ displayName: "x".repeat(101) }));
    await assertFails(fs("alice").doc("users/alice/public/profile")
      .set({ displayName: "A", bio: "x" }));
    await assertFails(fs("alice").doc("users/alice/public/profile")
      .set({ photoURL: "javascript:alert(1)" }));
    await assertSucceeds(fs("alice").doc("users/alice/public/profile")
      .set({ displayName: "A", photoURL: "https://lh3.googleusercontent.com/a/x=s96-c",
        acceptsInvites: true }));
  });

  it("still lets an older doc with a retired field be edited", async () => {
    await seed((db) => db.doc("users/alice").set({ legacy: 1 }));
    await assertSucceeds(fs("alice").doc("users/alice")
      .update({ displayName: "A" }));
    await assertFails(fs("alice").doc("users/alice").update({ legacy: 2 }));
  });
});

describe("profile pictures and dates", () => {
  const docs = ["users/alice", "users/alice/public/profile"];

  it("accepts the app's avatars and Google photos, not other hosts", async () => {
    for (const path of docs) {
      for (const photoURL of [
        null,
        "assets/avatars/avatar_robot.png?bg=purple",
        "https://lh3.googleusercontent.com/a/x=s96-c",
      ]) {
        await assertSucceeds(fs("alice").doc(path).set({ photoURL }));
      }
      for (const photoURL of [
        "https://attacker.example/x.png",
        "https://lh3.googleusercontent.com.attacker.example/x",
        "https://1.2.3.4.bc.googleusercontent.com/x",
        "http://lh3.googleusercontent.com/x",
        "assets/../x",
        `https://lh3.googleusercontent.com/${"x".repeat(2048)}`,
      ]) {
        await assertFails(fs("alice").doc(path).set({ photoURL }));
      }
    }
  });

  it("accepts only timestamps as dates", async () => {
    for (const path of docs) {
      await assertSucceeds(fs("alice").doc(path)
        .set({ displayName: "A", updatedAt: new Date() }));
      await assertFails(fs("alice").doc(path)
        .set({ displayName: "A", updatedAt: "x".repeat(1000) }));
      await assertFails(fs("alice").doc(path)
        .set({ updatedAt: { big: "x" } }, { merge: true }));
    }
    await assertFails(fs("alice").doc("users/alice").set({ createdAt: "x" }));
  });

  it("still lets a doc with an older picture and date be edited", async () => {
    for (const path of docs) {
      const photoURL = "https://old.example/me.png";
      await seed((db) => db.doc(path).set({ photoURL, updatedAt: 1 }));
      await assertSucceeds(fs("alice").doc(path)
        .set({ displayName: "B", photoURL }, { merge: true }));
      await assertFails(fs("alice").doc(path)
        .set({ photoURL: "https://old.example/2.png" }, { merge: true }));
    }
  });

  it("keeps the user doc, and its handle, from being deleted", async () => {
    await seed((db) => db.doc("users/alice").set({ handleNormalized: "a" }));
    await assertFails(fs("alice").doc("users/alice").delete());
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

describe("visibility values", () => {
  it("accepts the values the app and callables use", async () => {
    for (const visibility of [
      "discoverable_by_exact_email",
      "hidden",
      "friends_only",
    ]) {
      await assertSucceeds(fs("alice").doc("users/alice").set({ visibility }));
      await assertSucceeds(fs("alice").doc("users/alice/public/profile")
        .set({ visibility }));
    }
  });

  it("rejects any other value", async () => {
    for (const visibility of ["public", "everyone", "", "HIDDEN"]) {
      await assertFails(fs("alice").doc("users/alice").set({ visibility }));
      await assertFails(fs("alice").doc("users/alice/public/profile")
        .set({ visibility }));
    }
    await assertFails(fs("alice").doc("users/alice").set({ visibility: 1 }));
  });
});

describe("blockedUsers records", () => {
  const path = "users/alice/blockedUsers/bob";

  it("accepts the shape BlockUser writes", async () => {
    await assertSucceeds(fs("alice").doc(path).set({
      blockedUid: "bob",
      email: "bob@example.com",
      displayName: "Bob",
      blockedAt: new Date(),
    }));
  });

  it("rejects unknown keys, a mismatched uid and oversized values", async () => {
    await assertFails(fs("alice").doc(path).set({ note: "x" }));
    await assertFails(fs("alice").doc(path).set({ blockedUid: "eve" }));
    await assertFails(fs("alice").doc(path).set({ email: "e".repeat(321) }));
    await assertFails(fs("alice").doc(path).set({ displayName: "d".repeat(201) }));
    await assertFails(fs("alice").doc(path).set({ blockedAt: "yesterday" }));
  });

  it("stays owner-only, and owners can still unblock", async () => {
    await seed((db) => db.doc(path).set({ blockedUid: "bob" }));
    await assertFails(fs("mallory").doc(path).get());
    await assertFails(fs("bob").doc(path).delete());
    await assertSucceeds(fs("alice").doc(path).get());
    await assertSucceeds(fs("alice").doc(path).delete());
  });
});

describe("inviteRecords", () => {
  const path = "users/alice/inviteRecords/bob@example.com";
  const record = (over: Record<string, unknown> = {}) => ({
    email: "bob@example.com",
    normalizedEmail: "bob@example.com",
    status: "shared",
    inviteCount: 1,
    lastInvitedAt: new Date(),
    updatedAt: new Date(),
    ...over,
  });

  it("accepts the record the app writes, including a merge update", async () => {
    await assertSucceeds(fs("alice").doc(path).set(record()));
    await assertSucceeds(fs("alice").doc(path)
      .set({ inviteCount: 2, updatedAt: new Date() }, { merge: true }));
  });

  it("rejects unknown keys and oversized or mistyped values", async () => {
    await assertFails(fs("alice").doc(path).set(record({ blob: "x" })));
    await assertFails(fs("alice").doc(path).set(record({ email: "e".repeat(321) })));
    await assertFails(fs("alice").doc(path).set(record({ status: "s".repeat(41) })));
    await assertFails(fs("alice").doc(path).set(record({ inviteCount: -1 })));
    await assertFails(fs("alice").doc(path).set(record({ inviteCount: "1" })));
    await assertFails(fs("alice").doc(path).set(record({ updatedAt: "now" })));
  });

  it("rejects an oversized document id and other users", async () => {
    await assertFails(fs("alice")
      .doc(`users/alice/inviteRecords/${"a".repeat(321)}`).set(record()));
    await assertFails(fs("mallory").doc(path).set(record()));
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

describe("cancelling and rejecting friend requests", () => {
  const outgoing = "users/alice/outgoingRequests/bob";
  const incoming = "users/bob/incomingRequests/alice";
  const seedRequest = () => seed(async (db) => {
    await db.doc(outgoing).set({});
    await db.doc(incoming).set({});
  });

  it.each(["alice", "bob"])("lets %s delete both sides in a batch", async (uid) => {
    await seedRequest();
    const store = fs(uid);
    const batch = store.batch();
    batch.delete(store.doc(outgoing));
    batch.delete(store.doc(incoming));
    await assertSucceeds(batch.commit());
  });

  it("does not let the sender drop only its own copy", async () => {
    await seedRequest();
    await assertFails(fs("alice").doc(outgoing).delete());
    await assertSucceeds(fs("alice").doc(incoming).delete());
    await assertSucceeds(fs("alice").doc(outgoing).delete());
  });
});

describe("app_config", () => {
  it("is readable by signed-in users and never writable", async () => {
    await seed((db) => db.doc("app_config/x").set({ v: 1 }));
    await assertSucceeds(fs("alice").doc("app_config/x").get());
    await assertFails(fs("alice").doc("app_config/x").set({ v: 2 }));
  });
});
