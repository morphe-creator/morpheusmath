/// 중2 심화 사다리(Lv 2~4) 공용 도구.
///
/// 중1 도구([m1Num] · [m1Choice] · [m1Hap] · [m1Compare] · 분수 Q · 조사)를 그대로 다시 내보내고,
/// 중2에서 자주 쓰는 표기(유한소수, 순환소수 점 표기, 일차식 · 다항식, 위첨자 지수, 확률 분수)를 더한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

export 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';

/// 유한소수 글: (3, 20) → 0.15. 유한소수가 아니면 예외.
String m2Dec(Q q) {
  final (n, d) = q;
  var scale = 1, kk = 0;
  while (scale % d != 0) {
    scale *= 10;
    kk++;
    if (kk > 12) throw StateError('유한소수가 아니에요: $n/$d');
  }
  final v = n * (scale ~/ d);
  if (kk == 0) return v < 0 ? '−${-v}' : '$v';
  final s = v.abs().toString().padLeft(kk + 1, '0');
  final t = '${s.substring(0, s.length - kk)}.${s.substring(s.length - kk)}'.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return v < 0 ? '−$t' : t;
}

/// 분모의 소인수가 2와 5뿐인지(기약분수 기준).
bool m2Finite(int n, int d) {
  var dd = simp(n, d).$2;
  while (dd % 2 == 0) {
    dd ~/= 2;
  }
  while (dd % 5 == 0) {
    dd ~/= 5;
  }
  return dd == 1;
}

/// 2와 5를 뺀 나머지 인수.
int m2Non25(int d) {
  var dd = d.abs();
  while (dd % 2 == 0) {
    dd ~/= 2;
  }
  while (dd % 5 == 0) {
    dd ~/= 5;
  }
  return dd;
}

/// 순환소수 (정수 부분, 순환하지 않는 부분, 순환마디). 유한소수면 null.
(int, String, String)? m2RepParts(int n, int d) {
  if (n < 0 || d <= 0) throw ArgumentError('양의 분수만');
  final whole = n ~/ d;
  var rem = n % d;
  final digits = StringBuffer();
  final seen = <int, int>{};
  var pos = 0;
  while (rem != 0 && !seen.containsKey(rem)) {
    seen[rem] = pos;
    rem *= 10;
    digits.write(rem ~/ d);
    rem %= d;
    pos++;
  }
  if (rem == 0) return null;
  final s = digits.toString();
  final start = seen[rem]!;
  return (whole, s.substring(0, start), s.substring(start));
}

/// 화면 표기 `0.3\dot{45}`.
String m2Dotted(int whole, String head, String block) => '$whole.$head\\dot{$block}';

/// 분수 → 순환소수 점 표기.
String m2RepText(int n, int d) {
  final p = m2RepParts(n, d)!;
  return m2Dotted(p.$1, p.$2, p.$3);
}

/// 순환소수 → 분수(약분).
Q m2RepValue(int whole, String head, String block) {
  final h = head.length, b = block.length;
  final all = int.parse('$whole$head$block'), front = int.parse('$whole$head');
  final den = int.parse('${'9' * b}${'0' * h}');
  return simp(all - front, den);
}

/// 소수점 아래 k번째 숫자(1부터).
int m2DigitAt(String head, String block, int k) => k <= head.length ? int.parse(head[k - 1]) : int.parse(block[(k - head.length - 1) % block.length]);

/// 위첨자 지수 글: 2 → ², x → ˣ, 「x+1」 → ˣ⁺¹.
String m2Sup(String e) {
  const map = {
    '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹',
    '+': '⁺', '−': '⁻', '-': '⁻', 'x': 'ˣ', 'n': 'ⁿ', 'a': 'ᵃ', 'b': 'ᵇ', 'c': 'ᶜ', 'm': 'ᵐ', 'y': 'ʸ',
  };
  return [for (final ch in e.split('')) map[ch] ?? (throw ArgumentError('위첨자 없음: $ch'))].join();
}

/// 거듭제곱 글: 밑 [base], 지수 [e](문자열).
String m2Pow(Object base, String e) => e == '1' ? '$base' : '$base${m2Sup(e)}';

/// 단항식 글: 계수 c, 문자 지수 목록. (−6, {x:2, y:1}) → −6x²y.
String m2Mono(int c, Map<String, int> ex) {
  final vars = [
    for (final e in ex.entries)
      if (e.value != 0) e.value == 1 ? e.key : '${e.key}${m2Sup('${e.value}')}',
  ].join();
  if (vars.isEmpty) return mn(c);
  if (c == 1) return vars;
  if (c == -1) return '−$vars';
  return '${mn(c)}$vars';
}

/// 유리수 값 5지선다(분수면 (기약분수로)). 확률 · 분수 답에 쓴다.
ElemAdvancedItem m2QChoice(Random r, String prompt, Q v, List<Q> wrong, String explanation) =>
    m1QAns(r, prompt, v, wrong, explanation, forceChoice: true);

/// 이항계수.
int m2C(int n, int k) {
  if (k < 0 || k > n) return 0;
  var v = 1;
  for (var i = 0; i < k; i++) {
    v = v * (n - i) ~/ (i + 1);
  }
  return v;
}

/// 「~이면」 · 「~면」.
String m2Myeon(Object v) => '$v${m1Bat(v) ? '이면' : '면'}';

/// 「~이라서」 · 「~라서」.
String m2Raseo(Object v) => '$v${m1Bat(v) ? '이라서' : '라서'}';
