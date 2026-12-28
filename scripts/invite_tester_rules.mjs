/** Address checks and batching for scripts/invite_testers.mjs. No I/O here, so they can be tested. */

/** Most invitations one run may send to signups that came from the public form. */
export const MAX_SIGNUP_BATCH = 25;

const STRICT_EMAIL = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;

/** Rejects markup, quotes, separators and control characters, which the public form accepts. */
export function isSafeEmail(value) {
  return typeof value === "string" && value.length <= 254 && STRICT_EMAIL.test(value);
}

export function escapeHtml(value) {
  const entities = { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" };
  return String(value).replace(/[&<>"']/g, (c) => entities[c]);
}

/** Splits entries ({ email, ... }) by whether the address is safe to print and mail. */
export function splitSignups(entries) {
  const safe = [];
  const rejected = [];
  for (const entry of entries) (isSafeEmail(entry.email) ? safe : rejected).push(entry);
  return { safe, rejected };
}

/**
 * Asks about each signup in turn. Nothing proves that a signup came from the
 * address's owner, so only an explicit "y" approves one; "q" stops asking.
 */
export async function approveSignups(entries, ask, max = MAX_SIGNUP_BATCH) {
  const approved = [];
  for (const [index, entry] of entries.entries()) {
    if (approved.length >= max) break;
    const answer = await ask(`  [${index + 1}/${entries.length}] Invite ${entry.email}? [y/N/q] `);
    const choice = answer.trim().toLowerCase();
    if (choice === "q") break;
    if (choice === "y" || choice === "yes") approved.push(entry);
  }
  return approved;
}
