// Run (Node 22.18+): node --test test/scripts/signup_limit_test.mjs
import assert from "node:assert/strict";
import { test } from "node:test";

import { createVisitorLimit } from "../../website/lib/signup-limit.ts";

const HOUR = 60 * 60 * 1000;

test("limits each visitor separately and resets after an hour", () => {
  const allow = createVisitorLimit(2);
  assert.ok(allow("a", 1));
  assert.ok(allow("a", 2));
  assert.equal(allow("a", 3), false);
  assert.ok(allow("b", 3));
  assert.ok(allow("a", 1 + HOUR));
});

test("forgets the oldest visitor when full", () => {
  const allow = createVisitorLimit(1);
  for (let i = 0; i < 5001; i++) assert.ok(allow(`v${i}`, 1));
  assert.ok(allow("v0", 2));
  assert.equal(allow("v5000", 2), false);
});
