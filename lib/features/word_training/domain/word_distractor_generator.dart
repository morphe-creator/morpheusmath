import 'dart:math';

/// 한글·영어 유사 오답 보기 생성 (학습 모드용)
class WordDistractorGenerator {
  WordDistractorGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const _hangulStart = 0xAC00;
  static const _hangulEnd = 0xD7A3;

  /// 정답 1 + 유사 오답 4 = 총 5개 (부족 시 가능한 만큼)
  List<String> koreanChoices(String correct) {
    return _buildChoices(correct, _corruptKorean);
  }

  List<String> englishChoices(String correct) {
    return _buildChoices(
      correct,
      _corruptEnglish,
      isAcceptable: (c, cand) => !_isOnlyFirstLetterCapitalizedDistractor(c, cand),
    );
  }

  List<String> _buildChoices(
    String correct,
    String Function(String) corrupt, {
    bool Function(String correct, String candidate)? isAcceptable,
  }) {
    final out = <String>{correct};
    var attempts = 0;
    while (out.length < 5 && attempts < 80) {
      attempts++;
      final candidate = corrupt(correct);
      if (candidate != correct &&
          candidate.trim().isNotEmpty &&
          (isAcceptable == null || isAcceptable(correct, candidate))) {
        out.add(candidate);
      }
    }
    final list = out.toList()..shuffle(_random);
    return list;
  }

  String _corruptKorean(String text) {
    final runes = text.runes.toList();
    if (runes.isEmpty) return text;

    final hangulIndexes = <int>[];
    for (var i = 0; i < runes.length; i++) {
      if (_isHangul(runes[i])) hangulIndexes.add(i);
    }
    if (hangulIndexes.isEmpty) return _swapChars(text);

    final op = _random.nextInt(4);
    if (op == 0) {
      final i = hangulIndexes[_random.nextInt(hangulIndexes.length)];
      runes[i] = _mutateSyllable(runes[i]);
      return String.fromCharCodes(runes);
    }
    if (op == 1 && hangulIndexes.length >= 2) {
      final a = hangulIndexes[_random.nextInt(hangulIndexes.length)];
      var b = hangulIndexes[_random.nextInt(hangulIndexes.length)];
      if (a == b) b = hangulIndexes[(hangulIndexes.indexOf(a) + 1) % hangulIndexes.length];
      final t = runes[a];
      runes[a] = runes[b];
      runes[b] = t;
      return String.fromCharCodes(runes);
    }
    if (op == 2 && runes.length >= 2) {
      final i = hangulIndexes[_random.nextInt(hangulIndexes.length)];
      final insert = _mutateSyllable(runes[i]);
      runes.insert(i + 1, insert);
      return String.fromCharCodes(runes);
    }
    final removeAt = hangulIndexes[_random.nextInt(hangulIndexes.length)];
    runes.removeAt(removeAt);
    return runes.isEmpty ? text : String.fromCharCodes(runes);
  }

  String _corruptEnglish(String text) {
    final chars = text.split('');
    final letterIdx = <int>[];
    for (var i = 0; i < chars.length; i++) {
      if (_isLatinLetter(chars[i])) letterIdx.add(i);
    }
    if (letterIdx.isEmpty) return _swapChars(text);

    final op = _random.nextInt(5);
    if (op == 0) {
      final i = letterIdx[_random.nextInt(letterIdx.length)];
      chars[i] = _similarLatin(chars[i]);
      return chars.join();
    }
    if (op == 1 && letterIdx.length >= 2) {
      final a = letterIdx[_random.nextInt(letterIdx.length)];
      var b = letterIdx[_random.nextInt(letterIdx.length)];
      if (a == b) b = letterIdx[(letterIdx.indexOf(a) + 1) % letterIdx.length];
      final t = chars[a];
      chars[a] = chars[b];
      chars[b] = t;
      return chars.join();
    }
    if (op == 2) {
      final i = letterIdx[_random.nextInt(letterIdx.length)];
      chars.insert(i + 1, chars[i]);
      return chars.join();
    }
    if (op == 3 && letterIdx.isNotEmpty) {
      chars.removeAt(letterIdx[_random.nextInt(letterIdx.length)]);
      return chars.join();
    }
    var i = letterIdx[_random.nextInt(letterIdx.length)];
    // 전부 소문자인 정답에서 첫 글자만 대문자로 바꾸면 오해 유발 → 다른 위치 우선
    if (i == 0 && text == text.toLowerCase() && letterIdx.length > 1) {
      final nonFirst = letterIdx.where((idx) => idx != 0).toList();
      if (nonFirst.isNotEmpty) {
        i = nonFirst[_random.nextInt(nonFirst.length)];
      }
    }
    chars[i] = chars[i] == chars[i].toUpperCase()
        ? chars[i].toLowerCase()
        : chars[i].toUpperCase();
    return chars.join();
  }

  /// 정답이 모두 소문자일 때, 첫 글자만 대문자로 바꾼 보기(예: teacher → Teacher)
  bool _isOnlyFirstLetterCapitalizedDistractor(
    String correct,
    String candidate,
  ) {
    if (correct.isEmpty || candidate.length != correct.length) return false;
    if (correct != correct.toLowerCase()) return false;
    final first = candidate[0];
    if (first.toUpperCase() != first) return false;
    if (first.toLowerCase() != correct[0]) return false;
    return candidate.substring(1) == correct.substring(1);
  }

  String _swapChars(String text) {
    if (text.length < 2) return '$text${_random.nextBool() ? '?' : ''}';
    final chars = text.split('');
    var a = _random.nextInt(chars.length);
    var b = _random.nextInt(chars.length);
    if (a == b) b = (b + 1) % chars.length;
    final t = chars[a];
    chars[a] = chars[b];
    chars[b] = t;
    return chars.join();
  }

  int _mutateSyllable(int syllable) {
    final delta = _random.nextInt(9) + 1;
    final next = syllable + (_random.nextBool() ? delta : -delta);
    return next.clamp(_hangulStart, _hangulEnd);
  }

  String _similarLatin(String ch) {
    const pairs = {
      'a': ['o', 'e'],
      'b': ['d', 'p'],
      'c': ['e', 'o'],
      'd': ['b', 'o'],
      'e': ['a', 'i'],
      'i': ['l', 'e'],
      'l': ['i', '1'],
      'o': ['a', '0'],
      'n': ['m', 'r'],
      'm': ['n', 'w'],
      'r': ['n', 't'],
      's': ['z', 'c'],
      't': ['r', 'f'],
      'u': ['v', 'o'],
      'v': ['u', 'w'],
      'w': ['v', 'm'],
      'g': ['q', 'j'],
      'h': ['n', 'k'],
      'k': ['h', 'x'],
      'p': ['b', 'q'],
      'y': ['i', 'u'],
    };
    final lower = ch.toLowerCase();
    final alt = pairs[lower];
    if (alt != null) {
      final pick = alt[_random.nextInt(alt.length)];
      return ch == ch.toUpperCase() ? pick.toUpperCase() : pick;
    }
    final code = lower.codeUnitAt(0);
    final shifted = String.fromCharCode(
      (code + (_random.nextBool() ? 1 : -1)).clamp(97, 122),
    );
    return ch == ch.toUpperCase() ? shifted.toUpperCase() : shifted;
  }

  bool _isHangul(int code) => code >= _hangulStart && code <= _hangulEnd;

  bool _isLatinLetter(String ch) =>
      ch.length == 1 && RegExp(r'[A-Za-z]').hasMatch(ch);
}
