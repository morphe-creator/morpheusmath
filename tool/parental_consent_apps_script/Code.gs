/**
 * MorpheusSchool Parental Consent Mailer & Reply Verifier (Google Apps Script)
 * Sender account: morpheschool@gmail.com (consumer Gmail)
 *
 * Send: MailApp.sendEmail  -> scope https://www.googleapis.com/auth/script.send_mail
 * Read: Advanced Gmail service (Gmail API v1) -> scope https://www.googleapis.com/auth/gmail.readonly
 * Do not use GmailApp: it requires the full https://mail.google.com/ scope.
 * Own address: Gmail.Users.getProfile("me").emailAddress (gmail.readonly), not Session.getActiveUser().
 *
 * REQUIRED Script Properties (Project Settings -> Script Properties — NEVER commit values):
 *   - WEBHOOK_SECRET          : Shared secret matching Firebase Secret PARENTAL_CONSENT_WEBHOOK_SECRET
 *   - CONFIRM_WEBHOOK_URL     : Firebase Functions HTTPS URL for confirmParentalConsentReply
 *
 * OPTIONAL Script Properties:
 *   - DAILY_QUOTA_SAFETY_MARGIN : default "5"
 *   - PROCESSED_IDS_MAX         : default "300"
 *
 * After pasting, enable the Gmail advanced service if the manifest did not, then run
 * setupConsentReplyTrigger once. It creates the 5-minute pollConsentReplies trigger only if missing.
 */

var SUBJECT_PREFIX = "[모페스쿨 보호자 동의]";
var TOKEN_REGEX = /\[모페동의-(MOPH-[A-F0-9]{4}-[A-F0-9]{4}-[A-F0-9]{4})\]/i;
var REPLY_SEARCH_QUERY = 'subject:"모페동의" newer_than:3d -in:chats';

function getConfig_() {
  var props = PropertiesService.getScriptProperties();
  return {
    webhookSecret: (props.getProperty("WEBHOOK_SECRET") || "").trim(),
    confirmWebhookUrl: (props.getProperty("CONFIRM_WEBHOOK_URL") || "").trim(),
    safetyMargin: Math.max(0, parseInt(props.getProperty("DAILY_QUOTA_SAFETY_MARGIN") || "5", 10) || 5),
    processedIdsMax: Math.max(50, parseInt(props.getProperty("PROCESSED_IDS_MAX") || "300", 10) || 300),
  };
}

function jsonResponse_(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}

/**
 * Create the 5-minute reply poll trigger once. Extra copies of the same handler are removed.
 * Safe to run again.
 */
function setupConsentReplyTrigger() {
  var triggers = ScriptApp.getProjectTriggers();
  var kept = false;
  var removed = 0;
  for (var i = 0; i < triggers.length; i++) {
    if (triggers[i].getHandlerFunction() !== "pollConsentReplies") continue;
    if (!kept) {
      kept = true;
    } else {
      ScriptApp.deleteTrigger(triggers[i]);
      removed++;
    }
  }
  if (!kept) {
    ScriptApp.newTrigger("pollConsentReplies").timeBased().everyMinutes(5).create();
  }
  return { ok: true, created: !kept, removedDuplicates: removed };
}

/**
 * Web App entry point called ONLY by Firebase Functions (requestParentalConsentEmail).
 */
function doPost(e) {
  try {
    var cfg = getConfig_();
    if (!cfg.webhookSecret) {
      return jsonResponse_({ ok: false, reason: "server_not_configured" });
    }
    var body = JSON.parse((e && e.postData && e.postData.contents) || "{}");
    var providedSecret = (body.webhookSecret || "").trim();
    if (!providedSecret || providedSecret !== cfg.webhookSecret) {
      return jsonResponse_({ ok: false, reason: "forbidden" });
    }
    if (body.action !== "sendConsentEmail") {
      return jsonResponse_({ ok: false, reason: "unknown_action" });
    }

    var remaining = MailApp.getRemainingDailyQuota();
    if (remaining <= cfg.safetyMargin) {
      return jsonResponse_({
        ok: false,
        reason: "daily_quota_exceeded",
        remainingDailyQuota: remaining,
      });
    }

    var parentEmail = String(body.parentEmail || "").trim().toLowerCase();
    var targetInviteCode = String(body.targetInviteCode || "").trim();
    var token = String(body.token || "").trim().toUpperCase();
    var consentVersion = String(body.consentVersion || "").trim();
    var expiresAtIso = String(body.expiresAtIso || "").trim();

    if (!parentEmail || !targetInviteCode || !token) {
      return jsonResponse_({ ok: false, reason: "invalid_payload" });
    }

    var purpose = String(body.purpose || "online_consent");
    var isAgeChange = purpose === "age_change";
    var subject = isAgeChange
      ? "[모페스쿨 연령대 변경] 보호자 확인 요청 [모페동의-" + token + "]"
      : SUBJECT_PREFIX + " 만 14세 미만 온라인 학습 이용 동의 요청 [모페동의-" + token + "]";
    if (isAgeChange) {
      var ageBody = [
        "안녕하세요, 모페스쿨입니다.",
        "",
        "이 메일은 「연령대 변경」 확인 요청입니다.",
        "온라인 학습 이용을 위한 보호자 동의 요청과는 다른 요청입니다.",
        "",
        "기기의 연령대를 13세 이하(또는 응답하지 않음)에서 14세 이상으로 바꾸려는 요청이 있습니다.",
        "보호자께서 연령대 변경을 확인하시는 경우에만 답장해 주세요.",
        "",
        "■ 대상 학습자 식별코드: " + targetInviteCode,
        "■ 요청 종류: 연령대 변경",
        "■ 요청 유효 시각(UTC): " + expiresAtIso,
        "",
        "연령대 변경을 확인하시면 이 메일에 직접 답장으로 첫 줄에 「동의합니다」라고 적어 보내 주세요.",
        "(본 메일 제목의 식별번호 [모페동의-" + token + "]는 지우지 말아 주세요.)",
        "확인하지 않으시면 답장하지 않으셔도 됩니다.",
      ].join("\n");
      MailApp.sendEmail({ to: parentEmail, subject: subject, body: ageBody });
      return jsonResponse_({ ok: true, remainingDailyQuota: MailApp.getRemainingDailyQuota() });
    }
    var plainBody = [
      "안녕하세요, 모페스쿨입니다.",
      "",
      "만 14세 미만 학생의 온라인 학습 기능(로그인, 진도 저장, 선생님·보호자 연결)을 열기 위해",
      "법정대리인(보호자)의 동의를 요청드립니다.",
      "",
      "■ 대상 학습자 식별코드: " + targetInviteCode,
      "■ 동의문 버전: " + consentVersion,
      "■ 요청 유효 시각(UTC): " + expiresAtIso,
      "",
      "1. 수집·저장 항목",
      "- 로그인 계정 식별자(UID), 학습자 아이디코드, 닉네임, 학습 진도 및 점수, 선생님·보호자 연결 정보",
      "- 보호자 동의 기록(동의 시각, 동의문 버전, 확인 방법, 보호자 이메일 해시)",
      "- 보호자 이메일은 학습 기록 및 다른 사용자에게 보이는 화면에 노출되지 않습니다.",
      "",
      "2. 이용 목적",
      "- 기기 간 학습 진도 저장·복원, 선생님 숙제·진도 연결, 보호자 학습 분석 리포트 연결, 만 14세 미만 법정대리인 동의 확인",
      "",
      "3. 보관 기간",
      "- 회원 탈퇴 또는 보호자 동의 철회 시까지 (세부 법정 보관 기간은 개인정보 처리방침 확정본 기준)",
      "",
      "4. 거부할 권리 및 동의 후에도 계속 제한되는 기능",
      "- 동의를 거부하거나 앱 설정에서 언제든 철회할 수 있으며, 동의하지 않아도 기기 안에서 로컬 학습과 별 적립·사용이 가능합니다.",
      "- 동의 후에도 친구 추가, 온라인 대결, 상점/결제, 광고, 외부 AI, 발음 녹음 전송은 계속 닫혀 있습니다.",
      "",
      "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
      "[동의 방법]",
      "위 내용을 확인하시고 동의하신다면, 이 메일에 직접 답장으로",
      "첫 줄에 「동의합니다」라고 적어 보내 주세요.",
      "(본 메일 제목의 식별번호 [모페동의-" + token + "]는 지우지 말아 주세요.)",
      "동의하지 않으시면 답장하지 않으셔도 됩니다.",
      "답장하신 뒤 앱에 반영되기까지 최대 5분 정도 걸려요.",
      "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    ].join("\n");

    MailApp.sendEmail({
      to: parentEmail,
      subject: subject,
      body: plainBody,
    });

    return jsonResponse_({
      ok: true,
      remainingDailyQuota: MailApp.getRemainingDailyQuota(),
    });
  } catch (err) {
    return jsonResponse_({ ok: false, reason: "send_error" });
  }
}

function headerValue_(headers, name) {
  var want = String(name || "").toLowerCase();
  var list = headers || [];
  for (var i = 0; i < list.length; i++) {
    if (String(list[i].name || "").toLowerCase() === want) {
      return String(list[i].value || "");
    }
  }
  return "";
}

function charsetFromPart_(part) {
  var ct = headerValue_(part && part.headers, "Content-Type");
  var m = /charset\s*=\s*"?([^\s";]+)"?/i.exec(ct);
  var cs = m ? m[1].toUpperCase() : "UTF-8";
  if (cs === "UTF8") cs = "UTF-8";
  return cs;
}

function decodeBase64Url_(data, charset) {
  if (!data) return "";
  // Advanced Gmail service returns body.data as an already-decoded byte array.
  // A base64url string can still appear (e.g. raw REST); handle both.
  var bytes;
  if (Array.isArray(data) || (typeof data === "object" && typeof data.length === "number")) {
    bytes = data;
  } else {
    var str = String(data).replace(/=+$/, "");
    while (str.length % 4 !== 0) str += "=";
    bytes = Utilities.base64DecodeWebSafe(str);
  }
  try {
    return Utilities.newBlob(bytes).getDataAsString(charset || "UTF-8");
  } catch (err) {
    return Utilities.newBlob(bytes).getDataAsString("UTF-8");
  }
}

function decodePart_(part) {
  if (!part || !part.body || !part.body.data) return "";
  return decodeBase64Url_(part.body.data, charsetFromPart_(part));
}

function collectPlainText_(part, out) {
  if (!part) return;
  if (part.filename) return;
  var mime = String(part.mimeType || "").toLowerCase();
  if (mime === "text/plain") {
    var text = decodePart_(part);
    if (text) out.push(text);
    return;
  }
  var children = part.parts || [];
  for (var i = 0; i < children.length; i++) collectPlainText_(children[i], out);
}

function collectHtmlText_(part, out) {
  if (!part) return;
  if (part.filename) return;
  var mime = String(part.mimeType || "").toLowerCase();
  if (mime === "text/html") {
    var html = decodePart_(part);
    if (html) out.push(html);
    return;
  }
  var children = part.parts || [];
  for (var i = 0; i < children.length; i++) collectHtmlText_(children[i], out);
}

function htmlToText_(html) {
  return String(html || "")
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<br\s*\/?>/gi, "\n")
    .replace(/<\/(p|div|tr|li|h[1-6])>/gi, "\n")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;/gi, " ")
    .replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">")
    .replace(/&amp;/gi, "&")
    .replace(/&quot;/gi, '"');
}

/** Prefer text/plain, including nested multipart. Fall back to text/html only if no plain part exists. */
function extractPlainBody_(payload) {
  var plain = [];
  collectPlainText_(payload, plain);
  if (plain.length) return plain.join("\n");
  var html = [];
  collectHtmlText_(payload, html);
  if (!html.length) return "";
  return htmlToText_(html.join("\n"));
}

function messageView_(message) {
  var payload = (message && message.payload) || {};
  var headers = payload.headers || [];
  var internal = Number(message && message.internalDate);
  var date = isFinite(internal) && internal > 0 ? new Date(internal) : new Date();
  return {
    id: String((message && message.id) || ""),
    getHeader: function (name) { return headerValue_(headers, name); },
    getSubject: function () { return headerValue_(headers, "Subject"); },
    getFrom: function () { return headerValue_(headers, "From"); },
    getPlainBody: function () { return extractPlainBody_(payload); },
    getDate: function () { return date; },
  };
}

function listRecentConsentMessages_() {
  var ids = [];
  var pageToken = null;
  for (var page = 0; page < 3; page++) {
    var opts = { q: REPLY_SEARCH_QUERY, maxResults: 50 };
    if (pageToken) opts.pageToken = pageToken;
    var listed = Gmail.Users.Messages.list("me", opts);
    var messages = (listed && listed.messages) || [];
    for (var i = 0; i < messages.length; i++) {
      if (messages[i] && messages[i].id) ids.push(messages[i].id);
    }
    pageToken = listed && listed.nextPageToken;
    if (!pageToken) break;
  }
  return ids;
}

function ownMailboxEmail_() {
  var profile = Gmail.Users.getProfile("me");
  return String((profile && profile.emailAddress) || "").trim().toLowerCase();
}

/**
 * Time-driven trigger (every 5 minutes).
 * Reads recent replies through Gmail API v1, filters auto-replies & quoted text,
 * verifies explicit consent, and notifies Firebase Functions confirmParentalConsentReply.
 */
function pollConsentReplies() {
  var cfg = getConfig_();
  if (!cfg.webhookSecret || !cfg.confirmWebhookUrl) return;

  var props = PropertiesService.getScriptProperties();
  var processedRaw = props.getProperty("PROCESSED_MSG_IDS") || "[]";
  var processedList = [];
  try { processedList = JSON.parse(processedRaw); } catch (ignore) { processedList = []; }
  var processedSet = {};
  for (var i = 0; i < processedList.length; i++) processedSet[processedList[i]] = true;

  var myEmail = ownMailboxEmail_();
  var ids = listRecentConsentMessages_();
  var changed = false;

  for (var t = 0; t < ids.length; t++) {
    var msgId = ids[t];
    if (processedSet[msgId]) continue;
    var raw;
    try {
      raw = Gmail.Users.Messages.get("me", msgId, { format: "full" });
    } catch (ignoreGet) {
      continue;
    }
    var msg = messageView_(raw);
    var senderEmail = extractEmailAddress_(msg.getFrom());
    if (!senderEmail || (myEmail && senderEmail === myEmail)) continue;

    if (isAutoReplyOrBounce_(msg, senderEmail)) {
      processedSet[msgId] = true;
      processedList.push(msgId);
      changed = true;
      continue;
    }

    var token = extractToken_(msg.getSubject()) || extractToken_(msg.getPlainBody());
    if (!token) continue;

    var freshText = stripQuotedText_(msg.getPlainBody());
    if (!hasExplicitConsent_(freshText)) {
      processedSet[msgId] = true;
      processedList.push(msgId);
      changed = true;
      continue;
    }

    var res = UrlFetchApp.fetch(cfg.confirmWebhookUrl, {
      method: "post",
      contentType: "application/json",
      headers: { "X-Mophe-Consent-Secret": cfg.webhookSecret },
      payload: JSON.stringify({
        token: token,
        senderEmail: senderEmail,
        gmailMessageId: msgId,
        repliedAt: msg.getDate().toISOString(),
      }),
      muteHttpExceptions: true,
    });

    var code = res.getResponseCode();
    if (code === 200 || code === 403 || code === 404 || code === 409 || code === 410) {
      processedSet[msgId] = true;
      processedList.push(msgId);
      changed = true;
    }
  }

  if (changed) {
    if (processedList.length > cfg.processedIdsMax) {
      processedList = processedList.slice(processedList.length - cfg.processedIdsMax);
    }
    props.setProperty("PROCESSED_MSG_IDS", JSON.stringify(processedList));
  }
}

function extractEmailAddress_(fromHeader) {
  var s = String(fromHeader || "");
  var angle = s.match(/<([^>]+)>/);
  var email = (angle ? angle[1] : s).trim().toLowerCase();
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ? email : "";
}

function extractToken_(text) {
  var m = String(text || "").match(TOKEN_REGEX);
  return m ? m[1].toUpperCase() : null;
}

function isAutoReplyOrBounce_(msg, senderEmail) {
  if (/mailer-daemon|postmaster|no-reply|noreply/i.test(senderEmail)) return true;
  var autoSubmitted = String(msg.getHeader("Auto-Submitted") || "").toLowerCase();
  if (autoSubmitted && autoSubmitted !== "no") return true;
  if (msg.getHeader("X-Autoreply") || msg.getHeader("X-Autorespond")) return true;
  var suppress = String(msg.getHeader("X-Auto-Response-Suppress") || "").toLowerCase();
  if (suppress.indexOf("oof") >= 0 || suppress.indexOf("autoreply") >= 0) return true;
  var prec = String(msg.getHeader("Precedence") || "").toLowerCase();
  if (prec === "bulk" || prec === "auto_reply" || prec === "junk") return true;
  var subj = String(msg.getSubject() || "");
  if (/^(auto:|automatic reply|out of office|부재중|자동 ?응답)/i.test(subj)) return true;
  return false;
}

function stripQuotedText_(plainBody) {
  var lines = String(plainBody || "").replace(/\r\n/g, "\n").split("\n");
  var kept = [];
  for (var i = 0; i < lines.length; i++) {
    var line = lines[i];
    var trimmed = line.trim();
    if (/^>/.test(trimmed)) continue;
    if (/^On .+ wrote:$/i.test(trimmed)) break;
    if (/^-{2,}\s*(Original Message|원본 메시지|Forwarded message)/i.test(trimmed)) break;
    if (/^(From|보낸사람|발신):\s*/i.test(trimmed)) break;
    if (/^\d{4}년\s*\d{1,2}월\s*\d{1,2}일.+작성:$/i.test(trimmed)) break;
    if (trimmed.indexOf("━━━━━━━━━━━━━━━━") >= 0) break;
    kept.push(trimmed);
  }
  return kept.join("\n").trim();
}

function hasExplicitConsent_(freshText) {
  if (!freshText) return false;
  if (/(동의하지\s*않|미동의|거부|거절|반대|취소|철회)/.test(freshText)) {
    return false;
  }
  if (/(동의합니다|동의해요|동의함)/.test(freshText)) {
    return true;
  }
  var lines = freshText.split("\n");
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].trim() === "동의") return true;
  }
  return false;
}
