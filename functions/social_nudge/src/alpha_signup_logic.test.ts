import {
  alphaRateBucketId,
  alphaSignupDocId,
  normalizeAlphaEmail,
} from "./alpha_signup_logic";

describe("alpha signup logic", () => {
  it("normalizes valid emails", () => {
    expect(normalizeAlphaEmail("  Tester@Gmail.COM ")).toBe("tester@gmail.com");
  });

  it("rejects invalid input", () => {
    for (const bad of ["", "a", "a@b", "a b@c.com", 42, null, "x@y.c", "a".repeat(250) + "@b.com"]) {
      expect(normalizeAlphaEmail(bad)).toBeNull();
    }
  });

  it("derives stable ids", () => {
    expect(alphaSignupDocId("a@b.com")).toBe(alphaSignupDocId("a@b.com"));
    expect(alphaSignupDocId("a@b.com")).not.toBe(alphaSignupDocId("c@b.com"));
    expect(alphaRateBucketId("")).toBe(alphaRateBucketId("unknown"));
  });
});
