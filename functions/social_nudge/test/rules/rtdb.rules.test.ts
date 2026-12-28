import {
  assertFails,
  assertSucceeds,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import { createEnv } from "./env";

let env: RulesTestEnvironment;

const now = Date.now();
const request = (over: Record<string, unknown> = {}) => ({
  senderId: "alice",
  senderName: "Alice",
  fileName: "a.txt",
  fileSize: 10,
  timestamp: now,
  status: "pending",
  ...over,
});

beforeAll(async () => {
  env = await createEnv();
});
afterAll(async () => env.cleanup());
beforeEach(async () => env.clearDatabase());

const db = (uid: string) => env.authenticatedContext(uid).database();

async function seed(path: string, value: unknown) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await ctx.database().ref(path).set(value);
  });
}

describe("presence", () => {
  const presence = { isOnline: true, lastSeen: now };

  it("lets a user write only their own presence", async () => {
    await assertSucceeds(db("alice").ref("presence/alice/d1").set(presence));
    await assertFails(db("mallory").ref("presence/alice/d1").set(presence));
  });

  it("requires a reciprocal friend mirror to read", async () => {
    await seed("presence/alice/d1", presence);
    await seed("users/bob/friends/alice", true);
    // One-sided mirror must not grant access.
    await assertFails(db("bob").ref("presence/alice").get());
    await seed("users/alice/friends/bob", true);
    await assertSucceeds(db("bob").ref("presence/alice").get());
  });

  it("accepts presence without lastSeen when status sharing is off", async () => {
    await assertSucceeds(db("alice").ref("presence/alice/d2")
      .set({ isOnline: false }));
  });

  it("rejects fields other than isOnline and lastSeen", async () => {
    await assertFails(db("alice").ref("presence/alice/d1")
      .set({ ...presence, note: "x".repeat(1000) }));
  });

  it("denies unauthenticated reads", async () => {
    await seed("presence/alice/d1", presence);
    await assertFails(env.unauthenticatedContext().database()
      .ref("presence/alice").get());
  });
});

describe("devices", () => {
  const device = "users/alice/devices/d1";
  const base = { name: "Pixel", os: "android", lastSeen: now, isOnline: true };
  // Everything the app writes under private, at realistic sizes.
  const priv = {
    ipAddress: "192.168.1.5",
    localNetworkPrefix: "192.168.1",
    fcmToken: "t".repeat(1000),
    sharingPort: 8080,
    sharedFileName: "f".repeat(255),
    lanDirectEnabled: true,
    lanDirectPort: 9000,
    lanDirectVersion: 1,
    lanDirectKey: "k".repeat(64),
  };

  it("accepts what the app writes, including clearing fields", async () => {
    await assertSucceeds(db("alice").ref(device).update(base));
    const ref = db("alice").ref(`${device}/private`);
    await assertSucceeds(ref.update({ ...priv, appRemovedAt: null }));
    await assertSucceeds(ref.update({ fcmToken: null, sharingPort: null,
      sharedFileName: null }));
    await assertSucceeds(ref.update({ lanDirectEnabled: false,
      lanDirectPort: null, lanDirectVersion: null, lanDirectKey: null }));
    await assertSucceeds(db("alice").ref(device)
      .update({ isOnline: false, lastSeen: now }));
    await assertSucceeds(db("alice").ref(device).remove());
  });

  it("rejects unknown, mistyped and oversized values", async () => {
    await db("alice").ref(device).update(base);
    const ref = db("alice").ref(`${device}/private`);
    await assertFails(ref.update({ junk: "x" }));
    await assertFails(ref.child("more").set("x"));
    await assertFails(ref.set("x".repeat(1000)));
    await assertFails(ref.update({ fcmToken: "x".repeat(4097) }));
    await assertFails(ref.update({ ipAddress: { a: 1 } }));
    await assertFails(ref.update({ lanDirectPort: "9000" }));
    await assertFails(db("alice").ref(device).update({ name: "n".repeat(513) }));
  });
});

describe("transfer_requests", () => {
  const path = "users/bob/transfer_requests/r1";

  it("blocks clients from creating requests", async () => {
    await assertFails(db("alice").ref(path).set(request()));
    await assertFails(db("bob").ref(path).set(request()));
  });

  it("lets only the recipient or sender read a request", async () => {
    await seed(path, request());
    await assertSucceeds(db("bob").ref(path).get());
    await assertSucceeds(db("alice").ref(path).get());
    await assertFails(db("mallory").ref(path).get());
  });

  it("lets the recipient accept a pending request with a device id", async () => {
    await seed(path, request());
    await assertSucceeds(db("bob").ref(path).update({
      status: "accepted",
      acceptedDeviceId: "dev1",
    }));
  });

  it("rejects accepting without an accepted device id", async () => {
    await seed(path, request());
    await assertFails(db("bob").ref(path).update({ status: "accepted" }));
  });

  it("lets the sender cancel but not accept", async () => {
    await seed(path, request());
    await assertFails(db("alice").ref(path).update({
      status: "accepted",
      acceptedDeviceId: "dev1",
    }));
    await assertSucceeds(db("alice").ref(path).update({ status: "cancelled" }));
  });

  it("rejects unknown fields added while accepting", async () => {
    await seed(path, request());
    await assertFails(db("bob").ref(path).update({
      status: "accepted",
      acceptedDeviceId: "dev1",
      padding: "x".repeat(1000),
    }));
  });

  describe("field limits", () => {
    const accept = { status: "accepted", acceptedDeviceId: "dev1" };
    const file = { fileName: "a.txt", fileSize: 3 };

    it("caps senderName and fileName at 255 characters", async () => {
      await seed(path, request({ senderName: "n".repeat(256) }));
      await assertFails(db("bob").ref(path).update({
        ...accept,
        senderName: "n".repeat(256),
      }));
      await seed(path, request({ senderName: "n".repeat(255) }));
      await assertSucceeds(db("bob").ref(path).update({
        ...accept,
        senderName: "n".repeat(255),
      }));
      await seed(path, request({ fileName: "f".repeat(256) }));
      await assertFails(db("bob").ref(path).update({
        ...accept,
        fileName: "f".repeat(256),
      }));
    });

    it("caps device ids and transfer ids at 256 characters", async () => {
      await seed(path, request({ senderTransferId: "t".repeat(257) }));
      await assertFails(db("bob").ref(path).update({
        ...accept,
        senderTransferId: "t".repeat(257),
      }));
      await seed(path, request());
      await assertFails(db("bob").ref(path).update({
        status: "accepted",
        acceptedDeviceId: "d".repeat(257),
      }));
    });

    it("accepts a well-formed files list", async () => {
      const files = [
        { ...file, relativePath: "dir/a.txt", sha256: "ab", senderTransferId: "t1" },
        file,
      ];
      await seed(path, request({ files, fileCount: 2, totalSize: 6 }));
      await assertSucceeds(db("bob").ref(path).update({ ...accept, files }));
    });

    it("rejects malformed file entries", async () => {
      const bad = async (files: unknown) => {
        await seed(path, request());
        await assertFails(db("bob").ref(path).update({ ...accept, files }));
      };
      await bad([{ ...file, extra: "x" }]);
      await bad([{ fileSize: 3 }]);
      await bad([{ fileName: "", fileSize: 3 }]);
      await bad([{ fileName: "f".repeat(256), fileSize: 3 }]);
      await bad([{ fileName: "a", fileSize: -1 }]);
      await bad([{ fileName: "a", fileSize: 2147483649 }]);
      await bad([{ ...file, relativePath: "p".repeat(2049) }]);
      await bad([{ ...file, sha256: "h".repeat(129) }]);
    });

    it("rejects more than 50 files", async () => {
      await seed(path, request());
      await assertSucceeds(db("bob").ref(path).update({
        ...accept,
        files: Array.from({ length: 50 }, () => file),
      }));
      await seed(path, request());
      await assertFails(db("bob").ref(path).update({
        ...accept,
        files: Array.from({ length: 51 }, () => file),
      }));
    });

    it("bounds fileCount and totalSize", async () => {
      await seed(path, request());
      await assertFails(db("bob").ref(path).update({ ...accept, fileCount: 51 }));
      await assertFails(db("bob").ref(path).update({
        ...accept,
        totalSize: 2147483649,
      }));
      await assertSucceeds(db("bob").ref(path).update({
        ...accept,
        fileCount: 50,
        totalSize: 100,
      }));
    });
  });

  it("accepts only numbers as claim and expiry times", async () => {
    await seed(path, request());
    for (const key of ["claimedAt", "expiresAt"]) {
      for (const value of ["x".repeat(1000), { big: "x" }]) {
        await assertFails(db("alice").ref(path)
          .update({ status: "cancelled", [key]: value }));
      }
    }
    await assertSucceeds(db("alice").ref(path)
      .update({ status: "cancelled", expiresAt: now }));
  });

  it("forbids transitions out of a non-pending status", async () => {
    await seed(path, request({ status: "rejected" }));
    await assertFails(db("bob").ref(path).update({
      status: "accepted",
      acceptedDeviceId: "dev1",
    }));
  });

  it("forbids tampering with immutable request fields", async () => {
    await seed(path, request());
    await assertFails(db("bob").ref(path).update({
      status: "rejected",
      fileSize: 1,
    }));
  });

  it("lets either party delete the request", async () => {
    await seed(path, request());
    await assertFails(db("mallory").ref(path).remove());
    await assertSucceeds(db("alice").ref(path).remove());
  });
});

describe("transfer_sessions and signaling", () => {
  const session = {
    recipientUid: "bob",
    createdAt: now,
    expiresAt: now + 60000,
    status: "pending",
  };
  const offer = (over: Record<string, unknown> = {}) => ({
    type: "offer",
    sdpType: "offer",
    sdp: "v=0",
    senderId: "alice",
    senderDeviceId: "d1",
    transferId: "t1",
    ts: now,
    ...over,
  });

  it("denies all client writes to sessions", async () => {
    await assertFails(db("alice").ref("transfer_sessions/alice/t1").set(session));
  });

  it("limits session reads to sender and recipient", async () => {
    await seed("transfer_sessions/alice/t1", session);
    await assertSucceeds(db("alice").ref("transfer_sessions/alice/t1").get());
    await assertSucceeds(db("bob").ref("transfer_sessions/alice/t1").get());
    await assertFails(db("mallory").ref("transfer_sessions/alice/t1").get());
  });

  it("lets a session sender post signaling to the recipient inbox", async () => {
    await seed("transfer_sessions/alice/t1", session);
    await assertSucceeds(db("alice").ref("signaling/bob/dev1/m1").set(offer()));
  });

  it("rejects signaling without a matching session", async () => {
    await assertFails(db("alice").ref("signaling/bob/dev1/m1").set(offer()));
    await seed("transfer_sessions/alice/t1", session);
    await assertFails(db("mallory").ref("signaling/bob/dev1/m1")
      .set(offer({ senderId: "mallory" })));
  });

  it("rejects spoofed senderId and oversized sdp", async () => {
    await seed("transfer_sessions/alice/t1", session);
    await assertFails(db("alice").ref("signaling/bob/dev1/m1")
      .set(offer({ senderId: "bob" })));
    await assertFails(db("alice").ref("signaling/bob/dev1/m2")
      .set(offer({ sdp: "x".repeat(200001) })));
  });

  it("rejects signaling once the session has expired", async () => {
    await seed("transfer_sessions/alice/t1", { ...session, expiresAt: now - 1 });
    await assertFails(db("alice").ref("signaling/bob/dev1/m1").set(offer()));
    await assertFails(db("bob").ref("signaling/alice/dev1/m1")
      .set(offer({ senderId: "bob", type: "answer", sdpType: "answer" })));
  });

  it("rejects extra fields that bypass the size limits", async () => {
    await seed("transfer_sessions/alice/t1", session);
    await assertFails(db("alice").ref("signaling/bob/dev1/m1")
      .set(offer({ padding: "x".repeat(1000) })));
  });

  const candidate = (over: Record<string, unknown> = {}) => ({
    type: "candidate",
    candidate: "candidate:1 1 udp 1 10.0.0.1 9 typ host",
    sdpMid: "0",
    sdpMLineIndex: 0,
    senderId: "alice",
    senderDeviceId: "d1",
    transferId: "t1",
    ts: now,
    ...over,
  });

  it("accepts the offer and candidate the app sends", async () => {
    await seed("transfer_sessions/alice/t1", session);
    await assertSucceeds(db("alice").ref("signaling/bob/dev1/m1").set(offer({
      sdp: "v=0\r\n".repeat(2000),
      supportsCandidateBatching: true,
      supportsNegotiatedDc: true,
      transferFeatures: "trailerHash,gzipStream,lanFastPath",
    })));
    await assertSucceeds(db("alice").ref("signaling/bob/dev1/m2")
      .set(candidate()));
    await assertSucceeds(db("alice").ref("signaling/bob/dev1/m3")
      .set(candidate({ sdpMid: null, sdpMLineIndex: null })));
  });

  it("caps fields that a message type does not use", async () => {
    await seed("transfer_sessions/alice/t1", session);
    for (const over of [
      { sdp: "x".repeat(200001) },
      { sdp: { nested: "x" } },
      { sdpType: "x".repeat(33) },
      { candidates: "x".repeat(1000) },
      { sdpMid: { nested: "x" } },
    ]) {
      await assertFails(db("alice").ref("signaling/bob/dev1/m1")
        .set(candidate(over)));
    }
    await assertFails(db("alice").ref("signaling/bob/dev1/m1")
      .set(offer({ candidate: "x".repeat(4097) })));
  });

  it("allows a clock that is hours off but not a far-future ts", async () => {
    await seed("transfer_sessions/alice/t1", session);
    await assertSucceeds(db("alice").ref("signaling/bob/dev1/m1")
      .set(offer({ ts: Date.now() + 12 * 60 * 60 * 1000 })));
    await assertFails(db("alice").ref("signaling/bob/dev1/m2")
      .set(offer({ ts: Date.now() + 48 * 60 * 60 * 1000 })));
  });

  it("does not follow a slash in transferId into a nested session", async () => {
    await seed("transfer_sessions/alice/a/b", session);
    await assertFails(db("alice").ref("signaling/bob/dev1/m1")
      .set(offer({ transferId: "a/b" })));
  });

  it("caps the number of candidates in one batch", async () => {
    await seed("transfer_sessions/alice/t1", session);
    const batch = (count: number) => ({
      type: "candidate_batch",
      senderId: "alice",
      senderDeviceId: "d1",
      transferId: "t1",
      ts: now,
      candidates: Array.from({ length: count }, () => ({
        candidate: "candidate:1 1 udp 1 10.0.0.1 9 typ host",
        sdpMid: "0",
        sdpMLineIndex: 0,
      })),
    });
    await assertSucceeds(db("alice").ref("signaling/bob/dev1/m1").set(batch(20)));
    await assertFails(db("alice").ref("signaling/bob/dev1/m2").set(batch(33)));
  });

  it("lets only the inbox owner read it", async () => {
    await seed("signaling/bob/dev1/m1", offer());
    await assertSucceeds(db("bob").ref("signaling/bob").get());
    await assertFails(db("alice").ref("signaling/bob").get());
  });
});

describe("transfers", () => {
  const record = {
    recipientUid: "bob",
    fileName: "a.txt",
    fileSize: 10,
    progress: 0,
    status: "pending",
  };

  it("lets the recipient update progress but not the file details", async () => {
    await seed("transfers/alice/t1", record);
    await assertSucceeds(db("bob").ref("transfers/alice/t1")
      .update({ progress: 0.5, receiverState: "transferring", updatedAt: now }));
    await assertFails(db("bob").ref("transfers/alice/t1")
      .update({ fileName: "evil.exe" }));
    await assertFails(db("bob").ref("transfers/alice/t1").set(record));
    await assertFails(db("bob").ref("transfers/alice/t1").remove());
    await assertFails(db("mallory").ref("transfers/alice/t1")
      .update({ progress: 1 }));
  });

  it("lets the recipient write only the state values the app uses", async () => {
    await seed("transfers/alice/t1", record);
    await assertSucceeds(db("bob").ref("transfers/alice/t1").update({
      status: "done",
      stage: "completed",
      receiverState: "completed",
      senderState: "completed",
      retentionUntil: Date.now() + 2 * 60 * 1000,
    }));
    await assertFails(db("bob").ref("transfers/alice/t1")
      .update({ status: "hacked" }));
    await assertFails(db("bob").ref("transfers/alice/t1")
      .update({ stage: "completed-ish" }));
    await assertFails(db("bob").ref("transfers/alice/t1")
      .update({ receiverState: "whatever" }));
  });

  it("caps how far the recipient can push retention", async () => {
    await seed("transfers/alice/t1", record);
    await assertFails(db("bob").ref("transfers/alice/t1")
      .update({ retentionUntil: Date.now() + 30 * 24 * 60 * 60 * 1000 }));
    await assertSucceeds(db("alice").ref("transfers/alice/t1")
      .update({ retentionUntil: Date.now() + 30 * 24 * 60 * 60 * 1000 }));
  });

  it("lets the sender write and remove its own record", async () => {
    await assertSucceeds(db("alice").ref("transfers/alice/t1").set(record));
    await assertSucceeds(db("alice").ref("transfers/alice/t1")
      .update({ terminalDetail: "x".repeat(600) }));
    await assertSucceeds(db("alice").ref("transfers/alice/t1").remove());
  });
});

describe("transfers record shape", () => {
  const path = "transfers/alice/t1";
  const stamp = { ".sv": "timestamp" };
  // createProgressNode: TransferRuntimeSnapshot.toJson plus the timestamps.
  const node = {
    fileName: "a.txt",
    fileSize: 10,
    recipientUid: "bob",
    progress: 0,
    status: "pending",
    stage: "pending",
    startedAt: stamp,
    updatedAt: stamp,
    bytesTransferred: 0,
    totalBytes: 10,
    senderState: "pending",
    receiverState: "pending",
    routeKind: "unknown",
    connectionSubtype: "unknown",
    fallbackUsed: false,
    fallbackChain: ["webrtc_direct", "webrtc_relay"],
    setupLatencyMs: 12,
    authorizationMode: "unknown",
    identityVerificationState: "unknown",
    encryptionMode: "unknown",
    tuningProfile: "unknown",
  };

  it("accepts every write the sender's app makes", async () => {
    const ref = db("alice").ref(path);
    await assertSucceeds(ref.set(node));
    await assertSucceeds(ref.update({
      stage: "connecting", status: "pending", senderState: "connecting",
      routeKind: "remote", connectionSubtype: "webrtc_direct",
      fallbackUsed: true, fallbackChain: ["webrtc_direct"],
      setupLatencyMs: 40, authorizationMode: "friends",
      identityVerificationState: "verified", verificationDetail: "ok",
      encryptionMode: "app_layer", tuningProfile: "balanced", updatedAt: stamp,
    }));
    await assertSucceeds(ref.update({
      progress: 0.5, status: "transferring", stage: "transferring",
      bytesTransferred: 5, totalBytes: 10, currentSpeedBps: 1.5,
      averageSpeedBps: 1.5, estimatedSecondsRemaining: 3, percentComplete: 50,
      averageThroughputKbps: 0.1, senderState: "transferring", updatedAt: stamp,
    }));
    await assertSucceeds(ref.update({
      progress: 1, status: "done", stage: "completed",
      receiverState: "completed", senderState: "completed", completedAt: stamp,
      completionReason: "skipped", terminalDetail: "x".repeat(2000),
      updatedAt: stamp, retentionUntil: Date.now() + 60000,
    }));
    await assertSucceeds(ref.update({
      status: "failed", stage: "failed", senderState: "failed",
      receiverState: "failed", failureReason: "x".repeat(5000),
      cancelledBy: "sender", updatedAt: stamp,
      retentionUntil: Date.now() + 60000,
    }));
  });

  it("rejects unknown, mistyped and oversized fields from the sender", async () => {
    const ref = db("alice").ref(path);
    for (const over of [
      { junk: "x" },
      { fileName: "x".repeat(1025) },
      { status: "x".repeat(65) },
      { status: { nested: "x" } },
      { failureReason: "x".repeat(10001) },
      { totalBytes: "10" },
      { fallbackChain: "x".repeat(1000) },
      { fallbackChain: Array.from({ length: 21 }, () => "a") },
      { routeKind: "x".repeat(65) },
      { updatedAt: Date.now() + 24 * 60 * 60 * 1000 },
      { startedAt: Date.now() + 24 * 60 * 60 * 1000 },
    ]) {
      await assertFails(ref.set({ ...node, ...over }));
    }
    await assertFails(db("alice").ref(`transfers/alice/${"i".repeat(257)}`)
      .set(node));
  });

  it("keeps the recipient from dating a record into the future", async () => {
    await seed(path, { recipientUid: "bob" });
    await assertSucceeds(db("bob").ref(path).update({ updatedAt: stamp }));
    await assertFails(db("bob").ref(path)
      .update({ updatedAt: Date.now() + 24 * 60 * 60 * 1000 }));
  });
});

describe("server-only nodes", () => {
  it("keeps rate-limit counters closed to clients", async () => {
    for (const node of [
      "callable_rate/alice/x/minute",
      "people_lookup_rate/alice",
      "handle_availability_rate/abc",
    ]) {
      await seed(node, { count: 1 });
      await assertFails(db("alice").ref(node).get());
      await assertFails(db("alice").ref(node).set({ count: 0 }));
    }
  });

  it("keeps the retired discovery node closed", async () => {
    await assertFails(db("alice").ref("discovery/h/alice/d1").get());
    await assertFails(db("alice").ref("discovery/h/alice/d1")
      .set({ uid: "alice" }));
  });

  it.each(["transfer_request_rate", "nearby_rate", "nearby_audit"])(
    "denies client access to %s",
    async (node) => {
      await assertFails(db("alice").ref(node).get());
      await assertFails(db("alice").ref(node).set({ x: 1 }));
    }
  );
});
