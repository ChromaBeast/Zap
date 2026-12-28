// Run: node --test test/scripts/invite_tester_rules_test.mjs
import assert from "node:assert/strict";
import { test } from "node:test";

import { approveSignups, escapeHtml, isSafeEmail, splitSignups } from "../../scripts/invite_tester_rules.mjs";

test("accepts ordinary addresses only", () => {
  assert.ok(isSafeEmail("first.last+zap@mail.example.com"));
  for (const bad of [
    "<b>x</b>@example.com",
    '"a"@example.com',
    "a,b@example.com",
    "\u001b[2Ja@example.com",
    "\u009b2Ja@example.com",
    "a@example.com\n",
    `${"a".repeat(250)}@example.com`,
    undefined,
    ["a@example.com"],
  ]) {
    assert.equal(isSafeEmail(bad), false, JSON.stringify(bad));
  }
});

test("escapes HTML", () => {
  assert.equal(escapeHtml(`<a href="x">&'`), "&lt;a href=&quot;x&quot;&gt;&amp;&#39;");
});

test("separates unsafe signups", () => {
  const good = { email: "a@example.com" };
  const bad = { email: "<i>@example.com" };
  assert.deepEqual(splitSignups([bad, good]), { safe: [good], rejected: [bad] });
});

const entries = ["a", "b", "c", "d"].map((n) => ({ email: `${n}@example.com` }));
const answering = (answers) => async () => answers.shift();

test("only an explicit yes approves a signup", async () => {
  const approved = await approveSignups(entries, answering(["", "y", "n", " YES "]));
  assert.deepEqual(approved, [entries[1], entries[3]]);
});

test("q stops and the cap bounds the batch", async () => {
  assert.deepEqual(await approveSignups(entries, answering(["y", "q"])), [entries[0]]);
  assert.deepEqual(await approveSignups(entries, async () => "y", 2), entries.slice(0, 2));
});
