import { getRtdbValue, resetHarness, setRtdbValue } from "./test_harness";
import {
  endTransferSessionsBetween,
  sweepExpiredTransferData,
} from "./transfer_session_cleanup";

const now = 1_800_000_000_000;
const hour = 60 * 60 * 1000;

describe("sweepExpiredTransferData", () => {
  beforeEach(() => resetHarness());

  test("removes expired and over-age sessions but keeps live ones", async () => {
    setRtdbValue("transfer_sessions/alice/live", {
      recipientUid: "bob", createdAt: now - hour, expiresAt: now + hour,
    });
    setRtdbValue("transfer_sessions/alice/expired", {
      recipientUid: "bob", createdAt: now - 2 * hour, expiresAt: now - 1,
    });
    setRtdbValue("transfer_sessions/alice/ancient", {
      recipientUid: "bob", createdAt: now - 25 * hour, expiresAt: now + hour,
    });

    const result = await sweepExpiredTransferData(now);

    expect(result.sessions).toBe(2);
    expect(getRtdbValue("transfer_sessions/alice/live")).not.toBeNull();
    expect(getRtdbValue("transfer_sessions/alice/expired")).toBeFalsy();
    expect(getRtdbValue("transfer_sessions/alice/ancient")).toBeFalsy();
  });

  test("removes stale signaling, progress rows and discovery entries", async () => {
    setRtdbValue("signaling/bob/dev1/old", { ts: now - 2 * hour });
    setRtdbValue("signaling/bob/dev1/new", { ts: now - 1000 });
    setRtdbValue("transfers/alice/old", { updatedAt: now - 30 * hour });
    setRtdbValue("transfers/alice/new", { updatedAt: now - hour });
    setRtdbValue("discovery/hash/alice/dev1", { expiresAt: now - 1 });
    setRtdbValue("discovery/hash/bob/dev2", { expiresAt: now + 1000 });

    const result = await sweepExpiredTransferData(now);

    expect(result).toEqual({ sessions: 0, signaling: 1, transfers: 1, discovery: 1 });
    expect(getRtdbValue("signaling/bob/dev1/old")).toBeFalsy();
    expect(getRtdbValue("signaling/bob/dev1/new")).not.toBeNull();
    expect(getRtdbValue("transfers/alice/old")).toBeFalsy();
    expect(getRtdbValue("transfers/alice/new")).not.toBeNull();
    expect(getRtdbValue("discovery/hash/alice/dev1")).toBeFalsy();
    expect(getRtdbValue("discovery/hash/bob/dev2")).not.toBeNull();
  });
});

describe("endTransferSessionsBetween", () => {
  beforeEach(() => resetHarness());

  test("ends sessions in both directions and leaves other people's alone", async () => {
    setRtdbValue("transfer_sessions/alice/t1", { recipientUid: "bob" });
    setRtdbValue("transfer_sessions/bob/t2", { recipientUid: "alice" });
    setRtdbValue("transfer_sessions/alice/t3", { recipientUid: "carol" });

    expect(await endTransferSessionsBetween("alice", "bob")).toBe(2);
    expect(getRtdbValue("transfer_sessions/alice/t1")).toBeFalsy();
    expect(getRtdbValue("transfer_sessions/bob/t2")).toBeFalsy();
    expect(getRtdbValue("transfer_sessions/alice/t3")).not.toBeNull();
  });
});
