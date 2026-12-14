/** Single source for the privacy policy date; also feeds the sitemap. Update when the policy text changes. */
export const PRIVACY_UPDATED_ISO = "2026-12-14";

export const PRIVACY_UPDATED_LABEL = new Date(`${PRIVACY_UPDATED_ISO}T00:00:00Z`).toLocaleDateString("en-US", {
  year: "numeric",
  month: "long",
  day: "numeric",
  timeZone: "UTC",
});

/** Date shown on the terms, about, contact and grievance pages. */
export const LEGAL_UPDATED_ISO = "2026-12-14";
export const LEGAL_UPDATED_LABEL = new Date(`${LEGAL_UPDATED_ISO}T00:00:00Z`).toLocaleDateString("en-US", {
  year: "numeric",
  month: "long",
  day: "numeric",
  timeZone: "UTC",
});

export const OPERATOR = "Sheersh Jaiswal";
export const OPERATOR_PLACE = "New Delhi, India";
export const SUPPORT_EMAIL = "hello@sheershjaiswal.in";
