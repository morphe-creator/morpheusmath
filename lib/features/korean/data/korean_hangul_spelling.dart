/// 초등 받아쓰기에서 낱말에 조사를 붙이고, 한 소리만 다른 보기를 만든다.
abstract final class KoreanEojeol {
  static bool hasBatchim(String word) {
    if (word.isEmpty) return false;
    final syllable = _parse(_last(word));
    return syllable != null && syllable.finalConsonant != 0;
  }

  static String asSubject(String stem) =>
      '$stem${hasBatchim(stem) ? '이' : '가'}';

  static String asObject(String stem) => '$stem${hasBatchim(stem) ? '을' : '를'}';

  static String asCompanion(String stem) =>
      '$stem${hasBatchim(stem) ? '과' : '와'}';

  static String asOwner(String stem) => '$stem의';

  static String asPlace(String stem) => '$stem에서';

  /// 1~4단계는 4칸, 5~6단계는 4칸, 7~8단계는 5칸, 9단계부터는 6칸이다.
  static int panelCount(int level) {
    if (level >= 9) return 6;
    if (level >= 7) return 5;
    return 4;
  }

  /// 정답은 항상 첫 칸이다. 화면에서 다시 섞는다.
  ///
  /// 5단계부터는 다른 낱말 1칸과 정답 1칸을 두고, 나머지를 아이들이
  /// 헷갈리는 실수 칸으로 채운다. 5~6단계는 실수 2칸이다.
  static List<String> choicesFor({
    required String answer,
    required List<String> alternates,
    required int salt,
    int level = 1,
    bool swapParticle = true,
    Set<String> alsoBlocked = const {},
  }) {
    if (level < 5) {
      return fourChoices(
        answer: answer,
        alternates: alternates,
        salt: salt,
        swapParticle: swapParticle,
      );
    }
    final mistakesNeeded = panelCount(level) - 2;
    final other = _otherWord(answer, alternates, salt);
    if (other == null) {
      throw StateError('다른 낱말 보기가 없습니다: $answer');
    }
    final blocked = {answer, ...alternates, ...alsoBlocked};
    final mistakes = <String>[];
    void add(String? value) {
      final text = value?.trim();
      if (text == null ||
          text.isEmpty ||
          blocked.contains(text) ||
          mistakes.contains(text)) {
        return;
      }
      mistakes.add(text);
    }

    if (swapParticle) add(_swapParticle(answer));
    for (final variant in _spellingVariants(answer)) {
      if (mistakes.length >= mistakesNeeded) break;
      add(variant);
    }
    if (mistakes.length < mistakesNeeded) {
      throw StateError(
        '실수 보기가 부족합니다: $answer ${mistakes.length}/$mistakesNeeded',
      );
    }
    return [answer, ...mistakes.take(mistakesNeeded), other];
  }

  static String? _otherWord(String answer, List<String> alternates, int salt) {
    final pool = [
      for (final word in alternates)
        if (word.trim().isNotEmpty && word != answer) word,
    ];
    if (pool.isEmpty) return null;
    return pool[salt.abs() % pool.length];
  }

  /// 정답은 항상 첫 칸이다. 화면에서 다시 섞는다.
  static List<String> fourChoices({
    required String answer,
    required List<String> alternates,
    required int salt,
    bool swapParticle = true,
  }) {
    final result = <String>[answer];
    void add(String? value) {
      final text = value?.trim();
      if (text == null || text.isEmpty || result.contains(text)) return;
      result.add(text);
    }

    if (swapParticle) add(_swapParticle(answer));
    final variants = _spellingVariants(answer);
    if (alternates.isNotEmpty) {
      add(alternates[salt.abs() % alternates.length]);
    }
    if (variants.isNotEmpty) add(variants[salt.abs() % variants.length]);
    for (var i = 0; i < alternates.length && result.length < 4; i++) {
      add(alternates[(salt.abs() + 1 + i) % alternates.length]);
    }
    for (final variant in variants) {
      if (result.length == 4) break;
      add(variant);
    }
    if (result.length < 4) {
      throw StateError('보기가 부족합니다: $answer ${result.length}');
    }
    return result.take(4).toList(growable: false);
  }

  static String _last(String word) {
    final runes = word.runes.toList(growable: false);
    return String.fromCharCode(runes.last);
  }

  static String? _swapParticle(String surface) {
    const replacements = <String, String>{
      '에서': '에',
      '을': '를',
      '를': '을',
      '이': '가',
      '가': '이',
      '은': '는',
      '는': '은',
      '과': '와',
      '와': '과',
      '의': '에',
      '에': '에서',
    };
    const suffixes = ['에서', '을', '를', '이', '가', '은', '는', '과', '와', '의', '에'];
    for (final suffix in suffixes) {
      if (surface.length <= suffix.length || !surface.endsWith(suffix)) {
        continue;
      }
      final stem = surface.substring(0, surface.length - suffix.length);
      final particle = replacements[suffix]!;
      if (stem.isNotEmpty &&
          particle.runes.length == 1 &&
          stem.runes.last == particle.runes.first) {
        return null;
      }
      final next = '$stem$particle';
      if (next != surface) return next;
    }
    return null;
  }

  /// 한 소리만 바꾼 꼴. 비슷한 자모만 쓰고, 읽을 수 없는 받침은 만들지 않는다.
  static List<String> _spellingVariants(String word) {
    final one = _changedOnce(word);
    if (one.length >= 4) return one;
    final variants = [...one];
    for (final base in one) {
      for (final next in _changedOnce(base)) {
        if (next != word && !variants.contains(next)) variants.add(next);
      }
      if (variants.length >= 8) break;
    }
    return variants;
  }

  static List<String> _changedOnce(String word) {
    final variants = <String>[];
    final chars = [for (final rune in word.runes) String.fromCharCode(rune)];
    for (var index = 0; index < chars.length; index++) {
      final parsed = _parse(chars[index]);
      if (parsed == null) continue;
      void add(int initial, int medial, int finalConsonant) {
        if (initial == parsed.initial &&
            medial == parsed.medial &&
            finalConsonant == parsed.finalConsonant) {
          return;
        }
        if (!_readableFinal(finalConsonant)) return;
        final next = [...chars];
        next[index] = _compose(initial, medial, finalConsonant);
        final text = next.join();
        if (text != word && !variants.contains(text)) variants.add(text);
      }

      for (final medial in _medialAlts[parsed.medial] ?? const <int>[]) {
        add(parsed.initial, medial, parsed.finalConsonant);
      }
      for (final initial in _initialAlts[parsed.initial] ?? const <int>[]) {
        add(initial, parsed.medial, parsed.finalConsonant);
      }
      for (final finalConsonant
          in _finalAlts[parsed.finalConsonant] ?? const <int>[]) {
        add(parsed.initial, parsed.medial, finalConsonant);
      }
    }
    return variants;
  }

  static bool _readableFinal(int finalConsonant) {
    const allowed = {0, 1, 4, 8, 16, 17, 19, 20, 21, 24, 26};
    return allowed.contains(finalConsonant);
  }

  static _Hangul? _parse(String char) {
    if (char.runes.length != 1) return null;
    final code = char.runes.first;
    if (code < _base || code > _base + 11171) return null;
    final offset = code - _base;
    return _Hangul(
      offset ~/ (_medialCount * _finalCount),
      (offset ~/ _finalCount) % _medialCount,
      offset % _finalCount,
    );
  }

  static String _compose(int initial, int medial, int finalConsonant) {
    return String.fromCharCode(
      _base + (initial * _medialCount + medial) * _finalCount + finalConsonant,
    );
  }
}

class _Hangul {
  const _Hangul(this.initial, this.medial, this.finalConsonant);

  final int initial;
  final int medial;
  final int finalConsonant;
}

const _base = 0xAC00;
const _medialCount = 21;
const _finalCount = 28;

const _medialAlts = <int, List<int>>{
  0: [4],
  1: [5],
  2: [6],
  3: [1],
  4: [0],
  5: [1],
  6: [2],
  8: [13],
  9: [14],
  10: [15],
  11: [16],
  12: [17],
  13: [8],
  14: [9],
  15: [10],
  16: [11],
  17: [12],
  18: [20],
  19: [20],
  20: [18],
};

const _initialAlts = <int, List<int>>{
  0: [15, 1],
  1: [0],
  2: [6, 5],
  3: [16, 4],
  4: [3],
  5: [2],
  6: [2],
  7: [17, 8],
  8: [7],
  9: [10],
  10: [9],
  11: [18],
  12: [14, 13],
  13: [12],
  14: [12],
  15: [0],
  16: [3],
  17: [7],
  18: [11],
};

const _finalAlts = <int, List<int>>{
  0: [4],
  1: [24, 21],
  4: [0, 8, 16],
  8: [4, 0],
  16: [4, 21],
  17: [26, 21],
  19: [20, 1],
  20: [19],
  21: [4, 1],
  24: [1],
  26: [17],
};
