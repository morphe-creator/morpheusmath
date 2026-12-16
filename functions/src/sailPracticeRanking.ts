import {createHash, randomBytes} from "node:crypto";
import {FieldValue, Firestore} from "firebase-admin/firestore";
import {CallableRequest, HttpsError} from "firebase-functions/v2/https";

const bestCollection = "sailPracticeBestV1";
const receiptCollection = "sailPracticeCompletedSeasonsV1";
export const SAIL_SEASON_DURATION_MS = 7 * 24 * 60 * 60 * 1000;
const maxPracticeProfit = 1000000000000;
const maxNewReceiptsPerUtcDay = 8;

export function sailRankingUid(request: CallableRequest): string {
  if (!request.auth?.uid || request.auth.token.firebase?.sign_in_provider === "anonymous") {
    throw new HttpsError("unauthenticated", "A signed-in account is required.");
  }
  return request.auth.uid;
}

function key(...parts: (string | number)[]): string {
  return createHash("sha256").update(JSON.stringify(parts)).digest("hex");
}

function readInt(value: unknown, min: number, max: number, label: string): number {
  if (typeof value !== "number" || !Number.isSafeInteger(value) || value < min || value > max) {
    throw new HttpsError("invalid-argument", `Invalid ${label}.`);
  }
  return value;
}

/** Client-reported only: shape/time checks are not proof of gameplay. Do not award anything here. */
export async function submitSailPracticeResult(
  db: Firestore,
  uid: string,
  body: unknown,
  now = Date.now(),
) {
  const data = body && typeof body === "object" ? body as Record<string, unknown> : {};
  const seasonNo = readInt(data.seasonNo, 1, 100000, "season number");
  const startedAtMs = readInt(data.startedAtMs, 1, Number.MAX_SAFE_INTEGER, "season start");
  const profit = readInt(data.profit, -maxPracticeProfit, maxPracticeProfit, "profit");
  const endedAtMs = startedAtMs + SAIL_SEASON_DURATION_MS;
  if (endedAtMs > now) {
    throw new HttpsError("failed-precondition", "The reported season has not finished yet.");
  }

  const best = db.collection(bestCollection).doc(key(uid));
  const receipt = db.collection(receiptCollection).doc(key(uid, seasonNo, startedAtMs));
  const quota = db.collection("sailPracticeQuotasV1").doc(key(uid));
  const utcDay = Math.floor(now / (24 * 60 * 60 * 1000));
  const possibleAlias = randomBytes(8).toString("hex").toUpperCase();
  return db.runTransaction(async (tx) => {
    const prior = await tx.get(receipt);
    const record = await tx.get(best);
    const previous = record.get("profit") as number | undefined;
    if (prior.exists) {
      if (prior.get("profit") !== profit) {
        throw new HttpsError("already-exists", "This completed season already has a submitted score.");
      }
      return {status: "already", bestProfit: previous ?? profit};
    }
    const rate = await tx.get(quota);
    const lastDay = (rate.get("utcDay") as number | undefined) ?? -1;
    const bucketDay = Math.max(lastDay, utcDay);
    const count = lastDay === bucketDay ? (rate.get("count") as number) : 0;
    if (count >= maxNewReceiptsPerUtcDay) {
      throw new HttpsError("resource-exhausted", "Daily practice submission limit reached.");
    }
    tx.set(quota, {utcDay: bucketDay, count: count + 1});
    const better = previous === undefined || profit > previous;
    tx.create(receipt, {profit, seasonNo, startedAtMs, receivedAt: FieldValue.serverTimestamp()});
    if (better) {
      tx.set(best, {
        alias: record.get("alias") ?? possibleAlias,
        profit,
        updatedAt: FieldValue.serverTimestamp(),
      });
    }
    return {status: better ? "bestUpdated" : "recorded", bestProfit: better ? profit : previous};
  });
}

export async function getSailPracticeRanking(db: Firestore, uid: string) {
  const best = db.collection(bestCollection);
  const ownId = key(uid);
  const [top, mine] = await Promise.all([
    best.orderBy("profit", "desc").limit(20).get(),
    best.doc(ownId).get(),
  ]);
  let rank = 0;
  let lastScore: number | undefined;
  const entries = top.docs.map((doc, i) => {
    const profit = doc.get("profit") as number;
    if (lastScore !== profit) rank = i + 1;
    lastScore = profit;
    return {rank, alias: doc.get("alias") as string, profit, isMe: doc.id === ownId};
  });
  return {entries, myBestProfit: mine.exists ? mine.get("profit") as number : null};
}
