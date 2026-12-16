/// 비문학 본문·대화 읽어주기의 감정 마디 분할과 속도·높낮이 계산.
///
/// 단어를 하나씩 쪼개지 않고, 감탄사·감탄문·말줄임·의문·서술 마디로만 나눈다.
/// Flutter에 의존하지 않아 단위 테스트가 가능하다.
library;

import 'dart:async';

/// 한 마디의 감정 종류.
enum SpeechProsodyKind {
  /// 단독 감탄사. 예: 우와!, 앗!, 어?!, 진짜?!
  particle,

  /// 일반 감탄문. 예: 정말 크다!
  exclamation,

  /// 고민·한숨·말줄임. 예: 음…, 글쎄…, 휴…
  hesitation,

  /// 의문문. 예: 이게 뭘까?
  question,

  /// 일반 서술.
  narrative,
}

/// 읽어 줄 한 마디와 계산된 속도·높낮이·쉼.
class SpeechProsodyClause {
  const SpeechProsodyClause({
    required this.text,
    required this.kind,
    required this.rate,
    required this.pitch,
    required this.pauseAfterMs,
  });

  /// TTS에 넘길 말. 따옴표는 걷어 냈다.
  final String text;
  final SpeechProsodyKind kind;
  final double rate;
  final double pitch;

  /// 이 마디를 읽은 뒤 쉴 시간(밀리초).
  final int pauseAfterMs;
}

/// 재생 세션과 마디 사이 쉼을 바로 취소할 수 있는 가드.
///
/// [begin]으로 새 세션을 열고, 정지·페이지 이동·화면 닫기에서는 [cancel]을
/// 호출한다. [wait] 중이어도 타이머가 풀리며 바로 반환된다.
class SpeechProsodyPause {
  var _sessionId = 0;
  Timer? _timer;
  Completer<void>? _completer;

  int get sessionId => _sessionId;

  /// 이전 세션을 취소하고 새 세션 번호를 돌려준다.
  int begin() {
    cancel();
    return _sessionId;
  }

  /// 세션을 무효로 만들고, 진행 중인 쉼을 즉시 끝낸다.
  void cancel() {
    _sessionId++;
    _timer?.cancel();
    _timer = null;
    final pending = _completer;
    _completer = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
  }

  bool isCurrent(int sessionId) => sessionId == _sessionId;

  /// [sessionId]가 현재 세션일 때만 [milliseconds]만큼 쉰다.
  Future<void> wait(int milliseconds, int sessionId) async {
    if (milliseconds <= 0 || sessionId != _sessionId) return;
    final pending = Completer<void>();
    _completer = pending;
    _timer = Timer(Duration(milliseconds: milliseconds), () {
      if (!pending.isCompleted) pending.complete();
    });
    try {
      await pending.future;
    } finally {
      if (identical(_completer, pending)) {
        _completer = null;
        _timer = null;
      }
    }
  }
}

/// 감정 마디 분할과 억양 오프셋.
abstract final class SpeechProsody {
  static const double pitchMin = 0.75;
  static const double pitchMax = 1.45;
  static const double rateMin = 0.30;
  static const double rateMax = 0.65;

  static const double particlePitchOffset = 0.12;
  static const double exclamationPitchOffset = 0.09;
  static const double hesitationPitchOffset = -0.08;
  static const double questionPitchOffset = 0.05;

  static const double particleRateOffset = 0.04;
  static const double exclamationRateOffset = 0.03;
  static const double hesitationRateOffset = -0.04;

  static const int particlePauseMs = 180;
  static const int exclamationPauseMs = 180;
  static const int hesitationPauseMs = 220;
  static const int questionPauseMs = 120;
  static const int narrativePauseMs = 80;

  /// [text]를 자연스러운 마디로 나누고, 화자 기본값 위에 오프셋을 얹는다.
  static List<SpeechProsodyClause> split({
    required String text,
    required double baseRate,
    required double basePitch,
  }) {
    final parts = _cut(text);
    final clauses = <SpeechProsodyClause>[];
    for (final part in parts) {
      final speak = sanitizeSpeakText(part);
      if (speak.isEmpty || _isPunctuationOnly(speak)) continue;
      final kind = classify(part);
      clauses.add(
        SpeechProsodyClause(
          text: speak,
          kind: kind,
          rate: clampRate(baseRate + rateOffset(kind)),
          pitch: clampPitch(basePitch + pitchOffset(kind)),
          pauseAfterMs: pauseAfterMs(kind),
        ),
      );
    }
    return clauses;
  }

  static double pitchOffset(SpeechProsodyKind kind) => switch (kind) {
        SpeechProsodyKind.particle => particlePitchOffset,
        SpeechProsodyKind.exclamation => exclamationPitchOffset,
        SpeechProsodyKind.hesitation => hesitationPitchOffset,
        SpeechProsodyKind.question => questionPitchOffset,
        SpeechProsodyKind.narrative => 0,
      };

  static double rateOffset(SpeechProsodyKind kind) => switch (kind) {
        SpeechProsodyKind.particle => particleRateOffset,
        SpeechProsodyKind.exclamation => exclamationRateOffset,
        SpeechProsodyKind.hesitation => hesitationRateOffset,
        SpeechProsodyKind.question => 0,
        SpeechProsodyKind.narrative => 0,
      };

  static int pauseAfterMs(SpeechProsodyKind kind) => switch (kind) {
        SpeechProsodyKind.particle => particlePauseMs,
        SpeechProsodyKind.exclamation => exclamationPauseMs,
        SpeechProsodyKind.hesitation => hesitationPauseMs,
        SpeechProsodyKind.question => questionPauseMs,
        SpeechProsodyKind.narrative => narrativePauseMs,
      };

  static double clampPitch(double pitch) =>
      pitch.clamp(pitchMin, pitchMax).toDouble();

  static double clampRate(double rate) =>
      rate.clamp(rateMin, rateMax).toDouble();

  /// 따옴표를 걷어 내고 공백을 정리한다. 감탄·물음 부호는 남긴다.
  static String sanitizeSpeakText(String raw) {
    final buffer = StringBuffer();
    var pendingSpace = false;
    var wrote = false;
    for (final rune in raw.runes) {
      final ch = String.fromCharCode(rune);
      if (_quoteChars.contains(ch)) continue;
      if (ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r') {
        if (wrote) pendingSpace = true;
        continue;
      }
      if (pendingSpace) {
        buffer.write(' ');
        pendingSpace = false;
      }
      buffer.write(ch);
      wrote = true;
    }
    return buffer.toString();
  }

  /// 원문 마디(따옴표 포함 가능)의 감정 종류를 고른다.
  static SpeechProsodyKind classify(String raw) {
    final trimmed = raw.trim();
    final bare = _bareWord(trimmed);
    final ending = _endingKind(trimmed);
    if (_surpriseWords.contains(bare)) {
      if (ending != _ClauseEnding.question || _isStandalone(trimmed, bare)) {
        return SpeechProsodyKind.particle;
      }
    }
    if (ending == _ClauseEnding.exclamation) {
      return SpeechProsodyKind.exclamation;
    }
    if (_hesitationWords.contains(bare)) {
      return SpeechProsodyKind.hesitation;
    }
    if (ending == _ClauseEnding.ellipsis) {
      return SpeechProsodyKind.hesitation;
    }
    if (ending == _ClauseEnding.question) {
      return SpeechProsodyKind.question;
    }
    return SpeechProsodyKind.narrative;
  }
}

const _surpriseWords = {
  '우와',
  '우와아',
  '와',
  '와우',
  '앗',
  '앗차',
  '어',
  '어어',
  '야호',
  '이야호',
  '헉',
  '헐',
  '진짜',
  '어머',
  '어머나',
  '아이고',
  '아이구',
  '으악',
  '악',
  '대박',
  '세상에',
  '어떡해',
  '이야',
  '오호',
  '엥',
  '이런',
  '얏',
  '와아',
};

const _hesitationWords = {
  '음',
  '으음',
  '글쎄',
  '글쎄요',
  '휴',
  '후',
  '하아',
  '어라',
  '흠',
  '뭐랄까',
};

const _quoteChars = {
  '"',
  "'",
  '`',
  '\u201C',
  '\u201D',
  '\u2018',
  '\u2019',
  '「',
  '」',
  '『',
  '』',
  '〈',
  '〉',
  '《',
  '》',
};

enum _ClauseEnding { none, exclamation, question, ellipsis, period }

bool _isStandalone(String trimmed, String bare) {
  return _bareWord(trimmed) == bare;
}

String _bareWord(String text) {
  final sanitized = SpeechProsody.sanitizeSpeakText(text);
  var start = 0;
  var end = sanitized.length;
  bool isAffix(int i) {
    if (i < 0 || i >= sanitized.length) return false;
    final ch = sanitized[i];
    return ch == '!' ||
        ch == '！' ||
        ch == '?' ||
        ch == '？' ||
        ch == '.' ||
        ch == '。' ||
        ch == ',' ||
        ch == '，' ||
        ch == '…' ||
        ch == '·';
  }

  while (start < end && isAffix(start)) {
    start++;
  }
  while (end > start && isAffix(end - 1)) {
    end--;
  }
  // 앞쪽 점 세 개(...).
  while (end - start >= 3 && sanitized.substring(end - 3, end) == '...') {
    end -= 3;
  }
  return sanitized.substring(start, end).trim();
}

_ClauseEnding _endingKind(String text) {
  final sanitized = SpeechProsody.sanitizeSpeakText(text);
  if (sanitized.isEmpty) return _ClauseEnding.none;
  var i = sanitized.length;
  while (i > 0 && _isSoftTrailer(sanitized[i - 1])) {
    i--;
  }
  if (i == 0) return _ClauseEnding.none;
  if (i >= 3 && sanitized.substring(i - 3, i) == '...') {
    return _ClauseEnding.ellipsis;
  }
  final last = sanitized[i - 1];
  if (last == '…') return _ClauseEnding.ellipsis;
  final prev = i >= 2 ? sanitized[i - 2] : '';
  if ((last == '!' || last == '！') && (prev == '?' || prev == '？')) {
    return _ClauseEnding.exclamation;
  }
  if ((last == '?' || last == '？') && (prev == '!' || prev == '！')) {
    return _ClauseEnding.exclamation;
  }
  if (last == '!' || last == '！') return _ClauseEnding.exclamation;
  if (last == '?' || last == '？') return _ClauseEnding.question;
  if (last == '.' || last == '。') return _ClauseEnding.period;
  return _ClauseEnding.none;
}

bool _isSoftTrailer(String ch) =>
    ch == ',' || ch == '，' || ch == ' ' || _quoteChars.contains(ch);

bool _isPunctuationOnly(String text) {
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    if (ch == ' ' || ch == '\t') continue;
    if (_quoteChars.contains(ch)) continue;
    if (ch == '!' ||
        ch == '！' ||
        ch == '?' ||
        ch == '？' ||
        ch == '.' ||
        ch == '。' ||
        ch == ',' ||
        ch == '，' ||
        ch == '…' ||
        ch == '·' ||
        ch == '-') {
      continue;
    }
    return false;
  }
  return true;
}

List<String> _cut(String text) {
  if (text.trim().isEmpty) return const [];
  final parts = <String>[];
  final buffer = StringBuffer();

  void flush() {
    final raw = buffer.toString();
    buffer.clear();
    if (raw.trim().isEmpty) return;
    parts.add(raw.trim());
  }

  var i = 0;
  while (i < text.length) {
    if (_startsWithDots(text, i)) {
      buffer.write('...');
      i += 3;
      i = _takeTrailingQuotes(text, i, buffer);
      flush();
      i = _skipSpaces(text, i);
      continue;
    }
    final ch = text[i];
    if (ch == '…') {
      buffer.write(ch);
      i++;
      while (i < text.length && text[i] == '…') {
        buffer.write(text[i]);
        i++;
      }
      i = _takeTrailingQuotes(text, i, buffer);
      flush();
      i = _skipSpaces(text, i);
      continue;
    }
    buffer.write(ch);
    i++;
    if (ch == '!' || ch == '！') {
      if (i < text.length && (text[i] == '?' || text[i] == '？')) {
        buffer.write(text[i]);
        i++;
      }
      i = _takeTrailingQuotes(text, i, buffer);
      flush();
      i = _skipSpaces(text, i);
      continue;
    }
    if (ch == '?' || ch == '？') {
      if (i < text.length && (text[i] == '!' || text[i] == '！')) {
        buffer.write(text[i]);
        i++;
      }
      i = _takeTrailingQuotes(text, i, buffer);
      flush();
      i = _skipSpaces(text, i);
      continue;
    }
    if ((ch == '.' || ch == '。') && !_isDecimalDot(text, i - 1)) {
      i = _takeTrailingQuotes(text, i, buffer);
      flush();
      i = _skipSpaces(text, i);
      continue;
    }
    if ((ch == ',' || ch == '，') &&
        (_surpriseWords.contains(_bareWord(buffer.toString())) ||
            _hesitationWords.contains(_bareWord(buffer.toString())))) {
      i = _takeTrailingQuotes(text, i, buffer);
      flush();
      i = _skipSpaces(text, i);
      continue;
    }
  }
  flush();
  return parts;
}

bool _startsWithDots(String text, int i) =>
    i + 2 < text.length &&
    text[i] == '.' &&
    text[i + 1] == '.' &&
    text[i + 2] == '.';

bool _isDecimalDot(String text, int dotIndex) {
  if (dotIndex <= 0 || dotIndex + 1 >= text.length) return false;
  final prev = text.codeUnitAt(dotIndex - 1);
  final next = text.codeUnitAt(dotIndex + 1);
  return prev >= 0x30 && prev <= 0x39 && next >= 0x30 && next <= 0x39;
}

int _takeTrailingQuotes(String text, int i, StringBuffer buffer) {
  while (i < text.length && _quoteChars.contains(text[i])) {
    buffer.write(text[i]);
    i++;
  }
  return i;
}

int _skipSpaces(String text, int i) {
  while (i < text.length &&
      (text[i] == ' ' || text[i] == '\t' || text[i] == '\n' || text[i] == '\r')) {
    i++;
  }
  return i;
}
