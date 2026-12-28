import {
  alphaClientAddress,
  alphaRateBucketId,
  alphaSignupDocId,
  isVouchedByProxy,
  normalizeAlphaEmail,
} from "./alpha_signup_logic";

describe("alpha signup logic", () => {
  it("normalizes valid emails", () => {
    expect(normalizeAlphaEmail("  Tester@Gmail.COM ")).toBe("tester@gmail.com");
  });

  it("rejects invalid input", () => {
    for (const bad of ["", "a", "a@b", "a b@c.com", 42, null, "x@y.c", "a\u001b[31m@b.com", "a@b\u0007.com", "a".repeat(250) + "@b.com"]) {
      expect(normalizeAlphaEmail(bad)).toBeNull();
    }
  });

  it("derives stable ids", () => {
    expect(alphaSignupDocId("a@b.com")).toBe(alphaSignupDocId("a@b.com"));
    expect(alphaSignupDocId("a@b.com")).not.toBe(alphaSignupDocId("c@b.com"));
    expect(alphaRateBucketId("")).toBe(alphaRateBucketId("unknown"));
  });

  it("keys the limit on the last forwarded hop, not the caller's first entry", () => {
    const headers = { "x-forwarded-for": "1.1.1.1, 2.2.2.2, 203.0.113.9" };
    expect(alphaClientAddress(headers, "10.0.0.1", undefined)).toBe("203.0.113.9");
    expect(alphaClientAddress({}, "10.0.0.1", undefined)).toBe("10.0.0.1");
  });

  it("gives one IPv6 /64 a single bucket", () => {
    expect(alphaRateBucketId("2001:db8:1:2::1"))
      .toBe(alphaRateBucketId("2001:db8:1:2:ffff::9"));
    expect(alphaRateBucketId("2001:db8:1:2::1"))
      .not.toBe(alphaRateBucketId("2001:db8:1:3::1"));
    expect(alphaRateBucketId("203.0.113.9"))
      .not.toBe(alphaRateBucketId("203.0.113.10"));
  });

  it("recognises the website's proxy only by the configured secret", () => {
    const headers = { "x-zap-proxy-secret": "s3cret" };
    expect(isVouchedByProxy(headers, "s3cret")).toBe(true);
    expect(isVouchedByProxy(headers, "other")).toBe(false);
    expect(isVouchedByProxy(headers, undefined)).toBe(false);
    expect(isVouchedByProxy({}, "s3cret")).toBe(false);
  });

  it("trusts the website's visitor address only with the proxy secret", () => {
    const headers = {
      "x-forwarded-for": "198.51.100.7",
      "x-zap-client-ip": "203.0.113.20",
      "x-zap-proxy-secret": "s3cret",
    };
    expect(alphaClientAddress(headers, undefined, "s3cret")).toBe("203.0.113.20");
    expect(alphaClientAddress(headers, undefined, "other")).toBe("198.51.100.7");
    expect(alphaClientAddress(headers, undefined, undefined)).toBe("198.51.100.7");
  });
});
