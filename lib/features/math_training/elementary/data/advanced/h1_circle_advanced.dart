/// 고1 「원의 방정식」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 원의 일반형 ㄱ·ㄴ·ㄷ(중심 · 반지름 · 축에 접함 · 지나는 점), 원 위의 점과 직선(또는 점) 사이 거리의 최댓값 × 최솟값,
///   「풀이 1 vs 풀이 2」 현의 길이(교점 구하기 vs 피타고라스 정리).
/// - Lv 3 심화: 원과 직선 y = x + k ㄱ·ㄴ·ㄷ(접함 · 만나는 정수 k · 현의 길이), 원 밖의 점에서 그은 접선(수직 조건 · 기울기의 합),
///   「풀이 1 vs 풀이 2」 접할 조건(판별식 D vs 거리 d = r).
/// - Lv 4 최상위: 두 원의 공통현 ㄱ·ㄴ·ㄷ, 원 위의 점으로 만든 일차식 · 삼각형 넓이의 최대 · 최소,
///   「풀이 1 vs 풀이 2」 원 밖의 점에서 그은 접선(d = r vs 접점 놓기).
///
/// 칸은 끝에 붙이기만 하면 Lv 5 · 6으로 늘릴 수 있다(ElemAdvancedLadder.steps).
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;
import 'h1_circle_movement_hard_addon.dart';


import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_circle_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_circle_kit.dart';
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

const List<(int, int, int)> _norms = [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5), (5, 12, 13), (12, -5, 13)];

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) {
  final p = hapQ(lead, stmts, figure: figure);
  return _item(ElemProblem(prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));
}

// ───────────────────────── Lv 2 ─────────────────────────

/// 원의 일반형 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    final a = nz(r, -4, 4), b = nz(r, -4, 4);
    final tanAt = kinds.indexOf(2);
    final rr = tanAt >= 0 && want[tanAt] ? b.abs() : rnd(r, 1, 5);
    if (tanAt >= 0 && !want[tanAt] && rr == b.abs()) continue;
    final (aa, bb, cc) = genOf(a, b, rr * rr);
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? pt(a, b) : pick(r, [pt(-a, -b), pt(aa, bb), pt(a, -b)]);
          return (text: '중심의 좌표는 $shown이다.', truth: truth, why: '완전제곱식으로 고치면 ${fira(circStd(a, b, rr * rr))} 중심은 ${fyo(pt(a, b))}');
        case 1:
          final shown = truth ? rr : (rr == 1 ? 2 : rr * rr);
          return (text: '반지름의 길이는 $shown이다.', truth: truth, why: '오른쪽 ${fen(rr * rr)} 반지름의 길이의 제곱이라 반지름의 길이는 ${fyo(rr)}');
        case 2:
          return (text: 'x축에 접한다.', truth: rr == b.abs(), why: '중심과 x축 사이의 거리 |${numText(b)}| = ${fwa(b.abs())} 반지름의 길이 ${fga(rr)} ${rr == b.abs() ? '같아 접해요' : '달라 접하지 않아요'}');
        default:
          final sx = r.nextBool() ? 1 : -1;
          final px = a + sx * rr, py = truth ? b : b + 1;
          return (text: '점 ${feul(pt(px, py))} 지난다.', truth: truth, why: '대입하면 (${numText(px)} − ${par(a)})² + (${numText(py)} − ${par(b)})² = ${fyo((px - a) * (px - a) + (py - b) * (py - b))}. ${truth ? '반지름의 길이의 제곱과 같아 지나요' : '반지름의 길이의 제곱 ${fwa(rr * rr)} 달라 지나지 않아요'}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    return _hap('원 ${circGen(aa, bb, cc)}에 대하여', stmts, '일반형은 먼저 완전제곱식으로 고쳐 중심과 반지름을 적어 두면 ㄱ·ㄴ·ㄷ을 한 번에 판단할 수 있어요.');
  }
}

/// 거리의 최댓값 × 최솟값(직선 또는 원 밖의 점).
ElemAdvancedItem _lv2MaxMin(Random r) {
  final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
  if (r.nextBool()) {
    final rr = rnd(r, 1, 4);
    final (al, be, h) = pick(r, _norms);
    final d = rnd(r, rr + 1, rr + 5);
    final c = -al * a - be * b + (r.nextBool() ? 1 : -1) * h * d;
    return _item(numQ('원 ${circStd(a, b, rr * rr)} 위의 점 P와 직선 ${gen3(al, be, c)} 사이의 거리의 최댓값을 M, 최솟값을 m이라 할 때, M × m의 값은?', d * d - rr * rr,
        '중심 ${fwa(pt(a, b))} 직선 사이의 거리는 {|${numText(al * a + be * b + c)}|/$h} = ${fyo(d)}. 반지름의 길이 $rr보다 커서 M = $d + $rr, m = $d − ${fira(rr)} '
        'M × m = $d² − $rr² = ${fyo(d * d - rr * rr)}.\n발상 트리거: 원 위의 점과 직선 사이의 거리 → 중심까지의 거리 d에 반지름을 ± 해요.',
        figure: circleFig(circles: [(a, b, rr * rr)], lines: [(al, be, c)])));
  }
  final (c, rr, l) = pick(r, const [(5, 3, 4), (5, 4, 3), (10, 6, 8), (10, 8, 6), (13, 5, 12), (13, 12, 5)]);
  final (u, v) = pick(r, vecsOfLen2(c * c));
  return _item(numQ('점 ${fwa(npt('A', a + u, b + v))} 원 ${circStd(a, b, rr * rr)} 위의 점 P에 대하여 선분 AP의 길이의 최댓값을 M, 최솟값을 m이라 할 때, M × m의 값은?', c * c - rr * rr,
      '중심 C에서 CA = √{${par(u)}² + ${par(v)}²} = ${fyo(c)}. M = $c + $rr, m = $c − ${fira(rr)} M × m = $c² − $rr² = ${fyo(c * c - rr * rr)}. '
      '이 값은 A에서 그은 접선의 길이의 제곱 $l²과 같아요.\n발상 트리거: (CA + r)(CA − r) = CA² − r² = (접선의 길이)²이라 곱을 물으면 피타고라스 정리로 바로 끝나요.'));
}

/// 현의 길이: 풀이 1(교점 · 근과 계수) vs 풀이 2(피타고라스 정리).
ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final k = 2 * nz(r, -2, 2), big = rnd(r, 3, 12);
    final d2 = k * k ~/ 2;
    if (big <= d2) continue;
    final s = 4 * (big - d2);
    final bad1v = 2 * (big - d2);
    final variant = rnd(r, 0, 3);
    final line = yLineI(1, k);
    final good1 = '풀이 1: ${feul(line)} 대입하면 2x²${plusTerm(2 * k, 'x')}${tail(k * k - big)} = 0이다. 두 근 x₁, x₂에 대하여 (x₁ − x₂)² = (x₁ + x₂)² − 4x₁x₂ = ${k * k} − ${par(2 * (k * k - big))} = $bad1v이고, '
        '기울기가 1이므로 현의 길이는 √{2} × |x₁ − x₂| = ${rad(s)}이다.';
    final bad1 = '풀이 1: ${feul(line)} 대입하면 2x²${plusTerm(2 * k, 'x')}${tail(k * k - big)} = 0이다. 두 근 x₁, x₂에 대하여 (x₁ − x₂)² = $bad1v이므로 현의 길이는 |x₁ − x₂| = ${rad(bad1v)}이다.';
    final good2 = '풀이 2: 원점과 직선 x − y${tail(k)} = 0 사이의 거리는 {|${numText(k)}|/√{2}}이고 그 제곱은 $d2이다. 현의 길이는 2√{$big − $d2} = ${rad(s)}이다.';
    final bad2 = '풀이 2: 원점과 직선 x − y${tail(k)} = 0 사이의 거리의 제곱은 $d2이다. 현의 길이는 √{$big − $d2} = ${rad(big - d2)}이다.';
    final (s1, s2) = switch (variant) { 0 => (good1, good2), 1 => (good1, bad2), 2 => (bad1, good2), _ => (bad1, bad2) };
    final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
    final why = switch (variant) {
      0 => '풀이 1은 교점의 x좌표 차에 √{1 + m²} = √{2}를 곱했고, 풀이 2는 반지름 · 거리 · 현의 절반의 직각삼각형을 썼어요. 둘 다 현의 길이는 ${fyo(rad(s))}.',
      1 => '풀이 1은 옳아요. 풀이 2는 √{r² − d²}가 현의 절반인 것을 잊고 2를 곱하지 않았어요. 바른 길이는 ${fyo(rad(s))}.',
      2 => '풀이 1은 x좌표의 차 |x₁ − x₂|만 구했어요. 기울기가 1인 직선에서 실제 길이는 √{1 + 1²} × |x₁ − x₂|예요. 풀이 2가 옳고 길이는 ${fyo(rad(s))}.',
      _ => '풀이 1은 √{1 + m²}를 곱하지 않았고, 풀이 2는 현의 절반에 2를 곱하지 않았어요. 바른 길이는 ${fyo(rad(s))}.',
    };
    return _item(h1Fixed('원 x² + y² = ${fwa(big)} 직선 ${fga(line)} 만나서 생기는 현의 길이를 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices,
        '$why\n발상 트리거: 현의 길이는 교점을 구하지 말고 「중심에서의 거리 d → 2√{r² − d²}」가 가장 빨라요. 교점으로 풀 때는 x좌표의 차에 √{1 + m²}를 꼭 곱해요.'));
  }
}

ElemAdvancedItem h1CircleLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2MaxMin(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// 원 x² + y² = 2t²과 직선 y = x + k ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final t = rnd(r, 1, 4);
  final big = 2 * t * t;
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final k = truth ? 2 * t : t;
        return (text: 'k = $k이면 원과 직선은 접한다.', truth: truth, why: '원점과 직선 x − y + k = 0 사이의 거리 {|k|/√{2}}가 반지름의 길이 ${fwa(rad(big))} 같으려면 |k| = ${fyo(2 * t)}');
      case 1:
        final n = truth ? 4 * t + 1 : 4 * t - 1;
        return (text: '원과 직선이 만나도록 하는 정수 k의 개수는 $n이다.', truth: truth, why: '{|k|/√{2}} ≤ ${rad(big)}에서 −${2 * t} ≤ k ≤ ${fira(2 * t)} 정수는 ${4 * t + 1}개예요');
      case 2:
        final good = 6 * t * t;
        final shown = truth ? good : 3 * t * t;
        return (
          text: 'k = $t일 때, 원과 직선이 만나서 생기는 현의 길이는 ${rad(shown)}이다.',
          truth: truth,
          why: '거리의 제곱은 ${fira(Fr(t * t, 2).text)} 현의 길이는 2√{$big − ${Fr(t * t, 2).text}} = ${fyo(rad(good))}',
        );
      default:
        return (
          text: truth ? 'k = 0일 때, 원과 직선이 만나서 생기는 현의 길이는 원의 지름의 길이와 같다.' : 'k = 0일 때, 원과 직선이 만나서 생기는 현의 길이는 원의 반지름의 길이와 같다.',
          truth: truth,
          why: 'k = 0이면 직선이 중심(원점)을 지나 현이 지름이에요',
        );
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('원 x² + y² = ${fwa(big)} 직선 y = x + k에 대하여', stmts, '원과 직선 문제는 「중심과 직선 사이의 거리 d」 하나로 접함 · 만남 · 현의 길이를 모두 판단해요.');
}

/// 원 밖의 점에서 그은 접선: 두 접선이 수직일 조건 · 기울기의 합.
ElemAdvancedItem _lv3Tangent(Random r) {
  while (true) {
    final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
    if (r.nextBool()) {
      final u = nz(r, -4, 4), v = nz(r, -4, 4);
      final c2 = u * u + v * v;
      if (c2.isOdd) continue;
      return _item(numQ('점 ${npt('P', a + u, b + v)}에서 원 ${sqTerm(a)} + ${sqTerm(b, 'y')} = k에 그은 두 접선이 서로 수직일 때, 상수 k의 값은?', c2 ~/ 2,
          '두 접선이 수직이면 두 접점 A, B와 중심 C, 점 P가 정사각형 PACB를 이뤄요. 대각선 CP = √{2} × r이라 CP² = 2k예요. '
          'CP² = ${par(u)}² + ${par(v)}² = ${fira(c2)} k = ${fyo(c2 ~/ 2)}.\n발상 트리거: 「두 접선이 수직」 → 정사각형, 대각선 = √{2} × 반지름.'));
    }
    final big = rnd(r, 1, 9);
    final p = nz(r, -5, 5), q = nz(r, -5, 5);
    if (p * p == big || p * p + q * q <= big) continue;
    final den = p * p - big;
    final ans = Fr(2 * p * q, den);
    return _item(frOrSigned(r, '점 ${npt('P', p, q)}에서 원 x² + y² = $big에 그은 두 접선의 기울기의 합은?', ans, [-ans, Fr(q, p), Fr(2 * p * q, q * q - big == 0 ? den + 2 : q * q - big), ans + fi(1)],
        '접선을 y − ${par(q)} = m(x − ${par(p)})로 놓고 원점과의 거리를 반지름의 길이 ${fwa(rad(big))} 같게 놓으면 ${fyo(mQuad(den, -2 * p * q, q * q - big))}. '
        '근과 계수의 관계로 두 근의 합은 ${fyo(ans.text)}.\n발상 트리거: 원 밖의 점 → 기울기를 m으로 놓고 d = r, 두 접선의 기울기는 m에 대한 이차방정식의 두 근이에요.'));
  }
}

/// 접할 조건: 풀이 1(판별식) vs 풀이 2(거리 d = r).
ElemAdvancedItem _lv3Compare(Random r) {
  final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
  final m = pick(r, const [1, 2, -1, -2]), rr = rnd(r, 1, 3);
  final c0 = b - m * a;
  final good = c0 * c0 - rr * rr * (m * m + 1), bad1v = c0 * c0 - rr * rr, bad2v = c0 * c0 - 4 * rr * rr * (m * m + 1);
  final sq = sqK(c0);
  final gl = m > 0 ? '${coefOf(m, 'x')} − y + k = 0' : '${coefOf(-m, 'x')} + y − k = 0';
  final good1 = '풀이 1: y = ${coefOf(m, 'x')} + k를 원의 방정식에 대입한 x에 대한 이차방정식이 중근을 가져야 하므로 {D/4} = 0이다. 정리하면 $sq = ${rr * rr * (m * m + 1)}이므로 k의 값의 곱은 ${numText(good)}이다.';
  final bad1 = '풀이 1: y = ${coefOf(m, 'x')} + k를 원의 방정식에 대입한 x에 대한 이차방정식이 중근을 가져야 하므로 {D/4} = 0이다. 정리하면 $sq = ${rr * rr}이므로 k의 값의 곱은 ${numText(bad1v)}이다.';
  final good2 = '풀이 2: 중심 ${fwa(pt(a, b))} 직선 $gl 사이의 거리가 반지름의 길이 ${fwa(rr)} 같으므로 {|${xm(c0, 'k')}|/√{${m * m + 1}}} = $rr, $sq = ${rr * rr * (m * m + 1)}이다. 따라서 곱은 ${numText(good)}이다.';
  final bad2 = '풀이 2: 중심 ${fwa(pt(a, b))} 직선 $gl 사이의 거리가 지름의 길이 ${fwa(2 * rr)} 같으므로 $sq = ${4 * rr * rr * (m * m + 1)}이다. 따라서 곱은 ${numText(bad2v)}이다.';
  final variant = rnd(r, 0, 3);
  final (s1, s2) = switch (variant) { 0 => (good1, good2), 1 => (good1, bad2), 2 => (bad1, good2), _ => (bad1, bad2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  final why = switch (variant) {
    0 => '판별식으로 정리해도, 거리로 세워도 $sq = ${fira(rr * rr * (m * m + 1))} 곱은 ${fyo(numText(good))}.',
    1 => '풀이 1은 옳아요. 풀이 2는 거리를 반지름이 아니라 지름과 같게 놓았어요. 접할 조건은 d = r예요. 바른 곱은 ${fyo(numText(good))}.',
    2 => '풀이 1은 판별식을 정리하다가 x²의 계수 1 + m² = ${feul(m * m + 1)} 1로 잘못 썼어요. 풀이 2가 옳고 곱은 ${fyo(numText(good))}.',
    _ => '풀이 1은 계수 1 + m²를 빠뜨렸고, 풀이 2는 d = 2r로 놓았어요. 바른 곱은 ${fyo(numText(good))}.',
  };
  return _item(h1Fixed('직선 ${fga('y = ${coefOf(m, 'x')} + k')} 원 ${circStd(a, b, rr * rr)}에 접하도록 하는 모든 실수 k의 값의 곱을 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?',
      answer, _cmpChoices, '$why\n발상 트리거: 원과 직선이 접할 조건은 판별식 D = 0과 거리 d = r 두 가지예요. 중심이 원점이 아니거나 문자가 많으면 d = r이 계산이 훨씬 짧아요.'));
}

ElemAdvancedItem h1CircleLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Tangent(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 두 원의 공통현 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final want = _target(r);
    final d = rnd(r, 1, 3), e = rnd(r, 1, 4);
    final k1 = d * d + e * e;
    final (al, be, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5)]);
    final ga = (r.nextBool() ? 1 : -1) * h * d;
    final lam = pick(r, const [1, 2, -1, -2]);
    final aa = lam * al, bb = lam * be, cc = lam * ga - k1;
    if (aa * aa + bb * bb - 4 * cc <= 0) continue;
    final stmts = <HapStmt>[
      (
        text: '두 원의 교점을 지나는 직선의 방정식은 ${want[0] ? gen3(al, be, ga) : gen3(al, be, -ga)}이다.',
        truth: want[0],
        why: '두 식을 변끼리 빼면 ${fyo(gen3(al, be, ga))}',
      ),
      (
        text: '원점과 두 원의 교점을 지나는 직선 사이의 거리는 ${want[1] ? d : d + 1}이다.',
        truth: want[1],
        why: '{${ga.abs()}/$h} = ${fyo(d)}',
      ),
      (
        text: '두 원의 공통현의 길이는 ${want[2] ? 2 * e : e}이다.',
        truth: want[2],
        why: '공통현의 절반은 √{$k1 − $d²} = ${fira(e)} 길이는 ${fyo(2 * e)}',
      ),
    ];
    return _hap('두 원 x² + y² = $k1, ${fen(circGen(aa, bb, cc))} 서로 다른 두 점에서 만난다. 이 두 원에 대하여', stmts,
        '공통현은 「두 식을 빼서 얻은 직선」이 원 하나를 자른 현이에요. 원점이 중심인 원 쪽에서 거리 d와 2√{r² − d²}로 길이를 구해요.');
  }
}

/// 원 위의 점으로 만든 일차식의 최댓값 · 삼각형 넓이의 최댓값.
ElemAdvancedItem _lv4Max(Random r) {
  final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
  final rr = rnd(r, 1, 4);
  final (al, be, h) = pick(r, _norms);
  if (r.nextBool()) {
    final w = al * a + be * b;
    final askMax = r.nextBool();
    final ans = askMax ? w + h * rr : w - h * rr;
    return _item(signedQ(r, '원 ${circStd(a, b, rr * rr)} 위의 점 (x, y)에 대하여 ${coefOf(al, 'x')}${plusTerm(be, 'y')}의 ${askMax ? '최댓값' : '최솟값'}은?', ans,
        '${coefOf(al, 'x')}${plusTerm(be, 'y')} = k로 놓으면 직선 ${coefOf(al, 'x')}${plusTerm(be, 'y')} − k = 0이 원과 만나야 해요. '
        '{|${numText(w)} − k|/$h} ≤ $rr에서 ${numText(w - h * rr)} ≤ k ≤ ${fyo(numText(w + h * rr))}. ${askMax ? '최댓값' : '최솟값'}은 ${fyo(numText(ans))}.\n'
        '발상 트리거: 원 위의 점에서 ax + by의 최대 · 최소 → ax + by = k를 직선으로 보고 원에 접할 때(d = r)를 찾아요.'));
  }
  final (x0, y0) = (rnd(r, -4, 4), rnd(r, -4, 4));
  final bx = x0 + be, by = y0 - al;
  final c = -al * x0 - be * y0;
  final v = (al * a + be * b + c).abs();
  final ans = Fr(h * (v + h * rr), 2 * h);
  return _item(frOrSigned(r, '두 점 ${npt('A', x0, y0)}, ${fwa(npt('B', bx, by))} 원 ${circStd(a, b, rr * rr)} 위의 점 P에 대하여 삼각형 ABP의 넓이의 최댓값은?', ans,
      [Fr(v + h * rr, 2 * h), Fr(h * v, 2 * h), Fr(h * (v + 2 * h * rr), 2 * h), ans + fi(1)],
      'AB = √{${par(be)}² + ${par(-al)}²} = ${fyo(h)}. 직선 AB는 ${fyo(gen3(al, be, c))}. 중심 ${fwa(pt(a, b))} 직선 AB 사이의 거리는 {$v/$h}이고, '
      '높이의 최댓값은 이 거리에 반지름의 길이 ${fwa(rr)} 더한 값이에요. 넓이의 최댓값은 {1/2} × $h × ({$v/$h} + $rr) = ${fyo(ans.text)}.\n'
      '발상 트리거: 밑변이 고정된 삼각형의 넓이 최대 → 원 위의 점에서 밑변까지 거리의 최댓값 d + r.',
      figure: circleFig(circles: [(a, b, rr * rr)], points: [('A', x0, y0), ('B', bx, by)])));
}

/// 원 밖의 점에서 그은 접선: 풀이 1(거리 d = r) vs 풀이 2(접점 놓기).
ElemAdvancedItem _lv4Compare(Random r) {
  final (rr, q0, l) = pick(r, const [(3, 5, 4), (4, 5, 3), (5, 13, 12), (12, 13, 5), (6, 10, 8), (8, 10, 6)]);
  final q = r.nextBool() ? q0 : -q0;
  final good = Fr(-l * l, rr * rr), sl = Fr(l, rr);
  final good1 = '풀이 1: 접선을 ${fro('y = mx${tail(q)}')} 놓으면 원점과의 거리가 $rr이므로 {${q.abs()}/√{m² + 1}} = $rr, m² = ${Fr(q * q - rr * rr, rr * rr).text}이다. 두 기울기는 ±${sl.text}이므로 곱은 ${good.text}이다.';
  final bad1 = '풀이 1: 접선을 ${fro('y = mx${tail(q)}')} 놓으면 원점과의 거리가 $rr이므로 m² = ${Fr(q * q - rr * rr, rr * rr).text}이다. 따라서 두 기울기의 곱은 m² = ${(-good).text}이다.';
  final y1 = Fr(rr * rr, q), x1 = Fr(rr * l, q.abs());
  final good2 = '풀이 2: 접점을 (x₁, y₁)이라 하면 접선 ${fga('x₁x + y₁y = ${rr * rr}')} 점 ${feul(pt(0, q))} 지나므로 y₁ = ${y1.text}, x₁ = ±${x1.text}이다. 기울기 −{x₁/y₁}는 ±${sl.text}이므로 곱은 ${good.text}이다.';
  final bad2 = '풀이 2: 점 ${feul(pt(0, q))} x₁x + y₁y = r²에 넣은 직선 ${numText(q)}y = ${rr * rr}, 곧 ${fga('y = ${y1.text}')} 접선이므로 기울기는 0이고 곱은 0이다.';
  final variant = rnd(r, 0, 3);
  final (s1, s2) = switch (variant) { 0 => (good1, good2), 1 => (good1, bad2), 2 => (bad1, good2), _ => (bad1, bad2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  final why = switch (variant) {
    0 => '풀이 1은 d = r로 기울기를 바로 구했고, 풀이 2는 접점을 놓고 원 위의 점에서의 접선 공식을 썼어요. 두 기울기는 ±${sl.text}, 곱은 ${fyo(good.text)}.',
    1 => '풀이 1은 옳아요. 풀이 2는 원 밖의 점을 원 위의 점의 접선 공식에 넣었어요. 그 직선은 두 접점을 잇는 직선이지 접선이 아니에요. 바른 곱은 ${fyo(good.text)}.',
    2 => '풀이 1은 m²을 두 기울기의 곱으로 착각했어요. 두 기울기는 m과 −m이라 곱은 −m²예요. 풀이 2가 옳고 곱은 ${fyo(good.text)}.',
    _ => '풀이 1은 곱의 부호를, 풀이 2는 공식의 조건(점이 원 위에 있어야 함)을 놓쳤어요. 바른 곱은 ${fyo(good.text)}.',
  };
  return _item(h1Fixed('점 P(0, ${numText(q)})에서 원 x² + y² = ${rr * rr}에 그은 두 접선의 기울기의 곱을 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?',
      answer, _cmpChoices, '$why\n발상 트리거: x₁x + y₁y = r²은 (x₁, y₁)이 원 위에 있을 때만 접선이에요. 원 밖의 점이면 기울기 m을 놓고 d = r, 또는 접점을 미지수로 놓아요.'));
}

ElemAdvancedItem h1CircleLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Max(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h1CircleBaselineLadder = ElemAdvancedLadder(
  unitId: 'h1-circle',
  treeId: '고1-원-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '원의 일반형 ㄱ·ㄴ·ㄷ · 거리의 최대 × 최소 · 풀이 비교(교점 vs 피타고라스)',
      summary: '일반형으로 주어진 원의 중심 · 반지름 · 접함을 ㄱ·ㄴ·ㄷ으로 판단하고, 원 위의 점과의 거리의 최댓값 · 최솟값을 구하고, 현의 길이를 교점 풀이와 피타고라스 풀이로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 원의 일반형', '거리의 최댓값 × 최솟값', '풀이 1 vs 풀이 2 현의 길이'],
      seconds: 80,
      gen: h1CircleLv2,
      guideSource: h1CircleGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '원과 직선 ㄱ·ㄴ·ㄷ · 원 밖의 점에서 그은 접선 · 풀이 비교(판별식 vs 거리)',
      summary: '원과 직선 y = x + k의 위치 관계를 ㄱ·ㄴ·ㄷ으로 가리고, 원 밖의 점에서 그은 두 접선의 조건을 구하고, 접할 조건을 판별식과 거리 공식으로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 원과 직선', '원 밖의 점에서 그은 접선', '풀이 1 vs 풀이 2 접할 조건'],
      seconds: 100,
      gen: h1CircleLv3,
      guideSource: h1CircleGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '공통현 ㄱ·ㄴ·ㄷ · 원 위의 점의 최대 · 최소 · 풀이 비교(원 밖의 점에서 그은 접선)',
      summary: '두 원의 공통현을 ㄱ·ㄴ·ㄷ으로 판단하고, 원 위의 점으로 만든 일차식과 삼각형 넓이의 최대 · 최소를 구하고, 원 밖의 점에서 그은 접선을 두 풀이로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 두 원의 공통현', '원 위의 점의 최대 · 최소', '풀이 1 vs 풀이 2 원 밖의 점에서 그은 접선'],
      seconds: 120,
      gen: h1CircleLv4,
      guideSource: h1CircleGuideLv4,
    ),
  ],
);

ElemAdvancedStep _appendHard(ElemAdvancedStep step, List<String> labels, ElemAdvancedGen extra) => ElemAdvancedStep(
  level: step.level, title: step.title, summary: step.summary,
  typeTitles: [...step.typeTitles, ...labels], seconds: step.seconds,
  guideSource: step.guideSource, displayDifficulty: step.displayDifficulty, directTypeReview: step.directTypeReview,
  gen: (r,i) { final k = i % (step.typeTitles.length + labels.length); return k < step.typeTitles.length ? step.gen(r,k) : extra(r,k-step.typeTitles.length); },
);
final ElemAdvancedLadder h1CircleLadder = ElemAdvancedLadder(
  unitId: h1CircleBaselineLadder.unitId, treeId: h1CircleBaselineLadder.treeId, branches: h1CircleBaselineLadder.branches,
  steps: [
    _appendHard(h1CircleBaselineLadder.steps[0], [h1CircleCoach09.problemTitle,h1CircleCoach11.problemTitle], (r,i)=>i==0?h1CircleHardGenLv3(r):h1CircleHardGenLv4(r)),
    _appendHard(h1CircleBaselineLadder.steps[1], [h1CircleCoach12.problemTitle], (r,i)=>h1CircleHardGenLv5(r,0)),
    _appendHard(h1CircleBaselineLadder.steps[2], [h1CircleCoach13.problemTitle], (r,i)=>h1CircleHardGenLv5(r,1)),
  ],
);