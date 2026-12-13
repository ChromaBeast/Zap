#!/usr/bin/env node
// Seeds the Firebase Local Emulator Suite with three verified demo accounts
// that are already set up and friends (Maya <-> Arjun, Maya <-> Priya).
//
// Usage: node scripts/seed_demo_emulator.mjs   (emulators must be running)
// Optional env: EMULATOR_HOST (default 127.0.0.1), FIREBASE_PROJECT.
//
// Emulator-only: it talks to localhost with the emulator's `owner` token and
// refuses to run against anything else.

const host = process.env.EMULATOR_HOST ?? '127.0.0.1';
const project = process.env.FIREBASE_PROJECT ?? 'zap-by-sheersh';
// The app derives this namespace from its databaseURL
// (https://zap-by-sheersh-default-rtdb.firebaseio.com).
const rtdbNamespace = `${project}-default-rtdb`;
const PASSWORD = 'ZapDemo!2026';

if (!['127.0.0.1', 'localhost', '0.0.0.0', '::1'].includes(host)) {
  console.error(`Refusing to seed non-local host "${host}".`);
  process.exit(1);
}

const authBase =
  `http://${host}:9099/identitytoolkit.googleapis.com/v1/projects/${project}`;
const firestoreBase =
  `http://${host}:8080/v1/projects/${project}/databases/(default)/documents`;
const rtdbBase = `http://${host}:9000`;
const headers = {
  Authorization: 'Bearer owner',
  'Content-Type': 'application/json',
};

const users = [
  {
    uid: 'demo_maya_kapoor',
    email: 'maya@demo.zap.app',
    displayName: 'Maya Kapoor',
    handle: 'maya_kapoor',
  },
  {
    uid: 'demo_arjun_mehta',
    email: 'arjun@demo.zap.app',
    displayName: 'Arjun Mehta',
    handle: 'arjun_mehta',
  },
  {
    uid: 'demo_priya_shah',
    email: 'priya@demo.zap.app',
    displayName: 'Priya Shah',
    handle: 'priya_shah',
  },
];
const [maya, arjun, priya] = users;
const friendships = [
  [maya, arjun],
  [maya, priya],
];

async function call(method, url, body) {
  const response = await fetch(url, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  if (!response.ok) {
    throw new Error(`${method} ${url} -> ${response.status} ${text}`);
  }
  return text ? JSON.parse(text) : null;
}

// Firestore REST needs typed values.
function toValue(value) {
  if (value === null) return { nullValue: null };
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  switch (typeof value) {
    case 'string':
      return { stringValue: value };
    case 'boolean':
      return { booleanValue: value };
    case 'number':
      return Number.isInteger(value)
        ? { integerValue: String(value) }
        : { doubleValue: value };
    default:
      throw new Error(`Unsupported value: ${value}`);
  }
}

async function setDoc(path, data) {
  const fields = Object.fromEntries(
    Object.entries(data).map(([key, value]) => [key, toValue(value)]),
  );
  await call('PATCH', `${firestoreBase}/${path}`, { fields });
}

async function setRtdb(path, value) {
  await call('PUT', `${rtdbBase}/${path}.json?ns=${rtdbNamespace}`, value);
}

async function createAuthUser(user) {
  // Re-runs start clean: drop the account if it already exists.
  await fetch(`${authBase}/accounts:delete`, {
    method: 'POST',
    headers,
    body: JSON.stringify({ localId: user.uid }),
  }).catch(() => undefined);
  await call('POST', `${authBase}/accounts`, {
    localId: user.uid,
    email: user.email,
    password: PASSWORD,
    displayName: user.displayName,
    emailVerified: true,
  });
}

async function writeProfile(user, now) {
  const profile = {
    uid: user.uid,
    displayName: user.displayName,
    photoURL: null,
    visibility: 'discoverable_by_exact_email',
    acceptsInvites: true,
    shareOnlineStatus: true,
    handle: user.handle,
    handleNormalized: user.handle,
    handleSearchEnabled: true,
    createdAt: now,
    updatedAt: now,
  };
  // Same shapes as _writeUserDirectory (auth_user_directory.dart) and the
  // ClaimHandle callable (handle_callables.ts).
  await setDoc(`users/${user.uid}`, {
    ...profile,
    email: user.email,
    searchableEmail: user.email,
  });
  await setDoc(`users/${user.uid}/public/profile`, profile);
  await setDoc(`handles/${user.handle}`, {
    uid: user.uid,
    handle: user.handle,
    verified: true,
    claimedAtMs: now.getTime(),
  });
}

// Same documents AcceptFriendRequest writes (friend_request_accept_callable.ts)
// plus the RTDB mirror the presence rules read (users/<uid>/friends/<id>).
async function makeFriends(a, b, now) {
  for (const [owner, friend] of [[a, b], [b, a]]) {
    await setDoc(`users/${owner.uid}/friends/${friend.uid}`, {
      userId: friend.uid,
      email: friend.email,
      displayName: friend.displayName,
      isFavorite: false,
      addedAt: now,
    });
    await setRtdb(`users/${owner.uid}/friends/${friend.uid}`, true);
  }
}

const now = new Date();
for (const user of users) {
  await createAuthUser(user);
  await writeProfile(user, now);
  console.log(`Created ${user.displayName} <${user.email}> @${user.handle}`);
}
for (const [a, b] of friendships) {
  await makeFriends(a, b, now);
  console.log(`Friends: ${a.displayName} <-> ${b.displayName}`);
}

console.log('\nLocal emulator test credentials (not real accounts):');
for (const user of users) console.log(`  ${user.email}  /  ${PASSWORD}`);
