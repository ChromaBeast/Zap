import { HttpsError } from "firebase-functions/v2/https";

const MAX_KEY_LENGTH = 256;
/** Characters the Realtime Database forbids in a key, "/" included. */
const FORBIDDEN = /[/.#$[\]\u0000-\u001f\u007f]/;

/**
 * Checks that a caller-supplied id is one path segment, so that it cannot
 * name a nested record that the cleanup and access checks never look at.
 */
export function requireDatabaseKey(value: unknown, label: string): string {
  if (
    typeof value !== "string" ||
    value.length === 0 ||
    value.length > MAX_KEY_LENGTH ||
    FORBIDDEN.test(value)
  ) {
    throw new HttpsError("invalid-argument", `Invalid ${label}`);
  }
  return value;
}
