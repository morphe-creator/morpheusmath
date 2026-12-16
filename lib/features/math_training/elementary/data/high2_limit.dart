/// 고2 2학기 「함수의 극한과 연속」 (고2 과정 grade 11, 2022 개정 미적분Ⅰ 첫 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-limit.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h2_limit_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고2-극한-01 함수의 극한과 좌극한 · 우극한 (극한의 뜻, 다항함수의 극한, 그래프 읽기, 구간별로 정의된 함수, |x − a|, f(−x))
/// - 고2-극한-02 극한의 성질과 부정형 ({0/0} 인수분해 · 유리화, {∞/∞} 최고차항, ∞ − ∞ 유리화, 0 × ∞, x → −∞의 근호)
/// - 고2-극한-03 미정계수의 결정과 극한의 대소 관계 (분모 → 0이면 분자 → 0, 다항함수 결정, 함수의 극한의 대소 관계)
/// - 고2-극한-04 함수의 연속과 불연속 (연속의 세 조건, 그래프의 불연속점, 구간별 함수 · 곱함수의 연속, 분모가 0이 되지 않을 조건)
/// - 고2-극한-05 연속함수의 성질 (최대 · 최소 정리, 사잇값 정리, 실근의 존재와 개수, 닫힌구간에서의 최댓값 · 최솟값)
///
/// 단계 key 규칙은 고1 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
/// 소단원을 늘릴 때는 트리를 [unitH2Limit.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high2_limit_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 미적분Ⅰ 성취기준: [12미적Ⅰ-01-01] 함수의 극한의 뜻, [12미적Ⅰ-01-02] 극한의 성질 · 극한값,
/// [12미적Ⅰ-01-03] 함수의 연속의 뜻, [12미적Ⅰ-01-04] 연속함수의 성질.
const List<String> _codesLim = ['12미적Ⅰ-01-01', '12미적Ⅰ-01-02'];
const List<String> _codesCont = ['12미적Ⅰ-01-03', '12미적Ⅰ-01-04'];
const List<String> _codesAll = ['12미적Ⅰ-01-01', '12미적Ⅰ-01-02', '12미적Ⅰ-01-03', '12미적Ⅰ-01-04'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 그래프 문항의 머리말.
const String _graphHead = '함수 y = f(x)의 그래프가 그림과 같을 때,';

// ───────────────────────── 01 함수의 극한과 좌극한 · 우극한 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('lim_{x→a} f(x) = L은 x가 a가 아닌 값을 가지면서 a에 한없이 가까워질 때 f(x)의 값이 L에 한없이 가까워진다는 뜻이다.', true,
      '극한은 x = a 바로 그 점이 아니라 a 둘레에서 f(x)의 값이 어디로 다가가는지를 보는 거예요.'),
  ('lim_{x→a} f(x)의 값은 언제나 f(a)와 같다.', false, '극한값은 a 둘레의 y값이 다가가는 값이라 f(a)와 다를 수 있어요. f(a)가 정의되지 않아도 극한값은 있을 수 있어요.'),
  ('함수 f(x)가 x = a에서 정의되지 않아도 lim_{x→a} f(x)가 존재할 수 있다.', true,
      '{x² − 1/x − 1}은 x = 1에서 정의되지 않지만 x → 1일 때 x + 1에 가까워져 극한값은 2예요.'),
  ('lim_{x→a+} f(x)와 lim_{x→a−} f(x)가 모두 존재하고 그 값이 같으면 lim_{x→a} f(x)가 존재한다.', true,
      '좌극한과 우극한이 같은 값 L이면 극한값도 L이에요. 거꾸로 극한값이 있으면 좌극한과 우극한이 같아요.'),
  ('lim_{x→a+} f(x)와 lim_{x→a−} f(x)가 모두 존재하면 lim_{x→a} f(x)도 반드시 존재한다.', false,
      '두 값이 달라도 각각은 존재할 수 있어요. 좌극한과 우극한이 같을 때만 극한값이 존재해요.'),
  ('lim_{x→∞} f(x) = ∞이면 함수 f(x)는 수렴한다.', false, '∞는 실수가 아니에요. 한없이 커지는 것은 양의 무한대로 발산한다고 해요.'),
  ('x → a+는 x가 a보다 큰 값을 가지면서 a에 한없이 가까워지는 것을 뜻한다.', true, '+는 오른쪽(큰 쪽)에서 다가간다는 표시예요.'),
  ('x → a−는 x가 a보다 큰 값을 가지면서 a에 한없이 가까워지는 것을 뜻한다.', false, '−는 왼쪽(작은 쪽)에서 다가간다는 표시예요. x는 a보다 작은 값을 가지면서 다가가요.'),
  ('∞는 한없이 커지는 상태를 나타내는 기호이고 수가 아니다.', true, '∞는 어떤 수보다도 커지는 상태를 나타낼 뿐이라 수처럼 더하거나 빼면 안 돼요.'),
  ('lim_{x→0} {1/x} = ∞이다.', false, 'x → 0+이면 {1/x}는 양의 무한대로, x → 0−이면 음의 무한대로 발산해요. 두 쪽이 달라 lim_{x→0} {1/x}는 존재하지 않아요.'),
  ('lim_{x→∞} {1/x} = 0이다.', true, 'x가 한없이 커지면 {1/x}는 0에 한없이 가까워져요. 0이 되지는 않지만 극한값은 0이에요.'),
  ('상수함수 f(x) = c에 대하여 lim_{x→a} f(x) = c이다.', true, 'x가 어디로 다가가든 y값은 늘 c예요. 그래서 극한값도 c예요.'),
  ('lim_{x→a} f(x)가 존재하면 f(a)도 반드시 정의된다.', false, 'x = a에서 그래프에 구멍이 나 있어도 둘레의 y값이 한 값으로 다가가면 극한값이 있어요.'),
];

/// 다항함수의 극한값 O/X.
ElemProblem _polyOx(Random r) {
  final a = rnd(r, -3, 3);
  final c = [nz(r, -3, 3), rnd(r, -5, 5), rnd(r, -6, 6)];
  final v = polyAt(c, a);
  final truth = r.nextBool();
  final shown = truth ? v : v + pick<int>(r, const [1, -1, 2, -2, 3]);
  return h1Ox('${limTo(a)} ${limArg(poly(c))} = ${numText(shown)}이다.', truth,
      '다항함수의 극한값은 x = ${feul(numText(a))} 대입한 값과 같아요. ${poly(c)}에 x = ${feul(numText(a))} 대입하면 ${fyo(numText(v))}.');
}

/// 구간별로 정의된 함수의 극한 존재 O/X.
ElemProblem _pieceOx(Random r) {
  final a = rnd(r, -2, 2), m = nz(r, -3, 3), n = rnd(r, -4, 4), b = rnd(r, -3, 3);
  final left = m * a + n;
  final truth = r.nextBool();
  final right = truth ? left : left + pick<int>(r, const [1, -1, 2, -2, 3, -3]);
  final cc = right - a * a - b * a;
  final def = pieces('f', [(xLt(a), lin(m, n)), (xGe(a), poly([1, b, cc]))]);
  return h1Ox('함수 $def에 대하여 ${limTo(a)} f(x)가 존재한다.', truth,
      '좌극한은 ${limL(a)} f(x) = ${numText(left)}, 우극한은 ${limR(a)} f(x) = ${fyo(numText(right))}. '
      '${truth ? '두 값이 같아 극한값 ${fga(numText(left))} 존재해요' : '두 값이 달라 극한값이 존재하지 않아요'}.');
}

/// 그래프 읽기 5지선다.
ElemProblem _graphChoice(Random r) {
  final cuts = cutsOf(r, 2);
  final g = stepGraph(r, cuts, [rnd(r, 1, 4), rnd(r, 1, 4)]);
  final (j1, j2) = (g.at(cuts[0]), g.at(cuts[1]));
  final (c1, c2) = (numText(cuts[0]), numText(cuts[1]));
  switch (r.nextInt(3)) {
    case 0:
      final ans = j1.left + j2.right;
      return intChoice(r, '$_graphHead ${limL(cuts[0])} f(x) + ${limR(cuts[1])} f(x)의 값은?', ans,
          'x → $c1−는 x = $c1의 왼쪽에서 다가가니 ${numText(j1.left)}, x → $c2+는 x = $c2의 오른쪽에서 다가가니 ${fyo(numText(j2.right))}. '
          '합은 ${numText(j1.left)} + ${par(j2.right)} = ${fyo(numText(ans))}.',
          figure: g.figure(), extra: [j1.right + j2.left, j1.value + j2.value]);
    case 1:
      final ans = j1.right + j2.value;
      return intChoice(r, '$_graphHead ${limR(cuts[0])} f(x) + f($c2)의 값은?', ans,
          'x → $c1+는 오른쪽에서 다가가니 ${numText(j1.right)}, ${fen('f($c2)')} x = $c2에서 속이 찬 점의 y값 ${fyo(numText(j2.value))}. '
          '합은 ${numText(j1.right)} + ${par(j2.value)} = ${fyo(numText(ans))}.',
          figure: g.figure(), extra: [j1.left + j2.value, j1.right + j2.left]);
    default:
      final ans = j2.left - j1.right;
      return intChoice(r, '$_graphHead ${limL(cuts[1])} f(x) − ${limR(cuts[0])} f(x)의 값은?', ans,
          'x → $c2−는 왼쪽에서 다가가니 ${numText(j2.left)}, x → $c1+는 오른쪽에서 다가가니 ${fyo(numText(j1.right))}. '
          '차는 ${numText(j2.left)} − ${par(j1.right)} = ${fyo(numText(ans))}.',
          figure: g.figure(), extra: [j2.right - j1.left, j2.left + j1.right]);
  }
}

/// {k|x − a|/x − a} 꼴의 한쪽 극한 5지선다.
ElemProblem _absChoice(Random r) {
  final a = rnd(r, -3, 3), k = rnd(r, 1, 4), m = rnd(r, -3, 3);
  final right = r.nextBool();
  final ans = (right ? k : -k) + m;
  final f = '{${k == 1 ? '' : '$k'}|${xm(a)}|/${xm(a)}}';
  final expr = m == 0 ? f : '($f${tail(m)})';
  final lim = right ? limR(a) : limL(a);
  return intChoice(r, '$lim $expr의 값은?', ans,
      '${right ? 'x > ${numText(a)}이면 ${fraseo('|${xm(a)}| = ${xm(a)}')}' : 'x < ${numText(a)}이면 ${fraseo('|${xm(a)}| = −${xf(a)}')}'} '
      '{${k == 1 ? '' : '$k'}|${xm(a)}|/${xm(a)}} = ${fyo(numText(right ? k : -k))}. 극한값은 ${numText(right ? k : -k)}${m == 0 ? '' : ' + ${par(m)}'} = ${fyo(numText(ans))}.',
      extra: [(right ? -k : k) + m, m]);
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _polyOx(r),
      2 => _pieceOx(r),
      3 => _graphChoice(r),
      _ => _absChoice(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, -3, 3);
      final c = r.nextBool() ? [nz(r, -3, 3), rnd(r, -6, 6), rnd(r, -8, 8)] : [nz(r, -2, 2), rnd(r, -3, 3), rnd(r, -4, 4), rnd(r, -6, 6)];
      final v = polyAt(c, a);
      return signedQ(r, '${limTo(a)} ${limArg(poly(c))}의 값은?', v,
          '다항함수는 x = ${feul(numText(a))} 그대로 대입해요. ${poly(c)}에 x = ${feul(numText(a))} 넣으면 ${fyo(numText(v))}.');
    case 1:
      final a = rnd(r, -2, 3), m = nz(r, -3, 3), n = rnd(r, -5, 5), b = rnd(r, -4, 4), cc = rnd(r, -6, 6);
      final left = m * a + n, right = a * a + b * a + cc;
      final def = pieces('f', [(xLt(a), lin(m, n)), (xGe(a), poly([1, b, cc]))]);
      return signedQ(r, '함수 $def에 대하여 ${limL(a)} f(x) + ${limR(a)} f(x)의 값은?', left + right,
          '좌극한은 x < ${numText(a)}의 식 ${lin(m, n)}에 x = ${feul(numText(a))} 넣은 ${numText(left)}, 우극한은 x ≥ ${numText(a)}의 식에 넣은 ${fyo(numText(right))}. '
          '합은 ${numText(left)} + ${par(right)} = ${fyo(numText(left + right))}.');
    case 2:
      final cuts = cutsOf(r, 2);
      final g = stepGraph(r, cuts, [rnd(r, 1, 4), rnd(r, 1, 4)]);
      final c = pick(r, cuts);
      final j = g.at(c);
      final ans = j.left + j.right + j.value;
      return signedQ(r, '$_graphHead ${limL(c)} f(x) + ${limR(c)} f(x) + f(${numText(c)})의 값은?', ans,
          '그래프에서 ${jointWhy(j)}. 합은 ${numText(j.left)} + ${par(j.right)} + ${par(j.value)} = ${fyo(numText(ans))}.',
          figure: g.figure());
    default:
      final a = rnd(r, -3, 4), p = pick<int>(r, const [1, 2, 3, -1, -2]), s = rnd(r, 1, 5);
      final q = s * s - p * a;
      return numQ('${limTo(a)} √{${lin(p, q)}}의 값은?', s,
          '근호 안 ${lin(p, q)}의 값은 x → ${numText(a)}일 때 ${fyo(s * s)}. 극한값은 √{${s * s}} = ${fyo(s)}.');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final a = rnd(r, -3, 3), e = rnd(r, -4, 4);
        if (a + e == 0) continue;
        final n = [nz(r, -2, 3), rnd(r, -5, 5), rnd(r, -6, 6)];
        final top = polyAt(n, a), bot = a + e;
        final ans = Fr(top, bot);
        return frOrSigned(r, '${limTo(a)} {${poly(n)}/${lin(1, e)}}의 값은?', ans, [Fr(top + 1, bot), Fr(-top, bot), Fr(bot, top == 0 ? 1 : top), fi(top)],
            '분모 ${lin(1, e)}의 극한값은 ${fira(numText(bot))} 0이 아니에요. 그래서 분자 · 분모에 각각 x = ${feul(numText(a))} 넣어요. '
            '분자는 ${numText(top)}, 분모는 ${fira(numText(bot))} 극한값은 ${fyo(ans.text)}.');
      }
    case 1:
      while (true) {
        final a = rnd(r, -3, 3), b = rnd(r, -3, 4);
        if (a == b) continue;
        final num = poly(rootsQuad(a, b));
        final f = '{$num/|${xm(a)}|}';
        final kind = r.nextInt(3);
        final why = '$num = ${fyo('${xf(a)}${xf(b)}')}. x > ${numText(a)}이면 ${fraseo('|${xm(a)}| = ${xm(a)}')} 약분하면 ${fga(xm(b))} 되고, '
            'x < ${numText(a)}이면 ${fraseo('|${xm(a)}| = −${xf(a)}')} −${xf(b)}${fnBatchim(xm(b)) ? '이' : '가'} 돼요. 우극한은 ${numText(a - b)}, 좌극한은 ${fyo(numText(b - a))}';
        return switch (kind) {
          0 => signedQ(r, '${limR(a)} $f의 값은?', a - b, '$why.'),
          1 => signedQ(r, '${limL(a)} $f의 값은?', b - a, '$why.'),
          _ => signedQ(r, '${limR(a)} $f − ${limL(a)} $f의 값은?', 2 * (a - b),
              '$why. 차는 ${numText(a - b)} − ${par(b - a)} = ${fyo(numText(2 * (a - b)))}.'),
        };
      }
    case 2:
      if (r.nextBool()) {
        final a = rnd(r, -2, 3), m = nz(r, -3, 3), n = rnd(r, -5, 5), b = rnd(r, -4, 4);
        final left = m * a + n;
        final k = left - a * a - b * a;
        final rightText = '${poly([1, b, 0])} + k';
        final rk = a * a + b * a == 0 ? 'k' : '${numText(a * a + b * a)} + k';
        final def = pieces('f', [(xLt(a), lin(m, n)), (xGe(a), rightText)]);
        return signedQ(r, '함수 $def에 대하여 ${limTo(a)} f(x)의 값이 존재하도록 하는 상수 k의 값은?', k,
            '극한값이 있으려면 좌극한과 우극한이 같아야 해요. 좌극한은 ${numText(left)}, 우극한은 ${fyo(rk)}. '
            '${a * a + b * a == 0 ? '따라서' : '$rk = ${numText(left)}에서'} k = ${fyo(numText(k))}.');
      }
      while (true) {
        final a = nz(r, -3, 3), k = nz(r, -4, 4), n = rnd(r, -5, 5), b = rnd(r, -3, 3);
        final right = k * a + n;
        final cc = right - a * a - b * a;
        final def = pieces('f', [(xLt(a), 'kx${tail(n)}'), (xGe(a), poly([1, b, cc]))]);
        return signedQ(r, '함수 $def에 대하여 ${limTo(a)} f(x)의 값이 존재하도록 하는 상수 k의 값은?', k,
            '좌극한은 ${coefOf(a, 'k')}${tail(n)}, 우극한은 ${fyo(numText(right))}. 두 값이 같아야 하니 '
            '${a == 1 && n == 0 ? '' : '${coefOf(a, 'k')}${tail(n)} = ${fira(numText(right))} '}k = ${fyo(numText(k))}.');
      }
    default:
      final cuts = cutsOf(r, 2, allowZero: false);
      final g = stepGraph(r, cuts, [rnd(r, 1, 4), rnd(r, 1, 4)]);
      final (j1, j2) = (g.at(cuts[0]), g.at(cuts[1]));
      final ans = j1.left + j2.right;
      return signedQ(r, '$_graphHead ${limR(-cuts[0])} f(−x) + ${limR(cuts[1])} f(x)의 값은?', ans,
          '−x = t로 놓으면 x → ${numText(-cuts[0])}+일 때 t는 ${numText(cuts[0])}보다 작은 쪽에서 다가가요. 그래서 ${limR(-cuts[0])} f(−x) = ${limL(cuts[0])} f(t) = ${fyo(numText(j1.left))}. '
          '${limR(cuts[1])} f(x) = ${fira(numText(j2.right))} 합은 ${fyo(numText(ans))}.',
          figure: g.figure());
  }
}

final ElemTree _h2Limit1 = manuscriptTree(
  id: '고2-극한-01',
  title: '함수의 극한과 좌극한 · 우극한',
  codes: _codesLim,
  summary: 'x가 a에 한없이 가까워질 때 f(x)의 값이 L에 한없이 가까워지면 lim_{x→a} f(x) = L이라 해요. 왼쪽에서 다가가는 좌극한과 '
      '오른쪽에서 다가가는 우극한이 같을 때만 극한값이 있고, 극한값은 f(a)와 다를 수 있어요.',
  stages: [
    stage('고2-극한-01', 'check', _check, '개념 이해', 25, 'H2-LI-01-K', _t1Check),
    stage('고2-극한-01', 'compute', _c, '다항함수 · 구간별 함수 · 그래프의 극한', 35, 'H2-LI-01-C', _t1Calc),
    stage('고2-극한-01', 'compute2', _c, '분수식 · 절댓값 · 극한이 존재할 조건 · f(−x)의 극한', 45, 'H2-LI-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 극한의 성질과 부정형 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('lim_{x→a} f(x) = α, lim_{x→a} g(x) = β(α, β는 실수)이면 lim_{x→a} f(x)g(x) = αβ이다.', true,
      '극한값이 각각 실수로 있으면 합 · 차 · 곱 · 상수배의 극한은 극한값끼리 계산한 것과 같아요.'),
  ('lim_{x→a} f(x) = α, lim_{x→a} g(x) = β일 때, lim_{x→a} {f(x)/g(x)} = {α/β}는 β = 0이어도 성립한다.', false,
      '몫의 성질은 분모의 극한값 β가 0이 아닐 때만 써요. β = 0이면 {0/0} 꼴처럼 따로 따져야 해요.'),
  ('{0/0} 꼴인 유리함수의 극한은 분모와 분자를 인수분해하여 약분한 뒤 구할 수 있다.', true,
      'x → a에서 x는 a가 아니니 공통인수 x − a로 약분해도 돼요. 약분한 식에 대입하면 극한값이에요.'),
  ('{0/0} 꼴의 극한값은 항상 0이다.', false, '{0/0}은 값이 정해지지 않은 꼴이에요. 예를 들어 lim_{x→1} {x² − 1/x − 1} = 2예요.'),
  ('{∞/∞} 꼴인 유리함수의 극한은 분모의 최고차항으로 분모와 분자를 각각 나누어 구한다.', true,
      '분모의 최고차항으로 나누면 {1/x}, {1/x²} 같은 항이 0으로 가서 극한값이 보여요.'),
  ('x → ∞일 때 ∞ − ∞ 꼴의 극한값은 항상 0이다.', false, '∞는 수가 아니라 빼서 0이 되지 않아요. 예를 들어 x² − x는 x → ∞일 때 양의 무한대로 발산해요.'),
  ('분자의 차수가 분모의 차수보다 작은 유리함수는 x → ∞일 때 극한값이 0이다.', true,
      '분모가 훨씬 빨리 커져요. 분모의 최고차항으로 나누면 분자 쪽이 모두 0으로 가요.'),
  ('분자와 분모의 차수가 같은 유리함수는 x → ∞일 때 극한값이 0이다.', false,
      '차수가 같으면 극한값은 최고차항의 계수의 비예요. 예를 들어 lim_{x→∞} {2x + 1/x − 3} = 2예요.'),
  ('근호가 있는 ∞ − ∞ 꼴은 유리화하여 {∞/∞} 꼴로 바꾸어 구한다.', true,
      '(√{A} − B)(√{A} + B) = A − B²을 이용해 분자를 정리하면 {∞/∞} 꼴이 돼요.'),
  ('lim_{x→a} f(x)와 lim_{x→a} g(x)가 모두 존재하지 않으면 lim_{x→a} {f(x) + g(x)}도 반드시 존재하지 않는다.', false,
      'f(x) = {1/x}, g(x) = −{1/x}이면 x → 0에서 둘 다 발산하지만 f(x) + g(x) = 0이라 극한값은 0이에요.'),
  ('lim_{x→a} f(x) = α(α는 실수)이면 상수 c에 대하여 lim_{x→a} cf(x) = cα이다.', true, '상수배의 성질이에요. 상수는 극한 기호 밖으로 꺼낼 수 있어요.'),
  ('{0/0} 꼴의 극한은 x = a를 바로 대입하여 극한값을 구한다.', false, '대입하면 {0/0}이 되어 값을 알 수 없어요. 먼저 인수분해나 유리화로 0이 되는 인수를 없애요.'),
];

/// 극한의 성질 O/X.
ElemProblem _propOx(Random r) {
  final a = rnd(r, -3, 3), p = rnd(r, -5, 5), q = rnd(r, -5, 5), m = nz(r, -3, 3), n = nz(r, -3, 3);
  final v = m * p + n * q;
  final truth = r.nextBool();
  final shown = truth ? v : v + pick<int>(r, const [1, -1, 2, -2]);
  final e = '${coefOf(m, 'f(x)')} ${n > 0 ? '+' : '−'} ${coefOf(n.abs(), 'g(x)')}';
  return h1Ox('${limTo(a)} f(x) = ${numText(p)}, ${limTo(a)} g(x) = ${fmyeon(numText(q))} ${limTo(a)} {$e} = ${numText(shown)}이다.', truth,
      '극한값이 모두 실수라 성질을 그대로 써요. ${numText(m)} × ${par(p)} ${n > 0 ? '+' : '−'} ${n.abs()} × ${par(q)} = ${fyo(numText(v))}.');
}

/// {0/0} 인수분해 5지선다.
ElemProblem _factorChoice(Random r) {
  while (true) {
    final a = rnd(r, -4, 4), b = rnd(r, -4, 4);
    if (a == b) continue;
    final num = poly(rootsQuad(a, b));
    return intChoice(r, '${limTo(a)} {$num/${xm(a)}}의 값은?', a - b,
        'x = ${feul(numText(a))} 넣으면 {0/0} 꼴이에요. $num = ${fira('${xf(a)}${xf(b)}')} 약분하면 ${fira(xm(b))} 극한값은 ${numText(a)} − ${par(b)} = ${fyo(numText(a - b))}.',
        extra: [b - a, a + b, 0]);
  }
}

/// {∞/∞} 차수가 같은 꼴 5지선다.
ElemProblem _infChoice(Random r) {
  while (true) {
    final p = nz(r, -6, 6), u = nz(r, -4, 4);
    if (Fr(p, u).isInt && r.nextInt(3) > 0) continue;
    final n = [p, rnd(r, -5, 5), rnd(r, -7, 7)], d = [u, rnd(r, -5, 5), nz(r, -7, 7)];
    final ans = Fr(p, u);
    return frChoice(r, '$kLimInf {${poly(n)}/${poly(d)}}의 값은?', ans, [Fr(u, p), Fr(n[2], d[2]), fi(0), -ans, Fr(n[1] == 0 ? p + 1 : n[1], d[1] == 0 ? 7 : d[1])],
        '분모의 최고차항 x²으로 분모와 분자를 나누면 {1/x}, {1/x²}이 붙은 항은 0으로 가요. 남는 것은 최고차항의 계수의 비 ${numText(p)} ÷ ${fira(par(u))} ${fyo(ans.text)}.');
  }
}

/// 차수 비교 O/X.
ElemProblem _degOx(Random r) {
  final p = nz(r, -5, 5), u = nz(r, -4, 4);
  final same = r.nextBool();
  final n = same ? [p, rnd(r, -4, 4), rnd(r, -6, 6)] : [p, rnd(r, -6, 6)];
  final d = [u, rnd(r, -4, 4), nz(r, -6, 6)];
  final real = same ? Fr(p, u) : fi(0);
  final fake = same ? fi(0) : Fr(p, u);
  final truth = r.nextBool();
  final shown = truth ? real : fake;
  return h1Ox('$kLimInf {${poly(n)}/${poly(d)}} = ${shown.text}이다.', truth,
      same
          ? '분자와 분모의 차수가 2로 같아 극한값은 최고차항의 계수의 비 ${fyo(real.text)}.'
          : '분자는 일차식, 분모는 이차식이라 분모가 더 빨리 커져요. 분모의 최고차항 x²으로 나누면 분자가 0으로 가서 극한값은 0이에요.');
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _propOx(r),
      2 => _factorChoice(r),
      3 => _infChoice(r),
      _ => _degOx(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final a = nz(r, -4, 4), b = rnd(r, -4, 4);
        if (a == b) continue;
        if (r.nextBool()) {
          return signedQ(r, '${limTo(a)} {${poly(rootsQuad(a, b))}/${xm(a)}}의 값은?', a - b,
              '{0/0} 꼴이라 인수분해해요. ${feul('${xf(a)}${xf(b)}')} ${fro(xm(a))} 약분하면 ${fira(xm(b))} 극한값은 ${fyo(numText(a - b))}.');
        }
        if (a + b == 0) continue;
        final ans = Fr(a - b, 2 * a);
        return frOrSigned(r, '${limTo(a)} {${poly(rootsQuad(a, b))}/${poly([1, 0, -a * a])}}의 값은?', ans, [Fr(a - b, a), Fr(b - a, 2 * a), Fr(a + b, 2 * a), fi(1)],
            '분자는 ${xf(a)}${xf(b)}, 분모는 ${fyo('${xf(a)}${xf(-a)}')}. ${fro(xm(a))} 약분하면 {${xm(b)}/${xm(-a)}}, x = ${feul(numText(a))} 넣으면 ${fyo(ans.text)}.');
      }
    case 1:
      while (true) {
        final p = nz(r, -6, 6), u = nz(r, -4, 4);
        final n = [p, rnd(r, -6, 6), rnd(r, -8, 8)], d = [u, rnd(r, -5, 5), nz(r, -8, 8)];
        final neg = r.nextBool();
        final ans = Fr(p, u);
        return frOrSigned(r, '${neg ? kLimNegInf : kLimInf} {${poly(n)}/${poly(d)}}의 값은?', ans, [Fr(u, p), Fr(n[2], d[2]), fi(0), -ans],
            '분모와 분자를 x²으로 나누면 {1/x}, {1/x²}이 붙은 항은 ${neg ? 'x → −∞일 때도 ' : ''}0으로 가요. 극한값은 최고차항의 계수의 비 ${fyo(ans.text)}.');
      }
    case 2:
      final a = rnd(r, -3, 3), p = nz(r, -5, 5), q = nz(r, -5, 5);
      switch (r.nextInt(3)) {
        case 0:
          final m = nz(r, -3, 3);
          final v = p * q + m * p;
          return signedQ(r, '${limTo(a)} f(x) = ${numText(p)}, ${limTo(a)} g(x) = ${numText(q)}일 때, ${limTo(a)} f(x){g(x)${tail(m)}}의 값은?', v,
              '곱의 성질로 ${numText(p)} × (${numText(q)}${tail(m)}) = ${fyo(numText(v))}.');
        case 1:
          final m = rnd(r, -4, 4), n = rnd(r, -4, 4);
          if (q + n == 0) {
            return signedQ(r, '${limTo(a)} f(x) = ${numText(p)}, ${limTo(a)} g(x) = ${numText(q)}일 때, ${limTo(a)} {2f(x) − g(x)}의 값은?', 2 * p - q,
              '2 × ${par(p)} − ${par(q)} = ${fyo(numText(2 * p - q))}.');
          }
          final ans = Fr(p + m, q + n);
          return frOrSigned(r, '${limTo(a)} f(x) = ${numText(p)}, ${limTo(a)} g(x) = ${numText(q)}일 때, ${limTo(a)} {f(x)${tail(m)}/g(x)${tail(n)}}의 값은?', ans,
              [Fr(p, q == 0 ? 1 : q), Fr(q + n, p + m == 0 ? 1 : p + m), ans + fi(1), -ans],
              '분모의 극한값 ${numText(q)}${tail(n)} = ${fga(numText(q + n))} 0이 아니라 몫의 성질을 써요. 분자는 ${numText(p + m)}, 분모는 ${fira(numText(q + n))} 극한값은 ${fyo(ans.text)}.');
        default:
          final v = p * p - q * q;
          return signedQ(r, '${limTo(a)} f(x) = ${numText(p)}, ${limTo(a)} g(x) = ${numText(q)}일 때, ${limTo(a)} {f(x) + g(x)}{f(x) − g(x)}의 값은?', v,
              '(${numText(p)} + ${par(q)}) × (${numText(p)} − ${par(q)}) = ${fyo(numText(v))}.');
      }
    default:
      final a = nz(r, -3, 3);
      if (r.nextBool()) {
        return numQ('${limTo(a)} {${poly([1, 0, 0, -a * a * a])}/${xm(a)}}의 값은?', 3 * a * a,
            '${poly([1, 0, 0, -a * a * a])} = ${fira('${xf(a)}(${poly([1, a, a * a])})')} 약분하면 ${poly([1, a, a * a])}, x = ${feul(numText(a))} 넣으면 ${fyo(3 * a * a)}.');
      }
      final ans = Fr(3 * a, 2);
      return frOrSigned(r, '${limTo(a)} {${poly([1, 0, 0, -a * a * a])}/${poly([1, 0, -a * a])}}의 값은?', ans, [Fr(3 * a * a, 2), Fr(a, 2), Fr(-3 * a, 2), fi(3 * a)],
          '분자는 ${xf(a)}(${poly([1, a, a * a])}), 분모는 ${fyo('${xf(a)}${xf(-a)}')}. 약분하고 x = ${feul(numText(a))} 넣으면 ${3 * a * a} ÷ ${par(2 * a)} = ${fyo(ans.text)}.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = rnd(r, 1, 4), a = rnd(r, -3, 5);
      final b = c * c - a;
      if (r.nextBool()) {
        final ans = Fr(1, 2 * c);
        return frChoice(r, '${limTo(a)} {√{${lin(1, b)}} − $c/${xm(a)}}의 값은?', ans, [Fr(1, c), fi(2 * c), Fr(1, 4 * c), fi(c)],
            '{0/0} 꼴이라 분자를 유리화해요. 분모 · 분자에 √{${lin(1, b)}} + ${feul(c)} 곱하면 분자는 ${lin(1, b)} − ${c * c} = ${fga(xm(a))} 돼요. '
            '약분하면 {1/√{${lin(1, b)}} + $c}, x = ${feul(numText(a))} 넣으면 {1/$c + $c} = ${fyo(ans.text)}.');
      }
      return numQ('${limTo(a)} {${xm(a)}/√{${lin(1, b)}} − $c}의 값은?', 2 * c,
          '분모를 유리화해요. 분모 · 분자에 √{${lin(1, b)}} + ${feul(c)} 곱하면 분모는 ${fga(xm(a))} 되어 약분돼요. 남은 √{${lin(1, b)}} + ${fen(c)} x → ${numText(a)}일 때 $c + $c = ${fyo(2 * c)}.');
    case 1:
      if (r.nextBool()) {
        final p = nz(r, -7, 7);
        final ans = Fr(p, 2);
        return frOrSigned(r, '$kLimInf (√{${poly([1, p, 0])}} − x)의 값은?', ans, [fi(p), Fr(-p, 2), fi(0), Fr(p, 4)],
            '∞ − ∞ 꼴이라 √{${poly([1, p, 0])}} + x를 분모 · 분자에 곱해요. 분자는 ${poly([1, p, 0])} − x² = ${fga(coefOf(p, 'x'))} 되고, '
            '분모 · 분자를 x로 나누면 분자는 ${fga(numText(p))} 되고 분모는 1 + 1 = 2에 가까워져요. 극한값은 ${fyo(ans.text)}.');
      }
      while (true) {
        final p = rnd(r, -6, 6), q = rnd(r, -6, 6), s = rnd(r, -6, 6), t = rnd(r, -6, 6);
        if (p == s) continue;
        final ans = Fr(p - s, 2);
        return frOrSigned(r, '$kLimInf (√{${poly([1, p, q])}} − √{${poly([1, s, t])}})의 값은?', ans, [fi(p - s), Fr(s - p, 2), fi(0), Fr(q - t, 2)],
            '두 근호의 합을 분모 · 분자에 곱하면 분자는 (${poly([1, p, q])}) − (${poly([1, s, t])}) = ${fyo(poly([p - s, q - t]))}. '
            '분모 · 분자를 x로 나누면 분모는 1 + 1 = 2로 가요. 극한값은 ${fyo(ans.text)}.');
      }
    case 2:
      while (true) {
        final m = rnd(r, 1, 4), p = nz(r, -6, 6), k = nz(r, -4, 4), q = rnd(r, -5, 5);
        if (k == m) continue;
        final ans = k - m;
        final top = '√{${poly([m * m, 0, p])}} ${k > 0 ? '+' : '−'} ${coefOf(k.abs(), 'x')}';
        return signedQ(r, '$kLimNegInf {$top/${lin(1, q)}}의 값은?', ans,
            'x = −t로 놓으면 t → ∞이고 √{${poly([m * m, 0, p])}} = √{${poly([m * m, 0, p], 't')}}예요. 분모 · 분자를 t로 나누면 분자는 $m ${k > 0 ? '−' : '+'} ${k.abs()}에, '
            '분모는 −1에 가까워져요. 극한값은 ${par(m - k)} ÷ (−1) = ${fyo(numText(ans))}. x < 0이라 √{x²} = −x인 것이 핵심이에요.');
      }
    default:
      if (r.nextBool()) {
        final a = nz(r, -4, 4);
        final ans = Fr(-1, a * a);
        final c = a.abs() == 1 ? '1' : '{1/${a.abs()}}';
        final inner = a > 0 ? '{1/${lin(1, a)}} − $c' : '{1/${lin(1, a)}} + $c';
        final den = a == 1 ? lin(1, a) : a == -1 ? '−(${lin(1, a)})' : '${numText(a)}(${lin(1, a)})';
        return frChoice(r, '${limTo(0)} {1/x}($inner)의 값은?', ans, [Fr(1, a * a), Fr(-1, a), Fr(1, a), fi(0)],
            '괄호 안을 통분하면 {−x/$den}예요. {1/x}를 곱하면 x가 약분되어 {−1/$den}, '
            'x = 0을 넣으면 ${fyo(ans.text)}.');
      }
      final p = nz(r, -8, 8);
      final ans = Fr(p, 2);
      return frOrSigned(r, '$kLimInf x(√{${poly([1, 0, p])}} − x)의 값은?', ans, [fi(p), Fr(-p, 2), fi(0), Fr(p, 4)],
          '∞ × 0 꼴이에요. √{${poly([1, 0, p])}} + x를 분모 · 분자에 곱하면 {${coefOf(p, 'x')}/√{${poly([1, 0, p])}} + x}가 되고, 분모 · 분자를 x로 나누면 분자는 ${fga(numText(p))} 되고 분모는 2에 가까워져요. 극한값은 ${fyo(ans.text)}.');
  }
}

final ElemTree _h2Limit2 = manuscriptTree(
  id: '고2-극한-02',
  title: '극한의 성질과 부정형',
  codes: _codesLim,
  summary: '극한값이 실수로 있으면 합 · 차 · 곱 · 몫(분모의 극한값 ≠ 0)의 극한은 극한값끼리 계산해요. {0/0}은 인수분해 · 유리화로 0이 되는 인수를 없애고, '
      '{∞/∞}는 분모의 최고차항으로 나누고, ∞ − ∞는 유리화나 통분으로 바꿔요.',
  stages: [
    stage('고2-극한-02', 'check', _check, '개념 이해', 25, 'H2-LI-02-K', _t2Check),
    stage('고2-극한-02', 'compute', _c, '극한의 성질 · {0/0} 인수분해 · {∞/∞}', 40, 'H2-LI-02-C', _t2Calc),
    stage('고2-극한-02', 'compute2', _c, '유리화 · ∞ − ∞ · x → −∞의 근호 · ∞ × 0', 50, 'H2-LI-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 미정계수의 결정과 극한의 대소 관계 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('lim_{x→a} {f(x)/g(x)} = α(α는 실수)이고 lim_{x→a} g(x) = 0이면 lim_{x→a} f(x) = 0이다.', true,
      'f(x) = {f(x)/g(x)} × g(x)라서 lim_{x→a} f(x) = α × 0 = 0이에요. 분모가 0으로 가면 분자도 0으로 가야 극한값이 있어요.'),
  ('lim_{x→a} {f(x)/g(x)} = α(α는 실수)이고 lim_{x→a} f(x) = 0이면 lim_{x→a} g(x) = 0이다.', false,
      'α = 0일 때는 성립하지 않아요. 예를 들어 f(x) = x, g(x) = 1이면 lim_{x→0} {f(x)/g(x)} = 0이지만 g(x)는 1에 가까워져요.'),
  ('lim_{x→a} {f(x)/g(x)} = α(α ≠ 0)이고 lim_{x→a} f(x) = 0이면 lim_{x→a} g(x) = 0이다.', true,
      'g(x) = f(x) ÷ {f(x)/g(x)}라서 lim_{x→a} g(x) = 0 ÷ α = 0이에요. 분자가 0으로 가고 극한값이 0이 아니면 분모도 0으로 가요.'),
  ('a에 가까운 모든 x에 대하여 f(x) ≤ g(x)이고 lim_{x→a} f(x) = α, lim_{x→a} g(x) = β이면 α ≤ β이다.', true, '함수의 극한의 대소 관계예요. 크기 관계는 극한값에도 그대로 이어져요.'),
  ('a에 가까운 모든 x에 대하여 f(x) < g(x)이고 lim_{x→a} f(x) = α, lim_{x→a} g(x) = β이면 반드시 α < β이다.', false,
      '등호가 생길 수 있어요. 예를 들어 x ≠ 0에서 0 < x²이지만 x → 0일 때 두 극한값은 모두 0이에요.'),
  ('a에 가까운 모든 x에 대하여 f(x) ≤ h(x) ≤ g(x)이고 lim_{x→a} f(x) = lim_{x→a} g(x) = α이면 lim_{x→a} h(x) = α이다.', true,
      '양쪽에서 같은 값으로 조여 오면 가운데 함수도 그 값으로 가요. 함수의 극한의 대소 관계에서 나오는 성질이에요.'),
  ('다항함수 f(x)에 대하여 lim_{x→∞} {f(x)/x} = 3이면 f(x)는 이차함수이다.', false,
      '{f(x)/x}가 실수 3에 가까워지려면 f(x)는 일차함수이고 최고차항이 3x여야 해요. 이차 이상이면 발산해요.'),
  ('다항함수 f(x)에 대하여 lim_{x→1} {f(x)/x − 1}의 값이 존재하면 f(1) = 0이다.', true,
      '분모가 0으로 가는데 극한값이 있으니 분자도 0으로 가요. 다항함수라 lim_{x→1} f(x) = f(1) = 0이에요.'),
  ('다항함수 f(x)에 대하여 lim_{x→1} {f(x)/x − 1} = 3이면 f(1) = 3이다.', false,
      '분모가 0으로 가니 분자도 0으로 가야 해요. 그래서 f(1) = 0이고, 3은 f(x)를 x − 1로 나눈 몫의 x = 1에서의 값이에요.'),
  ('lim_{x→a} f(x)g(x)가 존재하면 lim_{x→a} f(x)와 lim_{x→a} g(x)가 모두 존재한다.', false,
      'f(x) = x, g(x) = {1/x}이면 x → 0일 때 g(x)는 발산하지만 f(x)g(x) = 1이라 극한값이 있어요.'),
  ('a에 가까운 모든 x에 대하여 f(x) ≤ h(x) ≤ g(x)이고 lim_{x→a} f(x) = lim_{x→a} g(x) = α이어도 lim_{x→a} h(x)는 존재하지 않을 수 있다.', false,
      '양쪽이 같은 값 α로 조여 오면 h(x)도 반드시 α로 가요. 존재하지 않을 수 없어요.'),
  ('x > 0인 모든 실수 x에 대하여 3x − 1 ≤ f(x) ≤ 3x + 1이면 lim_{x→∞} {f(x)/x} = 3이다.', true,
      '각 변을 x로 나누면 3 − {1/x} ≤ {f(x)/x} ≤ 3 + {1/x}이고 양쪽이 모두 3으로 가요.'),
];

/// x² + px + q = (x − a)(x − b) 꼴의 미정계수.
(int, int, int, int) _coefPQ(Random r) {
  while (true) {
    final a = rnd(r, -4, 4), b = rnd(r, -4, 4);
    if (a == b) continue;
    return (a, b, -(a + b), a * b);
  }
}

ElemProblem _coefOx(Random r) {
  final (a, b, p, q) = _coefPQ(r);
  final truth = r.nextBool();
  final shown = truth ? p + q : p + q + pick<int>(r, const [1, -1, 2, -2]);
  return h1Ox('${limTo(a)} {x² + px + q/${xm(a)}} = ${numText(a - b)}일 때, 상수 p, q에 대하여 p + q = ${numText(shown)}이다.', truth,
      '분모가 0으로 가니 분자도 0으로 가야 해요. x² + px + q는 ${feul(xm(a))} 인수로 가져 ${xf(a)}(x − k)로 놓으면 극한값은 ${numText(a)} − k = ${numText(a - b)}, k = ${fyo(numText(b))}. '
      '그래서 x² + px + q = ${poly(rootsQuad(a, b))}, p = ${numText(p)}, q = ${fira(numText(q))} p + q = ${fyo(numText(p + q))}.');
}

ElemProblem _coefChoice(Random r) {
  final (a, b, p, q) = _coefPQ(r);
  return intChoice(r, '${limTo(a)} {x² + px + q/${xm(a)}} = ${numText(a - b)}일 때, 상수 p, q에 대하여 p + q의 값은?', p + q,
      'x → ${numText(a)}일 때 분모가 0으로 가니 분자도 0으로 가요. 분자를 ${xf(a)}(x − k)로 놓으면 ${numText(a)} − k = ${numText(a - b)}에서 k = ${fyo(numText(b))}. '
      '분자는 ${fira(poly(rootsQuad(a, b)))} p = ${numText(p)}, q = ${numText(q)}, p + q = ${fyo(numText(p + q))}.',
      extra: [p - q, q - p, a - b]);
}

/// 함수의 극한의 대소 관계(x → ∞).
ElemProblem _sandChoice(Random r) {
  final k = nz(r, -5, 5), p = rnd(r, -6, 0), q = rnd(r, 1, 6), m = nz(r, -4, 4), n = rnd(r, -5, 5);
  final ans = Fr(k, m);
  return frChoice(r, 'x > 0인 모든 실수 x에 대하여 ${lin(k, p)} ≤ f(x) ≤ ${lin(k, q)}일 때, $kLimInf {f(x)/${lin(m, n)}}의 값은?', ans,
      [Fr(m, k), Fr(p, m), Fr(q, m), fi(k), -ans],
      '각 변을 ${fro(lin(m, n))} 나누어 x → ∞로 보내면 양쪽 끝이 모두 ${numText(k)} ÷ ${par(m)}에 가까워져요. 함수의 극한의 대소 관계로 극한값은 ${fyo(ans.text)}.',
  );
}

/// 다항함수 결정 O/X: lim f(x)/x² = c, lim_{x→0} f(x)/x = d → f(x) = cx² + dx.
ElemProblem _polyDegOx(Random r) {
  final c = nz(r, -4, 4), d = nz(r, -5, 5), t = rnd(r, 1, 3);
  final v = c * t * t + d * t;
  final truth = r.nextBool();
  final shown = truth ? v : v + pick<int>(r, [c, -c, d, 1]);
  return h1Ox('다항함수 f(x)가 $kLimInf {f(x)/x²} = ${numText(c)}, ${limTo(0)} {f(x)/x} = ${feul(numText(d))} 만족시키면 f($t) = ${numText(shown)}이다.',
      truth,
      '첫 식에서 f(x)는 이차함수이고 최고차항은 ${fyo(coefOf(c, 'x²'))}. 둘째 식은 분모가 0으로 가니 f(0) = 0이고, f(x) = ${coefOf(c, 'x²')} + bx로 놓으면 극한값 b = ${fyo(numText(d))}. '
      'f(x) = ${poly([c, d, 0])}, f($t) = ${fyo(numText(v))}.');
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _coefOx(r),
      2 => _coefChoice(r),
      3 => _sandChoice(r),
      _ => _polyDegOx(r),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b, p, q) = _coefPQ(r);
      final what = r.nextInt(3);
      final (label, ans) = switch (what) { 0 => ('p + q', p + q), 1 => ('pq', p * q), _ => ('q', q) };
      return signedQ(r, '${limTo(a)} {x² + px + q/${xm(a)}} = ${numText(a - b)}일 때, 상수 p, q에 대하여 $label의 값은?', ans,
          '분모가 0으로 가니 분자도 0으로 가야 해요. 분자를 ${xf(a)}(x − k)로 놓으면 극한값 ${numText(a)} − k = ${numText(a - b)}에서 k = ${fyo(numText(b))}. '
          '분자는 ${fira(poly(rootsQuad(a, b)))} p = ${numText(p)}, q = ${numText(q)}이고 $label = ${fyo(numText(ans))}.');
    case 1:
      final (a, b, p, q) = _coefPQ(r);
      final v = Fr(1, a - b);
      return signedQ(r, '${limTo(a)} {${xm(a)}/x² + px + q} = ${v.text}일 때, 상수 p, q에 대하여 p + q의 값은?', p + q,
          '극한값이 0이 아닌데 분자가 0으로 가니 분모도 0으로 가야 해요. 분모를 ${xf(a)}(x − k)로 놓으면 극한값은 {1/${numText(a)} − k}라 ${numText(a)} − k = ${numText(a - b)}, k = ${fyo(numText(b))}. '
          '분모는 ${fira(poly(rootsQuad(a, b)))} p + q = ${numText(p)} + ${par(q)} = ${fyo(numText(p + q))}.');
    case 2:
      final q = rnd(r, 1, 4), a = rnd(r, -4, 5);
      final p = q * q - a;
      final v = Fr(1, 2 * q);
      return signedQ(r, '${limTo(a)} {√{x + p} − q/${xm(a)}} = ${v.text}일 때, 상수 p, q에 대하여 p + q의 값은? (단, q > 0)', p + q,
          '분모가 0으로 가니 분자도 0으로 가야 해서 √{${numText(a)} + p} = q예요. 유리화하면 극한값은 {1/√{${numText(a)} + p} + q} = {1/2q}라서 {1/2q} = ${v.text}, q = ${fyo(q)}. '
          '${numText(a)} + p = ${fira(q * q)} p = ${numText(p)}, p + q = ${fyo(numText(p + q))}.');
    default:
      final k = nz(r, -5, 5), m = nz(r, -4, 4);
      if (r.nextBool()) {
        final p = rnd(r, -5, 0), q = rnd(r, 1, 5), n = rnd(r, -5, 5);
        final ans = Fr(k, m);
        return frOrSigned(r, 'x > 0인 모든 실수 x에 대하여 ${lin(k, p)} ≤ f(x) ≤ ${lin(k, q)}일 때, $kLimInf {f(x)/${lin(m, n)}}의 값은?', ans,
            [Fr(m, k), fi(k), -ans, Fr(q, m)],
            '각 변을 x로 나누고 분모도 x로 나누면 양쪽 끝이 모두 ${numText(k)} ÷ ${par(m)}에 가까워져요. 그래서 극한값은 ${fyo(ans.text)}.');
      }
      final p = rnd(r, -5, 0), q = rnd(r, 1, 5), n = rnd(r, -5, 5), s = nz(r, -5, 5);
      final ans = Fr(k, m);
      return frOrSigned(r, '모든 실수 x에 대하여 ${poly([k, 0, p])} ≤ f(x) ≤ ${poly([k, 0, q])}일 때, $kLimInf {f(x)/${poly([m, n, s])}}의 값은?', ans,
          [Fr(m, k), fi(k), -ans, Fr(q, s)],
          '각 변을 x²으로 나누면 양쪽 끝이 모두 ${numText(k)}에, 분모 ÷ x²은 ${numText(m)}에 가까워져요. 극한값은 ${numText(k)} ÷ ${par(m)} = ${fyo(ans.text)}.');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final p = nz(r, -3, 3), a = rnd(r, -3, 3), e = rnd(r, -3, 3), t = rnd(r, -3, 3);
        if (a == e || t == a) continue;
        final q = p * (a - e);
        final ans = p * (t - a) * (t - e);
        return signedQ(r, '다항함수 f(x)가 $kLimInf {f(x)/x² + 1} = ${numText(p)}, ${limTo(a)} {f(x)/${xm(a)}} = ${feul(numText(q))} 만족시킬 때, f(${numText(t)})의 값은?', ans,
            '첫 식에서 f(x)는 최고차항이 ${coefOf(p, 'x²')}인 이차함수예요. 둘째 식은 분모가 0으로 가니 f(${numText(a)}) = 0이라 f(x) = ${coefOf(p, '${xf(a)}(x − k)')}로 놓아요. '
            '극한값은 ${numText(p)}(${numText(a)} − k) = ${fira(numText(q))} k = ${fyo(numText(e))}. f(${numText(t)}) = ${numText(p)} × ${par(t - a)} × ${par(t - e)} = ${fyo(numText(ans))}.');
      }
    case 1:
      final k = nz(r, -3, 3), m = nz(r, -4, 4), n = nz(r, -5, 5), t = pick<int>(r, const [-2, -1, 1, 2]);
      final ans = k * t * t * t + m * t * t + n * t;
      return signedQ(r, '다항함수 f(x)가 $kLimInf {f(x)${termS(-k, 'x³')}/x²} = ${numText(m)}, ${limTo(0)} {f(x)/x} = ${feul(numText(n))} 만족시킬 때, f(${numText(t)})의 값은?', ans,
          '첫 식에서 ${fen('f(x)${termS(-k, 'x³')}')} 최고차항이 ${fwa(coefOf(m, 'x²'))} 같은 이차식이라 f(x) = ${poly([k, m, 0, 0])} + bx + c로 놓아요. '
          '둘째 식에서 분모가 0으로 가니 c = f(0) = 0이고 극한값 b = ${fyo(numText(n))}. f(x) = ${fira(poly([k, m, n, 0]))} f(${numText(t)}) = ${fyo(numText(ans))}.');
    case 2:
      final p = nz(r, -5, 5), a = rnd(r, -3, 3), m = rnd(r, -4, 4);
      final ans = (a + m) * p;
      return signedQ(r, '모든 실수 x에 대하여 |f(x) ${p > 0 ? '−' : '+'} ${p.abs()}| ≤ ${xf(a)}²일 때, ${limTo(a)} ${m == 0 ? 'xf(x)' : '(${lin(1, m)})f(x)'}의 값은?', ans,
          '절댓값을 풀면 ${numText(p)} − ${xf(a)}² ≤ f(x) ≤ ${numText(p)} + ${xf(a)}²이에요. 양쪽 끝이 x → ${numText(a)}일 때 모두 ${numText(p)}에 가까워지니 lim f(x) = ${fyo(numText(p))}. '
              '그래서 극한값은 (${numText(a)}${tail(m)}) × ${par(p)} = ${fyo(numText(ans))}.');
    default:
      final k = rnd(r, 1, 4), p = rnd(r, 1, 5), q = rnd(r, 1, 5), m = nz(r, -4, 4), n = rnd(r, -6, 6);
      final ans = Fr(k * k, m);
      return frChoice(r, 'x > 0인 모든 실수 x에 대하여 ${lin(k, -p)} < f(x) < ${lin(k, q)}일 때, $kLimInf {{f(x)}²/${poly([m, 0, n])}}의 값은?', ans,
          [Fr(k, m), Fr(m, k * k), fi(k * k), -ans, Fr(2 * k, m)],
          'x가 충분히 크면 ${lin(k, -p)} > 0이라 각 변을 제곱해도 크기가 그대로예요. 각 변을 x로 나누면 양쪽 끝이 ${numText(k)}에 가까워지니 $kLimInf {f(x)/x} = ${fyo(k)}. '
          '{{f(x)}²/${poly([m, 0, n])}}의 분모 · 분자를 x²으로 나누면 극한값은 ${k * k} ÷ ${par(m)} = ${fyo(ans.text)}.');
  }
}

final ElemTree _h2Limit3 = manuscriptTree(
  id: '고2-극한-03',
  title: '미정계수의 결정과 극한의 대소 관계',
  codes: _codesLim,
  summary: '분모가 0으로 가는데 극한값이 있으면 분자도 0으로 가요. 분자가 0으로 가고 극한값이 0이 아니면 분모도 0으로 가요. '
      '양쪽 함수가 같은 값으로 조여 오면 가운데 함수의 극한값도 그 값이에요.',
  stages: [
    stage('고2-극한-03', 'check', _check, '개념 이해', 25, 'H2-LI-03-K', _t3Check),
    stage('고2-극한-03', 'compute', _c, '미정계수 · 유리화 조건 · 대소 관계', 45, 'H2-LI-03-C', _t3Calc),
    stage('고2-극한-03', 'compute2', _c, '다항함수의 결정 · 조이기', 55, 'H2-LI-03-D', _t3Deep),
  ],
);

// ───────────────────────── 04 함수의 연속과 불연속 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('함수 f(x)가 x = a에서 연속이려면 f(a)가 정의되고, lim_{x→a} f(x)가 존재하고, lim_{x→a} f(x) = f(a)이어야 한다.', true,
      '연속의 세 조건이에요. 하나라도 빠지면 x = a에서 불연속이에요.'),
  ('f(a)가 정의되고 lim_{x→a} f(x)가 존재하면 함수 f(x)는 x = a에서 연속이다.', false, '극한값과 함숫값이 같아야 해요. 그래프에 구멍이 있고 점이 따로 떨어져 있으면 두 값이 달라요.'),
  ('다항함수는 모든 실수 x에서 연속이다.', true, '상수함수와 y = x가 연속이고, 연속함수의 합 · 차 · 곱은 연속이라 다항함수는 어디서나 연속이에요.'),
  ('함수 f(x) = {1/x − 1}은 모든 실수 x에서 연속이다.', false, 'x = 1에서 분모가 0이라 f(1)이 정의되지 않아요. x = 1에서 불연속이고 나머지 실수에서는 연속이에요.'),
  ('두 함수 f(x), g(x)가 x = a에서 연속이면 f(x) + g(x)와 f(x)g(x)도 x = a에서 연속이다.', true, '극한의 성질로 합과 곱의 극한값이 함숫값의 합과 곱이 되어 연속이에요.'),
  ('두 함수 f(x), g(x)가 x = a에서 연속이면 {f(x)/g(x)}도 x = a에서 항상 연속이다.', false, 'g(a) = 0이면 {f(x)/g(x)}는 x = a에서 정의되지 않아요. g(a) ≠ 0일 때만 연속이에요.'),
  ('함수 f(x) = √{x}는 구간 [0, ∞)에서 연속이다.', true, 'x > 0인 모든 점에서 연속이고 x = 0에서는 우극한 0이 f(0)과 같아요.'),
  ('두 함수 f(x), g(x)가 모두 x = a에서 불연속이면 f(x) + g(x)도 반드시 x = a에서 불연속이다.', false,
      'f(x) = cases{0 | x < 0 ; 1 | x ≥ 0}이고 g(x) = 1 − f(x)이면 둘 다 x = 0에서 불연속이지만 f(x) + g(x) = 1은 연속이에요.'),
  ('함수 f(x)가 x = a에서 연속이면 함수 |f(x)|도 x = a에서 연속이다.', true, '|f(x)|의 극한값은 |f(a)|이고 함숫값도 |f(a)|라서 연속이에요.'),
  ('함수 |f(x)|가 x = a에서 연속이면 함수 f(x)도 x = a에서 연속이다.', false,
      'f(x) = cases{−1 | x < 0 ; 1 | x ≥ 0}이면 |f(x)| = 1은 연속이지만 f(x)는 x = 0에서 불연속이에요.'),
  ('함수 f(x)가 열린구간 (a, b)에서 연속이고 lim_{x→a+} f(x) = f(a), lim_{x→b−} f(x) = f(b)이면 f(x)는 닫힌구간 [a, b]에서 연속이다.', true,
      '닫힌구간에서 연속이라는 뜻이 바로 이것이에요. 양 끝에서는 안쪽에서 다가가는 한쪽 극한만 봐요.'),
  ('lim_{x→a} f(x)가 존재하면 함수 f(x)는 x = a에서 연속이다.', false, '극한값이 있어도 f(a)가 없거나 극한값과 다르면 불연속이에요.'),
];

/// f(x) = cases{{(x − a)(x − b)/x − a} | x ≠ a ; k | x = a}.
(int, int, String) _removable(Random r) {
  while (true) {
    final a = rnd(r, -4, 4), b = rnd(r, -4, 4);
    if (a == b) continue;
    return (a, b, piecesAt('f', a, '{${poly(rootsQuad(a, b))}/${xm(a)}}', 'k'));
  }
}

ElemProblem _removableOx(Random r) {
  final (a, b, def) = _removable(r);
  final truth = r.nextBool();
  final shown = truth ? a - b : pick<int>(r, [b - a, a + b, 0, a - b + 1].where((v) => v != a - b).toList());
  return h1Ox('함수 $def가 x = ${numText(a)}에서 연속이면 k = ${numText(shown)}이다.', truth,
      '연속이려면 ${fga('f(${numText(a)})')} 극한값과 같아야 해요. 분자를 ${fro('${xf(a)}${xf(b)}')} 인수분해해 약분하면 극한값은 ${numText(a)} − ${par(b)} = ${fyo(numText(a - b))}. 그래서 k = ${fyo(numText(a - b))}.');
}

/// x < a에서 mx + k, x ≥ a에서 x² + q.
ElemProblem _pieceContOx(Random r) {
  final a = nz(r, -3, 3), m = nz(r, -3, 3), q = rnd(r, -5, 5);
  final k = a * a + q - m * a;
  final truth = r.nextBool();
  final shown = truth ? k : k + pick<int>(r, const [1, -1, 2, -2]);
  final def = pieces('f', [(xLt(a), '${coefOf(m, 'x')} + k'), (xGe(a), poly([1, 0, q]))]);
  return h1Ox('함수 $def가 x = ${numText(a)}에서 연속이면 k = ${numText(shown)}이다.', truth,
      '좌극한 ${numText(m)} × ${par(a)} + k와 우극한(함숫값) ${par(a)}²${tail(q)} = ${fga(numText(a * a + q))} 같아야 해요. ${numText(m * a)} + k = ${fira(numText(a * a + q))} k = ${fyo(numText(k))}.');
}

ElemProblem _discontSumChoice(Random r) {
  while (true) {
    final p = nz(r, -3, 3), q = rnd(r, -5, 5), a = rnd(r, -4, 4), b = rnd(r, -4, 4);
    if (a == b) continue;
    return intChoice(r, '함수 f(x) = {${lin(p, q)}/${poly(rootsQuad(a, b))}}에 대하여 f(x)가 불연속인 모든 x의 값의 합은?', a + b,
        '유리함수는 분모가 0이 아닌 모든 실수에서 연속이에요. 분모 ${poly(rootsQuad(a, b))} = ${fga('${xf(a)}${xf(b)}')} 0이 되는 x = ${numText(a)}, x = ${numText(b)}에서는 함숫값이 없어 불연속이라 합은 ${fyo(numText(a + b))}.',
        extra: [a * b, -(a + b)]);
  }
}

ElemProblem _graphCountChoice(Random r) {
  final cuts = cutsOf(r, 3);
  final kinds = [for (var i = 0; i < 3; i++) rnd(r, 0, 4)];
  final g = stepGraph(r, cuts, kinds);
  final askCont = r.nextBool();
  final ans = g.joints.where((j) => askCont ? !j.continuous : !j.hasLimit).length;
  return countChoice(r, '$_graphHead 열린구간 (−4, 4)에서 ${askCont ? '함수 f(x)가 불연속인' : 'lim_{x→a} f(x)가 존재하지 않는'} ${askCont ? 'x' : '실수 a'}의 개수는?', ans,
      '${[for (final j in g.joints) jointWhy(j)].join('. ')}. 나머지 점에서는 선분이 이어져 연속이라 ${askCont ? '불연속인 곳' : '극한값이 없는 곳'}은 $ans개예요.',
      figure: g.figure());
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _removableOx(r),
      2 => _pieceContOx(r),
      3 => _discontSumChoice(r),
      _ => _graphCountChoice(r),
    };

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b, def) = _removable(r);
      return signedQ(r, '함수 $def가 x = ${numText(a)}에서 연속일 때, 상수 k의 값은?', a - b,
          '연속이려면 ${limTo(a)} f(x) = f(${numText(a)})여야 해요. 분자 = ${fira('${xf(a)}${xf(b)}')} 약분하면 극한값은 ${fyo(numText(a - b))}. k = ${fyo(numText(a - b))}.');
    case 1:
      final a = nz(r, -3, 3), k = nz(r, -4, 4), p = rnd(r, -5, 5);
      final q = k * a + p - a * a;
      final def = pieces('f', [(xLt(a), 'kx${tail(p)}'), (xGe(a), poly([1, 0, q]))]);
      return signedQ(r, '함수 $def가 모든 실수 x에서 연속일 때, 상수 k의 값은?', k,
          '각 구간에서는 다항함수라 연속이니 x = ${numText(a)}에서만 보면 돼요. 좌극한 ${fwa('${coefOf(a, 'k')}${tail(p)}')} f(${numText(a)}) = ${fga(numText(a * a + q))} 같아야 하니 '
          '${a == 1 ? '' : '${coefOf(a, 'k')} = ${fira(numText(a * a + q - p))} '}k = ${fyo(numText(k))}.');
    case 2:
      while (true) {
        final c1 = rnd(r, -3, 1), c2 = rnd(r, c1 + 1, 3), bb = nz(r, -3, 3);
        if (c2 == 0) continue;
        final e = bb * c2 - c2 * c2;
        final aa = bb * c1 - c1;
        final def = pieces('f', [(xLt(c1), 'x + a'), (xBetween(c1, c2), 'bx'), (xGe(c2), poly([1, 0, e]))]);
        return signedQ(r, '함수 $def가 모든 실수 x에서 연속일 때, 상수 a, b에 대하여 a + b의 값은?', aa + bb,
            'x = ${numText(c2)}에서 ${coefOf(c2, 'b')} = ${par(c2)}²${tail(e)} = ${fira(numText(c2 * c2 + e))} b = ${fyo(numText(bb))}. '
            'x = ${numText(c1)}에서 ${numText(c1)} + a = ${numText(c1)} × ${par(bb)} = ${fira(numText(bb * c1))} a = ${fyo(numText(aa))}. a + b = ${fyo(numText(aa + bb))}.');
      }
    default:
      final a = nz(r, -3, 3), k = rnd(r, -5, 5);
      final c = -a * a - k * a;
      int m, n;
      do {
        m = rnd(r, -3, 3);
        n = rnd(r, -3, 3);
      } while (m == n);
      final def = pieces('f', [(xLt(a), numText(m)), (xGe(a), numText(n))]);
      return signedQ(r, '함수 $def와 함수 g(x) = x² + kx${tail(c)}에 대하여 함수 f(x)g(x)가 모든 실수 x에서 연속일 때, 상수 k의 값은?', k,
          'f(x)g(x)는 x = ${numText(a)}에서만 따져요. 좌극한은 ${numText(m)} × g(${numText(a)}), 함숫값과 우극한은 ${numText(n)} × ${fyo('g(${numText(a)})')}. '
          '${numText(m)} ≠ ${fira(numText(n))} g(${numText(a)}) = 0이어야 해요. ${par(a)}²${termS(a, 'k')}${tail(c)} = 0에서 k = ${fyo(numText(k))}.');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = rnd(r, 1, 4), a = rnd(r, -3, 5);
      final b = c * c - a;
      final ans = Fr(1, 2 * c);
      return frChoice(r, '함수 ${piecesAt('f', a, '{√{${lin(1, b)}} − $c/${xm(a)}}', 'k')}가 x = ${numText(a)}에서 연속일 때, 상수 k의 값은?', ans,
          [Fr(1, c), fi(2 * c), Fr(1, 4 * c), fi(c), fi(0)],
          '연속이려면 k가 극한값과 같아야 해요. 분자를 유리화하면 {${xm(a)}/${xf(a)}(√{${lin(1, b)}} + $c)}, 약분하고 x = ${feul(numText(a))} 넣으면 {1/$c + $c} = ${fyo(ans.text)}.');
    case 1:
      final (a, b, p, q) = _coefPQ(r);
      final v = a - b;
      if (r.nextBool()) {
        return signedQ(r, '모든 실수 x에 대하여 ${xf(a)}f(x) = x² + px + q를 만족시키는 연속함수 f(x)가 f(${numText(a)}) = ${feul(numText(v))} 만족시킬 때, 상수 p, q에 대하여 p + q의 값은?', p + q,
            'x = ${feul(numText(a))} 넣으면 좌변이 0이라 x² + px + q는 ${feul(xm(a))} 인수로 가져요. ${xf(a)}(x − k)로 놓으면 x ≠ ${numText(a)}에서 f(x) = x − k이고, '
            '연속이니 f(${numText(a)}) = ${numText(a)} − k = ${numText(v)}, k = ${fyo(numText(b))}. 우변은 ${fira(poly(rootsQuad(a, b)))} p + q = ${fyo(numText(p + q))}.');
      }
      return signedQ(r, '함수 ${piecesAt('f', a, '{x² + px + q/${xm(a)}}', numText(v))}가 x = ${numText(a)}에서 연속일 때, 상수 p, q에 대하여 pq의 값은?', p * q,
          '연속이니 극한값이 ${fro(numText(v))} 있어요. 분모가 0으로 가니 분자도 0으로 가서 분자 = ${xf(a)}(x − k)이고 극한값 ${numText(a)} − k = ${numText(v)}, k = ${fyo(numText(b))}. '
          '분자는 ${fira(poly(rootsQuad(a, b)))} pq = ${numText(p)} × ${par(q)} = ${fyo(numText(p * q))}.');
    case 2:
      final cuts = cutsOf(r, 2);
      final c1 = cuts[0], c2 = cuts[1];
      int m1, m2, m3;
      do {
        m1 = rnd(r, -3, 3);
        m2 = rnd(r, -3, 3);
        m3 = rnd(r, -3, 3);
      } while (m1 == m2 || m2 == m3);
      final t = pick<int>(r, [for (var v = -4; v <= 5; v++) if (v != c1 && v != c2) v]);
      final ans = (t - c1) * (t - c2);
      final def = pieces('f', [(xLt(c1), numText(m1)), (xBetween(c1, c2), numText(m2)), (xGe(c2), numText(m3))]);
      return signedQ(r, '함수 $def와 이차함수 g(x) = x² + px + q에 대하여 함수 f(x)g(x)가 모든 실수 x에서 연속일 때, g(${numText(t)})의 값은?', ans,
          'f(x)가 끊기는 x = ${numText(c1)}, x = ${numText(c2)}에서 좌극한과 우극한의 f(x) 값이 다르니 g(${numText(c1)}) = 0, g(${numText(c2)}) = 0이어야 해요. '
          '그래서 g(x) = ${xf(c1)}${xf(c2)}, g(${numText(t)}) = ${par(t - c1)} × ${par(t - c2)} = ${fyo(numText(ans))}.');
    default:
      final n = rnd(r, 2, 30);
      var kMax = 0;
      while ((kMax + 1) * (kMax + 1) < n) {
        kMax++;
      }
      final ans = 2 * kMax + 1;
      return numQ('함수 f(x) = {x + 1/x² − 2kx + $n}이 모든 실수 x에서 연속이 되도록 하는 정수 k의 개수는?', ans,
          '유리함수라 분모가 0이 되는 실수 x가 없어야 해요. 판별식 {D/4} = k² − $n < 0이라 k² < $n, 정수 k는 −$kMax부터 $kMax까지 $ans개예요.');
  }
}

final ElemTree _h2Limit4 = manuscriptTree(
  id: '고2-극한-04',
  title: '함수의 연속과 불연속',
  codes: _codesCont,
  summary: 'f(a)가 있고, 극한값이 있고, 두 값이 같으면 x = a에서 연속이에요. 다항함수는 어디서나 연속이니 구간별로 정의된 함수는 이어지는 곳에서 좌극한 · 우극한 · 함숫값만 맞추면 돼요.',
  stages: [
    stage('고2-극한-04', 'check', _check, '개념 이해', 25, 'H2-LI-04-K', _t4Check),
    stage('고2-극한-04', 'compute', _c, '연속이 되는 조건 · 구간별 함수 · 곱함수', 45, 'H2-LI-04-C', _t4Calc),
    stage('고2-극한-04', 'compute2', _c, '유리화 · (x − a)f(x) 꼴 · 곱함수 결정 · 분모 조건', 55, 'H2-LI-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 연속함수의 성질 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이면 f(x)는 이 구간에서 반드시 최댓값과 최솟값을 갖는다.', true, '최대 · 최소 정리예요. 닫힌구간과 연속, 두 조건이 모두 필요해요.'),
  ('함수 f(x)가 열린구간 (a, b)에서 연속이면 f(x)는 이 구간에서 반드시 최댓값과 최솟값을 갖는다.', false,
      'f(x) = x는 열린구간 (0, 1)에서 연속이지만 0과 1에 다가가기만 하고 닿지 않아 최댓값도 최솟값도 없어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이고 f(a) ≠ f(b)이면 f(a)와 f(b) 사이의 값 k에 대하여 f(c) = k인 c가 열린구간 (a, b)에 적어도 하나 존재한다.', true,
      '사잇값 정리예요. 연속인 그래프는 끊기지 않으니 y = k인 직선과 반드시 만나요.'),
  ('함수 f(x)가 f(a)f(b) < 0을 만족시키면 방정식 f(x) = 0은 열린구간 (a, b)에서 적어도 하나의 실근을 갖는다.', false,
      '연속이라는 조건이 빠졌어요. 그래프가 끊겨 있으면 x축을 건너뛸 수 있어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이고 f(a)f(b) < 0이면 방정식 f(x) = 0은 열린구간 (a, b)에서 적어도 하나의 실근을 갖는다.', true,
      'f(a)와 f(b)의 부호가 다르니 0은 그 사이의 값이에요. 사잇값 정리로 f(c) = 0인 c가 있어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이고 f(a)f(b) < 0이면 방정식 f(x) = 0은 열린구간 (a, b)에서 오직 하나의 실근을 갖는다.', false,
      '사잇값 정리는 「적어도 하나」만 알려 줘요. 그래프가 x축을 세 번 지날 수도 있어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이고 f(a)f(b) > 0이면 방정식 f(x) = 0은 열린구간 (a, b)에서 실근을 갖지 않는다.', false,
      '양 끝의 부호가 같아도 중간에서 x축 아래로 내려갔다 올라올 수 있어요. 예를 들어 x² − 1은 x = −2, x = 2에서 양수지만 실근이 둘이에요.'),
  ('다항함수는 임의의 닫힌구간에서 최댓값과 최솟값을 갖는다.', true, '다항함수는 모든 실수에서 연속이라 어떤 닫힌구간에서도 최대 · 최소 정리를 쓸 수 있어요.'),
  ('함수 f(x) = {1/x}는 닫힌구간 [−1, 1]에서 최댓값을 갖는다.', false, 'x = 0에서 정의되지 않아 [−1, 1]에서 연속이 아니에요. x → 0+이면 한없이 커져 최댓값이 없어요.'),
  ('방정식 x³ + x − 1 = 0은 열린구간 (0, 1)에서 적어도 하나의 실근을 갖는다.', true,
      'f(x) = x³ + x − 1은 연속이고 f(0) = −1 < 0, f(1) = 1 > 0이라 사잇값 정리로 실근이 있어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 최댓값과 최솟값을 가지면 f(x)는 이 구간에서 연속이다.', false,
      '최대 · 최소 정리의 거꾸로는 성립하지 않아요. 계단 모양으로 끊긴 함수도 최댓값과 최솟값을 가질 수 있어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이면 f(x)는 f(a)와 f(b) 사이의 모든 값을 함숫값으로 갖는다.', true,
      '사잇값 정리 그대로예요. f(a)와 f(b) 사이의 어떤 값 k를 골라도 f(c) = k인 c가 구간 안에 있어요.'),
];

/// 증가하는 삼차식 x³ + px + q(p ≥ 0)와 실근이 있는 구간 (m, m + 1).
(int, int, int) _incCubic(Random r) {
  while (true) {
    final p = rnd(r, 0, 3), q = nz(r, -12, 12);
    int f(int x) => x * x * x + p * x + q;
    if ([for (var x = -4; x <= 4; x++) f(x)].contains(0)) continue;
    for (var m = -3; m <= 2; m++) {
      if (f(m) < 0 && f(m + 1) > 0) return (p, q, m);
    }
  }
}

String _cubicText(int p, int q) => poly([1, 0, p, q]);

ElemProblem _rootOx(Random r) {
  final (p, q, m) = _incCubic(r);
  int f(int x) => x * x * x + p * x + q;
  final truth = r.nextBool();
  final s = truth ? m : pick<int>(r, [for (var v = -3; v <= 2; v++) if (v != m) v]);
  return h1Ox('방정식 ${_cubicText(p, q)} = 0은 열린구간 (${numText(s)}, ${numText(s + 1)})에서 적어도 하나의 실근을 갖는다.', truth,
      'f(x) = ${fro(_cubicText(p, q))} 놓으면 다항함수라 연속이에요. f(${numText(s)}) = ${numText(f(s))}, f(${numText(s + 1)}) = ${fira(numText(f(s + 1)))} '
      '${truth ? '부호가 달라 사잇값 정리로 실근이 있어요.' : '부호가 같아요. f(x)는 x가 커지면 값도 커지는 함수라 이 구간에서는 x축과 만나지 않고, 실근은 열린구간 (${numText(m)}, ${numText(m + 1)})에 있어요.'}');
}

ElemProblem _intervalChoice(Random r) {
  final (p, q, m) = _incCubic(r);
  int f(int x) => x * x * x + p * x + q;
  final start = m - rnd(r, 0, 4);
  final opts = [for (var s = start; s < start + 5; s++) '(${numText(s)}, ${numText(s + 1)})'];
  final ans = '(${numText(m)}, ${numText(m + 1)})';
  return h1Fixed('방정식 ${_cubicText(p, q)} = 0이 실근을 갖는 구간은?', ans, opts,
      'f(x) = ${fen(_cubicText(p, q))} 연속이고 f(${numText(m)}) = ${numText(f(m))} < 0, f(${numText(m + 1)}) = ${numText(f(m + 1))} > 0이에요. 사잇값 정리로 열린구간 $ans에서 실근을 가져요.');
}

ElemProblem _maxminChoice(Random r) {
  // 글에 함수가 드러나고, 같은 글이면 정답 구간도 같도록 정한다(한 회 안에서 겹침 판정이 되게).
  String cl(int u, int v) => '[${numText(u)}, ${numText(v)}]';
  String op(int u, int v) => '(${numText(u)}, ${numText(v)})';
  String lo(int u, int v) => '[${numText(u)}, ${numText(v)})';
  String ro(int u, int v) => '(${numText(u)}, ${numText(v)}]';
  // 구간 글 뒤 조사: 닫는 괄호 앞 수의 받침으로 고른다.
  String jb(String iv, String Function(Object) j) {
    final body = iv.substring(0, iv.length - 1);
    return '$iv${j(body).substring(body.length)}';
  }

  const why = '연속함수를 닫힌구간에서 보면 최대 · 최소 정리로 최댓값과 최솟값을 모두 가져요.';
  switch (rnd(r, 0, 2)) {
    case 0:
      final c = rnd(r, -2, 2);
      final fx = '{1/${xm(c)}}';
      final ans = cl(c + 1, c + 3);
      return h1Choice(r, '다음 중 함수 f(x) = ${fga(fx)} 최댓값과 최솟값을 모두 갖는 구간은?', ans,
          [ro(c, c + 2), lo(c - 2, c), cl(c - 1, c + 1), '[${numText(c + 1)}, ∞)'],
          'f(x)는 x = ${numText(c)}에서만 정의되지 않으니 $ans에서는 연속이에요. $why '
          '${jb(ro(c, c + 2), fwa)} ${jb(lo(c - 2, c), fen)} 분모가 0이 되는 쪽으로 다가가 값이 한없이 커지거나 작아지고, '
          '${jb(cl(c - 1, c + 1), fen)} x = ${fga(numText(c))} 들어 있어 연속이 아니에요. [${numText(c + 1)}, ∞)에서는 값이 0에 다가가기만 해서 최솟값이 없어요.');
    case 1:
      final a = rnd(r, -2, 2), k = rnd(r, -3, 3);
      final fx = poly([1, -2 * a, k]);
      final ans = cl(a - 2, a + 1);
      return h1Choice(r, '다음 중 함수 f(x) = ${fga(fx)} 최댓값과 최솟값을 모두 갖는 구간은?', ans,
          [op(a - 1, a + 2), op(a + 1, a + 3), lo(a, a + 3), ro(a - 2, a)],
          'f(x)는 다항함수라 연속이고 ${jb(ans, fen)} 닫힌구간이에요. $why '
          '나머지는 끝이 열려 있어서, 값이 가장 커지는 끝점(또는 가장 작아지는 끝점)에 닿지 못해 최댓값이나 최솟값이 없어요.');
    default:
      final a = rnd(r, 1, 3), b = a + 2;
      final fx = '√{${lin(1, a)}}';
      final ans = cl(0, b);
      return h1Choice(r, '다음 중 함수 f(x) = ${fga(fx)} 최댓값과 최솟값을 모두 갖는 구간은?', ans,
          [op(0, b), '[0, ∞)', lo(-a, b), ro(-a, 0)],
          'f(x)는 x ≥ ${numText(-a)}에서 연속이고 ${jb(ans, fen)} 닫힌구간이에요. $why '
          'f(x)는 x가 커질수록 값이 커지니, 오른쪽 끝이 열려 있거나 없으면 최댓값이 없고, 왼쪽 끝이 열려 있으면 최솟값이 없어요.');
  }
}

/// 연속함수의 표(x = 0, 1, 2, 3, 4)와 부호가 바뀌는 횟수.
(List<int>, int) _signTable(Random r) {
  final v = [for (var i = 0; i < 5; i++) nz(r, -5, 5)];
  var sc = 0;
  for (var i = 0; i < 4; i++) {
    if (v[i] * v[i + 1] < 0) sc++;
  }
  return (v, sc);
}

String _tableText(List<int> v, [String f = 'f']) => [for (var i = 0; i < v.length; i++) '$f($i) = ${numText(v[i])}'].join(', ');

ElemProblem _tableOx(Random r) {
  final (v, sc) = _signTable(r);
  final truth = sc > 0 ? r.nextBool() : false;
  final n = truth ? sc : sc + 1;
  return h1Ox('모든 실수 x에서 연속인 함수 f(x)에 대하여 ${_tableText(v)}이면 방정식 f(x) = 0은 열린구간 (0, 4)에서 반드시 적어도 $n개의 실근을 갖는다.', truth,
      '이웃한 두 값의 부호가 다른 구간마다 사잇값 정리로 실근이 적어도 하나씩 있어요. 부호가 바뀌는 구간은 $sc개라 반드시 있다고 말할 수 있는 실근은 $sc개예요.');
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _rootOx(r),
      2 => _intervalChoice(r),
      3 => _maxminChoice(r),
      _ => _tableOx(r),
    };

/// 닫힌구간 [a, b]에서 x² − 2hx + c의 최댓값 · 최솟값.
(int, int) _quadMaxMin(int h, int c, int a, int b) {
  int f(int x) => x * x - 2 * h * x + c;
  final cand = [f(a), f(b), if (h > a && h < b) f(h)];
  return (cand.reduce(max), cand.reduce(min));
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (v, sc) = _signTable(r);
      return numQ('모든 실수 x에서 연속인 함수 f(x)에 대하여 ${_tableText(v)}일 때, 방정식 f(x) = 0이 열린구간 (0, 4)에서 반드시 갖는 실근의 최소 개수는?', sc,
          '이웃한 두 값의 부호가 다른 구간마다 사잇값 정리로 실근이 적어도 하나 있어요. 부호가 바뀌는 구간은 $sc개예요.');
    case 1:
      final p = rnd(r, 1, 3), m = rnd(r, -2, 2);
      int h(int t) => t * t * t + p * t;
      final ans = h(m + 1) - h(m) - 1;
      return numQ('방정식 ${poly([1, 0, p, 0])} + k = 0이 열린구간 (${numText(m)}, ${numText(m + 1)})에서 실근을 갖도록 하는 정수 k의 개수는?', ans,
          'f(x) = ${poly([1, 0, p, 0])} + k는 x가 커지면 값도 커지는 연속함수라 f(${numText(m)}) < 0 < f(${numText(m + 1)})이면 돼요. '
          '${numText(h(m))} + k < 0, ${numText(h(m + 1))} + k > 0에서 ${numText(-h(m + 1))} < k < ${numText(-h(m))}, 정수 k는 $ans개예요.');
    case 2:
      final h = rnd(r, -2, 2), c = rnd(r, -5, 5), a = rnd(r, -4, h + 1), b = rnd(r, max(a + 2, h - 1), 5);
      final (mx, mn) = _quadMaxMin(h, c, a, b);
      final what = r.nextInt(3);
      final (label, ans) = switch (what) { 0 => ('최댓값과 최솟값의 합', mx + mn), 1 => ('최댓값', mx), _ => ('최솟값', mn) };
      return signedQ(r, '닫힌구간 [${numText(a)}, ${numText(b)}]에서 함수 f(x) = ${poly([1, -2 * h, c])}의 $label은?', ans,
          'f(x) = ${fen('${xf(h)}²${tail(c - h * h)}')} 연속이라 최댓값과 최솟값이 있어요. 꼭짓점 x = ${fga(numText(h))} 구간 ${h >= a && h <= b ? '안에' : '밖에'} 있고 '
          'f(${numText(a)}) = ${numText(a * a - 2 * h * a + c)}, f(${numText(b)}) = ${fira(numText(b * b - 2 * h * b + c))} 최댓값은 ${numText(mx)}, 최솟값은 ${fyo(numText(mn))}. 구하는 값은 ${fyo(numText(ans))}.');
    default:
      final cc = rnd(r, -3, 1), u = rnd(r, 1, 2), w = u + rnd(r, 1, 2), t = nz(r, -2, 2), d = rnd(r, -4, 4);
      final a = cc + u, b = cc + w, k = t * u * w;
      final ans = k ~/ u + k ~/ w + 2 * d;
      final big = max(k ~/ u, k ~/ w) + d, small = min(k ~/ u, k ~/ w) + d;
      return signedQ(r, '닫힌구간 [${numText(a)}, ${numText(b)}]에서 함수 f(x) = {${numText(k)}/${xm(cc)}}${tail(d)}의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', ans,
          'x = ${fen(numText(cc))} 구간 밖이라 f(x)는 이 구간에서 연속이고 ${k > 0 ? 'x가 커지면 값이 작아져요' : 'x가 커지면 값도 커져요'}. 양 끝값 f(${numText(a)}) = ${numText(k ~/ u + d)}, f(${numText(b)}) = ${fyo(numText(k ~/ w + d))}. '
          'M = ${numText(big)}, m = ${fira(numText(small))} M + m = ${fyo(numText(ans))}.');
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final s = rnd(r, -3, 0), t = rnd(r, s + 1, 3), p = rnd(r, -4, 4);
        int f(int x, int k) => x * x + p * x + k;
        var cnt = 0;
        for (var k = -60; k <= 60; k++) {
          if (f(s, k) > 0 && f(s + 1, k) < 0 && f(t, k) < 0 && f(t + 1, k) > 0) cnt++;
        }
        if (cnt == 0) continue;
        final lo = max(-(s * s + p * s), -((t + 1) * (t + 1) + p * (t + 1))), hi = min(-((s + 1) * (s + 1) + p * (s + 1)), -(t * t + p * t));
        return numQ('이차방정식 ${poly([1, p, 0])} + k = 0의 한 근은 열린구간 (${numText(s)}, ${numText(s + 1)})에, 다른 한 근은 열린구간 (${numText(t)}, ${numText(t + 1)})에 있도록 하는 정수 k의 개수는?', cnt,
            'f(x) = ${poly([1, p, 0])} + k로 놓으면 그래프는 아래로 볼록이라 f(${numText(s)}) > 0, f(${numText(s + 1)}) < 0, f(${numText(t)}) < 0, f(${numText(t + 1)}) > 0이면 돼요. '
            '네 부등식을 모두 만족시키는 범위는 ${numText(lo)} < k < ${fira(numText(hi))} 정수 k는 $cnt개예요.');
      }
    case 1:
      while (true) {
        final c = rnd(r, -2, 2), h = c + rnd(r, 0, 2), e = rnd(r, -4, 4);
        final fc = c * c - 2 * h * c + e;
        final a = fc - c;
        int f(int x) => x < c ? x + a : x * x - 2 * h * x + e;
        final cand = [f(c - 2), f(c), f(c + 3), if (h > c && h < c + 3) f(h)];
        final mx = cand.reduce(max), mn = cand.reduce(min);
        final def = pieces('f', [(xLt(c), 'x + a'), (xGe(c), poly([1, -2 * h, e]))]);
        return signedQ(r, '함수 $def가 모든 실수 x에서 연속일 때, 닫힌구간 [${numText(c - 2)}, ${numText(c + 3)}]에서 f(x)의 최댓값과 최솟값의 합은? (단, a는 상수이다.)', mx + mn,
            'x = ${numText(c)}에서 ${numText(c)} + a = f(${numText(c)}) = ${fira(numText(fc))} a = ${fyo(numText(a))}. x < ${numText(c)}에서는 x가 커지면 값도 커지고, '
            'x ≥ ${numText(c)}에서는 꼭짓점이 x = ${fyo(numText(h))}. f(${numText(c - 2)}) = ${numText(f(c - 2))}, f(${numText(c)}) = ${numText(fc)}, f(${numText(c + 3)}) = ${numText(f(c + 3))}'
            '${h > c && h < c + 3 ? ', f(${numText(h)}) = ${numText(f(h))}' : ''}이라 최댓값 ${numText(mx)}, 최솟값 ${numText(mn)}, 합은 ${fyo(numText(mx + mn))}.');
      }
    case 2:
      final (v0, _) = _signTable(r);
      final v = [for (var i = 0; i < 5; i++) v0[i] - i == 0 ? v0[i] + 1 : v0[i]];
      final g = [for (var i = 0; i < 5; i++) v[i] - i];
      var sc = 0;
      for (var i = 0; i < 4; i++) {
        if (g[i] * g[i + 1] < 0) sc++;
      }
      return numQ('모든 실수 x에서 연속인 함수 f(x)에 대하여 ${_tableText(v)}일 때, 방정식 f(x) = x가 열린구간 (0, 4)에서 반드시 갖는 실근의 최소 개수는?', sc,
          'g(x) = f(x) − x로 놓으면 g(x)도 연속이고 ${fyo(_tableText(g, 'g'))}. 부호가 바뀌는 구간마다 g(x) = 0의 실근이 적어도 하나 있으니 $sc개예요.');
    default:
      while (true) {
        final a = rnd(r, -3, 0), b = rnd(r, max(1, a + 2), 4), h = rnd(r, a + 1, b - 1), mm = rnd(r, -2, 8);
        final k = mm - h * h;
        int f(int x) => -x * x + 2 * h * x + k;
        final mn = min(f(a), f(b));
        return signedQ(r, '닫힌구간 [${numText(a)}, ${numText(b)}]에서 함수 f(x) = ${poly([-1, 2 * h, 0])} + k의 최댓값이 ${fmyeon(numText(mm))} 최솟값은? (단, k는 상수이다.)', mn,
            '${h == 0 ? '' : 'f(x) = −${xf(h)}² + ${h * h} + k이고 '}꼭짓점 x = ${fga(numText(h))} 구간 안에 있어 최댓값은 ${h == 0 ? 'f(0) = k' : '${h * h} + k'} = ${numText(mm)}, k = ${fyo(numText(k))}. '
            '꼭짓점에서 더 먼 끝에서 최솟값을 가져 f(${numText(a)}) = ${numText(f(a))}, f(${numText(b)}) = ${numText(f(b))} 중 작은 값 ${fyo(numText(mn))}.');
      }
  }
}

final ElemTree _h2Limit5 = manuscriptTree(
  id: '고2-극한-05',
  title: '연속함수의 성질',
  codes: _codesCont,
  summary: '닫힌구간에서 연속이면 최댓값과 최솟값을 반드시 가져요(최대 · 최소 정리). 닫힌구간에서 연속이고 양 끝값의 부호가 다르면 그 사이에 실근이 적어도 하나 있어요(사잇값 정리).',
  stages: [
    stage('고2-극한-05', 'check', _check, '개념 이해', 25, 'H2-LI-05-K', _t5Check),
    stage('고2-극한-05', 'compute', _c, '사잇값 정리 · 닫힌구간의 최댓값 · 최솟값', 45, 'H2-LI-05-C', _t5Calc),
    stage('고2-극한-05', 'compute2', _c, '근의 위치 · 연속 조건과 최대 · 최소 · f(x) = x의 실근', 55, 'H2-LI-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용(2순환) ─────────────────────────

final ElemTree _h2LimitApplied = appliedTree(
  id: '고2-극한-응용',
  title: '함수의 극한과 연속 응용',
  codes: _codesAll,
  summary: '극한값이 존재할 조건 · 최고차항 비교 · 유리화 · 연속 조건 · 사잇값 정리를 거꾸로 쓰거나 두 단계로 이어 써요. 먼저 어떤 꼴({0/0}, {∞/∞}, ∞ − ∞)인지부터 확인하는 습관을 길러요.',
  remember: '좌극한 = 우극한일 때만 극한값 존재 · 분모 → 0이고 극한값이 있으면 분자 → 0 · {∞/∞}는 분모의 최고차항으로 나누기 · ∞ − ∞는 유리화 · 연속 ⇔ lim_{x→a} f(x) = f(a) · 닫힌구간에서 연속이면 최대 · 최소와 사잇값 정리',
  core: '극한 문제는 x에 그 값을 넣어 보고 꼴을 먼저 판단해요. {0/0}이면 0이 되는 인수를 없애고, 연속 문제는 이어지는 점에서 좌극한 · 우극한 · 함숫값 세 값을 맞춰요',
  typePrefix: 'H2-LIX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final a = nz(r, -4, 4), k = nz(r, -5, 5);
        final q = -a * a - k * a;
        return signedQ(r, '${limTo(a)} {x² + □x${tail(q)}/${xm(a)}}의 값이 존재할 때, □ 안에 알맞은 수는?', k,
            '분모가 0으로 가니 분자도 0으로 가야 해요. ${par(a)}² + □ × ${par(a)}${tail(q)} = 0에서 ${coefOf(a, '□')} = ${fira(numText(-a * a - q))} □ = ${fyo(numText(k))}.');
      case 1:
        final u = nz(r, -3, 3), t = nz(r, -4, 4), p = rnd(r, -5, 5), d = nz(r, -6, 6);
        final mid = p == 0 ? '' : ' ${p > 0 ? '+' : '−'} ${coefOf(p.abs(), 'x')}';
        return signedQ(r, '$kLimInf {□x²$mid/${poly([u, 0, d])}} = ${numText(t)}일 때, □ 안에 알맞은 수는?', u * t,
            '분자와 분모의 차수가 같으니 극한값은 최고차항의 계수의 비 □ ÷ ${fyo(par(u))}. □ ÷ ${par(u)} = ${fira(numText(t))} □ = ${fyo(numText(u * t))}.');
      default:
        final (a, b, def) = _removable(r);
        return signedQ(r, '함수 ${def.replaceFirst('; k | x', '; □ | x')}가 x = ${numText(a)}에서 연속일 때, □ 안에 알맞은 수는?', a - b,
            '연속이려면 □가 극한값과 같아야 해요. ${feul('${xf(a)}${xf(b)}')} ${fro(xm(a))} 약분하면 극한값은 ${fyo(numText(a - b))}. □ = ${fyo(numText(a - b))}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final k = nz(r, -8, 8);
        final v = Fr(k, 2);
        return signedQ(r, '$kLimInf (√{x² + kx} − x) = ${v.text}일 때, 상수 k의 값은?', k,
            '√{x² + kx} + x를 분모 · 분자에 곱하면 {kx/√{x² + kx} + x}이고 분모 · 분자를 x로 나누면 극한값은 {k/2}예요. {k/2} = ${fira(v.text)} k = ${fyo(numText(k))}.');
      case 1:
        final c = rnd(r, 1, 4), a = rnd(r, -4, 5);
        final k = c * c - a;
        return signedQ(r, '${limTo(a)} {√{x + k} − $c/${xm(a)}}의 값이 존재할 때, 상수 k의 값은?', k,
            '분모가 0으로 가니 분자도 0으로 가야 해요. √{${numText(a)} + k} = ${fira(c)} ${numText(a)} + k = ${c * c}, k = ${fyo(numText(k))}.');
      default:
        final h = rnd(r, -2, 2), a = rnd(r, -4, h), b = rnd(r, max(a + 2, h), 5), mm = rnd(r, -5, 12);
        final (mx0, _) = _quadMaxMin(h, 0, a, b);
        final k = mm - mx0;
        return signedQ(r, '닫힌구간 [${numText(a)}, ${numText(b)}]에서 함수 f(x) = ${poly([1, -2 * h, 0])} + k의 최댓값이 ${numText(mm)}일 때, 상수 k의 값은?', k,
            '아래로 볼록인 포물선이라 최댓값은 꼭짓점에서 더 먼 끝에서 나와요. f(${numText(a)}) = ${numText(a * a - 2 * h * a)} + k, f(${numText(b)}) = ${numText(b * b - 2 * h * b)} + k 중 큰 값 ${numText(mx0)} + k = ${fira(numText(mm))} '
            'k = ${fyo(numText(k))}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final a = nz(r, -4, 4), p = nz(r, -6, 6);
        final ans = Fr(p, 2 * a);
        return frOrSigned(r, '다항함수 f(x)가 ${limTo(a)} {f(x)/${xm(a)}} = ${feul(numText(p))} 만족시킬 때, ${limTo(a)} {f(x)/${poly([1, 0, -a * a])}}의 값은?', ans,
            [Fr(p, a), fi(p), Fr(2 * a, p), -ans],
            '{f(x)/${poly([1, 0, -a * a])}} = {f(x)/${xm(a)}} × {1/${xm(-a)}}로 나누어 보면 앞의 극한값은 ${numText(p)}, 뒤의 극한값은 {1/${numText(2 * a)}}예요. 곱하면 ${fyo(ans.text)}.');
      case 1:
        while (true) {
          final p = nz(r, -4, 4), u = nz(r, -3, 3), v = rnd(r, -4, 4), w = nz(r, -4, 4);
          if (p + w == 0) continue;
          final ans = Fr(u * p + v, p + w);
          final top = '${coefOf(u, 'f(x)')}${v == 0 ? '' : ' ${v > 0 ? '+' : '−'} ${coefOf(v.abs(), 'x')}'}';
          final bot = 'f(x) ${w > 0 ? '+' : '−'} ${coefOf(w.abs(), 'x')}';
          return frOrSigned(r, '함수 f(x)가 $kLimInf {f(x)/x} = ${feul(numText(p))} 만족시킬 때, $kLimInf {$top/$bot}의 값은?', ans,
              [Fr(u, 1), Fr(u * p, p + w), -ans, ans + fi(1)],
              '분모와 분자를 x로 나누면 {f(x)/x}가 ${numText(p)}에 가까워지니 극한값은 {${numText(u)} × ${par(p)}${tail(v)}/${numText(p)}${tail(w)}} = ${fyo(ans.text)}.');
        }
      default:
        final cuts = cutsOf(r, 3);
        final g = stepGraph(r, cuts, [for (var k = 0; k < 3; k++) rnd(r, 0, 4)]);
        final noLim = g.joints.where((j) => !j.hasLimit).length, disc = g.joints.where((j) => !j.continuous).length;
        return numQ('$_graphHead 열린구간 (−4, 4)에서 lim_{x→a} f(x)가 존재하지 않는 실수 a의 개수를 p, 함수 f(x)가 불연속인 x의 개수를 q라 할 때, p + q의 값은?', noLim + disc,
            '${[for (final j in g.joints) jointWhy(j)].join('. ')}. 그래서 p = $noLim, q = ${fira(disc)} p + q = ${fyo(noLim + disc)}.',
            figure: g.figure());
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b, _, _) = _coefPQ(r);
        final c = pick<int>(r, [for (var v = -4; v <= 4; v++) if (v != a) v]);
        return signedQ(r, '함수 ${piecesAt('f', a, '{x² + px + q/${xm(a)}}', numText(a - b))}가 x = ${numText(a)}에서 연속일 때, f(${numText(c)})의 값은? (단, p, q는 상수이다.)', c - b,
            '연속이니 극한값이 있고, 분모가 0으로 가니 분자는 ${xf(a)}(x − k) 꼴이에요. 극한값 ${numText(a)} − k = ${numText(a - b)}에서 k = ${fyo(numText(b))}. '
            'x ≠ ${numText(a)}에서 f(x) = ${fira(xm(b))} f(${numText(c)}) = ${fyo(numText(c - b))}.');
      case 1:
        while (true) {
          final a = rnd(r, -3, 3), e = rnd(r, -4, 4), t = rnd(r, -3, 4), s = rnd(r, -3, 4);
          if (t == a || s == t) continue;
          int m, n;
          do {
            m = rnd(r, -3, 3);
            n = rnd(r, -3, 3);
          } while (m == n);
          final gt = (t - a) * (t - e), ans = (s - a) * (s - e);
          final def = pieces('f', [(xLt(a), numText(m)), (xGe(a), numText(n))]);
          return signedQ(r, '함수 $def와 이차함수 g(x) = x² + px + q에 대하여 함수 f(x)g(x)가 모든 실수 x에서 연속이고 g(${numText(t)}) = ${numText(gt)}일 때, g(${numText(s)})의 값은?', ans,
              'f(x)가 끊기는 x = ${numText(a)}에서 연속이려면 g(${numText(a)}) = 0이라 g(x) = ${xf(a)}(x − k)예요. g(${numText(t)}) = ${par(t - a)}(${numText(t)} − k) = ${fira(numText(gt))} k = ${fyo(numText(e))}. '
              'g(${numText(s)}) = ${par(s - a)} × ${par(s - e)} = ${fyo(numText(ans))}.');
        }
      default:
        while (true) {
          final k = nz(r, -4, 4), p = rnd(r, 1, 4), q = rnd(r, 1, 4), m = rnd(r, -3, 3), n = nz(r, -3, 3);
          if (k == n || k + m == 0) continue;
          final ans = Fr(k + m, k - n);
          final top = 'f(x)${m == 0 ? '' : ' ${m > 0 ? '+' : '−'} ${coefOf(m.abs(), 'x')}'}';
          final bot = 'f(x) ${n > 0 ? '−' : '+'} ${coefOf(n.abs(), 'x')}';
          return frOrSigned(r, 'x > 0인 모든 실수 x에 대하여 ${lin(k, -p)} ≤ f(x) ≤ ${lin(k, q)}일 때, $kLimInf {$top/$bot}의 값은?', ans,
              [Fr(k, k - n), fi(k), -ans, Fr(k - m, k + n == 0 ? 1 : k + n)],
              '각 변을 x로 나누면 양쪽 끝이 ${numText(k)}에 가까워져 $kLimInf {f(x)/x} = ${fyo(numText(k))}. 구하는 식의 분모 · 분자를 x로 나누면 {${numText(k)}${tail(m)}/${numText(k)}${tail(-n)}} = ${fyo(ans.text)}.');
        }
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -3, 3), b = rnd(r, -4, 4), c = rnd(r, -6, 6);
        final v = a * a + b * a + c;
        return signedQ(r, '${limTo(a)} ${limArg(poly([1, b, c]))}의 값은?', v, '다항함수는 x에 ${feul(numText(a))} 그대로 넣어요. 극한값은 ${fyo(numText(v))}.');
      case 1:
        final u = nz(r, -3, 3), t = nz(r, -4, 4);
        return signedQ(r, '$kLimInf {${poly([u * t, rnd(r, -5, 5), rnd(r, -5, 5)])}/${poly([u, rnd(r, -5, 5), nz(r, -5, 5)])}}의 값은?', t,
            '차수가 같으니 극한값은 최고차항의 계수의 비 ${numText(u * t)} ÷ ${par(u)} = ${fyo(numText(t))}.');
      default:
        final a = nz(r, -5, 5);
        return signedQ(r, '${limTo(a)} {${poly([1, 0, -a * a])}/${xm(a)}}의 값은?', 2 * a,
            '${feul('${xf(a)}${xf(-a)}')} ${fro(xm(a))} 약분하면 ${fira(xm(-a))} ${numText(a)} + ${par(a)} = ${fyo(numText(2 * a))}.');
    }
  },
);

/// 고2 2학기 「함수의 극한과 연속」 단원.
final ElemUnit unitH2Limit = ElemUnit(
  id: 'h2-limit',
  grade: 11,
  term: 2,
  title: '함수의 극한과 연속',
  achievementCodes: _codesAll,
  trees: [_h2Limit1, _h2Limit2, _h2Limit3, _h2Limit4, _h2Limit5],
  applied: _h2LimitApplied,
);
