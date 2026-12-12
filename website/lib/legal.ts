/** Single source for the privacy policy date; also feeds the sitemap. Update when the policy text changes. */
export const PRIVACY_UPDATED_ISO = "2026-12-12";

export const PRIVACY_UPDATED_LABEL = new Date(`${PRIVACY_UPDATED_ISO}T00:00:00Z`).toLocaleDateString("en-US", {
  year: "numeric",
  month: "long",
  day: "numeric",
  timeZone: "UTC",
});
