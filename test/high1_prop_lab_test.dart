// 고1 2학기 「명제」 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리
// - 개념 이해 단계에 O/X와 5지선다가 섞여 있는지
// - 심화 Lv 2~4에 합답형 · 풀이 비교가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - ^ / 조사 / 음수 기호 모양, 정답은 테스트가 따로 다시 계산
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_prop_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_prop.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

int _n(String s) => int.parse(s.replaceAll('−', '-'));

final _num = r'(−?\d+)';

int _gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a;
}

int _lcm(int a, int b) => a ~/ _gcd(a, b) * b;

int _isqrt(int n) {
  var k = 0;
  while ((k + 1) * (k + 1) <= n) {
    k++;
  }
  return k;
}

bool _perfect(int n) {
  if (n < 0) return false;
  final k = _isqrt(n);
  return k * k == n;
}

/// 숫자 끝소리 받침(0·1·3·6·7·8, 10의 배수는 「십」).
bool _digitBatchim(String digits) {
  final d = int.parse(digits[digits.length - 1]);
  if (d == 0) return true;
  return const {1, 3, 6, 7, 8}.contains(d);
}

/// `{…/…}`(한 겹 중첩 허용)를 뺀 뒤 /가 남아 있으면 안 된다.
String _stripFrac(String t) => t.replaceAll(RegExp(r'\{[^{}]*\{[^{}]*\}[^{}]*\}|\{[^{}]*\}'), '');

/// 이차식 x² ± …x ± … 를 표준형 x² − s x + p의 (s, p)로 읽는다.
(int, int) _quadSp(String raw) {
  final t = raw.trim().replaceAll('−', '-').replaceAll(' ', '');
  expect(t.startsWith('x²') || t.startsWith('x^2'), isTrue, reason: raw);
  var rest = t.substring(t.startsWith('x²') ? 2 : 3);
  var b = 0, c = 0; // x² + b x + c
  if (rest.startsWith('+') || rest.startsWith('-')) {
    final m = RegExp(r'^([+-])(\d*)x(.*)$').firstMatch(rest);
    if (m != null) {
      final coef = m.group(2)!.isEmpty ? 1 : int.parse(m.group(2)!);
      b = (m.group(1) == '-' ? -1 : 1) * coef;
      rest = m.group(3)!;
    }
  }
  if (rest.isNotEmpty) {
    final m = RegExp(r'^([+-])(\d+)$').firstMatch(rest);
    expect(m, isNotNull, reason: '이차식을 읽을 수 없음: $raw');
    c = (m!.group(1) == '-' ? -1 : 1) * int.parse(m.group(2)!);
  }
  return (-b, c); // x² − s x + p
}

(int, int) _rootsOf(int s, int p) {
  final d = s * s - 4 * p;
  expect(d >= 0 && _perfect(d), isTrue, reason: '근이 정수가 아님: s=$s p=$p');
  final r = _isqrt(d);
  expect((s + r).isEven, isTrue, reason: '근이 정수가 아님: s=$s p=$p');
  var r1 = (s - r) ~/ 2, r2 = (s + r) ~/ 2;
  if (r1 > r2) {
    final tmp = r1;
    r1 = r2;
    r2 = tmp;
  }
  return (r1, r2);
}

int _axCoef(String t) {
  t = t.trim();
  if (RegExp(r'^[A-Za-z]$').hasMatch(t)) return 1;
  final m = RegExp(r'^(−?\d+)[A-Za-z]$').firstMatch(t);
  expect(m, isNotNull, reason: '계수를 읽을 수 없음: $t');
  return _n(m!.group(1)!);
}

/// 문항 하나를 테스트가 따로 다시 계산해 본다. 계산할 수 있는 꼴이면 그 꼴 이름, 아니면 null.
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  final a = p.answer;
  int ans() => int.parse(a);
  RegExpMatch? m(String re) => RegExp(re).firstMatch(s);
  late RegExpMatch x;

  bool hit(String re) {
    final v = m(re);
    if (v == null) return false;
    x = v;
    return true;
  }

  int g(int i) => _n(x.group(i)!);

  // n(P): 또는
  if (hit('전체집합 U = \\{1, 2, 3, …, $_num\\}에 대하여 조건 「x는 $_num의 배수 또는 $_num의 배수」의 진리집합을 P라 할 때, n\\(P\\)의 값은\\?')) {
    final n = g(1), a_ = g(2), b = g(3);
    expect(ans(), n ~/ a_ + n ~/ b - n ~/ _lcm(a_, b), reason: s);
    return 'n(P)또는';
  }
  // n(P): 이차부등식 ∩ U
  if (hit('전체집합 U = \\{1, 2, 3, …, $_num\\}에 대하여 조건 「(.+?) ≤ 0」의 진리집합을 P라 할 때, n\\(P\\)의 값은\\?')) {
    final n = g(1);
    final sp = _quadSp(x.group(2)!);
    final rs = _rootsOf(sp.$1, sp.$2);
    final lo = max(1, rs.$1), hi = min(n, rs.$2);
    expect(ans(), lo > hi ? 0 : hi - lo + 1, reason: s);
    return 'n(P)이차';
  }
  // n(Pᶜ) 약수
  if (hit('전체집합 U = \\{1, 2, 3, …, $_num\\}에 대하여 조건 p: x는 $_num의 약수일 때, 조건 ~p의 진리집합의 원소의 개수는\\?')) {
    final n = g(1), k = g(2);
    final cnt = [for (var i = 1; i <= n; i++) if (k % i == 0) i].length;
    expect(ans(), n - cnt, reason: s);
    return 'n(Pc)';
  }
  // p 그리고 q
  if (hit('전체집합 U = \\{1, 2, 3, …, $_num\\}에 대하여 두 조건 p: x는 $_num의 배수, q: x > $_num일 때, 조건 「p 그리고 q」의 진리집합의 원소의 개수는\\?')) {
    expect(ans(), g(1) ~/ g(2) - g(3) ~/ g(2), reason: s);
    return 'n(P∩Q)';
  }
  // ~p 그리고 ~q
  if (hit('전체집합 U = \\{1, 2, 3, …, $_num\\}에 대하여 두 조건 p: x는 $_num의 배수, q: x > $_num일 때, 조건 「~p 그리고 ~q」의 진리집합의 원소의 개수는\\?')) {
    final n = g(1), a_ = g(2), k = g(3);
    expect(ans(), [for (var i = 1; i <= n; i++) if (i % a_ != 0 && i <= k) i].length, reason: s);
    return 'n(Pc∩Qc)';
  }
  // 반례 개수 (U, 배수)
  if (hit('(?:전체집합 )?U = \\{1, 2, 3, …, $_num\\}(?:에 대하여|에서) 명제 「x가 $_num의 배수이면 x는 $_num의 배수이다.」의 (역의 )?반례의 개수는\\?')) {
    final n = g(1), a_ = g(2), b = g(3);
    final l = _lcm(a_, b);
    final want = x.group(4) != null ? n ~/ b - n ~/ l : n ~/ a_ - n ~/ l;
    expect(ans(), want, reason: s);
    return '반례개수U';
  }
  // 약수 반례 개수
  if (hit('명제 「자연수 x가 $_num의 약수이면 x는 $_num의 약수이다.」의 반례의 개수는\\?')) {
    final a_ = g(1), b = g(2);
    final da = {for (var i = 1; i <= a_; i++) if (a_ % i == 0) i};
    final db = {for (var i = 1; i <= b; i++) if (b % i == 0) i};
    expect(ans(), da.difference(db).length, reason: s);
    return '반례개수약수';
  }
  // P 약수, Q 배수 반례
  if (hit('전체집합 U = \\{1, 2, 3, …, $_num\\}에 대하여 두 조건 p: x는 $_num의 약수, q: x는 $_num의 배수일 때, 명제 p → q의 반례의 개수는\\?')) {
    final n = g(1), a_ = g(2), b = g(3);
    expect(ans(), [for (var i = 1; i <= n; i++) if (a_ % i == 0 && i % b != 0) i].length, reason: s);
    return '반례개수약수배수';
  }
  // 구간 → x ≤ k 최솟값 / x > k 최댓값
  if (hit('명제 「$_num ≤ x ≤ $_num이면 x ≤ k이다.」가 참이 되도록 하는 실수 k의 최솟값은\\?')) {
    expect(ans(), g(2), reason: s);
    return 'k최솟값≤';
  }
  if (hit('명제 「$_num ≤ x ≤ $_num이면 x > k이다.」가 참이 되도록 하는 정수 k의 최댓값은\\?')) {
    expect(ans(), g(1) - 1, reason: s);
    return 'k최댓값>';
  }
  // |x−k|≤e 가 [a,b]를 덮음
  if (hit('두 조건 p: $_num ≤ x ≤ $_num, q: \\|x − k\\| ≤ $_num에 대하여 명제 p → q가 참이 되도록 하는 정수 k의 개수는\\?')) {
    final a_ = g(1), b = g(2), e = g(3);
    expect(ans(), 2 * e - (b - a_) + 1, reason: s);
    return 'k개수구간⊂절댓';
  }
  // 모든 x, x² + 2kx + m² ≥ 0
  if (hit('명제 「모든 실수 x에 대하여 x² \\+ 2kx \\+ $_num ≥ 0이다.」가 참이 되도록 하는 정수 k의 개수는\\?')) {
    final m = _isqrt(g(1));
    expect(m * m, g(1), reason: s);
    expect(ans(), 2 * m + 1, reason: s);
    return 'k개수완전제곱';
  }
  // 같은 꼴, 개수가 주어지고 m의 최솟값
  if (hit('명제 「모든 실수 x에 대하여 x² \\+ 2kx \\+ m ≥ 0이다.」가 참이 되도록 하는 정수 k의 개수가 $_num일 때, 자연수 m의 최솟값은\\?')) {
    final cnt = g(1);
    expect(cnt.isOdd, isTrue, reason: s);
    final t = (cnt - 1) ~/ 2;
    expect(ans(), t * t, reason: s);
    return 'm최솟값개수';
  }
  // 이차 ≠ 0이면 x ≠ k, 근의 합
  if (hit('명제 「(.+?) ≠ 0이면 x ≠ k이다.」가 참이 되도록 하는 모든 실수 k의 값의 합은\\?')) {
    final expr = x.group(1)!;
    final qs = RegExp(r'x²(?: [−+] [^\s]+){0,2}').firstMatch(expr);
    if (qs != null && !expr.contains(')(')) {
      final sp = _quadSp(expr);
      expect(ans(), sp.$1, reason: s); // 근의 합 = s
      return 'k합이차';
    }
    final parts = RegExp('x\\s*(−|\\+|-)\\s*(\\d+)').allMatches(expr).toList();
    expect(parts, isNotEmpty, reason: s);
    var sum = 0;
    for (final p0 in parts) {
      final v = int.parse(p0.group(2)!);
      sum += p0.group(1) == '+' ? -v : v;
    }
    expect(ans(), sum, reason: s);
    return 'k합인수';
  }
  // 실수 x+y ≤ k
  if (hit('실수 x, y에 대하여 명제 「x \\+ y ≤ k이면 x ≤ $_num 또는 y ≤ $_num이다.」가 참이 되도록 하는 실수 k의 최댓값은\\?')) {
    expect(ans(), g(1) + g(2), reason: s);
    return 'k최댓값실수합';
  }
  // 자연수 m+n ≤ k
  if (hit('자연수 m, n에 대하여 명제 「m \\+ n ≤ k이면 m ≤ $_num 또는 n ≤ $_num이다.」가 참이 되도록 하는 자연수 k의 최댓값은\\?')) {
    expect(ans(), g(1) + g(2) + 1, reason: s);
    return 'k최댓자연수합';
  }
  // xy < k
  if (hit('양수 x, y에 대하여 명제 「xy < k이면 x < $_num 또는 y < $_num이다.」가 참이 되도록 하는 실수 k의 최댓값은\\?')) {
    expect(ans(), g(1) * g(2), reason: s);
    return 'k최댓값곱';
  }
  // p: [a,b], q: x > k / ≥ k, 충분, 정수 k 최댓값
  if (hit('두 조건 p: $_num ≤ x ≤ $_num, q: x (?:(>)|(≥)) k에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 k의 최댓값은\\?')) {
    final a_ = g(1);
    expect(ans(), x.group(3) != null ? a_ - 1 : a_, reason: s);
    return 'k최댓값충분';
  }
  // |x−c|≤d, q: x ≤ k, 필요, 실수 k 최솟값
  if (hit('두 조건 p: \\|x [−+] $_num\\| ≤ $_num, q: x ≤ k에 대하여 q가 p이기 위한 필요조건이 되도록 하는 실수 k의 최솟값은\\?')) {
    // |x − c| or |x + c| = |x − (−c)| ; |x| separately not in this regex
    final c = s.contains('|x +') ? -g(1) : g(1);
    expect(ans(), c + g(2), reason: s);
    return 'k최솟값필요';
  }
  if (hit('두 조건 p: \\|x\\| ≤ $_num, q: x ≤ k에 대하여 q가 p이기 위한 필요조건이 되도록 하는 실수 k의 최솟값은\\?')) {
    expect(ans(), g(1), reason: s);
    return 'k최솟값필요0';
  }
  // 이차 ≤0 ⊂ |x−k|≤e  (p 충분 for q) 또는 그 반대, 또는 q 필요(= p⇒q)
  if (hit('두 조건 p: (.+?) ≤ 0, q: \\|x − k\\| ≤ $_num에 대하여 (p가 q이기 위한 충분조건|q가 p이기 위한 필요조건|q가 p이기 위한 충분조건|~p가 ~q이기 위한 충분조건)이 되도록 하는 정수 k의 개수는\\?')) {
    final sp = _quadSp(x.group(1)!);
    final rs = _rootsOf(sp.$1, sp.$2);
    final e = g(2);
    final kind = x.group(3)!;
    final want = (kind.contains('q가 p이기 위한 충분조건') || kind.contains('~p가 ~q'))
        ? rs.$2 - rs.$1 - 2 * e + 1
        : 2 * e - (rs.$2 - rs.$1) + 1;
    expect(ans(), want, reason: s);
    return 'k개수이차절댓';
  }
  // |x−k|≤e ⊂ [a,b]
  if (hit('두 조건 p: \\|x − k\\| ≤ $_num, q: $_num ≤ x ≤ $_num에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 k의 개수는\\?')) {
    expect(ans(), g(3) - g(2) - 2 * g(1) + 1, reason: s);
    return 'k개수절댓⊂구간';
  }
  // 이차 = 0, 필요충분 k (다른 근)
  if (hit('두 조건 p: (.+?) = 0, q: x = $_num 또는 x = k에 대하여 p가 q이기 위한 필요충분조건이 되도록 하는 상수 k의 값은\\? \\(단, k ≠ $_num\\)')) {
    final sp = _quadSp(x.group(1)!);
    final shown = g(2);
    expect(ans(), sp.$1 - shown, reason: s);
    expect(ans() != shown, isTrue, reason: s);
    return '필요충분k';
  }
  // AM-GM: ax + {b/x}
  if (hit('x > 0일 때, (.+?) \\+ \\{$_num/x\\}의 최솟값은\\?')) {
    final a_ = _axCoef(x.group(1)!), b = g(2);
    expect(ans() * ans(), 4 * a_ * b, reason: s);
    expect(ans() > 0, isTrue, reason: s);
    return 'AMGM최솟';
  }
  if (hit('x > 0일 때, (.+?) \\+ \\{$_num/x\\}의 값이 최소가 되도록 하는 x의 값은\\?')) {
    final a_ = _axCoef(x.group(1)!), b = g(2);
    expect(a_ * ans() * ans(), b, reason: s);
    return 'AMGM등호x';
  }
  if (hit('x > 0, y > 0이고 xy = $_num일 때, x \\+ y의 최솟값은\\?') ||
      hit('x > 0, y > 0, xy = $_num일 때, x \\+ y의 최솟값은\\?')) {
    expect(ans() * ans(), 4 * g(1), reason: s);
    return '곱일정합최솟';
  }
  if (hit('x > 0, y > 0이고 x \\+ y = $_num일 때, xy의 최댓값은\\?')) {
    expect(4 * ans(), g(1) * g(1), reason: s);
    return '합일정곱최댓';
  }
  // 이동: x + {m²/(x−c)}
  if (hit('x > $_num일 때, x \\+ \\{$_num/x − $_num\\}의 최솟값은\\?')) {
    final c = g(1), mm = g(2), c2 = g(3);
    expect(c, c2, reason: s);
    expect(_perfect(mm), isTrue, reason: s);
    expect(ans(), c + 2 * _isqrt(mm), reason: s);
    return '이동최솟';
  }
  if (hit('x > $_num일 때, x \\+ \\{$_num/x − $_num\\}의 값이 최소가 되도록 하는 x의 값은\\?')) {
    final c = g(1), mm = g(2), c2 = g(3);
    expect(c, c2, reason: s);
    expect(ans(), c + _isqrt(mm), reason: s);
    return '이동등호x';
  }
  // 함정 곱
  if (hit('x > 0일 때, \\(x \\+ \\{$_num/x\\}\\)\\(x \\+ \\{$_num/x\\}\\)의 최솟값은\\?')) {
    final a_ = g(1), b = g(2);
    expect(_perfect(a_) && _perfect(b), isTrue, reason: s);
    final sa = _isqrt(a_), sb = _isqrt(b);
    expect(ans(), (sa + sb) * (sa + sb), reason: s);
    return '함정곱최솟';
  }
  // (a+b)(1/a + k²/b)
  if (hit('양수 a, b에 대하여 \\(a \\+ b\\)\\(\\{1/a\\} \\+ \\{$_num/b\\}\\)의 최솟값은\\?')) {
    final kk = g(1);
    expect(_perfect(kk), isTrue, reason: s);
    final k = _isqrt(kk);
    expect(ans(), (1 + k) * (1 + k), reason: s);
    return 'AMGM전개';
  }
  // 코시 최댓값
  if (hit(r'실수 x, y에 대하여 x² \+ y² = $_num일 때, ${_num}x \+ ${_num}y의 최댓값은\?')) {
    final r2 = g(1), p_ = g(2), q_ = g(3);
    expect(ans() * ans(), r2 * (p_ * p_ + q_ * q_), reason: s);
    return '코시최댓';
  }
  // 코시 M−m
  if (hit('실수 x, y에 대하여 x² \\+ y² = $_num일 때, ${_num}x \\+ ${_num}y의 최댓값을 M, 최솟값을 m이라 하자. M − m의 값은\\?')) {
    final r2 = g(1), p_ = g(2), q_ = g(3);
    expect(ans() * ans(), 4 * r2 * (p_ * p_ + q_ * q_), reason: s);
    return '코시Mm';
  }
  // 코시 최솟값 x²+y²
  if (hit(r'실수 x, y에 대하여 ($_num)?x \\+ ($_num)?y = $_num일 때, x² \\+ y²의 최솟값은\\?')) {
    final p_ = _axCoef(x.group(1)!), q_ = _axCoef(x.group(2)!), k = g(3);
    expect(ans() * (p_ * p_ + q_ * q_), k * k, reason: s);
    return '코시최솟제곱합';
  }
  // {a/x}+{b/y}=1
  if (hit('양수 x, y에 대하여 \\{$_num/x\\} \\+ \\{$_num/y\\} = 1일 때, x \\+ y의 최솟값은\\?')) {
    final a_ = g(1), b = g(2);
    expect(_perfect(a_ * b), isTrue, reason: s);
    expect(ans(), a_ + b + 2 * _isqrt(a_ * b), reason: s);
    return '역수합최솟';
  }
  // □ : x + {□/x} 최솟값
  if (hit('x > 0일 때, x \\+ \\{□/x\\}의 최솟값이 $_num이다. □ 안에 알맞은 자연수는\\?')) {
    final m = g(1);
    expect(m.isEven, isTrue, reason: s);
    expect(ans(), (m ~/ 2) * (m ~/ 2), reason: s);
    return '□AMGM';
  }
  // x=□이면 이차=0, 큰 근
  if (hit('명제 「x = □이면 (.+?) = 0이다.」가 참이 되도록 하는 □ 안의 수 중 큰 값은\\?')) {
    final rs = _rootsOf(_quadSp(x.group(1)!).$1, _quadSp(x.group(1)!).$2);
    expect(ans(), max(rs.$1, rs.$2), reason: s);
    return '□근';
  }
  // □ ≤ b
  if (hit('두 조건 p: x ≤ □, q: x ≤ $_num에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 □의 최댓값은\\?')) {
    expect(ans(), g(1), reason: s);
    return '□충분';
  }
  // ax + {b/x} 최솟값 → b
  if (hit('x > 0일 때, (.+?) \\+ \\{b/x\\}의 최솟값이 $_num이다. 양수 b의 값은\\?')) {
    final a_ = _axCoef(x.group(1)!), mn = g(2);
    expect(4 * a_ * ans(), mn * mn, reason: s);
    return '역b';
  }
  // x+y=□, xy 최댓값
  if (hit('x > 0, y > 0이고 x \\+ y = □일 때, xy의 최댓값이 $_num이다. □ 안에 알맞은 수는\\?')) {
    expect(_perfect(g(1)), isTrue, reason: s);
    expect(ans(), 2 * _isqrt(g(1)), reason: s);
    return '역합';
  }
  // x>0이면 x+{k²/x} ≥ m, m 최댓값
  if (hit('명제 「x > 0이면 x \\+ \\{$_num/x\\} ≥ m이다.」가 참이 되도록 하는 실수 m의 최댓값은\\?')) {
    expect(ans() * ans(), 4 * g(1), reason: s);
    return 'm최댓AMGM';
  }
  // 판별식: 모든 ≥0 / 어떤 <0 거짓
  if (hit('명제 「모든 실수 x에 대하여 (.+?) ≥ 0이다.」가 참이 되도록 하는 정수 k의 개수는\\?') ||
      hit('명제 「어떤 실수 x에 대하여 (.+?) < 0이다.」가 거짓이 되도록 하는 정수 k의 개수는\\?')) {
    final e = x.group(1)!;
    // x² − 2kx + (s k + t), D/4 = k² − (s k + t)
    final rest = e.replaceFirst(RegExp(r'^x² − 2kx'), '').replaceAll('−', '-').replaceAll(' ', '');
    var sCoef = 0, t = 0;
    final km = RegExp(r'^([+-]?\d*)k(.*)$').firstMatch(rest);
    if (rest.startsWith('+k') || rest.startsWith('-k') || (km != null && rest.contains('k'))) {
      final body = rest;
      final kpart = RegExp(r'^([+-])(\d*)k').firstMatch(body);
      if (kpart != null) {
        sCoef = (kpart.group(1) == '-' ? -1 : 1) * (kpart.group(2)!.isEmpty ? 1 : int.parse(kpart.group(2)!));
        final tail = body.substring(kpart.end);
        if (tail.isNotEmpty) {
          t = int.parse(tail);
        }
      }
    } else if (rest.isNotEmpty) {
      t = int.parse(rest);
    }
    // k² − s k − t ≤ 0, roots of k² − s k − t = 0
    final d = sCoef * sCoef + 4 * t;
    expect(d >= 0 && _perfect(d), isTrue, reason: s);
    final r = _isqrt(d);
    var r1 = (sCoef - r) ~/ 2, r2 = (sCoef + r) ~/ 2;
    if (r1 > r2) {
      final tmp = r1;
      r1 = r2;
      r2 = tmp;
    }
    expect(ans(), r2 - r1 + 1, reason: s);
    return '판별식k';
  }
  // 이차 이동 a x + m² a /(x-c)
  if (hit('x > $_num일 때, (.+?) \\+ \\{$_num/x − $_num\\}의 최솟값은\\?')) {
    final c = g(1);
    final a_ = _axCoef(x.group(2)!);
    final k = g(3), c2 = g(4);
    expect(c, c2, reason: s);
    // min = 2√(a*k) + a*c, k = m² a so √(a k)= m a, min = 2 m a + a c
    expect(_perfect(a_ * k), isTrue, reason: s);
    expect(ans(), 2 * _isqrt(a_ * k) + a_ * c, reason: s);
    return '이동ax최솟';
  }
  return null;
}

void _checkShape(ElemProblem p, String where) {
  final texts = [p.prompt, p.answer, p.explanation, ...?p.choices];
  for (final t in texts) {
    expect(t.contains('^'), isFalse, reason: '$where: ^ 대신 위첨자를 써야 함: $t');
    expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
    expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
    expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
    expect(t.contains('중4'), isFalse, reason: where);
    expect(t.contains('풀이: 풀이'), isFalse, reason: where);
    expect(RegExp(r'[ᶜ∅]예요').hasMatch(t), isFalse, reason: '$where: ᶜ · ∅ 뒤는 이에요: $t');
    for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(이에요|예요)').allMatches(t)) {
      final want = _digitBatchim(m.group(1)!) ? '이에요' : '예요';
      expect(m.group(2), want, reason: '$where: ${m.group(0)} (받침 조사): $t');
    }
    for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(은|는|을|를|이|가)(?![가-힣])').allMatches(t)) {
      final bat = _digitBatchim(m.group(1)!);
      final j = m.group(2)!;
      final want = switch (j) {
        '은' || '는' => bat ? '은' : '는',
        '을' || '를' => bat ? '을' : '를',
        _ => bat ? '이' : '가',
      };
      expect(j, want, reason: '$where: ${m.group(0)} (받침 조사): $t');
    }
  }
  expect(p.prompt.trim(), isNotEmpty, reason: where);
  expect(p.answer.trim(), isNotEmpty, reason: where);
  expect(p.explanation.trim(), isNotEmpty, reason: where);
  final c = p.choices;
  if (c == null) {
    expect(int.tryParse(p.answer), isNotNull, reason: '$where: 단답은 정수 키패드 입력: ${p.prompt} → ${p.answer}');
    expect(int.parse(p.answer), greaterThanOrEqualTo(0), reason: where);
    return;
  }
  expect(c.toSet().length, c.length, reason: '$where: 보기 중복 ${p.prompt} $c');
  expect(c.where((e) => e == p.answer).length, 1, reason: '$where: 정답이 보기에 정확히 한 번 ${p.prompt} $c / ${p.answer}');
  if (p.ox) {
    expect(c, ElemProblem.oxChoices, reason: where);
    expect(p.answer == ElemProblem.oxO || p.answer == ElemProblem.oxX, isTrue, reason: where);
  } else {
    expect(p.isOx, isFalse);
    expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
    expect(c.contains(ElemProblem.oxUnsure), isFalse, reason: where);
  }
}

void main() {
  group('등록', () {
    test('단원 · 사다리 · 초등 등록 수는 그대로', () {
      expect(unitH1Prop.id, 'h1-prop');
      expect(unitH1Prop.grade, 10);
      expect(unitH1Prop.term, 2);
      expect(unitH1Prop.title, '명제');
      for (final t in unitH1Prop.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h1-prop');
      expect(ladder, same(h1PropLadder));
      expect(ElemAdvancedRegistry.forTree('고1-명제-01'), same(h1PropLadder));
      expect(ladder!.levels, [1, 2, 3, 4]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h1PropLadder));
    });
  });

  group('명제 단원 문항', () {
    final checked = <String, int>{};
    var total = 0;

    void runStage(ElemStage stage, String where, {int seeds = 12}) {
      for (var seed = 0; seed < seeds; seed++) {
        final set = stage.buildSet(Random(seed));
        expect(set.length, stage.questionCount, reason: '$where: 서로 다른 문항이 부족함(seed $seed)');
        for (final p in set) {
          total++;
          _checkShape(p, where);
          final kind = _recheck(p);
          if (kind != null) checked[kind] = (checked[kind] ?? 0) + 1;
        }
      }
      expect(stage.buildSet(Random(99), count: 30).length, 30, reason: '$where: 30문항 회');
    }

    test('소단원 5개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH1Prop.trees.map((t) => t.id), ['고1-명제-01', '고1-명제-02', '고1-명제-03', '고1-명제-04', '고1-명제-05']);
      expect(unitH1Prop.applied.id, '고1-명제-응용');
      for (final t in unitH1Prop.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 5개 트리 모두 있음', () {
      for (final t in unitH1Prop.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
    });

    test('개념 이해 단계에는 O/X와 5지선다가 섞여 있다', () {
      for (final t in unitH1Prop.trees) {
        final set = t.stages.first.buildSet(Random(5), count: 20);
        expect(set.any((p) => p.ox), isTrue, reason: t.id);
        expect(set.any((p) => !p.ox && p.isChoice), isTrue, reason: t.id);
      }
    });

    test('심화 Lv 2 · 3 · 4: 합답형 · 풀이 비교 포함', () {
      final base = unitH1Prop.trees.first;
      for (final step in h1PropLadder.steps) {
        final tree = ElemAdvanced.treeFor(base, step);
        final stage = tree.stages.single;
        runStage(stage, 'Lv ${step.level.number}');
        expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
        final set = stage.buildSet(Random(3), count: 30);
        expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue,
            reason: 'Lv ${step.level.number} 합답형');
      }
      final all = [
        for (final step in h1PropLadder.steps)
          ...ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(4), count: 30),
      ];
      expect(all.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '풀이 비교 문항');
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH1Prop.trees.first;
      final step = h1PropLadder.step(2)!;
      final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
      for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
        expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH1Prop, h1PropLadder, d, Random(seed));
          expect(set.length, ElemUnitExam.questionCount, reason: d.name);
          expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
          for (final p in set) {
            _checkShape(p, 'exam-${d.name}');
            _recheck(p);
          }
        }
      }
    });

    tearDownAll(() {
      final n = checked.values.fold<int>(0, (a, b) => a + b);
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(20), reason: '$checked');
      expect(n, greaterThan(total ~/ 4), reason: '$n / $total $checked');
    });
  });
}
