import {advanceLobbyStars, isLobbyRoom, pickLobbyStar} from "./lobby_stars";
import {getSailPracticeRanking, sailRankingUid, submitSailPracticeResult} from "./sailPracticeRanking";
import {finishReferralReward, getMyReferralStatus, referralUid, registerReferralCode, takeReferralReward} from "./referrals";
import {createHash} from "crypto";
import {initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {getAuth} from "firebase-admin/auth";
import {getMessaging} from "firebase-admin/messaging";
import {setGlobalOptions} from "firebase-functions/v2";
import {defineSecret} from "firebase-functions/params";
import {onCall, onRequest, HttpsError, CallableRequest} from "firebase-functions/v2/https";
import {handleConfirmParentalConsentReply, handleGetParentalConsentStatus, handleRequestParentalConsentEmail, handleRevokeParentalConsent} from "./parental_consent";
import {onDocumentCreated, onDocumentDeleted, onDocumentUpdated} from "firebase-functions/v2/firestore";
import {onSchedule} from "firebase-functions/v2/scheduler";
import {androidpublisher, androidpublisher_v3, auth as googleAuth} from "@googleapis/androidpublisher";

initializeApp();

/** Seoul region. Must be set before any function is defined (incl. Firestore triggers). */
const REGION = "asia-northeast3";

setGlobalOptions({
  region: REGION,
  maxInstances: 20,
});

const adminDb = getFirestore();

async function sendHomeworkPush(uid: string, title: string, body: string, assignmentId: string): Promise<void> {
  const snap = await adminDb.collection("users").doc(uid).collection("fcmTokens").get();
  const tokens = snap.docs.map((doc) => doc.data().token).filter((token): token is string => typeof token === "string" && token.length > 0);
  if (tokens.length === 0) return;
  const result = await getMessaging().sendEachForMulticast({
    tokens,
    notification: {title, body},
    data: {type: "homework", assignmentId},
    android: {notification: {channelId: "homework", sound: "default"}},
    apns: {payload: {aps: {sound: "default", badge: 1}}},
  });
  const stale = result.responses
    .map((response, index) => ({response, token: tokens[index]}))
    .filter(({response}) => response.error?.code === "messaging/registration-token-not-registered" || response.error?.code === "messaging/invalid-registration-token");
  await Promise.all(snap.docs.filter((doc) => stale.some(({token}) => doc.data().token === token)).map((doc) => doc.ref.delete()));
}

export const notifyHomeworkAssigned = onDocumentCreated("assignments/{assignmentId}", async (event) => {
  const data = event.data?.data();
  if (!data || data.status !== "assigned" || typeof data.studentUid !== "string") return;
  await sendHomeworkPush(data.studentUid, "새 숙제가 도착했어요", `${data.titleKo ?? "숙제"}을(를) 확인해 주세요.`, event.params.assignmentId);
});

export const notifyHomeworkCompleted = onDocumentUpdated("assignments/{assignmentId}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after || before.status === after.status || after.status !== "completed" || typeof after.teacherUid !== "string") return;
  const score = typeof after.completedScore === "number" ? ` · ${after.completedScore}점` : "";
  await sendHomeworkPush(after.teacherUid, "숙제가 완료되었어요", `${after.titleKo ?? "숙제"} 완료${score}`, event.params.assignmentId);
});

const xaiApiKey = defineSecret("XAI_API_KEY");
const openaiApiKey = defineSecret("OPENAI_API_KEY");

const GROK_TEXT_MODEL = "grok-4-1-fast-non-reasoning";
const GROK_VISION_MODEL = "grok-4-1-fast";
const XAI_CHAT_URL = "https://api.x.ai/v1/chat/completions";

const OPENAI_TEXT_MODEL = "gpt-4.1-mini";
const OPENAI_VISION_MODEL = "gpt-4.1-mini";
const OPENAI_CHAT_URL = "https://api.openai.com/v1/chat/completions";

const MAX_TOKENS_CAP = 8192;
const MAX_IMAGE_BASE64_TOTAL = 4 * 1024 * 1024; // 4MB raw base64 chars

/**
 * Soft per-uid rate note: in-memory last-call timestamps.
 * Cold starts / multi-instance mean this is best-effort only (not a hard quota).
 */
const lastCallByUid = new Map<string, number>();
const MIN_INTERVAL_MS = 1000;

type Provider = "grok" | "openai" | "gemini" | "auto";
type Mode = "text" | "vision";

interface VisionImage {
  mimeType: string;
  base64: string;
}

interface AiCompleteRequest {
  provider?: Provider;
  mode?: Mode;
  prompt?: string;
  maxTokens?: number;
  preferJsonObject?: boolean;
  model?: string;
  images?: VisionImage[];
}

interface ChatMessageContentPart {
  type: "text" | "image_url";
  text?: string;
  image_url?: {url: string};
}

interface ChatMessage {
  role: "user" | "system" | "assistant";
  content: string | ChatMessageContentPart[];
}

function requireAuth(request: CallableRequest): string {
  if (!request.auth?.uid) {
    throw new HttpsError("unauthenticated", "로그인이 필요합니다.");
  }
  return request.auth.uid;
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

const TRANSIENT_HTTP_STATUSES = new Set([429, 500, 502, 503, 504]);

function isTransientHttpStatus(status: number): boolean {
  return TRANSIENT_HTTP_STATUSES.has(status);
}

function isTransientNetworkError(err: unknown): boolean {
  if (err instanceof HttpsError) return false;
  if (err instanceof TypeError) return true;
  const msg = err instanceof Error ? err.message : String(err);
  return /fetch failed|network|ECONNRESET|ETIMEDOUT|ENOTFOUND|EAI_AGAIN|socket|aborted|timeout/i.test(msg);
}

function httpStatusFromError(err: unknown): number | undefined {
  const tagged = err as {httpStatus?: number};
  if (typeof tagged.httpStatus === "number") return tagged.httpStatus;
  const msg = err instanceof Error ? err.message : String(err);
  const match = msg.match(/요청 실패 \((\d+)\)/);
  return match ? Number(match[1]) : undefined;
}

function briefError(err: unknown, max = 200): string {
  const msg = err instanceof Error ? err.message : String(err);
  return msg.slice(0, max);
}

/** Keep a minimum interval, but wait instead of failing mid multi-step analysis. */
async function softRateLimit(uid: string): Promise<void> {
  while (true) {
    const now = Date.now();
    const prev = lastCallByUid.get(uid);
    if (prev == null || now - prev >= MIN_INTERVAL_MS) {
      lastCallByUid.set(uid, now);
      return;
    }
    await sleep(MIN_INTERVAL_MS - (now - prev));
  }
}

function clampMaxTokens(value: unknown): number {
  const n = typeof value === "number" && Number.isFinite(value) ? value : 800;
  return Math.max(1, Math.min(MAX_TOKENS_CAP, Math.floor(n)));
}

async function callOpenAiCompatibleChat(opts: {
  url: string;
  apiKey: string;
  model: string;
  messages: ChatMessage[];
  maxTokens: number;
  preferJsonObject: boolean;
  label: string;
}): Promise<string> {
  const baseBody: Record<string, unknown> = {
    model: opts.model,
    messages: opts.messages,
    max_tokens: opts.maxTokens,
  };

  const attempt = async (withJson: boolean): Promise<Response> => {
    const body = {...baseBody};
    if (withJson) {
      body.response_format = {type: "json_object"};
    }
    return fetch(opts.url, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${opts.apiKey}`,
      },
      body: JSON.stringify(body),
    });
  };

  const isJsonFormatRejection = (status: number, errText: string): boolean => {
    const lower = errText.toLowerCase();
    return (
      lower.includes("response_format") ||
      lower.includes("json_object") ||
      lower.includes("json mode") ||
      status === 400
    );
  };

  const throwHttpFailure = (status: number, errText: string): never => {
    const err = new HttpsError(
      "internal",
      `${opts.label} 요청 실패 (${status}): ${errText.slice(0, 400)}`,
    ) as HttpsError & {httpStatus?: number};
    err.httpStatus = status;
    throw err;
  };

  const fetchAttempt = async (withJson: boolean): Promise<Response> => {
    try {
      return await attempt(withJson);
    } catch (err) {
      if (isTransientNetworkError(err)) {
        const wrapped = new Error(
          err instanceof Error ? err.message : String(err),
        ) as Error & {transientNetwork?: boolean};
        wrapped.transientNetwork = true;
        throw wrapped;
      }
      throw new HttpsError(
        "internal",
        `${opts.label} 요청 실패: ${briefError(err, 400)}`,
      );
    }
  };

  const runOnce = async (): Promise<string> => {
    let res = await fetchAttempt(opts.preferJsonObject);
    if (!res.ok && opts.preferJsonObject) {
      const errText = await res.text();
      if (isJsonFormatRejection(res.status, errText)) {
        res = await fetchAttempt(false);
        if (!res.ok) {
          const retryText = await res.text();
          throwHttpFailure(res.status, retryText || errText);
        }
      } else {
        throwHttpFailure(res.status, errText);
      }
    } else if (!res.ok) {
      const errText = await res.text();
      throwHttpFailure(res.status, errText);
    }

    const data = (await res.json()) as {
      choices?: Array<{message?: {content?: string | null}}>;
    };
    const text = data.choices?.[0]?.message?.content?.trim() ?? "";
    if (!text) {
      throw new HttpsError("internal", `${opts.label}가 빈 응답을 반환했습니다.`);
    }
    return text;
  };

  try {
    return await runOnce();
  } catch (err) {
    const status = httpStatusFromError(err);
    const transient =
      (typeof status === "number" && isTransientHttpStatus(status)) ||
      (err as {transientNetwork?: boolean}).transientNetwork === true ||
      isTransientNetworkError(err);
    if (!transient) throw err;
    await sleep(1000);
    return runOnce();
  }
}

function buildMessages(mode: Mode, prompt: string, images: VisionImage[]): ChatMessage[] {
  if (mode === "vision") {
    const parts: ChatMessageContentPart[] = [{type: "text", text: prompt}];
    for (const img of images) {
      parts.push({
        type: "image_url",
        image_url: {
          url: `data:${img.mimeType};base64,${img.base64}`,
        },
      });
    }
    return [{role: "user", content: parts}];
  }
  return [{role: "user", content: prompt}];
}

async function callOpenAi(opts: {
  apiKey: string;
  mode: Mode;
  messages: ChatMessage[];
  maxTokens: number;
  preferJsonObject: boolean;
  model?: string;
}): Promise<string> {
  const model =
    (opts.model && opts.model.trim()) ||
    (opts.mode === "vision" ? OPENAI_VISION_MODEL : OPENAI_TEXT_MODEL);
  return callOpenAiCompatibleChat({
    url: OPENAI_CHAT_URL,
    apiKey: opts.apiKey,
    model,
    messages: opts.messages,
    maxTokens: opts.maxTokens,
    preferJsonObject: opts.preferJsonObject,
    label: "OpenAI",
  });
}

async function callGrok(opts: {
  apiKey: string;
  mode: Mode;
  messages: ChatMessage[];
  maxTokens: number;
  preferJsonObject: boolean;
  model?: string;
}): Promise<string> {
  const model =
    (opts.model && opts.model.trim()) ||
    (opts.mode === "vision" ? GROK_VISION_MODEL : GROK_TEXT_MODEL);
  return callOpenAiCompatibleChat({
    url: XAI_CHAT_URL,
    apiKey: opts.apiKey,
    model,
    messages: opts.messages,
    maxTokens: opts.maxTokens,
    preferJsonObject: opts.preferJsonObject,
    label: "xAI",
  });
}

/**
 * GPT 우선, 실패 시 Grok. provider가 grok/openai면 해당만 사용.
 * gemini는 아직 서버 미지원.
 */
export const aiComplete = onCall(
  {
    region: REGION,
    // Callable clients reach the Cloud Run front door without a Google IAM
    // token. Firebase Auth is enforced explicitly by requireAuth() below.
    invoker: "public",
    secrets: [xaiApiKey, openaiApiKey],
    timeoutSeconds: 120,
    memory: "512MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    await softRateLimit(uid);

    const data = (request.data ?? {}) as AiCompleteRequest;
    const rawProvider = data.provider;
    const provider: Provider =
      rawProvider === "grok" ||
      rawProvider === "openai" ||
      rawProvider === "gemini" ||
      rawProvider === "auto"
        ? rawProvider
        : "auto";
    const mode: Mode = data.mode === "vision" ? "vision" : "text";
    const prompt = typeof data.prompt === "string" ? data.prompt.trim() : "";

    if (!prompt) {
      throw new HttpsError("invalid-argument", "prompt가 비어 있습니다.");
    }
    if (provider === "gemini") {
      throw new HttpsError(
        "failed-precondition",
        "서버 프록시는 아직 gemini를 지원하지 않습니다.",
      );
    }

    const maxTokens = clampMaxTokens(data.maxTokens);
    const preferJsonObject = Boolean(data.preferJsonObject);
    const images = Array.isArray(data.images) ? data.images : [];
    const explicitModel =
      typeof data.model === "string" && data.model.trim()
        ? data.model.trim()
        : undefined;

    if (mode === "vision") {
      if (images.length === 0) {
        throw new HttpsError(
          "invalid-argument",
          "vision 모드에는 images가 필요합니다.",
        );
      }
      let total = 0;
      for (const img of images) {
        if (!img?.mimeType || !img?.base64) {
          throw new HttpsError(
            "invalid-argument",
            "images 항목에 mimeType/base64가 필요합니다.",
          );
        }
        total += img.base64.length;
      }
      if (total > MAX_IMAGE_BASE64_TOTAL) {
        throw new HttpsError(
          "invalid-argument",
          "이미지 base64 총합이 4MB를 초과합니다.",
        );
      }
    }

    const messages = buildMessages(mode, prompt, images);
    const openaiKey = openaiApiKey.value();
    const xaiKey = xaiApiKey.value();
    console.info("[aiComplete] request", {
      uid,
      provider,
      mode,
      preferJsonObject,
      maxTokens,
      openaiConfigured: Boolean(openaiKey),
      xaiConfigured: Boolean(xaiKey),
    });

    const tryOpenAi = async (): Promise<string> => {
      if (!openaiKey) {
        throw new HttpsError(
          "failed-precondition",
          "서버에 OPENAI_API_KEY 시크릿이 설정되지 않았습니다.",
        );
      }
      return callOpenAi({
        apiKey: openaiKey,
        mode,
        messages,
        maxTokens,
        preferJsonObject,
        model: explicitModel,
      });
    };

    const tryGrok = async (): Promise<string> => {
      if (!xaiKey) {
        throw new HttpsError(
          "failed-precondition",
          "서버에 XAI_API_KEY 시크릿이 설정되지 않았습니다.",
        );
      }
      return callGrok({
        apiKey: xaiKey,
        mode,
        messages,
        maxTokens,
        preferJsonObject,
        model: explicitModel,
      });
    };

    if (provider === "openai") {
      try {
        const text = await tryOpenAi();
        console.info("[aiComplete] success", {uid, providerUsed: "openai", mode});
        return {text, providerUsed: "openai"};
      } catch (openaiErr) {
        if (!xaiKey) throw openaiErr;
        console.warn("[aiComplete] openai failed; trying grok", {
          uid,
          mode,
          error: briefError(openaiErr, 240),
        });
        try {
          const text = await tryGrok();
          console.info("[aiComplete] success", {
            uid,
            providerUsed: "grok",
            fallbackFrom: "openai",
            mode,
          });
          return {
            text,
            providerUsed: "grok",
            fallbackFrom: "openai",
            openaiError: briefError(openaiErr, 200),
          };
        } catch (grokErr) {
          console.error("[aiComplete] both providers failed", {
            uid,
            mode,
            openaiError: briefError(openaiErr, 180),
            grokError: briefError(grokErr, 180),
          });
          throw new HttpsError(
            "internal",
            `GPT·Grok 모두 실패. GPT: ${briefError(openaiErr, 180)} / Grok: ${briefError(grokErr, 180)}`,
          );
        }
      }
    }
    if (provider === "grok") {
      const text = await tryGrok();
      console.info("[aiComplete] success", {uid, providerUsed: "grok", mode});
      return {text, providerUsed: "grok"};
    }

    // auto (default): GPT first, then Grok
    try {
      const text = await tryOpenAi();
      console.info("[aiComplete] success", {uid, providerUsed: "openai", mode});
      return {text, providerUsed: "openai"};
    } catch (openaiErr) {
      console.warn("[aiComplete] openai failed; trying grok", {
        uid,
        mode,
        error: openaiErr instanceof Error ? openaiErr.message.slice(0, 240) : String(openaiErr).slice(0, 240),
      });
      try {
        const text = await tryGrok();
        console.info("[aiComplete] success", {uid, providerUsed: "grok", fallbackFrom: "openai", mode});
        return {
          text,
          providerUsed: "grok",
          fallbackFrom: "openai",
          openaiError:
            openaiErr instanceof Error
              ? openaiErr.message.slice(0, 200)
              : String(openaiErr).slice(0, 200),
        };
      } catch (grokErr) {
        console.error("[aiComplete] both providers failed", {
          uid,
          mode,
          openaiError: openaiErr instanceof Error ? openaiErr.message.slice(0, 180) : String(openaiErr).slice(0, 180),
          grokError: grokErr instanceof Error ? grokErr.message.slice(0, 180) : String(grokErr).slice(0, 180),
        });
        const oMsg =
          openaiErr instanceof Error ? openaiErr.message : String(openaiErr);
        const gMsg =
          grokErr instanceof Error ? grokErr.message : String(grokErr);
        throw new HttpsError(
          "internal",
          `GPT·Grok 모두 실패. GPT: ${oMsg.slice(0, 180)} / Grok: ${gMsg.slice(0, 180)}`,
        );
      }
    }
  },
);

const PURCHASE_PRODUCTS: Record<string, number> = {
  stars_75: 75,
  stars_150: 150,
  stars_300: 300,
  stars_600: 600,
  stars_2200: 2200,
  stars_4000: 4000,
  stars_8500: 8500,
  teacher_monthly: 0,
  teacher_seats_10: 0,
};

const ADMIN_EMAILS = new Set([
  "morpheschool@gmail.com",
]);

function purchaseDocId(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}

/** android/app/build.gradle.kts applicationId */
const PLAY_PACKAGE_NAME = "com.morpheus_academy.app";
const TEACHER_SUB_PRODUCT = "teacher_monthly";

let publisherClient: androidpublisher_v3.Androidpublisher | null = null;

/** 기본 Functions 서비스 계정(ADC)으로 Play Developer API 를 부른다. 키 파일 없음. */
function playPublisher(): androidpublisher_v3.Androidpublisher {
  if (!publisherClient) {
    const auth = new googleAuth.GoogleAuth({
      scopes: ["https://www.googleapis.com/auth/androidpublisher"],
    });
    publisherClient = androidpublisher({version: "v3", auth});
  }
  return publisherClient;
}

function playErrorStatus(err: unknown): number {
  const e = err as {code?: unknown; response?: {status?: unknown}};
  if (typeof e?.code === "number") return e.code;
  if (typeof e?.response?.status === "number") return e.response.status;
  return 0;
}

function toPlayHttpsError(err: unknown, label: string): HttpsError {
  if (err instanceof HttpsError) return err;
  const status = playErrorStatus(err);
  const msg = err instanceof Error ? err.message.slice(0, 200) : String(err).slice(0, 200);
  console.error(`[${label}] Play API error`, {status, msg});
  if (status === 400 || status === 404 || status === 410) {
    return new HttpsError("invalid-argument", "Google Play 에서 확인되지 않는 구매입니다.");
  }
  if (status === 401 || status === 403) {
    return new HttpsError("failed-precondition", "서버의 Google Play 검증 권한이 설정되지 않았습니다.");
  }
  return new HttpsError("unavailable", "Google Play 구매 확인에 실패했습니다. 잠시 후 다시 시도하세요.");
}

interface VerifiedProduct {
  orderId: string | null;
  acknowledged: boolean;
  consumed: boolean;
}

/** 일회성 상품(별 팩·좌석 팩). purchaseState 0(PURCHASED) 만 통과. */
async function verifyPlayProduct(productId: string, token: string): Promise<VerifiedProduct> {
  try {
    const res = await playPublisher().purchases.products.get({
      packageName: PLAY_PACKAGE_NAME,
      productId,
      token,
    });
    const d = res.data;
    if (d.purchaseState !== 0) {
      throw new HttpsError(
        "failed-precondition",
        d.purchaseState === 2 ? "결제가 아직 대기 중입니다." : "취소되었거나 완료되지 않은 구매입니다.",
      );
    }
    return {
      orderId: d.orderId ?? null,
      acknowledged: d.acknowledgementState === 1,
      consumed: d.consumptionState === 1,
    };
  } catch (err) {
    throw toPlayHttpsError(err, "verifyPlayProduct");
  }
}

async function acknowledgePlayProduct(productId: string, token: string): Promise<void> {
  try {
    await playPublisher().purchases.products.acknowledge({
      packageName: PLAY_PACKAGE_NAME, productId, token, requestBody: {},
    });
  } catch (err) {
    console.warn("[acknowledgePlayProduct]", {productId, status: playErrorStatus(err)});
  }
}

async function consumePlayProduct(productId: string, token: string): Promise<void> {
  try {
    await playPublisher().purchases.products.consume({
      packageName: PLAY_PACKAGE_NAME, productId, token,
    });
  } catch (err) {
    // 앱이 먼저 consume 했으면 실패할 수 있다. 지급은 토큰 기준으로 한 번만 되므로 기록만 한다.
    console.warn("[consumePlayProduct]", {productId, status: playErrorStatus(err)});
  }
}

interface VerifiedSubscription {
  active: boolean;
  state: string;
  expiresAt: string | null;
  orderId: string | null;
  needsAck: boolean;
}

async function verifyPlaySubscription(productId: string, token: string): Promise<VerifiedSubscription> {
  try {
    const res = await playPublisher().purchases.subscriptionsv2.get({
      packageName: PLAY_PACKAGE_NAME,
      token,
    });
    const d = res.data;
    const items = (d.lineItems ?? []).filter((li) => li.productId === productId);
    if (items.length === 0) {
      throw new HttpsError("invalid-argument", "구독 상품이 일치하지 않습니다.");
    }
    let expiryMs = 0;
    for (const li of items) {
      const ms = li.expiryTime ? Date.parse(li.expiryTime) : NaN;
      if (Number.isFinite(ms) && ms > expiryMs) expiryMs = ms;
    }
    const state = d.subscriptionState ?? "SUBSCRIPTION_STATE_UNSPECIFIED";
    const entitledState = state === "SUBSCRIPTION_STATE_ACTIVE" ||
      state === "SUBSCRIPTION_STATE_IN_GRACE_PERIOD" ||
      state === "SUBSCRIPTION_STATE_CANCELED"; // 취소해도 만료 전까지는 이용 가능
    return {
      active: entitledState && expiryMs > Date.now(),
      state,
      expiresAt: expiryMs > 0 ? new Date(expiryMs).toISOString() : null,
      orderId: items[0]?.latestSuccessfulOrderId ?? null,
      needsAck: d.acknowledgementState === "ACKNOWLEDGEMENT_STATE_PENDING",
    };
  } catch (err) {
    throw toPlayHttpsError(err, "verifyPlaySubscription");
  }
}

async function acknowledgePlaySubscription(productId: string, token: string): Promise<void> {
  try {
    await playPublisher().purchases.subscriptions.acknowledge({
      packageName: PLAY_PACKAGE_NAME, subscriptionId: productId, token, requestBody: {},
    });
  } catch (err) {
    console.warn("[acknowledgePlaySubscription]", {productId, status: playErrorStatus(err)});
  }
}

/** billing 이 실제로 유효한지. 만료 시각이 지났으면 false. */
function teacherSubIsActive(billing: Record<string, unknown> | undefined): boolean {
  if (!billing || billing.teacherSubActive !== true) return false;
  const exp = typeof billing.teacherSubExpiresAt === "string" ? Date.parse(billing.teacherSubExpiresAt) : NaN;
  return Number.isFinite(exp) && exp > Date.now();
}

/**
 * 플레이 구매 토큰을 서버에 남긴다.
 * 같은 토큰은 한 계정에만 기록된다. 선생님 월 구독이면 users/{uid}.billing 을 켠다.
 * 클라이언트는 billing 과 purchaseRecords 를 직접 쓰지 못한다.
 */
export const recordPurchase = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as {
      productId?: string;
      purchaseToken?: string;
      orderId?: string;
      platform?: string;
    };
    const productId = typeof data.productId === "string" ? data.productId.trim() : "";
    const purchaseToken = typeof data.purchaseToken === "string" ? data.purchaseToken.trim() : "";
    const orderId = typeof data.orderId === "string" && data.orderId.trim()
      ? data.orderId.trim()
      : null;
    const platform = data.platform === "ios" ? "ios" : "android";
    if (!(productId in PURCHASE_PRODUCTS)) {
      throw new HttpsError("invalid-argument", "알 수 없는 상품입니다.");
    }
    if (purchaseToken.length < 8 || purchaseToken.length > 4096) {
      throw new HttpsError("invalid-argument", "구매 토큰이 올바르지 않습니다.");
    }
    if (platform !== "android") {
      throw new HttpsError("failed-precondition", "iOS 구매 검증은 아직 지원하지 않습니다.");
    }

    const id = purchaseDocId(purchaseToken);
    const ref = adminDb.collection("purchaseRecords").doc(id);
    const now = new Date().toISOString();
    const existing = await ref.get();
    if (existing.exists && existing.get("uid") !== uid) {
      throw new HttpsError("already-exists", "이미 다른 계정에 기록된 구매입니다.");
    }

    // 서버에서 Google Play 로 직접 확인한다. 클라이언트가 보낸 orderId 는 참고용.
    let verifiedOrderId: string | null = null;
    let subscription: VerifiedSubscription | null = null;
    if (productId === TEACHER_SUB_PRODUCT) {
      subscription = await verifyPlaySubscription(productId, purchaseToken);
      verifiedOrderId = subscription.orderId;
      if (subscription.needsAck) await acknowledgePlaySubscription(productId, purchaseToken);
    } else {
      const product = await verifyPlayProduct(productId, purchaseToken);
      verifiedOrderId = product.orderId;
      // 별 팩은 grantStarsForPurchase 가 consume 한다. 좌석 팩 등 비소모품만 여기서 acknowledge.
      if (PURCHASE_PRODUCTS[productId] === 0 && !product.acknowledged) {
        await acknowledgePlayProduct(productId, purchaseToken);
      }
    }
    const createdAt = existing.exists
      ? (existing.get("createdAt") as string | undefined) ?? now
      : now;
    await ref.set({
      uid,
      productId,
      purchaseToken,
      orderId: verifiedOrderId ?? orderId,
      clientOrderId: orderId,
      platform,
      starAmount: PURCHASE_PRODUCTS[productId],
      verified: true,
      ...(subscription ? {subscriptionState: subscription.state, expiresAt: subscription.expiresAt} : {}),
      status: existing.exists && existing.get("status") === "granted" ? "granted" : "received",
      createdAt,
      updatedAt: now,
    }, {merge: true});

    if (subscription) {
      await adminDb.collection("users").doc(uid).set({
        billing: {
          teacherSubActive: subscription.active,
          teacherSubProductId: productId,
          teacherSubExpiresAt: subscription.expiresAt,
          teacherSubState: subscription.state,
          teacherSubUpdatedAt: now,
          lastPurchaseId: id,
        },
      }, {merge: true});
    }

    console.info("[recordPurchase]", {uid, productId, id, platform, active: subscription?.active});
    return {
      id,
      productId,
      status: "received",
      ...(subscription ? {teacherSubActive: subscription.active, expiresAt: subscription.expiresAt} : {}),
    };
  },
);

/** Server-owned, idempotent grant for consumable star purchases. */
export const grantStarsForPurchase = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as {
      productId?: string;
      purchaseToken?: string;
      orderId?: string;
      platform?: string;
    };
    const productId = typeof data.productId === "string" ? data.productId.trim() : "";
    const purchaseToken = typeof data.purchaseToken === "string" ? data.purchaseToken.trim() : "";
    const orderId = typeof data.orderId === "string" && data.orderId.trim()
      ? data.orderId.trim()
      : null;
    const platform = data.platform === "ios" ? "ios" : "android";
    const starAmount = PURCHASE_PRODUCTS[productId] ?? 0;
    if (starAmount <= 0) {
      throw new HttpsError("invalid-argument", "별 상품이 아닙니다.");
    }
    if (purchaseToken.length < 8 || purchaseToken.length > 4096) {
      throw new HttpsError("invalid-argument", "구매 토큰이 올바르지 않습니다.");
    }

    if (platform !== "android") {
      throw new HttpsError("failed-precondition", "iOS 구매 검증은 아직 지원하지 않습니다.");
    }
    const purchaseRef = adminDb.collection("purchaseRecords").doc(purchaseDocId(purchaseToken));
    // 이미 지급된 토큰이면 Play 를 다시 부르지 않고 같은 결과를 돌려준다.
    const prior = await purchaseRef.get();
    let verifiedOrderId: string | null = null;
    if (!(prior.exists && prior.get("status") === "granted" && prior.get("uid") === uid)) {
      // PURCHASED 상태일 때만 지급. 취소·대기·가짜 토큰은 여기서 막힌다.
      const verified = await verifyPlayProduct(productId, purchaseToken);
      verifiedOrderId = verified.orderId;
    }
    const userRef = adminDb.collection("users").doc(uid);
    const now = new Date().toISOString();
    const balance = await adminDb.runTransaction(async (tx) => {
      const purchase = await tx.get(purchaseRef);
      if (purchase.exists && purchase.get("uid") !== uid) {
        throw new HttpsError("already-exists", "이미 다른 계정에 기록된 구매입니다.");
      }
      if (purchase.exists && purchase.get("status") === "granted") {
        const previous = purchase.get("balanceAfter");
        return typeof previous === "number" ? previous : null;
      }
      const user = await tx.get(userRef);
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      // 서버에 만능 잔액이 아직 없으면(시드 전) 지급만 기록하고 잔액은 쓰지 않는다. 앱이 기기에 더한다.
      const redKnown = typeof progress.redStars === "number";
      const newBalance = redKnown
        ? Math.min(999999, Math.max(0, Math.floor(progress.redStars as number)) + starAmount)
        : null;
      const createdAt = purchase.exists && typeof purchase.get("createdAt") === "string"
        ? purchase.get("createdAt") as string
        : now;
      tx.set(purchaseRef, {
        uid, productId, purchaseToken, orderId: verifiedOrderId ?? orderId, clientOrderId: orderId,
        platform, starAmount, verified: true,
        status: "granted", balanceAfter: newBalance, createdAt, updatedAt: now,
      }, {merge: true});
      if (newBalance !== null) {
        tx.set(userRef, {progress: {redStars: newBalance}, starBalanceUpdatedAt: now}, {merge: true});
      }
      return newBalance;
    });
    await consumePlayProduct(productId, purchaseToken);
    console.info("[grantStarsForPurchase]", {uid, productId, platform});
    return {productId, status: "granted", balance};
  },
);

/** 충전·광고 보상 직후의 세 색상 별 잔액과 발생 기록을 계정별로 남긴다. */
export const recordStarBalanceSnapshot = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as {
      eventId?: string;
      reason?: string;
      redStars?: number;
      blueStars?: number;
      yellowStars?: number;
    };
    const eventId = typeof data.eventId === "string" ? data.eventId.trim() : "";
    const reason = typeof data.reason === "string" ? data.reason.trim() : "";
    const allowedReasons = new Set(["iap", "ad-reward"]);
    if (!/^[A-Za-z0-9_-]{8,120}$/.test(eventId)) {
      throw new HttpsError("invalid-argument", "별 기록 ID가 올바르지 않습니다.");
    }
    if (!allowedReasons.has(reason)) {
      throw new HttpsError("invalid-argument", "별 기록 사유가 올바르지 않습니다.");
    }
    const balances = {
      redStars: data.redStars,
      blueStars: data.blueStars,
      yellowStars: data.yellowStars,
    };
    for (const value of Object.values(balances)) {
      if (typeof value !== "number" || !Number.isFinite(value) ||
          !Number.isInteger(value) || value < 0 || value > 999999) {
        throw new HttpsError("invalid-argument", "별 잔액이 올바르지 않습니다.");
      }
    }

    const userRef = adminDb.collection("users").doc(uid);
    const recordRef = userRef.collection("starBalanceRecords").doc(eventId);
    const now = new Date().toISOString();
    // 서버 잔액을 올릴 수 없다. 서버 값보다 낮을 때만 낮추고, 서버 값이 없으면 기록만 한다.
    const result = await adminDb.runTransaction(async (tx) => {
      const record = await tx.get(recordRef);
      const user = await tx.get(userRef);
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      const applied: Record<string, number> = {};
      const stored: Record<string, number | null> = {};
      for (const [key, value] of Object.entries(balances) as Array<[string, number]>) {
        const server = progress[key];
        if (typeof server === "number" && Number.isFinite(server)) {
          const next = Math.min(clampStar(server), value);
          stored[key] = next;
          if (next !== server) applied[key] = next;
        } else {
          stored[key] = null;
        }
      }
      if (record.exists) return {status: "duplicate", stored};
      for (const [key, value] of Object.entries(balances) as Array<[string, number]>) {
        const server = progress[key];
        if (typeof server === "number" && value > clampStar(server)) {
          tx.set(adminDb.collection(STAR_ANOMALY_COLLECTION).doc(), anomalyDoc({
            uid, kind: key.replace("Stars", ""), before: clampStar(server), after: value,
            source: "recordStarBalanceSnapshot", rule: "client-balance-higher-than-server",
            severity: snapshotSeverity(key.replace("Stars", ""), value - clampStar(server)),
            detail: {eventId, reason, diff: value - clampStar(server)},
          }));
        }
      }
      tx.set(recordRef, {
        uid,
        eventId,
        reason,
        client: balances,
        server: stored,
        createdAt: now,
      });
      // 기기 잔액으로 서버를 바꾸지 않는다(다른 기기·서버 지급을 지우지 않도록). 기록만.
      void applied;
      tx.set(userRef, {lastStarBalanceEventId: eventId}, {merge: true});
      return {status: "recorded", stored};
    });
    console.info("[recordStarBalanceSnapshot]", {uid, eventId, reason, status: result.status});
    return {
      uid, eventId, reason, status: result.status,
      redStars: result.stored.redStars, blueStars: result.stored.blueStars, yellowStars: result.stored.yellowStars,
    };
  },
);

function clampStar(value: number): number {
  if (!Number.isFinite(value)) return 0;
  return Math.max(0, Math.min(999999, Math.floor(value)));
}

function readStar(
  progress: Record<string, unknown>,
  key: string,
  fallback: number,
): number {
  const value = progress[key];
  if (typeof value === "number" && Number.isFinite(value)) return clampStar(value);
  return fallback;
}

/** 서울(UTC+9) 날짜와 시. 클라이언트가 보낸 시각은 쓰지 않는다. */
function seoulStamp(now = new Date()): {day: string; hour: string} {
  const shifted = new Date(now.getTime() + 9 * 60 * 60 * 1000);
  const y = shifted.getUTCFullYear();
  const m = String(shifted.getUTCMonth() + 1).padStart(2, "0");
  const d = String(shifted.getUTCDate()).padStart(2, "0");
  const h = String(shifted.getUTCHours()).padStart(2, "0");
  return {day: `${y}-${m}-${d}`, hour: h};
}

/**
 * 로그인·로비 별. 같은 서울 날짜·시간에는 한 번만 준다.
 * 하루 첫 로그인은 하늘 별 3. 로비 별은 학교 전체에서 두 시간에 하나이며,
 * 서버가 수업실·층 로비 중 한 곳을 랜덤으로 골라 배치한다.
 */
export const claimStarReward = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const claim = typeof request.data?.claim === "string" ? request.data.claim : "";
    if (claim !== "daily-login" && claim !== "lobby-hour" &&
      claim !== "lobby-status" && claim !== "lobby-pick") {
      throw new HttpsError("invalid-argument", "별 보상 종류가 올바르지 않습니다.");
    }
    if (claim !== "daily-login") {
      return claimLobbyStar(uid, claim, request.data);
    }
    const seoul = seoulStamp();
    const docId = claim === "daily-login"
      ? `daily_${seoul.day}`
      : `lobby_${seoul.day}-${seoul.hour}`;
    const userRef = adminDb.collection("users").doc(uid);
    const claimRef = userRef.collection("starClaims").doc(docId);
    const now = new Date().toISOString();
    const result = await adminDb.runTransaction(async (tx) => {
      const claimSnap = await tx.get(claimRef);
      const user = await tx.get(userRef);
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      const redKnown = typeof progress.redStars === "number";
      const blueKnown = typeof progress.blueStars === "number";
      const yellowKnown = typeof progress.yellowStars === "number";
      let red = readStar(progress, "redStars", 0);
      let blue = readStar(progress, "blueStars", 0);
      let yellow = readStar(progress, "yellowStars", 0);
      if (claimSnap.exists) {
        const storedKind = claimSnap.get("kind") === "yellow" ? "yellow" : "blue";
        const storedAmount = typeof claimSnap.get("amount") === "number"
          ? clampStar(claimSnap.get("amount") as number)
          : 0;
        return {
          status: "already",
          kind: storedKind,
          amount: storedAmount,
          redStars: red,
          blueStars: blue,
          yellowStars: yellow,
          redKnown,
          blueKnown,
          yellowKnown,
        };
      }
      let kind: "blue" | "yellow" = "blue";
      let amount = 3;
      if (claim === "lobby-hour") {
        const roll = Math.floor(Math.random() * 11);
        kind = roll <= 0 ? "yellow" : "blue";
        amount = 1;
      }
      const grantedKnown = kind === "yellow" ? yellowKnown : blueKnown;
      if (kind === "yellow" && yellowKnown) yellow = clampStar(yellow + amount);
      if (kind === "blue" && blueKnown) blue = clampStar(blue + amount);
      const progressUpdate: Record<string, number> = {};
      if (redKnown) progressUpdate.redStars = red;
      if (blueKnown) progressUpdate.blueStars = blue;
      if (yellowKnown) progressUpdate.yellowStars = yellow;
      tx.set(claimRef, {
        uid,
        claim,
        kind,
        amount,
        applied: grantedKnown,
        createdAt: now,
      });
      if (redKnown || blueKnown || yellowKnown) {
        tx.set(userRef, {
          progress: progressUpdate,
          starBalanceUpdatedAt: now,
        }, {merge: true});
      }
      return {
        status: "granted",
        kind,
        amount,
        redStars: red,
        blueStars: blue,
        yellowStars: yellow,
        redKnown,
        blueKnown,
        yellowKnown,
      };
    });
    console.info("[claimStarReward]", {uid, claim, docId, status: result.status, kind: result.kind});
    return result;
  },
);

// 서버 기준 2시간 단위. Date.now()의 epoch 경계를 사용해 모든 디바이스가
// 같은 시각에 같은 활성 별을 보도록 한다.
const LOBBY_CYCLE_MS = 2 * 60 * 60 * 1000;
/** 서버 시각 기준 2시간 주기 번호(epoch 기준). 클라이언트 시각은 쓰지 않는다. */
function lobbyCycleNow(now = Date.now()): number {
  return Math.floor(now / LOBBY_CYCLE_MS);
}

function shortMeta(value: unknown): string {
  return typeof value === "string" ? value.trim().slice(0, 40) : "";
}

/**
 * 로비 별 줍기. lobby-status: 현재 방에 별이 있는지 확인한다.
 * lobby-pick: 현재 방의 활성 별 하나를 줍는다. lobby-hour: 예전 앱 호환.
 * 모든 지급·거절은 users/{uid}/starGrantLog에 남긴다(클라이언트 쓰기 금지).
 */
async function claimLobbyStar(
  uid: string,
  claim: string,
  data: Record<string, unknown> | undefined,
): Promise<Record<string, unknown>> {
  const cycleNow = lobbyCycleNow();
  const requested = typeof data?.slot === "number" && Number.isInteger(data.slot)
    ? data.slot as number
    : null;
  const requestedRoom = shortMeta(data?.roomId) || "main-lobby";
  if (!isLobbyRoom(requestedRoom)) {
    throw new HttpsError("invalid-argument", "별 방 ID가 올바르지 않습니다.");
  }
  if (claim === "lobby-pick" && requested === null) {
    throw new HttpsError("invalid-argument", "별 위치가 올바르지 않습니다.");
  }
  const appVersion = shortMeta(data?.appVersion);
  const platform = shortMeta(data?.platform);
  const userRef = adminDb.collection("users").doc(uid);
  const stateRef = userRef.collection("starClaims").doc("lobby_state");
  const logCol = userRef.collection("starGrantLog");
  const now = new Date().toISOString();
  const result = await adminDb.runTransaction(async (tx) => {
    const stateSnap = await tx.get(stateRef);
    const user = await tx.get(userRef);
    const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
    const redKnown = typeof progress.redStars === "number";
    const blueKnown = typeof progress.blueStars === "number";
    const yellowKnown = typeof progress.yellowStars === "number";
    const red = readStar(progress, "redStars", 0);
    let blue = readStar(progress, "blueStars", 0);
    let yellow = readStar(progress, "yellowStars", 0);
    const supportsFloor5 = data?.lobbySlotsVersion === 2;
    const next = advanceLobbyStars(stateSnap.data(), cycleNow, supportsFloor5);
    let stars = next.stars;
    const writeState = () => {
      tx.set(stateRef, {lastCycle: next.lastCycle, stars, updatedAt: now}, {merge: true});
    };
    const balances = () => ({
      redStars: red, blueStars: blue, yellowStars: yellow, redKnown, blueKnown, yellowKnown,
    });
    const starState = () => {
      const visible = supportsFloor5 ? stars : stars.filter((star) => star.roomId !== "floor5-lobby");
      return {
        slots: visible.filter((star) => star.roomId === requestedRoom).map((star) => star.slot),
        hiddenStarCount: visible.length,
        activeRoomId: visible[0]?.roomId ?? null,
      };
    };
    if (claim === "lobby-status") {
      writeState();
      return {status: "status", kind: "blue", amount: 0, ...starState(), ...balances()};
    }
    const pick = pickLobbyStar(stars, requestedRoom, requested, cycleNow, claim === "lobby-hour");
    const slot = pick?.slot;
    const grantRef = slot === undefined ? null : logCol.doc(`lobby_${slot}`);
    const dupSnap = grantRef ? await tx.get(grantRef) : null;
    if (grantRef === null || dupSnap?.exists) {
      if (dupSnap?.exists) stars = stars.filter((star) => star.slot !== slot);
      writeState();
      tx.set(logCol.doc(), {
        uid, claim, slot: slot ?? requested, status: "rejected",
        reason: dupSnap?.exists ? "duplicate-slot" : "slot-not-available",
        kind: null, amount: 0, available: stars.length,
        appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
      });
      return {status: "none", kind: "blue", amount: 0, ...starState(), ...balances()};
    }
    const roll = Math.floor(Math.random() * 11);
    const kind: "blue" | "yellow" = roll <= 0 ? "yellow" : "blue";
    const amount = 1;
    const before = {redStars: red, blueStars: blue, yellowStars: yellow};
    const grantedKnown = kind === "yellow" ? yellowKnown : blueKnown;
    if (kind === "yellow" && yellowKnown) yellow = clampStar(yellow + amount);
    if (kind === "blue" && blueKnown) blue = clampStar(blue + amount);
    stars = stars.filter((star) => star.slot !== slot);
    writeState();
    // 같은 slot 문서는 한 번만 만들어진다(이미 있으면 위에서 거절됨).
    tx.set(grantRef, {
      uid, claim: "lobby-hour", via: claim, slot, status: "granted",
      kind, amount, applied: grantedKnown,
      before, after: {redStars: red, blueStars: blue, yellowStars: yellow},
      appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
    });
    if (redKnown || blueKnown || yellowKnown) {
      const progressUpdate: Record<string, number> = {};
      if (redKnown) progressUpdate.redStars = red;
      if (blueKnown) progressUpdate.blueStars = blue;
      if (yellowKnown) progressUpdate.yellowStars = yellow;
      tx.set(userRef, {progress: progressUpdate, starBalanceUpdatedAt: now}, {merge: true});
    }
    return {
      status: "granted",
      kind,
      amount,
      slot,
      ...starState(),
      ...balances(),
    };
  });
  console.info("[claimLobbyStar]", {uid, claim, slot: requested, status: result.status});
  return result;
}

/** 오프라인에서 사용한 별을 재접속 후 한 번만 서버 잔액에 반영한다. */
export const recordStarSpend = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as {
      eventId?: string;
      kind?: string;
      amount?: number;
      balanceAfter?: number;
      category?: string;
      contentId?: string;
      at?: string;
    };
    const eventId = typeof data.eventId === "string" ? data.eventId.trim() : "";
    const kind = typeof data.kind === "string" ? data.kind.trim() : "";
    const amount = typeof data.amount === "number" ? Math.floor(data.amount) : 0;
    const localBalance = typeof data.balanceAfter === "number" ? Math.floor(data.balanceAfter) : -1;
    if (!/^spend_[A-Za-z0-9_-]{8,120}$/.test(eventId) || !["red", "blue", "yellow"].includes(kind)) {
      throw new HttpsError("invalid-argument", "별 사용 기록 ID 또는 종류가 올바르지 않습니다.");
    }
    if (amount <= 0 || amount > 999999 || localBalance < 0 || localBalance > 999999) {
      throw new HttpsError("invalid-argument", "별 사용 기록 값이 올바르지 않습니다.");
    }

    const userRef = adminDb.collection("users").doc(uid);
    const eventRef = userRef.collection("starSpendEvents").doc(eventId);
    const balanceKey = `${kind}Stars`;
    const now = new Date().toISOString();
    const result = await adminDb.runTransaction(async (tx) => {
      const event = await tx.get(eventRef);
      if (event.exists) return {status: "duplicate", balance: null, clamped: false};
      const user = await tx.get(userRef);
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      const known = typeof progress[balanceKey] === "number";
      const current = known ? Math.floor(progress[balanceKey] as number) : 0;
      // 서버 잔액에서 사용량을 차감하되, 로컬에서 확인한 더 낮은 잔액도 넘지 않는다.
      // 서버 잔액이 아직 없으면(레거시) 0 으로 만들지 않고 기록만 한다.
      // 큐 순서대로 서버 잔액에서 뺀다. 모자라면 0 으로 맞추고 clamped 로 남긴다(거절하지 않는다).
      const next = known ? Math.max(0, current - amount) : null;
      const clamped = known && current - amount < 0;
      if (clamped) {
        console.warn("[recordStarSpend] clamped", {uid, eventId, kind, current, amount, localBalance});
        // 기기가 서버보다 많은 별을 썼다 = 기기 잔액이 서버보다 컸다(오프라인 증가 의심).
        tx.set(adminDb.collection(STAR_ANOMALY_COLLECTION).doc(), anomalyDoc({
          uid, kind, before: current, after: 0, source: "recordStarSpend",
          rule: "spend-exceeds-server-balance", severity: "warn",
          detail: {eventId, amount, clientBalanceAfter: localBalance},
        }));
      }
      tx.set(eventRef, {
        uid,
        eventId,
        kind,
        amount,
        balanceBefore: known ? current : null,
        balanceAfter: next,
        clamped,
        clientBalanceAfter: localBalance,
        applied: known,
        category: typeof data.category === "string" ? data.category : null,
        contentId: typeof data.contentId === "string" ? data.contentId : null,
        clientAt: typeof data.at === "string" ? data.at : null,
        createdAt: now,
      });
      // 서버 잔액이 없으면(시드 전) 기록만 한다. 기기 잔액에 이미 반영돼 있으므로 시드 값에 포함된다.
      tx.set(userRef, known ? {
        progress: {[balanceKey]: next},
        starBalanceUpdatedAt: now,
        lastStarSpendEventId: eventId,
      } : {lastStarSpendEventId: eventId}, {merge: true});
      return {status: "recorded", balance: next, clamped};
    });
    console.info("[recordStarSpend]", {uid, eventId, kind, amount, status: result.status});
    return {eventId, kind, status: result.status, balance: result.balance, clamped: result.clamped};
  },
);

/** 숙제 전송 기록. 별 차감 자체는 앱이 하고, 서버는 구독 여부와 함께 남긴다. */
export const recordHomeworkSend = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as {
      studentCount?: number;
      starsCharged?: number;
    };
    const studentCount = typeof data.studentCount === "number" && Number.isFinite(data.studentCount)
      ? Math.floor(data.studentCount)
      : 0;
    if (studentCount < 1 || studentCount > 500) {
      throw new HttpsError("invalid-argument", "학생 수가 올바르지 않습니다.");
    }
    const user = await adminDb.collection("users").doc(uid).get();
    const billing = (user.get("billing") ?? {}) as Record<string, unknown>;
    const email = (request.auth?.token.email ?? "").toLowerCase();
    const emailVerified = request.auth?.token.email_verified === true;
    const teacherPaid = teacherSubIsActive(billing) || (emailVerified && ADMIN_EMAILS.has(email));
    const expectedStars = teacherPaid ? 0 : studentCount;
    const starsCharged = typeof data.starsCharged === "number" && Number.isFinite(data.starsCharged)
      ? Math.max(0, Math.floor(data.starsCharged))
      : expectedStars;
    const created = await adminDb.collection("homeworkSends").add({
      uid,
      studentCount,
      starsCharged,
      expectedStars,
      teacherPaid,
      createdAt: new Date().toISOString(),
    });
    return {id: created.id, expectedStars, teacherPaid};
  },
);

const AD_REWARD_RED_STARS = 2; // lib/core/constants/star_economy.dart adRewardRedStars
const AD_REWARD_DAILY_CAP = 50; // 서울 날짜 기준 하루 최대 시청 보상 횟수(서버 기준)
const AD_REWARD_MIN_INTERVAL_MS = 20 * 1000;

/**
 * 광고 보상 만능별. 서울 날짜 기준 하루 50회(AD_REWARD_DAILY_CAP), 최소 간격 20초.
 * 한도를 넘으면 status "daily-limit" 으로 거절하고, 응답의 remaining 으로 남은 횟수를 알린다.
 * 지급·거절은 users/{uid}/starGrantLog 에 남긴다.
 */
export const claimAdReward = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as Record<string, unknown>;
    const appVersion = shortMeta(data.appVersion);
    const platform = shortMeta(data.platform);
    const seoul = seoulStamp();
    const userRef = adminDb.collection("users").doc(uid);
    const stateRef = userRef.collection("starClaims").doc(`ad_${seoul.day}`);
    const logCol = userRef.collection("starGrantLog");
    const nowMs = Date.now();
    const now = new Date(nowMs).toISOString();
    const result = await adminDb.runTransaction(async (tx) => {
      const state = await tx.get(stateRef);
      const user = await tx.get(userRef);
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      const redKnown = typeof progress.redStars === "number";
      const blueKnown = typeof progress.blueStars === "number";
      const yellowKnown = typeof progress.yellowStars === "number";
      let red = readStar(progress, "redStars", 0);
      const blue = readStar(progress, "blueStars", 0);
      const yellow = readStar(progress, "yellowStars", 0);
      const count = typeof state.get("count") === "number" ? state.get("count") as number : 0;
      const lastMs = typeof state.get("lastAtMs") === "number" ? state.get("lastAtMs") as number : 0;
      const balances = () => ({
        redStars: red, blueStars: blue, yellowStars: yellow, redKnown, blueKnown, yellowKnown,
      });
      const reject = (reason: string) => {
        tx.set(logCol.doc(), {
          uid, claim: "ad-reward", status: "rejected", reason, kind: null, amount: 0,
          count, appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
        });
        return {status: reason, kind: "red", amount: 0, remaining: Math.max(0, AD_REWARD_DAILY_CAP - count), ...balances()};
      };
      if (count >= AD_REWARD_DAILY_CAP) return reject("daily-limit");
      if (nowMs - lastMs < AD_REWARD_MIN_INTERVAL_MS) return reject("too-fast");
      const before = {redStars: red, blueStars: blue, yellowStars: yellow};
      if (redKnown) red = clampStar(red + AD_REWARD_RED_STARS);
      const nextCount = count + 1;
      tx.set(stateRef, {uid, day: seoul.day, count: nextCount, lastAtMs: nowMs, updatedAt: now}, {merge: true});
      tx.set(logCol.doc(`ad_${seoul.day}_${nextCount}`), {
        uid, claim: "ad-reward", status: "granted", kind: "red", amount: AD_REWARD_RED_STARS,
        applied: redKnown, before, after: {redStars: red, blueStars: blue, yellowStars: yellow},
        appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
      });
      if (redKnown) {
        tx.set(userRef, {progress: {redStars: red}, starBalanceUpdatedAt: now}, {merge: true});
      }
      return {
        status: "granted", kind: "red", amount: AD_REWARD_RED_STARS,
        remaining: Math.max(0, AD_REWARD_DAILY_CAP - nextCount), ...balances(),
      };
    });
    console.info("[claimAdReward]", {uid, status: result.status});
    return result;
  },
);

/**
 * 6시간마다 만료 시각이 지난 선생님 구독을 Google Play 로 다시 확인한다.
 * 자동 갱신이면 만료 시각을 늘리고, 끝났으면 teacherSubActive 를 끈다.
 */
export const refreshTeacherSubscriptions = onSchedule(
  {schedule: "every 6 hours", timeZone: "Asia/Seoul", region: REGION, timeoutSeconds: 300},
  async () => {
    const snap = await adminDb.collection("users").where("billing.teacherSubActive", "==", true).get();
    const now = new Date().toISOString();
    for (const doc of snap.docs) {
      const billing = (doc.get("billing") ?? {}) as Record<string, unknown>;
      if (teacherSubIsActive(billing)) continue;
      const purchaseId = typeof billing.lastPurchaseId === "string" ? billing.lastPurchaseId : "";
      const record = purchaseId ? await adminDb.collection("purchaseRecords").doc(purchaseId).get() : null;
      const token = record?.get("purchaseToken");
      let active = false;
      let expiresAt: string | null = null;
      let state = "UNKNOWN";
      if (typeof token === "string" && token) {
        try {
          const sub = await verifyPlaySubscription(TEACHER_SUB_PRODUCT, token);
          active = sub.active;
          expiresAt = sub.expiresAt;
          state = sub.state;
        } catch (err) {
          const code = err instanceof HttpsError ? err.code : "unknown";
          // 권한·네트워크 문제면 이번엔 건너뛴다(잘못 끄지 않도록).
          if (code === "failed-precondition" || code === "unavailable" || code === "unknown") {
            console.warn("[refreshTeacherSubscriptions] skip", {uid: doc.id, code});
            continue;
          }
        }
      }
      await doc.ref.set({
        billing: {
          teacherSubActive: active,
          teacherSubExpiresAt: expiresAt,
          teacherSubState: state,
          teacherSubUpdatedAt: now,
        },
      }, {merge: true});
      if (record?.exists) {
        await record.ref.set({subscriptionState: state, expiresAt, updatedAt: now}, {merge: true});
      }
      console.info("[refreshTeacherSubscriptions]", {uid: doc.id, active, state});
    }
  },
);

/**
 * 기기에서 얻은 별(환급·교환·선물·관리자 테스트)을 서버가 확인하고 잔액에 더한다.
 * - refund: 같은 색 별 사용 기록(starSpendEvents/{spendEventId})이 있어야 하고, 그 금액 이하, 한 번만.
 * - exchange: 만능 사용 기록(category exchange_blue/exchange_yellow)과 비율(하늘 3, 노랑 1)이 맞아야 한다.
 * - gift: giftMails/{contentId} 가 내 것이고 수령(claimed) 상태이며 금액이 같아야 한다. 선물당 한 번.
 * - admin-test: admins/{uid} 문서 또는 인증된 관리자 이메일만.
 * eventId 로 멱등. 하루 사유별 횟수 제한. 모든 지급·거절은 starGrantLog 에 남긴다.
 * 사용 기록이 아직 서버에 없으면 "retry" 를 돌려주고 아무것도 쓰지 않는다(앱이 나중에 다시 보낸다).
 */
const STUDY_GRANT_DAILY_CAP: Record<string, number> = {
  "refund": 300,
  "exchange": 100,
  "gift": 50,
  "admin-test": 1000,
};
const EXCHANGE_RATE: Record<string, {category: string; rate: number}> = {
  blue: {category: "exchange_blue", rate: 3},
  yellow: {category: "exchange_yellow", rate: 1},
};
const STUDY_GRANT_MAX_PER_MIN = 60;
const studyGrantCalls = new Map<string, number[]>();

function studyGrantRateLimit(uid: string): void {
  const now = Date.now();
  const recent = (studyGrantCalls.get(uid) ?? []).filter((t) => now - t < 60 * 1000);
  if (recent.length >= STUDY_GRANT_MAX_PER_MIN) {
    throw new HttpsError("resource-exhausted", "요청이 너무 많습니다. 잠시 후 다시 시도하세요.");
  }
  recent.push(now);
  studyGrantCalls.set(uid, recent);
}

export const claimStudyStars = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    studyGrantRateLimit(uid);
    const data = (request.data ?? {}) as Record<string, unknown>;
    const eventId = typeof data.eventId === "string" ? data.eventId.trim() : "";
    const reason = typeof data.reason === "string" ? data.reason.trim() : "";
    const kind = typeof data.kind === "string" ? data.kind.trim() : "";
    const amount = typeof data.amount === "number" && Number.isInteger(data.amount) ? data.amount : 0;
    const spendEventId = typeof data.spendEventId === "string" ? data.spendEventId.trim() : "";
    const contentId = typeof data.contentId === "string" ? data.contentId.trim().slice(0, 200) : "";
    if (!/^grant_[A-Za-z0-9_-]{8,120}$/.test(eventId)) {
      throw new HttpsError("invalid-argument", "별 지급 기록 ID가 올바르지 않습니다.");
    }
    if (!(reason in STUDY_GRANT_DAILY_CAP) || !["red", "blue", "yellow"].includes(kind)) {
      throw new HttpsError("invalid-argument", "별 지급 사유 또는 종류가 올바르지 않습니다.");
    }
    if (amount <= 0 || amount > 9999) {
      throw new HttpsError("invalid-argument", "별 지급 수량이 올바르지 않습니다.");
    }
    if (reason === "admin-test") {
      const email = (request.auth?.token.email ?? "").toLowerCase();
      const verified = request.auth?.token.email_verified === true;
      const adminDoc = await adminDb.collection("admins").doc(uid).get();
      if (!adminDoc.exists && !(verified && ADMIN_EMAILS.has(email))) {
        throw new HttpsError("permission-denied", "관리자만 테스트 지급을 할 수 있습니다.");
      }
    }
    const appVersion = shortMeta(data.appVersion);
    const platform = shortMeta(data.platform);
    const seoul = seoulStamp();
    const userRef = adminDb.collection("users").doc(uid);
    const eventRef = userRef.collection("starGrantEvents").doc(eventId);
    const capRef = userRef.collection("starClaims").doc(`study_${seoul.day}`);
    const logCol = userRef.collection("starGrantLog");
    const spendRef = spendEventId && /^spend_[A-Za-z0-9_-]{8,120}$/.test(spendEventId)
      ? userRef.collection("starSpendEvents").doc(spendEventId)
      : null;
    const giftRef = reason === "gift" && /^[A-Za-z0-9_-]{1,200}$/.test(contentId)
      ? adminDb.collection("giftMails").doc(contentId)
      : null;
    const giftOnceRef = giftRef ? logCol.doc(`gift_${contentId}`) : null;
    const balanceKey = `${kind}Stars`;
    const now = new Date().toISOString();

    const result = await adminDb.runTransaction(async (tx) => {
      const event = await tx.get(eventRef);
      const cap = await tx.get(capRef);
      const user = await tx.get(userRef);
      const spend = spendRef ? await tx.get(spendRef) : null;
      const gift = giftRef ? await tx.get(giftRef) : null;
      const giftOnce = giftOnceRef ? await tx.get(giftOnceRef) : null;
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      const redKnown = typeof progress.redStars === "number";
      const blueKnown = typeof progress.blueStars === "number";
      const yellowKnown = typeof progress.yellowStars === "number";
      const bal: Record<string, number> = {
        redStars: readStar(progress, "redStars", 0),
        blueStars: readStar(progress, "blueStars", 0),
        yellowStars: readStar(progress, "yellowStars", 0),
      };
      const known = typeof progress[balanceKey] === "number";
      const balances = () => ({...bal, redKnown, blueKnown, yellowKnown});
      if (event.exists) {
        return {status: "duplicate", kind, amount: 0, ...balances()};
      }
      const counts = (cap.get("counts") ?? {}) as Record<string, number>;
      const used = typeof counts[reason] === "number" ? counts[reason] : 0;
      const reject = (why: string) => {
        tx.set(eventRef, {uid, eventId, reason, kind, amount, status: "rejected", why, createdAt: now});
        tx.set(logCol.doc(), {
          uid, claim: "study", reason, eventId, status: "rejected", why, kind, amount: 0,
          requested: amount, spendEventId: spendEventId || null, contentId: contentId || null,
          appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
        });
        return {status: "rejected", why, kind, amount: 0, ...balances()};
      };
      if (used >= STUDY_GRANT_DAILY_CAP[reason]) return reject("daily-limit");

      if (reason === "refund" || reason === "exchange") {
        if (!spendRef) return reject("missing-spend");
        if (!spend?.exists) {
          // 사용 기록이 아직 안 올라왔다. 아무것도 쓰지 않고 나중에 다시 받는다.
          return {status: "retry", why: "spend-not-recorded", kind, amount: 0, ...balances()};
        }
        if (spend.get("linkedGrant")) return reject("spend-already-linked");
        const spendKind = spend.get("kind");
        const spendAmount = typeof spend.get("amount") === "number" ? spend.get("amount") as number : 0;
        if (reason === "refund") {
          if (spendKind !== kind || amount > spendAmount) return reject("refund-mismatch");
        } else {
          const ex = EXCHANGE_RATE[kind];
          if (!ex || spendKind !== "red" || spend.get("category") !== ex.category ||
            amount !== spendAmount * ex.rate) {
            return reject("exchange-mismatch");
          }
        }
        tx.set(spendRef, {linkedGrant: eventId, linkedAt: now}, {merge: true});
      } else if (reason === "gift") {
        if (!gift?.exists) return reject("gift-not-found");
        if (gift.get("toUid") !== uid || gift.get("claimed") !== true || kind !== "red" ||
          gift.get("redStars") !== amount) {
          return reject("gift-mismatch");
        }
        if (giftOnce?.exists) return reject("gift-already-granted");
      }

      const before = {...bal};
      if (known) bal[balanceKey] = clampStar(bal[balanceKey] + amount);
      tx.set(capRef, {uid, day: seoul.day, counts: {[reason]: used + 1}, updatedAt: now}, {merge: true});
      tx.set(eventRef, {
        uid, eventId, reason, kind, amount, status: "granted", applied: known,
        spendEventId: spendEventId || null, contentId: contentId || null, createdAt: now,
      });
      tx.set(giftOnceRef ?? logCol.doc(`study_${eventId}`), {
        uid, claim: "study", reason, eventId, status: "granted", kind, amount, applied: known,
        spendEventId: spendEventId || null, contentId: contentId || null,
        before, after: {...bal},
        appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
      });
      if (known) {
        tx.set(userRef, {progress: {[balanceKey]: bal[balanceKey]}, starBalanceUpdatedAt: now}, {merge: true});
      }
      return {status: "granted", kind, amount, ...balances()};
    });
    console.info("[claimStudyStars]", {uid, eventId, reason, kind, status: result.status});
    return result;
  },
);

const SEED_MAX_PER_COLOR = 9999;

/**
 * 한 번만: 서버에 그 색 잔액이 없을 때 기기 잔액을 올린다(기존 학생 별 보존).
 * - 서버 함수들은 이제 빈 칸을 기본값으로 채우지 않는다. 빈 칸은 이 함수만 처음 채운다.
 * - 색마다 users/{uid}/starClaims/seed_done 에 표시해 다시는 못 쓴다.
 * - 앱은 대기 중인 사용·지급을 모두 보낸 뒤(서버 잔액이 없을 땐 기록만 됨) 이 함수를 부른다.
 *   그래서 기기 잔액에 이미 반영된 사용이 시드 값에서 다시 빠지지 않는다.
 */
export const seedStarBalance = onCall(
  {
    region: REGION,
    invoker: "public",
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = (request.data ?? {}) as Record<string, unknown>;
    const appVersion = shortMeta(data.appVersion);
    const platform = shortMeta(data.platform);
    const wanted: Record<string, number> = {};
    for (const key of ["redStars", "blueStars", "yellowStars"]) {
      const v = data[key];
      if (v === undefined || v === null) continue;
      if (typeof v !== "number" || !Number.isInteger(v) || v < 0) {
        throw new HttpsError("invalid-argument", `${key} 값이 올바르지 않습니다.`);
      }
      // 너무 큰 값은 상한으로 자른다(시드는 한 번뿐이라 거절하면 영영 못 올린다).
      wanted[key] = Math.min(v, SEED_MAX_PER_COLOR);
    }
    const userRef = adminDb.collection("users").doc(uid);
    const doneRef = userRef.collection("starClaims").doc("seed_done");
    const logCol = userRef.collection("starGrantLog");
    const now = new Date().toISOString();
    const result = await adminDb.runTransaction(async (tx) => {
      const user = await tx.get(userRef);
      const done = await tx.get(doneRef);
      const progress = (user.get("progress") ?? {}) as Record<string, unknown>;
      const seeded: Record<string, number> = {};
      const skipped: Record<string, string> = {};
      for (const key of ["redStars", "blueStars", "yellowStars"]) {
        if (typeof progress[key] === "number") {
          skipped[key] = "server-has-value";
          continue;
        }
        if (done.get(key) === true) {
          skipped[key] = "already-seeded";
          continue;
        }
        if (!(key in wanted)) continue;
        seeded[key] = wanted[key];
      }
      if (Object.keys(seeded).length > 0) {
        tx.set(userRef, {progress: seeded, starBalanceUpdatedAt: now}, {merge: true});
        const marks: Record<string, unknown> = {uid, updatedAt: now};
        for (const key of Object.keys(seeded)) {
          marks[key] = true;
          marks[`${key}At`] = now;
          marks[`${key}Value`] = seeded[key];
        }
        tx.set(doneRef, marks, {merge: true});
        for (const [key, value] of Object.entries(seeded)) {
          if (value > SEED_ALERT_PER_COLOR) {
            tx.set(adminDb.collection(STAR_ANOMALY_COLLECTION).doc(), anomalyDoc({
              uid, kind: key.replace("Stars", ""), before: null, after: value,
              source: "seedStarBalance", rule: "large-first-seed",
              severity: key === "blueStars" ? "warn" : "critical",
              detail: {requested: wanted[key], limit: SEED_ALERT_PER_COLOR},
            }));
          }
        }
        tx.set(logCol.doc(), {
          uid, claim: "seed", via: "seed", status: "granted", seeded, skipped,
          appVersion, platform, serverTime: FieldValue.serverTimestamp(), createdAt: now,
        });
      }
      const after = {...progress, ...seeded};
      return {
        status: Object.keys(seeded).length > 0 ? "seeded" : "none",
        seeded,
        skipped,
        redStars: typeof after.redStars === "number" ? after.redStars : 0,
        blueStars: typeof after.blueStars === "number" ? after.blueStars : 0,
        yellowStars: typeof after.yellowStars === "number" ? after.yellowStars : 0,
        redKnown: typeof after.redStars === "number",
        blueKnown: typeof after.blueStars === "number",
        yellowKnown: typeof after.yellowStars === "number",
      };
    });
    console.info("[seedStarBalance]", {uid, status: result.status, seeded: result.seeded});
    return result;
  },
);


// ---------------------------------------------------------------------------
// 별 이상 증가 감지 (차단하지 않고 기록만 한다).
// - 모든 잔액 변경은 서버 함수가 하고 starBalanceUpdatedAt 을 함께 쓴다.
//   잔액이 늘었는데 starBalanceUpdatedAt 이 그대로면 함수 밖 쓰기 → critical.
// - 교환은 가치가 같으므로 "가치" = 만능 + 노랑 + 하늘/3 로 비교한다.
//   한 번에, 한 시간에, 하루에 늘어난 가치가 정상 지급 경로로 설명되지 않으면 기록.
// - 기록: star_anomalies/{auto} {uid, kind, before, after, source, rule, severity, detail, createdAt}
// ---------------------------------------------------------------------------
const STAR_ANOMALY_COLLECTION = "star_anomalies";
const STAR_ANOMALY_COUNTER_COLLECTION = "star_anomaly_counters";
const SEED_ALERT_PER_COLOR = 300;
/** 한 번의 쓰기로 늘 수 있는 가치. 가장 큰 상품 600 + 여유. */
const STAR_VALUE_SPIKE_PER_WRITE = 650;
/** 한 시간 동안 늘 수 있는 가치(상품 1개 + 광고·로비·환급 여유). */
const STAR_VALUE_RISE_PER_HOUR = 800;
/** 하루 동안 늘 수 있는 가치(상품 3개 정도 + 광고 30 + 환급 여유). */
const STAR_VALUE_RISE_PER_DAY = 2200;
/** 색별 한 번 쓰기 상한(교환 포함). 이보다 크면 단일 급증. */
const STAR_KIND_SPIKE_PER_WRITE: Record<string, number> = {red: 650, blue: 1950, yellow: 650};
/** 기기 잔액이 서버보다 이만큼 이상 높으면(노랑·만능) 푸시. 예전 앱의 기기 환급 차이는 작게 남는다. */
const SNAPSHOT_ALERT_DIFF = 20;
/** 같은 학생 알림은 이 간격(분) 안에 한 번만 푸시하고 나머지는 개수만 센다. */
const STAR_ALERT_THROTTLE_MINUTES = 30;
/** 하루 가치 증가가 한도의 이 배수를 넘으면 정상 경로라도 남용으로 보고 푸시. */
const STAR_RATE_ABUSE_MULTIPLIER = 3;

/**
 * 푸시 대상 = critical. 노랑·만능이 서버 검증 경로 없이 늘어난 경우가 중심이다.
 * - balance-raised-outside-functions (노랑·만능)
 * - client-balance-higher-than-server (노랑·만능, 차이 SNAPSHOT_ALERT_DIFF 이상)
 * - large-first-seed (노랑·만능)
 * - value-rise-per-day 가 한도 x STAR_RATE_ABUSE_MULTIPLIER 초과
 * 나머지(속도·단일 급증·하늘 별·잔액 초과 사용)는 warn 으로 기록만 한다.
 */
function snapshotSeverity(kind: string, diff: number): "warn" | "critical" {
  return kind !== "blue" && diff >= SNAPSHOT_ALERT_DIFF ? "critical" : "warn";
}

function anomalyDoc(a: {
  uid: string; kind: string | null; before: number | null; after: number | null;
  source: string; rule: string; severity: "warn" | "critical";
  detail?: Record<string, unknown>;
}): Record<string, unknown> {
  return {
    ...a,
    detail: a.detail ?? {},
    reviewed: false,
    serverTime: FieldValue.serverTimestamp(),
    createdAt: new Date().toISOString(),
  };
}

function starsOf(data: Record<string, unknown> | undefined): Record<string, number | null> {
  const progress = (data?.progress ?? {}) as Record<string, unknown>;
  const pick = (k: string) => typeof progress[k] === "number" ? clampStar(progress[k] as number) : null;
  return {red: pick("redStars"), blue: pick("blueStars"), yellow: pick("yellowStars")};
}

function starValue(s: Record<string, number | null>): number {
  return (s.red ?? 0) + (s.yellow ?? 0) + (s.blue ?? 0) / 3;
}

/** users/{uid} 의 별 잔액 변화를 지켜보고 이상하면 star_anomalies 에 남긴다. 잔액은 바꾸지 않는다. */
export const watchStarBalances = onDocumentUpdated("users/{uid}", async (event) => {
  const uid = event.params.uid;
  const beforeData = event.data?.before.data();
  const afterData = event.data?.after.data();
  if (!beforeData || !afterData) return;
  const b = starsOf(beforeData);
  const a = starsOf(afterData);
  const rises: Array<{kind: string; before: number | null; after: number}> = [];
  for (const kind of ["red", "blue", "yellow"]) {
    const nb = b[kind];
    const na = a[kind];
    if (na === null) continue;
    if (nb === null || na > nb) rises.push({kind, before: nb, after: na});
  }
  if (rises.length === 0) return;

  const viaFunction = afterData.starBalanceUpdatedAt !== beforeData.starBalanceUpdatedAt;
  const anomalies: Array<Record<string, unknown>> = [];
  if (!viaFunction) {
    for (const r of rises) {
      anomalies.push(anomalyDoc({
        uid, kind: r.kind, before: r.before, after: r.after,
        source: "direct-write", rule: "balance-raised-outside-functions",
        severity: r.kind === "blue" ? "warn" : "critical",
      }));
    }
  }
  for (const r of rises) {
    if (r.before === null) continue; // 첫 시드는 seedStarBalance 가 따로 본다.
    if (r.after - r.before > (STAR_KIND_SPIKE_PER_WRITE[r.kind] ?? 650)) {
      anomalies.push(anomalyDoc({
        uid, kind: r.kind, before: r.before, after: r.after,
        source: viaFunction ? "function" : "direct-write", rule: "kind-spike-per-write", severity: "warn",
      }));
    }
  }
  // 처음 생긴 색(시드)은 가치 증가에서 뺀다.
  const bKnown = {...b};
  for (const k of Object.keys(bKnown)) if (bKnown[k] === null && a[k] !== null) bKnown[k] = a[k];
  const valueRise = Math.max(0, starValue(a) - starValue(bKnown));
  if (valueRise > STAR_VALUE_SPIKE_PER_WRITE) {
    anomalies.push(anomalyDoc({
      uid, kind: null, before: Math.round(starValue(bKnown)), after: Math.round(starValue(a)),
      source: viaFunction ? "function" : "direct-write", rule: "value-spike-per-write", severity: "warn",
      detail: {before: b, after: a},
    }));
  }

  const seoul = seoulStamp();
  const counterRef = adminDb.collection(STAR_ANOMALY_COUNTER_COLLECTION).doc(uid);
  await adminDb.runTransaction(async (tx) => {
    const c = await tx.get(counterRef);
    const hourKey = `${seoul.day}T${seoul.hour}`;
    const hourRise = (c.get("hourKey") === hourKey ? (c.get("hourRise") as number) || 0 : 0) + valueRise;
    const dayRise = (c.get("dayKey") === seoul.day ? (c.get("dayRise") as number) || 0 : 0) + valueRise;
    const flagged = (c.get("flagged") ?? {}) as Record<string, string>;
    const nextFlagged: Record<string, string> = {};
    if (hourRise > STAR_VALUE_RISE_PER_HOUR && flagged.hour !== hourKey) {
      nextFlagged.hour = hourKey;
      anomalies.push(anomalyDoc({
        uid, kind: null, before: null, after: Math.round(starValue(a)),
        source: "rate", rule: "value-rise-per-hour", severity: "warn",
        detail: {hourKey, rise: Math.round(hourRise), limit: STAR_VALUE_RISE_PER_HOUR},
      }));
    }
    if (dayRise > STAR_VALUE_RISE_PER_DAY && flagged.day !== seoul.day) {
      nextFlagged.day = seoul.day;
      anomalies.push(anomalyDoc({
        uid, kind: null, before: null, after: Math.round(starValue(a)),
        source: "rate", rule: "value-rise-per-day", severity: "warn",
        detail: {day: seoul.day, rise: Math.round(dayRise), limit: STAR_VALUE_RISE_PER_DAY},
      }));
    }
    if (dayRise > STAR_VALUE_RISE_PER_DAY * STAR_RATE_ABUSE_MULTIPLIER && flagged.dayAbuse !== seoul.day) {
      nextFlagged.dayAbuse = seoul.day;
      anomalies.push(anomalyDoc({
        uid, kind: null, before: null, after: Math.round(starValue(a)),
        source: "rate", rule: "value-rise-per-day-abuse", severity: "critical",
        detail: {day: seoul.day, rise: Math.round(dayRise), limit: STAR_VALUE_RISE_PER_DAY * STAR_RATE_ABUSE_MULTIPLIER},
      }));
    }
    tx.set(counterRef, {
      uid, hourKey, hourRise, dayKey: seoul.day, dayRise,
      flagged: {...flagged, ...nextFlagged}, updatedAt: new Date().toISOString(),
    }, {merge: true});
    for (const doc of anomalies) tx.set(adminDb.collection(STAR_ANOMALY_COLLECTION).doc(), doc);
  });
  if (anomalies.length > 0) {
    console.warn("[watchStarBalances] anomalies", {uid, count: anomalies.length, rises});
  }
});

/** users/{uid} 문서가 지워지면 서버 잔액 기준이 사라진다(이후 기기 잔액만 남음). 기록만 한다. */
export const watchStarBalanceReset = onDocumentDeleted("users/{uid}", async (event) => {
  const uid = event.params.uid;
  const s = starsOf(event.data?.data());
  if (s.red === null && s.blue === null && s.yellow === null) return;
  await adminDb.collection(STAR_ANOMALY_COLLECTION).add(anomalyDoc({
    uid, kind: null, before: Math.round(starValue(s)), after: null,
    source: "user-doc-deleted", rule: "server-balance-erased", severity: "warn",
    detail: {before: s},
  }));
});

// ---------------------------------------------------------------------------
// 관리자 푸시: star_anomalies 에 critical 이 생기면 관리자 기기로 FCM.
// 관리자 = admins/{uid} 문서 + ADMIN_EMAILS 계정(Auth 이메일로 uid 조회).
// 토큰 = users/{관리자uid}/fcmTokens (앱이 로그인 때 이미 저장함).
// 학생별 STAR_ALERT_THROTTLE_MINUTES 분에 한 번만 보내고, 그 사이 건수는 다음 알림에 붙인다.
// ---------------------------------------------------------------------------
const STAR_KIND_LABEL: Record<string, string> = {red: "만능 별", blue: "하늘 별", yellow: "노랑 별"};
const STAR_RULE_LABEL: Record<string, string> = {
  "balance-raised-outside-functions": "서버 함수 밖에서 잔액 증가",
  "client-balance-higher-than-server": "기기 잔액이 서버보다 높음",
  "large-first-seed": "첫 동기화 잔액이 큼",
  "value-rise-per-day-abuse": "하루 증가량 과다",
};

async function adminUids(): Promise<string[]> {
  const uids = new Set<string>();
  const snap = await adminDb.collection("admins").get();
  for (const doc of snap.docs) uids.add(doc.id);
  for (const email of ADMIN_EMAILS) {
    try {
      uids.add((await getAuth().getUserByEmail(email)).uid);
    } catch (_) {
      // 그 이메일로 가입한 계정이 없으면 건너뛴다.
    }
  }
  return [...uids];
}

function kstLabel(iso: unknown): string {
  const d = typeof iso === "string" ? new Date(iso) : new Date();
  const k = new Date((isNaN(d.getTime()) ? Date.now() : d.getTime()) + 9 * 3600 * 1000);
  const p = (n: number) => String(n).padStart(2, "0");
  return `${k.getUTCMonth() + 1}/${k.getUTCDate()} ${p(k.getUTCHours())}:${p(k.getUTCMinutes())} KST`;
}

export const notifyStarAnomaly = onDocumentCreated(`${STAR_ANOMALY_COLLECTION}/{id}`, async (event) => {
  const a = event.data?.data();
  if (!a || a.severity !== "critical" || typeof a.uid !== "string") return;
  const uid = a.uid as string;

  const throttleRef = adminDb.collection("star_anomaly_alerts").doc(uid);
  const now = Date.now();
  const suppressed = await adminDb.runTransaction(async (tx) => {
    const s = await tx.get(throttleRef);
    const last = (s.get("lastPushAt") as number) || 0;
    if (now - last < STAR_ALERT_THROTTLE_MINUTES * 60 * 1000) {
      tx.set(throttleRef, {pending: FieldValue.increment(1)}, {merge: true});
      return -1;
    }
    const pending = (s.get("pending") as number) || 0;
    tx.set(throttleRef, {uid, lastPushAt: now, pending: 0, lastAnomalyId: event.params.id}, {merge: true});
    return pending;
  });
  if (suppressed < 0) return;

  const user = await adminDb.collection("users").doc(uid).get();
  const nick = (user.get("displayName") as string | undefined)?.trim() || uid;
  const kind = typeof a.kind === "string" ? (STAR_KIND_LABEL[a.kind] ?? a.kind) : "별 가치";
  const before = a.before === null || a.before === undefined ? "없음" : String(a.before);
  const after = a.after === null || a.after === undefined ? "없음" : String(a.after);
  const rule = STAR_RULE_LABEL[a.rule as string] ?? String(a.rule);
  const title = `별 이상 증가: ${nick}`;
  const more = suppressed > 0 ? ` (이전 ${suppressed}건 생략)` : "";
  const body = `${kind} ${before}→${after} · ${kstLabel(a.createdAt)} · ${rule}${more}`;

  const admins = await adminUids();
  const tokenDocs = (await Promise.all(admins.map((id) =>
    adminDb.collection("users").doc(id).collection("fcmTokens").get()))).flatMap((s) => s.docs);
  const tokens = [...new Set(tokenDocs.map((d) => d.get("token")).filter((t): t is string => typeof t === "string" && t.length > 0))];
  if (tokens.length === 0) {
    console.warn("[notifyStarAnomaly] no admin tokens", {admins: admins.length});
    return;
  }
  const result = await getMessaging().sendEachForMulticast({
    tokens,
    notification: {title, body},
    data: {type: "star_anomaly", anomalyId: event.params.id, uid},
    android: {priority: "high", notification: {channelId: "homework", sound: "default"}},
    apns: {payload: {aps: {sound: "default"}}},
  });
  const stale = new Set(result.responses
    .map((r, i) => ({r, t: tokens[i]}))
    .filter(({r}) => r.error?.code === "messaging/registration-token-not-registered" || r.error?.code === "messaging/invalid-registration-token")
    .map(({t}) => t));
  await Promise.all(tokenDocs.filter((d) => stale.has(d.get("token"))).map((d) => d.ref.delete()));
  await event.data?.ref.set({pushedAt: new Date().toISOString(), pushedTo: result.successCount}, {merge: true});
});

/** 관리자 전용: 최근 별 이상 기록 목록(규칙을 바꾸지 않으려고 함수로 읽는다). */
export const listStarAnomalies = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "로그인이 필요합니다.");
  const email = (request.auth?.token.email ?? "").toLowerCase();
  const verified = request.auth?.token.email_verified === true;
  const adminDoc = await adminDb.collection("admins").doc(uid).get();
  if (!adminDoc.exists && !(verified && ADMIN_EMAILS.has(email))) {
    throw new HttpsError("permission-denied", "관리자만 볼 수 있습니다.");
  }
  const onlyCritical = (request.data as {onlyCritical?: unknown} | undefined)?.onlyCritical === true;
  const q = adminDb.collection(STAR_ANOMALY_COLLECTION).orderBy("createdAt", "desc").limit(onlyCritical ? 300 : 100);
  const snap = await q.get();
  let items = snap.docs.map((d) => ({id: d.id, ...d.data(), serverTime: null}));
  if (onlyCritical) items = items.filter((x) => (x as {severity?: string}).severity === "critical").slice(0, 100);
  const uids = [...new Set(items.map((x) => (x as {uid?: string}).uid).filter((x): x is string => !!x))];
  const names: Record<string, string> = {};
  await Promise.all(uids.map(async (u) => {
    const s = await adminDb.collection("users").doc(u).get();
    names[u] = (s.get("displayName") as string | undefined)?.trim() || "";
  }));
  return {items: items.map((x) => ({...x, nickname: names[(x as {uid?: string}).uid ?? ""] ?? ""}))};
});


/** A friend ID can be registered once per verified account. */
export const getMyReferralCode = onCall({region: REGION, invoker: "public"}, (request) =>
  getMyReferralStatus(adminDb, referralUid(request)));

export const redeemReferralCode = onCall({region: REGION, invoker: "public"}, (request) =>
  registerReferralCode(adminDb, referralUid(request), request.data?.code));

export const claimReferralReward = onCall({region: REGION, invoker: "public"}, (request) =>
  takeReferralReward(adminDb, referralUid(request), request.data?.device));

export const acknowledgeReferralReward = onCall({region: REGION, invoker: "public"}, (request) =>
  finishReferralReward(adminDb, referralUid(request), request.data?.device, request.data?.receipt));


/** Sail practice leaderboard. Client-reported; no rewards and no official verification. */
export const submitSailPracticeScore = onCall({region: REGION, invoker: "public"}, (request) =>
  submitSailPracticeResult(adminDb, sailRankingUid(request), request.data));

export const listSailPracticeScores = onCall({region: REGION, invoker: "public"}, (request) =>
  getSailPracticeRanking(adminDb, sailRankingUid(request)));

/** Parental consent email workflow (Apps Script morpheschool@gmail.com reply verification). */
const parentalConsentAppsScriptUrl = defineSecret("PARENTAL_CONSENT_APPS_SCRIPT_URL");
const parentalConsentWebhookSecret = defineSecret("PARENTAL_CONSENT_WEBHOOK_SECRET");

export const requestParentalConsentEmail = onCall(
  {
    region: REGION,
    invoker: "public",
    secrets: [parentalConsentAppsScriptUrl, parentalConsentWebhookSecret],
  },
  (request) =>
    handleRequestParentalConsentEmail(adminDb, request, {
      webAppUrl: parentalConsentAppsScriptUrl.value(),
      webhookSecret: parentalConsentWebhookSecret.value(),
    }),
);

export const getParentalConsentStatus = onCall(
  {region: REGION, invoker: "public"},
  (request) => handleGetParentalConsentStatus(adminDb, request),
);

export const revokeParentalConsent = onCall(
  {region: REGION, invoker: "public"},
  (request) => handleRevokeParentalConsent(adminDb, request),
);

export const confirmParentalConsentReply = onRequest(
  {
    region: REGION,
    invoker: "public",
    secrets: [parentalConsentWebhookSecret],
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ok: false, reason: "method_not_allowed"});
      return;
    }
    const provided = String(req.get("X-Mophe-Consent-Secret") ?? "").trim();
    const out = await handleConfirmParentalConsentReply(
      adminDb,
      (req.body ?? {}) as Record<string, unknown>,
      provided,
      parentalConsentWebhookSecret.value(),
    );
    res.status(out.statusCode).json(out.body);
  },
);
import {handleDeleteMyParentalConsentRecords, handleLinkParentalConsentToAccount} from "./parental_consent_link";

export const linkParentalConsentToAccount = onCall(
  {region: REGION, invoker: "public"},
  (request) => handleLinkParentalConsentToAccount(adminDb, request),
);

export const deleteMyParentalConsentRecords = onCall(
  {region: REGION, invoker: "public"},
  (request) => handleDeleteMyParentalConsentRecords(adminDb, request),
);