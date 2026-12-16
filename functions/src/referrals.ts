import {createHash} from "node:crypto";
import {FieldValue, Firestore} from "firebase-admin/firestore";
import {CallableRequest, HttpsError} from "firebase-functions/v2/https";

const codePattern = /^[A-HJ-NP-Z2-9]{6}$/;
const redemptions = "referralRedemptionsV1";
const rewardCollection = "referralRewardsV1";

export const REFERRAL_BUNDLE = {blueStars: 100, horongOrbs: 10, starlightShards: 3} as const;

export function referralUid(request: CallableRequest): string {
  if (!request.auth?.uid || request.auth.token.firebase?.sign_in_provider === "anonymous") {
    throw new HttpsError("unauthenticated", "Sign in with your account first.");
  }
  if (request.auth.token.email_verified !== true) {
    throw new HttpsError("permission-denied", "Verify the email on your account first.");
  }
  return request.auth.uid;
}

function accountKey(uid: string): string {
  return createHash("sha256").update(uid).digest("hex");
}

export function normalizeReferralCode(raw: unknown): string {
  const code = typeof raw === "string" && raw.length <= 24 ? raw.trim().toUpperCase() : "";
  if (!codePattern.test(code)) throw new HttpsError("invalid-argument", "Use a six-character friend ID.");
  return code;
}

function claimLane(raw: unknown): string {
  if (typeof raw !== "string" || !/^[0-9a-f]{64}$/.test(raw)) {
    throw new HttpsError("invalid-argument", "Invalid reward device.");
  }
  return accountKey(raw);
}

export async function getMyReferralStatus(db: Firestore, uid: string) {
  const [profile, prior] = await Promise.all([
    db.collection("users").doc(uid).get(),
    db.collection(redemptions).doc(accountKey(uid)).get(),
  ]);
  const code: unknown = profile.get("inviteCode");
  if (typeof code !== "string" || !codePattern.test(code)) {
    throw new HttpsError("failed-precondition", "Friend ID has not been initialized.", "profile");
  }
  const indexed = await db.collection("inviteIndex").doc(code).get();
  if (indexed.get("uid") !== uid) {
    throw new HttpsError("failed-precondition", "Friend ID index does not match.", "profile");
  }
  return {code, used: prior.exists};
}

export async function registerReferralCode(db: Firestore, entrantUid: string, rawCode: unknown) {
  const code = normalizeReferralCode(rawCode);
  const key = accountKey(entrantUid);
  const registration = db.collection(redemptions).doc(key);
  const index = db.collection("inviteIndex").doc(code);
  return db.runTransaction(async (tx) => {
    const prior = await tx.get(registration);
    if (prior.exists) {
      if (prior.get("code") === code) return {status: "alreadyRegistered"};
      throw new HttpsError("already-exists", "This account already used a referral code.");
    }
    const indexed = await tx.get(index);
    const owner: unknown = indexed.get("uid");
    if (typeof owner !== "string" || owner.length === 0 || owner.includes("/")) {
      throw new HttpsError("not-found", "Friend ID not found.");
    }
    if (owner === entrantUid) {
      throw new HttpsError("failed-precondition", "Cannot use your own ID.", "self");
    }
    const ownerRef = db.collection("users").doc(owner);
    if ((await tx.get(ownerRef)).get("inviteCode") !== code) {
      throw new HttpsError("not-found", "Friend ID not found.");
    }
    tx.create(registration, {referredUid: entrantUid, ownerUid: owner, code, createdAt: FieldValue.serverTimestamp()});
    tx.create(ownerRef.collection(rewardCollection).doc(key), {
      delivery: "ready", createdAt: FieldValue.serverTimestamp(),
    });
    return {status: "registered"};
  });
}

/** Blue stars are server-owned. The other two wallets are device-local:
 * assign their receipt to only one installation and retry there until acknowledged. */
export async function takeReferralReward(db: Firestore, uid: string, rawDevice: unknown) {
  const lane = claimLane(rawDevice);
  const user = db.collection("users").doc(uid);
  const queue = user.collection(rewardCollection);
  return db.runTransaction(async (tx) => {
    const [recover, ready] = await Promise.all([
      tx.get(queue.where("delivery", "==", lane).limit(1)),
      tx.get(queue.where("delivery", "==", "ready").limit(1)),
    ]);
    const retry = recover.docs[0];
    if (retry) return {status: "ready", receipt: retry.id, ...REFERRAL_BUNDLE};
    const reward = ready.docs[0];
    if (!reward) return {status: "empty"};
    const profile = await tx.get(user);
    const blue: unknown = profile.get("progress.blueStars");
    if (typeof blue !== "number" || !Number.isSafeInteger(blue) || blue < 0) {
      throw new HttpsError("failed-precondition", "Sync blue stars before claiming.", "wallet");
    }
    if (blue > 999999 - REFERRAL_BUNDLE.blueStars) {
      throw new HttpsError("failed-precondition", "Not enough room for the blue stars.", "wallet-full");
    }
    tx.update(user, {"progress.blueStars": blue + REFERRAL_BUNDLE.blueStars});
    tx.update(reward.ref, {delivery: lane, bluePaidAt: FieldValue.serverTimestamp()});
    return {status: "ready", receipt: reward.id, ...REFERRAL_BUNDLE};
  });
}

export async function finishReferralReward(db: Firestore, uid: string, rawDevice: unknown, receipt: unknown) {
  const lane = claimLane(rawDevice);
  if (typeof receipt !== "string" || !/^[0-9a-f]{64}$/.test(receipt)) {
    throw new HttpsError("invalid-argument", "Invalid reward receipt.");
  }
  const ref = db.collection("users").doc(uid).collection(rewardCollection).doc(receipt);
  return db.runTransaction(async (tx) => {
    const row = await tx.get(ref);
    if (row.get("delivery") === "complete" && row.get("claimedBy") === lane) return {status: "complete"};
    if (row.get("delivery") !== lane) {
      throw new HttpsError("not-found", "Reward receipt is unavailable on this device.");
    }
    tx.update(ref, {delivery: "complete", claimedBy: lane, completedAt: FieldValue.serverTimestamp()});
    return {status: "complete"};
  });
}
