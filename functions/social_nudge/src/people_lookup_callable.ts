import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { isBlockedEitherWay } from "./friend_access";
import { enforcePeopleLookupRateLimit } from "./people_lookup_rate_limit";
import {
  createPeopleLookupToken,
  PEOPLE_LOOKUP_TOKEN_SECRET,
} from "./people_lookup_token";

interface FindPeopleRequest {
  email?: string;
}

interface SearchPeopleRequest {
  query?: string;
}

interface Candidate {
  uid: string;
  data: Record<string, any>;
  handleMatch: boolean;
  emailMatch: boolean;
}

const MAX_QUERY_CANDIDATES = 30;
const MAX_SEARCH_RESULTS = 10;

// Compatibility endpoint for clients that still perform exact email lookups.
export const FindPeopleByEmail = onCall(
  { secrets: [PEOPLE_LOOKUP_TOKEN_SECRET] },
  async (request: CallableRequest<FindPeopleRequest>) => {
    requireAppCheckWhenEnforced(request);
    const requesterUid = requireVerifiedUser(request);
    const email = request.data.email?.trim().toLowerCase();
    if (!email || !email.includes("@")) {
      throw new HttpsError("invalid-argument", "A valid email is required");
    }
    await enforceLookupQuota(requesterUid);

    const firestore = admin.firestore();
    const userQuery = await firestore
      .collection("users")
      .where("searchableEmail", "==", email)
      .limit(1)
      .get();

    if (userQuery.empty) return inviteResponse();

    const targetDoc = userQuery.docs[0];
    const targetUid = targetDoc.id;
    const targetData = targetDoc.data();
    const visibility = normalizeVisibility(targetData.visibility);
    const acceptsInvites = targetData.acceptsInvites !== false;

    if (targetUid !== requesterUid) {
      const blocked = await isBlockedEitherWay(requesterUid, targetUid);
      if (blocked || visibility === "hidden") return inviteResponse();
      if (!(await ownsVerifiedEmail(targetUid))) return inviteResponse();
    }

    const relationship = await getRelationship(firestore, requesterUid, targetUid);
    // A friends_only account is found by email only by its friends; anyone
    // else gets the same answer as for an address with no account.
    if (visibility === "friends_only" && relationship !== "friend" &&
        relationship !== "self") {
      return inviteResponse();
    }
    const canRequest =
      relationship === "eligible" && acceptsInvites && targetUid !== requesterUid;
    const lookupToken = createPeopleLookupToken({
      requesterUid,
      targetUid,
      discovery: "email",
    });
    const response: Record<string, unknown> = {
      status: "found",
      canInvite: true,
      canRequest,
      relationship,
      lookupToken,
      email,
    };
    if (targetUid === requesterUid) {
      response.uid = targetUid;
      response.displayName = (targetData.displayName as string | undefined) ?? "";
      response.acceptsInvites = acceptsInvites;
      response.visibility = visibility;
    }
    return response;
  }
);

export const SearchPeople = onCall(
  { secrets: [PEOPLE_LOOKUP_TOKEN_SECRET] },
  async (request: CallableRequest<SearchPeopleRequest>) => {
    requireAppCheckWhenEnforced(request);
    const requesterUid = requireVerifiedUser(request);
    const rawQuery = request.data.query?.trim().toLowerCase() ?? "";
    const handleOnly = rawQuery.startsWith("@");
    const query = handleOnly ? rawQuery.slice(1) : rawQuery;
    if (query.length < 2) {
      throw new HttpsError(
        "invalid-argument",
        "Enter at least two characters to search."
      );
    }
    if (handleOnly && !/^[a-z0-9_]+$/.test(query)) {
      throw new HttpsError("invalid-argument", "Enter a valid handle prefix.");
    }
    await enforceLookupQuota(requesterUid);

    const firestore = admin.firestore();
    const searchHandles = !handleOnly && /^[a-z0-9_]+$/.test(query);
    // Email is matched whole, never by prefix, so search cannot be used to
    // list every address that starts with a few letters.
    const searchEmail = !handleOnly && looksLikeEmail(query);
    const [handleResults, emailResults] = await Promise.all([
      searchHandles || handleOnly
        ? firestore
            .collection("users")
            .where("handleNormalized", ">=", query)
            .where("handleNormalized", "<=", `${query}\uf8ff`)
            .limit(MAX_QUERY_CANDIDATES)
            .get()
        : Promise.resolve({ docs: [] as any[] }),
      searchEmail
        ? firestore
            .collection("users")
            .where("searchableEmail", "==", query)
            .limit(MAX_QUERY_CANDIDATES)
            .get()
        : Promise.resolve({ docs: [] as any[] }),
    ]);

    const candidates = new Map<string, Candidate>();
    for (const doc of handleResults.docs) {
      const data = doc.data() as Record<string, any>;
      const normalized =
        typeof data.handleNormalized === "string"
          ? data.handleNormalized.toLowerCase()
          : "";
      if (!normalized.startsWith(query)) continue;
      candidates.set(doc.id, {
        uid: doc.id,
        data,
        handleMatch: true,
        emailMatch: false,
      });
    }
    for (const doc of emailResults.docs) {
      const data = doc.data() as Record<string, any>;
      const searchableEmail =
        typeof data.searchableEmail === "string"
          ? data.searchableEmail.toLowerCase()
          : "";
      if (searchableEmail !== query) continue;
      const existing = candidates.get(doc.id);
      if (existing) {
        existing.emailMatch = true;
      } else {
        candidates.set(doc.id, {
          uid: doc.id,
          data,
          handleMatch: false,
          emailMatch: true,
        });
      }
    }

    const evaluated = await Promise.all(
      [...candidates.values()].map(async (candidate) => {
        const blocked =
          candidate.uid !== requesterUid &&
          (await isBlockedEitherWay(requesterUid, candidate.uid));
        const relationship = await getRelationship(
          firestore,
          requesterUid,
          candidate.uid
        );
        const isSelf = candidate.uid === requesterUid;
        const handleVisible =
          candidate.handleMatch &&
          (candidate.data.handleSearchEnabled !== false || isSelf);
        const visibility = normalizeVisibility(candidate.data.visibility);
        const emailVisible =
          candidate.emailMatch &&
          (isSelf ||
            visibility === "discoverable_by_exact_email" ||
            (visibility === "friends_only" && relationship === "friend"));
        if (blocked || (!handleVisible && !emailVisible)) return null;
        if (!handleVisible && !isSelf && !(await ownsVerifiedEmail(candidate.uid))) {
          return null;
        }

        const matchedBy = handleVisible ? "handle" : "email";
        const identifier =
          matchedBy === "handle"
            ? `@${candidate.data.handleNormalized}`
            : candidate.data.searchableEmail.toLowerCase();
        const acceptsInvites = candidate.data.acceptsInvites !== false;
        const canRequest =
          candidate.uid !== requesterUid &&
          relationship === "eligible" &&
          acceptsInvites;
        const result: Record<string, unknown> = {
          status: "found",
          displayName:
            typeof candidate.data.displayName === "string"
              ? candidate.data.displayName
              : "",
          identifier,
          matchedBy,
          relationship,
          acceptsInvites,
          canInvite: false,
          canRequest,
        };
        if (matchedBy === "email") result.email = identifier;
        if (canRequest) {
          result.lookupToken = createPeopleLookupToken({
            requesterUid,
            targetUid: candidate.uid,
            discovery: matchedBy,
          });
        }
        return result;
      })
    );

    const results = evaluated
      .filter((candidate): candidate is Record<string, unknown> => candidate != null)
      .sort((left, right) =>
        String(left.identifier)
          .toLowerCase()
          .localeCompare(String(right.identifier).toLowerCase())
      )
      .slice(0, MAX_SEARCH_RESULTS);
    return { results };
  }
);

async function enforceLookupQuota(requesterUid: string): Promise<void> {
  await enforcePeopleLookupRateLimit({ requesterUid });
}

/**
 * Rules now only accept a verified searchable email, but older accounts may
 * still carry one they never verified, so check before matching by email.
 */
async function ownsVerifiedEmail(uid: string): Promise<boolean> {
  try {
    const user = await admin.auth().getUser(uid);
    return user?.emailVerified === true;
  } catch (error: any) {
    if (error?.code === "auth/user-not-found") return false;
    throw error;
  }
}

function inviteResponse(): Record<string, unknown> {
  return { status: "invite", canInvite: true, canRequest: false };
}

function looksLikeEmail(value: string): boolean {
  return /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(value);
}

function normalizeVisibility(value: unknown): string {
  return typeof value === "string" && value.trim()
    ? value.trim().toLowerCase()
    : "discoverable_by_exact_email";
}

async function getRelationship(
  firestore: FirebaseFirestore.Firestore,
  requesterUid: string,
  targetUid: string
): Promise<string> {
  if (targetUid === requesterUid) return "self";
  const [friend, outgoing, incoming] = await Promise.all([
    firestore.collection("users").doc(requesterUid).collection("friends").doc(targetUid).get(),
    firestore
      .collection("users")
      .doc(requesterUid)
      .collection("outgoingRequests")
      .doc(targetUid)
      .get(),
    firestore
      .collection("users")
      .doc(requesterUid)
      .collection("incomingRequests")
      .doc(targetUid)
      .get(),
  ]);
  if (friend.exists) return "friend";
  if (outgoing.exists) return "outgoing";
  if (incoming.exists) return "incoming";
  return "eligible";
}
