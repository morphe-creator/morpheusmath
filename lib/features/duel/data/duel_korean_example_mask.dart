/// 국어 대결 예문에서 정답 낱말이 보이지 않게 가린다.
///
/// 사전형(설레다)이 예문에 활용형(설레는)으로 나와도 어간만 `＿＿`로 바꾸고,
/// 뒤에 붙은 조사·어미는 남긴다. 안전하게 가릴 수 없으면 null을 돌려
/// 예문 전체를 숨긴다.
abstract final class DuelKoreanExampleMask {
  DuelKoreanExampleMask._();

  /// 정답 자리를 대신하는 빈칸.
  static const blank = '＿＿';

  /// 가린 예문. 유출 위험이 남으면 null.
  static String? mask(String answer, String example) {
    final word = answer.trim();
    final text = example.trim();
    if (text.isEmpty) return null;
    if (word.isEmpty) return text;

    final spans = _spans(word, text);
    if (word.length == 1 && spans.any((span) => !_safeShortSpan(text, span))) {
      return null;
    }
    var out = text;
    for (final span in spans.reversed) {
      out = out.replaceRange(span.start, span.end, blank);
    }
    if (leaks(word, out)) return null;
    return out;
  }

  /// [text]에 정답 또는 길이 2 이상 어간이 남아 있는지.
  static bool leaks(String answer, String text) {
    final word = answer.trim();
    if (word.isEmpty) return false;
    if (text.contains(word)) return true;
    for (final stem in stemsForLeakCheck(word)) {
      if (text.contains(stem)) return true;
    }
    return false;
  }

  /// 유출 검사에 쓰는 어간(길이 2 이상, 긴 것부터).
  static List<String> stemsForLeakCheck(String answer) {
    final word = answer.trim();
    final out = <String>[];
    void add(String value) {
      final stem = value.trim();
      if (stem.length >= 2 && !out.contains(stem)) out.add(stem);
    }

    if (word.endsWith('하다') && word.length >= 4) {
      add(word.substring(0, word.length - 1));
      add(word.substring(0, word.length - 2));
    } else if (word.endsWith('되다') && word.length >= 4) {
      add(word.substring(0, word.length - 1));
      add(word.substring(0, word.length - 2));
    } else if (word.endsWith('이다') && word.length >= 4) {
      add(word.substring(0, word.length - 1));
      add(word.substring(0, word.length - 2));
    } else if (word.endsWith('다') && word.length >= 3) {
      add(word.substring(0, word.length - 1));
    }
    return out;
  }

  static List<({int start, int end})> _spans(String word, String text) {
    final spans = <({int start, int end})>[];

    void add(int start, int end) {
      if (start < 0 || end <= start || end > text.length) return;
      for (final span in spans) {
        if (start < span.end && end > span.start) return;
      }
      spans.add((start: start, end: end));
    }

    var cursor = 0;
    while (cursor < text.length) {
      final at = text.indexOf(word, cursor);
      if (at < 0) break;
      add(at, at + word.length);
      cursor = at + word.length;
    }

    final stems = stemsForLeakCheck(word);
    final shortStem = _shortVerbStem(word);
    for (var i = 0; i < text.length; i++) {
      if (_covered(spans, i)) continue;
      final irregular = _reuIrregularSpan(stems, text, i);
      if (irregular != null) {
        add(irregular.start, irregular.end);
        continue;
      }
      var best = 0;
      for (final stem in stems) {
        final n = _coreMatchLen(stem, text, i);
        if (n == stem.length && n > best) best = n;
      }
      if (best > 0) {
        add(i, i + best);
        continue;
      }
      if (shortStem != null) {
        final short = _shortVerbSpan(shortStem, text, i);
        if (short != null) add(short.start, short.end);
      }
    }

    spans.sort((a, b) => a.start.compareTo(b.start));
    return spans;
  }

  static bool _covered(List<({int start, int end})> spans, int index) {
    for (final span in spans) {
      if (index >= span.start && index < span.end) return true;
    }
    return false;
  }

  /// 오르다 → 올랐어요처럼 르 불규칙의 어간 자리를 찾는다.
  static ({int start, int end})? _reuIrregularSpan(
    List<String> stems,
    String text,
    int index,
  ) {
    for (final stem in stems) {
      if (stem.length < 2 || stem[stem.length - 1] != '르') continue;
      final head = stem.substring(0, stem.length - 1);
      final last = head[head.length - 1];
      final raised = _withBatchimRieul(last);
      if (raised == null) continue;
      final prefix = head.substring(0, head.length - 1);
      if (prefix.isNotEmpty &&
          _coreMatchLen(prefix, text, index) != prefix.length) {
        continue;
      }
      final lastIndex = index + head.length - 1;
      if (lastIndex >= text.length || text[lastIndex] != raised) continue;
      var end = lastIndex + 1;
      if (end < text.length && _onset(text[end]) == 5) {
        end += 1;
      }
      return (start: index, end: end);
    }
    return null;
  }

  static int _coreMatchLen(String stem, String text, int start) {
    var n = 0;
    while (n < stem.length &&
        start + n < text.length &&
        _sameHangulCore(stem[n], text[start + n])) {
      n++;
    }
    return n;
  }

  /// 초성·중성이 같으면 같은 줄기로 본다. 올랐의 올과 오르다의 오처럼
  /// 받침만 달라져도 이어진 활용으로 취급한다.
  static bool _sameHangulCore(String left, String right) {
    if (left == right) return true;
    if (left.isEmpty || right.isEmpty) return false;
    final a = left.codeUnitAt(0);
    final b = right.codeUnitAt(0);
    const base = 0xAC00;
    if (a < base || a > 0xD7A3 || b < base || b > 0xD7A3) return false;
    return (a - base) ~/ 28 == (b - base) ~/ 28;
  }

  /// 종성 ㄹ(8)을 붙인 음절. 이미 받침이 있으면 만들지 않는다.
  static String? _withBatchimRieul(String syllable) {
    if (syllable.isEmpty) return null;
    final code = syllable.codeUnitAt(0);
    const base = 0xAC00;
    if (code < base || code > 0xD7A3) return null;
    final offset = code - base;
    if (offset % 28 != 0) return null;
    return String.fromCharCode(code + 8);
  }

  /// 한글 초성 번호. 한글이 아니면 -1.
  static int _onset(String syllable) {
    if (syllable.isEmpty) return -1;
    final code = syllable.codeUnitAt(0);
    const base = 0xAC00;
    if (code < base || code > 0xD7A3) return -1;
    return (code - base) ~/ 588;
  }

  /// 한 글자 정답은 앞뒤가 다른 한글 어간에 붙어 있으면 가리지 않고 숨긴다.
  static bool _safeShortSpan(String text, ({int start, int end}) span) {
    if (span.start > 0 && _isHangul(text[span.start - 1])) return false;
    if (span.end >= text.length) return true;
    if (!_isHangul(text[span.end])) return true;
    final rest = text.substring(span.end, _hangulRunEnd(text, span.end));
    return _isVerbEnding(rest);
  }

  /// 가다·오다처럼 어간이 한 글자인 용언의 활용형을 찾는다.
  static String? _shortVerbStem(String word) {
    if (word.length == 2 && word.endsWith('다') && _isHangul(word[0])) {
      return word[0];
    }
    return null;
  }

  static ({int start, int end})? _shortVerbSpan(
    String stem,
    String text,
    int index,
  ) {
    if (index >= text.length || !_sameHangulCore(stem, text[index])) {
      return null;
    }
    if (index > 0 && _isHangul(text[index - 1])) {
      return null;
    }
    final end = _hangulRunEnd(text, index + 1);
    final rest = text.substring(index + 1, end);
    if (!_isVerbEnding(rest)) {
      return null;
    }
    return (start: index, end: index + 1);
  }

  static int _hangulRunEnd(String text, int start) {
    var i = start;
    while (i < text.length && _isHangul(text[i])) {
      i++;
    }
    return i;
  }

  static bool _isHangul(String syllable) {
    if (syllable.isEmpty) return false;
    final code = syllable.codeUnitAt(0);
    return code >= 0xAC00 && code <= 0xD7A3;
  }

  /// 어미·조사처럼 보이는 나머지 음절인지 탐욕적으로 판별한다.
  /// ‘가게에’의 ‘게에’처럼 다른 낱말의 일부는 어미로 보지 않는다.
  static bool _isVerbEnding(String rest) {
    if (rest.isEmpty) return true;
    const pieces = [
      '습니다만',
      '습니까',
      '습니다',
      '셨어요',
      '셨어요',
      '으세요',
      '으세요',
      '었어요',
      '았어요',
      '였어요',
      '겠어요',
      '는데요',
      'ㄹ까요',
      '을까요',
      '세요',
      '셔요',
      '셔서',
      '는데',
      '니까',
      '지만',
      '면서',
      '려고',
      '도록',
      '더니',
      '거나',
      '었',
      '았',
      '였',
      '겠',
      '는',
      '던',
      '고',
      '서',
      '면',
      '니',
      '며',
      '요',
      '다',
      '지',
      '군',
      '네',
      '라',
      '와',
      '워',
      '봐',
      '줘',
      '도',
      '야',
      '죠',
      '께',
      '이',
      '을',
      '를',
      '은',
      '는',
      '의',
      '에서',
      '에게',
      '으로',
      '부터',
      '까지',
      '처럼',
      '하고',
      '에',
      '로',
      '만',
      '과',
    ];
    var cursor = 0;
    while (cursor < rest.length) {
      var matched = 0;
      for (final piece in pieces) {
        if (rest.startsWith(piece, cursor) && piece.length > matched) {
          matched = piece.length;
        }
      }
      if (matched == 0) return false;
      cursor += matched;
    }
    return cursor == rest.length;
  }
}
