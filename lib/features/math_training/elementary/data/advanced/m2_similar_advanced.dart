/// 중2 「도형의 닮음」(대단원 `m2-similar`, 저장 기준 `중2-닮음-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 닮음비와 둘레 · 넓이, 삼각형과 평행선, 직각삼각형의 닮음, 〈보기〉(삼각형의 닮음 조건), 풀이 비교(평행선과 비).
/// - Lv 3 심화: 평행선 사이의 선분의 길이, 중점 연결 정리, 무게중심, 〈보기〉(평행선 · 무게중심 · 사다리꼴), 풀이 비교(무게중심과 넓이).
/// - Lv 4 최상위: 각의 이등분선과 비, 닮은 삼각형을 뺀 넓이, 무게중심을 지나는 평행선, 〈보기〉(이등분선 · 넓이의 비), 풀이 비교(이등분선).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_similar_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _ans(Random r, String prompt, Q v, String exp) =>
    m1QAns(r, prompt, v, [qadd(v, qn(1)), qsub(v, (1, 2)), qmul(v, qn(2)), qadd(v, (1, 2)), qadd(v, qn(2))], exp);

(int, int) _pq(Random r) => retry(() => (rnd(r, 1, 6), rnd(r, 1, 7)), ((int, int) v) => v.$1 != v.$2 && gcd(v.$1, v.$2) == 1);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Ratio(Random r) {
  final (p, q) = _pq(r);
  if (r.nextBool()) {
    final s = p * p * rnd(r, 1, 6) + (r.nextBool() ? 0 : rnd(r, 1, 3));
    final v = simp(s * q * q, p * p);
    return _ans(r, '△ABC ∽ △DEF이고 닮음비가 $p : $q이다. △ABC의 넓이가 $s cm²일 때, △DEF의 넓이는 몇 cm²인가?', v,
        trig('닮음비가 $p : $q이면 넓이의 비는 ${yo('${p * p} : ${q * q}')}. 그래서 △DEF = $s × ${q * q} ÷ ${p * p} = ${yo(qs(v))}.', '넓이의 비는 닮음비의 제곱이에요.', '넓이는 길이 두 개를 곱한 것이라 모든 길이가 k배가 되면 넓이는 k²배가 돼요.'));
  }
  final l = p * rnd(r, 2, 9) + (r.nextBool() ? 0 : 1);
  final v = simp(l * q, p);
  return _ans(r, '△ABC ∽ △DEF이고 닮음비가 $p : $q이다. △ABC의 둘레의 길이가 $l cm일 때, △DEF의 둘레의 길이는 몇 cm인가?', v,
      trig('둘레의 길이의 비는 닮음비와 같아서 ${yo('$p : $q')}. △DEF의 둘레는 $l × $q ÷ $p = ${yo(qs(v))}.', '길이의 비는 닮음비 그대로, 넓이의 비는 제곱이에요.', '둘레는 길이를 더한 것이라 닮음비 그대로이고, 넓이는 길이의 곱이라 닮음비의 제곱이에요.'));
}

ElemAdvancedItem _lv2Par(Random r) {
  final a = rnd(r, 2, 9), b = rnd(r, 1, 9);
  if (r.nextBool()) {
    final d = rnd(r, 2, 12), v = simp(d * (a + b), a);
    return _ans(r, '△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE ∥ BC이고 AD = $a cm, DB = $b cm, DE = $d cm일 때, BC의 길이는 몇 cm인가?', v,
        trig('DE ∥ BC라서 △ADE ∽ △ABC(AA 닮음)이고 닮음비는 AD : AB = ${yo('$a : ${a + b}')}. BC = $d × ${a + b} ÷ $a = ${yo(qs(v))}.', '평행선이 있으면 작은 삼각형과 큰 삼각형이 닮아요.', '평행선이 만드는 동위각이 같고 꼭짓점의 각을 함께 가지니 AA 닮음이에요.'));
  }
  final e = rnd(r, 2, 12), v = simp(e * b, a);
  return _ans(r, '△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE ∥ BC이고 AD = $a cm, DB = $b cm, AE = $e cm일 때, EC의 길이는 몇 cm인가?', v,
      trig('DE ∥ BC이면 AD : DB = AE : EC예요. $a : $b = $e : EC라서 EC = $e × $b ÷ $a = ${yo(qs(v))}.', '삼각형에서 평행선은 두 변을 같은 비로 나눠요.', '평행선이 만드는 작은 삼각형과 큰 삼각형이 닮아서 대응하는 변의 비가 같고, 그래서 두 변이 같은 비로 나뉘어요.'));
}

ElemAdvancedItem _lv2Alt(Random r) {
  final h = rnd(r, 2, 12);
  if (r.nextBool()) {
    final divs = [for (var d = 1; d <= h * h; d++) if ((h * h) % d == 0 && d != h) d];
    final p = pick(r, divs), q = h * h ~/ p;
    return m1Num('∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 빗변 BC에 내린 수선의 발을 H라 하자. BH = $p cm, CH = $q cm일 때, AH의 길이는 몇 cm인가?', h,
        trig('△HBA ∽ △HAC(AA 닮음)라서 BH : AH = AH : CH예요. AH² = $p × $q = ${h * h}이고 AH = $h cm예요.', '직각삼각형의 높이는 AH² = BH × CH로 구해요.', '직각에서 빗변에 수선을 그으면 생기는 두 작은 삼각형이 AA 닮음이라 BH : AH = AH : CH, 곧 AH² = BH × CH예요.'));
  }
  final p = rnd(r, 1, 12), v = simp(h * h, p);
  return _ans(r, '∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 빗변 BC에 내린 수선의 발을 H라 하자. BH = $p cm, AH = $h cm일 때, CH의 길이는 몇 cm인가?', v,
      trig('AH² = BH × CH라서 ${h * h} = $p × CH예요. CH = ${h * h} ÷ $p = ${yo(qs(v))}.', '직각삼각형의 높이는 AH² = BH × CH예요.', '△HBA와 △HAC가 닮음이라 대응변의 비를 곱셈으로 바꾸면 AH² = BH × CH예요.'));
}

const List<(String, bool)> _simConds = [
  ('AB : DE = BC : EF = CA : FD', true),
  ('AB : DE = BC : EF, ∠B = ∠E', true),
  ('∠A = ∠D, ∠B = ∠E', true),
  ('AB : DE = CA : FD, ∠A = ∠D', true),
  ('AB : DE = BC : EF, ∠A = ∠D', false),
  ('∠A = ∠D', false),
  ('AB : DE = BC : EF', false),
  ('AB : DE = CA : FD, ∠B = ∠E', false),
];

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt mk(bool t) {
    final c = pick(r, [for (final e in _simConds) if (e.$2 == t) e.$1]);
    return (text: '△ABC와 △DEF에서 $c이면 △ABC ∽ △DEF이다.', truth: t,
        why: t ? 'SSS · SAS · AA 닮음 중 하나예요' : '두 변의 비가 같아도 그 끼인각이 아니면 닮음이라고 할 수 없어요');
  }

  return m1Hap('다음에 대하여', _uniq(r, [mk, mk, mk, mk]), '닮음 조건은 세 변의 비, 두 변의 비와 그 끼인각, 두 각이에요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 2, 9), b = retry(() => rnd(r, 1, 9), (int v) => v != a), d = rnd(r, 2, 12);
  final good = simp(d * (a + b), a), bad = simp(d * b, a);
  final good1 = 'AD : AB = DE : BC이므로 $a : ${a + b} = $d : BC, BC = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final good2 = '△ADE ∽ △ABC이고 닮음비가 $a : ${a + b}이므로 BC = $d × ${a + b} ÷ $a = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final badS = 'AD : DB = DE : BC이므로 $a : $b = $d : BC, BC = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE ∥ BC이고 AD = $a cm, DB = $b cm, DE = $d cm일 때, BC의 길이는 몇 cm인가?', sound == 1 ? badS : good1, sound != 1,
      sound == 2 ? badS : good2, sound != 2, qs(good),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(good))}.' : 'DE : BC는 AD : DB가 아니라 AD : AB예요. 바른 답은 ${yo(qs(good))}.', '닮은 두 삼각형의 대응변끼리 비를 세워요.', '닮은 삼각형은 대응하는 변의 비가 모두 같아서, 대응 순서만 맞추면 모르는 변을 비례식으로 구할 수 있어요.'));
}

ElemAdvancedItem m2SimilarLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Ratio(r),
      1 => _lv2Par(r),
      2 => _lv2Alt(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Lines(Random r) {
  final a = rnd(r, 2, 9), b = rnd(r, 2, 9), c = rnd(r, 2, 12);
  final v = simp(c * b, a);
  return _ans(r, '평행한 세 직선 l, m, n이 두 직선 p, q와 만난다. 직선 p 위에서 l과 m 사이의 선분의 길이가 $a cm, m과 n 사이의 선분의 길이가 $b cm이고, 직선 q 위에서 l과 m 사이의 선분의 길이가 $c cm일 때, 직선 q 위에서 m과 n 사이의 선분의 길이는 몇 cm인가?', v,
      trig('평행선 사이의 선분의 길이의 비는 같아서 $a : $b = $c : x예요. x = $c × $b ÷ $a = ${yo(qs(v))}.', '평행한 세 직선은 어떤 직선이든 같은 비로 잘라요.', '평행한 세 직선 사이에 보조선을 그으면 삼각형과 평행선 그림이 생겨 어느 직선이든 같은 비로 잘려요.'));
}

ElemAdvancedItem _lv3Mid(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final p = rnd(r, 3, 20), q = rnd(r, 3, 20);
      return m1Num('□ABCD의 두 대각선의 길이가 AC = $p cm, BD = $q cm일 때, 네 변의 중점을 차례로 이은 사각형의 둘레의 길이는 몇 cm인가?', p + q,
          trig('중점 연결 정리로 중점을 이은 사각형의 마주 보는 두 변은 각각 AC의 절반, BD의 절반이에요. 둘레는 2 × ($p ÷ 2) + 2 × ($q ÷ 2) = ${p + q} cm예요.',
              '삼각형의 두 변의 중점을 이은 선분은 나머지 변과 평행하고 길이는 절반이에요.', '중점을 이으면 닮음비 1 : 2인 SAS 닮음이 생겨서, 이은 선분은 나머지 변과 평행하고 길이는 절반이에요.'));
    case 1:
      final a = rnd(r, 2, 14), b = retry(() => rnd(r, 3, 20), (int v) => v != a);
      final v = simp(a + b, 2);
      return _ans(r, 'AD ∥ BC인 사다리꼴 ABCD에서 변 AB, DC의 중점을 각각 M, N이라 하자. AD = $a cm, BC = $b cm일 때, MN의 길이는 몇 cm인가?', v,
          trig('대각선 AC와 MN의 교점을 P라 하면 MP = BC ÷ 2, PN = AD ÷ 2예요. MN = ($b + $a) ÷ 2 = ${yo(qs(v))}.', '사다리꼴의 두 다리의 중점을 이은 선분은 두 밑변의 평균이에요.', '대각선으로 사다리꼴을 두 삼각형으로 나누면 각 삼각형에서 중점 연결 정리로 밑변의 절반씩을 얻어 더하면 두 밑변의 평균이에요.'));
    default:
      final a = rnd(r, 2, 12), b = a + rnd(r, 1, 12);
      final v = simp(b - a, 2);
      return _ans(r, 'AD ∥ BC인 사다리꼴 ABCD에서 변 AB, DC의 중점을 각각 M, N이라 하고, MN이 두 대각선 BD, AC와 만나는 점을 각각 P, Q라 하자. AD = $a cm, BC = $b cm일 때, PQ의 길이는 몇 cm인가?', v,
          trig('MQ = BC ÷ 2 = ${qs(simp(b, 2))}, MP = AD ÷ 2 = ${m2Raseo(qs(simp(a, 2)))} PQ = MQ − MP = ${yo(qs(v))}.', '사다리꼴의 대각선과 중점 연결선의 교점 사이는 두 밑변의 차의 절반이에요.', '대각선과 만나는 두 점까지의 길이가 각각 두 밑변의 절반이라서 그 차가 두 밑변의 차의 절반이에요.'));
  }
}

ElemAdvancedItem _lv3Cent(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final a = rnd(r, 3, 30), v = simp(2 * a, 3);
      return _ans(r, '△ABC의 무게중심을 G라 하자. 중선 AD의 길이가 $a cm일 때, AG의 길이는 몇 cm인가?', v,
          trig('무게중심은 중선을 꼭짓점에서부터 2 : 1로 나눠요. AG = $a × {2/3} = ${yo(qs(v))}.', '무게중심 G: AG : GD = 2 : 1이에요.', '두 중선의 끝점을 이은 선분은 밑변과 평행하고 길이가 절반이라 닮음비 1 : 2인 삼각형이 생겨서 중선이 2 : 1로 나뉘어요.'));
    case 1:
      final s = rnd(r, 6, 120), v = simp(s, 6);
      return _ans(r, '넓이가 $s cm²인 △ABC의 무게중심을 G, 변 BC의 중점을 D라 할 때, △GBD의 넓이는 몇 cm²인가?', v,
          trig('세 중선은 △ABC를 넓이가 같은 삼각형 6개로 나눠요. △GBD = $s ÷ 6 = ${yo(qs(v))}.', '무게중심과 세 중선은 넓이를 6등분해요.', '중선은 밑변을 반으로 나눠 넓이를 이등분하고, 세 중선이 모두 그렇게 나누니 6개의 넓이가 모두 같아요.'));
    default:
      final s = rnd(r, 6, 120), v = simp(s, 3);
      return _ans(r, '넓이가 $s cm²인 △ABC의 무게중심을 G라 할 때, △GAB의 넓이는 몇 cm²인가?', v,
          trig('△GAB, △GBC, △GCA의 넓이는 모두 같아서 △GAB = $s ÷ 3 = ${yo(qs(v))}.', '무게중심과 세 꼭짓점을 이으면 넓이가 3등분돼요.', '무게중심이 중선을 2 : 1로 나누어 세 삼각형의 높이가 모두 원래 높이의 {1/3}이 되니 넓이가 같아요.'));
  }
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final a = rnd(r, 2, 9), b = rnd(r, 1, 9), e = rnd(r, 2, 12), v = simp(e * b, a);
      final shown = t ? v : simp(e * a, b);
      if (!t && qeq(shown, v)) return (text: '△ABC의 변 AB, AC 위의 점 D, E에 대하여 DE ∥ BC이고 AD = $a cm, DB = $b cm, AE = $e cm이면 EC = ${qs(qadd(v, qn(1)))} cm이다.', truth: false, why: 'EC = $e × $b ÷ $a = ${qs(v)} cm예요');
      return (text: '△ABC의 변 AB, AC 위의 점 D, E에 대하여 DE ∥ BC이고 AD = $a cm, DB = $b cm, AE = $e cm이면 EC = ${qs(shown)} cm이다.', truth: t, why: 'EC = $e × $b ÷ $a = ${qs(v)} cm예요');
    },
    (t) {
      final ok = ['△ABC의 무게중심 G에 대하여 △GAB의 넓이는 △ABC의 넓이의 {1/3}이다.', '△ABC의 무게중심 G와 중선 AD에 대하여 AG : GD = 2 : 1이다.'];
      final no = ['△ABC의 무게중심 G에 대하여 △GAB의 넓이는 △ABC의 넓이의 {1/2}이다.', '△ABC의 무게중심 G와 중선 AD에 대하여 AG : GD = 1 : 2이다.'];
      return (text: pick(r, t ? ok : no), truth: t, why: '무게중심은 중선을 2 : 1로 나누고, 세 꼭짓점과 이으면 넓이를 3등분해요');
    },
    (t) {
      final a = rnd(r, 2, 14), b = retry(() => rnd(r, 3, 20), (int v) => v != a), v = simp(a + b, 2);
      final shown = t ? v : qn(a + b);
      return (text: 'AD = $a cm, BC = $b cm인 사다리꼴 ABCD(AD ∥ BC)에서 AB, DC의 중점을 M, N이라 하면 MN = ${qs(shown)} cm이다.', truth: t, why: 'MN = ($a + $b) ÷ 2 = ${qs(v)} cm예요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '평행선의 비, 무게중심의 2 : 1, 중점 연결 정리를 차례로 확인해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final s = rnd(r, 6, 120), good = simp(s, 6), bad = simp(s, 3);
  final good1 = '△ABD = {1/2} × $s이고 GD = {1/3} × AD이므로 △GBD = {1/3} × △ABD = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final good2 = '세 중선이 △ABC를 넓이가 같은 6개의 삼각형으로 나누므로 △GBD = $s ÷ 6 = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final badS = '△ABD = {1/2} × $s이고 AG : GD = 2 : 1이므로 △GBD = {2/3} × △ABD = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('넓이가 $s cm²인 △ABC의 무게중심을 G, 변 BC의 중점을 D라 할 때, △GBD의 넓이는 몇 cm²인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(good),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(good))}.' : '△GBD의 높이는 GD에 비례하고 GD는 AD의 {1/3}이에요. {2/3}는 △GAB 쪽이라서 바른 답은 ${yo(qs(good))}.',
          '무게중심에서 GD는 중선의 {1/3}이에요.', '무게중심은 중선을 꼭짓점에서부터 2 : 1로 나누니 GD는 전체 중선의 {1/3}이에요.'));
}

ElemAdvancedItem m2SimilarLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Lines(r),
      1 => _lv3Mid(r),
      2 => _lv3Cent(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

(int, int, int) _sides(Random r) => retry(() => (rnd(r, 4, 15), rnd(r, 4, 15), rnd(r, 4, 15)),
    ((int, int, int) v) => v.$2 != v.$3 && v.$1 < v.$2 + v.$3 && v.$2 < v.$1 + v.$3 && v.$3 < v.$1 + v.$2);

ElemAdvancedItem _lv4Bis(Random r) {
  final (a, b, c) = _sides(r);
  final v = simp(a * c, b + c);
  return _ans(r, '△ABC에서 ∠A의 이등분선이 변 BC와 만나는 점을 D라 하자. AB = $c cm, BC = $a cm, CA = $b cm일 때, BD의 길이는 몇 cm인가?', v,
      trig('각의 이등분선은 대변을 이웃한 두 변의 비로 나눠서 BD : DC = AB : AC = ${yo('$c : $b')}. BD = $a × $c ÷ ${b + c} = ${yo(qs(v))}.',
          'BD : DC = AB : AC(각의 이등분선의 성질)예요.', '두 삼각형 ABD, ADC는 높이가 같아 넓이의 비가 BD : DC이고, D에서 두 변까지의 거리가 같아 넓이의 비가 AB : AC이기도 해요.'));
}

ElemAdvancedItem _lv4Trap(Random r) {
  final (p, q) = _pq(r);
  final s = rnd(r, 2, 30);
  final v = simp(s * ((p + q) * (p + q) - p * p), p * p);
  return _ans(r, '△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE ∥ BC이고 AD : DB = $p : $q이다. △ADE의 넓이가 $s cm²일 때, □DBCE의 넓이는 몇 cm²인가?', v,
      trig('△ADE ∽ △ABC이고 닮음비는 ${m2Raseo('$p : ${p + q}')} 넓이의 비는 ${yo('${p * p} : ${(p + q) * (p + q)}')}. △ABC = ${qs(simp(s * (p + q) * (p + q), p * p))}이고 □DBCE = △ABC − △ADE = ${yo(qs(v))}.',
          '닮음비 m : n이면 넓이의 비는 m² : n²이고, 사다리꼴 부분은 그 차예요.', '닮은 삼각형의 넓이의 비는 닮음비의 제곱이라서 큰 삼각형에서 작은 삼각형을 빼면 사다리꼴 부분이 돼요.'));
}

ElemAdvancedItem _lv4CentPar(Random r) {
  if (r.nextBool()) {
    final a = rnd(r, 3, 30), v = simp(2 * a, 3);
    return _ans(r, '△ABC의 무게중심 G를 지나고 변 BC에 평행한 직선이 AB, AC와 만나는 점을 각각 D, E라 하자. BC = $a cm일 때, DE의 길이는 몇 cm인가?', v,
        trig('중선 AM에서 AG : AM = 2 : 3이고 DE ∥ BC라서 △ADE ∽ △ABC, 닮음비는 2 : 3이에요. DE = $a × {2/3} = ${yo(qs(v))}.', '무게중심을 지나는 평행선은 닮음비 2 : 3을 만들어요.', '무게중심은 중선을 2 : 1로 나누니 꼭짓점에서 무게중심까지가 중선의 {2/3}이고, 평행선이 만드는 삼각형의 닮음비가 2 : 3이에요.'));
  }
  final s = rnd(r, 5, 90), v = simp(4 * s, 9);
  return _ans(r, '넓이가 $s cm²인 △ABC의 무게중심 G를 지나고 변 BC에 평행한 직선이 AB, AC와 만나는 점을 각각 D, E라 할 때, △ADE의 넓이는 몇 cm²인가?', v,
      trig('닮음비가 2 : 3이라서 넓이의 비는 4 : 9예요. △ADE = $s × {4/9} = ${yo(qs(v))}.', '닮음비 2 : 3 → 넓이의 비 4 : 9예요.', '넓이는 길이의 곱이라 닮음비 2 : 3을 제곱해 4 : 9가 돼요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final (a, b, c) = _sides(r);
      final v = simp(a * c, b + c), w = simp(a, 2);
      final shown = t ? v : (qeq(w, v) ? qadd(v, qn(1)) : w);
      return (text: 'AB = $c cm, BC = $a cm, CA = $b cm인 △ABC에서 ∠A의 이등분선이 BC와 만나는 점을 D라 하면 BD = ${qs(shown)} cm이다.', truth: t, why: 'BD : DC = ${m2Raseo('$c : $b')} BD = ${qs(v)} cm예요');
    },
    (t) {
      final (p, q) = _pq(r);
      final (x, y) = t ? (p * p, q * q) : (p, q);
      return (text: '닮음비가 $p : $q인 두 삼각형의 넓이의 비는 $x : $y이다.', truth: t, why: '넓이의 비는 닮음비의 제곱인 ${yo('${p * p} : ${q * q}')}');
    },
    (t) {
      final a = rnd(r, 3, 30), v = simp(2 * a, 3);
      final shown = t ? v : simp(a, 3);
      return (text: 'BC = $a cm인 △ABC의 무게중심을 지나고 BC에 평행한 직선이 AB, AC와 만나는 점을 D, E라 하면 DE = ${qs(shown)} cm이다.', truth: t, why: '닮음비가 2 : 3이라 DE = ${qs(v)} cm예요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '이등분선은 이웃한 변의 비, 넓이는 닮음비의 제곱, 무게중심은 2 : 3이에요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (a, b, c) = _sides(r);
  final good = simp(a * c, b + c), bad = simp(a, 2);
  final good1 = 'BD : DC = AB : AC = $c : $b이므로 BD = $a × $c ÷ ${b + c} = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final good2 = 'BD = x라 하면 x : ($a − x) = $c : $b에서 ${b}x = ${c * a} − ${c}x, x = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final badS = '각의 이등분선은 대변을 이등분하므로 BD = $a ÷ 2 = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('△ABC에서 ∠A의 이등분선이 변 BC와 만나는 점을 D라 하자. AB = $c cm, BC = $a cm, CA = $b cm일 때, BD의 길이는 몇 cm인가?', sound == 1 ? badS : good1, sound != 1,
      sound == 2 ? badS : good2, sound != 2, qs(good),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(good))}.' : 'AB ≠ AC이면 이등분선은 BC를 이등분하지 않아요. BD : DC = AB : AC라서 바른 답은 ${yo(qs(good))}.', '각의 이등분선은 대변을 이웃한 두 변의 비로 나눠요.', '이등분선이 만든 두 삼각형은 높이가 같고, D에서 두 변까지 거리도 같아 넓이의 비가 두 가지로 같아져요.'));
}

ElemAdvancedItem m2SimilarLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Bis(r),
      1 => _lv4Trap(r),
      2 => _lv4CentPar(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2SimilarLadder = ElemAdvancedLadder(
  unitId: 'm2-similar',
  treeId: '중2-닮음-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '닮음비 · 삼각형과 평행선 · 직각삼각형의 닮음',
      summary: '닮음비로 둘레와 넓이를 구하고, 평행선이 만드는 닮은 삼각형과 직각삼각형의 높이를 다뤄요.',
      typeTitles: const ['닮음비와 둘레 · 넓이', '삼각형과 평행선', '직각삼각형의 닮음', '〈보기〉 닮음 조건', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2SimilarLv2,
      guideSource: m2SimilarGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '평행선 사이의 선분 · 중점 연결 정리 · 무게중심',
      summary: '평행한 세 직선이 만드는 비, 삼각형과 사다리꼴의 중점 연결 정리, 무게중심의 길이와 넓이를 구해요.',
      typeTitles: const ['평행선 사이의 선분', '중점 연결 정리', '무게중심의 길이와 넓이', '〈보기〉 평행선 · 무게중심 · 사다리꼴', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2SimilarLv3,
      guideSource: m2SimilarGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '각의 이등분선 · 넓이의 비 · 무게중심을 지나는 평행선',
      summary: '각의 이등분선의 비, 닮은 삼각형을 뺀 사다리꼴의 넓이, 무게중심을 지나는 평행선이 만드는 2 : 3 닮음을 다뤄요.',
      typeTitles: const ['각의 이등분선과 비', '닮음과 넓이의 차', '무게중심을 지나는 평행선', '〈보기〉 이등분선 · 넓이의 비', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2SimilarLv4,
      guideSource: m2SimilarGuideLv4,
    ),
  ],
);
