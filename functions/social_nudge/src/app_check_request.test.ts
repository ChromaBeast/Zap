import { monitorAppCheckRequest } from "./app_check_request";

describe("monitorAppCheckRequest", () => {
  const previous = process.env.APP_CHECK_MODE;
  let warn: jest.SpyInstance;
  beforeEach(() => {
    warn = jest.spyOn(console, "warn").mockImplementation(() => undefined);
  });
  afterEach(() => {
    warn.mockRestore();
    if (previous === undefined) delete process.env.APP_CHECK_MODE;
    else process.env.APP_CHECK_MODE = previous;
  });

  test("does nothing when App Check is off", async () => {
    delete process.env.APP_CHECK_MODE;
    const verify = jest.fn();
    await monitorAppCheckRequest({ headers: {} }, "alphaSignup", verify);
    expect(verify).not.toHaveBeenCalled();
    expect(warn).not.toHaveBeenCalled();
  });

  test("logs a missing token in monitor mode without failing", async () => {
    process.env.APP_CHECK_MODE = "monitor";
    await expect(
      monitorAppCheckRequest({ headers: {} }, "alphaSignup", jest.fn())
    ).resolves.toBeUndefined();
    expect(warn).toHaveBeenCalledWith("app_check_missing", {
      endpoint: "alphaSignup",
    });
  });

  test("never rejects, even in enforce mode", async () => {
    process.env.APP_CHECK_MODE = "enforce";
    await expect(
      monitorAppCheckRequest({ headers: {} }, "alphaSignup", jest.fn())
    ).resolves.toBeUndefined();
  });

  test("verifies a present token and stays quiet when valid", async () => {
    process.env.APP_CHECK_MODE = "monitor";
    const verify = jest.fn().mockResolvedValue({});
    await monitorAppCheckRequest(
      { headers: { "x-firebase-appcheck": "tok" } },
      "alphaSignup",
      verify
    );
    expect(verify).toHaveBeenCalledWith("tok");
    expect(warn).not.toHaveBeenCalled();
  });

  test("logs an invalid token without failing", async () => {
    process.env.APP_CHECK_MODE = "monitor";
    const verify = jest.fn().mockRejectedValue(new Error("expired"));
    await expect(
      monitorAppCheckRequest(
        { headers: { "x-firebase-appcheck": "bad" } },
        "alphaSignup",
        verify
      )
    ).resolves.toBeUndefined();
    expect(warn).toHaveBeenCalledWith(
      "app_check_invalid",
      expect.objectContaining({ endpoint: "alphaSignup" })
    );
  });
});
