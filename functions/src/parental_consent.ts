import {createHash, randomBytes, timingSafeEqual} from "crypto";
import {FieldValue, Firestore, Timestamp} from "firebase-admin/firestore";
import {CallableRequest, HttpsError} from "firebase-functions/v2/https";
import {
  DEFAULT_PARENTAL_EMAIL_QUOTA_CONFIG,
  evaluateParentalEmailQuota,
  utcDayKey,
} from "./parental_consent_quota";

export const PARENTAL_CONSENTS_COLLECTION = "parental_consents";
export const PARENTAL_CONSENT_REQUESTS_COLLECTION = "parental_consent_requests";
export const PARENTAL_CONSENT_QUOTA_COLLECTION = "parental_consent_quota";
export const GMAIL_REPLY_METHOD_ID = "gmail_apps_script_reply";

const EMAIL_REGEX = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
const REQUEST_EXPIRY_MS = 48 * 60 * 60 * 1000; // 48 hours

export function normalizeEmail(raw: unknown): string {
  return typeof raw === "string" ? raw.trim().toLowerCase() : "";
}

export function sha256Hex(value: string): string {
  return createHash("sha256").update(value, "utf8").digest("hex");
}

export function maskEmail(normalizedEmail: string): string {
  const at = normalizedEmail.indexOf("@");
  if (at <= 0) return "***";
  const local = normalizedEmail.slice(0, at);
  const domain = normalizedEmail.slice(at);
  const visible = local.length <= 2 ? local.slice(0, 1) : local.slice(0, 2);
  return `${visible}***${domain}`;
}

export function generateConsentToken(): string {
  const hex = randomBytes(6).toString("hex").toUpperCase();
  return `MOPH-${hex.slice(0, 4)}-${hex.slice(4, 8)}-${hex.slice(8, 12)}`;
}

export function generatePollSecret(): string {
  return randomBytes(24).toString("base64url");
}

export function safeSecretMatch(provided: string, expected: string): boolean {
  if (!provided || !expected) return false;
  const a = Buffer.from(provided, "utf8");
  const b = Buffer.from(expected, "utf8");
  if (a.length !== b.length) return false;
  return timingSafeEqual(a, b);
}

function consentDocId(targetUid: string | null, targetInviteCode: string): string {
  if (targetUid && targetUid.trim().length > 0) return targetUid.trim();
  return `code_${sha256Hex(targetInviteCode.trim().toUpperCase()).slice(0, 24)}`;
}


/** Apps Script web apps answer POST with a 302 to script.googleusercontent.com. Follow only Google script hosts. */
async function postAppsScriptWebApp(url: string, payload: Record<string, unknown>): Promise<Response> {
  const postInit: RequestInit = {
    method: "POST",
    headers: {"Content-Type": "application/json"},
    body: JSON.stringify(payload),
    redirect: "manual",
  };
  let current = url;
  let resp = await fetch(current, postInit);
  for (let hop = 0; hop < 5; hop++) {
    if (![301, 302, 303, 307, 308].includes(resp.status)) return resp;
    const location = resp.headers.get("location");
    if (!location) return resp;
    const next = new URL(location, current).toString();
    const nextUrl = new URL(next);
    const allowedHost = nextUrl.protocol === "https:" && (nextUrl.hostname === "script.google.com" || nextUrl.hostname === "script.googleusercontent.com");
    if (!allowedHost) return resp;
    current = next;
    const keepPost = resp.status === 307 || resp.status === 308;
    resp = await fetch(current, keepPost ? postInit : {method: "GET", redirect: "manual"});
  }
  return resp;
}

export interface AppsScriptConfig {
  webAppUrl: string;
  webhookSecret: string;
}

export async function handleRequestParentalConsentEmail(
  db: Firestore,
  request: CallableRequest,
  appsScript: AppsScriptConfig,
): Promise<Record<string, unknown>> {
  const data = (request.data ?? {}) as Record<string, unknown>;
  const parentEmail = normalizeEmail(data.parentEmail);
  const targetInviteCode = typeof data.targetInviteCode === "string" ? data.targetInviteCode.trim() : "";
  const consentVersion = typeof data.consentVersion === "string" ? data.consentVersion.trim() : "";
  const purpose = data.purpose === "age_change" ? "age_change" : "online_consent";
  const studentEmailParam = normalizeEmail(data.studentEmail);
  const authEmail = normalizeEmail(request.auth?.token?.email);
  const targetUid = request.auth?.uid ?? null;

  if (!EMAIL_REGEX.test(parentEmail)) {
    throw new HttpsError("invalid-argument", "올바른 보호자 이메일 주소를 입력해 주세요.");
  }
  if (!targetInviteCode || targetInviteCode.length > 64) {
    throw new HttpsError("invalid-argument", "대상 학습자 식별코드가 올바르지 않습니다.");
  }
  if (!consentVersion || consentVersion.length > 40) {
    throw new HttpsError("invalid-argument", "동의문 버전이 누락되었습니다.");
  }
  if ((studentEmailParam && parentEmail === studentEmailParam) || (authEmail && parentEmail === authEmail)) {
    throw new HttpsError("invalid-argument", "학생 본인의 이메일은 보호자 동의에 사용할 수 없어요.");
  }

  const nowMs = Date.now();
  const dayKey = utcDayKey(nowMs);
  const parentEmailHash = sha256Hex(parentEmail);
  const targetKeyHash = sha256Hex(targetInviteCode.toUpperCase()).slice(0, 16);
  const parentKeyHash = parentEmailHash.slice(0, 16);

  const quotaRef = db.collection(PARENTAL_CONSENT_QUOTA_COLLECTION).doc(dayKey);
  const targetRateRef = db.collection(PARENTAL_CONSENT_QUOTA_COLLECTION).doc(`${dayKey}_t_${targetKeyHash}`);
  const parentRateRef = db.collection(PARENTAL_CONSENT_QUOTA_COLLECTION).doc(`${dayKey}_p_${parentKeyHash}`);

  if (!appsScript.webAppUrl || !appsScript.webhookSecret) {
    return {
      accepted: false,
      message: "보호자 동의 메일 발송 설정이 아직 완료되지 않았습니다.",
      quota: {
        status: "unavailable",
        serverNow: new Date(nowMs).toISOString(),
        retryAt: null,
        dailyLimit: DEFAULT_PARENTAL_EMAIL_QUOTA_CONFIG.dailyLimit,
      },
    };
  }

  const requestId = `pc_${randomBytes(12).toString("hex")}`;
  const token = generateConsentToken();
  const tokenHash = sha256Hex(token);
  const statusPollSecret = generatePollSecret();
  const statusPollSecretHash = sha256Hex(statusPollSecret);
  const expiresAtMs = nowMs + REQUEST_EXPIRY_MS;

  const reservation = await db.runTransaction(async (tx) => {
    const [qSnap, tSnap, pSnap] = await Promise.all([
      tx.get(quotaRef),
      tx.get(targetRateRef),
      tx.get(parentRateRef),
    ]);
    const qData = qSnap.data() ?? {};
    const tData = tSnap.data() ?? {};
    const pData = pSnap.data() ?? {};

    const evalRes = evaluateParentalEmailQuota({
      nowMs,
      dailyUsed: Number(qData.used ?? 0),
      inFlightCount: Number(qData.inFlight ?? 0),
      pendingReplyCount: Number(qData.pendingReplies ?? 0),
      targetDayCount: Number(tData.count ?? 0),
      parentEmailDayCount: Number(pData.count ?? 0),
      lastSentAtMs: typeof tData.lastSentAtMs === "number" ? tData.lastSentAtMs : null,
      providerRemainingQuota:
        typeof qData.providerRemainingQuota === "number" ? qData.providerRemainingQuota : null,
    });

    if (!evalRes.mayReserve) {
      return {reserved: false as const, quota: evalRes};
    }

    tx.set(quotaRef, {
      used: FieldValue.increment(0),
      inFlight: FieldValue.increment(1),
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    tx.set(targetRateRef, {
      count: FieldValue.increment(1),
      lastSentAtMs: nowMs,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    tx.set(parentRateRef, {
      count: FieldValue.increment(1),
      lastSentAtMs: nowMs,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    const reqRef = db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).doc(requestId);
    tx.set(reqRef, {
      requestId,
      tokenHash,
      statusPollSecretHash,
      targetInviteCode,
      targetUid,
      parentEmailHash,
      parentIdentifierMasked: maskEmail(parentEmail),
      consentVersion,
      verificationMethod: GMAIL_REPLY_METHOD_ID,
      purpose,
      status: "pending",
      createdAt: FieldValue.serverTimestamp(),
      expiresAt: Timestamp.fromMillis(expiresAtMs),
    });

    return {reserved: true as const, quota: evalRes};
  });

  if (!reservation.reserved) {
    return {
      accepted: false,
      quota: reservation.quota,
    };
  }

  // Invoke Google Apps Script web app to send email from morpheschool@gmail.com.
  try {
    const resp = await postAppsScriptWebApp(appsScript.webAppUrl, {
      action: "sendConsentEmail",
      webhookSecret: appsScript.webhookSecret,
      requestId,
      token,
      parentEmail,
      targetInviteCode,
      consentVersion,
      purpose,
      expiresAtIso: new Date(expiresAtMs).toISOString(),
    });
    const body = (await resp.json().catch(() => ({}))) as Record<string, unknown>;
    const remaining = typeof body.remainingDailyQuota === "number" ? body.remainingDailyQuota : null;

    if (!resp.ok || body.ok !== true) {
      await Promise.all([
        quotaRef.set({
          inFlight: FieldValue.increment(-1),
          ...(remaining !== null ? {providerRemainingQuota: remaining} : {}),
          updatedAt: FieldValue.serverTimestamp(),
        }, {merge: true}),
        db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).doc(requestId).set({
          status: "send_failed",
          updatedAt: FieldValue.serverTimestamp(),
        }, {merge: true}),
      ]);
      const isQuota = body.reason === "daily_quota_exceeded";
      return {
        accepted: false,
        message: isQuota
          ? "오늘의 보호자 동의 메일 발송 한도에 도달했습니다. 내일 다시 시도해 주세요."
          : "보호자 동의 메일을 발송하지 못했습니다. 잠시 후 다시 시도해 주세요.",
        quota: {
          status: isQuota ? "daily" : "unavailable",
          serverNow: new Date(Date.now()).toISOString(),
          retryAt: isQuota ? new Date(Date.UTC(new Date().getUTCFullYear(), new Date().getUTCMonth(), new Date().getUTCDate() + 1)).toISOString() : null,
          dailyLimit: DEFAULT_PARENTAL_EMAIL_QUOTA_CONFIG.dailyLimit,
          ...(remaining !== null ? {remainingDaily: remaining} : {}),
        },
      };
    }

    await quotaRef.set({
      used: FieldValue.increment(1),
      inFlight: FieldValue.increment(-1),
      pendingReplies: FieldValue.increment(1),
      ...(remaining !== null ? {providerRemainingQuota: remaining} : {}),
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    return {
      accepted: true,
      requestId,
      statusPollSecret,
      verificationMethod: GMAIL_REPLY_METHOD_ID,
      expiresAt: new Date(expiresAtMs).toISOString(),
      quota: {
        ...reservation.quota,
        ...(remaining !== null ? {remainingDaily: remaining} : {}),
      },
    };
  } catch {
    await Promise.all([
      quotaRef.set({
        inFlight: FieldValue.increment(-1),
        updatedAt: FieldValue.serverTimestamp(),
      }, {merge: true}),
      db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).doc(requestId).set({
        status: "send_failed",
        updatedAt: FieldValue.serverTimestamp(),
      }, {merge: true}),
    ]);
    return {
      accepted: false,
      message: "메일 발송 서버와 통신하지 못했습니다. 잠시 후 다시 시도해 주세요.",
      quota: {
        status: "unavailable",
        serverNow: new Date(Date.now()).toISOString(),
        retryAt: null,
        dailyLimit: DEFAULT_PARENTAL_EMAIL_QUOTA_CONFIG.dailyLimit,
      },
    };
  }
}

export async function handleGetParentalConsentStatus(
  db: Firestore,
  request: CallableRequest,
): Promise<Record<string, unknown>> {
  const data = (request.data ?? {}) as Record<string, unknown>;
  const targetInviteCode = typeof data.targetInviteCode === "string" ? data.targetInviteCode.trim() : "";
  const requestId = typeof data.requestId === "string" ? data.requestId.trim() : "";
  const statusPollSecret = typeof data.statusPollSecret === "string" ? data.statusPollSecret.trim() : "";
  const uid = request.auth?.uid ?? null;

  if (!targetInviteCode) {
    throw new HttpsError("invalid-argument", "targetInviteCode is required.");
  }

  // Verify caller authorization: either authenticated owner UID or matching requestId + statusPollSecret + targetInviteCode.
  if (requestId) {
    const reqSnap = await db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).doc(requestId).get();
    if (!reqSnap.exists) {
      return {record: null};
    }
    const reqData = reqSnap.data()!;
    const secretOk =
      Boolean(statusPollSecret) &&
      safeSecretMatch(sha256Hex(statusPollSecret), String(reqData.statusPollSecretHash ?? ""));
    const uidOk = Boolean(uid && reqData.targetUid && reqData.targetUid === uid);
    if (!secretOk && !uidOk) {
      throw new HttpsError("permission-denied", "권한이 없습니다.");
    }
    if (String(reqData.targetInviteCode ?? "") !== targetInviteCode) {
      throw new HttpsError("permission-denied", "대상 학습자 식별코드가 일치하지 않습니다.");
    }
    const expiresAt = reqData.expiresAt instanceof Timestamp ? reqData.expiresAt.toMillis() : 0;
    const status =
      reqData.status === "pending" && expiresAt > 0 && Date.now() > expiresAt
        ? "expired"
        : String(reqData.status ?? "pending");
    return {
      record: {
        status,
        consentVersion: reqData.consentVersion,
        verificationMethod: reqData.verificationMethod ?? GMAIL_REPLY_METHOD_ID,
        targetInviteCode: reqData.targetInviteCode,
        targetUid: reqData.targetUid ?? null,
        consentedAt: reqData.consentedAt instanceof Timestamp ? reqData.consentedAt.toDate().toISOString() : null,
        revokedAt: reqData.revokedAt instanceof Timestamp ? reqData.revokedAt.toDate().toISOString() : null,
        parentIdentifierMasked: reqData.parentIdentifierMasked ?? null,
        requestId,
        purpose: reqData.purpose === "age_change" ? "age_change" : "online_consent",
        linkedUid: reqData.linkedUid ?? null,
      },
    };
  }

  if (!uid) {
    throw new HttpsError("unauthenticated", "로그인이 필요하거나 요청 식별자가 필요합니다.");
  }
  const cSnap = await db.collection(PARENTAL_CONSENTS_COLLECTION).doc(uid).get();
  if (!cSnap.exists) return {record: null};
  const cData = cSnap.data()!;
  return {
    record: {
      status: cData.status ?? "none",
      consentVersion: cData.consentVersion,
      verificationMethod: cData.verificationMethod ?? GMAIL_REPLY_METHOD_ID,
      targetInviteCode: cData.targetInviteCode ?? targetInviteCode,
      targetUid: uid,
      consentedAt: cData.consentedAt instanceof Timestamp ? cData.consentedAt.toDate().toISOString() : null,
      revokedAt: cData.revokedAt instanceof Timestamp ? cData.revokedAt.toDate().toISOString() : null,
      parentIdentifierMasked: cData.parentIdentifierMasked ?? null,
      requestId: cData.requestId ?? null,
    },
  };
}

export async function handleRevokeParentalConsent(
  db: Firestore,
  request: CallableRequest,
): Promise<Record<string, unknown>> {
  const data = (request.data ?? {}) as Record<string, unknown>;
  const targetInviteCode = typeof data.targetInviteCode === "string" ? data.targetInviteCode.trim() : "";
  const requestId = typeof data.requestId === "string" ? data.requestId.trim() : "";
  const statusPollSecret = typeof data.statusPollSecret === "string" ? data.statusPollSecret.trim() : "";
  const uid = request.auth?.uid ?? null;

  let authorized = false;
  if (requestId) {
    const reqRef = db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).doc(requestId);
    const reqSnap = await reqRef.get();
    if (reqSnap.exists) {
      const reqData = reqSnap.data()!;
      const secretOk =
        Boolean(statusPollSecret) &&
        safeSecretMatch(sha256Hex(statusPollSecret), String(reqData.statusPollSecretHash ?? ""));
      const uidOk = Boolean(uid && reqData.targetUid && reqData.targetUid === uid);
      if (secretOk || uidOk) {
        authorized = true;
        await reqRef.set({
          status: "revoked",
          revokedAt: FieldValue.serverTimestamp(),
        }, {merge: true});
      }
    }
  }
  if (uid) {
    authorized = true;
    await db.collection(PARENTAL_CONSENTS_COLLECTION).doc(uid).set({
      status: "revoked",
      revokedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  } else if (authorized && targetInviteCode) {
    const docId = consentDocId(null, targetInviteCode);
    await db.collection(PARENTAL_CONSENTS_COLLECTION).doc(docId).set({
      status: "revoked",
      revokedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  }
  if (!authorized) {
    throw new HttpsError("permission-denied", "권한이 없습니다.");
  }
  return {revoked: true};
}

export async function handleConfirmParentalConsentReply(
  db: Firestore,
  body: Record<string, unknown>,
  providedSecret: string,
  expectedSecret: string,
): Promise<{statusCode: number; body: Record<string, unknown>}> {
  if (!safeSecretMatch(providedSecret, expectedSecret)) {
    return {statusCode: 403, body: {ok: false, reason: "forbidden"}};
  }
  const token = typeof body.token === "string" ? body.token.trim().toUpperCase() : "";
  const senderEmail = normalizeEmail(body.senderEmail);
  const gmailMessageId = typeof body.gmailMessageId === "string" ? body.gmailMessageId.trim() : "";

  if (!token || !EMAIL_REGEX.test(senderEmail)) {
    return {statusCode: 400, body: {ok: false, reason: "invalid_payload"}};
  }

  const tokenHash = sha256Hex(token);
  const senderHash = sha256Hex(senderEmail);

  const qSnap = await db
    .collection(PARENTAL_CONSENT_REQUESTS_COLLECTION)
    .where("tokenHash", "==", tokenHash)
    .limit(1)
    .get();

  if (qSnap.empty) {
    return {statusCode: 404, body: {ok: false, reason: "request_not_found"}};
  }

  const reqDoc = qSnap.docs[0];
  const reqData = reqDoc.data();

  if (reqData.status === "consented") {
    return {statusCode: 200, body: {ok: true, alreadyConsented: true}};
  }
  if (reqData.status !== "pending") {
    return {statusCode: 409, body: {ok: false, reason: "invalid_status"}};
  }
  const expiresAt = reqData.expiresAt instanceof Timestamp ? reqData.expiresAt.toMillis() : 0;
  if (expiresAt > 0 && Date.now() > expiresAt) {
    await reqDoc.ref.set({status: "expired", updatedAt: FieldValue.serverTimestamp()}, {merge: true});
    return {statusCode: 410, body: {ok: false, reason: "expired"}};
  }
  if (!safeSecretMatch(senderHash, String(reqData.parentEmailHash ?? ""))) {
    return {statusCode: 403, body: {ok: false, reason: "sender_mismatch"}};
  }

  const targetUid = typeof reqData.targetUid === "string" ? reqData.targetUid : null;
  const targetInviteCode = String(reqData.targetInviteCode ?? "");
  const cDocId = consentDocId(targetUid, targetInviteCode);
  const purpose = reqData.purpose === "age_change" ? "age_change" : "online_consent";

  await db.runTransaction(async (tx) => {
    tx.set(reqDoc.ref, {
      status: "consented",
      consentedAt: FieldValue.serverTimestamp(),
      gmailMessageId: gmailMessageId || null,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    // 연령대 변경 확인은 온라인 이용 동의가 아니므로 동의 문서를 만들지 않는다.
    if (purpose === "online_consent") tx.set(db.collection(PARENTAL_CONSENTS_COLLECTION).doc(cDocId), {
      status: "consented",
      consentedAt: FieldValue.serverTimestamp(),
      consentVersion: reqData.consentVersion,
      verificationMethod: reqData.verificationMethod ?? GMAIL_REPLY_METHOD_ID,
      parentEmailHash: reqData.parentEmailHash,
      parentIdentifierMasked: reqData.parentIdentifierMasked ?? null,
      targetInviteCode,
      targetUid,
      requestId: reqDoc.id,
      gmailMessageId: gmailMessageId || null,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  });

  return {statusCode: 200, body: {ok: true, consentId: cDocId}};
}
