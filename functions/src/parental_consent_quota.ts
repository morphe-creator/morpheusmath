/**
 * Configurable daily quota & abuse-guard contract for parental consent emails.
 * Reuses the reserve/rollover logic from Hongryeon's guardian_email_quota_contract,
 * adapted for free Gmail Apps Script (default 100 recipients/day, configurable).
 */

export type QuotaAvailabilityStatus =
  | "available"
  | "daily"
  | "monthly"
  | "replyReserve"
  | "rate"
  | "cooldown"
  | "unavailable";

export interface ParentalEmailQuotaConfig {
  /** Configurable daily recipient limit (Gmail consumer Apps Script default: 100). */
  dailyLimit: number;
  /** Safety margin kept free for non-consent or concurrent traffic. */
  safetyMargin: number;
  /** Cooldown between resend attempts for the same target/parent. */
  resendCooldownMs: number;
  /** Max requests per targetInviteCode per UTC day. */
  maxPerTargetPerDay: number;
  /** Max requests per parentEmailHash per UTC day. */
  maxPerParentEmailPerDay: number;
}

export const DEFAULT_PARENTAL_EMAIL_QUOTA_CONFIG: ParentalEmailQuotaConfig = {
  dailyLimit: Number(process.env.PARENTAL_CONSENT_DAILY_LIMIT || 100) || 100,
  safetyMargin: Number(process.env.PARENTAL_CONSENT_SAFETY_MARGIN || 5) || 5,
  resendCooldownMs: Number(process.env.PARENTAL_CONSENT_COOLDOWN_MS || 5 * 60 * 1000) || 5 * 60 * 1000,
  maxPerTargetPerDay: Number(process.env.PARENTAL_CONSENT_MAX_PER_TARGET_DAY || 5) || 5,
  maxPerParentEmailPerDay: Number(process.env.PARENTAL_CONSENT_MAX_PER_PARENT_DAY || 5) || 5,
};

export interface QuotaEvaluationInput {
  nowMs: number;
  dailyUsed: number;
  inFlightCount: number;
  pendingReplyCount: number;
  targetDayCount: number;
  parentEmailDayCount: number;
  lastSentAtMs?: number | null;
  providerRemainingQuota?: number | null;
  config?: ParentalEmailQuotaConfig;
}

export interface QuotaEvaluationResult {
  status: QuotaAvailabilityStatus;
  serverNow: string;
  retryAt: string | null;
  mayReserve: boolean;
  dailyLimit: number;
  remainingDaily: number;
}

export function utcDayKey(nowMs: number): string {
  const d = new Date(nowMs);
  const y = d.getUTCFullYear();
  const m = String(d.getUTCMonth() + 1).padStart(2, "0");
  const day = String(d.getUTCDate()).padStart(2, "0");
  return `${y}-${m}-${day}`;
}

export function nextUtcDayMs(nowMs: number): number {
  const d = new Date(nowMs);
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate() + 1);
}

export function evaluateParentalEmailQuota(input: QuotaEvaluationInput): QuotaEvaluationResult {
  const cfg = input.config ?? DEFAULT_PARENTAL_EMAIL_QUOTA_CONFIG;
  const nowMs = input.nowMs;
  const serverNow = new Date(nowMs).toISOString();
  const nextResetIso = new Date(nextUtcDayMs(nowMs)).toISOString();

  const dailyLimit = Math.max(1, Math.floor(cfg.dailyLimit));
  const used = Math.max(0, Math.floor(input.dailyUsed));
  const inFlight = Math.max(0, Math.floor(input.inFlightCount));
  const safety = Math.max(0, Math.floor(cfg.safetyMargin));

  // If Apps Script reported an authoritative remaining quota, use the stricter bound.
  const effectiveRemainingFromLocal = Math.max(0, dailyLimit - used - inFlight - safety);
  const effectiveRemaining =
    typeof input.providerRemainingQuota === "number" && Number.isFinite(input.providerRemainingQuota)
      ? Math.max(0, Math.min(effectiveRemainingFromLocal, Math.floor(input.providerRemainingQuota) - safety))
      : effectiveRemainingFromLocal;

  if (
    typeof input.lastSentAtMs === "number" &&
    Number.isFinite(input.lastSentAtMs) &&
    nowMs - input.lastSentAtMs < cfg.resendCooldownMs
  ) {
    return {
      status: "cooldown",
      serverNow,
      retryAt: new Date(input.lastSentAtMs + cfg.resendCooldownMs).toISOString(),
      mayReserve: false,
      dailyLimit,
      remainingDaily: effectiveRemaining,
    };
  }

  if (
    input.targetDayCount >= cfg.maxPerTargetPerDay ||
    input.parentEmailDayCount >= cfg.maxPerParentEmailPerDay
  ) {
    return {
      status: "rate",
      serverNow,
      retryAt: nextResetIso,
      mayReserve: false,
      dailyLimit,
      remainingDaily: effectiveRemaining,
    };
  }

  if (effectiveRemaining <= 0) {
    return {
      status: "daily",
      serverNow,
      retryAt: nextResetIso,
      mayReserve: false,
      dailyLimit,
      remainingDaily: 0,
    };
  }

  return {
    status: "available",
    serverNow,
    retryAt: null,
    mayReserve: true,
    dailyLimit,
    remainingDaily: effectiveRemaining,
  };
}
