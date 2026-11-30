import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// 수학 대결 오답: 정답과 같은 꼴(정수·분수·소수·근호·식)로 만든다.
///
/// 부호 실수, 분자·분모 뒤바꿈, ±1 계산 실수 순서로 고르고,
/// 모자라면 같은 꼴의 다른 문항 답, 마지막으로 식 속 숫자 하나를 바꾼 꼴을 쓴다.
/// 깔끔하지 않은 값(약분 안 된 분수, 1x, √4, x^1 등)은 버린다.
///
/// [allowNegative]가 false이면 생성 단계에서도 음수를 만들지 않는다.
/// 초등 기초처럼 음수를 배우기 전 단원에서, 빼기 기호만으로 정답이
/// 드러나지 않게 하기 위함이다.
class DuelMathDistractors {
  DuelMathDistractors._();

  static final _intRe = RegExp(r'^-?\d+$');
  static final _fracRe = RegExp(r'^(-?)(\d+)/(\d+)$');
  static final _decRe = RegExp(r'^(-?)(\d+)\.(\d+)$');
  static final _radRe = RegExp(r'^(-?)(\d*)√(\d+)$');
  static final _digits = RegExp(r'\d+');
  static final _hangul = RegExp('[가-힣]');

  /// ASCII/유니코드 빼기 기호를 앞세운 음수 꼴인지.
  static bool looksNegative(String raw) {
    final t = _plainMinus(raw.trim());
    return t.startsWith('-');
  }

  /// 정수·분수·소수로 읽히면 그 값, 아니면 null.
  static double? tryParseNumber(String raw) {
    final t = _plainMinus(raw.trim());
    if (_intRe.hasMatch(t)) return int.parse(t).toDouble();
    final frac = _fracRe.firstMatch(t);
    if (frac != null) {
      final den = int.parse(frac.group(3)!);
      if (den == 0) return null;
      final v = int.parse(frac.group(2)!) / den;
      return frac.group(1) == '-' ? -v : v;
    }
    if (_decRe.hasMatch(t)) return double.tryParse(t);
    return null;
  }

  /// [correct]와 같은 꼴의 오답 [count]개. 만들 수 없으면 null.
  static List<String>? pick(
    String correct, {
    required Random rng,
    Iterable<String> pool = const [],
    Iterable<String> exclude = const [],
    bool allowNegative = true,
    int count = 3,
  }) {
    final usesUnicodeMinus = correct.contains('\u2212');
    final c = _plainMinus(correct.trim());
    if (c.isEmpty) return null;
    final excluded = {for (final e in exclude) _plainMinus(e.trim())};
    final out = <String>[];

    void offer(String raw) {
      if (out.length >= count) return;
      final t = _plainMinus(raw.trim());
      if (t.isEmpty || t == c || out.contains(t) || excluded.contains(t)) {
        return;
      }
      if (!isClean(t)) return;
      if (!allowNegative && looksNegative(t)) return;
      if (_sameValue(c, t)) return;
      out.add(t);
    }

    for (final cand in _formCandidates(c, rng, allowNegative)) {
      offer(cand);
    }
    if (out.length < count) {
      final shape = shapeOf(c);
      final same = <String>[
        for (final p in pool)
          if (shapeOf(_plainMinus(p.trim())) == shape) p,
      ]..shuffle(rng);
      for (final p in same) {
        offer(p);
      }
    }
    if (out.length < count) {
      for (final g in _genericCandidates(c, rng, allowNegative)) {
        offer(g);
      }
    }
    if (out.length < count) {
      for (final f in _fallbackCandidates(c, allowNegative)) {
        offer(f);
      }
    }
    if (out.length < count) return null;
    return [
      for (final o in out) usesUnicodeMinus ? o.replaceAll('-', '\u2212') : o,
    ];
  }

  /// 같은 꼴 판정용 서명: 숫자→9, 앞 부호 무시, 한글 낱말→가.
  static String shapeOf(String s) {
    var t = s.trim();
    if (t.startsWith('-')) t = t.substring(1);
    t = t.replaceAll(_digits, '9');
    if (_hangul.hasMatch(t)) {
      t = 'K:${t.replaceAll(RegExp('[가-힣]+'), '가')}';
    }
    return t;
  }

  /// 보기로 써도 되는 깔끔한 꼴인지.
  static bool isClean(String t) {
    if (t.contains('(오답)')) return false;
    if (RegExp(r'--|\+-|-\+|\+\+').hasMatch(t)) return false;
    if (RegExp(r'(^|[^\d.])0\d').hasMatch(t)) return false; // 앞자리 0
    if (RegExp(r'(^|[^\d./^])1(?=[a-zA-Zπ√(])').hasMatch(t)) return false; // 1x
    if (RegExp(r'(^|[^\d.])0(?=[a-zA-Zπ√(])').hasMatch(t)) return false; // 0x
    if (RegExp(r'\^[01](?!\d)').hasMatch(t)) return false; // x^1, x^0
    if (RegExp(r'/[01](?!\d)').hasMatch(t)) return false; // /1, /0
    if (RegExp(r'(^|[^\d.])-0(?![\d.])').hasMatch(t)) return false; // -0
    for (final m in RegExp(r'(\d+)/(\d+)').allMatches(t)) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (b == 0 || gcd(a, b) > 1) return false; // 약분 안 된 분수
    }
    for (final m in RegExp(r'√(\d+)').allMatches(t)) {
      final r = int.parse(m.group(1)!);
      if (r < 2 || _isPerfectSquare(r)) return false;
    }
    return true;
  }

  static List<String> _formCandidates(String c, Random rng, bool allowNeg) {
    if (_intRe.hasMatch(c)) {
      return [for (final v in _integerNear(int.parse(c), rng, allowNeg)) '$v'];
    }
    final frac = _fracRe.firstMatch(c);
    if (frac != null) {
      final neg = frac.group(1) == '-';
      final a = int.parse(frac.group(2)!);
      final b = int.parse(frac.group(3)!);
      final fracs = <String?>[
        _frac(neg, b, a), // 뒤바꿈
        if (allowNeg) _frac(!neg, a, b), // 부호
        _frac(neg, a + 1, b),
        _frac(neg, a - 1, b),
        _frac(neg, a, b + 1),
        _frac(neg, a, b - 1),
        _frac(neg, a + b, b),
      ];
      final first = fracs.first;
      final rest = fracs.skip(1).toList()..shuffle(rng);
      final ordered = [first, ...rest].whereType<String>().toList();
      // 분수 꼴을 먼저, 정수가 된 것은 뒤로.
      return [
        ...ordered.where((s) => s.contains('/')),
        ...ordered.where((s) => !s.contains('/')),
      ];
    }
    final dec = _decRe.firstMatch(c);
    if (dec != null) {
      final places = dec.group(3)!.length;
      final value = double.parse(c);
      final unit = 1 / pow(10, places);
      String f(double v) => v.toStringAsFixed(places);
      bool ok(double v) => allowNeg || v >= 0;
      final near = <String>[
        if (ok(value + unit)) f(value + unit),
        if (ok(value - unit)) f(value - unit),
        if (ok(value + unit * 10)) f(value + unit * 10),
        if (ok(value - unit * 10)) f(value - unit * 10),
        if (ok(value * 10)) f(value * 10),
      ]..shuffle(rng);
      return [if (allowNeg && value != 0) f(-value), ...near];
    }
    final rad = _radRe.firstMatch(c);
    if (rad != null) {
      final neg = rad.group(1) == '-';
      final coef = rad.group(2)!.isEmpty ? 1 : int.parse(rad.group(2)!);
      final r = int.parse(rad.group(3)!);
      String f(bool negative, int k, int radicand) =>
          '${negative ? '-' : ''}${k == 1 ? '' : '$k'}√$radicand';
      final list = <String>[
        f(neg, coef + 1, r),
        if (coef > 1) f(neg, coef - 1, r),
        if (coef > 1 && r != coef) f(neg, r, coef),
        f(neg, coef, r + 1),
        if (r > 2) f(neg, coef, r - 1),
      ]..shuffle(rng);
      return [if (allowNeg) f(!neg, coef, r), ...list];
    }
    return const [];
  }

  /// ±1, ±2, ±10, 두 배, 자릿수 바꾸기 등. [allowNeg]가 false이면 0 미만은 넣지 않는다.
  static List<int> _integerNear(int n, Random rng, bool allowNeg) {
    bool ok(int v) => v != n && (allowNeg || v >= 0);
    final vals = <int>{};
    void add(int v) {
      if (ok(v)) vals.add(v);
    }

    add(n + 1);
    add(n - 1);
    add(n + 2);
    add(n - 2);
    add(n + 10);
    add(n - 10);
    if (n != 0) add(n * 2);
    if (n.abs() >= 2 && n % 2 == 0) add(n ~/ 2);
    add(n + 3);
    add(n + 4);
    if (n != 0) add(0);
    final swapped = _digitSwap(n);
    if (swapped != null) add(swapped);
    if (allowNeg && n != 0) add(-n);
    final list = vals.toList()..shuffle(rng);
    if (allowNeg && n != 0 && ok(-n)) {
      list.remove(-n);
      list.insert(0, -n);
    }
    return list;
  }

  /// 자릿수 뒤바꾸기. 앞자리가 0이 되면 버린다.
  static int? _digitSwap(int n) {
    final sign = n < 0 ? -1 : 1;
    final s = n.abs().toString();
    if (s.length < 2) return null;
    final chars = s.split('');
    final last = chars[chars.length - 1];
    chars[chars.length - 1] = chars[chars.length - 2];
    chars[chars.length - 2] = last;
    if (chars.first == '0') return null;
    final swapped = int.parse(chars.join());
    if (swapped == n.abs()) return null;
    return sign * swapped;
  }

  /// 같은 꼴을 더 채워, [allowNegative]가 false이면 음수를 만들지 않는다.
  static List<String> _fallbackCandidates(String c, bool allowNeg) {
    final out = <String>[];
    if (_intRe.hasMatch(c)) {
      final n = int.parse(c);
      for (var k = 1; k <= 40; k++) {
        out.add('${n + k}');
        if (allowNeg || n - k >= 0) out.add('${n - k}');
      }
      return out;
    }
    final dec = _decRe.firstMatch(c);
    if (dec != null) {
      final places = dec.group(3)!.length;
      final value = double.parse(c);
      final unit = 1 / pow(10, places);
      String f(double v) => v.toStringAsFixed(places);
      for (var k = 1; k <= 20; k++) {
        final up = value + unit * k;
        final down = value - unit * k;
        out.add(f(up));
        if (allowNeg || down >= 0) out.add(f(down));
      }
    }
    return out;
  }

  /// 식 속 숫자 하나를 ±1·+2 하거나 +/− 하나를 뒤바꾼 꼴.
  static List<String> _genericCandidates(String c, Random rng, bool allowNeg) {
    final out = <String>[];
    final matches = _digits.allMatches(c).toList()..shuffle(rng);
    for (final m in matches) {
      final n = int.parse(m.group(0)!);
      for (final delta in const [1, -1, 2]) {
        final v = n + delta;
        if (v < 0) continue;
        out.add(c.replaceRange(m.start, m.end, '$v'));
      }
    }
    if (!c.contains('±')) {
      final plus = c.indexOf('+');
      if (plus > 0) out.add(c.replaceRange(plus, plus + 1, '-'));
      final minus = c.indexOf('-', 1);
      if (minus > 0) out.add(c.replaceRange(minus, minus + 1, '+'));
    }
    if (!allowNeg) {
      return [
        for (final s in out)
          if (!looksNegative(s)) s,
      ];
    }
    return out;
  }

  static String? _frac(bool negative, int num, int den) {
    if (den <= 0 || num <= 0) return null;
    final g = gcd(num, den);
    final n = num ~/ g;
    final d = den ~/ g;
    final sign = negative ? '-' : '';
    return d == 1 ? '$sign$n' : '$sign$n/$d';
  }

  static bool _sameValue(String a, String b) {
    try {
      return numericAnswersEqual(a, b);
    } catch (_) {
      return false;
    }
  }

  static bool _isPerfectSquare(int n) {
    final r = sqrt(n).round();
    return r * r == n;
  }

  static String _plainMinus(String s) => s.replaceAll('\u2212', '-');
}
