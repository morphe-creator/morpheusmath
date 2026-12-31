/// 고1 「평면좌표와 직선의 방정식」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 삼각형 ㄱ·ㄴ·ㄷ(거리 · 무게중심 · 직각 · 중선), 원점을 지나는 직선이 선분과 만나는 기울기 범위, 「풀이 1 vs 풀이 2」 중선의 길이(좌표 vs 중선정리).
/// - Lv 3 심화: k가 들어 있는 두 직선 ㄱ·ㄴ·ㄷ(평행 · 수직 · 정점 · 교점), 두 직선의 교점을 지나는 직선(l₁ + kl₂ = 0), 「풀이 1 vs 풀이 2」 수직 조건(표준형 vs 일반형).
/// - Lv 4 최상위: 점과 직선 · 평행한 두 직선 · 넓이 ㄱ·ㄴ·ㄷ, 직선 y = x 위의 점까지 꺾인 길의 최솟값(대칭이동), 두 직선이 이루는 각의 이등분선.
///
/// 칸은 끝에 붙이기만 하면 Lv 5 · 6으로 늘릴 수 있다(ElemAdvancedLadder.steps).
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;
import 'h1_line_hard_addon.dart';


import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_line_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

String _plus(int k, String v) => k == 0 ? '' : (k > 0 ? ' + ${coefOf(k, v)}' : ' − ${coefOf(-k, v)}');

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
];

// ───────────────────────── Lv 2 ─────────────────────────

/// 삼각형 ABC ㄱ·ㄴ·ㄷ: AB의 길이 · 무게중심 · ∠A = 90° · 중선 AM의 길이.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    final (ax, ay) = (rnd(r, -3, 3), rnd(r, -3, 3));
    final vx = rnd(r, -4, 4), vy = rnd(r, -4, 4);
    if (vx == 0 && vy == 0) continue;
    late int wx, wy;
    final rightAt = kinds.indexOf(2);
    if (rightAt >= 0 && want[rightAt]) {
      final t = pick<int>(r, const [1, 2, -1]);
      wx = -vy * t;
      wy = vx * t;
    } else {
      wx = rnd(r, -4, 4);
      wy = rnd(r, -4, 4);
      if (vx * wx + vy * wy == 0) continue;
    }
    if (vx * wy - vy * wx == 0) continue;
    final bx = ax + vx, by = ay + vy, cx = ax + wx, cy = ay + wy;
    final sx = ax + bx + cx, sy = ay + by + cy;
    if (kinds.contains(1) && (sx % 3 != 0 || sy % 3 != 0)) continue;
    final ab2 = vx * vx + vy * vy, ac2 = wx * wx + wy * wy, bc2 = dist2(bx, by, cx, cy);
    final am4 = (vx + wx) * (vx + wx) + (vy + wy) * (vy + wy); // (2AM)²
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? ab2 : ab2 + pick<int>(r, const [1, 2, 3]);
          return (text: 'AB = ${rad(shown)}이다.', truth: truth, why: 'AB = √{${par(vx)}² + ${par(vy)}²} = ${fyo(rad(ab2))}');
        case 1:
          final gx = sx ~/ 3, gy = sy ~/ 3;
          final shown = truth ? pt(gx, gy) : pick(r, [pt(gx + 1, gy), pt(gx, gy - 1), pt(sx, sy)]);
          return (text: '삼각형 ABC의 무게중심의 좌표는 $shown이다.', truth: truth, why: '세 꼭짓점의 좌표의 평균은 ${fyo(pt(gx, gy))}');
        case 2:
          return (
            text: '∠A = 90°이다.',
            truth: truth,
            why: 'AB² + AC² = $ab2 + ${fwa(ac2)} BC² = ${fga(bc2)} ${ab2 + ac2 == bc2 ? '같아 피타고라스 정리의 역에 의해 ∠A = 90°예요' : '달라 ∠A는 직각이 아니에요'}',
          );
        default:
          final shown = truth ? am4 : am4 + 4 * pick<int>(r, const [1, 2]);
          return (
            text: '변 BC의 중점을 M이라 할 때, AM = ${radFrac(1, shown, 2)}이다.',
            truth: truth,
            why: 'M${fen(ptq(Fr(bx + cx, 2), Fr(by + cy, 2)))} AM = {√{$am4}/2} = ${fyo(radFrac(1, am4, 2))}',
          );
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    // ∠A 문항의 참 · 거짓은 실제 그림에서 정해진다.
    final fixed = [
      for (var j = 0; j < 3; j++)
        kinds[j] == 2 ? (text: stmts[j].text, truth: ab2 + ac2 == bc2, why: stmts[j].why) : stmts[j],
    ];
    if ([for (final s in fixed) s.truth].every((t) => !t)) continue;
    final p = hapQ('세 점 ${npt('A', ax, ay)}, ${npt('B', bx, by)}, ${feul(npt('C', cx, cy))} 꼭짓점으로 하는 삼각형 ABC에 대하여', fixed);
    return _item(ElemProblem(
      prompt: p.prompt,
      answer: p.answer,
      choices: p.choices,
      explanation: '${p.explanation}\n발상 트리거: ㄱ·ㄴ·ㄷ은 거리 공식 · 평균 · 피타고라스 정리의 역을 한 줄씩 직접 계산해 ○ · ✕를 적은 뒤 조합을 골라요.',
    ));
  }
}

/// 원점을 지나는 직선 y = kx가 선분 AB와 만나는 k의 최댓값 + 최솟값.
ElemAdvancedItem _lv2Range(Random r) {
  while (true) {
    final a1 = rnd(r, 1, 5), a2 = rnd(r, -5, 5), b1 = rnd(r, 1, 5), b2 = rnd(r, -5, 5);
    final s1 = Fr(a2, a1), s2 = Fr(b2, b1);
    if (s1 == s2) continue;
    final hi = s1.n * s2.d >= s2.n * s1.d ? s1 : s2, lo = hi == s1 ? s2 : s1;
    final ans = hi + lo;
    return _item(frOrSigned(r, '직선 y = kx가 두 점 ${npt('A', a1, a2)}, ${feul(npt('B', b1, b2))} 이은 선분 AB와 만나도록 하는 실수 k의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', ans,
        [hi - lo, hi * lo, fi(a2 + b2) / fi(a1 + b1), -ans],
        '직선 y = kx는 원점을 지나고 기울기가 k예요. 원점을 중심으로 돌리면서 선분 AB와 만나는 동안을 보면 양 끝점 A, B를 지날 때가 경계예요. '
        '직선 OA의 기울기는 ${s1.text}, 직선 OB의 기울기는 ${fyo(s2.text)}. 두 점 모두 y축의 오른쪽에 있어 ${lo.text} ≤ k ≤ ${fyo(hi.text)}. M + m = ${fyo(ans.text)}.\n'
        '발상 트리거: 「정점을 지나는 직선이 선분과 만난다」 → 정점과 양 끝점을 이은 기울기가 범위의 양 끝이에요.'));
  }
}

/// 중선의 길이: 풀이 1(좌표) vs 풀이 2(중선정리).
ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final a = rnd(r, 2, 5), b = rnd(r, 3, 9), c = rnd(r, 3, 9);
    if ((b + c).isOdd || b == c) continue;
    final bc = 2 * a;
    if (bc >= b + c || b >= bc + c || c >= bc + b) continue;
    final am2 = (b * b + c * c) ~/ 2 - a * a;
    if (am2 <= 0) continue;
    final variant = rnd(r, 0, 3);
    final good1 = '풀이 1: M을 원점, B(−$a, 0), C($a, 0), A(x, y)로 놓으면 (x + $a)² + y² = ${c * c}, (x − $a)² + y² = ${b * b}이다. 두 식을 더하면 2(x² + y²) + ${2 * a * a} = ${b * b + c * c}이므로 AM² = x² + y² = $am2이다.';
    final bad1 = '풀이 1: M을 원점, B(−$a, 0), C($a, 0), A(x, y)로 놓고 두 식을 더하면 2(x² + y²) = ${b * b + c * c}이므로 AM² = x² + y² = ${(b * b + c * c) ~/ 2}이다.';
    final good2 = '풀이 2: 중선정리 AB² + AC² = 2(AM² + BM²)에서 ${c * c} + ${b * b} = 2(AM² + ${a * a})이므로 AM² = $am2이다.';
    final bad2 = '풀이 2: AB² + AC² = AM² + BM²이므로 AM² = ${c * c} + ${b * b} − ${a * a} = ${b * b + c * c - a * a}이다.';
    final (s1, s2) = switch (variant) { 0 => (good1, good2), 1 => (good1, bad2), 2 => (bad1, good2), _ => (bad1, bad2) };
    final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
    final why = switch (variant) {
      0 => '풀이 1은 좌표를 잡아 두 거리 식을 더했고, 풀이 2는 중선정리로 한 줄에 끝냈어요. 둘 다 AM² = ${fyo(am2)}.\n'
          '발상 트리거: 중선이 보이면 중선정리 AB² + AC² = 2(AM² + BM²). 좌표로 증명한 성질이라 결과는 같지만 계산이 훨씬 짧아요.',
      1 => '풀이 1은 바르게 계산해 AM² = ${fyo(am2)}. 풀이 2는 중선정리에서 2를 빠뜨렸어요. 바른 식은 AB² + AC² = 2(AM² + BM²)예요.\n'
          '발상 트리거: 공식이 헷갈리면 M을 원점에 두고 B, C를 x축 위에 놓아 직접 확인해요.',
      2 => '풀이 1은 두 식을 더할 때 (x + $a)² + (x − $a)²에서 생기는 ${feul(2 * a * a)} 빠뜨렸어요. 풀이 2는 중선정리로 바르게 AM² = ${feul(am2)} 얻었어요.\n'
          '발상 트리거: 좌표 풀이는 안전하지만 계산이 길어 실수가 끼기 쉬워요. 도형 성질로 바로 가는 길을 먼저 떠올려요.',
      _ => '풀이 1은 ${feul(2 * a * a)} 빠뜨렸고, 풀이 2는 중선정리의 2를 빠뜨렸어요. 바른 답은 AM² = ${fyo(am2)}.\n'
          '발상 트리거: 중선정리 AB² + AC² = 2(AM² + BM²)는 좌표 (−a, 0), (a, 0), (x, y)로 곧바로 확인할 수 있어요.',
    };
    return _item(h1Fixed('삼각형 ABC에서 AB = $c, AC = $b, BC = $bc이고 변 BC의 중점을 M이라 할 때, AM²의 값을 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?',
        answer, _cmpChoices, why));
  }
}

ElemAdvancedItem h1LineLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Range(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

const List<int> _sList = [1, -1, 2, -2, 3, -3];

/// 두 직선 l₁: y = sx + n, l₂: kx + y − kp − q = 0 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  while (true) {
    final s = pick(r, _sList), n1 = rnd(r, -4, 4), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
    if (p == 0 && q == 0) continue;
    if (n1 == q - s * p) continue; // l₁이 정점을 지나면 평행 대신 일치가 생긴다.
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    final l2 = 'kx + y${_plus(-p, 'k')}${tail(-q)} = 0';
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? -s : pick(r, [s, -s + 1, -s - 1]);
          return (
            text: 'k = ${numText(shown)}이면 두 직선은 평행하다.',
            truth: truth,
            why: 'l₂의 기울기는 −k라 평행하려면 −k = ${numText(s)}, k = ${fyo(numText(-s))} 이때 l₂는 정점 ${feul(pt(p, q))} 지나고 l₁은 지나지 않아 일치하지 않아요',
          );
        case 1:
          final real = fi(1) / fi(s);
          final shown = truth ? real : -real;
          return (
            text: 'k = ${shown.text}이면 두 직선은 서로 수직이다.',
            truth: truth,
            why: '${numText(s)} × (−k) = −1에서 k = ${fyo(real.text)}',
          );
        case 2:
          final shown = truth ? pt(p, q) : pick(r, [pt(q, p), pt(-p, q), pt(p, -q)].where((t) => t != pt(p, q)).toList());
          return (
            text: '직선 l₂는 k의 값에 관계없이 점 ${feul(shown)} 지난다.',
            truth: shown == pt(p, q),
            why: 'l₂를 k에 대하여 정리하면 k(${xm(p)}) + (${xm(q, 'y')}) = 0이라 x = ${numText(p)}, y = ${fen(numText(q))} 늘 성립해요. 정점은 ${fyo(pt(p, q))}',
          );
        default:
          final k = nz(r, -3, 3);
          if (k + s == 0) return make(kind, truth);
          final x = Fr(k * p + q - n1, s + k);
          final shown = truth ? x : x + fi(1);
          return (
            text: 'k = ${numText(k)}일 때, 두 직선의 교점의 x좌표는 ${shown.text}이다.',
            truth: truth,
            why: '${feul('${coefOf(s, 'x')}${tail(n1)} = ${coefOf(-k, 'x')}${tail(k * p + q)}')} 풀면 x = ${fyo(x.text)}',
          );
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    final p0 = hapQ('두 직선 l₁: ${yLineI(s, n1)}, l₂: $l2에 대하여', stmts);
    return _item(ElemProblem(
      prompt: p0.prompt,
      answer: p0.answer,
      choices: p0.choices,
      explanation: '${p0.explanation}\n발상 트리거: k가 들어 있는 직선은 먼저 k에 대하여 정리해 「k에 관계없이 지나는 점」을 찾아 두면 평행 · 일치를 가르기 쉬워요.',
    ));
  }
}

/// 두 직선의 교점을 지나는 직선(l₁ + kl₂ = 0).
ElemAdvancedItem _lv3Pencil(Random r) {
  while (true) {
    final (px, py) = (rnd(r, -3, 3), rnd(r, -3, 3));
    final a1 = nz(r, -3, 3), b1 = nz(r, -3, 3), a2 = nz(r, -3, 3), b2 = nz(r, -3, 3);
    if (a1 * b2 - a2 * b1 == 0) continue;
    final c1 = -a1 * px - b1 * py, c2 = -a2 * px - b2 * py;
    final (qx, qy) = (rnd(r, -4, 4), rnd(r, -4, 4));
    if (qx == px) continue;
    final l1q = a1 * qx + b1 * qy + c1, l2q = a2 * qx + b2 * qy + c2;
    if (l1q == 0 || l2q == 0) continue;
    final k = Fr(-l1q, l2q);
    final m = Fr(qy - py, qx - px);
    final yInt = fi(py) - m * fi(px);
    final l1 = gen3(a1, b1, c1).replaceAll(' = 0', ''), l2 = gen3(a2, b2, c2).replaceAll(' = 0', '');
    return _item(frOrSigned(r, '두 직선 ${gen3(a1, b1, c1)}, ${gen3(a2, b2, c2)}의 교점과 점 ${feul(pt(qx, qy))} 지나는 직선의 y절편은?', yInt,
        [-yInt, fi(qy) - m * fi(qx) + fi(1), fi(py) + m * fi(px), m],
        '두 직선의 교점을 지나는 직선은 ($l1) + k($l2) = 0 꼴이에요. 점 ${feul(pt(qx, qy))} 넣으면 ${numText(l1q)}${_plus(l2q, 'k')} = 0, k = ${fyo(k.text)}. '
        '이 식을 정리해도 되고, 교점 ${feul(pt(px, py))} 구해 두 점을 이어도 돼요. 기울기는 ${fira(m.text)} y절편은 ${fyo(yInt.text)}.\n'
        '발상 트리거: 교점을 직접 구하기 번거로우면 l₁ + kl₂ = 0에 지나는 점을 넣어 k만 구해요.'));
  }
}

/// 수직 조건: 풀이 1(기울기의 곱) vs 풀이 2(일반형 aa′ + bb′ = 0).
ElemAdvancedItem _lv3Compare(Random r) {
  while (true) {
    final p = nz(r, -4, 4), b = nz(r, -4, 4), c1 = nz(r, -5, 5), c2 = nz(r, -5, 5);
    if (p == -b || p == -2 * b) continue; // 평행 조건으로 얻은 합이 우연히 정답과 같아지지 않게
    final ap = lin(1, -p, 'a');
    final l1 = 'ax + ($ap)y${tail(c1)} = 0', l2 = '($ap)x${_plus(b, 'y')}${tail(c2)} = 0';
    final sum = p - b;
    final variant = rnd(r, 0, 3);
    final bad1 = '풀이 1: 두 직선의 기울기는 −{a/$ap}, −{$ap/${numText(b)}}이고 곱이 −1이므로 {a/${numText(b)}} = −1, a = ${numText(-b)}이다. 따라서 합은 ${numText(-b)}이다.';
    final good1 = '풀이 1: 기울기의 곱이 −1이라 놓으면 a = ${numText(-b)}이다. 기울기를 쓸 수 없는 a = ${numText(p)}일 때를 따로 보면 두 직선이 y축, x축에 평행해 수직이다. 따라서 합은 ${numText(sum)}이다.';
    final good2 = '풀이 2: aa′ + bb′ = 0에서 a($ap)${_plus(b, '($ap)')} = 0, ($ap)(${lin(1, b, 'a')}) = 0이므로 a = ${numText(p)} 또는 a = ${numText(-b)}이다. 따라서 합은 ${numText(sum)}이다.';
    final bad2 = '풀이 2: ab′ − a′b = 0에서 ${coefOf(b, 'a')} − ($ap)² = 0, ${quad(-(2 * p + b), p * p, 'a')} = 0이므로 근과 계수의 관계에서 합은 ${numText(2 * p + b)}이다.';
    final (s1, s2) = switch (variant) { 0 => (bad1, good2), 1 => (good1, good2), 2 => (good1, bad2), _ => (bad1, bad2) };
    final answer = switch (variant) { 0 => _cmpChoices[1], 1 => _cmpChoices[2], 2 => _cmpChoices[0], _ => _cmpChoices[3] };
    final why = switch (variant) {
      0 => '풀이 1은 기울기로 나누면서 a = ${numText(p)}(한 직선이 y축에 평행해 기울기가 없는 경우)를 놓쳤어요. 이때 두 직선은 x = 상수, y = 상수 꼴이라 수직이에요. 풀이 2가 옳고 합은 ${fyo(numText(sum))}.\n'
          '발상 트리거: 계수에 문자가 있으면 기울기가 없을 수 있어요. 일반형 aa′ + bb′ = 0은 그런 경우까지 한 번에 담아서 더 안전하고 빨라요.',
      1 => '풀이 1은 기울기가 없는 경우를 따로 확인했고, 풀이 2는 일반형 조건으로 한 번에 구했어요. 둘 다 합은 ${fyo(numText(sum))}.\n'
          '발상 트리거: 표준형(기울기)으로 풀 때는 「기울기가 없는 경우」를 꼭 따로 보고, 처음부터 일반형을 쓰면 그 확인이 필요 없어요.',
      2 => '풀이 1은 경우를 나눠 바르게 구했어요. 풀이 2는 수직 조건 aa′ + bb′ = 0 대신 평행 조건 ab′ − a′b = 0을 썼어요. 바른 합은 ${fyo(numText(sum))}.\n'
          '발상 트리거: 평행 · 일치는 ab′ − a′b = 0, 수직은 aa′ + bb′ = 0. 「곱해서 더하기 = 수직」으로 기억해요.',
      _ => '풀이 1은 a = ${fyo(numText(p))}인 경우를 놓쳤고, 풀이 2는 평행 조건을 썼어요. 바른 합은 ${fyo(numText(sum))}.\n'
          '발상 트리거: 문자 계수의 수직 조건은 일반형 aa′ + bb′ = 0으로 세우면 빠짐이 없어요.',
    };
    return _item(h1Fixed('두 직선 $l1, ${fga(l2)} 서로 수직이 되도록 하는 모든 상수 a의 값의 합을 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?',
        answer, _cmpChoices, why));
  }
}

ElemAdvancedItem h1LineLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Pencil(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 점과 직선 · 평행한 두 직선 · 넓이 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final (a0, b0, h) = pick(r, kNormTriples);
    final a = r.nextBool() ? a0 : -a0, b = r.nextBool() ? b0 : -b0;
    final c1 = nz(r, -9, 9), c2 = rnd(r, -9, 9);
    if (c1 == c2) continue;
    final (p, q) = (rnd(r, -4, 4), rnd(r, -4, 4));
    final v = a * p + b * q + c1;
    if (v == 0) continue;
    final want = _target(r);
    final d1 = Fr(v.abs(), h), d2 = Fr((c1 - c2).abs(), h), area = Fr(c1 * c1, 2 * (a * b).abs());
    final stmts = <HapStmt>[
      (
        text: '점 P와 직선 l₁ 사이의 거리는 ${(want[0] ? d1 : d1 + Fr(1, h)).text}이다.',
        truth: want[0],
        why: '{|${numText(a)} × ${par(p)} + ${par(b)} × ${par(q)} + ${par(c1)}|/$h} = ${fyo(d1.text)}',
      ),
      (
        text: '두 직선 l₁, l₂ 사이의 거리는 ${(want[1] ? d2 : Fr((c1 + c2).abs() == (c1 - c2).abs() ? (c1 - c2).abs() + 1 : (c1 + c2).abs(), h)).text}이다.',
        truth: want[1],
        why: '계수가 같으니 {|${numText(c1)} − ${par(c2)}|/$h} = ${fyo(d2.text)}',
      ),
      (
        text: '직선 l₁과 x축, y축으로 둘러싸인 부분의 넓이는 ${(want[2] ? area : area * fi(2)).text}이다.',
        truth: want[2],
        why: 'x절편 ${Fr(-c1, a).text}, y절편 ${fen(Fr(-c1, b).text)} 넓이는 {1/2} × ${Fr(c1.abs(), a.abs()).text} × ${Fr(c1.abs(), b.abs()).text} = ${fyo(area.text)}',
      ),
    ];
    final p0 = hapQ('점 ${fwa(npt('P', p, q))} 두 직선 l₁: ${gen3(a, b, c1)}, l₂: ${gen3(a, b, c2)}에 대하여', stmts);
    return _item(ElemProblem(
      prompt: p0.prompt,
      answer: p0.answer,
      choices: p0.choices,
      explanation: '${p0.explanation}\n발상 트리거: 점과 직선 사이의 거리 공식 하나로 「점 → 직선」, 「평행선 → 평행선」, 「넓이의 높이」를 모두 계산할 수 있어요.',
    ));
  }
}

/// 직선 y = x 위의 점 P에 대한 AP + PB의 최솟값(대칭이동).
ElemAdvancedItem _lv4Reflect(Random r) {
  while (true) {
    final (ax, ay) = (rnd(r, -4, 4), rnd(r, -4, 4));
    final (u, v) = signedTriple(r, pool: const [(3, 4), (4, 3), (6, 8), (8, 6), (5, 12), (12, 5)]);
    final b2x = ax + u, b2y = ay + v; // B′
    final bx = b2y, by = b2x; // B는 B′를 y = x에 대하여 대칭이동한 점
    final sa = ay - ax, sb = by - bx;
    if (sa == 0 || sb == 0 || sa.sign != sb.sign) continue;
    if (bx.abs() > 10 || by.abs() > 10) continue;
    final len = isqrt(u * u + v * v)!;
    return _item(numQ('두 점 ${npt('A', ax, ay)}, ${fwa(npt('B', bx, by))} 직선 y = x 위를 움직이는 점 P에 대하여 AP + PB의 최솟값은?', len,
        '두 점 A, B는 직선 y = x의 같은 쪽에 있어요. B를 y = x에 대하여 대칭이동한 점 B′${fen(pt(b2x, b2y))} PB = PB′를 만족해요. '
        'AP + PB = AP + PB′ ≥ AB′ = √{${par(u)}² + ${par(v)}²} = ${fyo(len)}. P가 선분 AB′와 직선 y = x의 교점일 때 최소예요.\n'
        '발상 트리거: 「직선 위의 점까지 갔다가 다시 가는 길」의 최솟값은 한 점을 그 직선에 대하여 대칭이동해 곧은 선분으로 펴요.',
        figure: planeFig(points: [('A', ax, ay), ('B', bx, by)], lines: const [(1.0, 0.0)])));
  }
}

/// 두 직선이 이루는 각의 이등분선(같은 거리의 자취).
ElemAdvancedItem _lv4Bisector(Random r) {
  while (true) {
    final (a1, b1, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13)]);
    final pool = h == 5 ? const [(3, 4), (4, 3), (3, -4), (4, -3)] : const [(5, 12), (12, 5), (5, -12), (12, -5)];
    final (a2, b2) = pick(r, pool);
    if (a1 * b2 - a2 * b1 == 0) continue;
    final c1 = rnd(r, -6, 6), c2 = rnd(r, -6, 6);
    final m1 = normLine(a1 - a2, b1 - b2, c1 - c2), m2 = normLine(a1 + a2, b1 + b2, c1 + c2);
    final good = {m1, m2};
    final ansL = r.nextBool() ? m1 : m2;
    final cands = [
      normLine(a1 - a2, b1 + b2, c1 - c2),
      normLine(a1 + a2, b1 - b2, c1 + c2),
      normLine(a1 - a2, b1 - b2, c1 + c2),
      normLine(a1 + a2, b1 + b2, c1 - c2),
      normLine(a1 + a2, b1 + b2, c1 + c2 + 2),
      normLine(a1 - a2, b1 - b2, c1 - c2 + 3),
      normLine(a2 - a1, b1 - b2, c1 - c2),
    ];
    final wrong = [
      for (final w in cands)
        if (!good.contains(w) && !(w.$1 == 0 && w.$2 == 0)) gen3(w.$1, w.$2, w.$3),
    ];
    if (wrong.toSet().length < 4) continue;
    final ans = gen3(ansL.$1, ansL.$2, ansL.$3);
    return _item(h1Choice(r, '두 직선 ${gen3(a1, b1, c1)}, ${fga(gen3(a2, b2, c2))} 이루는 각을 이등분하는 직선의 방정식인 것은?', ans, wrong,
        '각의 이등분선 위의 점 (x, y)는 두 직선까지의 거리가 같아요. {|${gen3(a1, b1, c1).replaceAll(' = 0', '')}|/$h} = {|${gen3(a2, b2, c2).replaceAll(' = 0', '')}|/$h}에서 '
        '${fyo('${gen3(a1, b1, c1).replaceAll(' = 0', '')} = ±(${gen3(a2, b2, c2).replaceAll(' = 0', '')})')}. 정리하면 ${gen3(m1.$1, m1.$2, m1.$3)} 또는 ${fyo(gen3(m2.$1, m2.$2, m2.$3))} 보기 중에서는 ${fyo(ans)}.\n'
        '발상 트리거: 「두 직선에서 같은 거리」 = 각의 이등분선. 절댓값을 풀면 이등분선이 두 개 나와요(서로 수직).'));
  }
}

ElemAdvancedItem h1LineLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Reflect(r),
      _ => _lv4Bisector(r),
    };

final ElemAdvancedLadder h1LineBaselineLadder = ElemAdvancedLadder(
  unitId: 'h1-line',
  treeId: '고1-직선-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '삼각형 ㄱ·ㄴ·ㄷ · 선분과 만나는 기울기 · 풀이 비교(좌표 vs 중선정리)',
      summary: '세 점으로 만든 삼각형의 성질을 ㄱ·ㄴ·ㄷ으로 판단하고, 원점을 지나는 직선이 선분과 만나는 기울기 범위를 구하고, 중선의 길이를 좌표 풀이와 중선정리로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 삼각형의 거리 · 무게중심', '선분과 만나는 직선의 기울기 범위', '풀이 1 vs 풀이 2 중선의 길이'],
      seconds: 80,
      gen: h1LineLv2,
      guideSource: h1LineGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: 'k가 들어 있는 두 직선 · 교점을 지나는 직선 · 풀이 비교(표준형 vs 일반형)',
      summary: 'k가 들어 있는 두 직선의 평행 · 수직 · 정점을 ㄱ·ㄴ·ㄷ으로 가리고, l₁ + kl₂ = 0으로 교점을 지나는 직선을 구하고, 수직 조건을 표준형과 일반형으로 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 문자 계수 두 직선', '두 직선의 교점을 지나는 직선', '풀이 1 vs 풀이 2 수직 조건'],
      seconds: 100,
      gen: h1LineLv3,
      guideSource: h1LineGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '거리 ㄱ·ㄴ·ㄷ · 꺾인 길의 최솟값 · 각의 이등분선',
      summary: '점과 직선 · 평행선 사이의 거리와 넓이를 ㄱ·ㄴ·ㄷ으로 판단하고, 직선 y = x 위의 점을 거치는 길의 최솟값을 대칭이동으로 구하고, 두 직선이 이루는 각의 이등분선을 찾아요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 거리와 넓이', '대칭이동으로 최솟값', '각의 이등분선(같은 거리의 자취)'],
      seconds: 120,
      gen: h1LineLv4,
      guideSource: h1LineGuideLv4,
    ),
  ],
);

ElemAdvancedStep _appendHard(ElemAdvancedStep step, List<String> labels, ElemAdvancedGen extra) => ElemAdvancedStep(
  level: step.level, title: step.title, summary: step.summary,
  typeTitles: [...step.typeTitles, ...labels], seconds: step.seconds,
  guideSource: step.guideSource, displayDifficulty: step.displayDifficulty, directTypeReview: step.directTypeReview,
  gen: (r,i) { final k = i % (step.typeTitles.length + labels.length); return k < step.typeTitles.length ? step.gen(r,k) : extra(r,k-step.typeTitles.length); },
);
final ElemAdvancedLadder h1LineLadder = ElemAdvancedLadder(
  unitId: h1LineBaselineLadder.unitId, treeId: h1LineBaselineLadder.treeId, branches: h1LineBaselineLadder.branches,
  steps: [
    _appendHard(h1LineBaselineLadder.steps[0], [h1LineCoach03.problemTitle,h1LineCoach05.problemTitle,h1LineCoach08.problemTitle], (r,i)=>switch(i){0=>h1LineHardGenLv3(r,1),1=>h1LineHardGenLv4(r,2),_=>h1LineHardGenLv2(r,1)}),
    _appendHard(h1LineBaselineLadder.steps[1], [h1LineCoach07.problemTitle], (r,i)=>h1LineHardGenLv2(r,0)),
    _appendHard(h1LineBaselineLadder.steps[2], [h1LineCoach01.problemTitle,h1LineCoach04.problemTitle,h1LineCoach06.problemTitle], (r,i)=>switch(i){0=>h1LineHardGenLv3(r,0),1=>h1LineHardGenLv4(r,1),_=>h1LineHardGenLv3(r,2)}),
  ],
);