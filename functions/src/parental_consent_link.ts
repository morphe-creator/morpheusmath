import {FieldValue, Firestore, Timestamp} from "firebase-admin/firestore";
import {CallableRequest, HttpsError} from "firebase-functions/v2/https";
import {
  GMAIL_REPLY_METHOD_ID,
  PARENTAL_CONSENT_REQUESTS_COLLECTION,
  PARENTAL_CONSENTS_COLLECTION,
  safeSecretMatch,
  sha256Hex,
} from "./parental_consent";

export const PURPOSE_ONLINE = "online_consent";
export const PURPOSE_AGE_CHANGE = "age_change";

function millis(value: unknown): number {
  return value instanceof Timestamp ? value.toMillis() : 0;
}

function requestPurpose(data: Record<string, unknown>): string {
  return data.purpose === PURPOSE_AGE_CHANGE ? PURPOSE_AGE_CHANGE : PURPOSE_ONLINE;
}

/**
 * 로그인 직후: 부모가 답장으로 확인한 온라인 이용 동의를 로그인한 uid·아이디코드에 한 번만 연결한다.
 * requestId + statusPollSecret 을 확인한다. 다른 uid 에 이미 연결된 요청, 철회·만료·미확인 요청은 거절한다.
 */
export async function handleLinkParentalConsentToAccount(
  db: Firestore,
  request: CallableRequest,
): Promise<Record<string, unknown>> {
  const uid = request.auth?.uid ?? null;
  if (!uid) throw new HttpsError("unauthenticated", "로그인 후 동의를 연결할 수 있어요.");
  const data = (request.data ?? {}) as Record<string, unknown>;
  const requestId = typeof data.requestId === "string" ? data.requestId.trim() : "";
  const secret = typeof data.statusPollSecret === "string" ? data.statusPollSecret.trim() : "";
  if (!requestId || !secret) {
    throw new HttpsError("invalid-argument", "동의 요청 정보가 없습니다.");
  }

  const reqRef = db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).doc(requestId);
  const consentRef = db.collection(PARENTAL_CONSENTS_COLLECTION).doc(uid);
  const userRef = db.collection("users").doc(uid);

  return db.runTransaction(async (tx) => {
    const reqSnap = await tx.get(reqRef);
    if (!reqSnap.exists) return {linked: false, reason: "not_found"};
    const req = (reqSnap.data() ?? {}) as Record<string, unknown>;
    if (!safeSecretMatch(sha256Hex(secret), String(req.statusPollSecretHash ?? ""))) {
      throw new HttpsError("permission-denied", "권한이 없습니다.");
    }
    if (requestPurpose(req) !== PURPOSE_ONLINE) {
      return {linked: false, reason: "wrong_purpose"};
    }
    const status = String(req.status ?? "");
    if (status === "revoked") return {linked: false, reason: "revoked"};
    if (status !== "consented") {
      const exp = millis(req.expiresAt);
      if (status === "expired" || (status === "pending" && exp > 0 && Date.now() > exp)) {
        return {linked: false, reason: "expired"};
      }
      return {linked: false, reason: "not_consented"};
    }

    const linkedUid = typeof req.linkedUid === "string" ? req.linkedUid : null;
    const requestedByUid = typeof req.targetUid === "string" ? req.targetUid : null;
    if (linkedUid && linkedUid !== uid) return {linked: false, reason: "already_linked"};
    if (!linkedUid && requestedByUid && requestedByUid !== uid) {
      return {linked: false, reason: "already_linked"};
    }

    const consentSnap = await tx.get(consentRef);
    const existing = consentSnap.exists ? ((consentSnap.data() ?? {}) as Record<string, unknown>) : null;
    if (linkedUid === uid) {
      if (existing && existing.status === "revoked") return {linked: false, reason: "revoked"};
      return {
        linked: true,
        alreadyLinked: true,
        targetUid: uid,
        targetInviteCode: existing?.targetInviteCode ?? req.boundInviteCode ?? req.targetInviteCode,
      };
    }

    const userSnap = await tx.get(userRef);
    const accountCodeRaw = userSnap.exists ? userSnap.get("inviteCode") : null;
    const accountCode = typeof accountCodeRaw === "string" ? accountCodeRaw.trim() : "";
    const requestedCode = String(req.targetInviteCode ?? "").trim();
    // 기존 학생: 요청 때 쓴 아이디코드가 로그인한 계정의 아이디코드와 다르면 다른 계정으로 본다.
    if (requestedCode && !requestedCode.toUpperCase().startsWith("LOCAL-")) {
      if (!accountCode || accountCode.toUpperCase() !== requestedCode.toUpperCase()) {
        return {linked: false, reason: "code_mismatch"};
      }
    }
    // 이 계정에 보호자가 철회한 기록이 있으면 이전 요청으로 다시 열지 않는다.
    if (existing && existing.status === "revoked" && existing.requestId !== requestId) {
      const revokedAt = millis(existing.revokedAt);
      const consentedAt = millis(req.consentedAt);
      if (revokedAt === 0 || consentedAt === 0 || consentedAt <= revokedAt) {
        return {linked: false, reason: "revoked"};
      }
    }

    const boundCode = accountCode || requestedCode;
    tx.set(consentRef, {
      status: "consented",
      consentedAt: req.consentedAt ?? FieldValue.serverTimestamp(),
      consentVersion: req.consentVersion ?? null,
      verificationMethod: req.verificationMethod ?? GMAIL_REPLY_METHOD_ID,
      parentEmailHash: req.parentEmailHash ?? null,
      parentIdentifierMasked: req.parentIdentifierMasked ?? null,
      targetInviteCode: boundCode,
      targetUid: uid,
      linkedUid: uid,
      requestId,
      purpose: PURPOSE_ONLINE,
      linkedAt: FieldValue.serverTimestamp(),
      revokedAt: null,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    tx.set(reqRef, {
      linkedUid: uid,
      boundInviteCode: boundCode,
      linkedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    // 로그인 전 만들어진 임시 동의 문서(code_...)는 계정 문서로 옮겼으므로 연결 표시만 남긴다.
    if (!requestedByUid && requestedCode) {
      const legacyId = "code_" + sha256Hex(requestedCode.toUpperCase()).slice(0, 24);
      tx.set(db.collection(PARENTAL_CONSENTS_COLLECTION).doc(legacyId), {
        status: "linked",
        linkedUid: uid,
        updatedAt: FieldValue.serverTimestamp(),
      }, {merge: true});
    }

    return {linked: true, alreadyLinked: false, targetUid: uid, targetInviteCode: boundCode};
  });
}

/** 계정 삭제 때 이 uid 의 동의 문서와 연결된 요청 기록을 지운다. */
export async function handleDeleteMyParentalConsentRecords(
  db: Firestore,
  request: CallableRequest,
): Promise<Record<string, unknown>> {
  const uid = request.auth?.uid ?? null;
  if (!uid) throw new HttpsError("unauthenticated", "로그인이 필요합니다.");
  const refs = new Map<string, FirebaseFirestore.DocumentReference>();
  const consentRef = db.collection(PARENTAL_CONSENTS_COLLECTION).doc(uid);
  refs.set(consentRef.path, consentRef);
  for (const field of ["linkedUid", "targetUid"]) {
    const snap = await db.collection(PARENTAL_CONSENT_REQUESTS_COLLECTION).where(field, "==", uid).get();
    for (const doc of snap.docs) refs.set(doc.ref.path, doc.ref);
    const csnap = await db.collection(PARENTAL_CONSENTS_COLLECTION).where(field, "==", uid).get();
    for (const doc of csnap.docs) refs.set(doc.ref.path, doc.ref);
  }
  const batch = db.batch();
  for (const ref of refs.values()) batch.delete(ref);
  await batch.commit();
  return {deleted: refs.size};
}
