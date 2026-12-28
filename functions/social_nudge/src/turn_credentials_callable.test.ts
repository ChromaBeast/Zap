import { createHmac } from "crypto";
import { resetHarness, setRtdbValue, setSecretValue } from "./test_harness";
import * as turnCredentialsModule from "./turn_credentials_callable";

const GetTurnCredentials = (turnCredentialsModule.GetTurnCredentials as any)
  .handler;

describe("GetTurnCredentials callable", () => {
  beforeEach(() => {
    resetHarness();
    setSecretValue("Zap_Turn_secret", "test-turn-secret");
    jest.spyOn(Date, "now").mockReturnValue(1_700_000_000_000);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  test("rejects unauthenticated requests", async () => {
    await expect(GetTurnCredentials({}, {})).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("returns short-lived coturn REST credentials", async () => {
    const result = await GetTurnCredentials({}, { auth: { uid: "alice" } });

    const expectedExpiresAtSeconds = Math.floor(1_700_000_000_000 / 1000) + 3600;
    const expectedUsername = `${expectedExpiresAtSeconds}:alice`;
    const expectedCredential = createHmac("sha1", "test-turn-secret")
      .update(expectedUsername)
      .digest("base64");

    expect(result).toMatchObject({
      username: expectedUsername,
      credential: expectedCredential,
      ttlSeconds: 3600,
      expiresAt: expectedExpiresAtSeconds * 1000,
    });
    expect(result.username).toMatch(/^\d+:alice$/);
    expect(result.credential).toMatch(/^[A-Za-z0-9+/=]+$/);
  });

  test("rejects invalid ttl values", async () => {
    await expect(
      GetTurnCredentials(
        { ttlSeconds: 30 },
        { auth: { uid: "alice" } }
      )
    ).rejects.toMatchObject({
      code: "invalid-argument",
    });
  });

  test("caps long lifetimes at the maximum instead of failing", async () => {
    const result = await GetTurnCredentials(
      { ttlSeconds: 6 * 60 * 60 },
      { auth: { uid: "alice" } }
    );
    expect(result.ttlSeconds).toBe(turnCredentialsModule.MAX_TTL_SECONDS);
  });

  test("limits how many credentials one account can mint", async () => {
    for (let index = 0; index < turnCredentialsModule.RATE_MAX; index += 1) {
      await GetTurnCredentials({}, { auth: { uid: "alice" } });
    }
    await expect(
      GetTurnCredentials({}, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "resource-exhausted" });
    await expect(
      GetTurnCredentials({}, { auth: { uid: "bob" } })
    ).resolves.toMatchObject({ username: expect.stringMatching(/:bob$/) });
  });

  test("limits credentials per day as well", async () => {
    setRtdbValue("callable_rate/alice/turn_credentials/day", {
      windowStart: Date.now() - 60 * 60 * 1000,
      count: 200,
    });
    await expect(
      GetTurnCredentials({}, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });
});
