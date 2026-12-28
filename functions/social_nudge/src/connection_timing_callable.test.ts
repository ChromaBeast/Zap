import { getRtdbValue, resetHarness, setRtdbValue, setSecretValue } from "./test_harness";
import * as timingModule from "./connection_timing_callable";

const ReportConnectionTiming = (timingModule.ReportConnectionTiming as any)
  .handler;
const verifiedAuth = {
  auth: { uid: "alice", token: { email_verified: true } },
};
const report = {
  outcome: "success",
  route: "relay",
  network: "cellular",
  platform: "windows",
  total_ms: 4200,
  turn_fetch_ms: 900,
  turn_deadline_missed: true,
  watchdog_fired: true,
  ice_restarts: 1,
};

describe("ReportConnectionTiming callable", () => {
  let fetchMock: jest.Mock;

  beforeEach(() => {
    resetHarness();
    setSecretValue("POST_HOG_API_KEY", "phc_test");
    fetchMock = jest.fn().mockResolvedValue({ ok: true });
    (global as any).fetch = fetchMock;
  });

  test("rejects unauthenticated requests", async () => {
    await expect(ReportConnectionTiming(report, {})).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("forwards only whitelisted anonymous fields to PostHog", async () => {
    const result = await ReportConnectionTiming(
      { ...report, email: "a@b.c", remoteDeviceId: "peer", total_ms: 999999 },
      verifiedAuth
    );

    expect(result).toEqual({ accepted: true });
    const body = JSON.parse(fetchMock.mock.calls[0][1].body);
    expect(body.api_key).toBe("phc_test");
    expect(body.event).toBe("connect_timing");
    expect(body.distinct_id).toBe("zap-anonymous");
    expect(body.properties).toMatchObject({
      outcome: "success",
      route: "relay",
      total_ms: 120000,
      turn_deadline_missed: true,
      $process_person_profile: false,
    });
    expect(body.properties.email).toBeUndefined();
    expect(body.properties.remoteDeviceId).toBeUndefined();
  });

  test("rejects a report without a valid outcome", async () => {
    await expect(
      ReportConnectionTiming({ outcome: "weird" }, verifiedAuth)
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("returns accepted false when PostHog is unreachable", async () => {
    fetchMock.mockRejectedValue(new Error("network"));
    await expect(
      ReportConnectionTiming(report, verifiedAuth)
    ).resolves.toEqual({ accepted: false });
  });

  test("touches neither database nor PostHog in the emulator", async () => {
    process.env.FUNCTIONS_EMULATOR = "true";
    try {
      await expect(
        ReportConnectionTiming(report, verifiedAuth)
      ).resolves.toEqual({ accepted: false });
    } finally {
      delete process.env.FUNCTIONS_EMULATOR;
    }
    expect(getRtdbValue("callable_rate")).toBeUndefined();
    expect(fetchMock).not.toHaveBeenCalled();
  });

  test("rate limits a single user", async () => {
    for (let i = 0; i < 60; i++) {
      await ReportConnectionTiming(report, verifiedAuth);
    }
    await expect(
      ReportConnectionTiming(report, verifiedAuth)
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("counts in the database, so every instance shares the daily limit", async () => {
    setRtdbValue("callable_rate/alice/connection_timing/day", {
      windowStart: Date.now() - 60 * 60 * 1000,
      count: 1000,
    });
    await expect(
      ReportConnectionTiming(report, verifiedAuth)
    ).rejects.toMatchObject({ code: "resource-exhausted" });
    expect(fetchMock).not.toHaveBeenCalled();
  });
});
