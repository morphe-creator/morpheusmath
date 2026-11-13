/// 천지인 4행 3열 키.
///
/// 모음은 ㅣㆍㅡ를 이어 붙이고, 자음은 같은 키를 바로 다시 누르면 획이 바뀐다.
/// ㄱ→ㅋ→ㄲ, ㄴ→ㄹ, ㄷ→ㅌ→ㄸ, ㅂ→ㅍ→ㅃ, ㅅ→ㅎ→ㅆ, ㅈ→ㅊ→ㅉ.
enum CheonjiinKey { i, dot, eu, g, n, d, b, s, j, ieung, m }

class CheonjiinTap {
  const CheonjiinTap(this.key, {this.cycle = false});

  final CheonjiinKey key;
  final bool cycle;
}

/// 키 입력을 모아 한글 낱말로 되돌린다. 지우기는 마지막 키 하나만 뺀다.
class CheonjiinComposer {
  final List<CheonjiinTap> _taps = [];

  void tap(CheonjiinKey key, {bool cycle = false}) {
    _taps.add(CheonjiinTap(key, cycle: cycle));
  }

  void backspace() {
    if (_taps.isNotEmpty) _taps.removeLast();
  }

  void clear() => _taps.clear();

  String get text => composeCheonjiin(_taps);
}

String composeCheonjiin(List<CheonjiinTap> taps) {
  final engine = _CheonjiinEngine();
  for (final tap in taps) {
    engine.apply(tap);
  }
  return engine.text;
}

class _Draft {
  int? cho;
  String strokes = '';
  int? jong;
  CheonjiinKey? consKey;
  var consIsJong = false;
}

class _CheonjiinEngine {
  final _done = StringBuffer();
  _Draft? _draft;

  String get text {
    final buffer = StringBuffer(_done);
    final draft = _draft;
    if (draft != null) buffer.write(_render(draft));
    return buffer.toString();
  }

  void apply(CheonjiinTap tap) {
    switch (tap.key) {
      case CheonjiinKey.i:
        _applyVowel('i');
      case CheonjiinKey.dot:
        _applyVowel('a');
      case CheonjiinKey.eu:
        _applyVowel('u');
      case CheonjiinKey.g:
      case CheonjiinKey.n:
      case CheonjiinKey.d:
      case CheonjiinKey.b:
      case CheonjiinKey.s:
      case CheonjiinKey.j:
      case CheonjiinKey.ieung:
      case CheonjiinKey.m:
        if (tap.cycle && _tryCycle(tap.key)) return;
        _insertConsonant(tap.key, _base[tap.key]!);
    }
  }

  void _applyVowel(String stroke) {
    final draft = _draft;
    if (draft != null && draft.jong != null) {
      final moving = _detachJong(draft);
      _commit();
      _draft = _Draft()..cho = _choIndex(moving);
      _appendStroke(_draft!, stroke);
      return;
    }
    if (draft == null || draft.cho == null) {
      _draft = _Draft()..cho = _choIndex('ㅇ');
    }
    _appendStroke(_draft!, stroke);
  }

  void _appendStroke(_Draft draft, String stroke) {
    final next = draft.strokes + stroke;
    if (!_isVowelPrefix(next)) return;
    draft.strokes = next;
    draft.consKey = null;
    draft.consIsJong = false;
  }

  bool _tryCycle(CheonjiinKey key) {
    final cycle = _cycles[key];
    final draft = _draft;
    if (cycle == null || draft == null || draft.consKey != key) return false;
    if (draft.consIsJong) {
      final current = _jong[_jongSafe(draft)];
      if (!cycle.contains(current)) return false;
      final next = cycle[(cycle.indexOf(current) + 1) % cycle.length];
      final jong = _jongIndexOrNull(next);
      if (jong == null) {
        draft.jong = null;
        draft.consKey = null;
        draft.consIsJong = false;
        _commit();
        _draft = _Draft()
          ..cho = _choIndex(next)
          ..consKey = key;
        return true;
      }
      draft.jong = jong;
      return true;
    }
    if (draft.strokes.isNotEmpty || draft.cho == null) return false;
    final current = _cho[draft.cho!];
    if (!cycle.contains(current)) return false;
    draft.cho = _choIndex(cycle[(cycle.indexOf(current) + 1) % cycle.length]);
    return true;
  }

  void _insertConsonant(CheonjiinKey key, String letter) {
    final draft = _draft;
    if (draft == null || draft.cho == null) {
      _draft = _Draft()
        ..cho = _choIndex(letter)
        ..consKey = key;
      return;
    }
    final vowelReady = _vowelByStroke.containsKey(draft.strokes);
    if (!vowelReady) {
      draft
        ..strokes = ''
        ..cho = _choIndex(letter)
        ..jong = null
        ..consKey = key
        ..consIsJong = false;
      return;
    }
    if (draft.jong == null) {
      final jong = _jongIndexOrNull(letter);
      if (jong == null) {
        _commit();
        _draft = _Draft()
          ..cho = _choIndex(letter)
          ..consKey = key;
        return;
      }
      draft
        ..jong = jong
        ..consKey = key
        ..consIsJong = true;
      return;
    }
    final combined = _compound['${_jong[_jongSafe(draft)]}$letter'];
    if (combined != null) {
      draft
        ..jong = _jongIndexOrNull(combined)
        ..consKey = key
        ..consIsJong = true;
      return;
    }
    _commit();
    _draft = _Draft()
      ..cho = _choIndex(letter)
      ..consKey = key;
  }

  String _detachJong(_Draft draft) {
    final char = _jong[_jongSafe(draft)];
    final split = _jongSplit[char];
    draft.consKey = null;
    draft.consIsJong = false;
    if (split != null) {
      draft.jong = _jongIndexOrNull(split.$1);
      return split.$2;
    }
    draft.jong = null;
    return char;
  }

  int _jongSafe(_Draft draft) => draft.jong ?? 0;

  void _commit() {
    final draft = _draft;
    if (draft == null) return;
    final text = _render(draft);
    if (text.isNotEmpty) _done.write(text);
    _draft = null;
  }

  String _render(_Draft draft) {
    final vowel = _vowelByStroke[draft.strokes];
    if (draft.cho != null && vowel != null) {
      final jung = _jungIndex[vowel]!;
      final jong = draft.jong ?? 0;
      return String.fromCharCode(0xAC00 + draft.cho! * 588 + jung * 28 + jong);
    }
    final buffer = StringBuffer();
    if (draft.cho != null) buffer.write(_cho[draft.cho!]);
    for (final unit in draft.strokes.split('')) {
      buffer.write(switch (unit) {
        'i' => 'ㅣ',
        'a' => 'ㆍ',
        'u' => 'ㅡ',
        _ => '',
      });
    }
    return buffer.toString();
  }
}

const _base = {
  CheonjiinKey.g: 'ㄱ',
  CheonjiinKey.n: 'ㄴ',
  CheonjiinKey.d: 'ㄷ',
  CheonjiinKey.b: 'ㅂ',
  CheonjiinKey.s: 'ㅅ',
  CheonjiinKey.j: 'ㅈ',
  CheonjiinKey.ieung: 'ㅇ',
  CheonjiinKey.m: 'ㅁ',
};

const _cycles = {
  CheonjiinKey.g: ['ㄱ', 'ㅋ', 'ㄲ'],
  CheonjiinKey.n: ['ㄴ', 'ㄹ'],
  CheonjiinKey.d: ['ㄷ', 'ㅌ', 'ㄸ'],
  CheonjiinKey.b: ['ㅂ', 'ㅍ', 'ㅃ'],
  CheonjiinKey.s: ['ㅅ', 'ㅎ', 'ㅆ'],
  CheonjiinKey.j: ['ㅈ', 'ㅊ', 'ㅉ'],
};

const _cho = [
  'ㄱ',
  'ㄲ',
  'ㄴ',
  'ㄷ',
  'ㄸ',
  'ㄹ',
  'ㅁ',
  'ㅂ',
  'ㅃ',
  'ㅅ',
  'ㅆ',
  'ㅇ',
  'ㅈ',
  'ㅉ',
  'ㅊ',
  'ㅋ',
  'ㅌ',
  'ㅍ',
  'ㅎ',
];

const _jung = [
  'ㅏ',
  'ㅐ',
  'ㅑ',
  'ㅒ',
  'ㅓ',
  'ㅔ',
  'ㅕ',
  'ㅖ',
  'ㅗ',
  'ㅘ',
  'ㅙ',
  'ㅚ',
  'ㅛ',
  'ㅜ',
  'ㅝ',
  'ㅞ',
  'ㅟ',
  'ㅠ',
  'ㅡ',
  'ㅢ',
  'ㅣ',
];

const _jong = [
  '',
  'ㄱ',
  'ㄲ',
  'ㄳ',
  'ㄴ',
  'ㄵ',
  'ㄶ',
  'ㄷ',
  'ㄹ',
  'ㄺ',
  'ㄻ',
  'ㄼ',
  'ㄽ',
  'ㄾ',
  'ㄿ',
  'ㅀ',
  'ㅁ',
  'ㅂ',
  'ㅄ',
  'ㅅ',
  'ㅆ',
  'ㅇ',
  'ㅈ',
  'ㅊ',
  'ㅋ',
  'ㅌ',
  'ㅍ',
  'ㅎ',
];

const _vowelByStroke = {
  'i': 'ㅣ',
  'u': 'ㅡ',
  'ia': 'ㅏ',
  'ai': 'ㅓ',
  'au': 'ㅗ',
  'ua': 'ㅜ',
  'iaa': 'ㅑ',
  'aai': 'ㅕ',
  'aau': 'ㅛ',
  'uaa': 'ㅠ',
  'iai': 'ㅐ',
  'aii': 'ㅔ',
  'iaai': 'ㅒ',
  'aaii': 'ㅖ',
  'ui': 'ㅢ',
  'aui': 'ㅚ',
  'uai': 'ㅟ',
  'auia': 'ㅘ',
  'auiai': 'ㅙ',
  'uaai': 'ㅝ',
  'uaaii': 'ㅞ',
};

const _compound = {
  'ㄱㅅ': 'ㄳ',
  'ㄴㅈ': 'ㄵ',
  'ㄴㅎ': 'ㄶ',
  'ㄹㄱ': 'ㄺ',
  'ㄹㅁ': 'ㄻ',
  'ㄹㅂ': 'ㄼ',
  'ㄹㅅ': 'ㄽ',
  'ㄹㅌ': 'ㄾ',
  'ㄹㅍ': 'ㄿ',
  'ㄹㅎ': 'ㅀ',
  'ㅂㅅ': 'ㅄ',
};

const _jongSplit = {
  'ㄳ': ('ㄱ', 'ㅅ'),
  'ㄵ': ('ㄴ', 'ㅈ'),
  'ㄶ': ('ㄴ', 'ㅎ'),
  'ㄺ': ('ㄹ', 'ㄱ'),
  'ㄻ': ('ㄹ', 'ㅁ'),
  'ㄼ': ('ㄹ', 'ㅂ'),
  'ㄽ': ('ㄹ', 'ㅅ'),
  'ㄾ': ('ㄹ', 'ㅌ'),
  'ㄿ': ('ㄹ', 'ㅍ'),
  'ㅀ': ('ㄹ', 'ㅎ'),
  'ㅄ': ('ㅂ', 'ㅅ'),
};

final _jungIndex = {for (var i = 0; i < _jung.length; i++) _jung[i]: i};

int _choIndex(String letter) => _cho.indexOf(letter);

int? _jongIndexOrNull(String letter) {
  final index = _jong.indexOf(letter);
  if (index <= 0) return null;
  return index;
}

bool _isVowelPrefix(String strokes) {
  if (strokes.isEmpty) return true;
  for (final key in _vowelByStroke.keys) {
    if (key.startsWith(strokes)) return true;
  }
  return false;
}
