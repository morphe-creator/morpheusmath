/// 고3 「확률과 통계」 1단원 「경우의 수」 (고3 과정 grade 12, 2022 개정 확률과 통계 첫째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-comb.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_comb_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위) → 대단원 평가.
///
/// 소단원
/// - 고3-경우-01 원순열 (회전하여 일치하는 배열은 같은 것, {n!/n} = (n − 1)!, ₙPᵣ을 r로 나누기, 이웃 · 마주 보기, 다각형 탁자, 원판 · 각뿔 색칠)
/// - 고3-경우-02 중복순열 (ₙΠᵣ = nʳ, 편지와 우체통, 함수의 개수, 중복을 허락하여 만드는 자연수, 모스 부호 · 신호, 여사건)
/// - 고3-경우-03 같은 것이 있는 순열 ({n!/p!q!r!}, 숫자 카드, 순서가 정해진 배열, 최단 경로 · 지나는 점 · 막힌 도로, 계단 오르기)
/// - 고3-경우-04 중복조합 (ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ, 음이 아닌 · 양의 정수해, 같은 공 나누기, 다항식의 항의 개수, f(a) ≤ f(b)인 함수의 개수)
/// - 고3-경우-05 이항정리와 파스칼의 삼각형 ((a + b)ⁿ의 일반항 ₙCᵣaⁿ⁻ʳbʳ, 계수 · 상수항, ₙC₀ + ₙC₁ + … + ₙCₙ = 2ⁿ, 홀수 번째 · 짝수 번째 항의 합, 하키 스틱 성질, 나머지)
///
/// 단계 key 규칙은 고2 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 확률과 통계 성취기준: [12확통01-01] 원순열 · 중복순열 · 같은 것이 있는 순열, [12확통01-02] 중복조합,
/// [12확통01-03] 이항정리.
const List<String> _codesPerm = ['12확통01-01'];
const List<String> _codesH = ['12확통01-02'];
const List<String> _codesBin = ['12확통01-03'];
const List<String> _codesAll = ['12확통01-01', '12확통01-02', '12확통01-03'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 참 · 거짓을 반반으로 고른다.
bool _coin(Random r) => r.nextBool();

/// 원탁 이야기에 쓰는 모임 이름.
const List<String> _groups = ['학생', '친구', '선수', '회원'];

// ───────────────────────── 1. 원순열 ─────────────────────────

const String _rot = '(단, 회전하여 일치하는 것은 같은 것으로 본다.)';

const List<_Fact> _t1Facts = [
  ('서로 다른 n개를 원형으로 배열하는 원순열의 수는 (n − 1)!이다.', true, '일렬로 나열한 n!가지가 회전하면 n개씩 같은 배열이라 {n!/n} = (n − 1)!이에요'),
  ('서로 다른 n개를 원형으로 배열하는 원순열의 수는 n!이다.', false, '회전하여 일치하는 n개의 배열을 하나로 보므로 n!을 n으로 나눈 (n − 1)!이에요'),
  ('원순열에서는 회전하여 일치하는 배열을 모두 같은 것으로 본다.', true, '원형으로 배열하면 기준이 되는 자리가 없어서, 돌려서 겹치는 배열은 같은 배열이에요'),
  ('원순열에서는 회전하여 일치하는 배열도 서로 다른 것으로 센다.', false, '돌려서 겹치는 배열은 같은 것으로 봐요. 그래서 일렬로 나열하는 수보다 작아져요'),
  ('서로 다른 n개를 원형으로 배열할 때, 한 원순열에 대응하는 일렬로 나열하는 방법은 n가지이다.', true, '원을 끊는 자리가 n군데라서 한 원순열마다 일렬 배열이 n가지씩 나와요'),
  ('서로 다른 5개를 원형으로 배열하는 방법의 수는 5개를 일렬로 나열하는 방법의 수의 {1/4}이다.', false, '한 원순열마다 일렬 배열이 5가지씩이라 {1/5}이에요. {5!/5} = 4! = 24예요'),
  ('서로 다른 4개를 원형으로 배열하는 방법의 수는 3!이다.', true, '(4 − 1)! = 3! = 6이에요'),
  ('서로 다른 3개를 원형으로 배열하는 방법의 수는 1이다.', false, '(3 − 1)! = 2예요. A, B, C를 시계 방향으로 놓는 것과 시계 반대 방향으로 놓는 것은 돌려도 겹치지 않아요'),
  ('정사각형 모양의 탁자의 각 변에 한 명씩 4명이 앉는 방법의 수는 원탁에 4명이 앉는 방법의 수와 같다.', true, '각 변에 한 명씩이면 자리가 원처럼 돌아가며 놓여서 {4!/4} = 3! = 6으로 같아요'),
  ('원탁에 6명이 앉을 때, 특정한 두 사람이 이웃하여 앉는 방법의 수는 4!이다.', false, '두 사람을 한 묶음으로 보면 5개의 원순열 4!이고, 묶음 안에서 자리를 바꾸는 2가지를 곱해 4! × 2 = 48이에요'),
  ('원탁에 6명이 앉을 때, 특정한 두 사람이 이웃하여 앉는 방법의 수는 4! × 2이다.', true, '두 사람을 한 묶음으로 본 원순열 (5 − 1)! = 4!에 묶음 안의 순서 2가지를 곱해요'),
  ('서로 다른 6가지 색을 모두 사용하여 원을 중심각의 크기가 같은 6개의 부채꼴로 나눈 영역을 칠하는 방법의 수는 6!이다. $_rot', false,
      '6개의 영역이 원 둘레에 돌아가며 놓이니 원순열이에요. (6 − 1)! = 5! = 120이에요'),
  ('서로 다른 6가지 색을 모두 사용하여 원을 중심각의 크기가 같은 6개의 부채꼴로 나눈 영역을 칠하는 방법의 수는 5!이다. $_rot', true,
      '돌려서 같은 색칠은 하나로 보니 원순열 (6 − 1)! = 5!이에요'),
  ('서로 다른 n개를 원형으로 배열하는 방법의 수는 n개를 일렬로 나열하는 방법의 수보다 항상 크다.', false, '원순열은 일렬 배열을 n으로 나눈 수라서 크지 않아요. n = 1일 때만 같고 나머지는 작아요'),
  ('서로 다른 n개 중 r개를 택하여 원형으로 배열하는 방법의 수는 {ₙPᵣ/r}이다.', true, 'r개를 일렬로 나열한 ₙPᵣ가지가 회전하면 r개씩 같아서 r로 나눠요'),
  ('서로 다른 n개 중 r개를 택하여 원형으로 배열하는 방법의 수는 {ₙPᵣ/n}이다.', false, '원에 놓이는 것은 r개라서 r개씩 같은 배열이 생겨요. n이 아니라 r로 나눠요'),
];

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t1Facts);
    case 1:
      final n = rnd(r, 4, 8);
      final v = factorial(n - 1);
      final t = _coin(r);
      final shown = t ? v : pick(r, [factorial(n), factorial(n - 2)]);
      final what = shown == factorial(n) ? '일렬로 나열하는 방법의 수 ${cyo('$n!')}' : cyo('${n - 2}!');
      return h1Ox('서로 다른 $n개를 원형으로 배열하는 방법의 수는 $shown이다.', t,
          '(n − 1)! = ${n - 1}! = ${cyo('$v')}${t ? '' : '. ${cen('$shown')} $what'}');
    case 3:
      if (r.nextBool()) {
        final n = rnd(r, 4, 8);
        final g = pick(r, _groups);
        final v = factorial(n - 1);
        return cntChoice(r, '$g $n명이 원탁에 둘러앉는 방법의 수는?', v, [factorial(n), factorial(n - 2), factorial(n) ~/ 2],
            '회전하여 일치하는 것은 같으니 (n − 1)! = ${n - 1}! = ${cyo('$v')}');
      }
      while (true) {
        final n = rnd(r, 5, 8);
        final k = rnd(r, 3, 4);
        final v = perm(n, k) ~/ k;
        return cntChoice(r, '서로 다른 $n개 중 $k개를 택하여 원형으로 배열하는 방법의 수는?', v, [perm(n, k), comb(n, k), factorial(k - 1)],
            '$k개를 일렬로 나열하는 ${pT(n, k)} = ${perm(n, k)}가지가 회전하면 $k개씩 같으니 {${pT(n, k)}/$k} = ${cyo('$v')}');
      }
    default:
      final n = rnd(r, 5, 8);
      final v = 2 * factorial(n - 2);
      final t = _coin(r);
      final shown = t ? v : pick(r, [factorial(n - 2), 2 * factorial(n - 1)]);
      return h1Ox('$n명이 원탁에 둘러앉을 때, 특정한 두 사람이 이웃하여 앉는 방법의 수는 $shown이다.', t,
          '두 사람을 한 묶음으로 보면 ${n - 1}개의 원순열 ${n - 2}! = ${factorial(n - 2)}이고, 묶음 안의 순서 2가지를 곱해 ${cyo('$v')}');
  }
}

ElemProblem _t1Calc(Random r, int i) {
  final g = pick(r, _groups);
  switch (i % 6) {
    case 0:
      final n = rnd(r, 4, 9);
      final v = factorial(n - 1);
      return numQ('$g $n명이 원탁에 둘러앉는 방법의 수는?', v, '원순열이라 (n − 1)! = ${n - 1}! = ${cyo('$v')}');
    case 1:
      final n = rnd(r, 5, 9);
      final v = 2 * factorial(n - 2);
      return numQ('$g $n명이 원탁에 둘러앉을 때, 특정한 두 명이 이웃하여 앉는 방법의 수는?', v,
          '두 명을 한 묶음으로 보면 ${n - 1}개를 원형으로 배열하는 ${n - 2}! = ${factorial(n - 2)}가지예요. 묶음 안에서 두 명의 자리를 바꾸는 2가지를 곱하면 ${cyo('$v')}');
    case 2:
      final n = rnd(r, 5, 9);
      final all = factorial(n - 1), nb = 2 * factorial(n - 2);
      return numQ('$g $n명이 원탁에 둘러앉을 때, 특정한 두 명이 이웃하지 않게 앉는 방법의 수는?', all - nb,
          '전체 ${n - 1}! = $all에서 두 명이 이웃하는 ${n - 2}! × 2 = ${ceul('$nb')} 빼면 ${cyo('${all - nb}')}');
    case 3:
      final k = rnd(r, 2, 5);
      final v = factorial(k - 1) * factorial(k);
      return numQ('남학생 $k명과 여학생 $k명이 원탁에 둘러앉을 때, 남학생과 여학생이 교대로 앉는 방법의 수는?', v,
          '먼저 남학생 $k명이 원탁에 앉는 방법은 ($k − 1)! = ${factorial(k - 1)}가지예요. 남학생 사이의 $k자리에 여학생 $k명이 앉는 방법은 $k! = ${factorial(k)}가지라서 ${factorial(k - 1)} × ${factorial(k)} = ${cyo('$v')}');
    case 4:
      final n = rnd(r, 5, 9);
      final k = rnd(r, 3, min(5, n - 1));
      final v = perm(n, k) ~/ k;
      return numQ('서로 다른 $n개의 구슬 중 $k개를 택하여 원형으로 배열하는 방법의 수는? $_rot', v,
          '$k개를 택하여 일렬로 나열하는 ${pT(n, k)} = ${perm(n, k)}가지가 회전하면 $k개씩 같아요. {${perm(n, k)}/$k} = ${cyo('$v')}');
    default:
      final (shape, m, k) = pick(r, const [('정삼각형', 3, 2), ('정사각형', 4, 2), ('정삼각형', 3, 1), ('정사각형', 4, 1), ('정삼각형', 3, 3)]);
      final n = m * k;
      final v = factorial(n) ~/ m;
      if (r.nextBool() && k == 1) {
        final (a, b) = pick(r, const [(2, 1), (3, 1)]);
        final nn = 2 * a + 2 * b;
        final vv = factorial(nn) ~/ 2;
        return numQ('직사각형 모양의 탁자의 긴 변에 $a명씩, 짧은 변에 $b명씩 모두 $nn명이 앉는 방법의 수는? $_rot', vv,
            '원순열 (${nn - 1})! = ${factorial(nn - 1)}가지 각각을 탁자에 앉힐 때, 시작 자리를 바꾸면 서로 다른 배열이 $nn ÷ 2 = ${nn ~/ 2}가지씩 생겨요. '
            '${factorial(nn - 1)} × ${nn ~/ 2} = ${cyo('$vv')}');
      }
      return numQ('$shape 모양의 탁자의 각 변에 $k명씩 모두 $n명이 앉는 방법의 수는? $_rot', v,
          k == 1
              ? '각 변에 한 명씩이면 원탁과 같아서 ($n − 1)! = ${cyo('$v')}'
              : '원순열 (${n - 1})! = ${factorial(n - 1)}가지 각각을 탁자에 앉힐 때, 시작 자리를 바꾸면 서로 다른 배열이 $n ÷ $m = $k가지씩 생겨요. ${factorial(n - 1)} × $k = ${cyo('$v')}');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  final g = pick(r, _groups);
  switch (i % 6) {
    case 0:
      final n = rnd(r, 4, 7);
      if (r.nextBool()) {
        final v = factorial(n - 1);
        return numQ('원을 중심각의 크기가 같은 $n개의 부채꼴로 나누고, 서로 다른 $n가지 색을 모두 사용하여 칠하는 방법의 수는? (단, 각 영역에는 한 가지 색만 칠하고, 회전하여 일치하는 것은 같은 것으로 본다.)', v,
            '$n개의 영역이 원 둘레에 돌아가며 놓이니 원순열 ($n − 1)! = ${cyo('$v')}');
      }
      final v = (n + 1) * factorial(n - 1);
      return numQ('가운데 원과 그 둘레를 크기가 같은 $n개의 영역으로 나눈 판을 서로 다른 ${n + 1}가지 색을 모두 사용하여 칠하는 방법의 수는? (단, 각 영역에는 한 가지 색만 칠하고, 회전하여 일치하는 것은 같은 것으로 본다.)', v,
          '가운데 원의 색을 ${n + 1}가지 중 하나로 정하고, 나머지 $n가지 색으로 둘레를 칠하는 원순열 ($n − 1)! = ${factorial(n - 1)}가지를 곱해 ${n + 1} × ${factorial(n - 1)} = ${cyo('$v')}');
    case 1:
      final (name, m) = pick(r, const [('정사각뿔', 4), ('정오각뿔', 5), ('정육각뿔', 6)]);
      final v = (m + 1) * factorial(m - 1);
      return numQ('$name의 각 면을 서로 다른 ${m + 1}가지 색을 모두 사용하여 칠하는 방법의 수는? (단, 각 면에는 한 가지 색만 칠하고, 회전하여 일치하는 것은 같은 것으로 본다.)', v,
          '밑면의 색을 ${m + 1}가지 중 하나로 정하면, 나머지 $m가지 색으로 옆면 $m개를 칠하는 것은 원순열 ($m − 1)! = ${factorial(m - 1)}가지예요. ${m + 1} × ${factorial(m - 1)} = ${cyo('$v')}');
    case 2:
      final n = rnd(r, 6, 9);
      final v = factorial(n - 3) * 6;
      return numQ('$g $n명이 원탁에 둘러앉을 때, 특정한 세 명이 모두 이웃하여 앉는 방법의 수는?', v,
          '세 명을 한 묶음으로 보면 ${n - 2}개의 원순열 (${n - 2} − 1)! = ${factorial(n - 3)}가지이고, 묶음 안의 순서 3! = 6가지를 곱해 ${cyo('$v')}');
    case 3:
      final k = rnd(r, 2, 3);
      final n = rnd(r, k == 2 ? 5 : 6, 9);
      final rest = n - k;
      final v = factorial(rest - 1) * perm(rest, k);
      final who = k == 2 ? 'A, B 두 사람' : 'A, B, C 세 사람';
      return numQ('A를 포함한 $n명이 원탁에 둘러앉을 때, $who 중 어느 두 사람도 이웃하지 않게 앉는 방법의 수는?', v,
          '먼저 나머지 $rest명이 원탁에 앉는 ${rest - 1}! = ${factorial(rest - 1)}가지예요. 그 사이사이 $rest자리 중 $k자리에 $k명이 앉는 ${pT(rest, k)} = ${perm(rest, k)}가지를 곱해 ${cyo('$v')}');
    case 4:
      final m = rnd(r, 2, 5);
      final v = factorial(m - 1) * powInt(2, m);
      return numQ('부부 $m쌍이 원탁에 둘러앉을 때, 부부끼리 서로 이웃하여 앉는 방법의 수는?', v,
          '부부마다 한 묶음으로 보면 $m개의 원순열 ($m − 1)! = ${factorial(m - 1)}가지이고, 묶음마다 자리를 바꾸는 2가지씩 ${pwT(2, m)} = ${powInt(2, m)}가지를 곱해 ${cyo('$v')}');
    default:
      final n = pick(r, const [4, 6, 8, 10]);
      final v = factorial(n - 2);
      return numQ('$g $n명이 원탁에 같은 간격으로 둘러앉을 때, 특정한 두 명이 서로 마주 보고 앉는 방법의 수는?', v,
          '한 명의 자리를 정하면(원순열이라 기준으로 삼아요) 다른 한 명의 자리는 맞은편 하나로 정해져요. 남은 ${n - 2}명을 남은 자리에 앉히는 ${n - 2}! = ${cyo('$v')}');
  }
}

final ElemTree _h3Comb1 = manuscriptTree(
  id: '고3-경우-01',
  title: '원순열',
  codes: _codesPerm,
  summary: '서로 다른 n명이 구별되지 않는 원탁의 n자리에 앉아 회전하여 일치하는 배열을 같게 볼 때, 한 원순열마다 일렬 배열이 n가지씩 대응해요. '
      '원순열의 수는 {n!/n} = (n − 1)!이에요. 번호가 있는 좌석은 n!이고, 다각형 탁자는 실제로 자리가 겹치는 회전 수를 확인해요.',
  stages: [
    stage('고3-경우-01', 'check', _check, '개념 이해', 25, 'H3-CB-01-K', _t1Check),
    stage('고3-경우-01', 'compute', _c, '원탁 · 이웃 · 교대 · 다각형 탁자', 45, 'H3-CB-01-C', _t1Calc),
    stage('고3-경우-01', 'compute2', _c, '색칠 · 각뿔 · 이웃하지 않기 · 마주 보기', 60, 'H3-CB-01-D', _t1Deep),
  ],
);

// ───────────────────────── 2. 중복순열 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('서로 다른 n개에서 중복을 허락하여 r개를 택해 일렬로 나열하는 중복순열의 수는 ₙΠᵣ = nʳ이다.', true, '자리마다 n가지씩 r자리라서 n × n × … × n = nʳ이에요'),
  ('ₙΠᵣ = rⁿ이다.', false, '자리 r개에 n가지씩이라 ₙΠᵣ = nʳ이에요. 밑과 지수를 바꾸면 안 돼요'),
  ('중복순열 ₙΠᵣ에서는 r이 n보다 클 수도 있다.', true, '같은 것을 여러 번 택할 수 있으니 r > n이어도 돼요. 예를 들어 ₂Π₅ = 32예요'),
  ('중복순열 ₙΠᵣ에서는 r이 n보다 클 수 없다.', false, '중복을 허락하므로 r > n이어도 돼요. ₂Π₃ = 2³ = 8이에요'),
  ('₂Π₅ = 32이다.', true, '₂Π₅ = 2⁵ = 32예요'),
  ('₃Π₂ = 6이다.', false, '₃Π₂ = 3² = 9예요. 6은 중복을 허락하지 않는 ₃P₂예요'),
  ('집합 X = {1, 2, 3}에서 집합 Y = {a, b}로의 함수의 개수는 ₂Π₃이다.', true, 'X의 원소 3개가 각각 Y의 원소 2개 중 하나에 대응하니 2³ = ₂Π₃이에요'),
  ('집합 X = {1, 2, 3}에서 집합 Y = {a, b}로의 함수의 개수는 ₃Π₂이다.', false, '고르는 쪽은 X의 원소이고 고를 대상은 Y의 원소예요. 2³ = ₂Π₃ = 8이에요'),
  ('서로 다른 편지 3통을 서로 다른 우체통 4개에 넣는 방법의 수는 4³이다. (단, 한 우체통에 여러 통을 넣을 수 있다.)', true, '편지마다 우체통 4개 중 하나를 고르니 4 × 4 × 4 = 4³이에요'),
  ('서로 다른 편지 3통을 서로 다른 우체통 4개에 넣는 방법의 수는 3⁴이다. (단, 한 우체통에 여러 통을 넣을 수 있다.)', false, '고르는 쪽은 편지 3통, 고를 대상은 우체통 4개라서 4³ = 64예요'),
  ('점과 선을 모두 4개 사용하여 일렬로 나열해 만들 수 있는 모스 부호의 개수는 2⁴이다.', true, '네 자리마다 점과 선 2가지씩이라 ₂Π₄ = 2⁴ = 16이에요'),
  ('0, 1, 2를 중복을 허락하여 만들 수 있는 세 자리 자연수의 개수는 3³이다.', false, '맨 앞자리에 0이 올 수 없어서 2 × 3² = 18이에요'),
  ('0, 1, 2를 중복을 허락하여 만들 수 있는 세 자리 자연수의 개수는 2 × 3²이다.', true, '맨 앞자리는 1, 2의 2가지, 나머지 두 자리는 3가지씩이라 2 × 3² = 18이에요'),
  ('서로 다른 n개에서 r개를 택하는 중복순열의 수는 ₙPᵣ보다 항상 작다.', false, '중복을 허락하면 경우가 늘어나요. nʳ ≥ ₙPᵣ이에요(r ≤ n일 때)'),
];

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      return _fact(r, _t2Facts);
    case 2:
      if (_coin(r)) {
        final k = rnd(r, 2, 6);
        final v = powInt(2, k + 1) - 2;
        final t = _coin(r);
        final shown = t ? v : powInt(2, k);
        final parts = [for (var j = 1; j <= k; j++) pwT(2, j)].join(' + ');
        return h1Ox('두 기호 ·, −를 1개 이상 $k개 이하로 나열하여 만들 수 있는 신호의 개수는 $shown이다.', t,
            '길이가 1, 2, …, $k인 신호를 모두 더해요. $parts = ${cyo('$v')}');
      }
      while (true) {
        final a = rnd(r, 2, 5), b = rnd(r, 2, 5);
        if (a == b || powInt(a, b) == powInt(b, a)) continue;
        final v = powInt(b, a);
        final t = _coin(r);
        final shown = t ? v : powInt(a, b);
        return h1Ox('서로 다른 편지 $a통을 서로 다른 우체통 $b개에 넣는 방법의 수는 $shown이다. (단, 한 우체통에 여러 통을 넣을 수 있다.)', t,
            '편지마다 우체통을 하나씩 골라요. 편지 $a통이 각각 $b가지씩이라 ${piT(b, a)} = ${pwT(b, a)} = ${cyo('$v')}');
      }
    case 1:
      while (true) {
        final n = rnd(r, 2, 5), k = rnd(r, 2, 4);
        final v = powInt(n, k);
        if (n == k || v == powInt(k, n)) continue;
        final t = _coin(r);
        final shown = t ? v : powInt(k, n);
        return h1Ox('${piT(n, k)} = $shown이다.', t, '${piT(n, k)} = ${pwT(n, k)} = ${cyo('$v')}${t ? '' : '. ${cen('$shown')} ${cyo(pwT(k, n))}'}');
      }
    case 3:
      final m = rnd(r, 2, 4), n = rnd(r, 2, 4);
      final v = powInt(n, m);
      return cntChoice(r, '집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수의 개수는?', v, [powInt(m, n), perm(n, m), m * n],
          'X의 원소 $m개가 각각 Y의 원소 $n개 중 하나에 대응해요. ${piT(n, m)} = ${pwT(n, m)} = ${cyo('$v')}');
    default:
      final k = rnd(r, 2, 4), d = rnd(r, 3, 5);
      final v = (d - 1) * powInt(d, k - 1);
      final t = _coin(r);
      final shown = t ? v : powInt(d, k);
      final digits = [for (var x = 0; x < d; x++) x].join(', ');
      return h1Ox('${ceul(digits)} 중복을 허락하여 만들 수 있는 $k자리 자연수의 개수는 $shown이다.', t,
          '맨 앞자리에는 0이 올 수 없어서 ${d - 1}가지, 나머지 ${k - 1}자리는 $d가지씩이라 ${d - 1} × ${pwT(d, k - 1)} = ${cyo('$v')}');
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      while (true) {
        final n = rnd(r, 2, 6), k = rnd(r, 2, 5);
        final v = powInt(n, k);
        if (v > 3000) continue;
        return numQ('${piT(n, k)}의 값은?', v, '${piT(n, k)} = ${pwT(n, k)} = ${cyo('$v')}');
      }
    case 1:
      final a = rnd(r, 2, 5), b = rnd(r, 2, 4);
      final v = powInt(b, a);
      return numQ('서로 다른 편지 $a통을 서로 다른 우체통 $b개에 넣는 방법의 수는? (단, 한 우체통에 여러 통을 넣을 수 있다.)', v,
          '편지마다 우체통 $b개 중 하나를 골라요. 편지 $a통이 각각 $b가지씩이라 ${piT(b, a)} = ${pwT(b, a)} = ${cyo('$v')}');
    case 2:
      final m = rnd(r, 2, 5), n = rnd(r, 2, 4);
      final v = powInt(n, m);
      return numQ('집합 X = ${upTo(m)}에서 집합 Y = {${[for (var j = 0; j < n; j++) 'abcd'[j]].join(', ')}}로의 함수의 개수는?', v,
          'X의 원소 $m개가 각각 Y의 원소 $n개 중 하나에 대응하니 ${piT(n, m)} = ${pwT(n, m)} = ${cyo('$v')}');
    case 3:
      final d = rnd(r, 3, 6), k = rnd(r, 3, 4);
      final digits = [for (var x = 1; x <= d; x++) x].join(', ');
      if (r.nextBool()) {
        final v = powInt(d, k);
        return numQ('$digits 중에서 중복을 허락하여 만들 수 있는 $k자리 자연수의 개수는?', v, '자리마다 $d가지씩이라 ${piT(d, k)} = ${pwT(d, k)} = ${cyo('$v')}');
      }
      final odd = (d + 1) ~/ 2;
      final v = odd * powInt(d, k - 1);
      return numQ('$digits 중에서 중복을 허락하여 만들 수 있는 $k자리 자연수 중 홀수의 개수는?', v,
          '일의 자리에는 홀수 $odd가지, 나머지 ${k - 1}자리는 $d가지씩이라 $odd × ${pwT(d, k - 1)} = ${cyo('$v')}');
    case 4:
      final d = rnd(r, 3, 6), k = rnd(r, 3, 4);
      final digits = [for (var x = 0; x < d; x++) x].join(', ');
      final v = (d - 1) * powInt(d, k - 1);
      return numQ('$digits 중에서 중복을 허락하여 만들 수 있는 $k자리 자연수의 개수는?', v,
          '맨 앞자리에는 0이 올 수 없어서 ${d - 1}가지, 나머지 ${k - 1}자리는 $d가지씩이라 ${d - 1} × ${pwT(d, k - 1)} = ${cyo('$v')}');
    default:
      if (r.nextBool()) {
        final n = rnd(r, 3, 6);
        final v = powInt(2, n + 1) - 2;
        return numQ('점과 선을 1개 이상 $n개 이하로 사용하여 일렬로 나열해 만들 수 있는 모스 부호의 개수는?', v,
            '점과 선을 k개 사용한 부호는 ₂Πₖ = 2ᵏ가지라서 ${[for (var j = 1; j <= n; j++) pwT(2, j)].join(' + ')} = ${cyo('$v')}');
      }
      final (m, colors) = pick(r, const [(2, '흰색과 빨간색'), (3, '흰색, 빨간색, 파란색')]);
      final n = rnd(r, 2, m == 2 ? 5 : 4);
      var v = 0;
      for (var j = 1; j <= n; j++) {
        v += powInt(m, j);
      }
      return numQ('$colors 깃발 $m개를 한 번에 하나씩 들어 신호를 만든다. 깃발을 1번 이상 $n번 이하 들어 만들 수 있는 신호의 개수는?', v,
          '깃발을 k번 들면 ${piT(m, 'k')} = $mᵏ가지라서 ${[for (var j = 1; j <= n; j++) pwT(m, j)].join(' + ')} = ${cyo('$v')}');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final m = rnd(r, 3, 5), n = rnd(r, 3, 4);
      switch (r.nextInt(3)) {
        case 0:
          final v = powInt(n, m - 1);
          return numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 f(1) = 1인 함수의 개수는?', v,
              'f(1)은 1로 정해졌고, 나머지 ${m - 1}개의 원소가 각각 $n가지씩이라 ${pwT(n, m - 1)} = ${cyo('$v')}');
        case 1:
          final v = (n - 1) * powInt(n, m - 1);
          return numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 f(1) ≠ 1인 함수의 개수는?', v,
              'f(1)은 1이 아닌 ${n - 1}가지, 나머지 ${m - 1}개의 원소는 $n가지씩이라 ${n - 1} × ${pwT(n, m - 1)} = ${cyo('$v')}');
        default:
          final v = comb(n, 2) * powInt(n, m - 2);
          return numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 f(1) < f(2)인 함수의 개수는?', v,
              'f(1), f(2)는 서로 다른 두 수를 고르면 작은 수가 f(1)로 정해져 ${cT(n, 2)} = ${comb(n, 2)}가지예요. 나머지 ${m - 2}개는 $n가지씩이라 ${comb(n, 2)} × ${pwT(n, m - 2)} = ${cyo('$v')}');
      }
    case 1:
      final n = rnd(r, 3, 5), m = rnd(r, 2, n);
      final v = powInt(n, m) - perm(n, m);
      return numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 중 일대일함수가 아닌 함수의 개수는?', v,
          '전체 함수 ${pwT(n, m)} = ${powInt(n, m)}개에서 일대일함수 ${pT(n, m)} = ${perm(n, m)}개를 빼면 ${cyo('$v')}');
    case 2:
      final d = rnd(r, 3, 5), k = rnd(r, 3, 4);
      final digits = [for (var x = 1; x <= d; x++) x].join(', ');
      final v = powInt(d, k) - powInt(d - 1, k);
      return numQ('$digits 중에서 중복을 허락하여 만든 $k자리 자연수 중 숫자 1을 적어도 하나 포함하는 것의 개수는?', v,
          '여사건을 세요. 전체 ${pwT(d, k)} = ${powInt(d, k)}개에서 1을 하나도 쓰지 않는 ${pwT(d - 1, k)} = ${powInt(d - 1, k)}개를 빼면 ${cyo('$v')}');
    case 3:
      final n = rnd(r, 2, 6);
      final v = powInt(3, n);
      final u = upTo(n);
      switch (r.nextInt(3)) {
        case 0:
          return numQ('전체집합 U = $u의 두 부분집합 A, B에 대하여 A ⊂ B를 만족시키는 순서쌍 (A, B)의 개수는?', v,
              'U의 원소마다 「A에 속함」, 「B에만 속함」, 「B에 속하지 않음」의 3가지 중 하나를 정하면 돼요. ${piT(3, n)} = ${pwT(3, n)} = ${cyo('$v')}');
        case 1:
          return numQ('전체집합 U = $u의 두 부분집합 A, B에 대하여 A ∩ B = ∅을 만족시키는 순서쌍 (A, B)의 개수는?', v,
              'U의 원소마다 「A에만」, 「B에만」, 「어디에도 속하지 않음」의 3가지 중 하나예요. ${piT(3, n)} = ${pwT(3, n)} = ${cyo('$v')}');
        default:
          return numQ('전체집합 U = $u의 두 부분집합 A, B에 대하여 A ∪ B = U를 만족시키는 순서쌍 (A, B)의 개수는?', v,
              'U의 원소마다 「A에만」, 「B에만」, 「A와 B 모두」의 3가지 중 하나예요. ${piT(3, n)} = ${pwT(3, n)} = ${cyo('$v')}');
      }
    case 4:
      final d = rnd(r, 4, 6), lead = rnd(r, 2, d);
      final digits = [for (var x = 1; x <= d; x++) x].join(', ');
      final v = (d - lead + 1) * powInt(d, 3);
      return numQ('$digits 중에서 중복을 허락하여 만든 네 자리 자연수 중 ${lead}000 이상인 것의 개수는?', v,
          '천의 자리가 $lead 이상인 ${d - lead + 1}가지이고, 나머지 세 자리는 $d가지씩이라 ${d - lead + 1} × ${pwT(d, 3)} = ${cyo('$v')}');
    default:
      if (r.nextBool()) {
        final m = rnd(r, 3, 6);
        final v = powInt(2, m) - 2;
        return numQ('집합 X = ${upTo(m)}에서 집합 Y = {a, b}로의 함수 중 치역이 Y인 함수의 개수는?', v,
            '전체 ${pwT(2, m)} = ${powInt(2, m)}개에서 모두 a로 보내는 것과 모두 b로 보내는 것 2개를 빼면 ${cyo('$v')}');
      }
      final m = rnd(r, 3, 5);
      final v = powInt(3, m) - 3 * powInt(2, m) + 3;
      return numQ('집합 X = ${upTo(m)}에서 집합 Y = {a, b, c}로의 함수 중 치역이 Y인 함수의 개수는?', v,
          '전체 ${pwT(3, m)}개에서 한 원소를 쓰지 않는 함수를 빼요. 빠지는 원소를 정하는 3가지 × ${pwT(2, m)}개를 빼면 두 원소를 쓰지 않는 함수(한 원소로만 보내는 3개)를 두 번 뺀 셈이라 다시 3을 더해요. '
          '${powInt(3, m)} − 3 × ${powInt(2, m)} + 3 = ${cyo('$v')}');
  }
}

final ElemTree _h3Comb2 = manuscriptTree(
  id: '고3-경우-02',
  title: '중복순열',
  codes: _codesPerm,
  summary: '서로 다른 n개에서 중복을 허락하여 r개를 택해 일렬로 나열하는 것을 중복순열이라 하고, 그 수는 ₙΠᵣ = nʳ이에요. '
      '「고르는 쪽」이 지수, 「고를 대상」이 밑이에요. 함수의 개수, 편지와 우체통, 중복을 허락한 자연수, 신호가 모두 중복순열이에요.',
  stages: [
    stage('고3-경우-02', 'check', _check, '개념 이해', 25, 'H3-CB-02-K', _t2Check),
    stage('고3-경우-02', 'compute', _c, 'ₙΠᵣ · 함수의 개수 · 자연수 · 신호', 45, 'H3-CB-02-C', _t2Calc),
    stage('고3-경우-02', 'compute2', _c, '조건 있는 함수 · 여사건 · 부분집합의 순서쌍 · 치역', 60, 'H3-CB-02-D', _t2Deep),
  ],
);

// ───────────────────────── 3. 같은 것이 있는 순열 ─────────────────────────

const List<String> _korLen = ['', '한', '두', '세', '네', '다섯', '여섯', '일곱', '여덟', '아홉', '열'];

/// 문자와 개수 목록 → 나열 글(a, a, b, b, b, c)과 개수 목록.
(String, List<int>) _letters(List<(String, int)> lc) => (lettersT([for (final (c, k) in lc) for (var j = 0; j < k; j++) c]), [for (final (_, k) in lc) k]);

/// 2~4종류의 문자(a, b, c, d)로 된 무작위 묶음(전체 [lo]~[hi]개, 같은 문자가 적어도 한 종류는 2개 이상).
List<(String, int)> _randLetters(Random r, int lo, int hi) {
  while (true) {
    final kinds = rnd(r, 2, 4);
    final cs = [for (var j = 0; j < kinds; j++) rnd(r, 1, 3)];
    final n = cs.fold(0, (a, b) => a + b);
    if (n < lo || n > hi || cs.every((c) => c == 1)) continue;
    return [for (var j = 0; j < kinds; j++) ('abcd'[j], cs[j])];
  }
}

/// 영어 낱말과 문자 개수.
const List<String> _words = ['banana', 'apple', 'letter', 'coffee', 'success', 'tomato', 'potato', 'college', 'cookie', 'yellow', 'little', 'puzzle'];

List<int> _wordCounts(String w) {
  final m = <String, int>{};
  for (final ch in w.split('')) {
    m[ch] = (m[ch] ?? 0) + 1;
  }
  return m.values.toList();
}

String _wordRepeats(String w) {
  final m = <String, int>{};
  for (final ch in w.split('')) {
    m[ch] = (m[ch] ?? 0) + 1;
  }
  return [for (final e in m.entries) if (e.value > 1) '${cga(e.key)} ${e.value}개'].join(', ');
}

/// 도로망 문장: 「가로 w칸, 세로 h칸인 바둑판 모양의 도로망」.
String _road(int w, int h) => '가로 $w칸, 세로 $h칸인 바둑판 모양의 도로망';

/// 「A 지점에서 오른쪽으로 a칸, 위로 b칸 떨어진 지점 P」.
String _at(String name, int a, int b) {
  final moves = [if (a > 0) '오른쪽으로 $a칸', if (b > 0) '위로 $b칸'].join(', ');
  return 'A 지점에서 $moves 떨어진 지점 $name';
}

const List<_Fact> _t3Facts = [
  ('a, a, b, b, b를 일렬로 나열하는 방법의 수는 {5!/2!3!}이다.', true, '5개 중 a가 2개, b가 3개 같으니 {5!/2!3!} = 10이에요'),
  ('a, a, b, b, b를 일렬로 나열하는 방법의 수는 5!이다.', false, '같은 문자끼리 자리를 바꿔도 같은 배열이라 2!3!로 나눠야 해요. {5!/2!3!} = 10이에요'),
  ('n개 중 같은 것이 각각 p개, q개, r개 있을 때, n개를 일렬로 나열하는 방법의 수는 {n!/p!q!r!}이다. (단, p + q + r = n)', true,
      '모두 다르다고 보고 n!가지를 센 뒤, 같은 것끼리 자리를 바꾼 p!q!r!가지를 하나로 묶어요'),
  ('n개 중 같은 것이 각각 p개, q개, r개 있을 때, n개를 일렬로 나열하는 방법의 수는 {n!/p + q + r}이다. (단, p + q + r = n)', false,
      '같은 것끼리 바꾸는 수는 p!q!r!이라 {n!/p!q!r!}이에요. p + q + r = n으로 나누면 (n − 1)!이 되어 틀려요'),
  ('A, B, C, D, E를 일렬로 나열할 때, A가 B보다 앞에 오는 방법의 수는 {5!/2!}이다.', true, 'A, B를 같은 문자 X, X로 보고 나열한 뒤 앞의 X를 A, 뒤의 X를 B로 바꾸면 돼요. {5!/2!} = 60이에요'),
  ('A, B, C, D, E를 일렬로 나열할 때, A, B, C가 이 순서대로 오는 방법의 수는 {5!/2!}이다.', false, 'A, B, C 세 개를 같은 문자로 보니 {5!/3!} = 20이에요'),
  ('가로 3칸, 세로 2칸인 바둑판 모양의 도로망에서 한쪽 끝 교차점에서 대각선 반대쪽 끝 교차점까지 최단 거리로 가는 방법의 수는 {5!/3!2!}이다.', true,
      '오른쪽 →을 3번, 위쪽 ↑을 2번 나열하는 같은 것이 있는 순열이라 {5!/3!2!} = 10이에요'),
  ('가로 3칸, 세로 2칸인 바둑판 모양의 도로망에서 한쪽 끝 교차점에서 대각선 반대쪽 끝 교차점까지 최단 거리로 가는 방법의 수는 3 × 2이다.', false,
      '→ 3개와 ↑ 2개를 나열하는 순서의 수라서 {5!/3!2!} = 10이에요'),
  ('1, 1, 2, 2, 2를 모두 사용하여 만들 수 있는 다섯 자리 자연수의 개수는 ₅C₂와 같다.', true, '{5!/2!3!} = 10 = ₅C₂예요. 1이 놓일 두 자리를 고르는 것과 같아요'),
  ('0, 1, 1, 2를 모두 사용하여 만들 수 있는 네 자리 자연수의 개수는 {4!/2!}이다.', false, '{4!/2!} = 12에서 0이 맨 앞에 오는 {3!/2!} = 3을 빼야 해서 9예요'),
  ('x, x, y, y, z를 일렬로 나열하는 방법의 수는 30이다.', true, '{5!/2!2!} = 30이에요'),
  ('x, x, y, y, z를 일렬로 나열하는 방법의 수는 60이다.', false, 'x끼리, y끼리 같으니 2!2!로 나눠 {5!/2!2!} = 30이에요'),
];

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t3Facts);
    case 1:
      final lc = _randLetters(r, 4, 7);
      final (txt, cs) = _letters(lc);
      final n = cs.fold(0, (a, b) => a + b);
      final v = multi(cs);
      final t = _coin(r);
      final wrongs = [factorial(n), factorial(n) ~/ factorial(cs.reduce(max))]..removeWhere((x) => x == v);
      final shown = t ? v : pick(r, wrongs);
      return h1Ox('${ceul(txt)} 일렬로 나열하는 방법의 수는 $shown이다.', t,
          '같은 문자끼리 바꾸는 수로 나눠 ${multiT(cs)} = ${cyo('$v')}${t ? '' : '. 같은 문자가 두 종류 이상이면 모두 나눠야 해요'}');
    case 3:
      final w = rnd(r, 2, 5), h = rnd(r, 2, 4);
      final v = comb(w + h, w);
      return cntChoice(r, '${_road(w, h)}에서 A 지점에서 B 지점까지 최단 거리로 가는 방법의 수는?', v, [w * h, factorial(w + h), w + h, powInt(2, w + h)],
          '→ $w개와 ↑ $h개를 나열하는 같은 것이 있는 순열이라 {${w + h}!/$w!$h!} = ${cyo('$v')}', figure: roadFigure(w, h));
    default:
      final w = rnd(r, 2, 5), h = rnd(r, 2, 4);
      final v = comb(w + h, w);
      final t = _coin(r);
      final shown = t ? v : (w * h == v ? w + h : w * h);
      return h1Ox('${_road(w, h)}에서 한쪽 끝 교차점에서 대각선 반대쪽 끝 교차점까지 최단 거리로 가는 방법의 수는 $shown이다.', t,
          '→ $w개와 ↑ $h개를 나열하니 {${w + h}!/$w!$h!} = ${cyo('$v')}');
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      if (r.nextBool()) {
        final w = pick(r, _words);
        final cs = _wordCounts(w);
        final v = multi(cs);
        return numQ('$w에 있는 ${w.length}개의 문자를 모두 일렬로 나열하는 방법의 수는?', v,
            '${w.length}개 중 ${_wordRepeats(w)} 있으니 ${multiT(cs)} = ${cyo('$v')}');
      }
      final lc = _randLetters(r, 5, 8);
      final (txt, cs) = _letters(lc);
      final v = multi(cs);
      return numQ('${ceul(txt)} 모두 일렬로 나열하는 방법의 수는?', v, '같은 문자끼리 바꾸는 수로 나눠 ${multiT(cs)} = ${cyo('$v')}');
    case 1:
      while (true) {
        final kinds = rnd(r, 3, 4);
        final cs = [for (var j = 0; j < kinds; j++) rnd(r, 1, 2)];
        final n = cs.fold(0, (a, b) => a + b);
        if (n < 4 || n > 7 || cs.every((c) => c == 1)) continue;
        final ds = [for (var j = 0; j < kinds; j++) for (var k = 0; k < cs[j]; k++) j];
        final all = multi(cs);
        final rest = [...cs]..[0] -= 1;
        final lead0 = multi(rest);
        final v = all - lead0;
        return numQ('숫자 ${cga(ds.join(', '))} 하나씩 적힌 카드 $n장을 모두 일렬로 나열하여 만들 수 있는 ${_korLen[n]} 자리 자연수의 개수는?', v,
            '전체 ${multiT(cs)} = $all가지에서 0이 맨 앞에 오는 ${multiT(rest)} = $lead0가지를 빼면 ${cyo('$v')}');
      }
    case 2:
      final w = rnd(r, 2, 6), h = rnd(r, 2, 5);
      final v = comb(w + h, w);
      return numQ('${_road(w, h)}에서 A 지점에서 B 지점까지 최단 거리로 가는 방법의 수는?', v,
          '오른쪽으로 $w칸, 위로 $h칸 가야 해요. → $w개와 ↑ $h개를 나열하는 같은 것이 있는 순열이라 {${w + h}!/$w!$h!} = ${cyo('$v')}',
          figure: roadFigure(w, h));
    case 3:
      final n = rnd(r, 5, 7), k = rnd(r, 2, min(4, n - 2));
      final names = [for (var j = 0; j < n; j++) 'ABCDEFG'[j]];
      final fixed = names.take(k).join(', ');
      final v = factorial(n) ~/ factorial(k);
      return numQ('${ceul(names.join(', '))} 일렬로 나열할 때, ${cga(fixed)} 이 순서대로 놓이는 방법의 수는? (단, ${cga(fixed)} 서로 이웃하지 않아도 된다.)', v,
          '$fixed를 모두 같은 문자 X로 보고 나열한 뒤, X 자리에 앞에서부터 $fixed를 차례로 넣으면 돼요. {$n!/$k!} = ${cyo('$v')}');
    case 4:
      while (true) {
        final lc = _randLetters(r, 5, 8);
        final (txt, cs) = _letters(lc);
        final j = cs.indexWhere((c) => c >= 2);
        final rest = [...cs]..[j] -= 2;
        final ch = lc[j].$1;
        final v = multi(rest.where((c) => c > 0).toList());
        return numQ('${ceul(txt)} 모두 일렬로 나열할 때, 양 끝에 모두 ${cga(ch)} 오는 방법의 수는?', v,
            '양 끝에 $ch를 하나씩 놓으면 가운데에 남은 ${rest.fold(0, (a, b) => a + b)}개를 나열하면 돼요. ${multiT(rest.where((c) => c > 0).toList())} = ${cyo('$v')}');
      }
    default:
      while (true) {
        final lc = _randLetters(r, 5, 8);
        final (txt, cs) = _letters(lc);
        final j = cs.indexWhere((c) => c >= 2);
        final ch = lc[j].$1;
        final block = [...cs]..[j] = 1;
        final v = multi(block);
        return numQ('${ceul(txt)} 모두 일렬로 나열할 때, $ch끼리 모두 이웃하는 방법의 수는?', v,
            '$ch ${cs[j]}개를 한 덩어리로 보면 ${block.fold(0, (a, b) => a + b)}개를 나열하는 ${multiT(block)} = ${cyo('$v')}. 덩어리 안의 $ch는 모두 같아서 순서를 바꿀 필요가 없어요');
      }
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final w = rnd(r, 3, 6), h = rnd(r, 2, 4);
      final a = rnd(r, 1, w - 1), b = rnd(r, 0, h);
      final p1 = comb(a + b, a), p2 = comb(w - a + h - b, w - a);
      final v = p1 * p2;
      return numQ('${_road(w, h)}에서 A 지점에서 출발하여 ${ceul(_at('P', a, b))} 거쳐 B 지점까지 최단 거리로 가는 방법의 수는?', v,
          'A → P는 → $a개, ↑ $b개라 ${cyo('$p1')}. P → B는 → ${w - a}개, ↑ ${h - b}개라 ${cyo('$p2')}. 곱의 법칙으로 $p1 × $p2 = ${cyo('$v')}',
          figure: roadFigure(w, h, marks: [('P', a, b)]));
    case 1:
      final w = rnd(r, 3, 6), h = rnd(r, 2, 4);
      final a = rnd(r, 1, w - 1), b = rnd(r, 1, h - 1);
      final all = comb(w + h, w), thr = comb(a + b, a) * comb(w - a + h - b, w - a);
      final v = all - thr;
      return numQ('${_road(w, h)}에서 A 지점에서 출발하여 ${ceul(_at('P', a, b))} 지나지 않고 B 지점까지 최단 거리로 가는 방법의 수는?', v,
          '전체 ${cT(w + h, w)} = $all가지에서 P를 지나는 ${comb(a + b, a)} × ${comb(w - a + h - b, w - a)} = $thr가지를 빼면 ${cyo('$v')}',
          figure: roadFigure(w, h, marks: [('P', a, b)]));
    case 2:
      final w = rnd(r, 3, 6), h = rnd(r, 2, 4);
      final horiz = r.nextBool();
      var a = 0, b = 0;
      // P는 A가 아니고, Q는 B가 아닌 교차점(이름표가 A · B와 겹치지 않게).
      do {
        a = rnd(r, 0, horiz ? w - 1 : w);
        b = rnd(r, 0, horiz ? h : h - 1);
      } while ((a == 0 && b == 0) || (horiz ? (a + 1 == w && b == h) : (a == w && b + 1 == h)));
      final (qa, qb) = horiz ? (a + 1, b) : (a, b + 1);
      final all = comb(w + h, w);
      final via = comb(a + b, a) * comb(w - qa + h - qb, w - qa);
      final v = roadCount(w, h, blocked: [((a, b), (qa, qb))]);
      return numQ('${_road(w, h)}에서 ${cwa(_at('P', a, b))} 그 ${horiz ? '오른쪽' : '위쪽'}에 이웃한 지점 Q를 잇는 도로가 공사 중이라 지날 수 없다. '
          'A 지점에서 B 지점까지 최단 거리로 가는 방법의 수는?', v,
          '전체 ${cT(w + h, w)} = $all가지에서 P → Q 도로를 지나는 경로(A → P가 ${comb(a + b, a)}가지, Q → B가 ${comb(w - qa + h - qb, w - qa)}가지라 $via가지)를 빼면 ${cyo('$v')}',
          figure: roadFigure(w, h, marks: [('P', a, b), ('Q', qa, qb)], blocked: [((a, b), (qa, qb))]));
    case 3:
      while (true) {
        final w = rnd(r, 4, 6), h = rnd(r, 3, 4);
        final a = rnd(r, 1, w - 2), b = rnd(r, 1, h - 1);
        final c = rnd(r, a + 1, w - 1), d = rnd(r, b, h - 1);
        if (c == a && d == b) continue;
        final thrP = comb(a + b, a) * comb(w - a + h - b, w - a);
        final thrPQ = comb(a + b, a) * comb(c - a + d - b, c - a) * comb(w - c + h - d, w - c);
        final v = thrP - thrPQ;
        return numQ('${_road(w, h)}에서 ${cwa(_at('P', a, b))} ${_at('Q', c, d)}에 대하여, A 지점에서 출발하여 P는 지나고 Q는 지나지 않고 B 지점까지 최단 거리로 가는 방법의 수는?', v,
            'P를 지나는 경로 ${comb(a + b, a)} × ${comb(w - a + h - b, w - a)} = $thrP가지 중 Q까지 지나는 ${comb(a + b, a)} × ${comb(c - a + d - b, c - a)} × ${comb(w - c + h - d, w - c)} = $thrPQ가지를 빼면 ${cyo('$v')}',
            figure: roadFigure(w, h, marks: [('P', a, b), ('Q', c, d)]));
      }
    case 4:
      final n = rnd(r, 4, 10);
      final terms = <String>[];
      var v = 0;
      for (var k = 0; 2 * k <= n; k++) {
        final c = comb(n - k, k);
        v += c;
        terms.add('$c');
      }
      return numQ('한 번에 1계단 또는 2계단씩 올라 $n계단을 오르는 방법의 수는?', v,
          '2계단씩 오르는 횟수를 k라 하면 1계단은 ($n − 2k)번이에요. 이 ($n − k)번을 나열하는 같은 것이 있는 순열 {($n − k)!/k!($n − 2k)!}가지를 k = 0부터 ${n ~/ 2}까지 더하면 ${terms.join(' + ')} = ${cyo('$v')}');
    default:
      while (true) {
        final lc = _randLetters(r, 5, 8);
        final (txt, cs) = _letters(lc);
        final j = cs.indexWhere((c) => c >= 2);
        final ch = lc[j].$1, k = cs[j];
        final others = [...cs]..removeAt(j);
        final o = others.fold(0, (a, b) => a + b);
        if (o + 1 < k) continue;
        final arr = multi(others);
        final gaps = comb(o + 1, k);
        final v = arr * gaps;
        return numQ('${ceul(txt)} 모두 일렬로 나열할 때, $ch끼리는 서로 이웃하지 않는 방법의 수는?', v,
            '먼저 $ch가 아닌 $o개를 나열하는 ${multiT(others)} = $arr가지예요. 그 양 끝과 사이의 ${o + 1}자리 중 $k자리를 골라 $ch를 넣는 ${cT(o + 1, k)} = $gaps가지를 곱하면 ${cyo('$v')}');
      }
  }
}

final ElemTree _h3Comb3 = manuscriptTree(
  id: '고3-경우-03',
  title: '같은 것이 있는 순열',
  codes: _codesPerm,
  summary: 'n개 중 같은 것이 각각 p개, q개, r개 있으면 일렬로 나열하는 방법의 수는 {n!/p!q!r!}이에요(p + q + r = n). '
      '순서가 정해진 것은 같은 문자로 바꾸고, 바둑판 모양의 도로망의 최단 경로는 → 와 ↑ 를 나열하는 같은 것이 있는 순열로 세요.',
  stages: [
    stage('고3-경우-03', 'check', _check, '개념 이해', 25, 'H3-CB-03-K', _t3Check),
    stage('고3-경우-03', 'compute', _c, '문자 · 숫자 카드 · 최단 경로 · 순서가 정해진 배열', 45, 'H3-CB-03-C', _t3Calc),
    stage('고3-경우-03', 'compute2', _c, '지나는 점 · 막힌 도로 · 계단 · 이웃하지 않는 배열', 60, 'H3-CB-03-D', _t3Deep),
  ],
);

// ───────────────────────── 4. 중복조합 ─────────────────────────

const List<String> _vars = ['x', 'y', 'z', 'w'];

/// x + y + z = m 꼴의 방정식 글(문자 [k]개).
String _eqSum(int k, Object m) => '${_vars.take(k).join(' + ')} = $m';

const List<_Fact> _t4Facts = [
  ('ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ이다.', true, '서로 다른 n종류에서 r개를 중복을 허락해 택하는 것은 ○ r개와 칸막이 (n − 1)개를 나열하는 것과 같아서 ₙ₊ᵣ₋₁Cᵣ이에요'),
  ('ₙHᵣ = ₙ₊ᵣCᵣ이다.', false, '칸막이는 n − 1개라서 ○ r개와 합하면 n + r − 1개예요. ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ이에요'),
  ('₃H₂ = 6이다.', true, '₃H₂ = ₄C₂ = 6이에요'),
  ('₂H₃ = 6이다.', false, '₂H₃ = ₄C₃ = 4예요'),
  ('중복조합 ₙHᵣ에서는 r이 n보다 클 수도 있다.', true, '같은 종류를 여러 번 택할 수 있으니 r > n이어도 돼요. ₂H₅ = ₆C₅ = 6이에요'),
  ('중복조합 ₙHᵣ에서는 r이 n보다 클 수 없다.', false, '중복을 허락하므로 r > n이어도 돼요. ₂H₅ = 6이에요'),
  ('방정식 x + y + z = 5의 음이 아닌 정수해의 개수는 ₃H₅이다.', true, 'x, y, z 세 종류에서 중복을 허락하여 5개를 택하는 것과 같아요. ₃H₅ = ₇C₅ = 21이에요'),
  ('방정식 x + y + z = 5의 음이 아닌 정수해의 개수는 ₅H₃이다.', false, '종류는 x, y, z의 3개, 택하는 개수가 5라서 ₃H₅ = 21이에요. ₅H₃ = 35예요'),
  ('방정식 x + y + z = 6의 양의 정수해의 개수는 ₃H₃이다.', true, 'x = x′ + 1처럼 1씩 먼저 나눠 주면 x′ + y′ + z′ = 3의 음이 아닌 정수해라서 ₃H₃ = 10이에요'),
  ('방정식 x + y + z = 6의 양의 정수해의 개수는 ₃H₆이다.', false, '각각 1 이상이라 먼저 1씩 빼면 합이 3이 돼요. ₃H₃ = 10이에요'),
  ('(a + b + c)⁴의 전개식에서 서로 다른 항의 개수는 ₃H₄이다.', true, '각 항은 a, b, c의 지수의 합이 4인 꼴이라 그 지수를 정하는 음이 아닌 정수해의 개수 ₃H₄ = 15예요'),
  ('같은 공 5개를 서로 다른 상자 3개에 넣는 방법의 수는 ₃Π₅이다. (단, 빈 상자가 있어도 된다.)', false, '공이 같으니 상자마다 몇 개인지만 정하면 돼요. 중복조합 ₃H₅ = 21이에요'),
];

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t4Facts);
    case 1:
      while (true) {
        final n = rnd(r, 2, 5), k = rnd(r, 2, 5);
        final t = _coin(r);
        final shown = t ? cT(n + k - 1, k) : cT(n + k, k);
        if (r.nextBool()) {
          final v = hcomb(n, k);
          final sv = t ? v : comb(n + k, k);
          return h1Ox('${hT(n, k)} = $sv이다.', t, '${hT(n, k)} = ${cT(n + k - 1, k)} = ${cyo('$v')}');
        }
        return h1Ox('${hT(n, k)} = $shown이다.', t, '${hT(n, k)} = ₙ₊ᵣ₋₁Cᵣ에 n = $n, r = ${ceul('$k')} 넣으면 ${cyo(cT(n + k - 1, k))}');
      }
    case 3:
      final k = rnd(r, 3, 4), m = rnd(r, 4, 8);
      final v = hcomb(k, m);
      return cntChoice(r, '방정식 ${_eqSum(k, m)}의 음이 아닌 정수해의 개수는?', v, [hcomb(m, k), comb(m + k, m), hcomb(k, m - k), powInt(k, m)],
          '${_vars.take(k).join(', ')}의 $k종류에서 중복을 허락하여 $m개를 택하는 것과 같아요. ${hT(k, m)} = ${cT(k + m - 1, m)} = ${cyo('$v')}');
    default:
      final k = rnd(r, 3, 4), m = rnd(r, 5, 9);
      final v = hcomb(k, m - k);
      final t = _coin(r);
      final shown = t ? v : hcomb(k, m);
      return h1Ox('방정식 ${_eqSum(k, m)}의 양의 정수해의 개수는 $shown이다.', t,
          '각 문자에 1씩 먼저 주면 합이 ${m - k}인 음이 아닌 정수해가 돼요. ${hT(k, m - k)} = ${cT(m - 1, m - k)} = ${cyo('$v')}');
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final n = rnd(r, 2, 6), k = rnd(r, 2, 6);
      final v = hcomb(n, k);
      return numQ('${hT(n, k)}의 값은?', v, '${hT(n, k)} = ${cT(n + k - 1, k)} = ${cyo('$v')}');
    case 1:
      final n = rnd(r, 3, 6), k = rnd(r, 3, 7);
      final v = hcomb(n, k);
      final (thing, unit, verb) = pick(r, const [('음식', '접시', '담는'), ('맛의 아이스크림', '개', '고르는'), ('음료', '잔', '주문하는'), ('색의 꽃', '송이', '사는')]);
      return numQ('$n가지 $thing 중에서 중복을 허락하여 ${ceul('$k$unit')} $verb 방법의 수는? (단, 같은 종류끼리는 서로 구별하지 않는다.)',
          v, '서로 다른 $n종류에서 중복을 허락하여 $k개를 택하는 중복조합이에요. ${hT(n, k)} = ${cT(n + k - 1, k)} = ${cyo('$v')}');
    case 2:
      final k = rnd(r, 2, 4), m = rnd(r, 3, 10);
      final v = hcomb(k, m);
      return numQ('방정식 ${_eqSum(k, m)}의 음이 아닌 정수해의 개수는?', v,
          '$k개의 문자에 1을 $m개 나눠 주는 것과 같아요. ${hT(k, m)} = ${cT(k + m - 1, m)} = ${cyo('$v')}');
    case 3:
      final k = rnd(r, 2, 4), m = rnd(r, k + 1, k + 8);
      final v = hcomb(k, m - k);
      return numQ('방정식 ${_eqSum(k, m)}의 양의 정수해의 개수는?', v,
          '각 문자에 1씩 먼저 주면 남은 ${ceul('${m - k}')} $k개의 문자에 나눠요. ${hT(k, m - k)} = ${cT(m - 1, m - k)} = ${cyo('$v')}');
    case 4:
      final k = rnd(r, 3, 4), n = rnd(r, 2, 7);
      final base = k == 3 ? '(a + b + c)' : '(a + b + c + d)';
      final v = hcomb(k, n);
      return numQ('$base${sup(n)}의 전개식에서 서로 다른 항의 개수는?', v,
          '각 항은 문자 $k개의 지수의 합이 $n인 꼴이라 지수를 정하는 방법의 수와 같아요. ${hT(k, n)} = ${cT(k + n - 1, n)} = ${cyo('$v')}');
    default:
      final n = rnd(r, 2, 4), k = rnd(r, n + 1, 9);
      if (r.nextBool()) {
        final v = hcomb(n, k);
        return numQ('같은 공 $k개를 서로 다른 상자 $n개에 남김없이 넣는 방법의 수는? (단, 빈 상자가 있어도 된다.)', v,
            '공이 같으니 상자마다 넣을 공의 개수만 정하면 돼요. 상자 $n종류에서 중복을 허락하여 $k번 고르는 ${hT(n, k)} = ${cT(n + k - 1, k)} = ${cyo('$v')}');
      }
      final v = hcomb(n, k - n);
      return numQ('같은 공 $k개를 서로 다른 상자 $n개에 남김없이 넣을 때, 각 상자에 공이 적어도 1개씩 들어가는 방법의 수는?', v,
          '상자마다 1개씩 먼저 넣고 남은 ${k - n}개를 나눠요. ${hT(n, k - n)} = ${cT(k - 1, k - n)} = ${cyo('$v')}');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final a = rnd(r, 1, 3), b = rnd(r, 1, 3), m = rnd(r, a + b + 2, a + b + 8);
      final v = hcomb(3, m - a - b);
      return numQ('방정식 x + y + z = ${ceul('$m')} 만족시키는 정수 x, y, z의 순서쌍 (x, y, z) 중 x ≥ $a, y ≥ $b, z ≥ 0인 것의 개수는?', v,
          'x = x′ + $a, ${cro('y = y′ + $b')} 놓으면 x′ + y′ + z = ${m - a - b}의 음이 아닌 정수해를 세면 돼요. ${hT(3, m - a - b)} = ${cT(m - a - b + 2, m - a - b)} = ${cyo('$v')}');
    case 1:
      final k = rnd(r, 2, 3), m = rnd(r, 2, 7);
      final v = hcomb(k + 1, m);
      return numQ('부등식 ${_vars.take(k).join(' + ')} ≤ ${ceul('$m')} 만족시키는 음이 아닌 정수 ${_vars.take(k).join(', ')}의 순서쌍 (${_vars.take(k).join(', ')})의 개수는?', v,
          '남는 양을 새 문자 u (u ≥ 0)로 두면 ${_vars.take(k).join(' + ')} + u = $m의 음이 아닌 정수해의 개수와 같아요. ${hT(k + 1, m)} = ${cT(k + m, m)} = ${cyo('$v')}');
    case 2:
      final m = rnd(r, 2, 4), n = rnd(r, 3, 6);
      final v = hcomb(n, m);
      final chain = [for (var j = 1; j <= m; j++) 'f($j)'].join(' ≤ ');
      return numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 ${ceul(chain)} 만족시키는 함수의 개수는?', v,
          'Y의 원소 $n개 중에서 중복을 허락하여 $m개를 고르면 작은 것부터 f(1), f(2), …에 차례로 대응시키는 방법이 하나로 정해져요. ${hT(n, m)} = ${cT(n + m - 1, m)} = ${cyo('$v')}');
    case 3:
      final m = rnd(r, 2, 4), n = rnd(r, m + 1, 7);
      final v = comb(n, m);
      final chain = [for (var j = 1; j <= m; j++) 'f($j)'].join(' < ');
      return numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 ${ceul(chain)} 만족시키는 함수의 개수는?', v,
          '서로 다른 $m개를 고르면 크기 순서로 대응이 하나로 정해져요. 중복이 없으니 조합 ${cT(n, m)} = ${cyo('$v')}');
    case 4:
      final m = 2 * rnd(r, 2, 7) + 1;
      final half = (m - 3) ~/ 2;
      final v = hcomb(3, half);
      return numQ('방정식 x + y + z = ${ceul('$m')} 만족시키는 홀수인 자연수 x, y, z의 순서쌍 (x, y, z)의 개수는?', v,
          'x = 2a + 1, y = 2b + 1, z = 2c + 1 (a, b, c ≥ 0)로 놓으면 2(a + b + c) + 3 = $m, a + b + c = ${cyo('$half')}. ${hT(3, half)} = ${cT(half + 2, half)} = ${cyo('$v')}');
    default:
      if (r.nextBool()) {
        final n = rnd(r, 2, 4), each = 2, k = rnd(r, n * each, n * each + 5);
        final v = hcomb(n, k - n * each);
        return numQ('같은 사탕 $k개를 $n명의 학생에게 남김없이 나누어 줄 때, 각 학생이 적어도 $each개씩 받는 방법의 수는?', v,
            '먼저 한 명에게 $each개씩 모두 ${n * each}개를 주고 남은 ${k - n * each}개를 나눠요. ${hT(n, k - n * each)} = ${cT(n + k - n * each - 1, k - n * each)} = ${cyo('$v')}');
      }
      final n = rnd(r, 2, 3), a = rnd(r, 2, 4), b = rnd(r, 1, 3);
      final va = hcomb(n, a), vb = hcomb(n, b);
      final v = va * vb;
      return numQ('같은 사탕 $a개와 같은 초콜릿 $b개를 $n명의 학생에게 남김없이 나누어 주는 방법의 수는? (단, 하나도 받지 못하는 학생이 있어도 된다.)', v,
          '사탕을 나누는 ${hT(n, a)} = $va가지, 초콜릿을 나누는 ${hT(n, b)} = $vb가지라서 곱의 법칙으로 $va × $vb = ${cyo('$v')}');
  }
}

final ElemTree _h3Comb4 = manuscriptTree(
  id: '고3-경우-04',
  title: '중복조합',
  codes: _codesH,
  summary: '서로 다른 n종류에서 중복을 허락하여 r개를 택하는 것을 중복조합이라 하고, 그 수는 ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ이에요. '
      '○ r개와 칸막이 (n − 1)개를 나열하는 것과 같아요. 방정식의 정수해, 같은 공 나누기, 다항식의 항의 개수, f(1) ≤ f(2) ≤ …인 함수가 모두 중복조합이에요.',
  stages: [
    stage('고3-경우-04', 'check', _check, '개념 이해', 25, 'H3-CB-04-K', _t4Check),
    stage('고3-경우-04', 'compute', _c, 'ₙHᵣ · 정수해 · 같은 공 나누기 · 항의 개수', 45, 'H3-CB-04-C', _t4Calc),
    stage('고3-경우-04', 'compute2', _c, '조건 있는 정수해 · 부등식 · 함수의 개수 · 두 종류 나누기', 60, 'H3-CB-04-D', _t4Deep),
  ],
);

// ───────────────────────── 5. 이항정리와 파스칼의 삼각형 ─────────────────────────

/// x의 거듭제곱 글: 0 → '', 1 → x, k → xᵏ.
String _xp(int k) => k == 0 ? '' : (k == 1 ? 'x' : 'x${sup(k)}');

/// 「x³의 계수」 · 「x의 계수」 · 「상수항」.
String _termName(int k) => k == 0 ? '상수항' : '${_xp(k)}의 계수';

/// 일차식 (x + a) · (x − 2) 글.
String _xPlus(int a) => '(x ${a < 0 ? '−' : '+'} ${a.abs()})';

/// 일차식 (px + q) 글(p ≥ 2).
String _pxq(int p, int q) => '(${p == 1 ? '' : '$p'}x ${q < 0 ? '−' : '+'} ${q.abs()})';

/// 일반항의 b 부분: 2ʳ · (−2)ʳ.
String _rT(int a) => a < 0 ? '(${numText(a)})ʳ' : (a == 1 ? '' : '$aʳ');

/// 거듭제곱(음수 밑은 괄호).
String _powT(int b, int e) => b < 0 ? '(${numText(b)})${sup(e)}' : (e == 1 ? '$b' : '$b${sup(e)}');

const List<_Fact> _t5Facts = [
  ('(a + b)ⁿ의 전개식의 일반항은 ₙCᵣaⁿ⁻ʳbʳ이다.', true, 'n개의 (a + b)에서 b를 r번, a를 n − r번 고르는 방법이 ₙCᵣ가지예요'),
  ('(a + b)ⁿ의 전개식의 일반항은 ₙCᵣaʳbʳ이다.', false, 'a와 b의 지수의 합은 늘 n이에요. 일반항은 ₙCᵣaⁿ⁻ʳbʳ이에요'),
  ('(a + b)ⁿ의 전개식에서 항의 개수는 n + 1이다.', true, 'b의 지수 r이 0, 1, 2, …, n의 n + 1가지예요'),
  ('(a + b)ⁿ의 전개식에서 항의 개수는 n이다.', false, 'r = 0부터 r = n까지라서 n + 1개예요'),
  ('ₙC₀ + ₙC₁ + ₙC₂ + … + ₙCₙ = 2ⁿ이다.', true, '(1 + x)ⁿ의 전개식에 x = 1을 넣으면 2ⁿ이에요. 부분집합의 개수와도 같아요'),
  ('ₙC₀ + ₙC₁ + ₙC₂ + … + ₙCₙ = n²이다.', false, '(1 + 1)ⁿ = 2ⁿ이에요. n = 3이면 1 + 3 + 3 + 1 = 8이고 3² = 9가 아니에요'),
  ('ₙ₋₁Cᵣ₋₁ + ₙ₋₁Cᵣ = ₙCᵣ이다.', true, '파스칼의 삼각형에서 이웃한 두 수의 합이 바로 아래의 수가 되는 성질이에요'),
  ('ₙCᵣ₋₁ + ₙCᵣ = ₙCᵣ₊₁이다.', false, '이웃한 두 수를 더하면 아래 줄로 내려가 ₙ₊₁Cᵣ이 돼요'),
  ('ₙCᵣ = ₙCₙ₋ᵣ이다.', true, 'r개를 고르는 것은 남길 n − r개를 고르는 것과 같아요. 파스칼의 삼각형이 좌우 대칭인 이유예요'),
  ('₇C₂ = ₇C₄이다.', false, '₇C₂ = ₇C₅ = 21이고 ₇C₄ = 35예요'),
  ('₁₀C₁ + ₁₀C₃ + ₁₀C₅ + ₁₀C₇ + ₁₀C₉ = 2⁹이다.', true, '홀수 번째 이항계수의 합과 짝수 번째 이항계수의 합은 같아서 각각 2¹⁰의 절반인 2⁹이에요'),
  ('₁₀C₁ + ₁₀C₃ + ₁₀C₅ + ₁₀C₇ + ₁₀C₉ = 2¹⁰이다.', false, '전체 합 2¹⁰을 홀짝으로 반씩 나눠 가지니 2⁹이에요'),
  ('파스칼의 삼각형에서 각 줄의 수는 좌우 대칭이다.', true, 'ₙCᵣ = ₙCₙ₋ᵣ이라서 좌우 대칭이에요'),
  ('파스칼의 삼각형에서 각 줄의 수의 합은 항상 홀수이다.', false, '(a + b)ⁿ의 계수 줄의 합은 2ⁿ이라 n ≥ 1이면 짝수예요'),
];

ElemProblem _t5Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t5Facts);
    case 1:
      while (true) {
        final n = rnd(r, 4, 7), k = rnd(r, 1, n - 1), a = pick(r, const [2, 3, -1, -2]);
        final v = comb(n, k) * powInt(a, n - k);
        final t = _coin(r);
        final w = [comb(n, k), comb(n, k) * powInt(a, k)]..removeWhere((x) => x == v);
        if (w.isEmpty) continue;
        final shown = t ? v : pick(r, w);
        return h1Ox('${_xPlus(a)}${sup(n)}의 전개식에서 ${cen(_termName(k))} ${numText(shown)}이다.', t,
            '일반항 ${cT(n, 'r')}x${sup(n)}⁻ʳ${_rT(a)}에서 x의 지수가 $k이면 r = ${cyo('${n - k}')}. ${cT(n, n - k)} × ${_powT(a, n - k)} = ${cyo(numText(v))}');
      }
    case 3:
      final n = rnd(r, 4, 7), k = rnd(r, 1, n - 1), a = rnd(r, 2, 3);
      final v = comb(n, k) * powInt(a, n - k);
      return cntChoice(r, '${_xPlus(a)}${sup(n)}의 전개식에서 ${cen(_termName(k))}?', v, [comb(n, k), comb(n, k) * powInt(a, k), powInt(a, n - k)],
          '일반항 ${cT(n, 'r')}x${sup(n)}⁻ʳ${_rT(a)}에서 $n − r = ${cira('$k')} r = ${cyo('${n - k}')}. ${cT(n, n - k)} × ${_powT(a, n - k)} = ${cyo('$v')}');
    default:
      while (true) {
        final n = rnd(r, 4, 9), k = rnd(r, 1, n - 2);
        final t = _coin(r);
        if (n + 1 == 2 * k + 1) continue;
        final rhs = t ? cT(n + 1, k + 1) : cT(n + 1, k);
        return h1Ox('${cT(n, k)} + ${cT(n, k + 1)} = $rhs이다.', t,
            '이웃한 두 이항계수의 합은 아래 줄의 수예요. ${cT(n, k)} + ${cT(n, k + 1)} = ${cT(n + 1, k + 1)} = ${cyo('${comb(n + 1, k + 1)}')}');
      }
  }
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final n = rnd(r, 4, 7), k = rnd(r, 0, n - 1), a = pick(r, const [1, 2, 3, -1, -2, -3]);
      final v = comb(n, k) * powInt(a, n - k);
      return coefQ(r, '${_xPlus(a)}${sup(n)}의 전개식에서 ${cen(_termName(k))}?', v, [comb(n, k), -v, comb(n, k) * powInt(a.abs(), n - k)],
          '일반항은 ${cT(n, 'r')}x${sup(n)}⁻ʳ${_rT(a)}이에요. x의 지수가 $k이면 r = ${cira('${n - k}')} ${cT(n, n - k)} × ${_powT(a, n - k)} = ${cyo(numText(v))}');
    case 1:
      final n = rnd(r, 3, 6), k = rnd(r, 1, n), p = rnd(r, 2, 3), q = pick(r, const [1, 2, -1, -2]);
      final v = comb(n, k) * powInt(p, k) * powInt(q, n - k);
      return coefQ(r, '${_pxq(p, q)}${sup(n)}의 전개식에서 ${cen(_termName(k))}?', v, [comb(n, k) * powInt(p, k), -v, comb(n, k)],
          '일반항 ${cT(n, 'r')}(${p}x)ʳ${q < 0 ? '(${numText(q)})' : '$q'}${sup(n)}⁻ʳ에서 r = ${cira('$k')} ${cT(n, k)} × ${_powT(p, k)} × ${_powT(q, n - k)} = ${cyo(numText(v))}');
    case 2:
      if (r.nextBool()) {
        final n = pick(r, const [4, 6, 8]), a = rnd(r, 1, 3);
        final rr = n ~/ 2;
        final v = comb(n, rr) * powInt(a, rr);
        return numQ('(x + {$a/x})${sup(n)}의 전개식에서 상수항은?', v,
            '일반항 ${cT(n, 'r')}x${sup(n)}⁻ʳ({$a/x})ʳ = ${cT(n, 'r')}${a == 1 ? '' : '$aʳ'}x${sup(n)}⁻²ʳ에서 $n − 2r = 0, r = ${cyo('$rr')}. ${cT(n, rr)} × ${_powT(a, rr)} = ${cyo('$v')}');
      }
      final n = pick(r, const [3, 6]), a = rnd(r, 1, 3);
      final rr = 2 * n ~/ 3;
      final v = comb(n, rr) * powInt(a, rr);
      return numQ('(x² + {$a/x})${sup(n)}의 전개식에서 상수항은?', v,
          '일반항 ${cT(n, 'r')}(x²)${sup(n)}⁻ʳ({$a/x})ʳ에서 x의 지수는 2($n − r) − r = ${2 * n} − 3r이에요. ${2 * n} − 3r = 0, r = ${cyo('$rr')}. ${cT(n, rr)} × ${_powT(a, rr)} = ${cyo('$v')}');
    case 3:
      final n = rnd(r, 5, 10);
      switch (r.nextInt(3)) {
        case 0:
          final v = powInt(2, n);
          return numQ('${cT(n, 0)} + ${cT(n, 1)} + ${cT(n, 2)} + … + ${cT(n, n)}의 값은?', v, '(1 + 1)${sup(n)}의 전개식이라 ${pwT(2, n)} = ${cyo('$v')}');
        case 1:
          final v = powInt(2, n) - 1;
          return numQ('${cT(n, 1)} + ${cT(n, 2)} + ${cT(n, 3)} + … + ${cT(n, n)}의 값은?', v, '전체 합 ${pwT(2, n)}에서 ${cT(n, 0)} = 1을 빼면 ${cyo('$v')}');
        default:
          final odd = r.nextBool();
          final ks = [for (var k = odd ? 1 : 0; k <= n; k += 2) k];
          final v = powInt(2, n - 1);
          return numQ('${[for (final k in ks) cT(n, k)].join(' + ')}의 값은?', v,
              '(1 + x)${sup(n)}에 x = 1, x = −1을 넣은 두 식을 ${odd ? '빼면 r이 홀수인' : '더하면 r이 짝수인'} ₙCᵣ만 두 배로 남아요. 그래서 전체 합 ${pwT(2, n)}의 절반인 ${pwT(2, n - 1)} = ${cyo('$v')}');
      }
    case 4:
      final n = rnd(r, 5, 10), k = rnd(r, 2, 3);
      final v = comb(n + 1, k + 1);
      return numQ('${cT(k, k)} + ${cT(k + 1, k)} + ${cT(k + 2, k)} + … + ${cT(n, k)}의 값은?', v,
          '${cT(k, k)} = ${cro(cT(k + 1, k + 1))} 바꾸고 파스칼의 삼각형의 성질 ₙCᵣ₋₁ + ₙCᵣ = ₙ₊₁Cᵣ을 차례로 쓰면 ${cT(k + 1, k + 1)} + ${cT(k + 1, k)} = ${cT(k + 2, k + 1)}, … 끝에 ${cT(n + 1, k + 1)} = ${cyo('$v')}');
    default:
      final n = rnd(r, 3, 7);
      final (p, q) = pick(r, const [(2, -1), (1, 2), (3, -1), (1, -3), (2, 1), (1, -2)]);
      final v = powInt(p + q, n);
      return coefQ(r, '${_pxq(p, q)}${sup(n)}의 전개식에서 모든 항의 계수의 합은?', v, [powInt(p, n), powInt(p - q, n), powInt(2, n)],
          '모든 항의 계수의 합은 x = 1을 넣은 값이에요. (${p == 1 ? '' : '$p × '}1 ${q < 0 ? '−' : '+'} ${q.abs()})${sup(n)} = ${_powT(p + q, n)} = ${cyo(numText(v))}');
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final n = rnd(r, 4, 7), k = rnd(r, 2, 3), a = rnd(r, 1, 3);
      // (1 + x)(1 + x)ⁿ · (2 + 2x)(1 + x)ⁿ처럼 한 식으로 묶이는 경우는 뺀다.
      final b = pick(r, [for (final c in const [1, 2, 3, -1, -2]) if (c != a) c]);
      final v = a * comb(n, k) + b * comb(n, k - 1);
      final bx = b == 1 ? 'x' : (b == -1 ? 'x' : '${b.abs()}x');
      return coefQ(r, '($a ${b < 0 ? '−' : '+'} $bx)(1 + x)${sup(n)}의 전개식에서 ${_xp(k)}의 계수는?', v, [a * comb(n, k), b * comb(n, k - 1), comb(n, k)],
          '$a × (${_xp(k)}의 계수) ${b < 0 ? '−' : '+'} ${b.abs() == 1 ? '' : '${b.abs()} × '}(${_xp(k - 1)}의 계수)를 구해요. $a × ${cT(n, k)} ${b < 0 ? '−' : '+'} ${b.abs() == 1 ? '' : '${b.abs()} × '}${cT(n, k - 1)} = ${cyo(numText(v))}');
    case 1:
      if (r.nextBool()) {
        final a = rnd(r, 1, 5);
        final c = 20 * powInt(a, 3);
        return numQ('(x + {a/x})⁶의 전개식에서 상수항이 $c일 때, 자연수 a의 값은?', a,
            '일반항 ₆Cᵣx⁶⁻ʳ({a/x})ʳ에서 6 − 2r = 0, r = 3이라 상수항은 ₆C₃a³ = 20a³이에요. 20a³ = $c에서 a³ = ${powInt(a, 3)}, a = ${cyo('$a')}');
      }
      final n = rnd(r, 4, 8), a = rnd(r, 2, 5);
      final c = comb(n, 2) * a * a;
      return numQ('(1 + ax)${sup(n)}의 전개식에서 x²의 계수가 $c일 때, 자연수 a의 값은?', a,
          'x²의 계수는 ${cT(n, 2)}a² = ${comb(n, 2)}a²이에요. ${comb(n, 2)}a² = $c에서 a² = ${a * a}, a = ${cyo('$a')}');
    case 2:
      if (r.nextBool()) {
        final m = rnd(r, 3, 5), big = rnd(r, 10, 30);
        final v = (1 + m * big) % (m * m);
        return numQ('${ceul('${m + 1}${sup(big)}')} ${cro('${m * m}')} 나눈 나머지는?', v,
            '${m + 1}${sup(big)} = ${ceul('($m + 1)${sup(big)}')} 이항정리로 펼치면 $m² 이상의 거듭제곱이 든 항은 모두 ${m * m}의 배수예요. 남는 것은 1 + ${cT(big, 1)} × $m = ${cira('${1 + m * big}')} 나머지는 ${cyo('$v')}');
      }
      final big = rnd(r, 11, 39);
      final v = (1 + 10 * big) % 100;
      return numQ('11${sup(big)}을 100으로 나눈 나머지는?', v,
          '11${sup(big)} = (10 + 1)${sup(big)}을 펼치면 10² 이상이 든 항은 100의 배수예요. 1 + ${cT(big, 1)} × 10 = ${cira('${1 + 10 * big}')} 나머지는 ${cyo('$v')}');
    case 3:
      final n = rnd(r, 4, 9);
      if (r.nextBool()) {
        final v = powInt(2, n - 1);
        return numQ('집합 ${upTo(n)}의 부분집합 중 원소의 개수가 홀수인 것의 개수는?', v,
            '${cen([for (var k = 1; k <= n; k += 2) cT(n, k)].join(' + '))} 이항계수의 합 ${pwT(2, n)}의 절반이라 ${pwT(2, n - 1)} = ${cyo('$v')}');
      }
      final v = powInt(2, n) - n - 1;
      return numQ('집합 ${upTo(n)}의 부분집합 중 원소가 2개 이상인 것의 개수는?', v,
          '전체 ${cT(n, 0)} + ${cT(n, 1)} + … + ${cT(n, n)} = ${pwT(2, n)}에서 ${cT(n, 0)} = 1과 ${cT(n, 1)} = ${ceul('$n')} 빼면 ${cyo('$v')}');
    case 4:
      final tt = pick(r, const [100, 200, 500, 1000, 2000, 5000]);
      var n = 1;
      while (powInt(2, n) - 1 <= tt) {
        n++;
      }
      return numQ('ₙC₁ + ₙC₂ + ₙC₃ + … + ₙCₙ > ${ceul('$tt')} 만족시키는 자연수 n의 최솟값은?', n,
          '좌변은 2ⁿ − 1이에요. 2ⁿ − 1 > $tt에서 ${pwT(2, n - 1)} − 1 = ${powInt(2, n - 1) - 1}, ${pwT(2, n)} − 1 = ${powInt(2, n) - 1}이라 n의 최솟값은 ${cyo('$n')}');
    default:
      final n = rnd(r, 4, 9);
      final v = comb(n + 1, 3);
      return numQ('(1 + x)² + (1 + x)³ + (1 + x)⁴ + … + (1 + x)${sup(n)}의 전개식에서 x²의 계수는?', v,
          '각 식의 x²의 계수 ₂C₂ + ₃C₂ + … + ${ceul(cT(n, 2))} 더하면 돼요. 파스칼의 삼각형의 성질을 차례로 쓰면 ${cT(n + 1, 3)} = ${cyo('$v')}');
  }
}

final ElemTree _h3Comb5 = manuscriptTree(
  id: '고3-경우-05',
  title: '이항정리와 파스칼의 삼각형',
  codes: _codesBin,
  summary: '(a + b)ⁿ의 전개식의 일반항은 ₙCᵣaⁿ⁻ʳbʳ이고, 이항계수 ₙCᵣ은 n개의 괄호에서 b를 r번 고르는 방법의 수예요. '
      'x = 1, −1을 넣으면 ₙC₀ + ₙC₁ + … + ₙCₙ = 2ⁿ, 홀수 번째와 짝수 번째 이항계수의 합은 각각 2ⁿ⁻¹이에요. 파스칼의 삼각형은 ₙ₋₁Cᵣ₋₁ + ₙ₋₁Cᵣ = ₙCᵣ로 만들어요.',
  stages: [
    stage('고3-경우-05', 'check', _check, '개념 이해', 25, 'H3-CB-05-K', _t5Check),
    stage('고3-경우-05', 'compute', _c, '계수 · 상수항 · 이항계수의 합 · 파스칼의 삼각형', 45, 'H3-CB-05-C', _t5Calc),
    stage('고3-경우-05', 'compute2', _c, '곱의 전개식 · 거꾸로 구하기 · 나머지 · 부분집합 · 부등식', 60, 'H3-CB-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3CombApplied = appliedTree(
  id: '고3-경우-응용',
  title: '경우의 수 응용',
  codes: _codesAll,
  summary: '원순열 · 중복순열 · 같은 것이 있는 순열 · 중복조합 · 이항정리를 거꾸로 쓰거나 두 단계로 이어 써요. '
      '먼저 「순서가 있는가」와 「중복을 허락하는가」 두 가지를 묻고, 그다음 「원형인가」, 「같은 것이 있는가」를 확인하면 어떤 식을 쓸지 정해져요.',
  remember: '원순열 (n − 1)! · ₙΠᵣ = nʳ · {n!/p!q!r!} · ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ · 일반항 ₙCᵣaⁿ⁻ʳbʳ · ₙC₀ + ₙC₁ + … + ₙCₙ = 2ⁿ · ₙ₋₁Cᵣ₋₁ + ₙ₋₁Cᵣ = ₙCᵣ',
  core: '순서가 있고 중복이 없으면 ₙPᵣ, 순서가 있고 중복을 허락하면 ₙΠᵣ, 순서가 없고 중복이 없으면 ₙCᵣ, 순서가 없고 중복을 허락하면 ₙHᵣ이에요. '
      '원형으로 놓으면 회전하여 같은 것을 하나로 보고, 같은 것이 있으면 같은 것끼리의 순서의 수로 나눠요',
  typePrefix: 'H3-CBX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 2, 6), k = rnd(r, 2, 5);
        final v = powInt(n, k);
        if (r.nextBool() || v > 3000) {
          return numQ('□Π${sb(k)} = ${cira('$v')}고 할 때, □ 안에 알맞은 자연수는?', n,
              '□Π${sb(k)} = □${sup(k)} = ${cira('$v')} □ = ${cyo('$n')}');
        }
        return numQ('${sb(n)}Π□ = ${cira('$v')}고 할 때, □ 안에 알맞은 자연수는?', k, '${sb(n)}Π□는 ${ceul('$n')} □번 곱한 수예요. $v = ${cira(pwT(n, k))} □ = ${cyo('$k')}');
      case 1:
        final n = rnd(r, 2, 6), k = rnd(r, 2, 6);
        return numQ('${hT(n, k)} = □C${sb(k)}일 때, □ 안에 알맞은 자연수는?', n + k - 1, 'ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ에서 □ = $n + $k − 1 = ${cyo('${n + k - 1}')}');
      default:
        while (true) {
          final lc = _randLetters(r, 6, 9);
          final cs = [for (final (_, k) in lc) k];
          final j = cs.indexWhere((c) => c >= 2);
          final n = cs.fold(0, (a, b) => a + b);
          final v = multi(cs);
          final den = [for (var q = 0; q < cs.length; q++) if (cs[q] > 1) q == j ? '□!' : '${cs[q]}!'].join();
          return numQ('{$n!/$den} = ${cira('$v')}고 할 때, □ 안에 알맞은 2 이상의 자연수는?', cs[j],
              '${multiT(cs)} = ${cira('$v')} □! = ${factorial(cs[j])}, □ = ${cyo('${cs[j]}')}');
        }
    }
  },
  reverse: (r, i) {
    switch (i % 4) {
      case 0:
        final n = rnd(r, 4, 9);
        final v = factorial(n - 1);
        return numQ('서로 다른 n명이 원탁에 둘러앉는 방법의 수가 ${cira('$v')}고 할 때, n의 값은?', n,
            '(n − 1)! = $v = ${n - 1}!이라 n − 1 = ${n - 1}, n = ${cyo('$n')}');
      case 1:
        final n = rnd(r, 3, 12);
        final v = hcomb(3, n);
        return numQ('방정식 x + y + z = n의 음이 아닌 정수해의 개수가 ${cira('$v')}고 할 때, 자연수 n의 값은?', n,
            '${hT(3, 'n')} = ₙ₊₂C₂ = {(n + 2)(n + 1)/2} = $v에서 (n + 2)(n + 1) = ${2 * v} = ${n + 2} × ${n + 1}, n = ${cyo('$n')}');
      case 2:
        final n = rnd(r, 3, 12);
        final v = comb(n, 2);
        return numQ('(1 + x)ⁿ의 전개식에서 x²의 계수가 ${cira('$v')}고 할 때, 자연수 n의 값은?', n,
            'x²의 계수는 ₙC₂ = {n(n − 1)/2} = $v에서 n(n − 1) = ${2 * v} = $n × ${n - 1}, n = ${cyo('$n')}');
      default:
        final n = rnd(r, 2, 12);
        final v = hcomb(n, 2);
        return numQ('ₙH₂ = ${cira('$v')}고 할 때, 자연수 n의 값은?', n,
            'ₙH₂ = ₙ₊₁C₂ = {(n + 1)n/2} = $v에서 (n + 1)n = ${2 * v} = ${n + 1} × $n, n = ${cyo('$n')}');
    }
  },
  mix: (r, i) {
    if (i % 2 == 1) {
      final n = rnd(r, 5, 9), k = rnd(r, 3, min(5, n - 1));
      final v = comb(n, k) * factorial(k - 1);
      return numQ('학생 $n명 중에서 $k명을 뽑아 원탁에 둘러앉히는 방법의 수는?', v,
          '$k명을 뽑는 ${cT(n, k)} = ${comb(n, k)}가지, 뽑은 $k명의 원순열 (${k - 1})! = ${factorial(k - 1)}가지라서 ${comb(n, k)} × ${factorial(k - 1)} = ${cyo('$v')}');
    }
    final a = rnd(r, 2, 4), b = rnd(r, 2, 3), c = rnd(r, 2, 3), d = rnd(r, 2, 3), e = rnd(r, 4, 6), f = rnd(r, 2, 3);
    final va = hcomb(a, b), vb = powInt(c, d), vc = comb(e, f);
    final v = va + vb + vc;
    return numQ('${hT(a, b)} + ${piT(c, d)} + ${cT(e, f)}의 값은?', v,
        '${hT(a, b)} = ${cT(a + b - 1, b)} = $va, ${piT(c, d)} = ${pwT(c, d)} = $vb, ${cT(e, f)} = ${cira('$vc')} 모두 더하면 ${cyo('$v')}');
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 3, 6), b = rnd(r, 2, a);
        final v = factorial(a - 1) * perm(a, b);
        return numQ('남학생 $a명과 여학생 $b명이 원탁에 둘러앉을 때, 여학생끼리는 서로 이웃하지 않게 앉는 방법의 수는?', v,
            '먼저 남학생 $a명이 원탁에 앉는 (${a - 1})! = ${factorial(a - 1)}가지예요. 남학생 사이의 $a자리 중 $b자리에 여학생이 앉는 ${pT(a, b)} = ${perm(a, b)}가지를 곱하면 ${cyo('$v')}');
      case 1:
        final n = rnd(r, 3, 7), k = rnd(r, 1, n);
        final v = k * (n - k + 1);
        return numQ('집합 X = {1, 2, 3}에서 집합 Y = ${upTo(n)}로의 함수 f 중 f(1) ≤ f(2) ≤ f(3), f(2) = ${ceul('$k')} 만족시키는 함수의 개수는?', v,
            'f(1)은 1부터 $k까지 $k가지, f(3)은 $k부터 $n까지 ${n - k + 1}가지라서 $k × ${n - k + 1} = ${cyo('$v')}');
      default:
        final n = rnd(r, 4, 10);
        final v = comb(n, 2) + comb(n, 3);
        return numQ('(1 + x)${sup(n)}의 전개식에서 x²의 계수와 x³의 계수의 합은?', v,
            '${cT(n, 2)} + ${cT(n, 3)} = ${comb(n, 2)} + ${comb(n, 3)} = ${cyo('$v')}. 파스칼의 삼각형의 성질로 ${cwa(cT(n + 1, 3))} 같아요');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 4, 8);
        final v = factorial(n - 1);
        return cntChoice(r, '서로 다른 $n개를 원형으로 배열하는 방법의 수는?', v, [factorial(n), factorial(n - 2), factorial(n) ~/ 2], '(${n - 1})! = ${cyo('$v')}');
      case 1:
        final n = rnd(r, 2, 5), k = rnd(r, 2, 5);
        final v = hcomb(n, k);
        return cntChoice(r, '${hT(n, k)}의 값은?', v, [comb(n + k, k), comb(n, min(k, n)), powInt(n, k)], '${hT(n, k)} = ${cT(n + k - 1, k)} = ${cyo('$v')}');
      default:
        final n = rnd(r, 2, 5), k = rnd(r, 2, 4);
        final v = powInt(n, k);
        return cntChoice(r, '${piT(n, k)}의 값은?', v, [powInt(k, n), perm(n, min(k, n)), n * k], '${piT(n, k)} = ${pwT(n, k)} = ${cyo('$v')}');
    }
  },
);

/// 고3 「확률과 통계」 1단원 「경우의 수」.
final ElemUnit unitH3Comb = ElemUnit(
  id: 'h3-comb',
  grade: 12,
  term: 1,
  title: '경우의 수',
  achievementCodes: _codesAll,
  trees: [_h3Comb1, _h3Comb2, _h3Comb3, _h3Comb4, _h3Comb5],
  applied: _h3CombApplied,
);
