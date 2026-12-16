/// 중1 「기본 도형」(대단원 `m1-geo`, 저장 기준 `중1-도형-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 직선 · 반직선 · 선분의 개수, 중점과 선분의 길이, 맞꼭지각 · 평각, 〈보기〉(기본 도형의 성질), 풀이 비교(반직선 세기).
/// - Lv 3 심화: 시계의 두 바늘이 이루는 각, 평행선과 동위각 · 엇각, 각기둥의 위치 관계, 〈보기〉(직육면체의 위치 관계), 풀이 비교(시계).
/// - Lv 4 최상위: 정해진 각이 되는 시각, 두 평행선 위의 점과 도형의 개수, 각의 이등분선 · 비, 〈보기〉(공간의 위치 관계), 풀이 비교(직선 세기).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_geo_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

int _c2(int n) => n * (n - 1) ~/ 2;

/// 일차식 글: 2x + 10, 3x − 20.
String _lx(int a, int b) => lin(a, b);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Count(Random r) {
  final n = rnd(r, 4, 12);
  final onLine = r.nextBool();
  final kind = rnd(r, 0, 2);
  final names = ['직선', '반직선', '선분'];
  final ans = onLine ? [1, 2 * (n - 1), _c2(n)][kind] : [_c2(n), n * (n - 1), _c2(n)][kind];
  final setting = onLine ? '한 직선 위에 있는 서로 다른 $n개의 점' : '어느 세 점도 한 직선 위에 있지 않은 서로 다른 $n개의 점';
  final how = onLine
      ? [
          '모든 점이 한 직선 위에 있으니 직선은 1개뿐이에요.',
          '양 끝 점에서는 한 방향, 안쪽 ${n - 2}개의 점에서는 두 방향으로 반직선이 생겨요. 2 + 2 × ${n - 2} = ${yo(ans)}.',
          '선분은 두 점을 고르는 방법의 수라서 {$n × ${n - 1}/2} = ${yo(ans)}.',
        ][kind]
      : [
          '두 점마다 직선이 하나씩 생기고 겹치지 않으니 {$n × ${n - 1}/2} = ${yo(ans)}.',
          '반직선은 시작점과 방향이 있어 AB와 BA가 달라요. $n × ${n - 1} = ${yo(ans)}.',
          '선분은 두 점을 고르는 방법의 수라서 {$n × ${n - 1}/2} = ${yo(ans)}.',
        ][kind];
  return m1Num('$setting 중 두 점을 골라 만들 수 있는 서로 다른 ${names[kind]}의 개수는?', ans,
      trig(how, '직선은 끝이 없고, 반직선은 시작점과 방향, 선분은 양 끝 점이 같으면 같은 도형이에요.', '직선과 선분은 두 점의 순서와 상관없고 반직선은 시작점과 방향이 있어서, 직선과 선분은 짝의 수, 반직선은 그 두 배까지 생겨요.'));
}

ElemAdvancedItem _lv2Mid(Random r) {
  final k = rnd(r, 1, 6);
  switch (rnd(r, 0, 2)) {
    case 0:
      final l = 8 * k;
      return m1Num('선분 AB의 길이가 $l cm이고 점 M은 선분 AB의 중점, 점 N은 선분 MB의 중점일 때, 선분 AN의 길이는 몇 cm인가?', 6 * k,
          trig('AM = MB = ${4 * k} cm, MN = ${2 * k} cm예요. AN = AM + MN = ${4 * k} + ${2 * k} = ${yo(6 * k)}.'.replaceFirst(yo(6 * k), '${6 * k} cm예요'),
              '중점은 선분을 반으로 나눠요. 그림을 그려 길이를 차례로 적어요.', '중점은 선분을 똑같이 둘로 나누니까 한 부분을 알면 전체는 2배, 절반은 다시 반으로 나눠서 차례로 구해요.'));
    case 1:
      final p = rnd(r, 1, 4), q = rnd(r, 1, 4);
      final l = 2 * (p + q) * k;
      final ans = (p + q) * k;
      return m1Num('선분 AB 위에 점 C가 있고 AC : CB = $p : $q이다. 점 M은 선분 AC의 중점, 점 N은 선분 CB의 중점이고 선분 AB의 길이가 $l cm일 때, 선분 MN의 길이는 몇 cm인가?', ans,
          trig('MN = MC + CN = {1/2}AC + {1/2}CB = {1/2}AB예요. 그래서 MN = {1/2} × $l = $ans cm예요.', 'C의 위치와 상관없이 두 중점 사이의 거리는 전체의 절반이에요.', 'MN = MC + CN = {1/2}(AC + CB)라서 C가 어디 있든 AB의 절반이에요.'));
    default:
      final mn2 = rnd(r, 3, 15);
      return m1Num('선분 AB 위의 점 C에 대하여 점 M은 선분 AC의 중점, 점 N은 선분 CB의 중점이다. 선분 MN의 길이가 $mn2 cm일 때, 선분 AB의 길이는 몇 cm인가?', 2 * mn2,
          trig('AB = AC + CB = 2MC + 2CN = 2MN이라서 AB = 2 × $mn2 = ${2 * mn2} cm예요.', '중점이 두 개면 「전체 = 두 중점 사이 거리의 2배」예요.', '각 중점이 자기 선분을 반으로 나누니까 전체 AB는 두 중점 사이 거리의 2배예요.'));
  }
}

ElemAdvancedItem _lv2Angle(Random r) {
  if (r.nextBool()) {
    final x = rnd(r, 10, 40), a = rnd(r, 2, 5), c = retry(() => rnd(r, 1, 4), (int v) => v != a);
    final b = rnd(r, -20, 30);
    final d = (a - c) * x + b;
    final ang = a * x + b;
    if (ang <= 0 || ang >= 180) return _lv2Angle(r);
    return m1Num('두 직선이 한 점에서 만날 때 생기는 맞꼭지각의 크기가 각각 (${_lx(a, b)})°, (${_lx(c, d)})°이다. x의 값은?', x,
        trig('맞꼭지각은 크기가 같아요. ${_lx(a, b)} = ${_lx(c, d)}에서 ${_lx(a - c, 0)} = ${mn(d - b)}, x = ${yo(x)}.', '맞꼭지각 = 같다, 이웃한 두 각 = 합이 180°예요.', '맞꼭지각은 둘 다 같은 각과 합해서 180°가 되니 크기가 같고, 이웃한 두 각은 한 직선을 이루어 합이 180°예요.'));
  }
  final x = rnd(r, 10, 40), a = rnd(r, 1, 4), c = rnd(r, 1, 3);
  final b = rnd(r, -10, 30);
  final d = 180 - (a + c) * x - b;
  if (a * x + b <= 0 || c * x + d <= 0) return _lv2Angle(r);
  return m1Num('두 직선이 한 점에서 만날 때 생기는 네 각 중 이웃한 두 각의 크기가 각각 (${_lx(a, b)})°, (${_lx(c, d)})°이다. x의 값은?', x,
      trig('이웃한 두 각은 평각을 이루니 합이 180°예요. (${_lx(a, b)}) + (${_lx(c, d)}) = 180에서 x = ${yo(x)}.', '맞꼭지각 = 같다, 이웃한 두 각 = 합이 180°예요.', '맞꼭지각은 둘 다 같은 각과 합해서 180°가 되니 크기가 같고, 이웃한 두 각은 한 직선을 이루어 합이 180°예요.'));
}

const List<String> _factT = [
  '서로 다른 두 점을 지나는 직선은 오직 하나뿐이다.',
  '선분 AB와 선분 BA는 같은 도형이다.',
  '맞꼭지각의 크기는 서로 같다.',
  '한 평면 위에서 한 직선에 수직인 서로 다른 두 직선은 평행하다.',
  '두 점 A, B 사이의 거리는 선분 AB의 길이이다.',
  '평각의 크기는 180°이다.',
];
const List<String> _factF = [
  '반직선 AB와 반직선 BA는 같은 도형이다.',
  '직선 AB의 길이는 선분 AB의 길이와 같다.',
  '한 점을 지나는 직선은 오직 하나뿐이다.',
  '두 직선이 만나서 생기는 이웃한 두 각의 크기는 항상 같다.',
  '선분 AB의 중점을 M이라 하면 AB = {1/2}AM이다.',
  '예각은 크기가 0°보다 크고 180°보다 작은 각이다.',
];

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) => (text: pick(r, t ? _factT.sublist(0, 3) : _factF.sublist(0, 3)), truth: t, why: t ? '기본 도형의 성질 그대로예요.' : '시작점 · 방향, 길이의 뜻, 지나는 점의 수를 다시 확인해요.'),
    (t) => (text: pick(r, t ? _factT.sublist(3) : _factF.sublist(3)), truth: t, why: t ? '각과 거리의 정의 그대로예요.' : '이웃한 두 각은 합이 180°, AB = 2AM, 예각은 0°보다 크고 90°보다 작아요.'),
    (t) {
      final n = rnd(r, 4, 9);
      final v = 2 * (n - 1);
      final say = t ? v : pick(r, [n * (n - 1), _c2(n)].where((w) => w != v).toList());
      return (text: '한 직선 위에 있는 서로 다른 $n개의 점으로 만들 수 있는 서로 다른 반직선은 $say개이다.', truth: t, why: '양 끝 점은 한 방향, 안쪽 점은 두 방향이라 $v개예요.');
    },
    (t) {
      final n = rnd(r, 4, 9);
      final v = _c2(n);
      final say = t ? v : n * (n - 1);
      return (text: '어느 세 점도 한 직선 위에 있지 않은 $n개의 점으로 만들 수 있는 서로 다른 직선은 $say개이다.', truth: t, why: '두 점을 고르는 방법의 수라서 $v개예요.');
    },
  ];
  return m1Hap('기본 도형에 대하여', m1HapStmts(r, makers), '「직선 · 반직선 · 선분」은 같은 도형이 되는 조건을, 각은 정의를 떠올려요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final n = rnd(r, 4, 12);
  final v = 2 * (n - 1);
  final good1 = '양 끝의 두 점에서는 한 방향, 안쪽의 ${n - 2}개의 점에서는 두 방향으로 반직선이 생기므로 2 + 2 × ${n - 2} = $v이다. 따라서 답은 $v이다.';
  final good2 = '오른쪽으로 향하는 반직선은 맨 오른쪽 점을 뺀 ${n - 1}개, 왼쪽으로 향하는 반직선도 ${n - 1}개이므로 $v이다. 따라서 답은 $v이다.';
  final bad = '두 점을 순서대로 고르면 반직선이 하나씩 생기므로 $n × ${n - 1} = ${n * (n - 1)}이다. 따라서 답은 ${n * (n - 1)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('한 직선 위에 있는 서로 다른 $n개의 점 중 두 점을 골라 만들 수 있는 서로 다른 반직선의 개수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$v',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $v개예요.' : '한 직선 위에서는 시작점과 방향이 같으면 같은 반직선이에요. 바른 답은 $v개예요.',
          '같은 직선 위의 반직선은 「시작점 + 방향」만 보고 세요.', '같은 직선 위의 반직선은 시작점이 같고 방향이 같으면 같은 반직선이라서, 점의 개수가 아니라 시작점과 방향으로 세요.'));
}

ElemAdvancedItem m1GeoLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Count(r),
      1 => _lv2Mid(r),
      2 => _lv2Angle(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

int _clockAngle(int h, int m) {
  final d2 = (60 * h - 11 * m).abs(); // 2배 각
  final d = d2 ~/ 2;
  return min(d % 360, 360 - d % 360);
}

ElemAdvancedItem _lv3Clock(Random r) {
  final h = rnd(r, 1, 12), m = rnd(r, 1, 29) * 2;
  final ans = _clockAngle(h % 12, m);
  return m1Num('$h시 $m분일 때, 시계의 시침과 분침이 이루는 각 중 작은 쪽 각의 크기는 몇 도인가?', ans,
      trig('12시 방향에서 잰 분침의 각은 6 × $m = ${6 * m}°, 시침의 각은 30 × ${h % 12} + {1/2} × $m = ${30 * (h % 12) + m ~/ 2}°예요. 차는 ${(6 * m - 30 * (h % 12) - m ~/ 2).abs()}°라 작은 쪽 각은 $ans°예요.',
          '분침은 1분에 6°, 시침은 1분에 {1/2}°씩 움직여요. 시침도 움직인다는 걸 잊지 마세요.', '시계 한 바퀴 360°를 나누면 분침은 1분에 6°, 시침은 1시간에 30°, 곧 1분에 {1/2}°씩 움직여요.'));
}

ElemAdvancedItem _lv3Parallel(Random r) {
  final x = rnd(r, 10, 35);
  switch (rnd(r, 0, 2)) {
    case 0:
    case 1:
      final word = r.nextBool() ? '동위각' : '엇각';
      final a = rnd(r, 2, 5), c = retry(() => rnd(r, 1, 4), (int v) => v != a), b = rnd(r, -20, 30);
      final d = (a - c) * x + b;
      if (a * x + b <= 0 || a * x + b >= 180) return _lv3Parallel(r);
      return m1Num('평행한 두 직선 l, m이 다른 한 직선과 만날 때 생기는 $word의 크기가 각각 (${_lx(a, b)})°, (${_lx(c, d)})°이다. x의 값은?', x,
          trig('두 직선이 평행하면 $word의 크기가 같아요. ${_lx(a, b)} = ${_lx(c, d)}에서 x = ${yo(x)}.', '평행선에서 동위각 · 엇각은 같고, 같은 쪽 두 내각의 합은 180°예요.', '평행선에서는 한 직선을 평행이동하면 다른 직선과 포개지니까 동위각이 같고, 동위각과 맞꼭지각을 이으면 엇각도 같아요.'));
    default:
      final a = rnd(r, 1, 4), c = rnd(r, 1, 3), b = rnd(r, -10, 30);
      final d = 180 - (a + c) * x - b;
      if (a * x + b <= 0 || c * x + d <= 0) return _lv3Parallel(r);
      return m1Num('평행한 두 직선 l, m이 다른 한 직선과 만날 때, 두 평행선 사이에서 그 직선의 같은 쪽에 생기는 두 각의 크기가 각각 (${_lx(a, b)})°, (${_lx(c, d)})°이다. x의 값은?', x,
          trig('같은 쪽의 두 각 중 하나의 엇각을 생각하면 두 각은 평각을 이뤄 합이 180°예요. 식을 풀면 x = ${yo(x)}.', '평행선에서 동위각 · 엇각은 같고, 같은 쪽 두 내각의 합은 180°예요.', '평행선에서는 한 직선을 평행이동하면 다른 직선과 포개지니까 동위각이 같고, 동위각과 맞꼭지각을 이으면 엇각도 같아요.'));
  }
}

/// 각기둥(밑면 정n각형) 모서리: 밑면 i–i+1(0), 윗면 i–i+1(1), 옆 i(2).
typedef _Edge = (int, int);

String _vname(int n, int k) => String.fromCharCode(65 + k); // 0..n−1 아래, n..2n−1 위

String _ename(int n, _Edge e) {
  final (kind, i) = e;
  if (kind == 0) return '${_vname(n, i)}${_vname(n, (i + 1) % n)}';
  if (kind == 1) return '${_vname(n, n + i)}${_vname(n, n + (i + 1) % n)}';
  return '${_vname(n, i)}${_vname(n, n + i)}';
}

Set<int> _ends(int n, _Edge e) {
  final (kind, i) = e;
  if (kind == 0) return {i, (i + 1) % n};
  if (kind == 1) return {n + i, n + (i + 1) % n};
  return {i, n + i};
}

/// 0: 만난다, 1: 평행, 2: 꼬인 위치.
int _rel(int n, _Edge e, _Edge f) {
  if (_ends(n, e).intersection(_ends(n, f)).isNotEmpty) return 0;
  final (k1, i1) = e;
  final (k2, i2) = f;
  if (k1 == 2 && k2 == 2) return 1;
  if (k1 != 2 && k2 != 2) {
    if (i1 == i2) return 1; // 밑면 · 윗면의 같은 자리
    if (n.isEven && (i1 - i2).abs() == n ~/ 2) return k1 == k2 ? 1 : 1;
    return k1 == k2 ? 0 : 2; // 같은 면 위의 두 변은 연장하면 만난다(평행이 아니면)
  }
  return 2;
}

List<_Edge> _edges(int n) => [for (var k = 0; k < 3; k++) for (var i = 0; i < n; i++) (k, i)];

String _prismName(int n) => n == 4 ? '직육면체 ABCD-EFGH' : '밑면이 정${['', '', '', '삼', '사', '오', '육'][n]}각형인 각기둥 ${String.fromCharCodes([for (var k = 0; k < n; k++) 65 + k])}-${String.fromCharCodes([for (var k = n; k < 2 * n; k++) 65 + k])}';

ElemAdvancedItem _lv3Prism(Random r) {
  final n = pick(r, const [3, 4, 4]);
  final e = (rnd(r, 0, 2), rnd(r, 0, n - 1));
  final rel = rnd(r, 0, 2);
  final names = ['한 점에서 만나는', '평행한', '꼬인 위치에 있는'];
  final hits = [for (final f in _edges(n)) if (f != e && _rel(n, e, f) == rel) f];
  return m1Num('${_prismName(n)}에서 모서리 ${_ename(n, e)}와 ${names[rel]} 모서리의 개수는?'.replaceFirst('${_ename(n, e)}와', m1Wa(_ename(n, e))), hits.length,
      trig('${names[rel]} 모서리는 ${hits.map((f) => _ename(n, f)).join(', ')}의 ${hits.length}개예요.',
          '꼬인 위치는 「만나지도 않고 평행하지도 않은」 위치예요. 전체 모서리에서 만나는 것 · 평행한 것을 빼면 빨라요.', '공간의 두 직선은 만나거나, 평행하거나, 꼬인 위치 중 꼭 하나라서 전체에서 앞의 두 가지를 빼면 꼬인 위치예요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  const n = 4;
  final es = _edges(n);
  final used = <String>{};
  final names = ['한 점에서 만난다', '평행하다', '꼬인 위치에 있다'];
  HapStmt mk(bool t) {
    final (e, f) = retry(() => (pick(r, es), pick(r, es)),
        ((_Edge, _Edge) v) => v.$1 != v.$2 && !used.contains('${_ename(n, v.$1)}${_ename(n, v.$2)}') && !used.contains('${_ename(n, v.$2)}${_ename(n, v.$1)}'));
    used.add('${_ename(n, e)}${_ename(n, f)}');
    final rel = _rel(n, e, f);
    final say = t ? rel : retry(() => rnd(r, 0, 2), (int v) => v != rel);
    return (text: '모서리 ${m1Wa(_ename(n, e))} 모서리 ${m1Eun(_ename(n, f))} ${names[say]}.', truth: say == rel, why: '두 모서리는 ${names[rel].replaceFirst('다', '요').replaceFirst('있요', '있어요').replaceFirst('만난요', '만나요').replaceFirst('평행하요', '평행해요')}.');
  }

  return m1Hap('직육면체 ABCD-EFGH에 대하여', m1HapStmts(r, [mk, mk, mk, mk]), '직육면체를 직접 그리고 두 모서리를 연장해 보며 판단해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final h = rnd(r, 1, 11), m = rnd(r, 5, 29) * 2;
  final ans = _clockAngle(h, m);
  final hourA = 30 * h + m ~/ 2, minA = 6 * m;
  final badRaw = (minA - 30 * h).abs();
  final bad = min(badRaw, 360 - badRaw);
  if (bad == ans) return _lv3Compare(r);
  final good1 = '분침은 $minA°, 시침은 30 × $h + {1/2} × $m = $hourA°의 위치에 있으므로 작은 쪽 각은 $ans°이다. 따라서 답은 $ans이다.';
  final good2 = '$h시 정각에 두 바늘의 각은 ${30 * h}°이고, 1분마다 분침이 시침보다 {11/2}°씩 더 움직이므로 $m분 동안 ${11 * m ~/ 2}°만큼 변한다. 작은 쪽 각은 $ans°이다. 따라서 답은 $ans이다.';
  final badS = '분침은 $minA°, 시침은 30 × $h = ${30 * h}°의 위치에 있으므로 작은 쪽 각은 $bad°이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('$h시 $m분일 때, 시계의 시침과 분침이 이루는 각 중 작은 쪽 각의 크기는 몇 도인가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $ans°예요.' : '시침도 $m분 동안 ${m ~/ 2}° 움직여요. 바른 답은 $ans°예요.', '분침 6°, 시침 {1/2}° — 1분에 두 바늘이 움직이는 각을 먼저 적어요.', '두 바늘의 움직이는 속도를 알아야 시각을 각으로 바꿀 수 있어요.'));
}

ElemAdvancedItem m1GeoLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Clock(r),
      1 => _lv3Parallel(r),
      2 => _lv3Prism(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4ClockInv(Random r) {
  final h = rnd(r, 1, 11);
  final th = pick(r, const [30, 60, 90, 120, 150, 180]);
  // 30h + m/2 − 6m = ±th + 360k, 0 ≤ m < 60 에서 가장 이른 m
  final sols = <Q>[];
  for (final s in const [1, -1]) {
    for (var k = -2; k <= 2; k++) {
      final m = qn(2 * (30 * h - s * th - 360 * k), 11);
      if (qcmp(m, qn(0)) > 0 && qcmp(m, qn(60)) < 0) sols.add(m);
    }
  }
  if (sols.isEmpty) return _lv4ClockInv(r);
  sols.sort(qcmp);
  final m = sols.first;
  return m1QAns(r, '$h시와 ${h + 1}시 사이에서 시침과 분침이 이루는 작은 쪽 각의 크기가 처음으로 $th°가 되는 시각은 $h시 몇 분인가?', m,
      [if (sols.length > 1) sols[1], qn(2 * th, 11), qadd(m, qn(1)), qn(th, 6)],
      trig('$h시 x분에 분침은 6x°, 시침은 (${30 * h} + {1/2}x)°예요. 두 각의 차가 $th°인 식을 세워 0 < x < 60인 해 중 가장 작은 것을 고르면 x = ${yo(qs(m))}.',
          '시침이 앞서 있는 동안과 분침이 앞지른 뒤를 나누어 두 식을 세우고 이른 쪽을 골라요.', '두 바늘의 차가 같은 각이 되는 때는 분침이 시침보다 뒤에 있을 때와 앞지른 뒤의 두 번이라서 둘 다 식을 세워요.'),
      forceChoice: true);
}

ElemAdvancedItem _lv4Count(Random r) {
  final p = rnd(r, 2, 8), q = rnd(r, 1, 8);
  final kind = rnd(r, 0, 2);
  final names = ['직선', '반직선', '선분'];
  if (q == 1) {
    final ans = [p + 1, 2 * (p - 1) + 2 * p, _c2(p) + p][kind];
    return m1Num('한 직선 l 위에 서로 다른 $p개의 점이 있고, 직선 l 밖에 한 점 P가 있다. 이 ${p + 1}개의 점 중 두 점을 골라 만들 수 있는 서로 다른 ${names[kind]}의 개수는?', ans,
        trig(['l 위의 점끼리는 직선 l 하나, P와 l 위의 점은 $p개라서 ${yo(ans)}.', 'l 위에서 ${2 * (p - 1)}개, P와 l 위의 점 사이에 방향 두 가지씩 ${2 * p}개라서 ${yo(ans)}.', 'l 위에서 ${_c2(p)}개, P와 이은 선분 $p개라서 ${yo(ans)}.'][kind],
            '한 직선 위에 있는 점들끼리와 직선 밖의 점을 나누어 세요.', '같은 직선 위의 점끼리는 몇 개를 골라도 같은 직선 하나라서, 그 경우를 따로 묶어 세야 해요.'));
  }
  final ans = [p * q + 2, 2 * (p - 1) + 2 * (q - 1) + 2 * p * q, _c2(p) + _c2(q) + p * q][kind];
  return m1Num('평행한 두 직선 l, m 위에 각각 서로 다른 $p개, $q개의 점이 있다. 이 ${p + q}개의 점 중 두 점을 골라 만들 수 있는 서로 다른 ${names[kind]}의 개수는?', ans,
      trig([
        'l, m 위의 점끼리는 직선 l, m 두 개이고, l의 점과 m의 점을 이은 직선이 $p × $q = ${p * q}개라서 ${yo(ans)}.',
        'l 위에서 ${2 * (p - 1)}개, m 위에서 ${2 * (q - 1)}개, 두 직선 사이에서 방향 두 가지씩 ${2 * p * q}개라서 ${yo(ans)}.',
        'l 위에서 ${_c2(p)}개, m 위에서 ${_c2(q)}개, 두 직선 사이에서 ${p * q}개라서 ${yo(ans)}.',
      ][kind], '한 직선 위에 3개 이상의 점이 있으면 「두 점마다 하나씩」이 깨져요. 같은 직선 위의 점은 따로 세요.', '두 점은 직선 하나를 정하지만, 세 점이 한 직선 위에 있으면 세 쌍이 모두 같은 직선이라 한 번만 세어야 해요.'));
}

ElemAdvancedItem _lv4Bisect(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final th = rnd(r, 20, 89) * 2;
      return m1Num('∠AOB = $th°이고 점 C는 ∠AOB의 내부에 있다. 반직선 OM은 ∠AOC의 이등분선, 반직선 ON은 ∠COB의 이등분선일 때, ∠MON의 크기는 몇 도인가?', th ~/ 2,
          trig('∠MON = ∠MOC + ∠CON = {1/2}∠AOC + {1/2}∠COB = {1/2}∠AOB = ${th ~/ 2}°예요.', 'C가 어디 있든 두 이등분선이 이루는 각은 전체의 절반이에요.', '∠MON = {1/2}∠AOC + {1/2}∠COB = {1/2}∠AOB라서 C의 위치와 상관없어요.'));
    case 1:
      final (p, q) = pick(r, const [(1, 2), (1, 3), (1, 5), (2, 3), (1, 4), (3, 5), (4, 5), (2, 7), (1, 8), (5, 7), (7, 11), (1, 11)]);
      final askBig = r.nextBool();
      final unit = 180 ~/ (p + q);
      if (180 % (p + q) != 0) return _lv4Bisect(r);
      return m1Num('∠AOB가 평각이고 점 C는 ∠AOB의 내부에 있다. ∠AOC : ∠COB = $p : $q일 때, ∠${askBig ? 'COB' : 'AOC'}의 크기는 몇 도인가?', (askBig ? q : p) * unit,
          trig('평각은 180°이니 180 × {${askBig ? q : p}/${p + q}} = ${(askBig ? q : p) * unit}°예요.'.replaceAll('{${askBig ? q : p}/${p + q}}', fr(askBig ? q : p, p + q)), '평각 = 180°를 비로 나눠요.', '한 직선 위에서 이어진 각들은 합이 평각 180°라서 180°를 비대로 나누면 각각의 크기가 나와요.'));
    default:
      final (p, q) = retry(() => (rnd(r, 1, 6), rnd(r, 1, 6)), ((int, int) v) => 180 % (v.$1 + v.$2 + 1) == 0);
      final x = 180 ~/ (p + q + 1);
      return m1Num('∠AOB가 평각이고 두 점 C, D가 ∠AOB의 내부에 있으며 ∠AOC, ∠COD, ∠DOB가 차례로 이웃한다. ∠AOC = ${p == 1 ? '' : p}∠COD, ∠DOB = ${q == 1 ? '' : q}∠COD일 때, ∠COD의 크기는 몇 도인가?', x,
          trig('∠COD = x°라 하면 ${p == 1 ? '' : p}x + x + ${q == 1 ? '' : q}x = 180, ${p + q + 1}x = 180이라 x = ${yo(x)}.', '한 각을 x로 놓고 나머지를 x로 나타낸 뒤 평각 180°로 식을 세워요.', '평각은 180°로 정해져 있으니 각들을 x로 나타내 더하면 x에 대한 일차방정식이 돼요.'));
  }
}

const List<(String, String, bool)> _space = [
  ('직선', '한 직선에 평행한 서로 다른 두 직선은 평행하다.', true),
  ('직선', '서로 만나지 않는 두 직선은 평행하다.', false),
  ('직선', '꼬인 위치에 있는 두 직선은 한 평면 위에 있지 않다.', true),
  ('직선', '한 직선에 수직인 서로 다른 두 직선은 평행하다.', false),
  ('평면직선', '한 평면에 수직인 서로 다른 두 직선은 평행하다.', true),
  ('평면직선', '한 평면에 평행한 서로 다른 두 직선은 평행하다.', false),
  ('평면직선', '한 직선에 수직인 서로 다른 두 평면은 평행하다.', true),
  ('평면직선', '한 직선에 평행한 서로 다른 두 평면은 평행하다.', false),
  ('평면', '한 평면에 평행한 서로 다른 두 평면은 평행하다.', true),
  ('평면', '한 평면에 수직인 서로 다른 두 평면은 평행하다.', false),
  ('평면', '서로 만나지 않는 두 평면은 평행하다.', true),
  ('평면', '서로 다른 두 평면이 만나면 그 교선은 직선이다.', true),
  ('평면', '서로 다른 두 평면은 한 점에서만 만날 수 있다.', false),
];

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt mk(String cat, bool t) {
    final s = pick(r, _space.where((e) => e.$1 == cat && e.$3 == t).toList());
    return (text: s.$2, truth: t, why: t ? '공간에서도 항상 성립해요.' : '직육면체의 모서리 · 면에서 반례를 찾을 수 있어요.');
  }

  return m1Hap('공간에서 직선과 평면의 위치 관계에 대하여', m1HapStmts(r, [(t) => mk('직선', t), (t) => mk('평면직선', t), (t) => mk('평면', t)]),
      '공간의 위치 관계는 직육면체의 모서리와 면을 떠올려 반례가 있는지 확인해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final p = rnd(r, 3, 8), q = rnd(r, 2, 8);
  final v = p * q + 2;
  final badV = _c2(p + q);
  final good1 = 'l 위의 점끼리는 직선 l 하나, m 위의 점끼리는 직선 m 하나이고, l의 점과 m의 점을 이으면 ${p * q}개가 생기므로 $v이다. 따라서 답은 $v이다.';
  final good2 = '${p + q}개의 점에서 두 점을 고르면 $badV가지이지만 l 위의 ${_c2(p)}가지는 직선 l 하나, m 위의 ${_c2(q)}가지는 직선 m 하나이므로 $badV − ${_c2(p)} − ${_c2(q)} + 2 = $v이다. 따라서 답은 $v이다.';
  final bad = '${p + q}개의 점에서 두 점을 고르는 방법은 {${p + q} × ${p + q - 1}/2} = $badV이므로 직선도 $badV개이다. 따라서 답은 $badV이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('평행한 두 직선 l, m 위에 각각 서로 다른 $p개, $q개의 점이 있다. 이 ${p + q}개의 점 중 두 점을 골라 만들 수 있는 서로 다른 직선의 개수는?', sound == 1 ? bad : good1, sound != 1,
      sound == 2 ? bad : good2, sound != 2, '$v',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 $v개예요.' : '같은 직선 위의 점들은 어느 두 점을 골라도 같은 직선이에요. 바른 답은 $v개예요.', '「두 점을 고르는 방법의 수」에서 같은 직선이 되는 경우를 하나로 묶어요.', '같은 직선 위의 점 여러 개에서 고른 두 점은 모두 같은 직선이니 여러 번 센 것을 하나로 줄여야 해요.'));
}

ElemAdvancedItem m1GeoLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4ClockInv(r),
      1 => _lv4Count(r),
      2 => _lv4Bisect(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1GeoLadder = ElemAdvancedLadder(
  unitId: 'm1-geo',
  treeId: '중1-도형-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '도형의 개수 · 중점 · 맞꼭지각',
      summary: '점으로 만들 수 있는 직선 · 반직선 · 선분을 세고, 중점으로 선분의 길이를 구하고, 맞꼭지각과 평각으로 각을 구해요.',
      typeTitles: const ['직선 · 반직선 · 선분 세기', '중점과 길이', '맞꼭지각 · 평각', '〈보기〉 기본 도형', '풀이 1 vs 풀이 2'],
      seconds: 75,
      gen: m1GeoLv2,
      guideSource: m1GeoGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '시계의 각 · 평행선의 성질 · 각기둥의 위치 관계',
      summary: '시침과 분침이 이루는 각을 구하고, 평행선의 동위각 · 엇각을 이용하고, 각기둥에서 모서리 사이의 위치 관계를 판단해요.',
      typeTitles: const ['시계의 각', '평행선과 각', '각기둥의 위치 관계', '〈보기〉 직육면체', '풀이 1 vs 풀이 2'],
      seconds: 95,
      gen: m1GeoLv3,
      guideSource: m1GeoGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '정해진 각이 되는 시각 · 점과 도형의 개수 · 각의 이등분',
      summary: '두 바늘이 정해진 각을 이루는 시각을 구하고, 같은 직선 위의 점을 구분해 도형을 세고, 이등분선 · 비로 각을 구해요.',
      typeTitles: const ['정해진 각이 되는 시각', '두 직선 위의 점', '각의 이등분 · 비', '〈보기〉 공간의 위치 관계', '풀이 1 vs 풀이 2'],
      seconds: 115,
      gen: m1GeoLv4,
      guideSource: m1GeoGuideLv4,
    ),
  ],
);
