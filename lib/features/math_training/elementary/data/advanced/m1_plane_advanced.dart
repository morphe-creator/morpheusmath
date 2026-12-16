/// 중1 「평면도형과 입체도형」(대단원 `m1-plane`, 저장 기준 `중1-평면-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 다각형의 대각선, 내각 · 외각, 부채꼴의 호와 넓이, 〈보기〉(다각형 · 원), 풀이 비교(대각선 세기).
/// - Lv 3 심화: 다면체의 면 · 모서리 · 꼭짓점, 부채꼴 띠와 중심각, 기둥 · 뿔 · 구의 겉넓이와 부피, 〈보기〉(입체도형), 풀이 비교(내각의 합).
/// - Lv 4 최상위: 내각과 외각의 비, 호의 길이 · 원뿔의 전개도, 회전체의 부피, 〈보기〉(정다면체), 풀이 비교(원뿔의 전개도).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_plane_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

int _diag(int n) => n * (n - 3) ~/ 2;

/// kπ 글.
String _pi(Q q) => q == (1, 1) ? 'π' : '${qs(q)}π';

const Map<int, String> _polyName = {3: '삼각형', 4: '사각형', 5: '오각형', 6: '육각형', 7: '칠각형', 8: '팔각형', 9: '구각형', 10: '십각형', 11: '십일각형', 12: '십이각형', 15: '십오각형', 18: '십팔각형', 20: '이십각형'};
String _pn(int n) => _polyName[n] ?? '$n각형';

/// π 계수 정답과 그럴듯한 오답으로 5지선다.
ElemAdvancedItem _piChoice(Random r, String prompt, Q ans, List<Q> wrong, String explanation) {
  final ws = <String>{};
  for (final w in wrong) {
    if (w.$1 > 0 && !qeq(w, ans)) ws.add(_pi(w));
  }
  var k = 1;
  while (ws.length < 4) {
    final c = qadd(ans, qn(k * (k.isEven ? 1 : -1) * max(1, ans.$1 ~/ (ans.$2 * 6)), 1));
    if (c.$1 > 0 && !qeq(c, ans)) ws.add(_pi(c));
    k++;
  }
  return m1Choice(r, prompt, _pi(ans), ws.take(4), explanation);
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Diag(Random r) {
  final n = rnd(r, 5, 20);
  switch (rnd(r, 0, 2)) {
    case 0:
      return m1Num('한 꼭짓점에서 그을 수 있는 대각선의 개수가 ${n - 3}개인 다각형의 대각선의 개수는?', _diag(n),
          trig('n각형의 한 꼭짓점에서는 (n − 3)개의 대각선을 그을 수 있으니 n = ${yo(n)}. 대각선은 {$n × ${n - 3}/2} = ${_diag(n)}개예요.', '한 꼭짓점에서 n − 3개, 전체는 {n(n − 3)/2}개예요.', '한 꼭짓점에서 자신과 이웃한 두 꼭짓점을 빼면 n − 3개를 긋고, 모든 대각선은 양 끝에서 두 번 세어지니 2로 나눠요.'));
    case 1:
      return m1Num('대각선의 개수가 ${_diag(n)}개인 다각형의 꼭짓점의 개수는?', n,
          trig('{n(n − 3)/2} = ${_diag(n)}에서 n(n − 3) = ${2 * _diag(n)} = $n × ${n - 3}이라 n = ${yo(n)}.', '대각선 수에 2를 곱하고 차가 3인 두 수의 곱으로 나타내요.', '한 꼭짓점에서 n − 3개씩 그으면 대각선 하나가 양 끝에서 두 번 세어져서 {n(n − 3)/2}개예요. 그래서 2를 곱한 n(n − 3)은 차가 3인 두 자연수의 곱이에요.'));
    default:
      return m1Num('한 꼭짓점에서 대각선을 모두 그었을 때 생기는 삼각형의 개수가 ${n - 2}개인 다각형의 대각선의 개수는?', _diag(n),
          trig('n각형의 한 꼭짓점에서 대각선을 그으면 (n − 2)개의 삼각형이 생기니 n = ${yo(n)}. 대각선은 {$n × ${n - 3}/2} = ${_diag(n)}개예요.', '삼각형 n − 2개, 대각선 n − 3개 — 꼭짓점 수와의 관계를 함께 기억해요.', '한 꼭짓점에서 n − 3개의 대각선을 그으면 다각형이 n − 2개의 삼각형으로 나뉘어요.'));
  }
}

const List<int> _regN = [3, 4, 5, 6, 8, 9, 10, 12, 15, 18, 20];

ElemAdvancedItem _lv2Angle(Random r) {
  final n = pick(r, _regN);
  final inner = 180 * (n - 2) ~/ n, outer = 360 ~/ n;
  switch (rnd(r, 0, 2)) {
    case 0:
      return m1Num('한 내각의 크기가 $inner°인 정다각형의 대각선의 개수는?', _diag(n),
          trig('한 외각은 180° − $inner° = $outer°이고 외각의 합은 360°라 꼭짓점은 360 ÷ $outer = $n개예요. 대각선은 {$n × ${n - 3}/2} = ${_diag(n)}개예요.', '정다각형은 외각으로 꼭짓점 수를 구하는 게 가장 빨라요.', '정다각형은 외각이 모두 같고 외각의 합이 360°라서, 360° ÷ (한 외각)이 꼭짓점의 개수예요.'));
    case 1:
      final m = rnd(r, 5, 20);
      return m1Num('내각의 크기의 합이 ${180 * (m - 2)}°인 다각형의 한 꼭짓점에서 그을 수 있는 대각선의 개수는?', m - 3,
          trig('180° × (n − 2) = ${180 * (m - 2)}°에서 n = $m이라 ${yo(_pn(m))}. 한 꼭짓점에서 그을 수 있는 대각선은 $m − 3 = ${m - 3}개예요.', 'n각형의 내각의 합은 180° × (n − 2)예요.', '한 꼭짓점에서 대각선을 그으면 삼각형 n − 2개로 나뉘고 삼각형 하나의 내각의 합이 180°예요.'));
    default:
      return m1Num('한 외각의 크기가 $outer°인 정다각형의 한 내각의 크기는 몇 도인가?', inner,
          trig('한 꼭짓점에서 내각과 외각의 합은 180°라 한 내각은 180° − $outer° = $inner°예요.', '내각 + 외각 = 180°예요.', '내각과 외각은 한 직선을 이루니 합이 180°예요.'));
  }
}

ElemAdvancedItem _lv2Sector(Random r) {
  final rad = rnd(r, 2, 12);
  final th = pick<int>(r, const [30, 45, 60, 72, 90, 120, 135, 150, 216, 240, 270]);
  final arc = qn(2 * rad * th, 360), area = qn(rad * rad * th, 360);
  switch (rnd(r, 0, 2)) {
    case 0:
      return _piChoice(r, '반지름의 길이가 $rad cm이고 중심각의 크기가 $th°인 부채꼴의 호의 길이는?', arc, [qmul(arc, qn(2)), qn(rad * th, 360), qmul(arc, qn(1, 2)), area],
          trig('호의 길이는 2π × $rad × ${qs(qn(th, 360))} = ${yo(_pi(arc))}.', '부채꼴은 원의 {중심각/360}만큼이에요.', '중심각이 커지는 만큼 호와 넓이도 같은 비율로 커져서, 원 전체에 {(중심각)/360}을 곱해요.'));
    case 1:
      return _piChoice(r, '반지름의 길이가 $rad cm이고 중심각의 크기가 $th°인 부채꼴의 넓이는?', area, [qmul(area, qn(2)), arc, qmul(area, qn(1, 2)), qn(rad * rad)],
          trig('넓이는 π × $rad² × ${qs(qn(th, 360))} = ${yo(_pi(area))}.', '부채꼴은 원의 {중심각/360}만큼이에요.', '중심각이 커지는 만큼 호와 넓이도 같은 비율로 커져서, 원 전체에 {(중심각)/360}을 곱해요.'));
    default:
      final l = rnd(r, 1, 8) * 2, rr = rnd(r, 2, 10);
      final s = l * rr ~/ 2;
      return m1Num('호의 길이가 ${_pi(qn(l))} cm이고 넓이가 ${_pi(qn(s))} cm²인 부채꼴의 반지름의 길이는 몇 cm인가?', rr,
          trig('부채꼴의 넓이는 {1/2} × (반지름) × (호의 길이)예요. {1/2} × r × ${_pi(qn(l))} = ${_pi(qn(s))}에서 r = ${yo(rr)}.', '중심각을 몰라도 넓이 = {1/2}rl로 바로 풀 수 있어요.', '부채꼴을 아주 잘게 나누면 높이가 r, 밑변을 모두 더하면 l인 삼각형들이 되어 넓이가 {1/2}rl이에요.'));
  }
}

const List<String> _pT = [
  '정다각형은 모든 변의 길이와 모든 내각의 크기가 같은 다각형이다.',
  '다각형의 외각의 크기의 합은 항상 360°이다.',
  '삼각형의 한 외각의 크기는 그와 이웃하지 않는 두 내각의 크기의 합과 같다.',
  '한 원에서 부채꼴의 넓이는 중심각의 크기에 정비례한다.',
  '한 원에서 호의 길이는 중심각의 크기에 정비례한다.',
  '반원은 활꼴이면서 부채꼴이다.',
];
const List<String> _pF = [
  '모든 변의 길이가 같은 다각형은 정다각형이다.',
  '모든 내각의 크기가 같은 다각형은 정다각형이다.',
  '한 원에서 현의 길이는 중심각의 크기에 정비례한다.',
  '다각형의 내각의 크기의 합은 항상 360°이다.',
  '한 원에서 중심각의 크기가 2배가 되면 현의 길이도 2배가 된다.',
  '변의 개수가 많은 다각형일수록 외각의 크기의 합이 크다.',
];

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) => (text: pick(r, t ? _pT.sublist(0, 3) : _pF.sublist(0, 2) + [_pF[3], _pF[5]]), truth: t,
        why: t ? '다각형의 정의와 내각 · 외각의 성질이에요.' : '정다각형은 변의 길이와 내각의 크기가 모두 같아야 하고, 외각의 합은 360°로 일정해요.'),
    (t) => (text: pick(r, t ? _pT.sublist(3) : [_pF[2], _pF[4]]), truth: t, why: t ? '부채꼴의 호의 길이와 넓이는 중심각에 정비례해요.' : '현의 길이는 중심각에 정비례하지 않아요.'),
    (t) {
      final n = rnd(r, 5, 15), v = t ? _diag(n) : _diag(n) + pick<int>(r, const [-2, -1, 1, 2, 3]);
      return (text: '${_pn(n)}의 대각선의 개수는 $v개이다.', truth: t, why: '${_pn(n)}의 대각선은 {$n × ${n - 3}/2} = ${_diag(n)}개예요.');
    },
    (t) {
      final n = pick(r, _regN), v = t ? 180 * (n - 2) ~/ n : 180 * (n - 2) ~/ n + pick<int>(r, const [-20, -10, 10, 20]);
      return (text: '정${_pn(n)}의 한 내각의 크기는 $v°이다.', truth: t, why: '정${_pn(n)}의 한 내각은 180° − 360° ÷ $n = ${180 * (n - 2) ~/ n}°예요.');
    },
  ];
  return m1Hap('다각형과 원에 대하여', m1HapStmts(r, makers), '「항상」, 「모든」이 붙은 문장은 반례 하나만 찾으면 거짓이에요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final n = rnd(r, 6, 20);
  final ans = _diag(n);
  final good1 = '한 꼭짓점에서 ${n - 3}개의 대각선을 그을 수 있고 각 대각선은 두 번씩 세어지므로 {$n × ${n - 3}/2} = $ans개이다. 따라서 답은 $ans이다.';
  final good2 = '두 꼭짓점을 잇는 선분 {$n × ${n - 1}/2}개에서 변 $n개를 빼면 $ans개이다. 따라서 답은 $ans이다.';
  final bad = '한 꼭짓점에서 ${n - 3}개의 대각선을 그을 수 있으므로 $n × ${n - 3} = ${2 * ans}개이다. 따라서 답은 ${2 * ans}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('${_pn(n)}의 대각선의 개수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $ans개예요.' : '대각선 AB와 BA는 같은 대각선이라 2로 나눠야 해요. 바른 답은 $ans개예요.', '꼭짓점마다 센 것은 두 번씩 세어진다는 점을 잊지 않아요.', '모서리나 대각선은 양 끝 꼭짓점에서 한 번씩 세어지니 2로 나눠야 해요.'));
}

ElemAdvancedItem m1PlaneLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Diag(r),
      1 => _lv2Angle(r),
      2 => _lv2Sector(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// (이름 접미, 면, 모서리, 꼭짓점).
(int, int, int) _solid(int kind, int n) => switch (kind) {
      0 => (n + 2, 3 * n, 2 * n), // 각기둥
      1 => (n + 1, 2 * n, n + 1), // 각뿔
      _ => (n + 2, 3 * n, 2 * n), // 각뿔대
    };
const List<String> _solidSuffix = ['각기둥', '각뿔', '각뿔대'];
const List<String> _partName = ['면', '모서리', '꼭짓점'];

ElemAdvancedItem _lv3Poly(Random r) {
  final kind = rnd(r, 0, 2), n = rnd(r, 3, 12);
  final s = _solid(kind, n);
  final vals = [s.$1, s.$2, s.$3];
  final given = rnd(r, 0, 2), ask = retry(() => rnd(r, 0, 2), (int v) => v != given);
  final name = '${_pn(n).replaceAll('형', '')}${_solidSuffix[kind].substring(1)}';
  final rel = ['면은 ${['n + 2', 'n + 1', 'n + 2'][kind]}개', '모서리는 ${['3n', '2n', '3n'][kind]}개', '꼭짓점은 ${['2n', 'n + 1', '2n'][kind]}개'];
  return m1Num('${_partName[given]}의 개수가 ${vals[given]}개인 ${_solidSuffix[kind]}의 ${_partName[ask]}의 개수는?', vals[ask],
      trig('n${_solidSuffix[kind]}의 ${yo(rel.join(', '))}. ${m1I(_partName[given])} ${vals[given]}개이니 n = $n인 $name이고 ${_partName[ask]}의 개수는 ${yo(vals[ask])}.',
          '밑면이 n각형인 입체도형은 n부터 구한 뒤 나머지를 계산해요.', '각기둥, 각뿔, 각뿔대의 면, 모서리, 꼭짓점의 개수는 모두 밑면의 변의 수 n으로 정해져요.'));
}

ElemAdvancedItem _lv3Sector(Random r) {
  if (r.nextBool()) {
    final big = rnd(r, 4, 14), small = rnd(r, 2, big - 1);
    final th = pick<int>(r, const [30, 45, 60, 90, 120, 135, 150, 180, 240, 270]);
    final ans = qn((big * big - small * small) * th, 360);
    return _piChoice(r, '중심이 같고 반지름의 길이가 각각 $big cm, $small cm인 두 부채꼴의 중심각의 크기가 모두 $th°이다. 큰 부채꼴에서 작은 부채꼴을 뺀 부분의 넓이는?', ans,
        [qn((big - small) * (big - small) * th, 360), qn(big * big * th, 360), qmul(ans, qn(2)), qn((big * big + small * small) * th, 360)],
        trig('π × $big² × ${qs(qn(th, 360))} − π × $small² × ${qs(qn(th, 360))} = π × ${big * big - small * small} × ${qs(qn(th, 360))} = ${yo(_pi(ans))}.', '같은 중심각이면 넓이 차는 (R² − r²)만 계산하면 돼요.', '중심각이 같으면 두 부채꼴에 같은 비율 {(중심각)/360}이 곱해지니 공통으로 묶어 π(R² − r²)만 계산해요.'));
  }
  final rad = rnd(r, 2, 12);
  final th = pick<int>(r, const [30, 40, 45, 60, 72, 80, 90, 100, 120, 135, 144, 150, 160, 200, 225, 240, 270, 300]);
  final area = qn(rad * rad * th, 360);
  if (!qisInt(area)) return _lv3Sector(r);
  return m1Num('반지름의 길이가 $rad cm이고 넓이가 ${_pi(area)} cm²인 부채꼴의 중심각의 크기는 몇 도인가?', th,
      trig('π × $rad² × {x/360} = ${_pi(area)}에서 {x/360} = ${qs(qn(area.$1, rad * rad))}에서 x = ${yo(th)}.', '부채꼴의 넓이 = π r² × {중심각/360}에 넣어 거꾸로 풀어요.', '부채꼴의 넓이 공식에 아는 값을 넣으면 중심각에 대한 일차방정식이 돼요.'));
}

ElemAdvancedItem _lv3Solid(Random r) {
  final rad = rnd(r, 2, 8), h = rnd(r, 2, 12);
  switch (rnd(r, 0, 3)) {
    case 0:
      final s = 2 * rad * rad + 2 * rad * h;
      return _piChoice(r, '밑면의 반지름의 길이가 $rad cm, 높이가 $h cm인 원기둥의 겉넓이는?', qn(s), [qn(2 * rad * h), qn(rad * rad + 2 * rad * h), qn(rad * rad * h), qn(2 * rad * rad + rad * h)],
          trig('밑넓이 2개는 2 × π × $rad² = ${_pi(qn(2 * rad * rad))}, 옆넓이는 2π × $rad × $h = ${_pi(qn(2 * rad * h))}라 합은 ${yo(_pi(qn(s)))}.', '원기둥의 옆면은 가로가 밑면의 둘레인 직사각형이에요.', '옆면을 펼치면 밑면의 둘레를 감싸던 부분이 가로가 되어 2πr × (높이)인 직사각형이에요.'));
    case 1:
      final hh = rnd(r, 1, 5) * 3;
      final v = rad * rad * hh ~/ 3;
      return _piChoice(r, '밑면의 반지름의 길이가 $rad cm, 높이가 $hh cm인 원뿔의 부피는?', qn(v), [qn(rad * rad * hh), qn(rad * hh), qn(2 * v), qn(2 * rad * hh)],
          trig('원뿔의 부피는 {1/3} × (밑넓이) × (높이) = {1/3} × π × $rad² × $hh = ${yo(_pi(qn(v)))}.', '뿔의 부피는 같은 밑면 · 높이인 기둥의 {1/3}이에요.', '밑넓이와 높이가 같은 뿔에 물을 담아 기둥에 부으면 세 번에 가득 차서 부피가 {1/3}이에요.'));
    case 2:
      final rr = rnd(r, 1, 4) * 3;
      final v = 4 * rr * rr * rr ~/ 3;
      return _piChoice(r, '반지름의 길이가 $rr cm인 구의 부피는?', qn(v), [qn(4 * rr * rr), qn(rr * rr * rr), qn(2 * v), qn(v ~/ 2)],
          trig('구의 부피는 {4/3} × π × $rr³ = ${yo(_pi(qn(v)))}.', '구의 겉넓이는 4πr², 부피는 {4/3}πr³이에요.', '구의 겉넓이는 반지름이 같은 원 4개의 넓이와 같고, 부피는 구에 꼭 맞는 원기둥 부피의 {2/3}이에요.'));
    default:
      final rr = rnd(r, 2, 10);
      return _piChoice(r, '반지름의 길이가 $rr cm인 반구의 겉넓이는?', qn(3 * rr * rr), [qn(2 * rr * rr), qn(4 * rr * rr), qn(rr * rr), qn(5 * rr * rr)],
          trig('곡면은 구 겉넓이의 절반인 2π × $rr² = ${_pi(qn(2 * rr * rr))}, 밑면인 원은 π × $rr² = ${_pi(qn(rr * rr))}라 합은 ${yo(_pi(qn(3 * rr * rr)))}.', '반구의 겉넓이에는 잘린 면인 원도 들어가요.', '구를 반으로 자르면 둥근 곡면 말고도 자른 자리에 원이 새로 생겨서 겉넓이에 더해야 해요.'));
  }
}

const List<(String, String)> _sT = [
  ('각뿔대의 옆면은 모두 사다리꼴이다.', '각뿔을 밑면에 평행하게 잘라 만들어서 옆면은 사다리꼴이에요.'),
  ('정다면체는 모두 다섯 가지뿐이다.', '정사면체, 정육면체, 정팔면체, 정십이면체, 정이십면체의 다섯 가지예요.'),
  ('정십이면체의 면은 모두 정오각형이다.', '정십이면체는 정오각형 12개로 이루어져요.'),
  ('원뿔을 회전축을 포함하는 평면으로 자른 단면은 이등변삼각형이다.', '회전축을 포함하는 단면은 축에 대해 선대칭이라 이등변삼각형이에요.'),
  ('구를 평면으로 자른 단면은 항상 원이다.', '구는 어느 방향으로 잘라도 단면이 원이에요.'),
  ('원기둥을 회전축에 수직인 평면으로 자른 단면은 원이다.', '회전체를 회전축에 수직으로 자르면 단면은 원이에요.'),
];
const List<(String, String)> _sF = [
  ('정이십면체의 면은 모두 정오각형이다.', '정이십면체의 면은 정삼각형이에요.'),
  ('각뿔의 옆면은 모두 직사각형이다.', '각뿔의 옆면은 삼각형이에요.'),
  ('정육면체의 한 꼭짓점에 모인 면은 4개이다.', '정육면체의 한 꼭짓점에는 면이 3개 모여요.'),
  ('오각기둥은 칠면체가 아니다.', '오각기둥의 면은 5 + 2 = 7개라서 칠면체예요.'),
  ('원기둥을 회전축을 포함하는 평면으로 자른 단면은 원이다.', '회전축을 포함해 자르면 원기둥의 단면은 직사각형이에요.'),
  ('원뿔대를 회전축에 수직인 평면으로 자른 단면은 사다리꼴이다.', '회전축에 수직으로 자르면 원뿔대의 단면은 원이에요.'),
];

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final e = pick(r, t ? _sT.sublist(0, 3) : _sF.sublist(0, 4));
      return (text: e.$1, truth: t, why: e.$2);
    },
    (t) {
      final e = pick(r, t ? _sT.sublist(3) : _sF.sublist(4));
      return (text: e.$1, truth: t, why: e.$2);
    },
    (t) {
      final kind = rnd(r, 0, 2), n = rnd(r, 3, 12), s = _solid(kind, n), part = rnd(r, 0, 2);
      final real = [s.$1, s.$2, s.$3][part];
      final v = t ? real : real + pick<int>(r, const [-2, -1, 1, 2]);
      final nm = '${_pn(n).replaceAll('형', '')}${_solidSuffix[kind].substring(1)}';
      return (text: '$nm의 ${_partName[part]}의 개수는 $v개이다.', truth: t, why: '$nm의 ${m1Eun(_partName[part])} $real개예요.');
    },
  ];
  return m1Hap('입체도형에 대하여', m1HapStmts(r, makers), '다면체는 밑면의 모양 n으로 면 · 모서리 · 꼭짓점을 정리하고, 회전체는 자르는 방향을 그려 봐요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final n = rnd(r, 5, 20);
  final s = 180 * (n - 2);
  final ans = _diag(n);
  final good1 = '180° × (n − 2) = $s°에서 n = $n이므로 대각선의 개수는 {$n × ${n - 3}/2} = $ans개이다. 따라서 답은 $ans이다.';
  final good2 = '한 꼭짓점에서 대각선을 그으면 삼각형이 $s ÷ 180 = ${n - 2}개 생기므로 n = $n이고 대각선은 $ans개이다. 따라서 답은 $ans이다.';
  final m = s ~/ 180;
  final bad = '$s ÷ 180 = $m이므로 ${_pn(m)}이고 대각선의 개수는 {$m × ${m - 3}/2} = ${_diag(m)}개이다. 따라서 답은 ${_diag(m)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('내각의 크기의 합이 $s°인 다각형의 대각선의 개수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $ans개예요.' : '내각의 합을 180으로 나눈 값은 n이 아니라 n − 2예요. 바른 답은 $ans개예요.', 'n각형은 한 꼭짓점에서 n − 2개의 삼각형으로 나뉘어요.', '한 꼭짓점에서 대각선을 그으면 n − 2개의 삼각형이 생기고, 그래서 내각의 합이 180° × (n − 2)예요.'));
}

ElemAdvancedItem m1PlaneLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Poly(r),
      1 => _lv3Sector(r),
      2 => _lv3Solid(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Ratio(Random r) {
  final n = pick(r, const [5, 6, 8, 9, 10, 12, 15, 18, 20]);
  final inner = 180 * (n - 2) ~/ n, outer = 360 ~/ n;
  if (r.nextBool()) {
    final g = gcd(inner, outer);
    return m1Num('한 내각의 크기와 한 외각의 크기의 비가 ${inner ~/ g} : ${outer ~/ g}인 정다각형의 대각선의 개수는?', _diag(n),
        trig('내각과 외각의 합은 180°라 한 외각은 180° × {${outer ~/ g}/${(inner + outer) ~/ g}} = $outer°예요. 꼭짓점은 360 ÷ $outer = $n개이고 대각선은 {$n × ${n - 3}/2} = ${_diag(n)}개예요.',
            '비가 주어지면 내각 + 외각 = 180°를 비로 나눠요.', '한 꼭짓점의 내각과 외각은 한 직선을 이루어 합이 180°라서, 180°를 비대로 나눠 각을 구해요.'));
  }
  final d = 180 * (n - 2) - 360;
  return m1Num('내각의 크기의 합과 외각의 크기의 합의 차가 $d°인 다각형의 대각선의 개수는?', _diag(n),
      trig('180° × (n − 2) − 360° = $d°에서 n = ${yo(n)}. 대각선은 {$n × ${n - 3}/2} = ${_diag(n)}개예요.', '외각의 합은 언제나 360°예요.', '한 꼭짓점마다 내각 + 외각 = 180°이고 내각의 합은 180° × (n − 2)라서 외각의 합은 항상 360°예요.'));
}

ElemAdvancedItem _lv4Arc(Random r) {
  if (r.nextBool()) {
    final big = pick<int>(r, const [6, 8, 9, 10, 12, 15, 18, 20, 24, 30]);
    final small = retry(() => rnd(r, 1, big - 1), (int v) => (360 * v) % big == 0);
    final th = 360 * small ~/ big;
    return m1Num('반지름의 길이가 $big cm인 부채꼴의 호의 길이가 반지름의 길이가 $small cm인 원의 둘레의 길이와 같을 때, 이 부채꼴의 중심각의 크기는 몇 도인가?', th,
        trig('2π × $big × {x/360} = 2π × $small에서 x = 360 × ${qs(qn(small, big))} = ${yo(th)}.',
            '호의 길이 = 원의 둘레 × {중심각/360}이에요.', '호의 길이는 중심각에 정비례해서 원의 둘레에 {(중심각)/360}을 곱해요.'));
  }
  final l = pick<int>(r, const [3, 4, 5, 6, 8, 9, 10, 12, 15, 16, 18, 20]), rad = retry(() => rnd(r, 1, l - 1), (int v) => (360 * v) % l == 0);
  final th = 360 * rad ~/ l;
  return m1Num('모선의 길이가 $l cm, 밑면의 반지름의 길이가 $rad cm인 원뿔의 전개도에서 옆면인 부채꼴의 중심각의 크기는 몇 도인가?', th,
      trig('부채꼴의 호의 길이는 밑면의 둘레 2π × ${m1Wa(rad)} 같아요. 2π × $l × {x/360} = 2π × $rad에서 x = 360 × ${qs(qn(rad, l))} = ${yo(th)}.', '원뿔의 전개도: 부채꼴의 반지름 = 모선, 호의 길이 = 밑면의 둘레예요.', '전개도를 접으면 부채꼴의 호가 밑면의 원을 한 바퀴 감싸고, 부채꼴의 반지름은 꼭짓점에서 밑면까지의 모선이 돼요.'));
}

ElemAdvancedItem _lv4Rotate(Random r) {
  final a = rnd(r, 2, 9), b = retry(() => rnd(r, 2, 9), (int v) => v != a);
  switch (rnd(r, 0, 2)) {
    case 0:
      // 직각삼각형: 밑변 a(축), 높이 b → 원뿔 반지름 b, 높이 a. 3의 배수 되게.
      if ((a * b * b) % 3 != 0) return _lv4Rotate(r);
      return _piChoice(r, '직각을 낀 두 변의 길이가 $a cm, $b cm인 직각삼각형에서 길이가 $a cm인 변을 회전축으로 하여 1회전 시킬 때 생기는 회전체의 부피는?',
          qn(a * b * b, 3), [qn(a * a * b, 3), qn(a * b * b), qn(2 * a * b * b, 3), qn(a * b)],
          trig('밑면의 반지름이 $b cm, 높이가 $a cm인 원뿔이 생겨요. 부피는 {1/3} × π × $b² × $a = ${yo(_pi(qn(a * b * b, 3)))}.', '회전축에 닿은 변이 높이, 반대쪽 변이 반지름이 돼요.', '회전축에 닿은 변은 돌아도 제자리라 높이가 되고, 축에서 떨어진 변 끝은 원을 그려 반지름이 돼요.'));
    case 1:
      return _piChoice(r, '가로의 길이가 $a cm, 세로의 길이가 $b cm인 직사각형을 세로를 회전축으로 하여 1회전 시킬 때 생기는 회전체의 겉넓이는?', qn(2 * a * a + 2 * a * b),
          [qn(2 * b * b + 2 * a * b), qn(a * a + 2 * a * b), qn(2 * a * b), qn(a * a * b)],
          trig('밑면의 반지름이 $a cm, 높이가 $b cm인 원기둥이에요. 2 × π × $a² + 2π × $a × $b = ${yo(_pi(qn(2 * a * a + 2 * a * b)))}.', '회전축이 아닌 변이 반지름이 돼요.', '회전축에서 수직으로 떨어진 거리가 돌 때 그리는 원의 반지름이에요.'));
    default:
      final big = max(a, b), small = min(a, b), h = rnd(r, 2, 10);
      final v = (big * big - small * small) * h;
      return _piChoice(r, '반지름의 길이가 $big cm인 원기둥의 가운데에서 반지름의 길이가 $small cm인 원기둥을 뚫어 낸 입체도형의 높이가 $h cm일 때, 이 입체도형의 부피는?', qn(v),
          [qn((big - small) * (big - small) * h), qn(big * big * h), qn(small * small * h), qn(2 * v)],
          trig('큰 원기둥에서 작은 원기둥을 빼면 π × $big² × $h − π × $small² × $h = ${yo(_pi(qn(v)))}.', '속이 빈 입체는 (큰 것) − (뚫린 것)이에요.', '뚫린 부분은 원래 입체에서 빠진 것이라 큰 입체의 부피에서 뚫린 부분의 부피를 빼요.'));
  }
}

/// 정다면체: (이름, 면 수, 면의 모양, 한 꼭짓점에 모인 면 수).
const List<(String, int, int, int)> _regular = [
  ('정사면체', 4, 3, 3),
  ('정육면체', 6, 4, 3),
  ('정팔면체', 8, 3, 4),
  ('정십이면체', 12, 5, 3),
  ('정이십면체', 20, 3, 5),
];
const Map<int, String> _faceName = {3: '정삼각형', 4: '정사각형', 5: '정오각형'};

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt mk(bool t) {
    final (nm, f, p, q) = pick(r, _regular);
    final e = f * p ~/ 2, v = f * p ~/ q;
    switch (rnd(r, 0, 2)) {
      case 0:
        final val = t ? e : e + pick<int>(r, const [-6, -4, -2, 2, 4, 6]);
        return (text: '$nm의 모서리의 개수는 $val개이다.', truth: t, why: '$nm의 모서리는 {$f × $p/2} = $e개예요.');
      case 1:
        final val = t ? v : v + pick<int>(r, const [-4, -2, 2, 4]);
        return (text: '$nm의 꼭짓점의 개수는 $val개이다.', truth: t, why: '$nm의 꼭짓점은 {$f × $p/$q} = $v개예요.');
      default:
        final val = t ? q : q + pick<int>(r, const [-1, 1]);
        return (text: '$nm의 한 꼭짓점에 모인 면의 개수는 $val개이다.', truth: t, why: '$nm은 ${_faceName[p]}이 한 꼭짓점에 $q개씩 모여요.');
    }
  }

  return m1Hap('정다면체에 대하여', m1HapStmts(r, [mk, mk, mk, mk]), '면의 모양 p와 한 꼭짓점에 모인 면 q로 모서리 {(면 수) × p/2}, 꼭짓점 {(면 수) × p/q}를 계산해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final l = pick<int>(r, const [3, 4, 5, 6, 8, 9, 10, 12, 15, 16, 18, 20]), rad = retry(() => rnd(r, 1, l - 1), (int v) => (360 * v) % l == 0);
  final th = 360 * rad ~/ l;
  final good1 = '옆면인 부채꼴의 호의 길이는 밑면의 둘레와 같으므로 2π × $l × {x/360} = 2π × $rad, x = $th이다. 따라서 답은 $th이다.';
  final good2 = '중심각은 360° × {(밑면의 반지름)/(모선의 길이)}이므로 360 × ${qs(qn(rad, l))} = $th이다. 따라서 답은 $th이다.';
  final badV = 360 * l % rad == 0 ? 360 * l ~/ rad : 180 * rad ~/ l;
  final bad = 360 * l % rad == 0
      ? '중심각은 360° × {(모선의 길이)/(밑면의 반지름)}이므로 360 × ${qs(qn(l, rad))} = $badV이다. 따라서 답은 $badV이다.'
      : '옆면인 부채꼴의 호의 길이는 밑면의 반지름 ${m1Wa(rad)} 같으므로 2π × $l × {x/360} = π × $rad로 보면 x = $badV이다. 따라서 답은 $badV이다.';
  if (badV == th) return _lv4Compare(r);
  final sound = rnd(r, 0, 2);
  return m1Compare('모선의 길이가 $l cm, 밑면의 반지름의 길이가 $rad cm인 원뿔의 전개도에서 옆면인 부채꼴의 중심각의 크기는 몇 도인가?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$th°',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $th°예요.' : '부채꼴의 호는 밑면의 둘레(2πr)와 같아요. 바른 답은 $th°예요.', '중심각 = 360° × {r/l}이에요. 모선이 분모예요.', '부채꼴의 호 = 2πl × {(중심각)/360}이 밑면 둘레 2πr과 같아서 중심각 = 360° × {r/l}이에요.'));
}

ElemAdvancedItem m1PlaneLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Ratio(r),
      1 => _lv4Arc(r),
      2 => _lv4Rotate(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1PlaneLadder = ElemAdvancedLadder(
  unitId: 'm1-plane',
  treeId: '중1-평면-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '대각선 · 내각과 외각 · 부채꼴',
      summary: '다각형의 대각선과 내각 · 외각의 관계를 쓰고, 부채꼴의 호의 길이와 넓이를 중심각으로 구해요.',
      typeTitles: const ['다각형의 대각선', '내각과 외각', '부채꼴의 호와 넓이', '〈보기〉 다각형과 원', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m1PlaneLv2,
      guideSource: m1PlaneGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '다면체 · 부채꼴의 넓이 · 겉넓이와 부피',
      summary: '각기둥 · 각뿔 · 각뿔대의 면 · 모서리 · 꼭짓점을 정리하고, 부채꼴의 중심각을 거꾸로 구하고, 기둥 · 뿔 · 구의 겉넓이와 부피를 구해요.',
      typeTitles: const ['다면체의 구성', '부채꼴의 넓이와 중심각', '겉넓이와 부피', '〈보기〉 입체도형', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m1PlaneLv3,
      guideSource: m1PlaneGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '내각과 외각의 비 · 원뿔의 전개도 · 회전체',
      summary: '내각과 외각의 비로 정다각형을 찾고, 호의 길이로 중심각을 구하고, 회전체와 속이 빈 입체의 부피 · 겉넓이를 구해요.',
      typeTitles: const ['내각 · 외각의 비', '호의 길이와 중심각', '회전체', '〈보기〉 정다면체', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m1PlaneLv4,
      guideSource: m1PlaneGuideLv4,
    ),
  ],
);
