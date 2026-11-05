import { requireAppCheckWhenEnforced, appCheckMode } from "./auth_guard";

jest.mock("firebase-functions/v2/https", () => ({
  HttpsError: class HttpsError extends Error {
    constructor(public code: string, message: string) {
      super(message);
    }
  },
}));

const withToken: any = { app: { appId: "1:1:android:abc" }, auth: { uid: "u" } };
const withoutToken: any = { auth: { uid: "u" } };

describe("requireAppCheckWhenEnforced", () => {
  const original = process.env.APP_CHECK_MODE;
  afterEach(() => {
    if (original === undefined) delete process.env.APP_CHECK_MODE;
    else process.env.APP_CHECK_MODE = original;
    jest.restoreAllMocks();
  });

  it("defaults to off and ignores unknown values", () => {
    delete process.env.APP_CHECK_MODE;
    expect(appCheckMode()).toBe("off");
    process.env.APP_CHECK_MODE = "bogus";
    expect(appCheckMode()).toBe("off");
    expect(() => requireAppCheckWhenEnforced(withoutToken)).not.toThrow();
  });

  it("logs but allows tokenless callers in monitor mode", () => {
    process.env.APP_CHECK_MODE = "monitor";
    const warn = jest.spyOn(console, "warn").mockImplementation(() => {});
    expect(() => requireAppCheckWhenEnforced(withoutToken)).not.toThrow();
    expect(warn).toHaveBeenCalledWith("app_check_missing", { uid: "u" });
  });

  it("rejects tokenless callers in enforce mode", () => {
    process.env.APP_CHECK_MODE = "enforce";
    expect(() => requireAppCheckWhenEnforced(withoutToken)).toThrow(
      /App verification failed/
    );
  });

  it("allows callers with a token in every mode", () => {
    for (const mode of ["off", "monitor", "enforce"]) {
      process.env.APP_CHECK_MODE = mode;
      expect(() => requireAppCheckWhenEnforced(withToken)).not.toThrow();
    }
  });
});
