import {
  addUserProfile,
  getRtdbValue,
  mockGetUser,
  resetHarness,
  setFirestoreValue,
  setRtdbValue,
  setSecretValue,
} from "./test_harness";
import { createPeopleLookupToken } from "./people_lookup_token";
import * as sendModule from "./friend_request_send_callable";
import * as acceptModule from "./friend_request_accept_callable";
import * as removeModule from "./friend_remove_callable";
import * as blockModule from "./block_user_callable";
import * as handleModule from "./handle_callables";
import * as lookupModule from "./people_lookup_callable";
import {
  FRIEND_ACTION_MAX_PER_MINUTE,
  FRIEND_REQUEST_PENDING_MAX,
  FRIEND_REQUEST_SEND_BURST_MAX,
  FRIEND_REQUEST_SEND_DAILY_MAX,
} from "./callable_rate_limit";

const SendFriendRequest = (sendModule.SendFriendRequest as any).handler;
const AcceptFriendRequest = (acceptModule.AcceptFriendRequest as any).handler;
const RemoveFriend = (removeModule.RemoveFriend as any).handler;
const BlockUser = (blockModule.BlockUser as any).handler;
const SearchPeople = (lookupModule.SearchPeople as any).handler;
const ClaimHandle = (handleModule.ClaimHandle as any).handler;

const alice = { auth: { uid: "alice" } };

function token(targetUid: string): string {
  return createPeopleLookupToken({
    requesterUid: "alice",
    targetUid,
    email: `${targetUid}@example.com`,
    discovery: "email",
  });
}

function seedWindow(bucket: string, id: string, count: number, ageMs = 0): void {
  setRtdbValue(`callable_rate/alice/${bucket}/${id}`, {
    windowStart: Date.now() - ageMs,
    count,
  });
}

describe("limits on friend request sending", () => {
  beforeEach(() => {
    resetHarness();
    setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
    mockGetUser.mockResolvedValue({ email: "alice@example.com" });
  });

  test("allows a burst of 10 per minute, then rejects the 11th", async () => {
    expect(FRIEND_REQUEST_SEND_BURST_MAX).toBe(10);
    for (let i = 0; i < FRIEND_REQUEST_SEND_BURST_MAX; i += 1) {
      // No such profile: fails with not-found after the limit was counted.
      await expect(
        SendFriendRequest({ lookupToken: token(`user${i}`) }, alice)
      ).rejects.toMatchObject({ code: "not-found" });
    }
    await expect(
      SendFriendRequest({ lookupToken: token("user11") }, alice)
    ).rejects.toMatchObject({
      code: "resource-exhausted",
      message: expect.stringContaining("too quickly"),
    });
  });

  test("the burst window resets after a minute", async () => {
    seedWindow("friend_request_send", "minute", 10, 61_000);
    await expect(
      SendFriendRequest({ lookupToken: token("bob") }, alice)
    ).rejects.toMatchObject({ code: "not-found" });
    expect(
      getRtdbValue("callable_rate/alice/friend_request_send/minute").count
    ).toBe(1);
  });

  test("caps requests at 50 per day", async () => {
    expect(FRIEND_REQUEST_SEND_DAILY_MAX).toBe(50);
    seedWindow("friend_request_send", "day", 50);
    await expect(
      SendFriendRequest({ lookupToken: token("bob") }, alice)
    ).rejects.toMatchObject({
      code: "resource-exhausted",
      message: expect.stringContaining("today"),
    });
  });

  test("limits are per user", async () => {
    seedWindow("friend_request_send", "day", 50);
    setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
    const carolToken = createPeopleLookupToken({
      requesterUid: "carol",
      targetUid: "bob",
      email: "bob@example.com",
      discovery: "email",
    });
    await expect(
      SendFriendRequest({ lookupToken: carolToken }, { auth: { uid: "carol" } })
    ).rejects.toMatchObject({ code: "not-found" });
  });

  test("rejects when 100 requests are already pending", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: true,
    });
    for (let i = 0; i < FRIEND_REQUEST_PENDING_MAX; i += 1) {
      setFirestoreValue(`users/alice/outgoingRequests/p${i}`, { toUserId: `p${i}` });
    }
    await expect(
      SendFriendRequest({ lookupToken: token("bob") }, alice)
    ).rejects.toMatchObject({
      code: "resource-exhausted",
      message: expect.stringContaining("100 pending"),
    });
  });

  test("allows a request with 99 pending", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: true,
    });
    for (let i = 0; i < FRIEND_REQUEST_PENDING_MAX - 1; i += 1) {
      setFirestoreValue(`users/alice/outgoingRequests/p${i}`, { toUserId: `p${i}` });
    }
    await expect(
      SendFriendRequest({ lookupToken: token("bob") }, alice)
    ).resolves.toMatchObject({ displayName: "Bob" });
  });
});

describe("lighter limits on other callables", () => {
  beforeEach(() => resetHarness());

  const cases: Array<[string, string, (data: any) => Promise<unknown>, any]> = [
    ["accept", "friend_request_accept", AcceptFriendRequest, { requesterUid: "bob" }],
    ["remove", "friend_remove", RemoveFriend, { friendUid: "bob" }],
    ["block", "block_user", BlockUser, { targetUid: "bob" }],
  ];

  test.each(cases)("%s allows 30 per minute then rejects", async (_n, bucket, fn, data) => {
    expect(FRIEND_ACTION_MAX_PER_MINUTE).toBe(30);
    seedWindow(bucket, "minute", FRIEND_ACTION_MAX_PER_MINUTE);
    await expect((fn as any)(data, alice)).rejects.toMatchObject({
      code: "resource-exhausted",
    });
  });

  test.each(cases)("%s counts calls that get through", async (_n, bucket, fn, data) => {
    seedWindow(bucket, "minute", 5);
    await (fn as any)(data, alice).catch(() => undefined);
    expect(getRtdbValue(`callable_rate/alice/${bucket}/minute`).count).toBe(6);
  });

  test("people lookup allows 500 per day", async () => {
    seedWindow("people_lookup", "day", 500);
    await expect(
      SearchPeople({ query: "bob@example.com" }, alice)
    ).rejects.toMatchObject({
      code: "resource-exhausted",
      message: expect.stringContaining("today"),
    });
  });

  test("ClaimHandle allows 5 per minute", async () => {
    seedWindow("claim_handle", "minute", 5);
    await expect(
      ClaimHandle({ handle: "alice_one", displayName: "Alice" }, alice)
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("ClaimHandle allows 20 per day", async () => {
    seedWindow("claim_handle", "day", 20);
    await expect(
      ClaimHandle({ handle: "alice_one", displayName: "Alice" }, alice)
    ).rejects.toMatchObject({
      code: "resource-exhausted",
      message: expect.stringContaining("today"),
    });
  });
});
