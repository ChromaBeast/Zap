import { resetHarness } from "./test_harness";

const index = require("./index");

const verifiedAlice = {
  auth: { uid: "alice", token: { email_verified: true } },
};

describe("App Check coverage", () => {
  const previous = process.env.APP_CHECK_MODE;
  beforeEach(() => {
    resetHarness();
    process.env.APP_CHECK_MODE = "enforce";
  });
  afterAll(() => {
    if (previous === undefined) delete process.env.APP_CHECK_MODE;
    else process.env.APP_CHECK_MODE = previous;
  });

  test.each([
    "SocialNudge",
    "CreateTransferSession",
    "KeepTransferSessionAlive",
    "CancelTransferSession",
    "GetTurnCredentials",
    "ReportConnectionTiming",
    "GetNetworkHint",
    "CreateTransferRequest",
    "RespondTransferRequest",
    "RemoveFriend",
    "BlockUser",
  ])("%s rejects callers without App Check when enforced", async (name) => {
    await expect(
      index[name].handler({ transferId: "t1" }, verifiedAlice),
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: expect.stringContaining("App verification"),
    });
  });
});
