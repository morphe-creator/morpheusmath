/// 중2 1학기 — 연립일차방정식, 일차함수와 그래프 (「중등 수학학습소」 중2 과정, grade 8, 이어서).
///
/// 개념 화면은 개념 원고(docs/elementary_concepts/m2-system.md · m2-linfn.md)에서 읽고,
/// 연습 단계만 여기서 만든다. 연립방정식은 「연립방정식 x + y = 5, 2x − y = 1」처럼 두 식을 쉼표로 잇고,
/// 해는 「x = 2, y = 3」 또는 순서쌍 「(2, 3)」으로 쓴다. 일차함수의 그래프는 [ElemPlaneFigure.lines] 로 그린다.
/// 성취기준: 교육부 고시 제2022-33호 [별책 8] [9수02-13]~[9수02-16].
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

/// 0 이 아닌 −[hi]~[hi] 정수 (|값| ≥ [lo]).
int _nz(Random r, int hi, {int lo = 1}) => rnd(r, lo, hi) * (r.nextBool() ? 1 : -1);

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

// ───────────────────────── 조사 (읽는 소리 기준) ─────────────────────────

bool _hb(String expr) {
  var sp = elemSpeechText(expr).trimRight();
  // 교과서식: 괄호로 끝나면 괄호 안 마지막 글자의 받침을 따른다(「(x − 2y)를」).
  if (sp.endsWith('괄호 닫고')) sp = sp.substring(0, sp.length - 5).trimRight();
  return hasBatchim(sp);
}

String _eul(String e) => _hb(e) ? '을' : '를';
String _ga(String e) => _hb(e) ? '이' : '가';

/// 「…예요/이에요」.
String _yo(String e) => _hb(e) ? '이에요' : '예요';

// ───────────────────────── 식 표기 ─────────────────────────

/// 계수와 문자: 1·−1 은 생략(`x`, `−y`, `3x`).
String _term(int c, String l) => c == 1 ? l : (c == -1 ? '−$l' : '${midMn(c)}$l');

/// ax + by + c (0 인 항은 뺀다).
String _lin2(int a, int b, int c, [String l1 = 'x', String l2 = 'y']) {
  final out = StringBuffer();
  void add(int k, String body) {
    if (k == 0) return;
    final abs = k.abs();
    final s = body.isEmpty ? '$abs' : (abs == 1 ? body : '$abs$body');
    if (out.isEmpty) {
      out.write(k < 0 ? '−$s' : s);
    } else {
      out.write(k < 0 ? ' − $s' : ' + $s');
    }
  }

  add(a, l1);
  add(b, l2);
  add(c, '');
  return out.isEmpty ? '0' : out.toString();
}

/// kx + c.
String _lin(int k, int c, [String l = 'x']) => _lin2(k, 0, c, l, 'y');

/// ax + by = c.
String _eq(int a, int b, int c) => '${_lin2(a, b, 0)} = ${midMn(c)}';

/// 연립방정식 표기.
String _sys(String e1, String e2) => '$e1, $e2';

/// 해설용 수: 음수만 괄호 (−3).
String _pa(int v) => v < 0 ? '(−${-v})' : '$v';

/// 해 표기 「x = 2, y = −1」.
String _solXY(int x, int y) => 'x = ${midMn(x)}, y = ${midMn(y)}';

/// 순서쌍 「(2, −1)」.
String _pt(int x, int y) => '(${midMn(x)}, ${midMn(y)})';

/// 기울기 n/d 의 x 항: `2x`, `−x`, `{3/2}x`, `−{1/2}x`.
String _slopeX(int n, int d) {
  final g = _gcd(n, d);
  var a = n ~/ g, b = d ~/ g;
  if (b < 0) {
    a = -a;
    b = -b;
  }
  if (b == 1) return _term(a, 'x');
  return a < 0 ? '−{${-a}/$b}x' : '{$a/$b}x';
}

/// 일차함수 식 `y = {3/2}x − 3`.
String _fn(int n, int d, int c) {
  final x = _slopeX(n, d);
  if (c == 0) return 'y = $x';
  return 'y = $x ${c < 0 ? '−' : '+'} ${c.abs()}';
}

/// 서로 다른 보기 만들기: 정답과 같거나 겹치는 오답은 버린다. 둘이 안 되면 null.
List<String>? _wrongs(String ans, Iterable<String> cands, {int need = 4}) {
  final out = <String>[];
  for (final c in cands) {
    if (c != ans && !out.contains(c)) out.add(c);
  }
  if (out.isEmpty) return null;
  return out.take(need).toList();
}

/// 해가 하나뿐인 연립방정식의 계수 (a, b, c, d): ax + by, cx + dy (|계수| ≤ [hi]).
(int, int, int, int) _coefs(Random r, {int hi = 5, bool sameX = false}) {
  while (true) {
    final a = _nz(r, hi), b = _nz(r, hi), c = sameX ? a : _nz(r, hi), d = _nz(r, hi);
    if (a * d - b * c == 0) continue;
    if (a == c && b == d) continue;
    return (a, b, c, d);
  }
}

/// 묻는 값: x, y, x + y.
(String, int) _ask(int i, int x, int y) => switch (i % 3) { 0 => ('x', x), 1 => ('y', y), _ => ('x + y', x + y) };

// ═════════════════════════ 연립일차방정식 ═════════════════════════

// ───────────────────────── 1. 미지수가 2개인 연립일차방정식 ─────────────────────────

final ElemTree _m2Sys1 = manuscriptTree(
  id: '중2-연립-01',
  title: '미지수가 2개인 연립일차방정식',
  codes: const ['9수02-13'],
  summary: '미지수가 2개인 일차방정식의 해는 식을 참이 되게 하는 (x, y)예요. 두 방정식을 함께 참이 되게 하는 (x, y)가 연립방정식의 해예요.',
  legacy: const ['M-EQ-08'],
  stages: [
    stage('중2-연립-01', 'compute', _c, '미지수가 2개인 일차방정식과 그 해', 14, 'M2-SYS-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final a = _nz(r, 5), b = _nz(r, 5), c = rnd(r, -9, 9), d = _nz(r, 9);
            final ans = r.nextBool() ? _eq(a, b, c) : '${_lin2(a, b, d)} = 0';
            final w = _wrongs(ans, [
              '${_term(a.abs(), 'x^{2}')} ${b < 0 ? '−' : '+'} ${_term(b.abs(), 'y')} = ${midMn(c)}',
              _lin2(a, b, d),
              '${_lin(a, d)} = ${midMn(c)}',
              '${_term(a, 'xy')} + ${d.abs()} = ${midMn(c)}',
              '${_lin2(a, b, 0)} = ${_lin(a, d)}',
            ]..shuffle(r));
            if (w == null) continue;
            return midChoiceQ(r, '다음 중 미지수가 2개인 일차방정식은?', ans, w,
                '등식이면서, 정리했을 때 x와 y가 모두 남고 차수가 1인 것이에요. 정답은 $ans');
          }
        case 1:
          while (true) {
            final a = rnd(r, 1, 4), b = rnd(r, 1, 4), c = rnd(r, 6, 24);
            final sols = [
              for (var x = 1; a * x < c; x++)
                if ((c - a * x) % b == 0) (x, (c - a * x) ~/ b),
            ];
            if (sols.isEmpty || sols.length > 8) continue;
            final e = _eq(a, b, c);
            return numQ('x, y가 자연수일 때, 일차방정식 $e의 해는 모두 몇 개일까요?', sols.length,
                'x에 1, 2, 3, …을 차례로 넣어 y도 자연수인 것을 찾아요: ${sols.map((s) => _pt(s.$1, s.$2)).join(', ')}');
          }
        case 2:
          while (true) {
            final a = _nz(r, 4), b = _nz(r, 4), x = rnd(r, -4, 5), y = rnd(r, -4, 5);
            final c = a * x + b * y;
            final e = _eq(a, b, c);
            bool on((int, int) p) => a * p.$1 + b * p.$2 == c;
            final cands = [(y, x), (x + 1, y), (x, y + 1), (-x, y), (x, -y)].where((p) => !on(p)).map((p) => _pt(p.$1, p.$2));
            final w = _wrongs(_pt(x, y), cands);
            if (w == null) continue;
            return midChoiceQ(r, '다음 중 일차방정식 $e의 해인 순서쌍 (x, y)는?', _pt(x, y), w,
                'x = ${midMn(x)}, y = ${midMn(y)}${_eul(midMn(y))} 넣으면 좌변이 ${midMn(c)}${_ga(midMn(c))} 되어 참이에요.');
          }
        default:
          while (true) {
            final a = _nz(r, 6), b = _nz(r, 5), x = _nz(r, 4), y = rnd(r, -4, 4);
            final c = a * x + b * y;
            final e = 'ax ${b < 0 ? '−' : '+'} ${_term(b.abs(), 'y')} = ${midMn(c)}';
            return intQ('x = ${midMn(x)}, y = ${midMn(y)}${_ga(midMn(y))} 일차방정식 $e의 해일 때, 상수 a의 값은?', a,
                'x, y에 넣으면 ${_term(x, 'a')} ${b * y < 0 ? '−' : '+'} ${(b * y).abs()} = ${midMn(c)}, 그래서 a = ${midMn(a)}');
          }
      }
    }),
    stage('중2-연립-01', 'compute2', _c, '연립방정식과 그 해', 16, 'M2-SYS-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final x = rnd(r, -3, 5), y = rnd(r, -3, 5);
            final (a, b, c, d) = _coefs(r, hi: 4);
            final e1 = _eq(a, b, a * x + b * y), e2 = _eq(c, d, c * x + d * y);
            bool on1((int, int) p) => a * p.$1 + b * p.$2 == a * x + b * y;
            bool on2((int, int) p) => c * p.$1 + d * p.$2 == c * x + d * y;
            // 한 식만 만족하는 순서쌍을 오답으로
            final only1 = [for (var t = -3; t <= 3; t++) if (t != 0 && (b * t) % a == 0) (x - b * t ~/ a, y + t)].where((p) => on1(p) && !on2(p));
            final only2 = [for (var t = -3; t <= 3; t++) if (t != 0 && (d * t) % c == 0) (x - d * t ~/ c, y + t)].where((p) => on2(p) && !on1(p));
            final cands = [...only1.take(1), ...only2.take(1), (y, x), (x + 1, y - 1)].where((p) => !(on1(p) && on2(p))).map((p) => _pt(p.$1, p.$2));
            final w = _wrongs(_pt(x, y), cands);
            if (w == null) continue;
            return midChoiceQ(r, '다음 중 연립방정식 ${_sys(e1, e2)}의 해인 순서쌍 (x, y)는?', _pt(x, y), w,
                '두 일차방정식을 모두 참이 되게 하는 순서쌍이 해예요. 한 식만 맞으면 해가 아니에요. 정답은 ${_pt(x, y)}');
          }
        case 1:
          final x = _nz(r, 4), y = _nz(r, 4), a = _nz(r, 5), b = _nz(r, 4);
          final e1 = 'ax + y = ${midMn(a * x + y)}';
          final e2 = _eq(1, b, x + b * y);
          return intQ('연립방정식 ${_sys(e1, e2)}의 해가 x = ${midMn(x)}, y = ${midMn(y)}일 때, 상수 a의 값은?', a,
              'x = ${midMn(x)}, y = ${midMn(y)}${_eul(midMn(y))} 첫째 식에 넣으면 ${_term(x, 'a')} ${y < 0 ? '−' : '+'} ${y.abs()} = ${midMn(a * x + y)}, a = ${midMn(a)}');
        case 2:
          while (true) {
            final x = _nz(r, 4), y = _nz(r, 4);
            if (x * x == y * y) continue;
            final a = _nz(r, 4), b = _nz(r, 4);
            final c1 = a * x + b * y, c2 = b * x + a * y;
            return intQ('연립방정식 ax + by = ${midMn(c1)}, bx + ay = ${midMn(c2)}의 해가 x = ${midMn(x)}, y = ${midMn(y)}일 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
                '해를 넣으면 ${_term(x, 'a')} ${y < 0 ? '−' : '+'} ${_term(y.abs(), 'b')} = ${midMn(c1)}, ${_term(x, 'b')} ${y < 0 ? '−' : '+'} ${_term(y.abs(), 'a')} = ${midMn(c2)}. 두 식을 더하면 ${_term(x + y, '(a + b)')} = ${midMn(c1 + c2)}, a + b = ${midMn(a + b)}');
          }
        default:
          final a = _nz(r, 5), b = _nz(r, 5), x = rnd(r, -5, 5), y = rnd(r, -6, 6);
          final c = a * x + b * y;
          return intQ('일차방정식 ${_eq(a, b, c)}에서 x = ${midMn(x)}일 때, y의 값은?', y,
              'x = ${midMn(x)}${_eul(midMn(x))} 넣으면 ${_lin(b, a * x, 'y')} = ${midMn(c)}, ${_term(b, 'y')} = ${midMn(c - a * x)}, y = ${midMn(y)}');
      }
    }),
  ],
);

// ───────────────────────── 2. 연립방정식의 풀이 ─────────────────────────

final ElemTree _m2Sys2 = manuscriptTree(
  id: '중2-연립-02',
  title: '연립방정식의 풀이',
  codes: const ['9수02-13'],
  summary: '한 미지수를 없애 일차방정식으로 만들어 풀어요. 두 식을 더하거나 빼는 가감법, 한 식을 다른 식에 넣는 대입법이 있어요.',
  legacy: const ['M-EQ-16', 'M-EQ-17', 'M-EQ-09', 'M-EQ-10'],
  stages: [
    stage('중2-연립-02', 'compute', _c, '가감법 · 대입법', 18, 'M2-SYS-02-C', (r, i) {
      final x = rnd(r, -5, 6), y = rnd(r, -5, 6);
      switch (i % 4) {
        case 0:
          final (a, b, c, d) = _coefs(r, hi: 5, sameX: true);
          final (name, v) = _ask(i ~/ 4, x, y);
          final e2 = _eq(c, d, c * x + d * y);
          return intQ('연립방정식 ${_sys(_eq(a, b, a * x + b * y), e2)}${_eul(e2)} 풀었을 때, $name의 값은?', v,
              'x의 계수가 같으니 두 식을 빼면 ${_term(b - d, 'y')} = ${midMn((b - d) * y)}, y = ${midMn(y)}. 다시 넣으면 x = ${midMn(x)}');
        case 1:
          while (true) {
            final m = _nz(r, 3), k = rnd(r, -6, 6), a = _nz(r, 4), b = _nz(r, 4);
            if (a + b * m == 0) continue;
            final yy = m * x + k;
            final e1 = 'y = ${_lin(m, k)}', e2 = _eq(a, b, a * x + b * yy);
            final (name, v) = _ask(i ~/ 4, x, yy);
            return intQ('연립방정식 ${_sys(e1, e2)}${_eul(e2)} 풀었을 때, $name의 값은?', v,
                'y = ${_lin(m, k)}${_eul(_lin(m, k))} 둘째 식에 넣으면 ${_lin(a + b * m, b * k)} = ${midMn(a * x + b * yy)}, x = ${midMn(x)}, y = ${midMn(yy)}');
          }
        case 2:
          final (a, b, c, d) = _coefs(r, hi: 5);
          final (name, v) = _ask(i ~/ 4, x, y);
          final e2 = _eq(c, d, c * x + d * y);
          return intQ('연립방정식 ${_sys(_eq(a, b, a * x + b * y), e2)}${_eul(e2)} 풀었을 때, $name의 값은?', v,
              '한 미지수의 계수의 절댓값을 같게 맞춘 뒤 더하거나 빼요. 해는 x = ${midMn(x)}, y = ${midMn(y)}');
        default:
          while (true) {
            // 오답(자리 바꿈 · 부호 바꿈)이 겹치지 않도록 해를 여기서 다시 뽑는다.
            final x = _nz(r, 5), y = _nz(r, 5);
            final (a, b, c, d) = _coefs(r, hi: 4);
            final ans = _solXY(x, y);
            final w = _wrongs(ans, [_solXY(y, x), _solXY(-x, y), _solXY(x, -y), _solXY(x + 1, y)]..shuffle(r));
            if (w == null) continue;
            final e2 = _eq(c, d, c * x + d * y);
            return midChoiceQ(r, '연립방정식 ${_sys(_eq(a, b, a * x + b * y), e2)}의 해는?', ans, w,
                '가감법이나 대입법으로 풀면 $ans. 두 식에 넣어 확인해요.');
          }
      }
    }),
    stage('중2-연립-02', 'compute2', _c, '괄호 · 분수 · 소수 · 등호가 두 개인 방정식', 22, 'M2-SYS-02-C2', (r, i) {
      final x = rnd(r, -4, 6), y = rnd(r, -4, 6);
      final (name, v) = _ask(i ~/ 4, x, y);
      switch (i % 4) {
        case 0:
          while (true) {
            final k = rnd(r, 2, 3), m = _nz(r, 3), e = _nz(r, 3), a = _nz(r, 4), b = _nz(r, 4);
            final cx = k + e, cy = k * m;
            if (cx * b - cy * a == 0 || cx == 0) continue;
            final e1 = '$k(${_lin2(1, m, 0)}) ${e < 0 ? '−' : '+'} ${_term(e.abs(), 'x')} = ${midMn(cx * x + cy * y)}';
            final e2 = _eq(a, b, a * x + b * y);
            return intQ('연립방정식 ${_sys(e1, e2)}${_eul(e2)} 풀었을 때, $name의 값은?', v,
                '괄호를 풀어 정리하면 ${_eq(cx, cy, cx * x + cy * y)}. 이것과 둘째 식을 연립하면 x = ${midMn(x)}, y = ${midMn(y)}');
          }
        case 1:
          while (true) {
            final p = _pick<int>(r, const [2, 3, 4]), q = _pick<int>(r, const [2, 3, 5]);
            if (p == q) continue;
            final xx = p * rnd(r, -2, 3), yy = q * rnd(r, -2, 3);
            final s = r.nextBool() ? 1 : -1;
            final c1 = xx ~/ p + s * (yy ~/ q);
            final a = _nz(r, 3), b = _nz(r, 3);
            if (a * s * p == b * q) continue; // 해가 하나
            final e1 = '{x/$p} ${s < 0 ? '−' : '+'} {y/$q} = ${midMn(c1)}';
            final e2 = _eq(a, b, a * xx + b * yy);
            final (nm, vv) = _ask(i ~/ 4, xx, yy);
            return intQ('연립방정식 ${_sys(e1, e2)}${_eul(e2)} 풀었을 때, $nm의 값은?', vv,
                '첫째 식의 양변에 ${p * q ~/ _gcd(p, q)}${_eul('${p * q ~/ _gcd(p, q)}')} 곱하면 ${_eq(q ~/ _gcd(p, q), s * (p ~/ _gcd(p, q)), c1 * (p * q ~/ _gcd(p, q)))}. 연립하면 x = ${midMn(xx)}, y = ${midMn(yy)}');
          }
        case 2:
          while (true) {
            final aa = rnd(r, 1, 9), bb = _nz(r, 9), a = _nz(r, 3), b = _nz(r, 3);
            if (aa * b - bb * a == 0) continue;
            final c10 = aa * x + bb * y;
            String dec(int t) => t == 10 ? 'x' : '${elemDec(t / 10)}x';
            final e1 = '${dec(aa)} ${bb < 0 ? '−' : '+'} ${elemDec(bb.abs() / 10)}y = ${c10 < 0 ? '−' : ''}${elemDec(c10.abs() / 10)}';
            final e2 = _eq(a, b, a * x + b * y);
            return intQ('연립방정식 ${_sys(e1, e2)}${_eul(e2)} 풀었을 때, $name의 값은?', v,
                '첫째 식의 양변에 10을 곱하면 ${_eq(aa, bb, c10)}. 연립하면 x = ${midMn(x)}, y = ${midMn(y)}');
          }
        default:
          while (true) {
            final a1 = _nz(r, 4), b1 = _nz(r, 4), a2 = _nz(r, 4), b2 = _nz(r, 4);
            if (a1 * b2 - a2 * b1 == 0) continue;
            final cc = a1 * x + b1 * y;
            final k = cc - a2 * x - b2 * y;
            // x = y = 0 이면 k가 늘 0이라 상수항을 없앨 수 없다: 그때는 상수항 없이 낸다.
            if (k == 0 && (x != 0 || y != 0)) continue;
            final mid = _lin2(a2, b2, k);
            final q = '${_lin2(a1, b1, 0)} = $mid = ${midMn(cc)}';
            return intQ('방정식 $q${_eul(midMn(cc))} 풀었을 때, $name의 값은?', v,
                '등호가 두 개인 식은 두 방정식으로 나눠요: ${_eq(a1, b1, cc)}, $mid = ${midMn(cc)}. 연립하면 x = ${midMn(x)}, y = ${midMn(y)}');
          }
      }
    }),
  ],
);

// ───────────────────────── 3. 연립방정식의 활용 ─────────────────────────

final ElemTree _m2Sys3 = manuscriptTree(
  id: '중2-연립-03',
  title: '연립방정식의 활용',
  codes: const ['9수02-13'],
  summary: '구하려는 두 양을 x, y로 놓고, 문장에서 같은 양을 두 번 찾아 연립방정식을 세워요. 푼 다음에는 답이 문제의 뜻에 맞는지 확인해요.',
  stages: [
    stage('중2-연립-03', 'compute', _c, '수 · 개수 · 금액', 22, 'M2-SYS-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final big = rnd(r, 12, 60), small = rnd(r, 2, big - 2);
          final askBig = r.nextBool();
          return numQ('합이 ${big + small}이고 차가 ${big - small}인 두 자연수 중 ${askBig ? '큰' : '작은'} 수는?', askBig ? big : small,
              '큰 수를 x, 작은 수를 y라 하면 x + y = ${big + small}, x − y = ${big - small}. 두 식을 더하면 2x = ${2 * big}, x = $big, y = $small');
        case 1:
          while (true) {
            final p = _pick<int>(r, const [300, 400, 500, 600]), q = _pick<int>(r, const [700, 800, 900, 1000]);
            final x = rnd(r, 2, 9), y = rnd(r, 2, 9);
            return numQ('한 개에 $p원인 사과와 한 개에 $q원인 배를 모두 ${x + y}개 사고 ${p * x + q * y}원을 냈어요. 사과는 몇 개 샀을까요?', x,
                '사과를 x개, 배를 y개라 하면 x + y = ${x + y}, ${p}x + ${q}y = ${p * x + q * y}. 풀면 x = $x, y = $y');
          }
        case 2:
          final ch = rnd(r, 3, 20), rb = rnd(r, 3, 20);
          return numQ('닭과 토끼가 모두 ${ch + rb}마리 있고, 다리는 모두 ${2 * ch + 4 * rb}개예요. 토끼는 몇 마리일까요?', rb,
              '닭을 x마리, 토끼를 y마리라 하면 x + y = ${ch + rb}, 2x + 4y = ${2 * ch + 4 * rb}. 풀면 x = $ch, y = $rb');
        default:
          final p = _pick<int>(r, const [500, 700, 800, 1200]), q = _pick<int>(r, const [200, 300, 400]);
          final x = rnd(r, 2, 8), y = rnd(r, 2, 8);
          final n = x + y, t = p * x + q * y;
          final ans = 'x + y = $n, ${p}x + ${q}y = $t';
          final w = ['x + y = $t, ${p}x + ${q}y = $n', 'x + y = $n, ${q}x + ${p}y = $t', 'x − y = $n, ${p}x + ${q}y = $t', '${p}x + ${q}y = $t']..shuffle(r);
          return midChoiceQ(r, '한 자루에 $p원인 볼펜과 한 자루에 $q원인 연필을 합하여 $n자루 샀더니 $t원이었어요. 볼펜을 x자루, 연필을 y자루라 할 때, 이것을 연립방정식으로 나타내면?',
              ans, w, '개수의 합으로 한 식, 금액의 합으로 한 식을 세워요: $ans');
      }
    }),
    stage('중2-연립-03', 'compute2', _c, '나이 · 거리 · 자릿수 · 점수', 26, 'M2-SYS-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final s = rnd(r, 6, 15), m = rnd(r, 2, 3), k = rnd(r, 2, 12);
            final mom = m * (s + k) - k;
            if (mom - s < 22 || mom > 55) continue;
            return numQ('현재 어머니와 아들의 나이의 합은 ${mom + s}살이에요. $k년 후에는 어머니의 나이가 아들의 나이의 $m배가 돼요. 현재 아들은 몇 살일까요?', s,
                '현재 어머니를 x살, 아들을 y살이라 하면 x + y = ${mom + s}, x + $k = $m(y + $k). 풀면 x = $mom, y = $s');
          }
        case 1:
          final a = _pick<int>(r, const [3, 4, 5]), b = _pick<int>(r, const [6, 8, 10, 12]);
          final tw = rnd(r, 1, 3), tr = rnd(r, 1, 3);
          final w = a * tw, run = b * tr;
          return numQ('집에서 ${w + run} km 떨어진 공원까지 가는데, 처음에는 시속 $a km로 걷다가 도중에 시속 $b km로 뛰었더니 모두 ${tw + tr}시간이 걸렸어요. 걸은 거리는 몇 km일까요?', w,
              '걸은 거리를 x, 뛴 거리를 y라 하면 x + y = ${w + run}, {x/$a} + {y/$b} = ${tw + tr}. 풀면 x = $w, y = $run');
        case 2:
          while (true) {
            final t = rnd(r, 1, 8), o = rnd(r, t + 1, 9);
            return numQ('두 자리 자연수가 있어요. 각 자리의 숫자의 합은 ${t + o}이고, 십의 자리 숫자와 일의 자리 숫자를 바꾼 수는 처음 수보다 ${9 * (o - t)}만큼 커요. 처음 수는?', 10 * t + o,
                '십의 자리 숫자를 x, 일의 자리 숫자를 y라 하면 x + y = ${t + o}, (10y + x) − (10x + y) = ${9 * (o - t)}. 풀면 x = $t, y = $o, 처음 수는 ${10 * t + o}');
          }
        default:
          final two = rnd(r, 2, 15), three = rnd(r, 2, 12);
          return numQ('농구 경기에서 2점 슛과 3점 슛을 합하여 ${two + three}개 넣어 ${2 * two + 3 * three}점을 얻었어요. 3점 슛은 몇 개 넣었을까요?', three,
              '2점 슛을 x개, 3점 슛을 y개라 하면 x + y = ${two + three}, 2x + 3y = ${2 * two + 3 * three}. 풀면 x = $two, y = $three');
      }
    }),
  ],
);

final ElemTree _m2SysApplied = appliedTree(
  id: '중2-연립-응용',
  title: '연립일차방정식 응용·심화',
  codes: const ['9수02-13'],
  summary: '해가 주어진 연립방정식에서 상수를 찾고, 해가 무수히 많거나 없는 경우와 농도 문제를 풀어요.',
  remember: '두 식을 모두 참이 되게 하는 (x, y)가 해',
  core: '해를 알면 식에 넣어 상수를 구한다',
  typePrefix: 'M2-SYSX',
  titles: const ['□ 안의 계수', '해가 같은 두 연립방정식', '해가 무수히 많거나 없을 때', '소금물의 농도', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final k = rnd(r, 2, 6), x = rnd(r, 1, 6), y = rnd(r, -5, 5);
      final e1 = '□x + y = ${midMn(k * x + y)}';
      final e2 = 'x − y = ${midMn(x - y)}';
      return numQ('연립방정식 ${_sys(e1, e2)}의 해가 x = $x일 때, □에 알맞은 자연수는?', k,
          '둘째 식에서 y = ${midMn(y)}. 첫째 식에 넣으면 □ × $x ${y < 0 ? '−' : '+'} ${y.abs()} = ${midMn(k * x + y)}, □ = $k');
    }
  },
  reverse: (r, i) {
    final x = _nz(r, 5), y = _nz(r, 5);
    var a = _nz(r, 4);
    while (a == -1) {
      a = _nz(r, 4);
    }
    var b = _nz(r, 4);
    while (b == -1) {
      b = _nz(r, 4);
    }
    return intQ('연립방정식 x + y = ${midMn(x + y)}, ax − y = ${midMn(a * x - y)}의 해가 연립방정식 x − y = ${midMn(x - y)}, x + by = ${midMn(x + b * y)}의 해와 같을 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
        '상수가 없는 두 식 x + y = ${midMn(x + y)}, x − y = ${midMn(x - y)}${_eul(midMn(x - y))} 먼저 풀면 x = ${midMn(x)}, y = ${midMn(y)}. 나머지 식에 넣으면 a = ${midMn(a)}, b = ${midMn(b)}');
  },
  mix: (r, i) {
    while (true) {
      final aa = _nz(r, 4), bb = _nz(r, 4), c1 = rnd(r, -6, 6), k = _pick<int>(r, const [2, 3, -2]);
      if (i.isEven) {
        return intQ('연립방정식 ${_sys(_eq(aa, bb, c1), '${_lin2(k * aa, k * bb, 0)} = a')}의 해가 무수히 많을 때, 상수 a의 값은?', k * c1,
            '둘째 식이 첫째 식의 $k배와 똑같아야 해가 무수히 많아요: a = $k × ${_pa(c1)} = ${midMn(k * c1)}');
      }
      final c2 = rnd(r, -9, 9);
      if (c2 == k * c1) continue;
      return intQ('연립방정식 ${_sys('ax ${bb < 0 ? '−' : '+'} ${_term(bb.abs(), 'y')} = ${midMn(c1)}', _eq(k * aa, k * bb, c2))}의 해가 없을 때, 상수 a의 값은?', aa,
          'x, y의 계수의 비는 같고 상수항의 비만 달라야 해가 없어요. y의 계수가 $k배이니 a × $k = ${midMn(k * aa)}, a = ${midMn(aa)}');
    }
  },
  twoStep: (r, i) {
    while (true) {
      final a = rnd(r, 3, 8), b = rnd(r, 10, 15);
      final x = 50 * rnd(r, 1, 6), y = 50 * rnd(r, 1, 6);
      final w = x + y;
      if ((a * x + b * y) % w != 0) continue;
      final c = (a * x + b * y) ~/ w;
      if (c <= a || c >= b) continue;
      return numQ('$a% 소금물과 $b% 소금물을 섞어서 $c% 소금물 $w g을 만들었어요. $a% 소금물은 몇 g 섞었을까요?', x,
          '$a% 소금물의 양을 x, $b% 소금물의 양을 y라 하면 x + y = $w, {$a/100}x + {$b/100}y = {$c/100} × $w. 풀면 x = $x, y = $y');
    }
  },
  speed: (r, i) {
    final x = rnd(r, -6, 9), y = rnd(r, -6, 9);
    final e2 = 'x − y = ${midMn(x - y)}';
    return intQ('연립방정식 x + y = ${midMn(x + y)}, $e2${_eul(e2)} 풀었을 때, ${i.isEven ? 'x' : 'y'}의 값은?', i.isEven ? x : y,
        '두 식을 더하면 2x = ${midMn(2 * x)}, x = ${midMn(x)}. y = ${midMn(y)}');
  },
  speedSeconds: 8,
);

final ElemUnit unitM2System = ElemUnit(
  id: 'm2-system',
  grade: 8,
  term: 1,
  title: '연립일차방정식',
  achievementCodes: const ['9수02-13'],
  trees: [_m2Sys1, _m2Sys2, _m2Sys3],
  applied: _m2SysApplied,
);

// ═════════════════════════ 일차함수와 그래프 ═════════════════════════

/// 함수인 대응(빈칸에 수가 들어간다)과 함수가 아닌 대응. 화면 글에 단위 기호를 문자 뒤에 쓰지 않는다(읽기).
List<String> _functionPhrases(Random r) => [
      '한 개에 ${_pick<int>(r, const [300, 500, 700, 800])}원인 공책 x권의 값 y원',
      '한 변의 길이가 x인 정사각형의 둘레의 길이 y',
      '시속 ${rnd(r, 3, 9)} km로 x시간 동안 달린 거리 y',
      '자연수 x를 ${euro(rnd(r, 3, 7))} 나눈 나머지 y',
      'x명에게 한 명당 ${_pick<int>(r, const [12, 24, 30, 36])}개씩 줄 때 필요한 전체 사탕의 수 y',
    ];

const List<String> _notFunctionPhrases = [
  '자연수 x의 약수 y',
  '자연수 x보다 작은 홀수 y',
  '절댓값이 x인 수 y',
  '자연수 x의 배수 y',
];

/// 그래프 위의 두 격자점 이름표: y절편 A(0, b)와 B(d, b + n).
ElemPlaneFigure _graph(int n, int d, int b, {bool marks = true}) => ElemPlaneFigure(
      range: 5,
      lines: [(n / d, b.toDouble())],
      points: marks ? [('A', 0, b), ('B', d, b + n)] : const [],
    );

/// 기울기 n/d(기약, d > 0), y절편 b: 두 이름표 점이 눈금 안(−4~4)에 들도록.
(int, int, int) _rndSlope(Random r, {bool allowFrac = true}) {
  while (true) {
    final d = allowFrac ? rnd(r, 1, 3) : 1, n = _nz(r, 3);
    if (_gcd(n, d) != 1) continue;
    final b = rnd(r, -3, 3);
    if ((b + n).abs() > 4 || d > 4) continue;
    return (n, d, b);
  }
}

// ───────────────────────── 1. 함수와 일차함수 ─────────────────────────

final ElemTree _m2Lin1 = manuscriptTree(
  id: '중2-일차함수-01',
  title: '함수와 일차함수',
  codes: const ['9수02-14', '9수02-15'],
  summary: 'x의 값 하나에 y의 값이 오직 하나 정해지면 y는 x의 함수예요. y = ax + b(a ≠ 0)처럼 x에 대한 일차식으로 나타나면 일차함수예요.',
  legacy: const ['M-FN-05', 'M-FN-34'],
  stages: [
    stage('중2-일차함수-01', 'compute', _c, '함수의 뜻 · 함숫값 · 일차함수', 14, 'M2-LIN-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final f = _functionPhrases(r)..shuffle(r);
          final ans = _pick(r, _notFunctionPhrases);
          final why = switch (ans) {
            '자연수 x의 약수 y' => 'x = 6의 약수 y는 1, 2, 3, 6으로 여러 개예요.',
            '자연수 x보다 작은 홀수 y' => 'x = 4보다 작은 자연수 중 홀수인 y는 1과 3이에요.',
            '절댓값이 x인 수 y' => 'x = 2일 때 절댓값이 2인 y는 −2와 2예요.',
            '자연수 x의 배수 y' => 'x = 3의 배수 y에는 3도 있고 6도 있어요.',
            _ => throw StateError('Unknown non-function example: $ans'),
          };
          return midChoiceQ(r, '다음 중 y가 x의 함수가 아닌 것은?', ans, f.take(4),
              '$why x의 값 하나에 y가 하나로 정해지지 않으므로 함수가 아니에요.');
        case 1:
          if (r.nextInt(3) == 0) {
            final k = _pick<int>(r, const [6, 12, 18, 24]) * (r.nextBool() ? 1 : -1);
            final ds = [for (var t = 1; t <= k.abs(); t++) if (k % t == 0) t];
            final x = _pick(r, ds) * (r.nextBool() ? 1 : -1);
            final fx = k < 0 ? '−{${-k}/x}' : '{$k/x}';
            return intQ('함수 f(x) = $fx에 대하여 f(${midMn(x)})의 값은?', k ~/ x,
                'x 대신 ${midMn(x)}${_eul(midMn(x))} 넣어요: ${midMn(k)} ÷ ${_pa(x)} = ${midMn(k ~/ x)}');
          }
          final a = _nz(r, 5), b = rnd(r, -9, 9), x = rnd(r, -5, 5);
          return intQ('함수 f(x) = ${_lin(a, b)}에 대하여 f(${midMn(x)})의 값은?', a * x + b,
              'x 대신 ${midMn(x)}${_eul(midMn(x))} 넣어요: ${midMn(a)} × ${_pa(x)} ${b < 0 ? '−' : '+'} ${b.abs()} = ${midMn(a * x + b)}');
        case 2:
          while (true) {
            final a = _nz(r, 5), b = rnd(r, -9, 9), x1 = rnd(r, -4, 4), x2 = rnd(r, -4, 4);
            if (x1 == x2) continue;
            final plus = r.nextBool();
            final v = plus ? (a * x1 + b) + (a * x2 + b) : (a * x1 + b) - (a * x2 + b);
            return intQ('함수 f(x) = ${_lin(a, b)}에 대하여 f(${midMn(x1)}) ${plus ? '+' : '−'} f(${midMn(x2)})의 값은?', v,
                'f(${midMn(x1)}) = ${midMn(a * x1 + b)}, f(${midMn(x2)}) = ${midMn(a * x2 + b)}이니까 ${midMn(a * x1 + b)} ${plus ? '+' : '−'} ${_pa(a * x2 + b)} = ${midMn(v)}');
          }
        default:
          while (true) {
            final a = _nz(r, 5), b = rnd(r, -9, 9), k = rnd(r, 2, 5), c = _nz(r, 6);
            final trick = r.nextInt(3) == 0;
            final ans = trick ? 'y = x(x ${c < 0 ? '+' : '−'} ${c.abs()}) − x^{2}' : 'y = ${_lin(a, b)}';
            final w = _wrongs(ans, [
              'y = ${c < 0 ? '−' : ''}{${k * 3}/x}',
              'y = ${_term(a, 'x^{2}')} ${b < 0 ? '−' : '+'} ${b.abs() + 1}',
              'y = $k(x + ${c.abs()}) − ${_term(k, 'x')}',
              'y = ${midMn(c)}',
            ]..shuffle(r));
            if (w == null) continue;
            return midChoiceQ(r, '다음 중 y가 x에 대한 일차함수인 것은?', ans, w,
                '식을 정리했을 때 y = (x에 대한 일차식) 꼴이면 일차함수예요.${trick ? ' x(x ${c < 0 ? '+' : '−'} ${c.abs()}) − x^{2}을 정리하면 ${_term(-c, 'x')}이에요.' : ''}');
          }
      }
    }),
    stage('중2-일차함수-01', 'compute2', _c, '그래프 위의 점 · 평행이동', 16, 'M2-LIN-01-C2', (r, i) {
      final a = _nz(r, 4), b = rnd(r, -6, 6);
      switch (i % 4) {
        case 0:
          while (true) {
            final m = _nz(r, 6);
            final base = 'y = ${_lin(a, b)}';
            final ans = 'y = ${_lin(a, b + m)}';
            final w = _wrongs(ans, ['y = ${_lin(a, b - m)}', if (a + m != 0) 'y = ${_lin(a + m, b)}', 'y = ${_lin(-a, b + m)}']..shuffle(r));
            if (w == null) continue;
            return midChoiceQ(r, '일차함수 $base의 그래프를 y축의 방향으로 ${midMn(m)}만큼 평행이동한 그래프의 식은?', ans, w,
                'y축의 방향으로 평행이동하면 기울기는 그대로이고 상수항에 ${midMn(m)}${_eul(midMn(m))} 더해요: $ans');
          }
        case 1:
          final p = rnd(r, -5, 5);
          return intQ('일차함수 y = ${_lin(a, b)}의 그래프가 점 (${midMn(p)}, k)를 지날 때, k의 값은?', a * p + b,
              'x = ${midMn(p)}${_eul(midMn(p))} 넣으면 y = ${midMn(a * p + b)}');
        case 2:
          final m = _nz(r, 6), p = rnd(r, -4, 4);
          final q = a * p + b + m;
          return intQ('일차함수 y = ${_lin(a, b)}의 그래프를 y축의 방향으로 k만큼 평행이동한 그래프가 점 ${_pt(p, q)}${_eul(midMn(q))} 지날 때, k의 값은?', m,
              '평행이동한 식은 y = ${_lin(a, b)} + k. 점을 넣으면 ${midMn(q)} = ${midMn(a * p + b)} + k, k = ${midMn(m)}');
        default:
          while (true) {
            final p = rnd(r, -4, 4), q = a * p + b;
            bool on((int, int) t) => a * t.$1 + b == t.$2;
            final cands = [(p, q + 1), (-p, q), (p + 1, q), (q, p), (p, -q)].where((t) => !on(t)).map((t) => _pt(t.$1, t.$2));
            final w = _wrongs(_pt(p, q), cands);
            if (w == null) continue;
            return midChoiceQ(r, '다음 중 일차함수 y = ${_lin(a, b)}의 그래프 위에 있는 점은?', _pt(p, q), w,
                'x 좌표를 식에 넣었을 때 y 좌표가 나오는 점이 그래프 위의 점이에요: x = ${midMn(p)}이면 y = ${midMn(q)}');
          }
      }
    }),
  ],
);

// ───────────────────────── 2. 일차함수의 그래프 ─────────────────────────

final ElemTree _m2Lin2 = manuscriptTree(
  id: '중2-일차함수-02',
  title: '일차함수의 그래프',
  codes: const ['9수02-15', '9수02-16'],
  summary: '그래프가 x축과 만나는 점의 x좌표가 x절편, y축과 만나는 점의 y좌표가 y절편이에요. 기울기는 (y의 값의 증가량) ÷ (x의 값의 증가량)이고, a > 0이면 오른쪽 위로, a < 0이면 오른쪽 아래로 향해요.',
  legacy: const ['M-FN-04', 'M-FN-06', 'M-FN-07', 'M-FN-08', 'M-FN-10'],
  stages: [
    stage('중2-일차함수-02', 'compute', _c, 'x절편 · y절편 · 증가량', 14, 'M2-LIN-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          if (i % 8 == 4) {
            // x절편이 기약분수(분모 2~4)인 일차함수.
            while (true) {
              final a = _nz(r, 4, lo: 2), b = _nz(r, 9);
              if (b % a == 0) continue;
              return frQ('일차함수 ${_fn(a, 1, b)}의 그래프의 x절편은?', -b, a,
                  'y = 0을 넣으면 0 = ${_lin(a, b)}, x = ${midFr(-b, a)}');
            }
          }
          final a = _nz(r, 4), x0 = _nz(r, 6);
          final b = -a * x0;
          return intQ('일차함수 ${_fn(a, 1, b)}의 그래프의 x절편은?', x0,
              'y = 0을 넣으면 0 = ${_lin(a, b)}, x = ${midMn(x0)}');
        case 1:
          final m = _nz(r, 6), n = _nz(r, 6);
          final which = (i ~/ 4) % 3;
          final eq = _fn(-n, m, n);
          return intQ('일차함수 $eq의 그래프의 ${['x절편은', 'y절편은', 'x절편과 y절편의 합은'][which]}?', [m, n, m + n][which],
              'y절편은 상수항 ${midMn(n)}, y = 0을 넣어 풀면 x절편은 ${midMn(m)}');
        case 2:
          while (true) {
            final m = _nz(r, 4), n = _nz(r, 4);
            final askX = r.nextBool();
            return intQ('그래프가 다음과 같은 일차함수의 ${askX ? 'x절편' : 'y절편'}은?', askX ? m : n,
                '그래프가 x축과 만나는 점의 x좌표가 x절편(${midMn(m)}), y축과 만나는 점의 y좌표가 y절편(${midMn(n)})이에요.',
                figure: ElemPlaneFigure(range: 5, lines: [(-n / m, n.toDouble())]));
          }
        default:
          final a = _nz(r, 5), b = rnd(r, -6, 6);
          if (r.nextBool()) {
            final d = rnd(r, 2, 5);
            return intQ('일차함수 y = ${_lin(a, b)}에서 x의 값이 $d만큼 증가할 때, y의 값의 증가량은?', a * d,
                '(y의 값의 증가량) = (기울기) × (x의 값의 증가량) = ${midMn(a)} × $d = ${midMn(a * d)}');
          }
          final p = rnd(r, -4, 2), q = p + rnd(r, 2, 5);
          return intQ('일차함수 y = ${_lin(a, b)}에서 x의 값이 ${midMn(p)}에서 ${midMn(q)}까지 증가할 때, y의 값의 증가량은?', a * (q - p),
              'x의 값의 증가량은 ${midMn(q)} − ${_pa(p)} = ${q - p}, y의 값의 증가량은 ${midMn(a)} × ${q - p} = ${midMn(a * (q - p))}');
      }
    }),
    stage('중2-일차함수-02', 'compute2', _c, '기울기 · 그래프의 성질', 18, 'M2-LIN-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final x1 = rnd(r, -4, 4), y1 = rnd(r, -5, 5), x2 = rnd(r, -4, 4), y2 = rnd(r, -5, 5);
            if (x1 == x2 || y1 == y2) continue;
            final second = _pt(x2, y2);
            return frQ('두 점 ${_pt(x1, y1)}, $second${_eul(midMn(y2))} 지나는 일차함수의 그래프의 기울기는?', y2 - y1, x2 - x1,
                '(y의 값의 증가량) ÷ (x의 값의 증가량) = (${midMn(y2)} − ${_pa(y1)}) ÷ (${midMn(x2)} − ${_pa(x1)}) = ${midFr(y2 - y1, x2 - x1)}');
          }
        case 1:
          final (n, d, b) = _rndSlope(r);
          return frQ('그래프가 다음과 같은 일차함수의 기울기는?', n, d,
              '점 A에서 점 B까지 x는 $d만큼, y는 ${midMn(n)}만큼 변해요. 기울기는 ${midFr(n, d)}',
              figure: _graph(n, d, b));
        case 2:
          while (true) {
            final a = _nz(r, 4), b = _nz(r, 6);
            final p = rnd(r, -3, 3);
            final x0ok = b % a == 0;
            final eq = 'y = ${_lin(a, b)}';
            String stmt(bool truth) {
              final kind = r.nextInt(5);
              switch (kind) {
                case 0:
                  return (a > 0) == truth ? '오른쪽 위로 향하는 직선이에요.' : '오른쪽 아래로 향하는 직선이에요.';
                case 1:
                  final v = truth ? b : -b;
                  return 'y절편은 ${midMn(v)}${_yo(midMn(v))}.';
                case 2:
                  if (!x0ok) return stmt(truth);
                  final v = truth ? -b ~/ a : b ~/ a;
                  if (!truth && v == -b ~/ a) return stmt(truth);
                  return 'x절편은 ${midMn(v)}${_yo(midMn(v))}.';
                case 3:
                  final q = truth ? a * p + b : a * p + b + _nz(r, 2);
                  return '점 ${_pt(p, q)}${_eul(midMn(q))} 지나요.';
                default:
                  final c = truth ? b + _nz(r, 3) : b + _nz(r, 3);
                  final s = truth ? a : -a;
                  return '일차함수 y = ${_lin(s, c)}의 그래프와 평행해요.';
              }
            }

            final ans = stmt(true);
            final wr = <String>{
              a > 0 ? '오른쪽 아래로 향하는 직선이에요.' : '오른쪽 위로 향하는 직선이에요.',
              'y절편은 ${midMn(b == 0 ? 1 : -b)}${_yo(midMn(b == 0 ? 1 : -b))}.',
              '점 ${_pt(0, b + (b >= 0 ? 1 : -1))}${_eul(midMn(b + (b >= 0 ? 1 : -1)))} 지나요.',
              '일차함수 y = ${_lin(-a, b)}의 그래프와 평행해요.',
              '기울기는 ${midMn(-a)}${_yo(midMn(-a))}.',
            };
            var guard = 0;
            while (wr.length < 5 && guard++ < 40) {
              wr.add(stmt(false));
            }
            wr.remove(ans);
            final w = _wrongs(ans, wr);
            if (w == null) continue;
            return midChoiceQ(r, '일차함수 $eq의 그래프에 대한 설명으로 옳은 것은?', ans, w,
                '기울기 ${midMn(a)}, y절편 ${midMn(b)}로 하나씩 확인해요. 옳은 것은 「$ans」');
          }
        default:
          final a = _nz(r, 4), b = _nz(r, 6);
          final miss = a > 0 ? (b > 0 ? 4 : 2) : (b > 0 ? 3 : 1);
          final w = [for (var q = 1; q <= 4; q++) if (q != miss) '제$q사분면', '없다']..shuffle(r);
          return midChoiceQ(r, '일차함수 y = ${_lin(a, b)}의 그래프가 지나지 않는 사분면은?', '제$miss사분면', w,
              '기울기가 ${a > 0 ? '양수라 오른쪽 위로' : '음수라 오른쪽 아래로'} 향하고 y절편이 ${b > 0 ? '양수' : '음수'}예요. 그래서 제$miss사분면을 지나지 않아요.');
      }
    }),
  ],
);

// ───────────────────────── 3. 일차함수의 식 구하기와 활용 ─────────────────────────

/// 식 고르기 보기: 정답 식과 기울기 · y절편을 틀린 식.
List<String>? _fnWrongs(String ans, int n, int d, int b) => _wrongs(ans, [
      _fn(n, d, -b),
      _fn(-n, d, b),
      if (d == 1 && b != 0 && b != n) _fn(b, 1, n),
      _fn(n, d, b + 1),
      _fn(n, d, b - 1),
      _fn(-n, d, -b),
      _fn(n + d, d, b),
    ]);

final ElemTree _m2Lin3 = manuscriptTree(
  id: '중2-일차함수-03',
  title: '일차함수의 식 구하기와 활용',
  codes: const ['9수02-16'],
  summary: '기울기와 y절편을 알면 y = ax + b로 바로 쓰고, 한 점이나 두 점을 알면 기울기를 먼저 구한 뒤 점을 넣어 b를 구해요. 변하는 두 양 사이의 관계를 일차함수로 나타내 문제를 풀어요.',
  legacy: const ['M-FN-09', 'M-FN-11', 'M-FN-33', 'M-FN-36'],
  stages: [
    stage('중2-일차함수-03', 'compute', _c, '일차함수의 식 구하기', 18, 'M2-LIN-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final (n, d, _) = _rndSlope(r);
            final b = _nz(r, 6);
            final ans = _fn(n, d, b);
            final w = _fnWrongs(ans, n, d, b);
            if (w == null) continue;
            return midChoiceQ(r, '기울기가 ${midFr(n, d)}이고 y절편이 ${midMn(b)}인 직선을 그래프로 하는 일차함수의 식은?', ans, w,
                'y = ax + b에서 a는 기울기, b는 y절편이에요: $ans');
          }
        case 1:
          while (true) {
            final a = _nz(r, 4), p = _nz(r, 4), q = rnd(r, -6, 6);
            final b = q - a * p;
            final ans = _fn(a, 1, b);
            final w = _fnWrongs(ans, a, 1, b);
            if (w == null) continue;
            return midChoiceQ(r, '기울기가 ${midMn(a)}이고 점 ${_pt(p, q)}${_eul(midMn(q))} 지나는 직선을 그래프로 하는 일차함수의 식은?', ans, w,
                'y = ${_term(a, 'x')} + b에 점을 넣으면 ${midMn(q)} = ${midMn(a * p)} + b, b = ${midMn(b)}');
          }
        case 2:
          while (true) {
            final a = _nz(r, 3), b = rnd(r, -5, 5), x1 = rnd(r, -3, 3), x2 = rnd(r, -3, 3);
            if (x1 == x2) continue;
            final y1 = a * x1 + b, y2 = a * x2 + b;
            final ans = _fn(a, 1, b);
            final w = _fnWrongs(ans, a, 1, b);
            if (w == null) continue;
            return midChoiceQ(r, '두 점 ${_pt(x1, y1)}, ${_pt(x2, y2)}${_eul(midMn(y2))} 지나는 직선을 그래프로 하는 일차함수의 식은?', ans, w,
                '기울기는 (${midMn(y2)} − ${_pa(y1)}) ÷ (${midMn(x2)} − ${_pa(x1)}) = ${midMn(a)}. 한 점을 넣으면 y절편 ${midMn(b)}');
          }
        default:
          while (true) {
            final m = _nz(r, 6), n = _nz(r, 6);
            final ans = _fn(-n, m, n);
            final g = _gcd(n, m);
            var sn = -n ~/ g, sd = m ~/ g;
            if (sd < 0) {
              sn = -sn;
              sd = -sd;
            }
            final w = _fnWrongs(ans, sn, sd, n);
            if (w == null) continue;
            return midChoiceQ(r, 'x절편이 ${midMn(m)}, y절편이 ${midMn(n)}인 직선을 그래프로 하는 일차함수의 식은?', ans, w,
                '두 점 ${_pt(m, 0)}, ${_pt(0, n)}${_eul(midMn(n))} 지나니 기울기는 ${midFr(-n, m)}, y절편은 ${midMn(n)}');
          }
      }
    }),
    stage('중2-일차함수-03', 'compute2', _c, '일차함수의 활용 · 그래프와 식', 22, 'M2-LIN-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final l = rnd(r, 8, 20), u = _pick<int>(r, const [5, 10, 20]), k = rnd(r, 1, 3), t = rnd(r, 2, 8);
          return numQ('길이가 $l cm인 용수철에 추를 달면 추의 무게 $u g마다 용수철이 $k cm씩 늘어나요. 무게가 ${u * t} g인 추를 달면 용수철의 길이는 몇 cm일까요?', l + k * t,
              '추의 무게를 x, 용수철의 길이를 y라 하면 y = ${_slopeX(k, u)} + $l. x = ${u * t}이면 y = ${l + k * t}');
        case 1:
          final rate = rnd(r, 2, 6), t = rnd(r, 3, 12), left = rate * rnd(r, 1, 10);
          final v = left + rate * t;
          return numQ('물이 $v L 들어 있는 물통에서 1분에 $rate L씩 물이 빠져나가요. 물을 빼기 시작한 지 몇 분 후에 남은 물의 양이 $left L가 될까요?', t,
              'x분 후 남은 물의 양을 y라 하면 y = $v − ${_term(rate, 'x')}. y = $left이면 ${_term(rate, 'x')} = ${v - left}, x = $t');
        case 2:
          final temp = rnd(r, 10, 25), k = rnd(r, 2, 6);
          final ans = 'y = ${_lin(k, temp)}';
          final w = ['y = ${_lin(temp, k)}', 'y = ${_lin(k, -temp)}', 'y = ${_lin(-k, temp)}', 'y = ${_lin(-k, -temp)}']..shuffle(r);
          return midChoiceQ(r, '처음 온도가 $temp°C인 물을 데우면 1분에 $k°C씩 온도가 올라가요. 데우기 시작한 지 x분 후의 물의 온도를 y°C라 할 때, x와 y 사이의 관계식은?',
              ans, w, '1분에 $k°C씩 오르니 x분 동안 ${_term(k, 'x')}만큼 올라요: $ans');
        default:
          while (true) {
            final (n, d, b) = _rndSlope(r);
            final ans = _fn(n, d, b);
            final w = _fnWrongs(ans, n, d, b);
            if (w == null) continue;
            return midChoiceQ(r, '그래프가 다음과 같은 일차함수의 식은?', ans, w,
                'y절편은 점 A의 y좌표 ${midMn(b)}, 기울기는 A에서 B까지 ${midMn(n)} ÷ $d = ${midFr(n, d)}. 그래서 $ans',
                figure: _graph(n, d, b));
          }
      }
    }),
  ],
);

final ElemTree _m2LinApplied = appliedTree(
  id: '중2-일차함수-응용',
  title: '일차함수 응용·심화',
  codes: const ['9수02-15', '9수02-16'],
  summary: '그래프가 지나는 점으로 계수를 찾고, 평행한 직선의 식, 좌표축과 만드는 삼각형의 넓이를 구해요.',
  legacy: const ['M-FN-37', 'M-FN-40', 'M-FN-41'],
  remember: 'y = ax + b에서 a는 기울기, b는 y절편',
  core: '평행한 두 직선은 기울기가 같고 y절편이 다르다',
  typePrefix: 'M2-LINX',
  titles: const ['□ 안의 기울기', '평행한 직선의 식', '좌표축과 만드는 삼각형', '넓이 · 한 직선 위의 세 점', '시간 단축 도전'],
  blank: (r, i) {
    final a = _nz(r, 5), b = _nz(r, 6), p = _nz(r, 4);
    final q = a * p + b;
    return intQ('일차함수 y = □x ${b < 0 ? '−' : '+'} ${b.abs()}의 그래프가 점 ${_pt(p, q)}${_eul(midMn(q))} 지날 때, □에 알맞은 수는?', a,
        '점을 넣으면 ${midMn(q)} = □ × ${_pa(p)} ${b < 0 ? '−' : '+'} ${b.abs()}, □ × ${_pa(p)} = ${midMn(q - b)}, □ = ${midMn(a)}');
  },
  reverse: (r, i) {
    while (true) {
      final m = _nz(r, 4), c = rnd(r, -6, 6), p = _nz(r, 4), q = rnd(r, -8, 8);
      final b = q - m * p;
      if (b == c) continue;
      return intQ('일차함수 y = ax + b의 그래프가 일차함수 y = ${_lin(m, c)}의 그래프와 평행하고 점 ${_pt(p, q)}${_eul(midMn(q))} 지날 때, 상수 b의 값은?', b,
          '평행하면 기울기가 같아 a = ${midMn(m)}. 점을 넣으면 ${midMn(q)} = ${midMn(m * p)} + b, b = ${midMn(b)}');
    }
  },
  mix: (r, i) {
    while (true) {
      final m = _nz(r, 6), n = _nz(r, 6);
      if ((m * n).abs() % 2 != 0) continue;
      return numQ('일차함수 ${_fn(-n, m, n)}의 그래프와 x축, y축으로 둘러싸인 삼각형의 넓이는?', (m * n).abs() ~/ 2,
          'x절편 ${midMn(m)}, y절편 ${midMn(n)}. 넓이는 {1/2} × ${m.abs()} × ${n.abs()} = ${(m * n).abs() ~/ 2}');
    }
  },
  twoStep: (r, i) {
    if (i.isEven) {
      while (true) {
        final n = rnd(r, 2, 8), x0 = rnd(r, 2, 8);
        if ((n * x0) % 2 != 0) continue;
        final s = n * x0 ~/ 2;
        return numQ('일차함수 y = ax + $n의 그래프와 x축, y축으로 둘러싸인 삼각형의 넓이가 $s이고 x절편이 양수일 때, 이 그래프의 x절편은?', x0,
            '{1/2} × (x절편) × $n = $s이니 x절편은 ${2 * s} ÷ $n = $x0');
      }
    }
    while (true) {
      final a = _nz(r, 3), b = rnd(r, -4, 4), x1 = rnd(r, -3, 3), x2 = rnd(r, -3, 3), x3 = rnd(r, -4, 4);
      if ({x1, x2, x3}.length < 3) continue;
      final k = a * x3 + b;
      return intQ('세 점 ${_pt(x1, a * x1 + b)}, ${_pt(x2, a * x2 + b)}, (${midMn(x3)}, k)가 한 직선 위에 있을 때, k의 값은?', k,
          '앞의 두 점으로 기울기 ${midMn(a)}${_eul(midMn(a))} 구하고, 셋째 점까지의 기울기도 같아야 해요. 직선의 식은 y = ${_lin(a, b)}, k = ${midMn(k)}');
    }
  },
  speed: (r, i) {
    final a = _nz(r, 6), b = rnd(r, -9, 9);
    return intQ('일차함수 y = ${_lin(a, b)}의 그래프의 ${i.isEven ? '기울기는' : 'y절편은'}?', i.isEven ? a : b,
        'y = ax + b에서 기울기는 a, y절편은 b예요.');
  },
  speedSeconds: 7,
);

final ElemUnit unitM2Linfn = ElemUnit(
  id: 'm2-linfn',
  grade: 8,
  term: 1,
  title: '일차함수와 그래프',
  achievementCodes: const ['9수02-14', '9수02-15', '9수02-16'],
  trees: [_m2Lin1, _m2Lin2, _m2Lin3],
  applied: _m2LinApplied,
);

// ═════════════════════════ 일차함수와 일차방정식 ═════════════════════════

/// 방정식/좌표 오답은 원문 조건까지 검토한 것만 사용한다.
/// 부족한 보기를 문자열에서 보충하면 다른 정답이나 뜻 없는 보기가 생긴다.
ElemProblem _fneqChoiceQ(
  Random r,
  String prompt,
  String answer,
  Iterable<String> wrong,
  String explanation, {
  ElemFigure? figure,
}) => choiceQ(r, prompt, answer, wrong, explanation, figure: figure, count: 5);

/// 일차방정식 ax + by + c = 0.
String _gen(int a, int b, int c) => '${_lin2(a, b, c)} = 0';

/// 기울기 n1/d1, y절편 n2/d2 인 일차함수 식(해설용, 분수는 쌓는 표기).
String _fnFr(int n1, int d1, int n2, int d2) {
  final x = _slopeX(n1, d1);
  final (cn, cd) = midSimp(n2, d2);
  if (cn == 0) return 'y = $x';
  return 'y = $x ${cn < 0 ? '−' : '+'} ${midFr(cn.abs(), cd)}';
}

/// y = mx + k 를 ax + by = c 꼴로(x의 계수는 양수, m = 0 이면 y = k).
String _eqOfLine(int m, int k) {
  if (m == 0) return 'y = ${midMn(k)}';
  return m > 0 ? _eq(m, -1, -k) : _eq(-m, 1, k);
}

/// 두 직선(그림): 기울기가 다른 정수 기울기 직선 두 개가 격자점 (p, q) 에서 만나고 y절편이 눈금 안.
(int, int, int, int, int, int) _crossing(Random r) {
  while (true) {
    final p = rnd(r, -3, 3), q = rnd(r, -3, 3), m1 = _nz(r, 3), m2 = rnd(r, -3, 3);
    if (m1 == m2) continue;
    final k1 = q - m1 * p, k2 = q - m2 * p;
    if (k1.abs() > 4 || k2.abs() > 4) continue;
    return (p, q, m1, k1, m2, k2);
  }
}

ElemPlaneFigure _twoLines(int m1, int k1, int m2, int k2) =>
    ElemPlaneFigure(range: 5, lines: [(m1.toDouble(), k1.toDouble()), (m2.toDouble(), k2.toDouble())]);

/// 두 점을 지나는 직선의 정수 계수 a x + b y = c (a > 0 또는 a = 0 이면 b > 0, 공약수 없음).
(int, int, int) _through(int x1, int y1, int x2, int y2) {
  var a = y2 - y1, b = x1 - x2;
  var c = a * x1 + b * y1;
  final g = _gcd(_gcd(a, b), c == 0 ? 0 : c);
  final gg = g == 0 ? 1 : g;
  a ~/= gg;
  b ~/= gg;
  c ~/= gg;
  if (a < 0 || (a == 0 && b < 0)) {
    a = -a;
    b = -b;
    c = -c;
  }
  return (a, b, c);
}

// ───────────────────────── 1. 일차방정식의 그래프 ─────────────────────────

final ElemTree _m2Feq1 = manuscriptTree(
  id: '중2-함수방정식-01',
  title: '일차방정식의 그래프',
  codes: const ['9수02-17'],
  summary: 'ax + by + c = 0에서 a와 b가 동시에 0이 아니면 그래프는 직선이에요. a와 b가 모두 0이 아니면 일차함수, a = 0이면 수평선, b = 0이면 수직선이에요.',
  stages: [
    stage('중2-함수방정식-01', 'compute', _c, '일차방정식과 일차함수의 그래프', 14, 'M2-FEQ-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final a = _nz(r, 6), b = _nz(r, 3), c = _nz(r, 9);
            if (_gcd(_gcd(a, b), c) != 1) continue;
            final e = _gen(a, b, c);
            final f = _fnFr(-a, b, -c, b);
            final ask = (i ~/ 4) % 3;
            final what = const ['기울기', 'y절편', 'x절편'][ask];
            final (n, d) = switch (ask) { 0 => (-a, b), 1 => (-c, b), _ => (-c, a) };
            return frQ('일차방정식 $e의 그래프의 $what${what == 'x절편' || what == 'y절편' ? '은' : '는'}?', n, d,
                'y에 대하여 풀면 $f${ask == 2 ? '. y = 0을 넣으면 x = ${midFr(n, d)}' : ''}');
          }
        case 1:
          while (true) {
            final a = _nz(r, 6), b = _nz(r, 3), c = _nz(r, 9);
            if (_gcd(_gcd(a, b), c) != 1 || b.abs() == 1 && a.abs() == 1) continue;
            final e = _gen(a, b, c);
            final ans = _fnFr(-a, b, -c, b);
            final w = _wrongs(ans, [_fnFr(a, b, -c, b), _fnFr(-a, b, c, b), _fnFr(-b, a, -c, a), _fnFr(a, b, c, b)]..shuffle(r));
            if (w == null) continue;
            return _fneqChoiceQ(r, '일차방정식 $e${_eul(e)} y에 대하여 풀면?', ans, w,
                'y항만 남기고 나머지를 이항한 뒤 y의 계수로 나눠요. 정답은 $ans');
          }
        case 2:
          while (true) {
            final a = _nz(r, 5), b = _nz(r, 4), p = _nz(r, 4), q = rnd(r, -4, 4);
            final c = -(a * p + b * q);
            if (c == 0) continue;
            final e = 'ax ${b < 0 ? '−' : '+'} ${_term(b.abs(), 'y')} ${c < 0 ? '−' : '+'} ${c.abs()} = 0';
            return intQ('일차방정식 $e의 그래프가 점 ${_pt(p, q)}${_eul(midMn(q))} 지날 때, 상수 a의 값은?', a,
                'x = ${midMn(p)}, y = ${midMn(q)}${_eul(midMn(q))} 넣으면 ${_term(p, 'a')} ${b * q + c < 0 ? '−' : '+'} ${(b * q + c).abs()} = 0, a = ${midMn(a)}');
          }
        default:
          while (true) {
            final a = _nz(r, 4), b = _nz(r, 4), x = rnd(r, -4, 4), y = rnd(r, -4, 4);
            final c = a * x + b * y;
            final e = _eq(a, b, c);
            bool on((int, int) p) => a * p.$1 + b * p.$2 == c;
            final cands = [
              (y, x),
              (x + 1, y),
              (x, y + 1),
              (-x, y),
              (x, -y),
              (x - 1, y + 1),
              (x - 1, y),
              (x, y - 1),
            ].where((p) => !on(p)).map((p) => _pt(p.$1, p.$2));
            final w = _wrongs(_pt(x, y), cands);
            if (w == null) continue;
            return _fneqChoiceQ(r, '다음 중 일차방정식 $e의 그래프 위에 있는 점은?', _pt(x, y), w,
                '점의 좌표를 넣어 등식이 참이면 그래프 위의 점이에요. 정답은 ${_pt(x, y)}');
          }
      }
    }),
    stage('중2-함수방정식-01', 'compute2', _c, '좌표축에 평행한 직선', 14, 'M2-FEQ-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final p = _nz(r, 6), q = _nz(r, 6);
            if (p == q) continue;
            final yAxis = (i ~/ 4).isEven;
            final ans = yAxis ? 'x = ${midMn(p)}' : 'y = ${midMn(q)}';
            final w = _wrongs(ans, ['x = ${midMn(p)}', 'y = ${midMn(q)}', 'x = ${midMn(q)}', 'y = ${midMn(p)}']..shuffle(r));
            if (w == null) continue;
            return _fneqChoiceQ(r, '점 ${_pt(p, q)}${_eul(midMn(q))} 지나고 ${yAxis ? 'y축' : 'x축'}에 평행한 직선의 방정식은?', ans, w,
                yAxis ? 'y축에 평행한 직선 위의 점은 x좌표가 모두 ${midMn(p)}${_yo(midMn(p))}. 그래서 $ans' : 'x축에 평행한 직선 위의 점은 y좌표가 모두 ${midMn(q)}${_yo(midMn(q))}. 그래서 $ans');
          }
        case 1:
          while (true) {
            final k = rnd(r, 2, 5), v = _nz(r, 5);
            final onX = r.nextBool();
            final e = onX ? '${k}x ${k * v < 0 ? '+' : '−'} ${(k * v).abs()} = 0' : '${k}y ${k * v < 0 ? '+' : '−'} ${(k * v).abs()} = 0';
            String describe(int x, int y, {required bool vertical}) =>
                '점 ${_pt(x, y)}${_eul(midMn(y))} 지나고 ${vertical ? 'y축' : 'x축'}에 평행한 직선';
            final vx = describe(v, 0, vertical: true);
            final vy = describe(0, v, vertical: false);
            final ans = onX ? vx : vy;
            // x = v 또는 y = v를 빼고 서로 다른 네 직선만 보기로 낸다.
            final w = [
              onX ? vy : vx,
              describe(v, 0, vertical: false), // y = 0
              describe(0, v, vertical: true), // x = 0
              onX ? describe(-v, 0, vertical: true) : describe(0, -v, vertical: false),
            ];
            return _fneqChoiceQ(r, '일차방정식 $e의 그래프는?', ans, w,
                '정리하면 ${onX ? 'x' : 'y'} = ${midMn(v)}이에요. ${onX ? 'x좌표가 늘 같으니 y축' : 'y좌표가 늘 같으니 x축'}에 평행한 직선이에요.');
          }
        case 2:
          if ((i ~/ 4).isOdd) {
            final v = _nz(r, 4);
            final vert = r.nextBool();
            final ans = vert ? 'x = ${midMn(v)}' : 'y = ${midMn(v)}';
            final w = [vert ? 'y = ${midMn(v)}' : 'x = ${midMn(v)}', vert ? 'x = ${midMn(-v)}' : 'y = ${midMn(-v)}'];
            return _fneqChoiceQ(r, '그림의 직선을 그래프로 하는 일차방정식은?', ans, w,
                vert ? '직선 위의 점은 x좌표가 모두 ${midMn(v)}${_yo(midMn(v))}. 그래서 $ans' : '직선 위의 점은 y좌표가 모두 ${midMn(v)}${_yo(midMn(v))}. 그래서 $ans',
                figure: ElemPlaneFigure(range: 5, lines: vert ? const [] : [(0, v.toDouble())], verticals: vert ? [v.toDouble()] : const []));
          }
          while (true) {
            final p = _nz(r, 6), q1 = rnd(r, -6, 6), q2 = rnd(r, -6, 6);
            if (q1 == q2 || p == q1 || p == q2) continue;
            final vert = r.nextBool();
            final (a1, b1, a2, b2) = vert ? (p, q1, p, q2) : (q1, p, q2, p);
            final ans = vert ? 'x = ${midMn(p)}' : 'y = ${midMn(p)}';
            final w = _wrongs(ans, [vert ? 'y = ${midMn(p)}' : 'x = ${midMn(p)}', vert ? 'y = ${midMn(q1)}' : 'x = ${midMn(q1)}', vert ? 'x = ${midMn(q2)}' : 'y = ${midMn(q2)}']..shuffle(r));
            if (w == null) continue;
            return _fneqChoiceQ(r, '두 점 ${_pt(a1, b1)}, ${_pt(a2, b2)}${_eul(midMn(b2))} 지나는 직선의 방정식은?', ans, w,
                vert ? '두 점의 x좌표가 ${euro(midMn(p))} 같아서 y축에 평행한 직선 $ans' : '두 점의 y좌표가 ${euro(midMn(p))} 같아서 x축에 평행한 직선 $ans');
          }
        default:
          while (true) {
            final x1 = rnd(r, -5, 2), x2 = rnd(r, 1, 6), y1 = rnd(r, -5, 2), y2 = rnd(r, 1, 6);
            if (x1 >= x2 || y1 >= y2) continue;
            final s = (x2 - x1) * (y2 - y1);
            return numQ('네 직선 x = ${midMn(x1)}, x = ${midMn(x2)}, y = ${midMn(y1)}, y = ${midMn(y2)}로 둘러싸인 도형의 넓이는?', s,
                '가로는 ${midMn(x2)} − ${_pa(x1)} = ${x2 - x1}, 세로는 ${midMn(y2)} − ${_pa(y1)} = ${y2 - y1}인 직사각형이라서 넓이는 ${x2 - x1} × ${y2 - y1} = $s');
          }
      }
    }),
  ],
);

// ───────────────────────── 2. 연립방정식의 해와 그래프 ─────────────────────────

final ElemTree _m2Feq2 = manuscriptTree(
  id: '중2-함수방정식-02',
  title: '연립방정식의 해와 그래프',
  codes: const ['9수02-18'],
  summary: '연립방정식의 해는 두 일차방정식의 그래프의 교점의 좌표와 같아요. 교점의 좌표를 알면 식에 넣어 상수를 구할 수 있어요.',
  legacy: const ['M-FN-35'],
  stages: [
    stage('중2-함수방정식-02', 'compute', _c, '교점과 연립방정식의 해', 16, 'M2-FEQ-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final x = rnd(r, -4, 4), y = rnd(r, -4, 4);
            final (a, b, c, d) = _coefs(r, hi: 4);
            final e1 = _eq(a, b, a * x + b * y), e2 = _eq(c, d, c * x + d * y);
            bool both((int, int) p) => a * p.$1 + b * p.$2 == a * x + b * y && c * p.$1 + d * p.$2 == c * x + d * y;
            final cands = [(y, x), (-x, y), (x, -y), (x + 1, y - 1)].where((p) => !both(p)).map((p) => _pt(p.$1, p.$2));
            final w = _wrongs(_pt(x, y), cands);
            if (w == null) continue;
            return _fneqChoiceQ(r, '두 일차방정식 ${_sys(e1, e2)}의 그래프의 교점의 좌표는?', _pt(x, y), w,
                '교점의 좌표는 연립방정식의 해와 같아요. 풀면 x = ${midMn(x)}, y = ${midMn(y)}, 교점은 ${_pt(x, y)}');
          }
        case 1:
          while (true) {
            final (p, q, m1, k1, m2, k2) = _crossing(r);
            final e1 = _eqOfLine(m1, k1), e2 = _eqOfLine(m2, k2);
            final ans = _solXY(p, q);
            final w = _wrongs(ans, [_solXY(q, p), _solXY(-p, q), _solXY(p, -q), _solXY(p + 1, q)]..shuffle(r));
            if (w == null) continue;
            return _fneqChoiceQ(r, '그림은 두 일차방정식 ${_sys(e1, e2)}의 그래프예요. 두 식으로 이루어진 연립방정식의 해는?', ans, w,
                '두 직선은 점 ${_pt(p, q)}에서 만나요. 그래서 연립방정식의 해는 $ans',
                figure: _twoLines(m1, k1, m2, k2));
          }
        case 2:
          while (true) {
            final p = _nz(r, 4), q = _nz(r, 4), a = _nz(r, 4), b = _nz(r, 4);
            final m = a * p - q, n = p + b * q;
            final e1 = 'ax − y = ${midMn(m)}', e2 = 'x + by = ${midMn(n)}';
            return intQ('두 일차방정식 ${_sys(e1, e2)}의 그래프의 교점의 좌표가 ${_pt(p, q)}일 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
                'x = ${midMn(p)}, y = ${midMn(q)}${_eul(midMn(q))} 넣으면 ${_term(p, 'a')} ${q < 0 ? '+' : '−'} ${q.abs()} = ${midMn(m)}에서 a = ${midMn(a)}, ${midMn(p)} ${q < 0 ? '−' : '+'} ${_term(q.abs(), 'b')} = ${midMn(n)}에서 b = ${midMn(b)}');
          }
        default:
          while (true) {
            final p = rnd(r, -5, 5), q = rnd(r, -6, 6), m1 = _nz(r, 4), m2 = _nz(r, 4);
            if (m1 == m2) continue;
            final k1 = q - m1 * p, k2 = q - m2 * p;
            if (k1.abs() > 12 || k2.abs() > 12) continue;
            final askX = (i ~/ 4).isEven;
            return intQ('두 일차함수 y = ${_lin(m1, k1)}, y = ${_lin(m2, k2)}의 그래프의 교점의 ${askX ? 'x좌표는' : 'y좌표는'}?', askX ? p : q,
                '${_lin(m1, k1)} = ${_lin(m2, k2)}${_eul(_lin(m2, k2))} 풀면 x = ${midMn(p)}, 그때 y = ${midMn(q)}');
          }
      }
    }),
    stage('중2-함수방정식-02', 'compute2', _c, '교점을 지나는 직선', 16, 'M2-FEQ-02-C2', (r, i) {
      final x = _nz(r, 4), y = _nz(r, 4);
      switch (i % 4) {
        case 0:
          while (true) {
            final (a, b, c, d) = _coefs(r, hi: 4);
            final x = _nz(r, 4), y = _nz(r, 4);
            if (x == y) continue;
            final yAxis = (i ~/ 4).isEven;
            final ans = yAxis ? 'x = ${midMn(x)}' : 'y = ${midMn(y)}';
            final w = _wrongs(ans, ['x = ${midMn(y)}', 'y = ${midMn(x)}', 'x = ${midMn(x)}', 'y = ${midMn(y)}']..shuffle(r));
            if (w == null) continue;
            return _fneqChoiceQ(r, '두 일차방정식 ${_sys(_eq(a, b, a * x + b * y), _eq(c, d, c * x + d * y))}의 그래프의 교점을 지나고 ${yAxis ? 'y축' : 'x축'}에 평행한 직선의 방정식은?', ans, w,
                '교점은 ${_pt(x, y)}이에요. ${yAxis ? 'y축에 평행하면 x좌표가 같아서' : 'x축에 평행하면 y좌표가 같아서'} $ans');
          }
        case 1:
          final (a, b, c, d) = _coefs(r, hi: 4);
          final m = _nz(r, 4);
          final k = y - m * x;
          return intQ('두 일차방정식 ${_sys(_eq(a, b, a * x + b * y), _eq(c, d, c * x + d * y))}의 그래프의 교점을 지나고 기울기가 ${midMn(m)}인 직선의 y절편은?', k,
              '교점은 ${_pt(x, y)}이에요. y = ${_term(m, 'x')} + b에 넣으면 ${midMn(y)} = ${midMn(m * x)} + b, b = ${midMn(k)}');
        case 2:
          while (true) {
            final a1 = _nz(r, 4), b1 = _nz(r, 3), a = _nz(r, 5);
            final c1 = a1 * x + b1 * y, c = a * x + y;
            if (a1 == a * b1) continue;
            final e2 = 'ax + y = ${midMn(c)}';
            return intQ('두 일차방정식 ${_sys(_eq(a1, b1, c1), e2)}의 그래프의 교점의 x좌표가 ${midMn(x)}일 때, 상수 a의 값은?', a,
                '첫째 식에 x = ${midMn(x)}${_eul(midMn(x))} 넣으면 y = ${midMn(y)}. 둘째 식에 넣으면 ${_term(x, 'a')} ${y < 0 ? '−' : '+'} ${y.abs()} = ${midMn(c)}, a = ${midMn(a)}');
          }
        default:
          final (a, b, c, d) = _coefs(r, hi: 4);
          return frQ('두 일차방정식 ${_sys(_eq(a, b, a * x + b * y), _eq(c, d, c * x + d * y))}의 그래프의 교점과 원점을 지나는 직선의 기울기는?', y, x,
              '교점은 ${_pt(x, y)}이에요. 원점과 이으면 기울기는 (y의 값의 증가량) ÷ (x의 값의 증가량) = ${midMn(y)} ÷ ${_pa(x)} = ${midFr(y, x)}');
      }
    }),
  ],
);

// ───────────────────────── 3. 해의 개수와 두 그래프의 위치 ─────────────────────────

const String _one = '해가 한 쌍뿐이다', _none = '해가 없다', _many = '해가 무수히 많다';

final ElemTree _m2Feq3 = manuscriptTree(
  id: '중2-함수방정식-03',
  title: '해의 개수와 두 그래프의 위치',
  codes: const ['9수02-18'],
  summary: '두 그래프가 한 점에서 만나면 해가 한 쌍, 평행하면 해가 없고, 일치하면 해가 무수히 많아요.',
  stages: [
    stage('중2-함수방정식-03', 'compute', _c, '한 점 · 평행 · 일치', 16, 'M2-FEQ-03-C', (r, i) {
      // 0: 한 점, 1: 평행, 2: 일치
      final kind = (i ~/ 4 + i) % 3;
      (String, String) pair() {
        while (true) {
          final a = _nz(r, 4), b = _nz(r, 4), c = rnd(r, -6, 6), k = _pick<int>(r, const [2, 3, -2, -1, -3]);
          if (_gcd(_gcd(a, b), c) != 1) continue;
          switch (kind) {
            case 0:
              final c2 = _nz(r, 4), d2 = _nz(r, 4), e2 = rnd(r, -6, 6);
              if (a * d2 - b * c2 == 0) continue;
              return (_eq(a, b, c), _eq(c2, d2, e2));
            case 1:
              final c2 = k * c + _nz(r, 3);
              return (_eq(a, b, c), _eq(k * a, k * b, c2));
            default:
              return (_eq(a, b, c), _eq(k * a, k * b, k * c));
          }
        }
      }

      switch (i % 4) {
        case 0:
        case 1:
          final (e1, e2) = pair();
          const pos = ['한 점에서 만난다', '평행하다', '일치한다'];
          return choiceQ(r, '두 일차방정식 ${_sys(e1, e2)}의 그래프의 위치 관계는?', pos[kind], [for (var t = 0; t < 3; t++) if (t != kind) pos[t]],
              const ['기울기가 달라서 한 점에서 만나요.', '기울기는 같고 y절편이 달라서 평행해요.', '기울기와 y절편이 모두 같아서 일치해요.'][kind]);
        case 2:
          final (e1, e2) = pair();
          const sol = [_one, _none, _many];
          return choiceQ(r, '연립방정식 ${_sys(e1, e2)}의 해에 대한 설명으로 옳은 것은?', sol[kind], [for (var t = 0; t < 3; t++) if (t != kind) sol[t]],
              const ['두 그래프가 한 점에서 만나서 해가 한 쌍뿐이에요.', 'x, y의 계수의 비는 같고 상수항의 비가 달라서 두 그래프가 평행해요. 해가 없어요.', '계수의 비와 상수항의 비가 모두 같아서 두 그래프가 일치해요. 해가 무수히 많아요.'][kind]);
        default:
          while (true) {
            // 그림: 한 점에서 만나거나 평행한 두 직선(일치는 한 직선으로만 보여서 내지 않는다).
            final m = _nz(r, 2), k1 = rnd(r, -3, 3);
            final par = (i ~/ 4).isEven;
            final m2 = par ? m : rnd(r, -2, 2);
            final k2 = par ? k1 + _nz(r, 3) : rnd(r, -3, 3);
            if (k2.abs() > 4 || (!par && (m2 == m))) continue;
            if (!par) {
              final cx = (k2 - k1) / (m - m2), cy = m * cx + k1;
              if (cx.abs() > 4 || cy.abs() > 4) continue;
            }
            final ans = par ? _none : _one;
            return choiceQ(r, '그림은 두 일차방정식 ${_sys(_eqOfLine(m, k1), _eqOfLine(m2, k2))}의 그래프예요. 이 연립방정식의 해에 대한 설명으로 옳은 것은?', ans, [par ? _one : _none, _many],
                par ? '두 직선이 평행해서 만나지 않아요. 해가 없어요.' : '두 직선이 한 점에서 만나서 해가 한 쌍뿐이에요.',
                figure: _twoLines(m, k1, m2, k2));
          }
      }
    }),
    stage('중2-함수방정식-03', 'compute2', _c, '해가 없거나 무수히 많을 조건', 18, 'M2-FEQ-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final p = _nz(r, 4), q = _nz(r, 4), c1 = _nz(r, 6), k = rnd(r, 2, 3);
            final c2 = k * c1 + _nz(r, 3);
            final e1 = 'ax ${q < 0 ? '−' : '+'} ${_term(q.abs(), 'y')} = ${midMn(c1)}';
            return intQ('두 일차방정식 ${_sys(e1, _eq(k * p, k * q, c2))}의 그래프가 서로 평행할 때, 상수 a의 값은?', p,
                '평행하면 x, y의 계수의 비가 같아요: a : ${midMn(k * p)} = ${midMn(q)} : ${midMn(k * q)}, a = ${midMn(p)}. 상수항의 비는 ${midMn(c1)} : ${midMn(c2)}로 달라요.');
          }
        case 1:
        case 3:
          while (true) {
            final p = _nz(r, 3), q = _nz(r, 4), c = _nz(r, 5), k = _pick<int>(r, const [2, 3, -2]);
            if (_gcd(_gcd(p, q), c) != 1) continue;
            final e2 = 'ax ${k * q < 0 ? '−' : '+'} ${_term((k * q).abs(), 'y')} = b';
            final a = k * p, b = k * c;
            final prod = i % 4 == 3;
            return intQ('연립방정식 ${_sys(_eq(p, q, c), e2)}의 해가 무수히 많을 때, 상수 a, b에 대하여 ${prod ? 'ab' : 'a + b'}의 값은?', prod ? a * b : a + b,
                '해가 무수히 많으면 두 식이 같은 식이에요. 첫째 식에 ${midMn(k)}${_eul(midMn(k))} 곱하면 ${_eq(a, k * q, b)}, a = ${midMn(a)}, b = ${midMn(b)}');
          }
        default:
          while (true) {
            final m = _nz(r, 5), k1 = rnd(r, -6, 6), n = rnd(r, -6, 6);
            if (k1 == 0 || k1 == -n) continue;
            final e2 = '${_term(m, 'x')} − y = ${midMn(n)}';
            return intQ('연립방정식 y = ax ${k1 < 0 ? '−' : '+'} ${k1.abs()}, $e2의 해가 없을 때, 상수 a의 값은?', m,
                '둘째 식을 y에 대하여 풀면 y = ${_lin(m, -n)}. 해가 없으려면 두 그래프가 평행해야 하니 기울기가 같아요. a = ${midMn(m)}');
          }
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m2FeqApplied = appliedTree(
  id: '중2-함수방정식-응용',
  title: '일차함수와 일차방정식 응용·심화',
  codes: const ['9수02-17', '9수02-18'],
  summary: '세 직선이 한 점에서 만날 조건, 두 직선과 좌표축으로 둘러싸인 도형의 넓이를 구해요.',
  legacy: const ['M-FN-39', 'M-FN-42', 'M-FN-31', 'M-FN-32'],
  remember: '두 그래프의 교점의 좌표 = 연립방정식의 해',
  core: '교점을 먼저 구하고, 그 점을 다른 식에 넣는다',
  typePrefix: 'M2-FEQX',
  titles: const ['□ 안의 상수', '세 직선이 한 점에서 만날 때', '두 직선과 x축으로 만든 삼각형', 'y축과 만든 삼각형 · 사각형', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final k = rnd(r, 2, 6), x = _nz(r, 4), y = rnd(r, -5, 5), b = _nz(r, 3);
      final e1 = '□x + y = ${midMn(k * x + y)}';
      final e2 = _eq(1, b, x + b * y);
      if (k == 1 && b == 1) continue;
      return numQ('두 일차방정식 ${_sys(e1, e2)}의 그래프의 교점의 좌표가 ${_pt(x, y)}일 때, □에 알맞은 자연수는?', k,
          '교점의 좌표를 첫째 식에 넣으면 □ × ${_pa(x)} ${y < 0 ? '−' : '+'} ${y.abs()} = ${midMn(k * x + y)}, □ = $k');
    }
  },
  reverse: (r, i) {
    while (true) {
      final x = _nz(r, 4), y = rnd(r, -5, 5), a = _nz(r, 5);
      final (p, q, c, d) = _coefs(r, hi: 4);
      final k = a * x + y;
      if (p == a * q || c == a * d) continue;
      return intQ('세 직선 ${_eq(p, q, p * x + q * y)}, ${_eq(c, d, c * x + d * y)}, ax + y = ${midMn(k)}${_ga(midMn(k))} 한 점에서 만날 때, 상수 a의 값은?', a,
          '앞의 두 직선의 교점 ${_pt(x, y)}${_eul(midMn(y))} 셋째 직선도 지나요. ${_term(x, 'a')} ${y < 0 ? '−' : '+'} ${y.abs()} = ${midMn(k)}, a = ${midMn(a)}');
    }
  },
  mix: (r, i) {
    while (true) {
      final r1 = rnd(r, -6, 0), r2 = rnd(r, 1, 7), p = rnd(r, -4, 5), q = _nz(r, 6);
      if (r1 == r2 || p == r1 || p == r2) continue;
      final s2 = (r2 - r1).abs() * q.abs();
      if (s2.isOdd) continue;
      final (a1, b1, c1) = _through(r1, 0, p, q);
      final (a2, b2, c2) = _through(r2, 0, p, q);
      return numQ('두 일차방정식 ${_sys(_eq(a1, b1, c1), _eq(a2, b2, c2))}의 그래프와 x축으로 둘러싸인 삼각형의 넓이는?', s2 ~/ 2,
          'x절편은 ${midMn(r1)}${_hb(midMn(r1)) ? '과' : '와'} ${midMn(r2)}, 교점은 ${_pt(p, q)}이에요. 밑변은 ${r2 - r1}, 높이는 ${q.abs()}, 넓이는 {1/2} × ${r2 - r1} × ${q.abs()} = ${s2 ~/ 2}');
    }
  },
  twoStep: (r, i) {
    if (i.isEven) {
      while (true) {
        final p = _nz(r, 5), b1 = rnd(r, -6, 6), b2 = rnd(r, -6, 6), m1 = _nz(r, 3);
        if (b1 == b2) continue;
        final q = m1 * p + b1;
        if ((q - b2) % p != 0) continue;
        final m2 = (q - b2) ~/ p;
        if (m2 == 0 || m2 == m1) continue;
        final s2 = (b1 - b2).abs() * p.abs();
        if (s2.isOdd) continue;
        return numQ('두 일차함수 y = ${_lin(m1, b1)}, y = ${_lin(m2, b2)}의 그래프와 y축으로 둘러싸인 삼각형의 넓이는?', s2 ~/ 2,
            'y절편은 ${midMn(b1)}, ${midMn(b2)}이고 교점의 x좌표는 ${midMn(p)}이에요. 밑변 ${(b1 - b2).abs()}, 높이 ${p.abs()}, 넓이는 ${s2 ~/ 2}');
      }
    }
    while (true) {
      // 제1사분면의 교점 P(p, q), 직선 l 은 x절편 a(> p)를, 직선 m 은 y절편 b(> q)를 지난다.
      final p = rnd(r, 1, 5), q = rnd(r, 1, 5), a = rnd(r, 2, 9), b = rnd(r, 2, 9);
      if (a <= p || b <= q || p * b + q * a <= a * b) continue; // P 가 선분 AB 바깥(볼록 사각형, 두 직선이 다름)
      final s2 = a * q + b * p; // 넓이 = ½(a q + b p)  (삼각형 O-A-P + O-P-B)
      if (s2.isOdd) continue;
      final (a1, b1, c1) = _through(a, 0, p, q);
      final (a2, b2, c2) = _through(0, b, p, q);
      return numQ('두 일차방정식 ${_sys(_eq(a1, b1, c1), _eq(a2, b2, c2))}의 그래프의 교점을 P, 첫째 직선의 x절편인 점을 A, 둘째 직선의 y절편인 점을 B, 원점을 O라 할 때, 사각형 OAPB의 넓이는?', s2 ~/ 2,
          'P${_pt(p, q)}, A${_pt(a, 0)}, B${_pt(0, b)}${_yo(_pt(0, b))}. 삼각형 OAP와 삼각형 OPB로 나누면 {1/2} × $a × $q + {1/2} × $b × $p = ${s2 ~/ 2}');
    }
  },
  speed: (r, i) {
    while (true) {
      final k1 = rnd(r, -8, 8), k2 = rnd(r, -8, 8);
      if ((k2 - k1).isOdd) continue;
      final x = (k2 - k1) ~/ 2;
      final askX = i.isEven;
      return intQ('두 일차함수 y = ${_lin(1, k1)}, y = ${_lin(-1, k2)}의 그래프의 교점의 ${askX ? 'x좌표는' : 'y좌표는'}?', askX ? x : x + k1,
          '${_lin(1, k1)} = ${_lin(-1, k2)}에서 x = ${midMn(x)}, y = ${midMn(x + k1)}');
    }
  },
  speedSeconds: 9,
);

final ElemUnit unitM2Fneq = ElemUnit(
  id: 'm2-fneq',
  grade: 8,
  term: 1,
  title: '일차함수와 일차방정식',
  achievementCodes: const ['9수02-17', '9수02-18'],
  trees: [_m2Feq1, _m2Feq2, _m2Feq3],
  applied: _m2FeqApplied,
);
