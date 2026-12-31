/// 고2 「함수의 극한과 연속」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 구간별로 정의된 함수 ㄱ·ㄴ·ㄷ(우극한 · 극한값 · 연속 · 좌극한과 우극한의 합), 불연속인 함수와 이차함수의 곱의 연속,
///   「풀이 1 vs 풀이 2」 근호가 있는 {0/0}(유리화 vs 치환).
/// - Lv 3 심화: 끊긴 함수로 만든 함수 ㄱ·ㄴ·ㄷ(곱의 극한 · 제곱 · 합의 연속), 세 구간으로 정의된 함수의 연속,
///   「풀이 1 vs 풀이 2」 x → −∞에서 근호가 있는 극한(치환 vs √{x²} = −x).
/// - Lv 4 최상위: 연속함수의 표 ㄱ·ㄴ·ㄷ(사잇값 정리 · 최대 · 최소 정리), 두 극한 조건으로 삼차함수 결정,
///   「풀이 1 vs 풀이 2」 미정계수의 결정(인수 놓기 vs 상수항 소거).
///
/// 칸은 끝에 붙이기만 하면 Lv 5 · 6으로 늘릴 수 있다(ElemAdvancedLadder.steps).
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'h2_limit_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_limit_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_limit_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
];

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) {
  final p = hapQ(lead, stmts, figure: figure);
  return _item(ElemProblem(prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));
}

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger'));
}

// ───────────────────────── Lv 2 ─────────────────────────

/// f(x) = cases{mx + n | x < a ; v | x = a ; x² + bx + c | x > a}인 함수 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    final a = nz(r, -2, 2), m = nz(r, -3, 3), n = rnd(r, -4, 4), b = rnd(r, -3, 3);
    final left = m * a + n;
    final iLim = kinds.indexOf(1), iCont = kinds.indexOf(2);
    // 극한값 · 연속 문장의 목표에 맞춰 우극한과 함숫값을 정한다.
    final wantLim = iLim >= 0 ? want[iLim] : (iCont >= 0 ? want[iCont] : r.nextBool());
    if (iCont >= 0 && iLim >= 0 && want[iCont] && !want[iLim]) continue;
    final right = wantLim ? left : left + pick<int>(r, const [1, -1, 2, -2, 3]);
    final c = right - a * a - b * a;
    final wantCont = iCont >= 0 ? want[iCont] : r.nextBool();
    if (wantCont && right != left) continue;
    final v = wantCont ? left : (right == left ? left + pick<int>(r, const [1, -1, 2]) : pick<int>(r, [left, right, left + right]));
    final cont = left == right && right == v;
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? right : right + pick<int>(r, const [1, -1, 2]);
          return (text: '${limR(a)} f(x) = ${numText(shown)}이다.', truth: truth, why: '오른쪽에서는 ${poly([1, b, c])}에 x = ${feul(numText(a))} 넣어 ${fyo(numText(right))}');
        case 1:
          return (text: '${limTo(a)} f(x)가 존재한다.', truth: left == right, why: '좌극한 ${numText(left)}, 우극한 ${fira(numText(right))} ${left == right ? '같아서 극한값이 있어요' : '달라서 극한값이 없어요'}');
        case 2:
          return (text: '함수 f(x)는 x = ${numText(a)}에서 연속이다.', truth: cont,
              why: '좌극한 ${numText(left)}, 우극한 ${numText(right)}, f(${numText(a)}) = ${fira(numText(v))} ${cont ? '세 값이 같아 연속이에요' : '세 값이 모두 같지는 않아 불연속이에요'}');
        default:
          final shown = truth ? left + right : left + right + pick<int>(r, const [1, -1]);
          return (text: '${limL(a)} f(x) + ${limR(a)} f(x) = ${numText(shown)}이다.', truth: truth, why: '${numText(left)} + ${par(right)} = ${fyo(numText(left + right))}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    if ([for (final s in stmts) s.truth].toString() != want.toString()) continue;
    final def = 'f(x) = cases{${lin(m, n)} | ${xLt(a)} ; ${numText(v)} | x = ${numText(a)} ; ${poly([1, b, c])} | x > ${numText(a)}}';
    return _hap('함수 $def에 대하여', stmts, '구간별로 정의된 함수는 이어지는 점에서 「좌극한 · 우극한 · 함숫값」 세 값을 먼저 적어 두면 극한 · 연속 문장을 한 번에 판단할 수 있어요.');
  }
}

/// 끊긴 함수 f와 이차함수 g의 곱의 연속 + g의 {0/0} 극한 조건.
ElemAdvancedItem _lv2Product(Random r) {
  final a = rnd(r, -3, 3), d = nz(r, -4, 4);
  final e = a - d;
  int m, n;
  do {
    m = rnd(r, -3, 3);
    n = rnd(r, -3, 3);
  } while (m == n);
  final p = -(a + e), q = a * e;
  final def = pieces('f', [(xLt(a), numText(m)), (xGe(a), numText(n))]);
  return _item(signedQ(r,
      '함수 $def와 이차함수 g(x) = x² + px + q에 대하여 함수 f(x)g(x)는 모든 실수 x에서 연속이고 ${limTo(a)} {g(x)/${xm(a)}} = ${numText(d)}이다. 상수 p, q에 대하여 p + q의 값은?',
      p + q,
      'f(x)g(x)의 좌극한은 ${numText(m)} × g(${numText(a)}), 우극한과 함숫값은 ${numText(n)} × ${fyo('g(${numText(a)})')}. ${numText(m)} ≠ ${fira(numText(n))} g(${numText(a)}) = 0이어야 해요. '
      'g(x) = ${xf(a)}(x − k)로 놓으면 {g(x)/${xm(a)}} = x − k의 극한값 ${numText(a)} − k = ${fira(numText(d))} k = ${fyo(numText(e))}. '
      'g(x) = ${fira(poly(rootsQuad(a, e)))} p + q = ${numText(p)} + ${par(q)} = ${fyo(numText(p + q))}.\n'
      '발상 트리거: 끊긴 함수에 곱해서 연속이 되려면 끊긴 점에서 곱하는 함수의 값이 0이어야 해요. 「g(a) = 0 → 인수 x − a」로 바로 옮겨요.'));
}

/// 풀이 비교: lim_{x→a} {√{x + b} − c/x − a}.
ElemAdvancedItem _lv2Compare(Random r) {
  final c = rnd(r, 1, 4), a = rnd(r, -3, 5);
  final b = c * c - a;
  final ans = Fr(1, 2 * c);
  final root = '√{${lin(1, b)}}';
  final g1 = '풀이 1: 분모와 분자에 $root + ${feul(c)} 곱하면 분자는 ${lin(1, b)} − ${c * c} = ${xm(a)}이므로 약분하면 {1/$root + $c}이다. 따라서 극한값은 {1/$c + $c} = ${ans.text}이다.';
  final b1 = '풀이 1: 분모와 분자에 $root + ${feul(c)} 곱하면 분자는 ${xm(a)}이므로 약분하면 {1/$root}이다. 따라서 극한값은 {1/$c}이다.';
  final g2 = '풀이 2: $root = t로 놓으면 x → ${numText(a)}일 때 t → $c이고 ${xm(a)} = t² − ${c * c} = (t − $c)(t + $c)이다. 따라서 극한값은 lim_{t→$c} {1/t + $c} = ${ans.text}이다.';
  final b2 = '풀이 2: $root = t로 놓으면 x → ${numText(a)}일 때 t → $c이고 ${xm(a)} = t − ${feul(c)} 이용하면 {t − $c/t − $c} = 1이다. 따라서 극한값은 1이다.';
  final variant = rnd(r, 0, 3);
  return _compare('${limTo(a)} {$root − $c/${xm(a)}}의 값을', variant, (g1, g2), (b1, b2), [
    '풀이 1은 분자를 유리화했고, 풀이 2는 근호를 t로 바꿔 인수분해했어요. 둘 다 극한값은 ${fyo(ans.text)}.',
    '풀이 1은 옳아요. 풀이 2에서 x = ${fira(poly([1, 0, -b], 't'))} ${xm(a)} = t² − ${fyo(c * c)}. t − ${fga(c)} 아니에요. 바른 값은 ${fyo(ans.text)}.',
    '풀이 1은 약분할 때 분모의 $root + $c에서 + ${feul(c)} 빠뜨렸어요. 풀이 2가 옳고 극한값은 ${fyo(ans.text)}.',
    '풀이 1은 $root + $c의 + ${feul(c)} 빠뜨렸고, 풀이 2는 ${xm(a)} = ${feul('t² − ${c * c}')} t − ${fro(c)} 잘못 바꿨어요. 바른 값은 ${fyo(ans.text)}.',
  ], '근호가 있는 {0/0}은 유리화가 기본이에요. 근호 하나만 있으면 √{…} = t로 놓고 x를 t²으로 바꾸는 치환도 빨라요. 어느 쪽이든 약분 뒤 남는 식을 끝까지 적어요.');
}

ElemAdvancedItem h2LimitLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Product(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// x < a에서 m, x ≥ a에서 n인 끊긴 함수 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  while (true) {
    final want = _target(r);
    final a = rnd(r, -2, 2);
    final sqCont = want[1];
    final m = nz(r, -3, 3);
    final n = sqCont ? -m : pick<int>(r, [for (var v = -3; v <= 3; v++) if (v != m && v != -m) v]);
    final def = pieces('f', [(xLt(a), numText(m)), (xGe(a), numText(n))]);
    final xa = xf(a);
    final s1 = want[0]
        ? (text: '${limTo(a)} ${xa}f(x) = 0이다.', truth: true, why: '좌극한 ${numText(m)} × 0, 우극한 ${numText(n)} × 0이 모두 0이라 극한값은 0이에요')
        : (text: '${limTo(a)} ${xa}f(x) = ${numText(n - m)}이다.', truth: false, why: '${fga(xm(a))} 0으로 가니 좌극한과 우극한이 모두 0이에요. 극한값은 0이에요');
    final s2 = (
      text: '함수 {f(x)}²은 x = ${numText(a)}에서 연속이다.',
      truth: m * m == n * n,
      why: '좌극한 ${par(m)}² = ${fyo(m * m)}, 함숫값과 우극한은 ${par(n)}² = ${fyo(n * n)}. ${m * m == n * n ? '같아서 연속이에요' : '달라서 불연속이에요'}',
    );
    final hdef = pieces('h', [(xLt(a), numText(n)), (xGe(a), numText(m))]);
    final s3 = want[2]
        ? (text: '함수 $hdef에 대하여 함수 f(x) + h(x)는 x = ${numText(a)}에서 연속이다.', truth: true, why: 'f(x) + h(x)는 어디서나 ${numText(m)} + ${par(n)} = ${fga(numText(m + n))} 되어 연속이에요')
        : (text: '함수 ${fen('f(x) + ${xf(a)}')} x = ${numText(a)}에서 연속이다.', truth: false, why: '좌극한 ${fyo(numText(m))}, 우극한과 함숫값은 ${fyo(numText(n))}. 연속인 함수를 더해도 끊긴 정도는 그대로라 불연속이에요');
    final stmts = <HapStmt>[s1, s2, s3];
    if ([for (final s in stmts) s.truth].toString() != want.toString()) continue;
    return _hap('함수 $def에 대하여', stmts,
        '끊긴 함수에 0으로 가는 식을 곱하면 극한값이 생기고, 제곱 · 절댓값은 크기만 같으면 이어져요. 연속인 함수를 더하면 끊긴 정도는 그대로예요.');
  }
}

/// 세 구간으로 정의된 함수의 연속: x + a / x² + bx / mx + n.
ElemAdvancedItem _lv3Three(Random r) {
  while (true) {
    final c1 = rnd(r, -3, 0), c2 = rnd(r, c1 + 1, 3), b = nz(r, -3, 3), m = nz(r, -3, 3);
    if (c2 == 0) continue;
    final n = c2 * c2 + b * c2 - m * c2;
    final a = c1 * c1 + b * c1 - c1;
    final def = pieces('f', [(xLt(c1), 'x + a'), (xBetween(c1, c2), 'x² + bx'), (xGe(c2), lin(m, n))]);
    return _item(signedQ(r, '함수 $def가 모든 실수 x에서 연속일 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
        '먼저 x = ${numText(c2)}에서 좌극한 ${par(c2)}²${termS(c2, 'b')}와 f(${numText(c2)}) = ${fga(numText(m * c2 + n))} 같아야 해서 b = ${fyo(numText(b))}. '
        '다음으로 x = ${numText(c1)}에서 좌극한 ${numText(c1)} + a와 f(${numText(c1)}) = ${par(c1)}² + ${par(b)} × ${par(c1)} = ${fga(numText(c1 * c1 + b * c1))} 같아야 해서 a = ${fyo(numText(a))}. '
        'a + b = ${fyo(numText(a + b))}.\n'
        '발상 트리거: 미지수가 하나만 있는 이음점부터 풀어요. 그 값을 넣으면 다음 이음점의 미지수도 하나만 남아요.'));
  }
}

/// 풀이 비교: lim_{x→−∞} {√{m²x² + p}/kx + q}.
ElemAdvancedItem _lv3Compare(Random r) {
  final m = rnd(r, 1, 4), p = nz(r, -6, 9), k = nz(r, -3, 3), q = rnd(r, -5, 5);
  final ans = Fr(-m, k);
  final rt = '√{${poly([m * m, 0, p])}}';
  final g1 = '풀이 1: x = −t로 놓으면 t → ∞이고 식은 {√{${poly([m * m, 0, p], 't')}}/${coefOf(-k, 't')}${tail(q)}}이다. 분모와 분자를 t로 나누면 극한값은 {$m/${numText(-k)}} = ${ans.text}이다.';
  final b1 = '풀이 1: x = −t로 놓으면 t → ∞이고 식은 {√{${poly([m * m, 0, p], 't')}}/${coefOf(k, 't')}${tail(q)}}이다. 분모와 분자를 t로 나누면 극한값은 ${Fr(m, k).text}이다.';
  final g2 = '풀이 2: x < 0이면 √{x²} = −x이므로 분모와 분자를 x로 나누면 분자는 −√{${m * m} ${p > 0 ? '+' : '−'} {${p.abs()}/x²}}이다. 따라서 극한값은 {−$m/${numText(k)}} = ${ans.text}이다.';
  final b2 = '풀이 2: 분모와 분자를 x로 나누면 분자는 √{${m * m} ${p > 0 ? '+' : '−'} {${p.abs()}/x²}}이다. 따라서 극한값은 ${Fr(m, k).text}이다.';
  final variant = rnd(r, 0, 3);
  return _compare('$kLimNegInf {$rt/${lin(k, q)}}의 값을', variant, (g1, g2), (b1, b2), [
    '풀이 1은 x = −t로 바꿔 t → ∞로, 풀이 2는 √{x²} = −x를 써서 부호를 챙겼어요. 둘 다 극한값은 ${fyo(ans.text)}.',
    '풀이 1은 옳아요. 풀이 2는 x < 0인데 √{x²} = x로 보고 x를 근호 안에 넣었어요. 바른 값은 ${fyo(ans.text)}.',
    '풀이 1은 x = −t를 분모에 넣을 때 부호를 바꾸지 않았어요. 풀이 2가 옳고 극한값은 ${fyo(ans.text)}.',
    '두 풀이 모두 음수 쪽의 부호를 놓쳤어요. 바른 값은 ${fyo(ans.text)}.',
  ], 'x → −∞에서 근호를 x로 나눌 때는 x < 0이라 x = −√{x²}예요. 헷갈리면 x = −t로 바꿔 t → ∞인 문제로 만들어요.');
}

ElemAdvancedItem h2LimitLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Three(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 연속함수의 표 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final want = _target(r);
    final v = [for (var i = 0; i < 5; i++) nz(r, -5, 5)];
    final g = [for (var i = 0; i < 5; i++) v[i] - i];
    if (g.contains(0)) continue;
    var sc = 0, sg = 0;
    for (var i = 0; i < 4; i++) {
      if (v[i] * v[i + 1] < 0) sc++;
      if (g[i] * g[i + 1] < 0) sg++;
    }
    if (sc == 0 || sg == 0) continue;
    final table = [for (var i = 0; i < 5; i++) 'f($i) = ${numText(v[i])}'].join(', ');
    final s1 = (
      text: '방정식 f(x) = 0은 열린구간 (0, 4)에서 적어도 ${want[0] ? sc : sc + 1}개의 실근을 반드시 갖는다.',
      truth: want[0],
      why: '이웃한 값의 부호가 바뀌는 구간이 $sc개라 반드시 있다고 할 수 있는 실근은 $sc개예요',
    );
    final s2 = (
      text: '방정식 f(x) = x는 열린구간 (0, 4)에서 적어도 ${want[1] ? sg : sg + 1}개의 실근을 반드시 갖는다.',
      truth: want[1],
      why: 'g(x) = f(x) − x로 놓으면 ${[for (var i = 0; i < 5; i++) 'g($i) = ${numText(g[i])}'].join(', ')}이고 부호가 바뀌는 구간이 $sg개예요',
    );
    final big = v.reduce(max);
    final s3 = want[2]
        ? (text: '함수 f(x)는 닫힌구간 [0, 4]에서 최댓값을 갖는다.', truth: true, why: '닫힌구간에서 연속이니 최대 · 최소 정리로 최댓값이 있어요')
        : (text: '함수 f(x)의 닫힌구간 [0, 4]에서의 최댓값은 ${numText(big)}이다.', truth: false, why: '표에 없는 x에서 더 큰 값을 가질 수 있어 최댓값이 ${fira(numText(big))}고 단정할 수 없어요');
    final stmts = <HapStmt>[s1, s2, s3];
    return _hap('닫힌구간 [0, 4]에서 연속인 함수 f(x)에 대하여 $table일 때,', stmts,
        '표 문제는 이웃한 두 칸의 부호만 봐요. f(x) = x 같은 방정식은 g(x) = f(x) − x로 옮긴 뒤 표를 다시 만들어요. 「반드시」라는 말은 정리가 보장하는 만큼만 참이에요.');
  }
}

/// 삼차함수 결정: lim (f(x) − x³)/x² = a, lim_{x→1} f(x)/(x − 1) = b.
ElemAdvancedItem _lv4Cubic(Random r) {
  final a = nz(r, -3, 3), b = rnd(r, -5, 5), t = pick<int>(r, const [-1, 2, 3, 0]);
  final c = b - 3 - 2 * a;
  final d = -1 - a - c;
  final ans = t * t * t + a * t * t + c * t + d;
  return _item(signedQ(r,
      '다항함수 f(x)가 $kLimInf {f(x) − x³/x²} = ${numText(a)}, ${limTo(1)} {f(x)/x − 1} = ${feul(numText(b))} 만족시킬 때, f(${numText(t)})의 값은?', ans,
      '첫 식에서 f(x) − x³은 최고차항이 ${coefOf(a, 'x²')}인 이차식이라 f(x) = ${poly([1, a, 0, 0])} + px + q로 놓아요. 둘째 식은 분모가 0으로 가니 f(1) = 0이라 '
      '1 + ${par(a)} + p + q = 0이에요. f(x) = (x − 1)(x² + ux + v)로 쓰면 극한값은 1 + u + v = ${fyo(numText(b))}. 계수를 맞추면 u = ${numText(a + 1)}, v = ${fira(numText(b - a - 2))} '
      'f(x) = (x − 1)(${poly([1, a + 1, b - a - 2])}) = ${fyo(poly([1, a, c, d]))}. f(${numText(t)}) = ${fyo(numText(ans))}.\n'
      '발상 트리거: x → ∞ 조건은 최고차항 쪽을, x → a에서 분모가 0으로 가는 조건은 f(a) = 0과 인수 x − a를 알려 줘요. 두 조건을 나누어 읽어요.'));
}

/// 풀이 비교: lim_{x→a} {x² + px + q/x − a} = r.
ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final a = nz(r, -3, 3), e = rnd(r, -4, 4);
    if (a == e) continue;
    final rr = a - e, p = -(a + e), q = a * e;
    final g1 = '풀이 1: 분모가 0으로 가므로 분자는 ${xf(a)}(x − k) 꼴이다. 극한값은 ${numText(a)} − k = ${numText(rr)}이므로 k = ${numText(e)}, p = ${numText(p)}, q = ${numText(q)}이고 p + q = ${numText(p + q)}이다.';
    final b1 = '풀이 1: 분모가 0으로 가므로 분자는 ${xf(a)}(x − k) 꼴이다. 극한값은 k − ${par(a)} = ${numText(rr)}이므로 k = ${numText(a + rr)}이고 p + q = ${numText(-(a + a + rr) + a * (a + rr))}이다.';
    final g2b = '풀이 2: 분자에 x = ${feul(numText(a))} 넣으면 0이므로 q = ${numText(-a * a)} ${a > 0 ? '−' : '+'} ${coefOf(a.abs(), 'p')}이다. 분자는 ${xf(a)}(x + p${tail(a)})이므로 극한값은 p${tail(2 * a)} = ${numText(rr)}, p = ${numText(p)}, q = ${numText(q)}이고 p + q = ${numText(p + q)}이다.';
    final b2 = '풀이 2: 분자에 x = ${feul(numText(a))} 넣으면 0이므로 q = ${numText(-a * a)} ${a > 0 ? '−' : '+'} ${coefOf(a.abs(), 'p')}이다. 분자는 ${xf(a)}(x + p)이므로 극한값은 p${tail(a)} = ${numText(rr)}, p = ${numText(rr - a)}이고 p + q = ${numText(rr - a - a * a - a * (rr - a))}이다.';
    final badSum1 = -(a + a + rr) + a * (a + rr), badSum2 = rr - a - a * a - a * (rr - a);
    if (badSum1 == p + q || badSum2 == p + q) continue;
    final variant = rnd(r, 0, 3);
    return _compare('${limTo(a)} {x² + px + q/${xm(a)}} = ${numText(rr)}일 때 상수 p, q에 대하여 p + q의 값을', variant, (g1, g2b), (b1, b2), [
      '풀이 1은 분자를 인수 ${xf(a)}(x − k)로 놓았고, 풀이 2는 q를 p로 나타내 인수분해했어요. 둘 다 p + q = ${fyo(numText(p + q))}.',
      '풀이 1은 옳아요. 풀이 2는 인수분해에서 x + p${tail(a)}에서 상수 ${feul(numText(a))} 빠뜨렸어요. 바른 값은 ${fyo(numText(p + q))}.',
      '풀이 1은 극한값을 k − ${fro(par(a))} 거꾸로 적었어요. 약분하면 x − k가 남아 극한값은 ${numText(a)} − k예요. 풀이 2가 옳고 p + q = ${fyo(numText(p + q))}.',
      '풀이 1은 극한값의 부호를, 풀이 2는 인수분해의 상수를 놓쳤어요. 바른 값은 ${fyo(numText(p + q))}.',
    ], '분모 → 0이고 극한값이 있으면 「분자 = (x − a) × (나머지)」로 놓고 약분한 나머지에 x = a를 넣어요. 미지수가 둘이면 분자에 a를 넣은 식으로 하나를 먼저 없애요.');
  }
}

ElemAdvancedItem h2LimitLv4(Random r, int i) => switch (i % 9) {
      0 => _lv4Hap(r),
      1 => _lv4Cubic(r),
      2 => _lv4Compare(r),
      3 => h2LimitHardGenLv4(r, 0),
      4 => h2LimitHardGenLv4(r, 1),
      5 => h2LimitHardGenLv4(r, 2),
      6 => h2LimitHardGenLv4(r, 3),
      7 => h2LimitHardGenLv4(r, 4),
      _ => h2LimitHardGenLv4(r, 5),
    };

ElemAdvancedItem h2LimitLv5(Random r, int i) => switch (i % 9) {
      0 => h2LimitHardGenLv5(r, 0),
      1 => h2LimitHardGenLv5(r, 1),
      2 => h2LimitHardGenLv5(r, 2),
      3 => h2LimitHardGenLv5(r, 3),
      4 => h2LimitHardGenLv5(r, 4),
      5 => h2LimitHardGenLv5(r, 5),
      6 => h2LimitHardGenLv5(r, 6),
      7 => h2LimitHardGenLv5(r, 7),
      _ => h2LimitHardGenLv5(r, 8),
    };

final ElemAdvancedLadder h2LimitLadder = ElemAdvancedLadder(
  unitId: 'h2-limit',
  treeId: '고2-극한-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '구간별 함수 ㄱ·ㄴ·ㄷ · 곱함수의 연속 · 풀이 비교(유리화 vs 치환)',
      summary: '구간별로 정의된 함수의 극한과 연속을 ㄱ·ㄴ·ㄷ으로 판단하고, 끊긴 함수와 이차함수의 곱이 연속이 되는 조건을 구하고, 근호가 있는 {0/0}을 유리화와 치환으로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 구간별 함수', '곱함수의 연속과 극한 조건', '풀이 1 vs 풀이 2 근호가 있는 {0/0}'],
      seconds: 80,
      gen: h2LimitLv2,
      guideSource: h2LimitGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '끊긴 함수 ㄱ·ㄴ·ㄷ · 세 구간 함수의 연속 · 풀이 비교(x → −∞의 근호)',
      summary: '끊긴 함수로 만든 곱 · 제곱 · 합의 극한과 연속을 ㄱ·ㄴ·ㄷ으로 가리고, 세 구간으로 정의된 함수의 미지수를 구하고, x → −∞에서 근호의 부호를 두 풀이로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 끊긴 함수', '세 구간 함수의 연속', '풀이 1 vs 풀이 2 x → −∞의 근호'],
      seconds: 100,
      gen: h2LimitLv3,
      guideSource: h2LimitGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '연속함수의 표 ㄱ·ㄴ·ㄷ · 삼차함수 결정 · 풀이 비교(미정계수)',
      summary: '연속함수의 표로 사잇값 정리 · 최대 · 최소 정리를 ㄱ·ㄴ·ㄷ으로 판단하고, 두 극한 조건으로 삼차함수를 정하고, 미정계수의 결정을 두 풀이로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 연속함수의 표', '두 극한 조건과 삼차함수', '풀이 1 vs 풀이 2 미정계수의 결정', '무한대 극한과 두 근 조건으로 삼차함수 결정', '가우스 기호가 있는 왼쪽 극한으로 이차함수 결정', '좌우 극한이 갈리는 |x|/x 항의 상수 결정', '샌드위치 부등식으로 0/0 극한 구하기', '포물선 위의 점이 원점에 가까워질 때 거리 제곱의 비', '부호 함수와 일차식의 곱이 연속일 조건'],
      seconds: 120,
      gen: h2LimitLv4,
      guideSource: h2LimitGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '무리식 무한대 차 · 절댓값 극한 · 원과 포물선의 거리 극한 · 곱과 합성의 연속 · 교점 개수 함수',
      summary: '무리식의 무한대 차와 절댓값 극한으로 함수를 정하고, 도형 위의 점이 가까워질 때의 극한, 곱함수와 합성함수의 연속, 교점 개수 함수의 불연속을 다뤄요.',
      typeTitles: const ['무리식 무한대 차의 유리화로 일차식 결정', '절댓값 극한의 두 부호와 함숫값의 합', '원 위의 점이 가까워질 때 거리 차의 극한', '곱함수가 연속이 되게 하는 최소 차수 다항함수', '합성함수 g(f(x))의 불연속점의 합', '불연속인 안쪽 함수와 합성함수의 연속 조건', '삼차함수와 수평선의 교점 개수 함수가 뛰는 값', '절댓값 포물선의 교점 개수 함수와 매개변수', '사잇값 정리와 삼차방정식의 서로 다른 세 실근'],
      seconds: 150,
      gen: h2LimitLv5,
      guideSource: h2LimitGuideSource02,
    ),
  ],
);
