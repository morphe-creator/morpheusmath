/// 고2 1학기 「대수」 2단원 「삼각함수」 (고2 과정 grade 11, 2022 개정 대수 둘째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-trig.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h2_trig_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위) → 대단원 평가.
///
/// 소단원
/// - 고2-삼각-01 일반각과 호도법 (시초선 · 동경, 일반각 360° × n + α°, 사분면의 각, 라디안, 부채꼴의 호의 길이 l = rθ · 넓이 S = {1/2}r²θ = {1/2}rl)
/// - 고2-삼각-02 삼각함수의 뜻과 성질 (단위원과 (r cos θ, r sin θ), 사분면별 부호, tan θ = {sin θ/cos θ}, sin²θ + cos²θ = 1, sin θ ± cos θ)
/// - 고2-삼각-06 사인함수 ① 기본형 y = sin x (정의역 · 치역 · 주기 2π · 원점 대칭, 특수각의 값, 0 ≤ x < 2π의 최대 · 최소)
/// - 고2-삼각-07 사인함수 ② 상수 하나씩 (진폭 a → 주기 b({2π/|b|}) → 좌우 c(b로 묶어 읽기) → 상하 d → 일반형 · 그래프에서 상수 읽기)
/// - 고2-삼각-08 코사인함수 y = cos x (y축 대칭, x = 0에서 최댓값, sin을 −{π/2}만큼 평행이동, cos²x + p sin x 치환)
/// - 고2-삼각-09 탄젠트함수 y = tan x (주기 π · {π/|b|}, 점근선 x = nπ + {π/2}, 치역 실수 전체)
/// - 고2-삼각-10 삼각함수의 각의 변환 (−θ · π ± θ · 2π − θ · {π/2} ± θ · {3π/2} ± θ, 큰 각의 값)
/// - 고2-삼각-04 삼각방정식과 삼각부등식 (그래프로 풀기, sin²x = 1 − cos²x 치환, 실근의 개수, 대칭성을 이용한 근의 합)
/// - 고2-삼각-05 사인법칙과 코사인법칙 (외접원의 반지름 R, 사인법칙, 코사인법칙, 넓이 {1/2}ab sin C, 도형 · 실생활 활용)
///
/// 단계 key 규칙은 고2 지수함수와 로그함수 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high2_trig_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 대수 성취기준: [12대수02-01] 일반각과 호도법, [12대수02-02] 삼각함수의 뜻, [12대수02-03] 삼각함수의 그래프,
/// [12대수02-04] 삼각함수를 활용한 방정식 · 부등식, [12대수02-05] 사인법칙과 코사인법칙.
const List<String> _codes1 = ['12대수02-01'];
const List<String> _codes2 = ['12대수02-02'];
const List<String> _codes3 = ['12대수02-03'];
const List<String> _codes4 = ['12대수02-04'];
const List<String> _codes5 = ['12대수02-05'];
const List<String> _codesAll = ['12대수02-01', '12대수02-02', '12대수02-03', '12대수02-04', '12대수02-05'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 「d° = 360° × n + α°이라」(α = 0이면 「+ 0°」를 쓰지 않는다).
String _genAngle(int d, int n, int a) {
  final head = '${degText(d)} = 360° × ${n < 0 ? '(${numText(n)})' : '$n'}';
  return a == 0 ? eira(head) : '$head + ${eira(degText(a))}';
}

/// 참 · 거짓을 반반으로 고른다.
bool _coin(Random r) => r.nextBool();

/// 0이 아닌 π 배수 각(분모 [ds] 중 하나, 0 < k < [maxK]).
Fr _radAngle(Random r, {List<int> ds = const [2, 3, 4, 6], int maxK = 2}) {
  while (true) {
    final d = pick(r, ds);
    final n = rnd(r, 1, maxK * d - 1);
    final k = Fr(n, d);
    if (k.d == d) return k;
  }
}

// ───────────────────────── 01 일반각과 호도법 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('일반각에서 시계 반대 방향으로 회전한 각은 양의 각, 시계 방향으로 회전한 각은 음의 각이다.', true, '회전 방향으로 부호를 정해요. 시계 반대 방향이 양(+), 시계 방향이 음(−)이에요.'),
  ('동경이 일치하는 두 각의 크기는 항상 같다.', false, '30°와 390°처럼 동경은 같아도 각의 크기는 360°의 정수배만큼 다를 수 있어요.'),
  ('동경 OP가 나타내는 일반각은 360° × n + α° (n은 정수) 꼴이다.', true, '동경이 같으면 한 바퀴(360°)씩 더 돌거나 덜 돈 차이만 있어요. 그래서 360° × n + α° 꼴이에요.'),
  ('1라디안은 반지름의 길이와 호의 길이가 같은 부채꼴의 중심각의 크기이다.', true, '호도법의 뜻이에요. 반지름 r과 같은 길이의 호를 잡을 때의 중심각이 1라디안이에요.'),
  ('180° = π 라디안이다.', true, '반원의 호의 길이는 πr이라 중심각은 {πr/r} = π 라디안이에요.'),
  ('1라디안은 1°보다 작다.', false, '1라디안 = {180°/π}이고 π는 4보다 작아서 1라디안은 45°보다 커요. 1°보다 훨씬 커요.'),
  ('호도법에서는 보통 단위 「라디안」을 생략하고 수처럼 쓴다.', true, '{π/3}처럼 단위 없이 쓰면 라디안이에요. 그래서 삼각함수를 실수의 함수로 다룰 수 있어요.'),
  ('반지름의 길이가 r, 중심각의 크기가 θ인 부채꼴의 호의 길이는 rθ이다.', true, '호의 길이는 중심각에 정비례해요. 중심각 2π일 때 2πr이니까 θ일 때 rθ예요.'),
  ('반지름의 길이가 r, 중심각의 크기가 θ인 부채꼴의 넓이는 r²θ이다.', false, '넓이는 원의 넓이 πr²에 {θ/2π}를 곱한 {1/2}r²θ예요.'),
  ('반지름의 길이가 r, 호의 길이가 l인 부채꼴의 넓이는 {1/2}rl이다.', true, 'S = {1/2}r²θ에 l = rθ를 넣으면 {1/2}r × rθ = {1/2}rl이에요.'),
  ('제1사분면의 각은 모두 0°와 90° 사이의 각이다.', false, '390°도 동경이 제1사분면에 있어 제1사분면의 각이에요. 사분면은 각의 크기가 아니라 동경의 위치로 정해요.'),
  ('동경이 좌표축 위에 있는 각은 어느 사분면의 각도 아니다.', true, '90°, 180°처럼 동경이 축 위에 놓이면 어느 사분면에도 속하지 않아요.'),
  ('{π/2} 라디안은 90°이다.', true, 'π = 180°이니까 {π/2} = 90°예요.'),
  ('각 θ와 각 −θ의 동경은 y축에 대하여 대칭이다.', false, 'θ와 −θ는 시초선(x축의 양의 방향)을 기준으로 위아래로 돌아가요. 그래서 x축에 대하여 대칭이에요.'),
  ('각 θ와 각 π + θ의 동경은 원점에 대하여 대칭이다.', true, 'π만큼 더 돌면 반 바퀴 돌아 정반대 방향을 가리켜요. 그래서 원점에 대하여 대칭이에요.'),
  ('각 θ와 각 π − θ의 동경은 y축에 대하여 대칭이다.', true, 'π − θ의 동경은 θ의 동경을 y축에 대하여 접은 위치예요.'),
];

/// 「{kπ} = d°이다.」 (참 · 거짓 반반).
ElemProblem _convOx(Random r) {
  final k = r.nextBool() ? _radAngle(r) : -_radAngle(r, maxK: 1);
  final d = toDeg(k);
  final truth = _coin(r);
  final shown = truth ? d : pick(r, [d + 30, d - 30, d * 2, d + 90, -d].where((v) => v != d).toList());
  return h1Ox('${piText(k)} = ${degText(shown)}이다.', truth, 'π = 180°라서 ${piText(k)} = ${k.text} × 180° = ${eyo(degText(d))}');
}

/// 「d°는 제q사분면의 각이다.」
ElemProblem _quadOx(Random r) {
  while (true) {
    final d = nz(r, -800, 800);
    final q = quadrantOf(d);
    if (q == 0 || d % 5 != 0) continue;
    final truth = _coin(r);
    final shown = truth ? q : pick(r, [1, 2, 3, 4].where((v) => v != q).toList());
    final a = deg360(d), n = (d - a) ~/ 360;
    return h1Ox('${degText(d)}는 ${quadName(shown)}의 각이다.', truth,
        '${_genAngle(d, n, a)} 동경은 ${degText(a)}의 동경과 같아요. 그래서 ${quadName(q)}의 각이에요.');
  }
}

/// 「a°와 b°의 동경은 일치한다.」
ElemProblem _sameSideOx(Random r) {
  final a = rnd(r, 1, 35) * 10;
  final truth = _coin(r);
  final n = nz(r, -2, 2);
  final b = truth ? a + 360 * n : a + 360 * n + pick<int>(r, const [90, 180, -90, 60, -60]);
  final diff = b - a;
  return h1Ox('${degText(a)}와 ${degText(b)}의 동경은 일치한다.', truth,
      '두 각의 차가 ${degText(diff.abs())}예요. ${truth ? '360°의 정수배라서 동경이 일치해요.' : '360°의 정수배가 아니라서 동경이 일치하지 않아요.'}');
}

/// 「d°를 호도법으로 나타낸 것은?」 5지선다.
ElemProblem _toRadChoice(Random r) {
  final d = pick(r, const [15, 30, 45, 60, 75, 90, 105, 120, 135, 150, 210, 225, 240, 270, 300, 315, 330, -30, -45, -60, -120, -135, -150]);
  final k = toRad(d);
  return piChoice(r, '${degText(d)}를 호도법으로 나타낸 것은?', k, [-k, Fr(d, 90), Fr(d, 360), k + Fr(1, 6)],
      '1° = {π/180}이라서 ${degText(d)} = ${numText(d)} × {π/180} = ${eyo(piText(k))}');
}

/// 「kπ를 육십분법으로」 5지선다.
ElemProblem _toDegChoice(Random r) {
  final k = _radAngle(r, ds: const [3, 4, 6, 12], maxK: 2);
  final d = toDeg(k);
  return h1Choice(r, '${piText(k)}를 육십분법으로 나타낸 것은?', degText(d), [for (final w in [d + 30, d - 15, d * 2, d ~/ 2, 360 - d, d + 60]) if (w != d) degText(w)],
      'π = 180°라서 ${piText(k)} = ${k.text} × 180° = ${eyo(degText(d))}');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t1Facts),
      1 => _convOx(r),
      2 => _quadOx(r),
      3 => _sameSideOx(r),
      4 => _toRadChoice(r),
      _ => _toDegChoice(r),
    };

/// 부채꼴: 반지름 r과 중심각 kπ에서 넓이 · 호의 길이가 π의 정수배가 되도록.
ElemProblem _sectorQ(Random r) {
  while (true) {
    final rr = rnd(r, 2, 12);
    final k = _radAngle(r, ds: const [2, 3, 4, 6], maxK: 2);
    final arc = k * fi(rr);
    final area = k * fi(rr * rr) / fi(2);
    if (r.nextBool()) {
      if (!arc.isInt) continue;
      return numQ('반지름의 길이가 $rr이고 중심각의 크기가 ${piText(k)}인 부채꼴의 호의 길이가 aπ일 때, a의 값은?', arc.n,
          'l = rθ = $rr × ${eyo(piText(k))}. 계산하면 ${eira(piText(arc))} a = ${eyo('${arc.n}')}.');
    }
    if (!area.isInt) continue;
    return numQ('반지름의 길이가 $rr이고 중심각의 크기가 ${piText(k)}인 부채꼴의 넓이가 aπ일 때, a의 값은?', area.n,
        'S = {1/2}r²θ = {1/2} × $rr² × ${eyo(piText(k))}. 계산하면 ${eira(piText(area))} a = ${eyo('${area.n}')}.');
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final d = nz(r, -1500, 1500);
      if (d % 5 != 0) return _t1Calc(r, i);
      final a = deg360(d);
      final n = (d - a) ~/ 360;
      return numQ('${degText(d)}를 360° × n + α° (n은 정수, 0 ≤ α < 360) 꼴로 나타낼 때, α의 값은?', a,
          '${_genAngle(d, n, a)} α = ${eyo('$a')}.');
    case 1:
      return _sectorQ(r);
    case 2:
      final k = r.nextBool() ? _radAngle(r, ds: const [3, 4, 5, 6, 9, 10, 12], maxK: 3) : -_radAngle(r, ds: const [3, 4, 6], maxK: 1);
      final d = toDeg(k);
      if (k.n * 180 % k.d != 0) return _t1Calc(r, i);
      return signedQ(r, '${piText(k)}를 육십분법으로 나타내면 a°이다. a의 값은?', d, 'π = 180°라서 ${piText(k)} = ${k.text} × 180° = ${eira(degText(d))} a = ${eyo(numText(d))}.');
    default:
      // 호의 길이와 넓이로 반지름 구하기: S = {1/2}rl.
      final rr = rnd(r, 2, 12), l = rnd(r, 1, 9);
      final s2 = rr * l;
      if (s2.isOdd) {
        return numQ('반지름의 길이가 r이고 호의 길이가 ${l * 2}π인 부채꼴의 넓이가 ${rr * l}π일 때, r의 값은?', rr,
            'S = {1/2}rl에서 ${rr * l}π = {1/2} × r × ${l * 2}π = $lπr이에요. 그래서 r = ${eyo('$rr')}.'.replaceAll(' 1πr', ' πr'));
      }
      return numQ('반지름의 길이가 r이고 호의 길이가 $lπ인 부채꼴의 넓이가 ${Fr(s2, 2).text}π일 때, r의 값은?'.replaceAll(' 1π인', ' π인'), rr,
          'S = {1/2}rl에서 ${Fr(s2, 2).text}π = {1/2} × r × $lπ예요. 그래서 r = ${eyo('$rr')}.'.replaceAll(' 1π예요', ' π예요'));
  }
}

/// 동경 관계: kθ와 θ의 동경이 일치 · 원점 대칭 · x축 대칭 · y축 대칭일 때 0 < θ < π 또는 0 < θ < 2π인 θ의 개수.
ElemProblem _relationCount(Random r) {
  final k = rnd(r, 3, 9);
  final rel = r.nextInt(4);
  final upper = r.nextBool() ? fi(1) : fi(2);
  // 조건: rel 0 (k − 1)θ = 2nπ, 1 (k − 1)θ = (2n + 1)π, 2 (k + 1)θ = 2nπ, 3 (k + 1)θ = (2n + 1)π.
  final m = rel < 2 ? k - 1 : k + 1;
  final sols = <Fr>{};
  for (var n = -40; n <= 40; n++) {
    final t = Fr(rel.isEven ? 2 * n : 2 * n + 1, m);
    if (t > fi(0) && t < upper) sols.add(t);
  }
  const words = ['일치할', '원점에 대하여 대칭일', 'x축에 대하여 대칭일', 'y축에 대하여 대칭일'];
  const rule = ['두 각의 차가 2π의 정수배', '두 각의 차가 π의 홀수배', '두 각의 합이 2π의 정수배', '두 각의 합이 π의 홀수배'];
  final eqText = rel < 2 ? '$kθ − θ = ${k - 1}θ' : '$kθ + θ = ${k + 1}θ';
  final list = (sols.toList()..sort((a, b) => a.compareTo(b))).map(piText).join(', ');
  return numQ('각 θ의 동경과 각 $kθ의 동경이 ${words[rel]} 때, 0 < θ < ${piText(upper)}인 θ의 개수는?', sols.length,
      '${rule[rel]}여야 해요. ${ega(eqText)} ${rel.isEven ? '2nπ' : '(2n + 1)π'} (n은 정수) 꼴이에요. 0 < θ < ${piText(upper)}에서 θ = ${eira(list)} ${sols.length}개예요.');
}

/// θ가 제q사분면의 각일 때 θ/2 · θ/3이 있을 수 있는 사분면.
ElemProblem _halfQuad(Random r) {
  final q = rnd(r, 1, 4);
  final div = r.nextBool() ? 2 : 3;
  final qs = <int>{};
  for (var n = -6; n <= 6; n++) {
    for (var a = 1; a < 90; a += 7) {
      final d = 360 * n + 90 * (q - 1) + a;
      if ((d * 1.0 / div) % 90 == 0) continue;
      final half = (d / div);
      final h = ((half % 360) + 360) % 360;
      qs.add(h ~/ 90 + 1);
    }
  }
  final ans = (qs.toList()..sort()).map(quadName).join(' 또는 ');
  final all = <String>[
    '제1사분면 또는 제3사분면',
    '제2사분면 또는 제4사분면',
    '제1사분면 또는 제2사분면',
    '제3사분면 또는 제4사분면',
    '제1사분면 또는 제4사분면',
    '제2사분면 또는 제3사분면',
    '제1사분면 또는 제2사분면 또는 제4사분면',
    '제1사분면 또는 제3사분면 또는 제4사분면',
    '제2사분면 또는 제3사분면 또는 제4사분면',
    '제1사분면 또는 제2사분면 또는 제3사분면',
  ];
  final range = '360° × n${q == 1 ? '' : ' + ${90 * (q - 1)}°'} < θ < 360° × n + ${90 * q}°';
  return h1Choice(r, 'θ가 ${quadName(q)}의 각일 때, 각 {θ/$div}의 동경이 있을 수 있는 사분면을 모두 고른 것은? (단, 동경이 좌표축 위에 있는 경우는 생각하지 않는다.)',
      '$ans에 있다.', [for (final a in all) if (a != ans) '$a에 있다.'],
      '$range (n은 정수)의 각 변을 ${ero('$div')} 나눠요. n을 ${ero('$div')} 나눈 나머지마다 따로 보면 {θ/$div}의 동경은 $ans에 있어요.');
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final quarter = rnd(r, 2, 15);
      final l = quarter * 4;
      final v = l * l ~/ 16;
      return numQ('둘레의 길이가 $l인 부채꼴의 넓이의 최댓값은?', v,
          '반지름을 r이라 하면 호의 길이는 $l − 2r이에요. S = {1/2}r($l − 2r) = −r² + ${l ~/ 2}r = −(r − $quarter)² + ${eira('$v')} r = $quarter일 때 최댓값 ${eyo('$v')}.');
    case 1:
      return _relationCount(r);
    case 2:
      return _halfQuad(r);
    default:
      // 부채꼴의 넓이와 호의 길이에서 중심각.
      final rr = rnd(r, 2, 10);
      final k = _radAngle(r, ds: const [2, 3, 4, 6], maxK: 2);
      final l = k * fi(rr);
      final s = l * fi(rr) / fi(2);
      final lt = piText(l), st = piText(s);
      return piChoice(r, '호의 길이가 $lt이고 넓이가 $st인 부채꼴의 중심각의 크기는?', k, [k * fi(2), Fr(1, 2) * k, k + Fr(1, 6)],
          'S = {1/2}rl에서 $st = {1/2} × r × ${eira(lt)} r = ${eyo('$rr')}. l = rθ에서 θ = {l/r} = ${eyo(piText(k))}.');
  }
}

final ElemTree _h2Trig1 = manuscriptTree(
  id: '고2-삼각-01',
  title: '일반각과 호도법',
  codes: _codes1,
  summary: '시초선에서 동경이 돌아간 양으로 각을 넓혀요. 동경이 같으면 360° × n + α° (n은 정수) 꼴로 나타내요. '
      '반지름과 같은 길이의 호에 대한 중심각을 1라디안이라 하면 180° = π라디안이에요. θ가 라디안으로 잰 부채꼴의 중심각일 때, 호의 길이는 l = rθ, 넓이는 S = {1/2}r²θ = {1/2}rl이에요.',
  stages: [
    stage('고2-삼각-01', 'check', _check, '개념 이해', 25, 'H2-TR-01-K', _t1Check),
    stage('고2-삼각-01', 'compute', _c, '일반각 · 육십분법과 호도법 · 부채꼴', 45, 'H2-TR-01-C', _t1Calc),
    stage('고2-삼각-01', 'compute2', _c, '넓이의 최댓값 · 동경의 위치 관계 · {θ/n}의 사분면', 60, 'H2-TR-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 삼각함수의 뜻과 성질 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('원점 O를 중심으로 하고 반지름의 길이가 r인 원 위의 점 P(x, y)에 대하여 동경 OP가 나타내는 각을 θ라 하면 sin θ = {y/r}이다.', true, '삼각함수의 뜻이에요. sin θ = {y/r}, cos θ = {x/r}, tan θ = {y/x} (x ≠ 0)예요.'),
  ('삼각함수의 값은 원의 반지름의 길이 r에 따라 달라진다.', false, '같은 동경 위의 점이면 닮음이라 {y/r}, {x/r}, {y/x}의 값이 r과 관계없이 같아요.'),
  ('단위원 위의 점 P에 대하여 동경 OP가 나타내는 각을 θ라 하면 점 P의 좌표는 (cos θ, sin θ)이다.', true, '반지름이 1이라 x = cos θ, y = sin θ예요.'),
  ('모든 각 θ에 대하여 tan θ = {sin θ/cos θ}이다.', false, 'cos θ = 0인 θ = {π/2} + nπ (n은 정수)에서는 tan θ가 정의되지 않아요. cos θ ≠ 0일 때만 성립해요.'),
  ('모든 각 θ에 대하여 sin²θ + cos²θ = 1이다.', true, '단위원 위의 점 (cos θ, sin θ)가 x² + y² = 1을 만족시키니까요.'),
  ('모든 각 θ에 대하여 −1 ≤ sin θ ≤ 1이다.', true, '단위원 위의 점의 y좌표라서 −1 이상 1 이하예요.'),
  ('tan θ의 값은 −1 이상 1 이하이다.', false, 'tan θ는 동경의 기울기라서 모든 실수 값을 가질 수 있어요. 예를 들어 tan {π/3} = √{3}이에요.'),
  ('θ가 제2사분면의 각이면 sin θ > 0이다.', true, '제2사분면에서 y > 0이라 sin θ = {y/r} > 0이에요.'),
  ('θ가 제3사분면의 각이면 tan θ < 0이다.', false, '제3사분면에서 x < 0, y < 0이라 tan θ = {y/x} > 0이에요.'),
  ('θ가 제4사분면의 각이면 cos θ > 0이다.', true, '제4사분면에서 x > 0이라 cos θ = {x/r} > 0이에요.'),
  ('sin θ와 cos θ의 값이 모두 음수이면 θ는 제3사분면의 각이다.', true, 'y < 0, x < 0인 동경은 제3사분면에 있어요.'),
  ('(sin θ + cos θ)² = 1 + 2sin θ cos θ이다.', true, '전개하면 sin²θ + 2sin θ cos θ + cos²θ이고 sin²θ + cos²θ = 1이에요.'),
  ('(sin θ − cos θ)² = 1 + 2sin θ cos θ이다.', false, '(sin θ − cos θ)² = sin²θ − 2sin θ cos θ + cos²θ = 1 − 2sin θ cos θ예요.'),
  ('1 + tan²θ = {1/cos²θ}이다. (단, cos θ ≠ 0)', true, 'sin²θ + cos²θ = 1의 양변을 cos²θ로 나누면 tan²θ + 1 = {1/cos²θ}이에요.'),
  ('sin θ = 0이면 cos θ = 1이다.', false, 'θ = π이면 sin θ = 0이지만 cos θ = −1이에요. sin²θ + cos²θ = 1에서 cos θ = ±1까지만 알 수 있어요.'),
  ('sin {π/6} = cos {π/3}이다.', true, '두 값 모두 {1/2}이에요. 직각삼각형에서 한 예각의 사인은 다른 예각의 코사인과 같아요.'),
];

/// 사분면별 부호: q사분면에서 f의 부호(+1 · −1).
int _signIn(String f, int q) => switch (f) {
      'sin' => q <= 2 ? 1 : -1,
      'cos' => (q == 1 || q == 4) ? 1 : -1,
      _ => (q == 1 || q == 3) ? 1 : -1,
    };

ElemProblem _signOx(Random r) {
  final q = rnd(r, 1, 4);
  final f = pick(r, kTrigNames);
  final s = _signIn(f, q);
  final truth = _coin(r);
  final shown = truth ? s : -s;
  final coord = q == 1 ? 'x > 0, y > 0' : q == 2 ? 'x < 0, y > 0' : q == 3 ? 'x < 0, y < 0' : 'x > 0, y < 0';
  final def = f == 'sin' ? '{y/r}' : (f == 'cos' ? '{x/r}' : '{y/x}');
  return h1Ox('θ가 ${quadName(q)}의 각이면 $f θ ${shown > 0 ? '>' : '<'} 0이다.', truth,
      '${quadName(q)}에서 $coord이라 $f θ = $def ${s > 0 ? '>' : '<'} 0이에요.');
}

ElemProblem _valueOx(Random r) {
  while (true) {
    final k = pick(r, kSpecialRad);
    if (k.isZero) continue;
    final f = pick(r, kTrigNames);
    final v = trigRad(f, k);
    if (v == null) continue;
    final truth = _coin(r);
    final wrongs = <Sv>[-v, if (!v.isRational) Sv(v.c), if (v.isRational && !v.isZero) Sv(v.c, 3), if (v.isZero) Sv.i(1), if (!v.isZero) Sv(v.c * fi(2), v.s)]
        .where((w) => w != v)
        .toList();
    final shown = truth ? v : pick(r, wrongs);
    if (!truth && shown == v) continue;
    return h1Ox('${fnOf(f, piText(k))} = ${shown.text}이다.', truth,
        '${piText(k)} = ${eira(degText(toDeg(k)))} 동경이 ${_where(toDeg(k))}에 있어요. ${fnOf(f, piText(k))} = ${eyo(v.text)}.');
  }
}

/// 동경 위치 설명.
String _where(int d) {
  final q = quadrantOf(d);
  if (q != 0) return quadName(q);
  final a = deg360(d);
  return switch (a) { 0 => 'x축의 양의 부분', 90 => 'y축의 양의 부분', 180 => 'x축의 음의 부분', _ => 'y축의 음의 부분' };
}

/// 부호 조건으로 사분면 묻기.
ElemProblem _quadFromSigns(Random r) {
  final q = rnd(r, 1, 4);
  final pairs = <(String, int)>[
    ('sin θ', _signIn('sin', q)),
    ('cos θ', _signIn('cos', q)),
    ('tan θ', _signIn('tan', q)),
    ('sin θ cos θ', _signIn('sin', q) * _signIn('cos', q)),
    ('sin θ tan θ', _signIn('sin', q) * _signIn('tan', q)),
    ('cos θ tan θ', _signIn('cos', q) * _signIn('tan', q)),
  ];
  while (true) {
    final a = pick(r, pairs), b = pick(r, pairs);
    if (a.$1 == b.$1) continue;
    var cnt = 0;
    for (var qq = 1; qq <= 4; qq++) {
      int sg(String e) => switch (e) {
            'sin θ' => _signIn('sin', qq),
            'cos θ' => _signIn('cos', qq),
            'tan θ' => _signIn('tan', qq),
            'sin θ cos θ' => _signIn('sin', qq) * _signIn('cos', qq),
            'sin θ tan θ' => _signIn('sin', qq) * _signIn('tan', qq),
            _ => _signIn('cos', qq) * _signIn('tan', qq),
          };
      if (sg(a.$1) == a.$2 && sg(b.$1) == b.$2) cnt++;
    }
    if (cnt != 1) continue;
    String cond((String, int) c) => '${c.$1} ${c.$2 > 0 ? '>' : '<'} 0';
    return numQ('${cond(a)}, ${cond(b)}일 때, θ는 제n사분면의 각이다. n의 값은?', q,
        '사분면마다 부호를 따져요. 두 조건을 모두 만족시키는 것은 ${quadName(q)}뿐이라 n = ${eyo('$q')}.');
  }
}

ElemProblem _valueChoice(Random r) {
  while (true) {
    final k = pick(r, kSpecialRad);
    final f = pick(r, kTrigNames);
    final v = trigRad(f, k);
    if (v == null || k.isZero) continue;
    final neg = r.nextInt(4) == 0;
    final arg = neg ? -k : k;
    final val = neg ? (f == 'cos' ? v : -v) : v;
    return svChoice(r, '${fnOf(f, piText(arg))}의 값은?', val,
        '${piText(arg)} = ${eira(degText(toDeg(arg)))} 동경이 ${_where(toDeg(arg))}에 있어요. 단위원 위의 점의 좌표로 읽으면 ${eyo(val.text)}.');
  }
}

ElemProblem _t2Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t2Facts),
      1 => _signOx(r),
      2 => _valueOx(r),
      3 => _fact(r, _t2Facts),
      4 => _quadFromSigns(r),
      _ => _valueChoice(r),
    };

/// 피타고라스 수 (a, b, c).
const List<(int, int, int)> _triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (6, 8, 10), (20, 21, 29)];

/// 동경 위의 점 P(x, y)와 삼각함수 값.
ElemProblem _pointQ(Random r) {
  final (a, b, c) = pick(r, _triples);
  final swap = r.nextBool();
  final x = (swap ? b : a) * (r.nextBool() ? 1 : -1), y = (swap ? a : b) * (r.nextBool() ? 1 : -1);
  final sn = Fr(y, c), cs = Fr(x, c), tn = Fr(y, x);
  final pt = 'P(${numText(x)}, ${numText(y)})';
  final head = '원점 O와 점 $pt에 대하여 동경 OP가 나타내는 각의 크기를 θ라 할 때,';
  String sq(int n) => n < 0 ? '(−${-n})²' : '$n²';
  final why0 = 'OP = √{${sq(x)} + ${sq(y)}}';
  final why = '$why0 = ${eira('$c')} sin θ = ${sn.text}, cos θ = ${cs.text}, tan θ = ${eyo(tn.text)}';
  switch (r.nextInt(4)) {
    case 0:
      final v = sn + cs;
      return frOrSigned(r, '$head sin θ + cos θ의 값은?', v, [sn - cs, cs - sn, -v, tn], '$why. 그래서 sin θ + cos θ = ${eyo(v.text)}.');
    case 1:
      final v = sn - cs;
      return frOrSigned(r, '$head sin θ − cos θ의 값은?', v, [sn + cs, -v, tn, -tn], '$why. 그래서 sin θ − cos θ = ${eyo(v.text)}.');
    case 2:
      return frOrSigned(r, '$head tan θ의 값은?', tn, [fi(1) / tn, -tn, sn, cs], '$why.');
    default:
      final v = sn * cs;
      return frOrSigned(r, '$head sin θ cos θ의 값은?', v, [-v, sn + cs, tn, v * fi(2)], '$why. 그래서 sin θ cos θ = ${eyo(v.text)}.');
  }
}

/// sin θ (또는 cos θ)와 사분면에서 다른 값.
ElemProblem _fromOne(Random r) {
  final (a, b, c) = pick(r, _triples);
  final q = rnd(r, 1, 4);
  final givenSin = r.nextBool();
  final ss = _signIn('sin', q), cs = _signIn('cos', q);
  final sv = Fr((givenSin ? a : b) * ss, c), cv = Fr((givenSin ? b : a) * cs, c);
  final tv = sv / cv;
  final given = givenSin ? 'sin θ = ${sv.text}' : 'cos θ = ${cv.text}';
  final ask = r.nextBool() ? (givenSin ? 'cos θ' : 'sin θ') : 'tan θ';
  final ans = ask == 'tan θ' ? tv : (givenSin ? cv : sv);
  final other = givenSin ? cv : sv;
  final otherName = givenSin ? 'cos θ' : 'sin θ';
  return frOrSigned(r, 'θ가 ${quadName(q)}의 각이고 $given일 때, $ask의 값은?', ans, [-ans, fi(1) / ans, other, -other],
      '${givenSin ? 'cos²θ' : 'sin²θ'} = 1 − (${(givenSin ? sv : cv).text})² = ${eyo((other * other).text)}. ${quadName(q)}에서 $otherName ${(givenSin ? cs : ss) > 0 ? '> 0' : '< 0'}이라 $otherName = ${eyo(other.text)}. '
      'tan θ = {sin θ/cos θ} = ${eyo(tv.text)}.');
}

/// 특수각 값 두세 개의 합(같은 근호끼리만).
ElemProblem _sumValues(Random r) {
  while (true) {
    final n = rnd(r, 2, 3);
    var total = Sv.i(0);
    final parts = <String>[], vals = <String>[];
    var ok = true;
    for (var j = 0; j < n; j++) {
      final k = pick(r, kSpecialRad);
      final f = pick(r, kTrigNames);
      final v = trigRad(f, k);
      if (v == null || k.isZero || v.isZero) {
        ok = false;
        break;
      }
      final t = total.plus(v);
      if (t == null) {
        ok = false;
        break;
      }
      total = t;
      parts.add(fnOf(f, piText(k)));
      vals.add(v.text);
    }
    if (!ok || parts.toSet().length != parts.length) continue;
    final expr = parts.join(' + ');
    final valsText = vals.join(' + ').replaceAll('+ −', '− ');
    if (total.isRational && total.c.isInt && total.c.n >= 0) {
      return numQ('$expr의 값은?', total.c.n, '각각 ${eira(valsText)} 더하면 ${eyo(total.text)}.');
    }
    return svChoice(r, '$expr의 값은?', total, '각각 ${eira(valsText)} 더하면 ${eyo(total.text)}.');
  }
}

/// sin θ + cos θ = k에서 여러 값.
ElemProblem _sumGiven(Random r) {
  final k = pick(r, [Fr(1, 2), Fr(1, 3), Fr(2, 3), Fr(1, 4), Fr(3, 4), Fr(1, 5), Fr(-1, 2), Fr(-1, 3), Fr(-2, 3), Fr(4, 5), Fr(-1, 4)]);
  final p = (k * k - fi(1)) / fi(2);
  final kt = k.text;
  final base = '(sin θ + cos θ)² = 1 + 2sin θ cos θ에서 ${k.n < 0 ? '($kt)' : kt}² = 1 + 2sin θ cos θ, sin θ cos θ = ${eyo(p.text)}';
  switch (r.nextInt(4)) {
    case 0:
      return frOrSigned(r, 'sin θ + cos θ = $kt일 때, sin θ cos θ의 값은?', p, [-p, k * k, p * fi(2), (fi(1) - k * k) / fi(4)], '$base.');
    case 1:
      final v = k * k * k - fi(3) * p * k;
      return frOrSigned(r, 'sin θ + cos θ = $kt일 때, sin³θ + cos³θ의 값은?', v, [-v, k * k * k, v + p, k - p], '$base. sin³θ + cos³θ = (sin θ + cos θ)³ − 3sin θ cos θ(sin θ + cos θ) = ${eyo(v.text)}.');
    case 2:
      final v = k / p;
      return frOrSigned(r, 'sin θ + cos θ = $kt일 때, {1/sin θ} + {1/cos θ}의 값은?', v, [-v, p / k, fi(1) / p, k], '$base. {1/sin θ} + {1/cos θ} = {sin θ + cos θ/sin θ cos θ} = ${eyo(v.text)}.');
    default:
      final v = fi(1) / p;
      return frOrSigned(r, 'sin θ + cos θ = $kt일 때, tan θ + {1/tan θ}의 값은?', v, [-v, p, k / p, v * fi(2)], '$base. tan θ + {1/tan θ} = {sin²θ + cos²θ/sin θ cos θ} = {1/sin θ cos θ} = ${eyo(v.text)}.');
  }
}

ElemProblem _t2Calc(Random r, int i) => switch (i % 4) {
      0 => _pointQ(r),
      1 => _fromOne(r),
      2 => _sumValues(r),
      _ => _sumGiven(r),
    };

/// 식 간단히 하기(항등식).
const List<(String, String, String)> _simplify = [
  ('{cos θ/1 − sin θ} + {cos θ/1 + sin θ}', '{2/cos θ}', '통분하면 {cos θ(1 + sin θ) + cos θ(1 − sin θ)/1 − sin²θ} = {2cos θ/cos²θ} = {2/cos θ}예요.'),
  ('{1/1 − sin θ} + {1/1 + sin θ}', '{2/cos²θ}', '통분하면 {2/1 − sin²θ} = {2/cos²θ}예요.'),
  ('(sin θ + cos θ)² + (sin θ − cos θ)²', '2', '전개하면 2sin θ cos θ와 −2sin θ cos θ가 지워지고 2(sin²θ + cos²θ) = 2예요.'),
  ('(1 + tan²θ)cos²θ', '1', '1 + tan²θ = {1/cos²θ}라서 곱하면 1이에요.'),
  ('(1 − sin²θ)(1 + tan²θ)', '1', '1 − sin²θ = cos²θ, 1 + tan²θ = {1/cos²θ}라서 곱하면 1이에요.'),
  ('sin⁴θ − cos⁴θ', '2sin²θ − 1', '(sin²θ + cos²θ)(sin²θ − cos²θ) = sin²θ − cos²θ = sin²θ − (1 − sin²θ) = 2sin²θ − 1이에요.'),
  ('tan θ + {1/tan θ}', '{1/sin θ cos θ}', '{sin θ/cos θ} + {cos θ/sin θ} = {sin²θ + cos²θ/sin θ cos θ} = {1/sin θ cos θ}이에요.'),
  ('{sin θ/1 − cos θ} + {sin θ/1 + cos θ}', '{2/sin θ}', '통분하면 {2sin θ/1 − cos²θ} = {2sin θ/sin²θ} = {2/sin θ}예요.'),
  ('sin²θ − sin²θ cos²θ', 'sin⁴θ', 'sin²θ(1 − cos²θ) = sin²θ × sin²θ = sin⁴θ예요.'),
  ('{1 − cos²θ/1 − sin²θ}', 'tan²θ', '{sin²θ/cos²θ} = tan²θ예요.'),
  ('cos²θ − sin²θ + 2sin²θ', '1', '−sin²θ + 2sin²θ = sin²θ라서 cos²θ + sin²θ = 1이에요.'),
  ('(1 − cos θ)(1 + cos θ)', 'sin²θ', '1 − cos²θ = sin²θ예요.'),
];

const List<String> _simpPool = ['1', '2', '0', '{2/cos θ}', '{2/cos²θ}', '{2/sin θ}', '{1/sin θ cos θ}', '2sin²θ − 1', 'sin⁴θ', 'tan²θ', 'sin²θ', 'cos²θ', '2cos²θ − 1', '{2/tan θ}', '−1'];

ElemProblem _simplifyQ(Random r) {
  final (e, a, why) = pick(r, _simplify);
  return h1Choice(r, '${eeul(e)} 간단히 한 것은?', a, [for (final w in [..._simpPool]..shuffle(r)) if (w != a) w], why);
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // sin θ + cos θ와 사분면 → sin θ − cos θ.
      final (a, b, c) = pick(r, _triples);
      final q = pick(r, const [2, 4]);
      final swap = r.nextBool();
      final big = swap ? b : a, small = swap ? a : b;
      final sv = Fr((q == 2 ? big : -big), c), cv = Fr((q == 2 ? -small : small), c);
      final s = sv + cv, d = sv - cv;
      final p = sv * cv;
      return frOrSigned(r, 'θ가 ${quadName(q)}의 각이고 sin θ + cos θ = ${s.text}일 때, sin θ − cos θ의 값은?', d, [-d, s, -s, p],
          '(sin θ + cos θ)² = 1 + 2sin θ cos θ에서 sin θ cos θ = ${eyo(p.text)}. (sin θ − cos θ)² = 1 − 2sin θ cos θ = ${eyo((d * d).text)}. '
          '${quadName(q)}에서 sin θ ${q == 2 ? '> 0' : '< 0'}, cos θ ${q == 2 ? '< 0' : '> 0'}이라 sin θ − cos θ ${q == 2 ? '> 0' : '< 0'}, 곧 ${eyo(d.text)}.');
    case 1:
      // 두 근이 sin θ, cos θ인 이차방정식.
      while (true) {
        final a = rnd(r, 2, 6), b = nz(r, -4, 4);
        final s = Fr(b, a);
        if (s * s >= fi(2)) continue;
        final p = (s * s - fi(1)) / fi(2);
        final k = p * fi(a);
        final bt = b > 0 ? ' − ${b == 1 ? '' : '$b'}x' : ' + ${-b == 1 ? '' : '${-b}'}x';
        return frOrSigned(r, 'x에 대한 이차방정식 ${a}x²$bt + k = 0의 두 근이 sin θ, cos θ일 때, 상수 k의 값은?', k, [-k, p, s, k * fi(2)],
            '근과 계수의 관계에서 sin θ + cos θ = ${eira(s.text)} sin θ cos θ = {k/$a}예요. (sin θ + cos θ)² = 1 + 2sin θ cos θ에서 sin θ cos θ = ${eira(p.text)} k = ${eyo(k.text)}.');
      }
    case 2:
      // 0 < θ < π/4, sin θ cos θ = ab/c² → cos θ − sin θ = (b − a)/c.
      final (a, b, c) = pick(r, _triples);
      final lo = min(a, b), hi = max(a, b);
      final p = Fr(lo * hi, c * c);
      final v = Fr(hi - lo, c);
      return frOrSigned(r, '0 < θ < {π/4}이고 sin θ cos θ = ${p.text}일 때, cos θ − sin θ의 값은?', v, [-v, Fr(hi + lo, c), p, v * fi(2)],
          '(cos θ − sin θ)² = 1 − 2sin θ cos θ = ${eyo((v * v).text)}. 0 < θ < {π/4}에서 cos θ > sin θ라 cos θ − sin θ = ${eyo(v.text)}.');
    default:
      return _simplifyQ(r);
  }
}

final ElemTree _h2Trig2 = manuscriptTree(
  id: '고2-삼각-02',
  title: '삼각함수의 뜻과 성질',
  codes: _codes2,
  summary: '동경 위의 점 P(x, y)와 OP = r로 sin θ = {y/r}, cos θ = {x/r}, tan θ = {y/x}를 정해요. 단위원에서는 P(cos θ, sin θ)예요. '
      '부호는 사분면에 따라 정해지고, tan θ = {sin θ/cos θ}와 sin²θ + cos²θ = 1로 한 값에서 나머지 값을 구해요.',
  stages: [
    stage('고2-삼각-02', 'check', _check, '개념 이해', 25, 'H2-TR-02-K', _t2Check),
    stage('고2-삼각-02', 'compute', _c, '동경 위의 점 · 한 값에서 나머지 값 · 특수각 · sin θ + cos θ', 45, 'H2-TR-02-C', _t2Calc),
    stage('고2-삼각-02', 'compute2', _c, '사분면과 부호 · 근과 계수의 관계 · 식 간단히 하기', 60, 'H2-TR-02-D', _t2Deep),
  ],
);

// ───────────────────────── 06~10 삼각함수의 그래프 (상수 하나씩) ─────────────────────────
//
// 2026-12-03 개편: 예전 「삼각함수의 그래프와 각의 변환」 한 트리를 다섯 트리로 나눴다.
// 06 y = sin x 기본형 → 07 sin의 상수 하나씩(진폭 a → 주기 b → 좌우 c → 상하 d → 일반형)
// → 08 y = cos x → 09 y = tan x → 10 각의 변환. 수 보기는 작은 값부터 늘어놓는다.

/// 주기(π의 배수).
Fr _period(String f, int b) => f == 'tan' ? Fr(1, b.abs()) : Fr(2, b.abs());

/// 「{2π/|b|} = …」 풀이 글(b가 음수여도 절댓값으로).
String _perWhy(String f, int b) {
  final p = _period(f, b);
  final base = f == 'tan' ? 'π' : '2π';
  if (b.abs() == 1) return eyo(piText(p));
  final raw = '{$base/${b.abs()}}';
  return raw == piText(p) ? eyo(raw) : '$raw = ${eyo(piText(p))}';
}

/// y = a f(bx + c) + d 글.
String _fnText(int a, String f, int b, Fr c, int d) => coefFn(a, f, linArg(b, c), d);

/// 「식 = 값」 글(식이 값과 같으면 한 번만).
String _eqv(String expr, int v) => expr == numText(v) ? expr : '$expr = ${numText(v)}';

/// 「+ d」 글(0이면 빈 글).
String _plus(int d) => d == 0 ? '' : (d > 0 ? ' + $d' : ' − ${-d}');

/// 정수 답 5지선다: 이어지는 정수 다섯 개를 작은 값부터(정답 자리는 무작위).
ElemProblem _ascInt(Random r, String prompt, int ans, String why, {ElemFigure? figure}) {
  // 보기는 문제 글로 정한다(같은 글이면 같은 보기 → 한 회 안 중복 판정이 글 기준으로 맞는다).
  final pr = Random(prompt.hashCode);
  final k = pr.nextInt(5);
  return h1Fixed(prompt, numText(ans), [for (var i = 0; i < 5; i++) numText(ans - k + i)], why, figure: figure);
}

/// 0 이상의 정수면 숫자 입력, 음수면 오름차순 5지선다.
ElemProblem _sq(Random r, String prompt, int ans, String why, {ElemFigure? figure}) =>
    ans >= 0 ? numQ(prompt, ans, why, figure: figure) : _ascInt(r, prompt, ans, why, figure: figure);

/// 유리수 답: 0 이상의 정수면 숫자 입력, 아니면 값이 다른 보기 다섯 개를 작은 값부터(분수면 「(기약분수로)」).
ElemProblem _frQ(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  // 보기는 문제 글로 정한다(같은 글이면 같은 보기 → 한 회 안 중복 판정이 글 기준으로 맞는다).
  final pr = Random(prompt.hashCode);
  if (ans.isInt && ans.n >= 0) return numQ(prompt, ans.n, why, figure: figure);
  final vals = <Fr>[ans];
  final extra = [for (final d in const [1, -1, 2, -2, 3, -3, 4]) ans + fi(d), ans + Fr(1, 2), ans - Fr(1, 2)]..shuffle(pr);
  for (final w in [...wrong, ...extra]) {
    if (vals.length >= 5) break;
    if (!vals.contains(w)) vals.add(w);
  }
  vals.sort((u, v) => u.compareTo(v));
  return h1Fixed(ans.isInt ? prompt : '$prompt (기약분수로)', ans.text, [for (final v in vals) v.text], why, figure: figure);
}

/// π 배수 답 5지선다: 값이 다른 보기 다섯 개를 작은 값부터.
ElemProblem _ascPi(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  // 보기는 문제 글로 정한다(같은 글이면 같은 보기 → 한 회 안 중복 판정이 글 기준으로 맞는다).
  final pr = Random(prompt.hashCode);
  final vals = <Fr>[ans];
  final extra = [ans * fi(2), ans / fi(2), ans + Fr(1, 2), ans - Fr(1, 2), ans + fi(1), ans + Fr(1, 3), ans - Fr(1, 3), ans + Fr(1, 6), ans - Fr(1, 6), ans + fi(2)]
    ..shuffle(pr);
  for (final w in [...wrong, ...extra]) {
    if (vals.length >= 5) break;
    if (!vals.contains(w)) vals.add(w);
  }
  vals.sort((u, v) => u.compareTo(v));
  return h1Fixed(prompt, piText(ans), [for (final v in vals) piText(v)], why, figure: figure);
}

/// 근호 값 답 5지선다: 값이 다른 보기 다섯 개를 작은 값부터.
ElemProblem _ascSv(Random r, String prompt, Sv ans, Iterable<Sv> wrong, String why, {ElemFigure? figure}) {
  // 보기는 문제 글로 정한다(같은 글이면 같은 보기 → 한 회 안 중복 판정이 글 기준으로 맞는다).
  final pr = Random(prompt.hashCode);
  final vals = <Sv>[ans];
  final pool = <Sv>[
    -ans,
    Sv(Fr(1, 2)),
    -Sv(Fr(1, 2)),
    Sv(Fr(1, 2), 2),
    -Sv(Fr(1, 2), 2),
    Sv(Fr(1, 2), 3),
    -Sv(Fr(1, 2), 3),
    Sv.i(1),
    Sv.i(-1),
    Sv(fi(1), 3),
    -Sv(fi(1), 3),
    Sv(Fr(1, 3), 3),
    -Sv(Fr(1, 3), 3),
    Sv.i(0),
    if (!ans.isZero) Sv(ans.c * fi(2), ans.s),
  ]..shuffle(pr);
  for (final w in [...wrong, ...pool]) {
    if (vals.length >= 5) break;
    if (!vals.contains(w)) vals.add(w);
  }
  vals.sort((u, v) => u.v.compareTo(v.v));
  final p = ans.isRational && !ans.c.isInt ? '$prompt (기약분수로)' : prompt;
  return h1Fixed(p, ans.text, [for (final v in vals) v.text], why, figure: figure);
}

/// 특수각(0 이상 2π 미만, π의 배수).
Fr _special(Random r) => pick(r, kSpecialRad);

/// sin · cos 값이 유리수(0, ±{1/2}, ±1)인 각(π의 배수, 0 이상 2π 미만).
const List<(int, int)> _ratAngles = [(0, 1), (1, 6), (1, 2), (5, 6), (1, 1), (7, 6), (3, 2), (11, 6)];

/// 구간 [s, e](π의 배수, s < e ≤ s + 2)에서 sin의 (최솟값, 최댓값) — 끝점은 유리수 값인 각만.
(Fr, Fr) _sinRange(Fr s, Fr e) {
  Fr val(Fr k) => trigRad('sin', k)!.c;
  var lo = val(s), hi = val(e);
  if (hi < lo) (lo, hi) = (hi, lo);
  for (var n = -2; n <= 6; n++) {
    final top = Fr(4 * n + 1, 2), bot = Fr(4 * n + 3, 2);
    if (top >= s && top <= e) hi = fi(1);
    if (bot >= s && bot <= e) lo = fi(-1);
  }
  return (lo, hi);
}

// ── 06 사인함수 ① 기본형 y = sin x ──

const List<_Fact> _t6Facts = [
  ('함수 y = sin x의 정의역은 실수 전체의 집합이다.', true, '단위원 위의 점은 어떤 각에도 하나씩 정해지니 모든 실수 x에서 sin x가 있어요.'),
  ('함수 y = sin x의 치역은 {y | −1 ≤ y ≤ 1}이다.', true, 'sin x는 단위원 위의 점의 y좌표라서 −1부터 1까지의 값만 가져요.'),
  ('함수 y = sin x의 주기는 π이다.', false, '한 바퀴(2π)를 돌아야 같은 점으로 돌아와요. 주기는 2π예요.'),
  ('함수 y = sin x의 그래프는 원점에 대하여 대칭이다.', true, 'sin(−x) = −sin x라서 원점에 대하여 대칭이에요.'),
  ('함수 y = sin x의 그래프는 y축에 대하여 대칭이다.', false, 'sin(−x) = −sin x라서 y축이 아니라 원점에 대하여 대칭이에요.'),
  ('함수 y = sin x의 그래프는 점 (π, 0)을 지난다.', true, 'sin π = 0이에요. 단위원에서 각 π의 점은 (−1, 0)이라 y좌표가 0이에요.'),
  ('0 ≤ x < 2π에서 함수 y = sin x는 x = {π/2}일 때 최댓값 1을 갖는다.', true, '각 {π/2}의 점이 단위원의 맨 위 (0, 1)이에요.'),
  ('0 ≤ x < 2π에서 함수 y = sin x는 x = π일 때 최솟값 −1을 갖는다.', false, 'sin π = 0이에요. 최솟값 −1은 맨 아래 점인 x = {3π/2}일 때예요.'),
  ('0 ≤ x ≤ {π/2}에서 함수 y = sin x는 x의 값이 커지면 y의 값은 작아진다.', false, '각이 0에서 {π/2}로 커지는 동안 점이 위로 올라가 y좌표가 0에서 1로 커져요.'),
  ('모든 실수 x에 대하여 sin(x + 2π) = sin x이다.', true, '2π를 더하면 한 바퀴 돌아 같은 점이 돼요.'),
  ('모든 실수 x에 대하여 sin(−x) = sin x이다.', false, '각을 반대로 돌리면 y좌표의 부호가 바뀌어 sin(−x) = −sin x예요.'),
  ('0 < x < 2π에서 방정식 sin x = 0의 실근은 2개이다.', false, 'sin x = 0인 x는 0, π, 2π, …인데 0 < x < 2π에는 π 하나뿐이에요.'),
  ('함수 y = sin x의 그래프는 직선 x = {π/2}에 대하여 대칭이다.', true, 'sin(π − x) = sin x라서 x = {π/2}를 사이에 두고 양쪽 높이가 같아요.'),
  ('0 ≤ x < 2π에서 함수 y = sin x는 x = 2π일 때 최댓값 1을 갖는다.', false, '2π는 범위에 들어가지 않고 sin 2π = 0이에요. 최댓값은 x = {π/2}일 때예요.'),
];

/// 특수각의 값 글(단위원 위의 점).
String _valWhy(String f, Fr k, Sv v) {
  final where = f == 'sin' ? 'y좌표' : 'x좌표';
  return '각 ${piText(k)}의 동경과 단위원이 만나는 점의 $where를 읽어요. ${fnOf(f, piText(k))} = ${eyo(v.text)}.';
}

ElemProblem _fValueOx(Random r, String f) {
  final k = _special(r);
  final v = trigRad(f, k)!;
  final truth = _coin(r);
  final wrongs = <Sv>[-v, f == 'sin' ? trigRad('cos', k)! : trigRad('sin', k)!, Sv.i(1), Sv(Fr(1, 2), 3)].where((w) => w != v).toList();
  final shown = truth ? v : pick(r, wrongs);
  return h1Ox('${fnOf(f, piText(k))} = ${shown.text}이다.', truth, _valWhy(f, k, v));
}

ElemProblem _fValueChoice(Random r, String f, {bool neg = false}) {
  var k = _special(r);
  if (neg && r.nextBool() && !k.isZero) k = -k;
  final v = trigRad(f, k)!;
  final other = f == 'sin' ? 'cos' : 'sin';
  return _ascSv(r, '${fnOf(f, piText(k))}의 값은?', v, [-v, trigRad(other, k)!],
      k.n < 0 ? '${fnOf(f, piText(k))}는 각을 시계 방향으로 ${piText(-k)}만큼 돌린 점을 읽어요. ${fnOf(f, piText(k))} = ${eyo(v.text)}.' : _valWhy(f, k, v));
}

ElemProblem _periodShiftOx(Random r, String f) {
  final truth = _coin(r);
  final per = f == 'tan' ? 1 : 2;
  final k = truth ? fi(per * pick(r, const [1, 2, 3, -1, -2])) : pick(r, f == 'tan' ? [Fr(1, 2), Fr(3, 2), Fr(1, 3), Fr(-1, 2)] : [fi(1), Fr(1, 2), fi(3), fi(-1), Fr(3, 2)]);
  final arg = k.n > 0 ? 'x + ${piText(k)}' : 'x − ${piText(-k)}';
  return h1Ox('모든 실수 x에 대하여 $f($arg) = $f x이다.', truth,
      '$f의 주기는 ${f == 'tan' ? 'π' : '2π'}예요. ${truth ? '${piText(k.n > 0 ? k : -k)}는 주기의 정수배라 같은 값이 되풀이돼요.' : '${piText(k.n > 0 ? k : -k)}는 주기의 정수배가 아니라 늘 같지는 않아요.'}');
}

ElemProblem _compareOx(Random r, String f) {
  while (true) {
    final k1 = _special(r), k2 = _special(r);
    final v1 = trigRad(f, k1), v2 = trigRad(f, k2);
    if (v1 == null || v2 == null || (v1.v - v2.v).abs() < 1e-9) continue;
    final truth = _coin(r);
    final (a, va, b, vb) = (v1.v < v2.v) == truth ? (k1, v1, k2, v2) : (k2, v2, k1, v1);
    return h1Ox('${fnOf(f, piText(a))} < ${fnOf(f, piText(b))}이다.', truth,
        '${fnOf(f, piText(a))} = ${ego(va.text)} ${fnOf(f, piText(b))} = ${eyo(vb.text)}. ${va.v < vb.v ? '앞쪽이 더 작아요.' : '앞쪽이 더 커요.'}');
  }
}

ElemProblem _t6Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t6Facts),
      1 => _fValueOx(r, 'sin'),
      2 => _fValueChoice(r, 'sin'),
      3 => _periodShiftOx(r, 'sin'),
      4 => _compareOx(r, 'sin'),
      _ => _fact(r, _t6Facts),
    };

/// sin x = v (0 ≤ x < 2π)의 해(π의 배수, 작은 것부터).
List<Fr> _solsSin(Sv v) => [
      for (final k in kSpecialRad)
        if (trigRad('sin', k) == v) k,
    ];

List<Fr> _solsCos(Sv v) => [
      for (final k in kSpecialRad)
        if (trigRad('cos', k) == v) k,
    ];

ElemProblem _firstX(Random r, String f) {
  final vs = [Sv.i(0), Sv(Fr(1, 2)), Sv(Fr(1, 2), 2), Sv(Fr(1, 2), 3), Sv.i(1), -Sv(Fr(1, 2)), -Sv(Fr(1, 2), 2), -Sv(Fr(1, 2), 3), Sv.i(-1)];
  final v = pick(r, vs);
  final xs = f == 'sin' ? _solsSin(v) : _solsCos(v);
  if (xs.length > 1 && r.nextInt(3) == 0) {
    final sum = xs.fold<Fr>(fi(0), (u, x) => u + x);
    return _ascPi(r, '0 ≤ x < 2π에서 방정식 $f x = ${v.text}의 모든 실근의 합은?', sum, xs,
        '0 ≤ x < 2π에서 $f x = ${eeul(v.text)} 만족시키는 x는 ${eyo(xs.map(piText).join(', '))}. 모두 더하면 ${eyo(piText(sum))}.');
  }
  final big = xs.length > 1 && r.nextBool();
  final ans = big ? xs.last : xs.first;
  return _ascPi(r, '0 ≤ x < 2π에서 $f x = ${v.text}를 만족시키는 x의 값 중 가장 ${big ? '큰' : '작은'} 것은?'.replaceFirst('${v.text}를', eeul(v.text)), ans, xs.where((x) => x != ans),
      '0 ≤ x < 2π에서 $f x = ${eeul(v.text)} 만족시키는 x는 ${xs.length == 1 ? '${piText(xs.first)}뿐이에요' : eyo(xs.map(piText).join(', '))}. 그래서 가장 ${big ? '큰' : '작은'} 값은 ${eyo(piText(ans))}.');
}

ElemProblem _zeroCount(Random r) {
  final n = rnd(r, 1, 7);
  final kind = r.nextInt(4);
  final (range, ans) = switch (kind) {
    0 => ('0 ≤ x ≤ ${piText(fi(n))}', n + 1),
    1 => ('0 < x < ${piText(fi(n))}', n - 1),
    2 => ('0 ≤ x < ${piText(fi(n))}', n),
    _ => ('−${piText(fi(n))} ≤ x ≤ ${piText(fi(n))}', 2 * n + 1),
  };
  return numQ('$range에서 함수 y = sin x의 그래프와 x축의 교점의 개수는?', ans,
      'sin x = 0인 x는 …, −π, 0, π, 2π, …처럼 π마다 있어요. $range에 들어가는 것은 ${eyo('$ans개')}.');
}

ElemProblem _fSumValues(Random r, String f) {
  while (true) {
    final ref = pick(r, const [30, 45, 60]);
    final ds = <int>[ref, 180 - ref, 180 + ref, 360 - ref]..shuffle(r);
    final n = rnd(r, 2, 3);
    final pick3 = ds.take(n).toList()..sort();
    Sv? sum = Sv.i(0);
    for (final d in pick3) {
      sum = sum?.plus(trigDeg(f, d)!);
    }
    if (sum == null) continue;
    final terms = pick3.map((d) => fnOf(f, piText(toRad(d)))).join(' + ');
    return _ascSv(r, '$terms의 값은?', sum, [for (final d in pick3) trigDeg(f, d)!],
        '${pick3.map((d) => '${fnOf(f, piText(toRad(d)))} = ${trigDeg(f, d)!.text}').join(', ')}이라 더하면 ${eyo(sum.text)}.');
  }
}

ElemProblem _t6Calc(Random r, int i) => switch (i % 4) {
      0 => _fValueChoice(r, 'sin', neg: true),
      1 => _firstX(r, 'sin'),
      2 => _zeroCount(r),
      _ => _fSumValues(r, 'sin'),
    };

ElemProblem _rootSum(Random r, String f) {
  final v = pick(r, [Fr(1, 3), Fr(1, 4), Fr(2, 3), Fr(3, 4), Fr(1, 5), Fr(2, 5), Fr(3, 5), Fr(4, 5)]);
  final neg = r.nextBool();
  final val = neg ? -v : v;
  final Fr ans;
  final String why;
  if (f == 'sin') {
    ans = neg ? fi(3) : fi(1);
    why = 'y = sin x의 그래프는 ${neg ? '직선 x = {3π/2}' : '직선 x = {π/2}'}에 대하여 대칭이라 두 근의 합은 2 × ${piText(neg ? Fr(3, 2) : Fr(1, 2))} = ${eyo(piText(ans))}.';
  } else {
    ans = fi(2);
    why = 'y = cos x의 그래프는 직선 x = π에 대하여 대칭이라 두 근의 합은 2 × π = 2π예요.';
  }
  return _ascPi(r, '0 ≤ x < 2π에서 방정식 $f x = ${val.text}의 두 실근의 합은?', ans, [fi(1), fi(2), fi(3), Fr(1, 2), Fr(3, 2)], why);
}

ElemProblem _rangeMinMax(Random r, String f) {
  while (true) {
    final (sn, sd) = pick(r, _ratAngles);
    final (en, ed) = pick(r, _ratAngles);
    var s = Fr(sn, sd), e = Fr(en, ed);
    if (f == 'cos') {
      // cos x = sin(x + {π/2}) → 구간을 {π/2}만큼 당겨 읽는다.
      s = s - Fr(1, 2);
      e = e - Fr(1, 2);
    }
    if (!(s < e)) continue;
    final (lo, hi) = f == 'sin' ? _sinRange(s, e) : _sinRange(s + Fr(1, 2), e + Fr(1, 2));
    final isMax = r.nextBool();
    final ans = isMax ? hi : lo;
    final range = '${piText(s)} ≤ x ≤ ${piText(e)}';
    return _frQ(r, '$range에서 함수 y = $f x의 ${isMax ? '최댓값' : '최솟값'}은?', ans, [lo, hi, -ans, fi(0)],
        '$range에서 그래프를 따라가면 $f x의 값은 ${lo.text}부터 ${hi.text}까지 움직여요. ${isMax ? '최댓값' : '최솟값'}은 ${eyo(ans.text)}.'
            .replaceFirst('${lo.text}부터', '${lo.text}부터'));
  }
}

ElemProblem _humpCount(Random r) {
  final n = rnd(r, 1, 6);
  final v = pick(r, [Fr(1, 2), Fr(1, 3), Fr(2, 3), Fr(1, 4), Fr(3, 4)]);
  final neg = r.nextBool();
  final ans = neg ? 2 * (n ~/ 2) : 2 * ((n + 1) ~/ 2);
  return numQ('0 ≤ x ≤ ${piText(fi(n))}에서 함수 y = sin x의 그래프와 직선 y = ${(neg ? -v : v).text}의 교점의 개수는?', ans,
      'y = sin x의 그래프는 ${neg ? 'π부터 2π까지' : '0부터 π까지'}처럼 π마다 ${neg ? '아래로' : '위로'} 볼록한 언덕을 만들고, 언덕 하나와 직선은 두 번 만나요. 0 ≤ x ≤ ${piText(fi(n))}에 그런 언덕이 ${ans ~/ 2}개라 교점은 ${eyo('$ans개')}.');
}

ElemProblem _t6Deep(Random r, int i) => switch (i % 4) {
      0 => _rootSum(r, 'sin'),
      1 => _rangeMinMax(r, 'sin'),
      2 => _humpCount(r),
      _ => _firstX(r, 'sin'),
    };

final ElemTree _h2Trig6 = manuscriptTree(
  id: '고2-삼각-06',
  title: '사인함수 ① 기본형 y = sin x',
  codes: _codes3,
  summary: 'y = sin x는 단위원 위의 점의 y좌표예요. 정의역은 실수 전체, 치역은 {y | −1 ≤ y ≤ 1}, 주기는 2π이고 그래프는 원점에 대하여 대칭이에요. '
      '0 ≤ x < 2π에서 x = {π/2}일 때 최댓값 1, x = {3π/2}일 때 최솟값 −1이에요.',
  legacy: const ['H-GEO-06'],
  stages: [
    stage('고2-삼각-06', 'check', _check, '개념 이해', 25, 'H2-TR-06-K', _t6Check),
    stage('고2-삼각-06', 'compute', _c, '특수각의 값 · 해 찾기 · x축과의 교점 · 값의 합', 40, 'H2-TR-06-C', _t6Calc),
    stage('고2-삼각-06', 'compute2', _c, '대칭인 두 근의 합 · 구간의 최대 · 최소 · 교점의 개수', 55, 'H2-TR-06-D', _t6Deep),
  ],
);

// ── 07 사인함수 ② 상수 하나씩 (진폭 → 주기 → 좌우 → 상하) ──

const List<_Fact> _t7Facts = [
  ('함수 y = 3sin x의 최댓값은 3, 최솟값은 −3이다.', true, '−1 ≤ sin x ≤ 1에 3을 곱하면 −3 ≤ 3sin x ≤ 3이에요.'),
  ('함수 y = −2sin x의 최댓값은 −2이다.', false, '−1 ≤ sin x ≤ 1에 −2를 곱하면 부등호가 뒤집혀 −2 ≤ −2sin x ≤ 2예요. 최댓값은 |−2| = 2예요.'),
  ('함수 y = 3sin x의 주기는 y = sin x의 주기와 같다.', true, 'a는 높이만 늘려요. 주기는 그대로 2π예요.'),
  ('함수 y = sin 2x의 주기는 4π이다.', false, '주기는 {2π/2} = π예요. x의 계수가 커지면 그래프가 가로로 줄어들어요.'),
  ('함수 y = sin {x/2}의 주기는 4π이다.', true, 'x의 계수가 {1/2}이라 주기는 2π ÷ {1/2} = 4π예요.'),
  ('함수 y = sin(−3x)의 주기는 {2π/3}이다.', true, '주기는 {2π/|b|}라서 b = −3이어도 {2π/3}예요.'),
  ('함수 y = sin 2x의 최댓값은 2이다.', false, 'b는 가로 폭만 바꿔요. 최댓값은 그대로 1이에요.'),
  ('함수 y = sin(x − {π/3})의 그래프는 y = sin x의 그래프를 x축의 방향으로 {π/3}만큼 평행이동한 것이다.', true, 'x 대신 x − {π/3}를 넣으면 오른쪽으로 {π/3}만큼 옮겨 가요.'),
  ('함수 y = sin(x + {π/4})의 그래프는 y = sin x의 그래프를 x축의 방향으로 {π/4}만큼 평행이동한 것이다.', false, 'x + {π/4} = x − (−{π/4})라서 x축의 방향으로 −{π/4}만큼, 곧 왼쪽으로 옮긴 거예요.'),
  ('함수 y = sin(x − {π/6})의 주기는 2π이다.', true, '좌우로 옮겨도 모양은 그대로라 주기는 2π예요.'),
  ('함수 y = sin x + 2의 최솟값은 1이다.', true, 'sin x의 최솟값 −1에 2를 더하면 1이에요.'),
  ('함수 y = sin x − 1의 치역은 {y | −1 ≤ y ≤ 1}이다.', false, '모든 값이 1씩 내려가 치역은 {y | −2 ≤ y ≤ 0}이에요.'),
  ('함수 y = sin(2x − {π/3})의 그래프는 y = sin 2x의 그래프를 x축의 방향으로 {π/3}만큼 평행이동한 것이다.', false, 'sin(2x − {π/3}) = sin 2(x − {π/6})라서 옮긴 거리는 {π/6}예요.'),
  ('함수 y = 2sin x + 1의 최댓값과 최솟값의 합은 4이다.', false, '최댓값 2 + 1 = 3, 최솟값 −2 + 1 = −1이라 합은 2예요.'),
];

ElemProblem _ampOx(Random r) {
  final a = nz(r, -5, 5);
  final isMax = r.nextBool();
  final v = isMax ? a.abs() : -a.abs();
  final truth = _coin(r);
  final shown = truth ? v : pick(r, [a, -a, 1, -1].where((w) => w != v).toList());
  return h1Ox('함수 y = ${coefFn(a, 'sin', 'x', 0)}의 ${isMax ? '최댓값' : '최솟값'}은 ${numText(shown)}이다.', truth,
      '−1 ≤ sin x ≤ 1이라 −${a.abs()} ≤ ${coefFn(a, 'sin', 'x', 0)} ≤ ${eyo('${a.abs()}')}. 높이는 |${numText(a)}|만큼이라 ${isMax ? '최댓값' : '최솟값'}은 ${eyo(numText(v))}.');
}

ElemProblem _bPeriodOx(Random r) {
  final b = nz(r, -5, 5);
  final p = _period('sin', b);
  final truth = _coin(r);
  final shown = truth ? p : pick(r, [fi(2 * b.abs()), Fr(1, b.abs()), Fr(4, b.abs())].where((w) => w != p).toList());
  final arg = b == 1 ? 'x' : (b == -1 ? '−x' : '${numText(b)}x');
  return h1Ox('함수 y = ${fnOf('sin', arg)}의 주기는 ${piText(shown)}이다.', truth, 'sin의 주기 2π를 |b|로 나눠요. 주기는 ${_perWhy('sin', b)}.');
}

ElemProblem _cShiftOx(Random r) {
  final c = pick(r, [Fr(1, 6), Fr(1, 4), Fr(1, 3), Fr(1, 2), Fr(2, 3), Fr(3, 4)]);
  final right = r.nextBool();
  final truth = _coin(r);
  final real = right ? 'x − ${piText(c)}' : 'x + ${piText(c)}';
  final fake = right ? 'x + ${piText(c)}' : 'x − ${piText(c)}';
  final move = right ? piText(c) : '−${piText(c)}';
  return h1Ox('함수 y = sin x의 그래프를 x축의 방향으로 $move만큼 평행이동한 그래프의 식은 y = sin(${truth ? real : fake})이다.', truth,
      'x축의 방향으로 m만큼 옮기면 x 대신 x − m을 넣어요. m = ${eira(move)} 식은 ${eyo('y = sin($real)')}.');
}

ElemProblem _dRangeOx(Random r) {
  final d = nz(r, -4, 4);
  final truth = _coin(r);
  final (lo, hi) = truth ? (d - 1, d + 1) : pick(r, [(-1, 1), (d, d + 2), (d - 2, d), (-d - 1, -d + 1)].where((w) => w != (d - 1, d + 1)).toList());
  return h1Ox('함수 y = sin x${_plus(d)}의 치역은 {y | ${numText(lo)} ≤ y ≤ ${numText(hi)}}이다.', truth,
      '−1 ≤ sin x ≤ 1의 각 변에 ${eeul('${d.abs()}')} ${d > 0 ? '더하면' : '빼면'} ${numText(d - 1)} ≤ sin x${_plus(d)} ≤ ${eyo(numText(d + 1))}.');
}

ElemProblem _maxMinChoice(Random r) {
  final a = nz(r, -5, 5), b = rnd(r, 1, 4), d = rnd(r, -4, 4);
  final c = pick(r, [fi(0), Fr(1, 2), Fr(-1, 3), Fr(1, 6), Fr(-1, 4)]);
  final isMax = r.nextBool();
  final v = isMax ? a.abs() + d : d - a.abs();
  return _ascInt(r, '함수 y = ${_fnText(a, 'sin', b, c, d)}의 ${isMax ? '최댓값' : '최솟값'}은?', v,
      '−1 ≤ ${fnOf('sin', linArg(b, c))} ≤ 1이에요. 진폭은 |${numText(a)}| = ${a.abs()}, 위아래 이동은 ${eira(numText(d))} ${isMax ? '최댓값' : '최솟값'}은 ${isMax ? '${a.abs()}' : '−${a.abs()}'}${_plus(d)} = ${eyo(numText(v))}.');
}

ElemProblem _t7Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t7Facts),
      1 => _ampOx(r),
      2 => _bPeriodOx(r),
      3 => _cShiftOx(r),
      4 => _dRangeOx(r),
      _ => _maxMinChoice(r),
    };

ElemProblem _t7Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      // 진폭만: y = a sin x의 최댓값 − 최솟값.
      final a = nz(r, -6, 6), d = rnd(r, -3, 3);
      return numQ('함수 y = ${coefFn(a, 'sin', 'x', d)}의 최댓값을 M, 최솟값을 m이라 할 때, M − m의 값은?', 2 * a.abs(),
          'M = ${_eqv('${a.abs()}${_plus(d)}', a.abs() + d)}, m = ${_eqv('−${a.abs()}${_plus(d)}', d - a.abs())}이라 M − m = 2 × ${a.abs()} = ${eyo('${2 * a.abs()}')}.');
    case 1:
      // 주기만.
      final a = nz(r, -3, 3), b = nz(r, -6, 6), d = rnd(r, -2, 2);
      final p = _period('sin', b);
      return _ascPi(r, '함수 y = ${_fnText(a, 'sin', b, fi(0), d)}의 주기는?', p, [fi(2 * b.abs()), Fr(1, b.abs())],
          'a와 d는 주기를 바꾸지 않아요. 주기는 {2π/|b|}이고 b = ${eira(numText(b))} 주기는 ${_perWhy('sin', b)}.');
    case 2:
      // 좌우만: y = sin(bx − k)는 y = sin bx를 얼마만큼?
      final b = rnd(r, 1, 4);
      final k = pick(r, [Fr(1, 2), Fr(1, 3), Fr(2, 3), Fr(1, 4), Fr(3, 4), fi(1), Fr(1, 6)]);
      final right = r.nextBool();
      final ck = right ? -k : k;
      final move = right ? k / fi(b) : -(k / fi(b));
      final bx = b == 1 ? 'x' : '${b}x';
      return _ascPi(r, '함수 y = sin(${linArg(b, ck)})의 그래프는 y = ${fnOf('sin', bx)}의 그래프를 x축의 방향으로 m만큼 평행이동한 것이다. m의 값은?', move, [ck, -ck, -move],
          b == 1
              ? 'sin(${linArg(1, ck)})는 x 대신 x − m을 넣은 꼴이에요. ${linArg(1, ck)} = x − (${piText(move)})라서 m = ${eyo(piText(move))}.'
              : 'b로 묶으면 sin(${linArg(b, ck)}) = sin $b(${linArg(1, -move)})예요. 괄호 안 x에 붙은 값으로 읽어 m = ${eyo(piText(move))}. ${ega(piText(ck))} 아니에요.');
    case 3:
      final a = nz(r, -5, 5), b = rnd(r, 1, 4), d = rnd(r, -4, 4);
      final c = pick(r, [fi(0), Fr(1, 2), Fr(-1, 3), Fr(1, 6)]);
      final mx = a.abs() + d, mn = d - a.abs();
      if (r.nextBool()) {
        return _sq(r, '함수 y = ${_fnText(a, 'sin', b, c, d)}의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', mx + mn,
            'M = ${_eqv('${a.abs()}${_plus(d)}', mx)}, m = ${_eqv('−${a.abs()}${_plus(d)}', mn)}이라 M + m = ${eyo(numText(mx + mn))}.');
      }
      return _sq(r, '함수 y = ${_fnText(a, 'sin', b, c, d)}의 최댓값을 M, 최솟값을 m이라 할 때, Mm의 값은?', mx * mn,
          'M = ${_eqv('${a.abs()}${_plus(d)}', mx)}, m = ${_eqv('−${a.abs()}${_plus(d)}', mn)}이라 Mm = ${eyo(numText(mx * mn))}.');
    default:
      final a = rnd(r, 1, 5), b = rnd(r, 1, 4), c = rnd(r, -3, 3);
      final ans = a + b + c;
      return _sq(r, '함수 y = a sin bx + c의 최댓값이 ${numText(a + c)}, 최솟값이 ${numText(c - a)}, 주기가 ${piText(Fr(2, b))}일 때, a + b + c의 값은? (단, a > 0, b > 0)', ans,
          '최댓값 a + c = ${numText(a + c)}, 최솟값 −a + c = ${eira(numText(c - a))} a = $a, c = ${eyo(numText(c))}. 주기 {2π/b} = ${eira(piText(Fr(2, b)))} b = ${eyo('$b')}. 합은 ${eyo(numText(ans))}.');
  }
}

ElemProblem _t7Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // 그래프 읽기: y = a sin bx + c (a > 0, b > 0).
      final a = rnd(r, 1, 3), b = rnd(r, 1, 2), d = rnd(r, -1, 1);
      if (a + d.abs() > 4) return _t7Deep(r, i);
      final ask = r.nextBool();
      final ans = ask ? a + b + d : a * b + d;
      return _sq(r, '함수 y = a sin bx + c의 그래프가 그림과 같을 때, ${ask ? 'a + b + c' : 'ab + c'}의 값은? (단, a > 0, b > 0)', ans,
          '그래프에서 최댓값은 ${numText(a + d)}, 최솟값은 ${eyo(numText(d - a))}. a + c = ${numText(a + d)}, −a + c = ${eira(numText(d - a))} a = $a, c = ${eyo(numText(d))}. '
          '주기가 ${eira(piText(Fr(2, b)))} {2π/b} = ${piText(Fr(2, b))}에서 b = ${eyo('$b')}. 그래서 ${ask ? 'a + b + c' : 'ab + c'} = ${eyo(numText(ans))}.',
          figure: trigFigure(0, a, b, fi(0), d, range: 5));
    case 1:
      // 좌우 이동 읽기: y = a sin(x − m) (0 < m < π).
      final a = rnd(r, 1, 3);
      final m = pick(r, [Fr(1, 6), Fr(1, 4), Fr(1, 3), Fr(1, 2), Fr(2, 3), Fr(3, 4), Fr(5, 6)]);
      return _ascPi(r, '그림은 함수 y = ${a == 1 ? '' : '$a'}sin(x − m)의 그래프이다. m의 값은? (단, 0 < m < π)', m, [-m, m + Fr(1, 2)],
          'y = ${a == 1 ? '' : '$a'}sin x의 그래프가 원점에서 출발하던 오르막을 그림에서는 x = ${piText(m)}에서 출발해요. 오른쪽으로 ${piText(m)}만큼 옮긴 것이라 m = ${eyo(piText(m))}.',
          figure: trigFigure(0, a, 1, -m, 0, range: 5));
    case 2:
      // 구간에서 y = a sin(x + s) + d의 최대 · 최소.
      while (true) {
        final (sn, sd) = pick(r, _ratAngles.sublist(0, 3));
        final (en, ed) = pick(r, _ratAngles);
        final s = Fr(sn, sd), e = Fr(en, ed) + (r.nextBool() ? fi(0) : fi(2));
        if (!(s < e) || e - s > fi(2)) continue;
        final a = nz(r, -3, 3), d = rnd(r, -2, 2);
        final (lo, hi) = _sinRange(s, e);
        final ys = [fi(a) * lo + fi(d), fi(a) * hi + fi(d)]..sort((u, v) => u.compareTo(v));
        final ask = r.nextBool();
        final ans = ask ? ys[0] + ys[1] : ys[1] - ys[0];
        final fx = coefFn(a, 'sin', linArg(1, s), d);
        final range = '0 ≤ x ≤ ${piText(e - s)}';
        return _frQ(r, '$range에서 함수 y = $fx의 최댓값을 M, 최솟값을 m이라 할 때, ${ask ? 'M + m' : 'M − m'}의 값은?', ans, [ys[0], ys[1], -ans],
            '${linArg(1, s)} = t로 놓으면 ${piText(s)} ≤ t ≤ ${eira(piText(e))} ${lo.text} ≤ sin t ≤ ${eyo(hi.text)}. 그래서 M = ${ys[1].text}, m = ${eira(ys[0].text)} ${ask ? 'M + m' : 'M − m'} = ${eyo(ans.text)}.'
);
      }
    default:
      // 주기 · 최댓값에서 f(x0) 구하기.
      final a = rnd(r, 1, 4), b = rnd(r, 1, 3), d = rnd(r, -3, 3);
      final (tn, td) = pick(r, _ratAngles.sublist(1));
      final t = Fr(tn, td);
      final x0 = t / fi(b);
      final v = fi(a) * trigRad('sin', t)!.c + fi(d);
      return _frQ(r, '함수 f(x) = a sin bx + c의 주기가 ${piText(Fr(2, b))}, 최댓값이 ${numText(a + d)}, 최솟값이 ${numText(d - a)}일 때, f(${piText(x0)})의 값은? (단, a > 0, b > 0)', v,
          [fi(a + d), fi(d - a), fi(d)],
          '주기 {2π/b} = ${eira(piText(Fr(2, b)))} b = $b, 최댓값 · 최솟값에서 a = $a, c = ${eyo(numText(d))}. f(${piText(x0)}) = ${a == 1 ? '' : '$a'}sin ${piText(t)}${_plus(d)} = ${eyo(v.text)}.'
              .replaceFirst('sin ${piText(t)}', fnOf('sin', piText(t))));
  }
}

final ElemTree _h2Trig7 = manuscriptTree(
  id: '고2-삼각-07',
  title: '사인함수 ② 상수 하나씩 (진폭 → 주기 → 좌우 → 상하)',
  codes: _codes3,
  summary: 'y = a sin(bx + c) + d에서 상수를 하나씩 바꿔 봐요. |a|는 높이(최댓값 |a| + d, 최솟값 −|a| + d), b는 주기 {2π/|b|}, '
      'c는 좌우 이동(b로 묶어 읽기), d는 위아래 이동이에요.',
  legacy: const ['H-GEO-07', 'H-GEO-08', 'H-GEO-09', 'H-GEO-10', 'H-GEO-11'],
  stages: [
    stage('고2-삼각-07', 'check', _check, '개념 이해', 30, 'H2-TR-07-K', _t7Check),
    stage('고2-삼각-07', 'compute', _c, '진폭 · 주기 · 좌우 이동 · 최대와 최소 · 계수 정하기', 45, 'H2-TR-07-C', _t7Calc),
    stage('고2-삼각-07', 'compute2', _c, '그래프에서 상수 읽기 · 구간의 최대 · 최소 · 함숫값', 65, 'H2-TR-07-D', _t7Deep),
  ],
);

// ── 08 코사인함수 y = cos x ──

const List<_Fact> _t8Facts = [
  ('함수 y = cos x의 치역은 {y | −1 ≤ y ≤ 1}이다.', true, 'cos x는 단위원 위의 점의 x좌표라서 −1부터 1까지예요.'),
  ('함수 y = cos x의 그래프는 원점에 대하여 대칭이다.', false, 'cos(−x) = cos x라서 y축에 대하여 대칭이에요.'),
  ('함수 y = cos x의 그래프는 점 (0, 1)을 지난다.', true, 'cos 0 = 1이에요. sin과 달리 맨 위에서 출발해요.'),
  ('함수 y = cos x의 주기는 π이다.', false, 'cos도 한 바퀴 2π마다 되풀이돼요. 주기는 2π예요.'),
  ('0 ≤ x ≤ π에서 함수 y = cos x는 x의 값이 커지면 y의 값은 작아진다.', true, '단위원 위의 점이 (1, 0)에서 (−1, 0)으로 가는 동안 x좌표가 계속 작아져요.'),
  ('함수 y = cos x의 그래프를 x축의 방향으로 {π/2}만큼 평행이동하면 y = sin x의 그래프와 겹쳐진다.', true, 'cos(x − {π/2}) = sin x예요.'),
  ('0 ≤ x < 2π에서 함수 y = cos x는 x = {π/2}일 때 최댓값을 갖는다.', false, 'cos {π/2} = 0이에요. 최댓값 1은 x = 0일 때예요.'),
  ('함수 y = cos x의 그래프는 직선 x = π에 대하여 대칭이다.', true, 'cos(2π − x) = cos x라서 x = π를 사이에 두고 양쪽 높이가 같아요.'),
  ('모든 실수 x에 대하여 cos(−x) = −cos x이다.', false, '각을 반대로 돌려도 x좌표는 그대로라 cos(−x) = cos x예요.'),
  ('함수 y = 2cos x − 1의 최솟값은 −3이다.', true, '−1 ≤ cos x ≤ 1이라 −2 − 1 = −3이 최솟값이에요.'),
  ('함수 y = cos 3x의 주기는 6π이다.', false, '주기는 {2π/3}예요. x의 계수로 나눠요.'),
  ('0 < x < 2π에서 방정식 cos x = 0의 실근은 1개이다.', false, 'x = {π/2}, {3π/2}, 두 개예요.'),
];

ElemProblem _cosShiftOx(Random r) {
  final truth = _coin(r);
  final m = truth ? pick(r, [Fr(1, 2), Fr(-3, 2), Fr(5, 2)]) : pick(r, [Fr(-1, 2), fi(1), Fr(3, 2), fi(-1)]);
  final move = piText(m);
  return h1Ox('함수 y = cos x의 그래프를 x축의 방향으로 $move만큼 평행이동하면 y = sin x의 그래프와 겹쳐진다.', truth,
      'cos x의 그래프는 x = 0에서 맨 위, sin x의 그래프는 x = {π/2}에서 맨 위예요. 맨 위 점을 0에서 {π/2}로 옮기려면 {π/2} + 2nπ (n은 정수)만큼 옮겨야 해요. '
      '${eira(move)} ${truth ? '겹쳐져요' : '겹쳐지지 않아요'}.');
}

ElemProblem _cosMaxOx(Random r) {
  final a = nz(r, -4, 4), b = rnd(r, 1, 3), d = rnd(r, -3, 3);
  final c = pick(r, [fi(0), Fr(1, 2), Fr(-1, 3), Fr(1, 4)]);
  final isMax = r.nextBool();
  final v = isMax ? a.abs() + d : -a.abs() + d;
  final truth = _coin(r);
  final shown = truth ? v : pick(r, [a + d, -a + d, v + 1, v - 1, a.abs()].where((w) => w != v).toList());
  return h1Ox('함수 y = ${_fnText(a, 'cos', b, c, d)}의 ${isMax ? '최댓값' : '최솟값'}은 ${numText(shown)}이다.', truth,
      '−1 ≤ ${fnOf('cos', linArg(b, c))} ≤ 1이라 ${isMax ? '최댓값' : '최솟값'}은 ${isMax ? '${a.abs()}' : '−${a.abs()}'}${_plus(d)} = ${eyo(numText(v))}.');
}

ElemProblem _t8Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t8Facts),
      1 => _fValueOx(r, 'cos'),
      2 => _fValueChoice(r, 'cos'),
      3 => _cosShiftOx(r),
      4 => _cosMaxOx(r),
      _ => _compareOx(r, 'cos'),
    };

ElemProblem _cosPeriod(Random r) {
  final a = nz(r, -4, 4), b = nz(r, -6, 6), d = rnd(r, -3, 3);
  final c = pick(r, [fi(0), Fr(1, 2), Fr(-1, 3), Fr(1, 4), Fr(1, 6)]);
  final p = _period('cos', b);
  return _ascPi(r, '함수 y = ${_fnText(a, 'cos', b, c, d)}의 주기는?', p, [fi(2 * b.abs()), Fr(1, b.abs())], 'cos의 주기 2π를 |b|로 나눠요. 주기는 ${_perWhy('cos', b)}.');
}

ElemProblem _t8Calc(Random r, int i) => switch (i % 5) {
      0 => _fValueChoice(r, 'cos', neg: true),
      1 => _firstX(r, 'cos'),
      2 => _cosPeriod(r),
      3 => _fSumValues(r, 'cos'),
      _ => _rangeMinMax(r, 'cos'),
    };

ElemProblem _t8Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // y = cos²x + p sin x + q (또는 sin²x + p cos x + q)의 최댓값 · 최솟값: t의 범위 −1 ≤ t ≤ 1.
      final useSin = r.nextBool();
      final p = nz(r, -6, 6), q = rnd(r, -3, 3);
      final isMax = r.nextBool();
      Fr y(Fr t) => fi(1) - t * t + fi(p) * t + fi(q);
      final vt = Fr(p, 2);
      final inside = vt >= fi(-1) && vt <= fi(1);
      final cands = [fi(-1), fi(1), if (inside) vt];
      var best = y(cands.first);
      for (final t in cands) {
        final v = y(t);
        if (isMax ? v > best : v < best) best = v;
      }
      final sq = useSin ? 'cos²x' : 'sin²x', lin = useSin ? 'sin x' : 'cos x';
      final pt = p == 1 ? ' + $lin' : (p == -1 ? ' − $lin' : (p > 0 ? ' + $p$lin' : ' − ${-p}$lin'));
      final tq = 1 + q;
      return _frQ(r, '함수 y = $sq$pt${_plus(q)}의 ${isMax ? '최댓값' : '최솟값'}은?', best, [-best, y(fi(0)), best + fi(1), best - fi(1)],
          '$lin = t로 놓으면 $sq = 1 − t²이고 −1 ≤ t ≤ 1에서 y = ${eyo('−t²${p == 1 ? ' + t' : (p == -1 ? ' − t' : (p > 0 ? ' + ${p}t' : ' − ${-p}t'))}${_plus(tq)}')}. '
          '꼭짓점의 t좌표는 ${eyo(vt.text)}. ${inside ? '범위 안에 있어요' : '범위 밖이라 끝점만 봐요'}. 그래서 ${isMax ? '최댓값' : '최솟값'}은 ${eyo(best.text)}.');
    case 1:
      // 그래프 읽기: y = a cos bx + c.
      final a = rnd(r, 1, 3), b = rnd(r, 1, 2), d = rnd(r, -1, 1);
      if (a + d.abs() > 4) return _t8Deep(r, i);
      final ask = r.nextBool();
      final ans = ask ? a + b + d : a - b + d;
      return _sq(r, '함수 y = a cos bx + c의 그래프가 그림과 같을 때, ${ask ? 'a + b + c' : 'a − b + c'}의 값은? (단, a > 0, b > 0)', ans,
          'x = 0에서 맨 위 ${numText(a + d)}, 가장 낮은 값은 ${eyo(numText(d - a))}. a + c = ${numText(a + d)}, −a + c = ${eira(numText(d - a))} a = $a, c = ${eyo(numText(d))}. '
          '주기가 ${eira(piText(Fr(2, b)))} b = ${eyo('$b')}. 그래서 ${ask ? 'a + b + c' : 'a − b + c'} = ${eyo(numText(ans))}.',
          figure: trigFigure(1, a, b, fi(0), d, range: 5));
    case 2:
      return _rootSum(r, 'cos');
    default:
      // cos x = sin(x + {π/2}): y = sin(x + m) = cos x가 되는 m (0 < m < 2π).
      final kind = r.nextInt(3);
      final (q, ans, why) = switch (kind) {
        0 => ('y = sin(x + m)의 그래프가 y = cos x의 그래프와 겹쳐질 때', Fr(1, 2), 'sin(x + {π/2}) = cos x예요. y = sin x를 왼쪽으로 {π/2} 옮기면 x = 0에서 맨 위가 돼요.'),
        1 => ('y = cos(x − m)의 그래프가 y = sin x의 그래프와 겹쳐질 때', Fr(1, 2), 'cos(x − {π/2}) = sin x예요. 맨 위 점이 x = 0에서 {π/2}로 옮겨 가요.'),
        _ => ('y = cos(x + m)의 그래프가 y = −cos x의 그래프와 겹쳐질 때', fi(1), 'cos(x + π) = −cos x예요. π만큼 옮기면 맨 위와 맨 아래가 바뀌어요.'),
      };
      final neg = r.nextBool();
      final ask = neg ? '함수 $q, m의 값 중 가장 작은 양수는?' : '함수 $q, 0 < m < 2π인 m의 값은?';
      return _ascPi(r, ask, ans, [Fr(3, 2), fi(1), Fr(1, 2), Fr(1, 4)], why);
  }
}

final ElemTree _h2Trig8 = manuscriptTree(
  id: '고2-삼각-08',
  title: '코사인함수 y = cos x',
  codes: _codes3,
  summary: 'y = cos x는 단위원 위의 점의 x좌표예요. 치역은 {y | −1 ≤ y ≤ 1}, 주기는 2π, 그래프는 y축에 대하여 대칭이고 x = 0에서 맨 위(1)에서 출발해요. '
      'y = sin x의 그래프를 x축의 방향으로 −{π/2}만큼 평행이동한 모양이에요.',
  legacy: const ['H-GEO-12', 'H-GEO-13', 'H-GEO-14', 'H-GEO-15', 'H-GEO-16', 'H-GEO-17'],
  stages: [
    stage('고2-삼각-08', 'check', _check, '개념 이해', 25, 'H2-TR-08-K', _t8Check),
    stage('고2-삼각-08', 'compute', _c, '특수각의 값 · 해 찾기 · 주기 · 값의 합 · 구간의 최대 · 최소', 45, 'H2-TR-08-C', _t8Calc),
    stage('고2-삼각-08', 'compute2', _c, '치환한 최대 · 최소 · 그래프 읽기 · 대칭인 두 근 · sin과 cos 잇기', 60, 'H2-TR-08-D', _t8Deep),
  ],
);

// ── 09 탄젠트함수 y = tan x ──

const List<_Fact> _t9Facts = [
  ('함수 y = tan x의 주기는 2π이다.', false, 'tan(x + π) = tan x라서 주기는 π예요. 반 바퀴만 돌아도 동경의 기울기가 같아요.'),
  ('함수 y = tan x의 치역은 실수 전체의 집합이다.', true, '동경의 기울기는 어떤 실수도 될 수 있어요.'),
  ('함수 y = tan x의 정의역은 실수 전체의 집합이다.', false, 'x = nπ + {π/2} (n은 정수)에서는 cos x = 0이라 정의되지 않아요.'),
  ('함수 y = tan x의 그래프는 원점에 대하여 대칭이다.', true, 'tan(−x) = −tan x라서 원점에 대하여 대칭이에요.'),
  ('함수 y = tan x의 그래프의 점근선은 직선 x = nπ + {π/2} (n은 정수)이다.', true, 'cos x = 0인 곳에서 tan x가 정의되지 않고 그래프가 한없이 가까워져요.'),
  ('함수 y = tan x는 최댓값 1을 갖는다.', false, 'tan x는 한없이 커지므로 최댓값이 없어요.'),
  ('−{π/2} < x < {π/2}에서 함수 y = tan x는 x의 값이 커지면 y의 값도 커진다.', true, '한 가지 안에서는 늘 오르막이에요.'),
  ('함수 y = tan 2x의 주기는 π이다.', false, '주기는 {π/2}예요. tan의 주기 π를 |b| = 2로 나눠요.'),
  ('함수 y = tan x의 그래프는 점 (π, 0)을 지난다.', true, 'tan π = 0이라 지나요.'),
  ('함수 y = 3tan x의 주기는 π이다.', true, 'a는 세로로만 늘려요. 주기는 그대로 π예요.'),
  ('함수 y = tan x의 그래프의 점근선 중 하나는 직선 x = π이다.', false, 'x = π에서 tan π = 0이라 그래프가 지나가요. 점근선은 x = {π/2}, {3π/2}, …예요.'),
  ('함수 y = tan(x − {π/4})의 그래프의 점근선 중 하나는 직선 x = {π/2}이다.', false, 'x − {π/4} = {π/2}에서 x = {3π/4}예요. 점근선도 {π/4}만큼 옮겨 가요.'),
];

ElemProblem _tanValueOx(Random r) {
  while (true) {
    final k = _special(r);
    final v = trigRad('tan', k);
    if (v == null) continue;
    final truth = _coin(r);
    final wrongs = <Sv>[-v, Sv(fi(1), 3), Sv(Fr(1, 3), 3), Sv.i(1), Sv.i(-1)].where((w) => w != v).toList();
    final shown = truth ? v : pick(r, wrongs);
    return h1Ox('${fnOf('tan', piText(k))} = ${shown.text}이다.', truth,
        '${fnOf('tan', piText(k))} = {${fnOf('sin', piText(k))}/${fnOf('cos', piText(k))}}로 계산해요. ${fnOf('tan', piText(k))} = ${eyo(v.text)}.');
  }
}

ElemProblem _tanValueChoice(Random r) {
  while (true) {
    var k = _special(r);
    if (r.nextBool() && !k.isZero) k = -k;
    final v = trigRad('tan', k);
    if (v == null) continue;
    return _ascSv(r, '${fnOf('tan', piText(k))}의 값은?', v, [-v],
        'tan은 동경의 기울기, 곧 {sin/cos}예요. ${fnOf('tan', piText(k))} = ${eyo(v.text)}.'.replaceFirst('{sin/cos}', '{sin θ/cos θ}'));
  }
}

ElemProblem _tanPeriodOx(Random r) {
  final a = nz(r, -3, 3), b = nz(r, -4, 4), d = rnd(r, -2, 2);
  final p = _period('tan', b);
  final truth = _coin(r);
  final shown = truth ? p : pick(r, [Fr(2, b.abs()), fi(b.abs()), p * fi(2)].where((w) => w != p).toList());
  return h1Ox('함수 y = ${_fnText(a, 'tan', b, fi(0), d)}의 주기는 ${piText(shown)}이다.', truth, 'tan의 주기 π를 |b|로 나눠요. 주기는 ${_perWhy('tan', b)}.');
}

ElemProblem _asymOx(Random r) {
  final truth = _coin(r);
  final k = truth ? pick(r, [Fr(1, 2), Fr(3, 2), Fr(-1, 2), Fr(5, 2), Fr(-3, 2)]) : pick(r, [fi(0), fi(1), Fr(1, 4), fi(-1), fi(2), Fr(3, 4)]);
  return h1Ox('직선 x = ${een(piText(k))} 함수 y = tan x의 그래프의 점근선이다.', truth,
      '점근선은 cos x = 0인 x = nπ + {π/2} (n은 정수)예요. ${een(piText(k))} 그 꼴${truth ? '이에요' : '이 아니에요'}.');
}

ElemProblem _t9Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t9Facts),
      1 => _tanValueOx(r),
      2 => _tanValueChoice(r),
      3 => _tanPeriodOx(r),
      4 => _asymOx(r),
      _ => _fact(r, _t9Facts),
    };

ElemProblem _asymCount(Random r) {
  final b = rnd(r, 1, 5), k = rnd(r, 1, 3);
  final lim = fi(k);
  var cnt = 0;
  for (var n = 0; n < 100; n++) {
    final x = Fr(2 * n + 1, 2 * b);
    if (x > fi(0) && x < lim) cnt++;
  }
  final fx = b == 1 ? 'tan x' : 'tan ${b}x';
  return numQ('0 < x < ${piText(lim)}에서 함수 y = $fx의 그래프의 점근선의 개수는?', cnt,
      '${b == 1 ? 'x = {π/2} + nπ' : '${b}x = {π/2} + nπ, 곧 x = {π/${2 * b}} + {nπ/$b}'} (n은 정수)에서 점근선이 생겨요. 0 < x < ${piText(lim)}에 $cnt개 있어요.');
}

ElemProblem _asymFirst(Random r) {
  final c = pick(r, [Fr(1, 6), Fr(1, 4), Fr(1, 3), Fr(-1, 6), Fr(-1, 4), Fr(-1, 3)]);
  final ans = Fr(1, 2) + c;
  return _ascPi(r, '0 < x < π에서 함수 y = tan(${linArg(1, -c)})의 그래프의 점근선은 직선 x = k이다. k의 값은?', ans, [Fr(1, 2), Fr(1, 2) - c],
      '${linArg(1, -c)} = {π/2}에서 x = {π/2}${c.n > 0 ? ' + ${piText(c)}' : ' − ${piText(-c)}'} = ${eyo(piText(ans))}. 점근선도 그래프와 함께 옮겨 가요.');
}

ElemProblem _tanCoef(Random r) {
  final a = nz(r, -4, 4);
  final (k, v) = pick(r, [(Fr(1, 4), Sv.i(1)), (Fr(1, 3), Sv(fi(1), 3)), (Fr(1, 6), Sv(Fr(1, 3), 3)), (Fr(3, 4), Sv.i(-1)), (Fr(-1, 4), Sv.i(-1)), (Fr(-1, 3), -Sv(fi(1), 3))]);
  final ans = Sv.i(a) * v;
  return _ascSv(r, '함수 f(x) = ${coefFn(a, 'tan', 'x', 0)}에 대하여 f(${piText(k)})의 값은?', ans, [Sv.i(a), -ans],
      '${fnOf('tan', piText(k))} = ${eira(v.text)} f(${piText(k)}) = ${numText(a)} × ${v.text.startsWith('−') ? '(${v.text})' : v.text} = ${eyo(ans.text)}.');
}

ElemProblem _t9Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      return _tanValueChoice(r);
    case 1:
      final a = nz(r, -3, 3), b = nz(r, -6, 6), d = rnd(r, -2, 2);
      final c = pick(r, [fi(0), Fr(1, 2), Fr(-1, 3), Fr(1, 4)]);
      final p = _period('tan', b);
      return _ascPi(r, '함수 y = ${_fnText(a, 'tan', b, c, d)}의 주기는?', p, [Fr(2, b.abs()), fi(b.abs())], 'tan의 주기는 π이고 |b|로 나눠요. 주기는 ${_perWhy('tan', b)}.');
    case 2:
      return _asymFirst(r);
    default:
      return _tanCoef(r);
  }
}

ElemProblem _t9Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      return _asymCount(r);
    case 1:
      // y = a tan bx가 주기와 한 점으로 정해질 때 a + b.
      final a = nz(r, -4, 4), b = rnd(r, 1, 4);
      final x0 = Fr(1, 4 * b);
      final ans = a + b;
      return _sq(r, '함수 y = a tan bx의 주기가 ${piText(Fr(1, b))}이고 그래프가 점 ${eeul('(${piText(x0)}, ${numText(a)})')} 지날 때, a + b의 값은? (단, b > 0)',
          ans, '주기 {π/b} = ${eira(piText(Fr(1, b)))} b = ${eyo('$b')}. x = ${piText(x0)}이면 bx = {π/4}이고 tan {π/4} = 1이라 a = ${eyo(numText(a))}. 합은 ${eyo(numText(ans))}.');
    case 2:
      // −{π/2} < x < {π/2}에서 tan x = v의 해.
      final opts = [(Sv.i(1), Fr(1, 4)), (Sv(fi(1), 3), Fr(1, 3)), (Sv(Fr(1, 3), 3), Fr(1, 6)), (Sv.i(-1), Fr(-1, 4)), (-Sv(fi(1), 3), Fr(-1, 3)), (-Sv(Fr(1, 3), 3), Fr(-1, 6))];
      final (v, k) = pick(r, opts);
      final shift = r.nextBool();
      if (!shift) {
        return _ascPi(r, '−{π/2} < x < {π/2}에서 방정식 tan x = ${v.text}의 해는?', k, [-k, k + fi(1)], '이 범위의 한 가지에서 tan은 늘 오르막이라 해는 하나예요. ${fnOf('tan', piText(k))} = ${eira(v.text)} x = ${eyo(piText(k))}.');
      }
      final big = k + fi(1);
      return _ascPi(r, '{π/2} < x < {3π/2}에서 방정식 tan x = ${v.text}의 해는?', big, [k, -k + fi(1)], 'tan의 주기가 π라서 −{π/2} < x < {π/2}의 해 ${piText(k)}에 π를 더하면 돼요. x = ${eyo(piText(big))}.');
    default:
      // 0 ≤ x < 2π(또는 kπ)에서 y = tan x와 y = c의 교점의 개수.
      final n = rnd(r, 1, 4);
      final v = pick(r, [Sv.i(1), Sv(fi(1), 3), Sv.i(-1), Sv.i(2), Sv.i(-3), Sv(Fr(1, 3), 3)]);
      return numQ('0 ≤ x < ${piText(fi(n))}에서 함수 y = tan x의 그래프와 직선 y = ${v.text}의 교점의 개수는?', n,
          'tan의 한 가지(폭 π)는 모든 실수 값을 한 번씩 가져요. 0 ≤ x < ${piText(fi(n))}에는 폭 π짜리가 $n번 들어가 교점은 ${eyo('$n개')}.');
  }
}

final ElemTree _h2Trig9 = manuscriptTree(
  id: '고2-삼각-09',
  title: '탄젠트함수 y = tan x',
  codes: _codes3,
  summary: 'y = tan x는 동경의 기울기 {sin x/cos x}예요. cos x = 0인 x = nπ + {π/2} (n은 정수)에서 정의되지 않고 그 직선들이 점근선이에요. '
      '치역은 실수 전체, 주기는 π, 그래프는 원점에 대하여 대칭이고 y = a tan(bx + c) + d의 주기는 {π/|b|}예요.',
  legacy: const ['H-GEO-18', 'H-GEO-19', 'H-GEO-20', 'H-GEO-21'],
  stages: [
    stage('고2-삼각-09', 'check', _check, '개념 이해', 25, 'H2-TR-09-K', _t9Check),
    stage('고2-삼각-09', 'compute', _c, '특수각의 값 · 주기 · 점근선 · 함숫값', 40, 'H2-TR-09-C', _t9Calc),
    stage('고2-삼각-09', 'compute2', _c, '점근선의 개수 · 계수 정하기 · 방정식 · 교점의 개수', 55, 'H2-TR-09-D', _t9Deep),
  ],
);

// ── 10 삼각함수의 각의 변환 ──

const List<_Fact> _t10Facts = [
  ('모든 θ에 대하여 sin(π − θ) = sin θ이다.', true, '각 π − θ의 점은 θ의 점을 y축에 대하여 대칭이동한 점이라 y좌표가 같아요.'),
  ('모든 θ에 대하여 cos(π − θ) = cos θ이다.', false, 'y축 대칭이면 x좌표의 부호가 바뀌어 cos(π − θ) = −cos θ예요.'),
  ('모든 θ에 대하여 sin(π + θ) = −sin θ이다.', true, '반 바퀴 더 돌면 원점에 대하여 대칭인 점이라 두 좌표의 부호가 모두 바뀌어요.'),
  ('모든 θ에 대하여 tan(π + θ) = −tan θ이다.', false, '원점 대칭인 점은 기울기가 같아요. tan(π + θ) = tan θ예요.'),
  ('모든 θ에 대하여 sin({π/2} − θ) = cos θ이다.', true, '직각삼각형에서 한 예각의 sin은 다른 예각의 cos예요.'),
  ('모든 θ에 대하여 cos({π/2} + θ) = sin θ이다.', false, 'θ를 예각으로 보면 {π/2} + θ는 제2사분면이라 cos가 음수예요. cos({π/2} + θ) = −sin θ예요.'),
  ('{π/2}의 홀수배가 더해지거나 빠지면 sin은 cos로, cos는 sin으로 바뀐다.', true, '{π/2}, {3π/2}처럼 홀수배일 때 이름이 바뀌어요. π, 2π처럼 짝수배면 그대로예요.'),
  ('모든 θ에 대하여 cos(2π − θ) = −cos θ이다.', false, '2π − θ는 −θ와 같은 동경이라 cos(2π − θ) = cos(−θ) = cos θ예요.'),
  ('sin {7π/6}의 값은 −{1/2}이다.', true, '{7π/6} = π + {π/6}이라 sin {7π/6} = −sin {π/6} = −{1/2}이에요.'),
  ('cos {2π/3}의 값은 {1/2}이다.', false, '{2π/3} = π − {π/3}이라 cos {2π/3} = −cos {π/3} = −{1/2}이에요.'),
  ('tan {5π/4}의 값은 1이다.', true, '{5π/4} = π + {π/4}이고 tan의 주기가 π라서 tan {π/4} = 1이에요.'),
  ('sin {13π/6}의 값은 −{1/2}이다.', false, '{13π/6} = 2π + {π/6}이라 sin {13π/6} = sin {π/6} = {1/2}이에요.'),
];

/// 각 변환 표: (함수, 각 글, 결과 함수, 결과 부호).
const List<(String, String, String, int)> _transforms = [
  ('sin', '−θ', 'sin', -1),
  ('sin', 'π − θ', 'sin', 1),
  ('sin', 'π + θ', 'sin', -1),
  ('sin', '2π − θ', 'sin', -1),
  ('sin', '{π/2} − θ', 'cos', 1),
  ('sin', '{π/2} + θ', 'cos', 1),
  ('sin', '{3π/2} − θ', 'cos', -1),
  ('sin', '{3π/2} + θ', 'cos', -1),
  ('cos', '−θ', 'cos', 1),
  ('cos', 'π − θ', 'cos', -1),
  ('cos', 'π + θ', 'cos', -1),
  ('cos', '2π − θ', 'cos', 1),
  ('cos', '{π/2} − θ', 'sin', 1),
  ('cos', '{π/2} + θ', 'sin', -1),
  ('cos', '{3π/2} − θ', 'sin', -1),
  ('cos', '{3π/2} + θ', 'sin', 1),
  ('tan', '−θ', 'tan', -1),
  ('tan', 'π − θ', 'tan', -1),
  ('tan', 'π + θ', 'tan', 1),
  ('tan', '2π − θ', 'tan', -1),
];

String _signedFn(int s, String f) => '${s < 0 ? '−' : ''}$f θ';

String _transWhy(String f, String arg, String g, int s) =>
    'θ를 예각으로 보고 $arg의 동경이 있는 사분면에서 $f의 부호를 정해요. ${arg.contains('π/2') ? '{π/2}의 홀수배가 붙으면 sin ↔ cos로 바뀌어요. ' : ''}'
    '그래서 $f($arg) = ${eyo(_signedFn(s, g))}.';

ElemProblem _transformOx(Random r) {
  final (f, arg, g, s) = pick(r, _transforms);
  final truth = _coin(r);
  return h1Ox('$f($arg) = ${_signedFn(truth ? s : -s, g)}이다.', truth, _transWhy(f, arg, g, s));
}

ElemProblem _transformChoice(Random r) {
  final (f, arg, g, s) = pick(r, _transforms);
  final ans = _signedFn(s, g);
  final wrong = g == 'tan' ? [_signedFn(-s, 'tan'), 'sin θ', '−sin θ', 'cos θ'] : [...['sin θ', '−sin θ', 'cos θ', '−cos θ'].where((w) => w != ans), 'tan θ'];
  return h1Choice(r, '$f($arg)와 같은 것은?', ans, wrong,
      _transWhy(f, arg, g, s));
}

/// 큰 각(또는 음의 각)의 값: 2π 바깥 각을 특수각으로 줄인다.
ElemProblem _bigValue(Random r) {
  while (true) {
    final f = pick(r, kTrigNames);
    final base = _special(r);
    if (base.isZero) continue;
    final n = pick(r, const [1, 2, -1]);
    final k = base + fi(2 * n);
    final v = trigRad(f, k);
    if (v == null) continue;
    final other = f == 'cos' ? trigRad('sin', base) : trigRad('cos', base);
    return _ascSv(r, '${fnOf(f, piText(k))}의 값은?', v, [-v, ?other],
        '${piText(k)} = ${eyo(n > 0 ? '${piText(fi(2 * n))} + ${piText(base)}' : '−2π + ${piText(base)}')}. 한 바퀴씩 돌아도 같은 동경이라 ${fnOf(f, piText(k))} = ${fnOf(f, piText(base))} = ${eyo(v.text)}.');
  }
}

ElemProblem _t10Check(Random r, int i) => switch (i % 6) {
      0 => _fact(r, _t10Facts),
      1 => _transformOx(r),
      2 => _transformChoice(r),
      3 => _transformOx(r),
      4 => _fact(r, _t10Facts),
      _ => _bigValue(r),
    };

/// 두 변환 항의 합: 결과 (sin 계수, cos 계수).
String _combo(int cs, int cc) {
  String term(int k, String f) => k == 0 ? '' : '${k == 1 ? '' : (k == -1 ? '−' : numText(k))}$f θ';
  final a = term(cs, 'sin'), b = term(cc, 'cos');
  if (a.isEmpty && b.isEmpty) return '0';
  if (a.isEmpty) return b;
  if (b.isEmpty) return a;
  return b.startsWith('−') ? '$a − ${b.substring(1)}' : '$a + $b';
}

ElemProblem _transformSum(Random r) {
  final sc = _transforms.where((t) => t.$1 != 'tan').toList();
  while (true) {
    final t1 = pick(r, sc), t2 = pick(r, sc);
    if (t1 == t2) continue;
    var cs = 0, cc = 0;
    for (final t in [t1, t2]) {
      if (t.$3 == 'sin') cs += t.$4;
      if (t.$3 == 'cos') cc += t.$4;
    }
    final ans = _combo(cs, cc);
    final pool = <String>{
      for (var p = -2; p <= 2; p++)
        for (var q = -2; q <= 2; q++)
          if (p.abs() + q.abs() <= 2) _combo(p, q),
    }..remove(ans);
    final list = pool.toList()..shuffle(r);
    return h1Choice(r, '${t1.$1}(${t1.$2}) + ${t2.$1}(${t2.$2})를 간단히 한 것은?', ans, list,
        '${t1.$1}(${t1.$2}) = ${_signedFn(t1.$4, t1.$3)}, ${t2.$1}(${t2.$2}) = ${eira(_signedFn(t2.$4, t2.$3))} 더하면 ${eyo(ans)}.');
  }
}

/// 두 각의 값의 합(같은 근호끼리만).
ElemProblem _bigSum(Random r) {
  while (true) {
    final f1 = pick(r, const ['sin', 'cos']), f2 = pick(r, const ['sin', 'cos']);
    final d1 = pick(r, const [120, 135, 150, 210, 225, 240, 300, 315, 330]), d2 = pick(r, const [120, 135, 150, 210, 225, 240, 300, 315, 330]);
    if (f1 == f2 && d1 == d2) continue;
    final v1 = trigDeg(f1, d1)!, v2 = trigDeg(f2, d2)!;
    final s = v1.plus(v2);
    if (s == null) continue;
    return _ascSv(r, '${fnOf(f1, piText(toRad(d1)))} + ${fnOf(f2, piText(toRad(d2)))}의 값은?', s, [v1, v2],
        '${fnOf(f1, piText(toRad(d1)))} = ${v1.text}, ${fnOf(f2, piText(toRad(d2)))} = ${eira(v2.text)} 더하면 ${eyo(s.text)}.');
  }
}

ElemProblem _t10Calc(Random r, int i) => switch (i % 4) {
      0 => _transformSum(r),
      1 => _bigValue(r),
      2 => _bigSum(r),
      _ => _transformChoice(r),
    };

ElemProblem _t10Deep(Random r, int i) {
  switch (i % 3) {
    case 0:
      // sin²(d°) + … + sin²90° = (N + 1)/2, cos²… = (N − 1)/2, tan 곱 = 1.
      final d = pick(r, const [5, 6, 9, 10, 15, 18]);
      final n = 90 ~/ d;
      final kind = r.nextInt(3);
      if (kind == 2) {
        final m = 90 ~/ d - 1;
        return numQ('tan $d° × tan ${2 * d}° × … × tan ${m * d}°의 값은?', 1,
            'tan(90° − θ) = {1/tan θ}라서 tan θ × tan(90° − θ) = 1이에요. 양 끝에서부터 짝을 지으면 ${m.isOdd ? '가운데 tan 45° = 1이 남고 ' : ''}곱은 1이에요.');
      }
      final f = kind == 0 ? 'sin' : 'cos';
      final v = kind == 0 ? Fr(n + 1, 2) : Fr(n - 1, 2);
      return _frQ(r, '$f² $d° + $f² ${2 * d}° + … + $f² 90°의 값은?', v, [Fr(n, 2), v + fi(1), v - Fr(1, 2), fi(n)],
          'sin(90° − θ) = cos θ라서 $f²θ + $f²(90° − θ) = 1이에요. ${n - 1}개를 짝 지으면 ${Fr(n - 1, 2).text}이고, 마지막 $f² 90° = ${eira(kind == 0 ? '1' : '0')} 합은 ${eyo(v.text)}.');
    case 1:
      // sin θ = v일 때 변환 두 항의 값.
      final sc = _transforms.where((t) => t.$1 != 'tan' && t.$3 == 'sin').toList();
      final t1 = pick(r, sc), t2 = pick(r, sc);
      if (t1 == t2) return _t10Deep(r, i);
      final v = pick(r, [Fr(1, 3), Fr(2, 3), Fr(1, 4), Fr(3, 4), Fr(3, 5), Fr(4, 5), Fr(2, 5)]);
      final k = t1.$4 + t2.$4;
      final ans = fi(k) * v;
      return _frQ(r, 'sin θ = ${v.text}일 때, ${t1.$1}(${t1.$2}) + ${t2.$1}(${t2.$2})의 값은?', ans, [v, -v, v * fi(2), -(v * fi(2)), fi(0)],
          '${t1.$1}(${t1.$2}) = ${_signedFn(t1.$4, 'sin')}, ${t2.$1}(${t2.$2}) = ${eira(_signedFn(t2.$4, 'sin'))} 더하면 ${ego(_combo(k, 0))} sin θ = ${eeul(v.text)} 넣으면 ${eyo(ans.text)}.');
    default:
      return _bigSum(r);
  }
}

final ElemTree _h2Trig10 = manuscriptTree(
  id: '고2-삼각-10',
  title: '삼각함수의 각의 변환',
  codes: _codes3,
  summary: '2nπ + θ는 θ와 같은 동경, −θ · π ± θ · 2π − θ는 대칭인 점이라 부호만 정하면 돼요. {π/2} ± θ, {3π/2} ± θ처럼 {π/2}의 홀수배가 붙으면 sin ↔ cos로 바뀌어요. '
      'θ를 예각으로 보고 사분면의 부호를 붙여요.',
  stages: [
    stage('고2-삼각-10', 'check', _check, '개념 이해', 25, 'H2-TR-10-K', _t10Check),
    stage('고2-삼각-10', 'compute', _c, '변환 공식 · 큰 각의 값 · 두 값의 합', 45, 'H2-TR-10-C', _t10Calc),
    stage('고2-삼각-10', 'compute2', _c, '제곱의 합 · 곱 · 주어진 값으로 계산', 60, 'H2-TR-10-D', _t10Deep),
  ],
);

// ───────────────────────── 04 삼각방정식과 삼각부등식 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('방정식 sin x = k의 실근은 y = sin x의 그래프와 직선 y = k의 교점의 x좌표이다.', true, '교점에서 두 식의 y값이 같아요. 그래서 교점의 x좌표가 방정식의 실근이에요.'),
  ('방정식 sin x = 2는 실근을 갖지 않는다.', true, '−1 ≤ sin x ≤ 1이라 sin x = 2를 만족시키는 실수 x는 없어요.'),
  ('0 ≤ x < 2π에서 방정식 cos x = 1의 실근은 2개이다.', false, 'cos x = 1인 x는 0뿐이에요. 2π는 범위에 들어가지 않아요.'),
  ('0 ≤ x < 2π에서 방정식 tan x = 1의 실근은 2개이다.', true, 'tan의 주기가 π라서 x = {π/4}, {5π/4}, 두 개예요.'),
  ('0 ≤ x < 2π에서 방정식 sin x = {1/3}의 두 실근의 합은 π이다.', true, 'y = sin x의 그래프는 직선 x = {π/2}에 대하여 대칭이라 두 근의 합은 2 × {π/2} = π예요.'),
  ('0 ≤ x < 2π에서 방정식 cos x = −{1/4}의 두 실근의 합은 π이다.', false, 'y = cos x의 그래프는 직선 x = π에 대하여 대칭이라 두 근의 합은 2π예요.'),
  ('부등식 sin x > {1/2}의 해는 그래프 y = sin x가 직선 y = {1/2}보다 위쪽에 있는 x의 값의 범위이다.', true, 'sin x > {1/2}이라는 것은 그래프의 높이가 {1/2}보다 크다는 뜻이에요.'),
  ('0 ≤ x < 2π에서 부등식 cos x < 0의 해는 {π/2} < x < {3π/2}이다.', true, '단위원 위의 점의 x좌표가 음수인 범위, 곧 제2 · 제3사분면이에요.'),
  ('2sin²x + cos x − 1 = 0처럼 sin과 cos가 섞인 방정식은 sin²x = 1 − cos²x로 한 종류로 바꾸어 푼다.', true, '한 종류(cos x)로 바꾸면 cos x = t로 놓고 t에 대한 이차방정식으로 풀 수 있어요.'),
  ('sin x = t로 치환하면 t는 모든 실수 값을 가질 수 있다.', false, 't = sin x라서 −1 ≤ t ≤ 1이에요. 치환한 문자의 범위를 꼭 적어요.'),
  ('0 ≤ x < 2π에서 방정식 sin 2x = 0의 실근은 2개이다.', false, '2x = t로 놓으면 0 ≤ t < 4π에서 sin t = 0인 t는 0, π, 2π, 3π, 네 개라 실근도 4개예요.'),
  ('0 ≤ x < 2π에서 부등식 sin x ≥ −1의 해는 0 ≤ x < 2π이다.', true, 'sin x는 늘 −1 이상이라 범위 안의 모든 x가 해예요.'),
];

/// 0 ≤ x < 2π에서 f x = v의 해(π의 배수).
List<Fr> _sols(String f, Sv v) {
  final out = <Fr>[];
  for (var d = 0; d < 360; d += 15) {
    if (!isSpecialDeg(d)) continue;
    final w = trigDeg(f, d);
    if (w != null && w == v) out.add(toRad(d));
  }
  return out;
}

/// 「a f x + b = 0」 꼴 글(해가 v인 방정식).
String _eqText(String f, Sv v, [String x = 'x']) {
  final fx = '$f $x';
  if (v.isRational) {
    final c = v.c;
    if (c.isZero) return '$fx = 0';
    final head = c.d == 1 ? fx : '${c.d}$fx';
    final n = c.n.abs();
    return '$head ${c.n > 0 ? '−' : '+'} $n = 0';
  }
  final s = v.s, c = v.c;
  if (c.d == 1 && c.n.abs() == 1) return '$fx ${c.n > 0 ? '−' : '+'} √{$s} = 0';
  if (c.d == 2 && c.n.abs() == 1) return '2$fx ${c.n > 0 ? '−' : '+'} √{$s} = 0';
  if (c.d == s && c.n.abs() == 1) return '√{$s}$fx ${c.n > 0 ? '−' : '+'} 1 = 0';
  throw ArgumentError('방정식 꼴이 없어요: $v');
}

/// 방정식을 만들 수 있는 (f, v) 고르기(해가 있는 값).
(String, Sv) _eqPick(Random r) {
  while (true) {
    final f = pick(r, kTrigNames);
    final d = pick(r, [for (var d = 0; d < 360; d += 15) if (isSpecialDeg(d)) d]);
    final v = trigDeg(f, d);
    if (v == null) continue;
    try {
      _eqText(f, v);
    } on ArgumentError {
      continue;
    }
    return (f, v);
  }
}

String _solList(List<Fr> xs) => xs.map(piText).join(', ');

ElemProblem _solOx(Random r) {
  final (f, v) = _eqPick(r);
  final xs = _sols(f, v);
  final truth = _coin(r);
  var shown = xs;
  if (!truth) {
    final alt = [for (final k in kSpecialRad) if (!xs.contains(k)) k];
    final repl = pick(r, alt);
    shown = xs.length > 1 && r.nextBool() ? [xs.first] : [...xs.sublist(0, xs.length - 1), repl]
      ..sort((a, b) => a.compareTo(b));
  }
  return h1Ox('0 ≤ x < 2π에서 방정식 ${_eqText(f, v)}의 해는 x = ${_solList(shown)}이다.', truth,
      '$f x = ${eyo(v.text)}. 그래프 y = $f x와 직선 y = ${v.text}의 교점을 찾으면 x = ${eyo(_solList(xs))}');
}

ElemProblem _countOx(Random r) {
  final f = pick(r, const ['sin', 'cos']);
  final k = pick(r, [Fr(1, 3), Fr(-2, 5), Fr(3, 4), fi(1), fi(-1), fi(0), Fr(3, 2), fi(-2), Fr(-1, 5)]);
  final b = rnd(r, 1, 3);
  int count() {
    if (k > fi(1) || k < fi(-1)) return 0;
    final per = (k == fi(1) || k == fi(-1)) ? 1 : 2;
    return per * b;
  }

  final c = count();
  final truth = _coin(r);
  final shown = truth ? c : pick(r, [c + 1, c + 2, c - 1, c * 2].where((w) => w >= 0 && w != c).toList());
  final fx = b == 1 ? '$f x' : '$f ${b}x';
  return h1Ox('0 ≤ x < 2π에서 방정식 $fx = ${k.text}의 실근의 개수는 $shown이다.', truth,
      '${b == 1 ? '' : '${b}x = t로 놓으면 0 ≤ t < ${piText(fi(2 * b))}에서 '}그래프 y = $f ${b == 1 ? 'x' : 't'}와 직선 y = ${k.text}의 교점을 세요. ${k > fi(1) || k < fi(-1) ? '직선이 −1 ≤ y ≤ 1 밖에 있어 만나지 않아요' : '한 주기마다 ${(k == fi(1) || k == fi(-1)) ? '한' : '두'} 번씩 만나요'}. 그래서 $c개예요.');
}

ElemProblem _sumChoice(Random r) {
  final (f, v) = _eqPick(r);
  final xs = _sols(f, v);
  final s = xs.fold<Fr>(fi(0), (a, b) => a + b);
  if (s.isZero) return _sumChoice(r);
  return piChoice(r, '0 ≤ x < 2π에서 방정식 ${_eqText(f, v)}의 모든 해의 합은?', s, [s + Fr(1, 2), s - Fr(1, 3), xs.first],
      '$f x = ${eira(v.text)} x = ${eyo(_solList(xs))}. 더하면 ${eyo(piText(s))}');
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _solOx(r),
      2 => _countOx(r),
      3 => _fact(r, _t4Facts),
      _ => _sumChoice(r),
    };

/// 한 구간이 되는 부등식: (부등식 글, α, β, 닫힘 여부).
(String, Fr, Fr, bool)? _ineq(String f, Sv v, bool greater, bool strict) {
  // 0 ≤ x < 2π에서 해가 한 구간 (α, β)인 경우만.
  final xs = _sols(f, v);
  if (xs.length != 2) return null;
  final a = xs[0], b = xs[1];
  // 가운데 점에서 부등식이 성립해야 한 구간.
  final mid = (a + b) / fi(2);
  final mv = f == 'sin' ? sin(mid.n / mid.d * pi) : cos(mid.n / mid.d * pi);
  final ok = greater ? mv > v.v : mv < v.v;
  if (!ok) return null;
  final op = greater ? (strict ? '>' : '≥') : (strict ? '<' : '≤');
  return ('$f x $op ${v.text}', a, b, !strict);
}

ElemProblem _ineqQ(Random r) {
  while (true) {
    final f = pick(r, const ['sin', 'cos']);
    final d = pick(r, const [30, 45, 60, 120, 135, 150, 210, 225, 240, 300, 315, 330]);
    final v = trigDeg(f, d)!;
    final greater = r.nextBool(), strict = r.nextBool();
    final res = _ineq(f, v, greater, strict);
    if (res == null) continue;
    final (text, a, b, closed) = res;
    final rel = closed ? '≤' : '<';
    final askSum = r.nextBool();
    final ans = askSum ? a + b : b - a;
    return piChoice(r, '0 ≤ x < 2π에서 부등식 $text의 해가 α $rel x $rel β일 때, ${askSum ? 'α + β' : 'β − α'}의 값은?', ans, [askSum ? b - a : a + b, ans + Fr(1, 3)],
        '그래프 y = $f x가 직선 y = ${v.text}보다 ${greater ? '위쪽' : '아래쪽'}에 있는 범위를 읽어요. 교점은 x = ${ewa(piText(a))} ${eira(piText(b))} 해는 ${piText(a)} $rel x $rel ${eyo(piText(b))}. ${askSum ? 'α + β' : 'β − α'} = ${eyo(piText(ans))}');
  }
}

/// t의 이차식 계수: (q1 t − p1)(q2 t − p2).
(int, int, int) _quad(Fr t1, Fr t2) => (t1.d * t2.d, -(t1.d * t2.n + t2.d * t1.n), t1.n * t2.n);

/// 다항식 글(문자 [u]는 'sin x' 같은 함수 글, 제곱은 sin²x).
String _polyIn(int a, int b, int c, String f2, String f1, {String tail = ' = 0'}) {
  final parts = <String>[];
  void add(int k, String body) {
    if (k == 0) return;
    final mag = k.abs();
    final t = body.isEmpty ? '$mag' : '${mag == 1 ? '' : '$mag'}$body';
    if (parts.isEmpty) {
      parts.add(k < 0 ? '−$t' : t);
    } else {
      parts.add(k < 0 ? '− $t' : '+ $t');
    }
  }

  add(a, f2);
  add(b, f1);
  add(c, '');
  return '${parts.join(' ')}$tail';
}

/// 치환으로 푸는 이차 삼각방정식: 0 ≤ x < 2π에서 해의 개수 또는 합.
ElemProblem _quadEq(Random r, {bool sum = false}) {
  const ts = [(-1, 1), (-1, 2), (0, 1), (1, 2), (1, 1), (2, 1), (-2, 1), (3, 2), (-3, 2)];
  while (true) {
    final p1 = pick(r, ts), p2 = pick(r, ts);
    final t1 = Fr(p1.$1, p1.$2), t2 = Fr(p2.$1, p2.$2);
    if (t1 == t2) continue;
    final inR1 = t1 >= fi(-1) && t1 <= fi(1), inR2 = t2 >= fi(-1) && t2 <= fi(1);
    if (!inR1 && !inR2) continue;
    final useSin = r.nextBool();
    final f = useSin ? 'sin' : 'cos', g = useSin ? 'cos' : 'sin';
    final (qa, qb, qc) = _quad(t1, t2);
    // f에 대한 이차식 qa t² + qb t + qc를 qa f² = qa − qa g²로 바꾼다.
    final eq = _polyIn(-qa, qb, qa + qc, '$g²x', '$f x');
    final roots = [for (final t in [t1, t2]) if (t >= fi(-1) && t <= fi(1)) t];
    final xs = <Fr>[];
    for (final t in roots) {
      xs.addAll(_sols(f, Sv(t)));
    }
    xs.sort((a, b) => a.compareTo(b));
    final tList = [t1, t2].map((t) => t.text).join(' 또는 ');
    final why = '$g²x = 1 − $f²x를 넣으면 ${eyo(_polyIn(qa, qb, qc, '$f²x', '$f x'))}. $f x = t (−1 ≤ t ≤ 1)로 놓으면 t = ${eyo(tList)}. '
        '범위 안의 t는 ${eira(roots.map((t) => t.text).join(', '))} x = ${eyo(_solList(xs))}';
    if (sum) {
      final s = xs.fold<Fr>(fi(0), (a, b) => a + b);
      if (s.isZero) continue;
      return piChoice(r, '0 ≤ x < 2π에서 방정식 $eq의 모든 해의 합은?', s, [s + Fr(1, 2), s - Fr(1, 2), s + fi(1)], '$why. 합은 ${eyo(piText(s))}');
    }
    return numQ('0 ≤ x < 2π에서 방정식 $eq의 서로 다른 실근의 개수는?', xs.length, '$why. 모두 ${xs.length}개예요.');
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (f, v) = _eqPick(r);
      final b = rnd(r, 2, 4);
      final xs = _sols(f, v);
      final n = xs.length * b;
      return numQ('0 ≤ x < 2π에서 방정식 ${_eqText(f, v, '${b}x')}의 서로 다른 실근의 개수는?', n,
          '${b}x = t로 놓으면 0 ≤ t < ${eyo(piText(fi(2 * b)))}. $f t = ${ega(v.text)} 되는 t는 길이 2π마다 ${xs.length}개씩 있어요. 모두 $n개예요.');
    case 1:
      return _ineqQ(r);
    case 2:
      return _quadEq(r);
    default:
      return _sumChoice(r);
  }
}

/// 실근을 갖도록 하는 정수 k의 개수: 방정식 sin²x + p cos x + k = 0 (또는 cos²x + p sin x + k = 0).
ElemProblem _kCount(Random r) {
  final p = nz(r, -5, 5);
  final useCos = r.nextBool();
  final sq = useCos ? 'sin²x' : 'cos²x', lin = useCos ? 'cos x' : 'sin x';
  // k = −(1 − t² + pt) = t² − pt − 1, −1 ≤ t ≤ 1.
  Fr g(Fr t) => t * t - fi(p) * t - fi(1);
  final vt = Fr(p, 2);
  final cands = [fi(-1), fi(1), if (vt >= fi(-1) && vt <= fi(1)) vt];
  var lo = g(cands.first), hi = lo;
  for (final t in cands) {
    final v = g(t);
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  var cnt = 0;
  for (var k = -50; k <= 50; k++) {
    if (fi(k) >= lo && fi(k) <= hi) cnt++;
  }
  final pt = p == 1 ? ' + $lin' : (p == -1 ? ' − $lin' : (p > 0 ? ' + $p$lin' : ' − ${-p}$lin'));
  return numQ('x에 대한 방정식 $sq$pt + k = 0이 실근을 갖도록 하는 정수 k의 개수는?', cnt,
      '$lin = t (−1 ≤ t ≤ 1)로 놓으면 $sq = 1 − t²이라 k = t²${p == 1 ? ' − t' : (p == -1 ? ' + t' : (p > 0 ? ' − ${p}t' : ' + ${-p}t'))} − 1이에요. '
      '−1 ≤ t ≤ 1에서 이 식의 값의 범위는 ${lo.text} ≤ k ≤ ${eira(hi.text)} 정수 k는 $cnt개예요.');
}

/// 대칭성으로 근의 합: 0 ≤ x < 2π에서 sin bx = c (또는 cos bx = c), c는 특수각 값이 아닌 수.
ElemProblem _symSum(Random r) {
  final useSin = r.nextBool();
  final b = rnd(r, 1, 3);
  final c = pick(r, [Fr(1, 3), Fr(2, 5), Fr(3, 4), Fr(1, 4), Fr(-1, 3), Fr(-2, 5), Fr(-3, 4), Fr(-1, 4)]);
  final Fr s;
  if (useSin) {
    s = c > fi(0) ? fi(2 * b - 1) : fi(2 * b + 1);
  } else {
    s = fi(2 * b);
  }
  final fx = b == 1 ? (useSin ? 'sin x' : 'cos x') : (useSin ? 'sin ${b}x' : 'cos ${b}x');
  final axis = useSin ? (c > fi(0) ? '{π/2}' : '{3π/2}') : 'π';
  return piChoice(r, '0 ≤ x < 2π에서 방정식 $fx = ${c.text}의 모든 실근의 합은?', s, [s + fi(1), s - fi(1), fi(2 * b), fi(b)],
      '${b == 1 ? '' : '${b}x = t로 놓으면 0 ≤ t < ${eyo(piText(fi(2 * b)))}. '}y = ${useSin ? 'sin' : 'cos'} t의 그래프는 직선 t = $axis + 2nπ (n은 정수)에 대하여 대칭이에요. '
      '두 근씩 짝을 지어 더한 뒤 ${b == 1 ? '' : '${ero('$b')} 나누면 '}합은 ${eyo(piText(s))}');
}

/// 일차식 글: (2t − 1), (t + 2), (2t − 3).
String _fac(Fr t) => '(${t.d == 1 ? '' : '${t.d}'}t ${t.n >= 0 ? '−' : '+'} ${t.n.abs()})';

/// 치환한 부등식의 해의 길이: 0 ≤ x < 2π에서 해가 한 구간.
ElemProblem _quadIneq(Random r) {
  while (true) {
    final useCos = r.nextBool();
    final f = useCos ? 'cos' : 'sin', g = useCos ? 'sin' : 'cos';
    final v = Sv(pick(r, [Fr(1, 2), Fr(-1, 2)]));
    final t1 = v.c;
    final wantGreater = r.nextBool();
    final res = _ineq(f, v, wantGreater, false);
    if (res == null) continue;
    final (_, a, b, _) = res;
    // t ≥ v: (t − v)(t − t2) ≤ 0 (t2 > 1), t ≤ v: (t − v)(t − t2) ≤ 0 (t2 < −1).
    final t2 = pick(r, wantGreater ? [fi(2), fi(3), Fr(3, 2)] : [fi(-2), fi(-3), Fr(-3, 2)]);
    final m = rnd(r, 1, 2);
    final (qa0, qb0, qc0) = _quad(t1, t2);
    final qa = qa0 * m, qb = qb0 * m, qc = qc0 * m;
    final ineq = _polyIn(-qa, qb, qa + qc, '$g²x', '$f x', tail: ' ≤ 0');
    final ans = b - a;
    return piChoice(r, '0 ≤ x < 2π에서 부등식 $ineq의 해가 α ≤ x ≤ β일 때, β − α의 값은?', ans, [a + b, ans + Fr(1, 3), ans - Fr(1, 6)],
        '$g²x = 1 − $f²x를 넣으면 ${eyo(_polyIn(qa, qb, qc, '$f²x', '$f x', tail: ' ≤ 0'))}. $f x = t (−1 ≤ t ≤ 1)로 놓으면 ${m == 1 ? '' : '$m'}${_fac(t1)}${_fac(t2)} ≤ 0이에요. '
        '−1 ≤ t ≤ 1에서 ${_fac(t2)}${wantGreater ? ' < 0' : ' > 0'}이라 t ${wantGreater ? '≥' : '≤'} ${eyo(t1.text)}. 그래서 $f x ${wantGreater ? '≥' : '≤'} ${t1.text}, 해는 ${piText(a)} ≤ x ≤ ${eira(piText(b))} β − α = ${eyo(piText(ans))}');
  }
}

ElemProblem _t4Deep(Random r, int i) => switch (i % 4) {
      0 => _kCount(r),
      1 => _symSum(r),
      2 => _quadIneq(r),
      _ => _quadEq(r, sum: true),
    };

final ElemTree _h2Trig4 = manuscriptTree(
  id: '고2-삼각-04',
  title: '삼각방정식과 삼각부등식',
  codes: _codes4,
  summary: '방정식 sin x = k의 실근은 y = sin x의 그래프와 직선 y = k의 교점의 x좌표예요. 부등식은 그래프가 직선보다 위쪽 · 아래쪽에 있는 범위를 읽어요. '
      'sin²x = 1 − cos²x로 한 종류로 바꿔 t로 치환하고(−1 ≤ t ≤ 1), 근의 합은 그래프의 대칭축으로 짝을 지어 구해요.',
  stages: [
    stage('고2-삼각-04', 'check', _check, '개념 이해', 25, 'H2-TR-04-K', _t4Check),
    stage('고2-삼각-04', 'compute', _c, '실근의 개수 · 부등식의 해 · 치환한 방정식 · 해의 합', 45, 'H2-TR-04-C', _t4Calc),
    stage('고2-삼각-04', 'compute2', _c, '실근을 가질 조건 · 대칭성과 근의 합 · 치환한 부등식', 60, 'H2-TR-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 사인법칙과 코사인법칙 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('삼각형 ABC의 외접원의 반지름의 길이를 R라 하면 {a/sin A} = {b/sin B} = {c/sin C} = 2R이다.', true, '사인법칙이에요. 지름을 한 변으로 하는 직각삼각형을 그려 원주각의 성질로 보여요.'),
  ('삼각형 ABC에서 a : b : c = sin A : sin B : sin C이다.', true, '사인법칙에서 a = 2R sin A, b = 2R sin B, c = 2R sin C라서 비가 같아요.'),
  ('삼각형 ABC에서 a : b : c = A : B : C이다.', false, '변의 길이의 비는 각의 크기의 비가 아니라 사인값의 비와 같아요. 30°, 60°, 90°인 삼각형의 변의 비는 1 : √{3} : 2예요.'),
  ('삼각형 ABC에서 a² = b² + c² − 2bc cos A이다.', true, '코사인법칙이에요. A = 90°이면 cos A = 0이라 피타고라스 정리가 돼요.'),
  ('삼각형 ABC에서 cos A = {b² + c² − a²/2bc}이다.', true, '코사인법칙 a² = b² + c² − 2bc cos A를 cos A에 대하여 정리한 식이에요.'),
  ('삼각형 ABC에서 b² + c² < a²이면 A는 예각이다.', false, 'cos A = {b² + c² − a²/2bc} < 0이라 A는 둔각이에요.'),
  ('삼각형 ABC의 넓이는 {1/2}ab sin C이다.', true, '변 a를 밑변으로 보면 높이가 b sin C예요.'),
  ('두 변의 길이와 그 끼인각의 크기를 알면 나머지 한 변의 길이는 코사인법칙으로 구한다.', true, 'a² = b² + c² − 2bc cos A에 두 변 b, c와 끼인각 A를 넣으면 a가 나와요.'),
  ('세 변의 길이를 알면 세 각의 코사인값을 모두 구할 수 있다.', true, 'cos A = {b² + c² − a²/2bc}처럼 세 변만으로 계산돼요.'),
  ('한 변의 길이와 그 양 끝 각의 크기를 알면 사인법칙으로 나머지 두 변의 길이를 구한다.', true, '세 번째 각은 180°에서 빼서 구하고, 사인법칙으로 두 변을 구해요.'),
  ('삼각형 ABC에서 가장 긴 변의 대각이 가장 크다.', true, 'a = 2R sin A에서 a가 클수록 sin A가 크고, 삼각형의 각에서는 대각이 커요.'),
  ('삼각형 ABC에서 sin A = sin B이면 A = B이다.', true, 'a = 2R sin A, b = 2R sin B에서 a = b예요. 그래서 두 대각도 같아요.'),
  ('삼각형 ABC의 외접원의 반지름의 길이 R은 {a/sin A}이다.', false, '{a/sin A} = 2R라서 R = {a/2sin A}예요.'),
  ('삼각형 ABC에서 a² = b² + c² + 2bc cos A이다.', false, '코사인법칙은 a² = b² + c² − 2bc cos A예요. 빼는 항이에요.'),
  ('삼각형 ABC의 넓이는 {1/2}ab sin A이다.', false, '두 변 a, b의 끼인각은 C라서 넓이는 {1/2}ab sin C예요.'),
  ('삼각형 ABC의 외접원의 반지름의 길이를 R라 하면 sin A = {a/R}이다.', false, '{a/sin A} = 2R라서 sin A = {a/2R}예요.'),
  ('삼각형 ABC에서 b² + c² = a²이면 A = 60°이다.', false, 'cos A = {b² + c² − a²/2bc} = 0이라 A = 90°예요.'),
];

/// 특수각 사인 값(삼각형의 각, 도).
Sv _s(int d) => sinDeg(d);

/// 정수 변 삼각형 중 한 각이 60° 또는 120°인 것: (끼인 두 변 b, c, 마주 보는 변 a, 각).
final List<(int, int, int, int)> _intTri = () {
  final out = <(int, int, int, int)>[];
  for (var b = 1; b <= 16; b++) {
    for (var c = 1; c <= 16; c++) {
      for (final ang in const [60, 120]) {
        final a2 = ang == 60 ? b * b + c * c - b * c : b * b + c * c + b * c;
        final a = sqrt(a2).round();
        if (a * a == a2 && !(b == c && ang == 60)) out.add((b, c, a, ang));
      }
    }
  }
  return out;
}();

const List<int> _triAngles = [30, 45, 60, 90, 120, 135, 150];

/// 사인법칙: 두 각과 한 변 → 다른 변.
ElemProblem _sineSide(Random r) {
  while (true) {
    final a = pick(r, _triAngles), b = pick(r, _triAngles);
    if (a == b || a + b >= 180) continue;
    final m = rnd(r, 2, 8);
    final side = Sv(fi(m), pick(r, const [1, 2, 3]));
    final ans = side * _s(b) / _s(a);
    final c = 180 - a - b;
    return svChoice(r, '삼각형 ABC에서 A = $a°, B = $b°, a = ${side.text}일 때, b의 값은?', ans,
        '사인법칙 {a/sin A} = {b/sin B}에서 b = {a sin B/sin A} = ${frq('${side.text} × ${_s(b).text}', _s(a).text)} = ${eyo(ans.text)}',
        wrong: [side * _s(a) / _s(b), Sv(ans.c * fi(2), ans.s), Sv(ans.c, ans.s == 1 ? 2 : 1)],
        figure: triFigure(side.v, b.toDouble(), side.v * sin(c * pi / 180) / sin(a * pi / 180),
            sides: [('BC', side.text)], angles: [('BAC', '$a°'), ('ABC', '$b°')]));
  }
}

/// 사인법칙: 외접원의 반지름.
ElemProblem _circumR(Random r) {
  final a = pick(r, _triAngles);
  final m = rnd(r, 1, 6);
  final side = Sv(fi(2 * m), pick(r, const [1, 2, 3]));
  final rr = side / (Sv.i(2) * _s(a));
  if (rr.isRational && rr.c.isInt) {
    return numQ('삼각형 ABC에서 A = $a°, a = ${side.text}일 때, 삼각형 ABC의 외접원의 반지름의 길이는?', rr.c.n,
        '사인법칙에서 2R = {a/sin A} = ${eyo(frq(side.text, _s(a).text))}. 그래서 R = ${eyo(rr.text)}.');
  }
  return svChoice(r, '삼각형 ABC에서 A = $a°, a = ${side.text}일 때, 삼각형 ABC의 외접원의 반지름의 길이는?', rr,
      '사인법칙에서 2R = {a/sin A} = ${eyo(frq(side.text, _s(a).text))}. 그래서 R = ${eyo(rr.text)}.', wrong: [rr * Sv.i(2), side]);
}

/// 코사인법칙: 두 변과 끼인각 → 마주 보는 변.
ElemProblem _cosSide(Random r) {
  final b = rnd(r, 2, 9), c = rnd(r, 2, 9);
  final ang = pick(r, const [60, 120, 45, 135, 90, 150, 30]);
  // 45 · 135 · 30 · 150은 한 변에 근호를 붙여 a²이 정수가 되게 한다.
  late final Sv bs;
  late final int a2;
  switch (ang) {
    case 60 || 120 || 90:
      bs = Sv.i(b);
      a2 = b * b + c * c - (ang == 60 ? b * c : (ang == 120 ? -b * c : 0));
    case 45 || 135:
      bs = Sv(fi(b), 2);
      a2 = 2 * b * b + c * c - (ang == 45 ? 2 * b * c : -2 * b * c);
    default:
      bs = Sv(fi(b), 3);
      a2 = 3 * b * b + c * c - (ang == 30 ? 3 * b * c : -3 * b * c);
  }
  if (a2 <= 0) return _cosSide(r);
  final cosT = cosDeg(ang).text;
  return radChoice(r, '삼각형 ABC에서 b = ${bs.text}, c = $c, A = $ang°일 때, a의 값은?', a2, [a2 + 2 * b * c, (a2 - b * c).abs(), b * b + c * c],
      '코사인법칙 a² = b² + c² − 2bc cos A = ${bs.sq.text} + ${c * c} − 2 × ${bs.text} × $c × cos $ang°이고 cos $ang° = ${eira(cosT)} a² = ${eyo('$a2')}. 그래서 a = ${eyo(radLen(a2))}.',
      figure: _sasFigure(bs, c, ang));
}

/// 두 변과 끼인각 그림(A가 끼인각의 꼭짓점).
ElemGeoFigure _sasFigure(Sv b, int c, int ang, {String? bLabel, String? cLabel}) {
  // B를 원점, C를 x축 위에 두려면 ∠B와 BA가 필요하다: 세 변을 계산해 ∠B를 구한다.
  final bv = b.v, cv = c.toDouble();
  final av = sqrt(bv * bv + cv * cv - 2 * bv * cv * cos(ang * pi / 180));
  final cosB = (av * av + cv * cv - bv * bv) / (2 * av * cv);
  final angB = acos(cosB.clamp(-1.0, 1.0)) * 180 / pi;
  return triFigure(av, angB, cv, sides: [('AC', bLabel ?? b.text), ('AB', cLabel ?? '$c')], angles: [('BAC', '$ang°')]);
}

/// 세 변 → 코사인값 또는 각.
ElemProblem _cosFromSides(Random r) {
  if (r.nextBool()) {
    final (b, c, a, ang) = pick(r, _intTri);
    return numQ('삼각형 ABC에서 a = $a, b = $b, c = $c일 때, A의 크기는 몇 도인가?', ang,
        'cos A = {b² + c² − a²/2bc} = {${b * b} + ${c * c} − ${a * a}/${2 * b * c}} = ${eira(cosDeg(ang).text)} A = ${eyo('$ang°')}.',
        figure: _sssFigure(a, b, c));
  }
  while (true) {
    final a = rnd(r, 2, 12), b = rnd(r, 2, 12), c = rnd(r, 2, 12);
    if (a >= b + c || b >= a + c || c >= a + b) continue;
    final v = Fr(b * b + c * c - a * a, 2 * b * c);
    return frOrSigned(r, '삼각형 ABC에서 a = $a, b = $b, c = $c일 때, cos A의 값은?', v, [-v, Fr(a * a + b * b - c * c, 2 * a * b), v * fi(2), fi(1) - v],
        'cos A = {b² + c² − a²/2bc} = {${b * b} + ${c * c} − ${a * a}/${2 * b * c}} = ${eyo(v.text)}.');
  }
}

/// 세 변 그림.
ElemGeoFigure _sssFigure(int a, int b, int c) {
  final cosB = (a * a + c * c - b * b) / (2 * a * c);
  return triFigure(a.toDouble(), acos(cosB) * 180 / pi, c.toDouble(), sides: [('BC', '$a'), ('CA', '$b'), ('AB', '$c')]);
}

/// 넓이 {1/2}bc sin A.
ElemProblem _areaQ(Random r) {
  final b = rnd(r, 2, 10), c = rnd(r, 2, 10);
  final ang = pick(r, _triAngles);
  final v = Sv(Fr(b * c, 2)) * _s(ang);
  final why = '넓이는 {1/2}bc sin A = {1/2} × $b × $c × ${_s(ang).text} = ${eyo(v.text)}.';
  if (v.isRational && v.c.isInt) {
    return numQ('삼각형 ABC에서 b = $b, c = $c, A = $ang°일 때, 삼각형 ABC의 넓이는?', v.c.n, why, figure: _sasFigure(Sv.i(b), c, ang));
  }
  return svChoice(r, '삼각형 ABC에서 b = $b, c = $c, A = $ang°일 때, 삼각형 ABC의 넓이는?', v, why,
      wrong: [v * Sv.i(2), Sv(Fr(b * c, 2)), v / Sv.i(2)], figure: _sasFigure(Sv.i(b), c, ang));
}

ElemProblem _lawOx(Random r) {
  // 세 변과 각: a, b, c, A = 60° · 120°의 참 · 거짓.
  final (b, c, a, ang) = pick(r, _intTri);
  final truth = _coin(r);
  final shown = truth ? ang : (ang == 60 ? pick(r, const [30, 45, 120]) : pick(r, const [135, 150, 60]));
  return h1Ox('a = $a, b = $b, c = $c인 삼각형 ABC에서 A = $shown°이다.', truth,
      'cos A = {${b * b} + ${c * c} − ${a * a}/${2 * b * c}} = ${eira(cosDeg(ang).text)} A = ${eyo('$ang°')}.');
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _lawOx(r),
      2 => _fact(r, _t5Facts),
      3 => _sineSide(r),
      _ => _areaQ(r),
    };

ElemProblem _t5Calc(Random r, int i) => switch (i % 5) {
      0 => _sineSide(r),
      1 => _circumR(r),
      2 => _cosSide(r),
      3 => _cosFromSides(r),
      _ => _areaQ(r),
    };

/// 삼각형의 모양: (조건, 정답 보기, 풀이). 문자는 (a, b, c)를 돌려 쓴다.
/// 코사인법칙 꼴 {p² + q² − y²/2pq}(나머지 두 변은 알파벳 순).
String _cosLaw(String y) {
  final o = ['a', 'b', 'c']..remove(y);
  return '{${o[0]}² + ${o[1]}² − $y²/2${o[0]}${o[1]}}';
}

/// 두 변이 같다는 글(알파벳 순): a = b.
String _eqSides(String u, String v) => ([u, v]..sort()).join(' = ');

(String, String, String) _shape(Random r) {
  const perms = [
    ['a', 'b', 'c'],
    ['b', 'c', 'a'],
    ['c', 'a', 'b'],
    ['a', 'c', 'b'],
    ['b', 'a', 'c'],
    ['c', 'b', 'a'],
  ];
  final p = pick(r, perms);
  final x = p[0], y = p[1], z = p[2];
  final X = x.toUpperCase(), Y = y.toUpperCase(), Z = z.toUpperCase();
  final xy = _eqSides(x, y), yz = _eqSides(y, z);
  switch (r.nextInt(5)) {
    case 0:
      return ('$x sin $X = $y sin $Y', '$xy인 이등변삼각형이다.', '사인법칙 sin $X = {$x/2R}, sin $Y = {$y/2R}를 넣으면 {$x²/2R} = {$y²/2R}, 곧 ${eyo(xy)}');
    case 1:
      return ('sin²$X = sin²$Y + sin²$Z', '$X = 90°인 직각삼각형이다.', '양변에 (2R)²을 곱하면 $x² = $y² + $z²이라 $X = 90°예요');
    case 2:
      return ('$x cos $Y = $y cos $X', '$xy인 이등변삼각형이다.',
          '코사인법칙 cos $Y = ${_cosLaw(y)}, cos $X = ${_cosLaw(x)}을 넣어 정리하면 $x² = $y², 곧 ${eyo(xy)}');
    case 3:
      return ('$z = 2$x cos $Y', '$xy인 이등변삼각형이다.', 'cos $Y = ${_cosLaw(y)}을 넣으면 $z² = $x² + $z² − $y², 곧 ${eyo(xy)}');
    default:
      return ('sin $X = 2sin $Y cos $Z', '$yz인 이등변삼각형이다.',
          '사인법칙과 코사인법칙 cos $Z = ${_cosLaw(z)}을 넣으면 $x = 2$y × ${_cosLaw(z)}, 정리하면 $x² = $x² + $y² − $z², 곧 ${eyo(yz)}');
  }
}

ElemProblem _shapeQ(Random r) {
  final (cond, ans, why) = _shape(r);
  final pool = <String>{
    for (final s in const ['a = b', 'b = c', 'a = c']) '$s인 이등변삼각형이다.',
    for (final s in const ['A', 'B', 'C']) '$s = 90°인 직각삼각형이다.',
    '정삼각형이다.',
  }..remove(ans);
  // 같은 뜻의 다른 표기(c = a ↔ a = c)를 오답에서 뺀다.
  final norm = ans.replaceAllMapped(RegExp(r'^([abc]) = ([abc])'), (m) => ([m[1]!, m[2]!]..sort()).join(' = '));
  final list = [for (final w in pool) if (w.replaceAllMapped(RegExp(r'^([abc]) = ([abc])'), (m) => ([m[1]!, m[2]!]..sort()).join(' = ')) != norm) w]..shuffle(r);
  return h1Choice(r, '삼각형 ABC에서 $cond가 성립할 때, 삼각형 ABC는 어떤 삼각형인가?', ans, list, '$why.');
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      // sin A : sin B : sin C = a : b : c → 가장 큰 각.
      final (b, c, a, ang) = pick(r, _intTri);
      final g = gcd(gcd(a, b), c);
      final ra = a ~/ g, rb = b ~/ g, rc = c ~/ g;
      if (r.nextBool()) {
        return numQ('삼각형 ABC에서 sin A : sin B : sin C = $ra : $rb : $rc일 때, A의 크기는 몇 도인가?', ang,
            '사인법칙에서 a : b : c = $ra : $rb : ${eira('$rc')} a = ${ra}k, b = ${rb}k, c = ${rc}k (k > 0)로 놓아요. cos A = {${rb * rb} + ${rc * rc} − ${ra * ra}/${2 * rb * rc}} = ${eira(cosDeg(ang).text)} A = ${eyo('$ang°')}.'
                .replaceAll(' 1k', ' k'));
      }
      final v = Fr(ra * ra + rb * rb - rc * rc, 2 * ra * rb);
      return frOrSigned(r, '삼각형 ABC에서 sin A : sin B : sin C = $ra : $rb : $rc일 때, cos C의 값은?', v, [-v, cosDeg(ang).c, v * fi(2), fi(1) - v],
          '사인법칙에서 a : b : c = $ra : $rb : ${eira('$rc')} a = ${ra}k, b = ${rb}k, c = ${rc}k (k > 0)로 놓으면 cos C = {${ra * ra} + ${rb * rb} − ${rc * rc}/${2 * ra * rb}} = ${eyo(v.text)}.'
              .replaceAll(' 1k', ' k'));
    case 1:
      // 실생활: 호수 건너 두 지점 사이의 거리.
      final (b, c, a, ang) = pick(r, _intTri);
      final unit = pick(r, const [10, 20, 50, 100]);
      return numQ('호수의 양쪽에 있는 두 지점 B, C 사이의 거리를 구하려고 지점 A에서 측정하였더니 AB = ${c * unit} m, AC = ${b * unit} m, ∠BAC = $ang°였다. 두 지점 B, C 사이의 거리는 몇 m인가?', a * unit,
          '코사인법칙에서 BC² = ${c * unit}² + ${b * unit}² − 2 × ${c * unit} × ${b * unit} × cos $ang° = ${eyo('${a * a * unit * unit}')}. 그래서 BC = ${a * unit} m예요.',
          // 그림의 변 글자도 문제 글과 같은 실제 길이(m)로 단다(축척한 b, c를 그대로 쓰면 글과 그림이 어긋난다).
          figure: _sasFigure(Sv.i(b), c, ang, bLabel: '${b * unit} m', cLabel: '${c * unit} m'));
    case 2:
      // 세 변 → 넓이(√{3}이 붙는 꼴): 한 각이 60° · 120°.
      final (b, c, a, ang) = pick(r, _intTri);
      final v = Sv(Fr(b * c, 4), 3);
      return svChoice(r, '세 변의 길이가 $a, $b, $c인 삼각형의 넓이는?', v,
          '길이가 $a인 변의 대각을 θ라 하면 cos θ = {${b * b} + ${c * c} − ${a * a}/${2 * b * c}} = ${eyo(cosDeg(ang).text)}. sin θ = {√{3}/2}라서 넓이는 {1/2} × $b × $c × {√{3}/2} = ${eyo(v.text)}.',
          wrong: [v * Sv.i(2), Sv(Fr(b * c, 2), 3), Sv(Fr(b * c, 4))]);
    default:
      return _shapeQ(r);
  }
}

final ElemTree _h2Trig5 = manuscriptTree(
  id: '고2-삼각-05',
  title: '사인법칙과 코사인법칙',
  codes: _codes5,
  summary: '외접원의 반지름의 길이를 R라 하면 {a/sin A} = {b/sin B} = {c/sin C} = 2R(사인법칙)이고, a² = b² + c² − 2bc cos A(코사인법칙)예요. '
      '두 각과 한 변이면 사인법칙, 두 변과 끼인각 · 세 변이면 코사인법칙을 써요. 넓이는 {1/2}ab sin C예요.',
  stages: [
    stage('고2-삼각-05', 'check', _check, '개념 이해', 25, 'H2-TR-05-K', _t5Check),
    stage('고2-삼각-05', 'compute', _c, '사인법칙 · 외접원 · 코사인법칙 · 넓이', 45, 'H2-TR-05-C', _t5Calc),
    stage('고2-삼각-05', 'compute2', _c, '사인값의 비 · 실생활 거리 · 세 변과 넓이 · 삼각형의 모양', 60, 'H2-TR-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h2TrigApplied = appliedTree(
  id: '고2-삼각-응용',
  title: '삼각함수 응용',
  codes: _codesAll,
  summary: '호도법 · 삼각함수의 값 · 그래프 · 방정식과 부등식 · 사인법칙과 코사인법칙을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '삼각함수는 단위원 위를 도는 점의 좌표라서, 값 · 부호 · 주기 · 대칭이 모두 「원을 한 바퀴 도는 움직임」에서 나와요.',
  remember: '180° = π · l = rθ · S = {1/2}r²θ = {1/2}rl · sin²θ + cos²θ = 1 · tan θ = {sin θ/cos θ} · 주기 {2π/|b|} (tan은 {π/|b|}) · '
      '{a/sin A} = 2R · a² = b² + c² − 2bc cos A · 넓이 {1/2}ab sin C',
  core: '삼각함수의 값은 단위원 위의 점 (cos θ, sin θ)로 읽고, 방정식 · 부등식은 그래프와 직선의 교점으로 풀어요. '
      '삼각형에서는 두 각과 한 변이면 사인법칙, 두 변과 끼인각 · 세 변이면 코사인법칙이에요',
  typePrefix: 'H2-TRX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final d = pick(r, const [3, 4, 6, 12]);
        final n = rnd(r, 1, 2 * d - 1);
        if (gcd(n, d) != 1) return numQ('{□π/6} = 150°일 때, □ 안에 알맞은 자연수는?', 5, '150° = 150 × {π/180} = {5π/6}이라 □ = 5예요.');
        final deg = n * 180 ~/ d;
        return numQ('{□π/$d} = $deg°일 때, □ 안에 알맞은 자연수는?', n, '$deg° = $deg × {π/180} = ${eira(piText(Fr(n, d)))} □ = ${eyo('$n')}.');
      case 1:
        final f = pick(r, kTrigNames);
        final b = rnd(r, 1, 8);
        final p = _period(f, b);
        final a = rnd(r, 1, 4);
        return numQ('함수 y = ${a == 1 ? '' : '$a'}$f □x의 주기가 ${piText(p)}일 때, □ 안에 알맞은 자연수는?', b,
            '${f == 'tan' ? 'tan의 주기는 {π/□}예요' : '$f의 주기는 {2π/□}예요'}. 이 값이 ${eira(piText(p))} □ = ${eyo('$b')}.');
      default:
        while (true) {
          final rr = rnd(r, 2, 12);
          final k = _radAngle(r, ds: const [2, 3, 4, 6], maxK: 2);
          final area = k * fi(rr * rr) / fi(2);
          if (!area.isInt) continue;
          return numQ('반지름의 길이가 □이고 중심각의 크기가 ${piText(k)}인 부채꼴의 넓이가 ${piText(area)}일 때, □ 안에 알맞은 자연수는?', rr,
              'S = {1/2}r²θ에서 ${piText(area)} = {1/2} × □² × ${eira(piText(k))} □² = ${eyo('${rr * rr}')}. 그래서 □ = ${eyo('$rr')}.');
        }
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final f = pick(r, const ['sin', 'cos']);
        final a = rnd(r, 1, 5), b = rnd(r, -4, 4);
        return signedQ(r, '함수 y = a $f x + b의 최댓값이 ${numText(a + b)}, 최솟값이 ${numText(b - a)}일 때, ab의 값은? (단, a > 0)', a * b,
            'a + b = ${numText(a + b)}, −a + b = ${eira(numText(b - a))} a = $a, b = ${eyo(numText(b))}. ab = ${eyo(numText(a * b))}.');
      case 1:
        final (x, y, z) = pick(r, _triples);
        final p = Fr(x * y, z * z);
        final v = fi(1) + fi(2) * p;
        return frOrSigned(r, 'sin θ cos θ = ${p.text}일 때, (sin θ + cos θ)²의 값은?', v, [fi(1) - fi(2) * p, p * fi(2), v + fi(1), fi(1) - p],
            '(sin θ + cos θ)² = 1 + 2sin θ cos θ = 1 + 2 × ${p.text} = ${eyo(v.text)}.');
      default:
        // 코사인법칙을 거꾸로: a, b, A로 c 구하기.
        final (b, c, a, ang) = pick(r, _intTri.where((t) => t.$3 > t.$1).toList());
        return numQ('삼각형 ABC에서 a = $a, b = $b, A = $ang°일 때, c의 값은?', c,
            '코사인법칙 a² = b² + c² − 2bc cos A에서 ${a * a} = ${b * b} + c² ${ang == 60 ? '−' : '+'} ${b == 1 ? '' : '$b'}c, 곧 c² ${ang == 60 ? '−' : '+'} ${b == 1 ? '' : '$b'}c ${b * b - a * a >= 0 ? '+' : '−'} ${(b * b - a * a).abs()} = 0이에요. c > 0이라 c = ${eyo('$c')}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final rr = rnd(r, 2, 9);
        final k = pick(r, [Fr(1, 6), Fr(1, 4), Fr(1, 3), Fr(1, 2), Fr(2, 3), Fr(3, 4), Fr(5, 6)]);
        final l = k * fi(rr);
        final f = pick(r, const ['sin', 'cos']);
        final v = trigRad(f, k)!;
        return svChoice(r, '반지름의 길이가 $rr이고 호의 길이가 ${piText(l)}인 부채꼴의 중심각의 크기를 θ라 할 때, $f θ의 값은?', v,
            'l = rθ에서 θ = {l/r} = ${eyo(piText(k))}. $f ${piText(k)} = ${eyo(v.text)}.');
      case 1:
        final (a, b, c) = pick(r, _triples);
        final q = pick(r, const [2, 4]);
        final sv = Fr(q == 2 ? b : -b, c), cv = Fr(q == 2 ? -a : a, c);
        final tv = sv / cv;
        final v = sv + cv;
        return frOrSigned(r, 'θ가 ${quadName(q)}의 각이고 tan θ = ${tv.text}일 때, sin θ + cos θ의 값은?', v, [-v, sv - cv, tv, sv],
            '1 + tan²θ = {1/cos²θ}에서 cos²θ = ${eyo((cv * cv).text)}. ${quadName(q)}에서 cos θ ${q == 2 ? '< 0' : '> 0'}이라 cos θ = ${cv.text}, sin θ = tan θ × cos θ = ${eyo(sv.text)}. 합은 ${eyo(v.text)}.');
      default:
        final a = rnd(r, 1, 3) * 2, d = rnd(r, -2, 2);
        final half = pick(r, const [1, -1]);
        final k = d + half * a ~/ 2;
        final xs = _sols('sin', Sv(Fr(half, 2)));
        final s = xs.fold<Fr>(fi(0), (p, q) => p + q);
        return piChoice(r, '0 ≤ x < 2π에서 함수 y = ${coefFn(a, 'sin', 'x', d)}의 그래프와 직선 y = ${numText(k)}의 교점의 x좌표의 합은?', s, [s + fi(1), s - Fr(1, 2), xs.first],
            '${coefFn(a, 'sin', 'x', d)} = ${numText(k)}에서 sin x = ${eyo(Fr(half, 2).text)}. x = ${eira(_solList(xs))} 합은 ${eyo(piText(s))}');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b, c) = pick(r, _triples);
        final x = a * (r.nextBool() ? 1 : -1), y = b * (r.nextBool() ? 1 : -1);
        final sn = Fr(y, c), cs = Fr(x, c);
        final v = sn - cs;
        return frOrSigned(r, '원점 O와 점 P(${numText(x)}, ${numText(y)})에 대하여 동경 OP가 나타내는 각의 크기를 θ라 할 때, sin(π − θ) + cos(π + θ)의 값은?', v, [sn + cs, -v, cs - sn, sn],
            '먼저 OP = ${eira('$c')} sin θ = ${sn.text}, cos θ = ${eyo(cs.text)}. 그다음 sin(π − θ) = sin θ, cos(π + θ) = −cos θ라서 sin θ − cos θ = ${eyo(v.text)}.');
      case 1:
        final a = pick(r, const [30, 45, 60]), b = pick(r, const [30, 45, 60, 90]);
        if (a + b >= 180 || a == b) return numQ('삼각형 ABC에서 A = 30°, B = 90°, a = 4일 때, b의 값은?', 8, '사인법칙에서 b = 4 × 1 ÷ {1/2} = 8이에요.');
        final side = Sv.i(rnd(r, 1, 4) * 2);
        final bs = side * _s(b) / _s(a);
        final rr = side / (Sv.i(2) * _s(a));
        final v = rr * rr;
        return frOrSigned(r, '삼각형 ABC에서 A = $a°, B = $b°, a = ${side.text}일 때, 외접원의 반지름의 길이를 R라 하자. R²의 값은?', v.c, [v.c * fi(2), v.c / fi(2), v.c + fi(1)],
            '먼저 사인법칙에서 2R = {a/sin A} = ${frq(side.text, _s(a).text)}, R = ${eyo(rr.text)}. 그다음 R² = ${eyo(v.text)}. (참고로 b = ${bs.text}예요.)'.replaceAll(' (참고로 b = ${bs.text}예요.)', ''));
      default:
        final k = pick(r, [Fr(1, 6), Fr(1, 4), Fr(1, 3)]);
        final f = pick(r, const ['sin', 'cos']);
        final v = trigRad(f, k)!;
        final tv = trigRad('tan', k)!;
        return svChoice(r, '0 < x < {π/2}에서 ${eeul(_eqText(f, v))} 만족시키는 x에 대하여 tan(π + x)의 값은?', tv,
            '먼저 $f x = ${eira(v.text)} x = ${eyo(piText(k))}. 그다음 tan(π + x) = tan x = ${eyo(tv.text)}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        return _valueChoice(r);
      case 1:
        final f = pick(r, kTrigNames);
        final b = rnd(r, 1, 6);
        final p = _period(f, b);
        final fx = b == 1 ? '$f x' : '$f ${b}x';
        return piChoice(r, '함수 y = $fx의 주기는?', p, [f == 'tan' ? Fr(2, b) : Fr(1, b)], '주기는 {${f == 'tan' ? 'π' : '2π'}/$b} = ${eyo(piText(p))}');
      default:
        return _toRadChoice(r);
    }
  },
);

/// 고2 1학기 「대수」 2단원 「삼각함수」.
final ElemUnit unitH2Trig = ElemUnit(
  id: 'h2-trig',
  grade: 11,
  term: 1,
  title: '삼각함수',
  achievementCodes: _codesAll,
  trees: [_h2Trig1, _h2Trig2, _h2Trig6, _h2Trig7, _h2Trig8, _h2Trig9, _h2Trig10, _h2Trig4, _h2Trig5],
  applied: _h2TrigApplied,
);
