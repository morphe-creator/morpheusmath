/// 중2 2학기 — 도형의 닮음(닮음비, 삼각형의 닮음 조건, 평행선과 선분의 길이의 비, 중점연결, 무게중심) (중2 과정 grade 8).
///
/// 개념 화면은 docs/elementary_concepts/m2-similar.md 에서 읽고 연습 단계만 여기서 만든다.
/// 길이 · 넓이 · 부피는 정수로 두고, 대응변 · 평행선 길이 문항 일부만 분모 2~9의 기약분수 답을 섞는다(2026-11-30).
/// 그림은 실제 좌표로 그린다(mid2_geo_kit.dart).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

const _jong = [true, true, false, true, false, false, true, true, true, false];

/// 수 뒤의 「이/가」.
String _ig(int n) => _jong[n % 10] ? '이' : '가';

/// 수 뒤의 「이에요/예요」.
String _yo(int n) => _jong[n % 10] ? '이에요' : '예요';

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

/// 화면용 기약분수 {a/b} (나누어떨어지면 자연수).
String _fs(int n, int d) {
  final g = _gcd(n, d);
  return d ~/ g == 1 ? '${n ~/ g}' : '{${n ~/ g}/${d ~/ g}}';
}

/// 답이 양의 기약분수 `a/b`(나누어떨어지면 자연수)인 길이 문항.
ElemProblem _fq(String prompt, int n, int d, String explanation, {ElemFigure? figure}) {
  final g = _gcd(n, d);
  final (a, b) = (n ~/ g, d ~/ g);
  return ElemProblem(prompt: prompt, answer: b == 1 ? '$a' : '$a/$b', explanation: explanation, figure: figure);
}

/// 서로소이고 m < n 인 닮음비.
(int, int) _ratio(Random r, {int maxN = 5}) {
  while (true) {
    final m = rnd(r, 1, maxN - 1), n = rnd(r, m + 1, maxN);
    if (_gcd(m, n) == 1) return (m, n);
  }
}

/// 닮은 두 삼각형 ABC(밑변 [s1]) · DEF(밑변 [s2]). ∠B = [b]°, ∠C = [c]°.
Map<String, GeoPt> _pair(num b, num c, num s1, num s2) {
  final a = gApex(b, c, base: s1), dx = s1 + 2.0;
  final d = gApex(b, c, base: s2);
  return {
    'A': a, 'B': (0, 0), 'C': (s1.toDouble(), 0),
    'D': (d.$1 + dx, d.$2), 'E': (dx, 0), 'F': (dx + s2, 0),
  };
}

/// 세 변 BC = [a], CA = [b], AB = [c] 인 삼각형.
Map<String, GeoPt> _bySides(num a, num b, num c) => {'A': gApexBySides(a, b, c), 'B': (0, 0), 'C': (a.toDouble(), 0)};

/// 꼭지각 ∠A = [angA]°, AB = [ab], AC = [ac] 인 삼각형(B 원점, AB 는 왼쪽 위로).
Map<String, GeoPt> _byAngleA(num angA, num ab, num ac) {
  // A 를 원점에 두고 만든 뒤 B 가 원점이 되게 옮긴다.
  final b = gPolar(ab, 250), c = gPolar(ac, 250 + angA);
  final shift = b;
  return {'A': gSub((0, 0), shift), 'B': (0, 0), 'C': gSub(c, shift)};
}

/// 정육면체(겨냥도) 두 개: 한 모서리 [s1], [s2]. 꼭짓점 이름은 숨김(소문자).
ElemGeoFigure _cubes(num s1, num s2, {bool box = false}) {
  Map<String, GeoPt> cube(num s, double x0, List<String> n) {
    final w = s.toDouble(), h = box ? s * 0.6 : s.toDouble(), d = s * 0.45;
    final o = <GeoPt>[(x0, 0), (x0 + w, 0), (x0 + w, h), (x0, h)];
    final back = [for (final p in o) gAdd(p, (d, d))];
    return {for (var i = 0; i < 4; i++) n[i]: o[i], for (var i = 0; i < 4; i++) n[i + 4]: back[i]};
  }

  final a = cube(s1, 0, 'abcdefgh'.split('')), b = cube(s2, s1 * 1.6 + 2, 'ijklmnop'.split(''));
  List<String> edges(String n) => [
        '${n[0]}${n[1]}', '${n[1]}${n[2]}', '${n[2]}${n[3]}', '${n[3]}${n[0]}',
        '${n[1]}${n[5]}', '${n[2]}${n[6]}', '${n[3]}${n[7]}', '${n[5]}${n[6]}', '${n[6]}${n[7]}',
      ];
  return geoFig({...a, ...b}, seg: [...edges('abcdefgh'), ...edges('ijklmnop')], dash: const ['ae', 'ef', 'eh', 'im', 'mn', 'mp']);
}

// ───────────────────────── 01 닮음의 뜻과 닮음비 ─────────────────────────

final ElemTree _m2Sim1 = manuscriptTree(
  id: '중2-닮음-01',
  title: '닮음의 뜻과 닮음비',
  codes: const ['9수03-12'],
  summary: '모양이 같으면 크기가 같아도 달라도 닮음이에요. 대응변 길이의 비가 닮음비이고, 1 : 1도 가능해요. 넓이의 비는 닮음비의 제곱이고, 부피의 비는 세제곱이에요.',
  legacy: const ['M-GEO-40'],
  stages: [
    stage('중2-닮음-01', 'compute', _c, '닮음비와 대응변 · 대응각', 16, 'M2-SIM-01-C', (r, i) {
      int sb(int seed) => geoShape(seed, 40, 80);
      int sc(int seed) => geoShape(seed * 3 + 1, 35, 60);
      switch (i % 4) {
        case 0:
          if (i % 8 == 4) {
            // AB가 m의 배수가 아니면 DE = AB × n ÷ m 은 기약분수(분모 2~4).
            while (true) {
              final (m, n) = _ratio(r);
              final ab = rnd(r, 3, 15);
              if (ab % m == 0 || ab * n ~/ _gcd(ab * n, m) > 50) continue;
              final pts = _pair(sb(m * 7 + n + ab), sc(ab + m), 2.0 * m, 2.0 * n);
              return _fq('△ABC ∽ △DEF이고 닮음비가 $m : $n일 때, AB = $ab cm이면 DE의 길이는 몇 cm일까요?', ab * n, m,
                  '대응변의 길이의 비가 닮음비예요. $ab : DE = $m : $n이므로 DE = $ab × $n ÷ $m = ${_fs(ab * n, m)} (cm)',
                  figure: geoFig(pts, poly: 'ABC', seg: const ['DE', 'EF', 'FD'], side: [('AB', '$ab cm'), ('DE', '?')]));
            }
          }
          final (m, n) = _ratio(r);
          final k = rnd(r, 1, 5);
          final pts = _pair(sb(m * 7 + n + k), sc(k + m), 2.0 * m, 2.0 * n);
          return numQ('△ABC ∽ △DEF이고 닮음비가 $m : $n일 때, AB = ${m * k} cm이면 DE의 길이는 몇 cm일까요?', n * k,
              '대응변의 길이의 비가 닮음비예요. ${m * k} : DE = $m : $n이므로 DE = ${m * k} × $n ÷ $m = ${n * k} (cm)',
              figure: geoFig(pts, poly: 'ABC', seg: const ['DE', 'EF', 'FD'], side: [('AB', '${m * k} cm'), ('DE', '?')]));
        case 1:
          final (m, n) = _ratio(r, maxN: 7);
          final k = rnd(r, 2, 4);
          final pts = _pair(sb(m * 7 + n + k), sc(k + n), 2.0 * m, 2.0 * n);
          final ans = '$m : $n';
          final wrong = <String>{'$n : $m', '${m * k} : ${n * k}', '$m : ${n + 1}', '${m + 1} : $n'}..remove(ans);
          return midChoiceQ(r, '△ABC ∽ △DEF이고 BC = ${m * k} cm, EF = ${n * k} cm일 때, △ABC와 △DEF의 닮음비를 가장 간단한 자연수의 비로 나타내면?', ans,
              wrong.where((w) => !w.contains(' 0') && w != ans).toList(), 'BC와 EF가 대응변이에요. ${m * k} : ${n * k} = $m : $n',
              figure: geoFig(pts, poly: 'ABC', seg: const ['DE', 'EF', 'FD'], side: [('BC', '${m * k} cm'), ('EF', '${n * k} cm')]));
        case 2:
          final b = rnd(r, 40, 80), c = rnd(r, 35, 140 - b);
          final a = 180 - b - c;
          final (m, n) = _ratio(r);
          final pts = _pair(b, c, 2.0 * m, 2.0 * n);
          return numQ('△ABC ∽ △DEF이고 ∠A = $a°, ∠B = $b°일 때, ∠F의 크기는?', c,
              '∠F는 ∠C와 대응각이라 크기가 같아요. ∠C = 180° − $a° − $b° = $c°이므로 ∠F = $c°',
              figure: geoFig(pts, poly: 'ABC', seg: const ['DE', 'EF', 'FD'], ang: [('CAB', '$a°'), ('ABC', '$b°'), ('DFE', '?')]));
        default:
          final (m, n) = _ratio(r);
          final k = rnd(r, 3, 12);
          final pts = _pair(sb(m * 7 + n + k), sc(k), 2.0 * m, 2.0 * n);
          return numQ('△ABC ∽ △DEF이고 닮음비가 $m : $n${_yo(n)}. △ABC의 둘레의 길이가 ${m * k} cm일 때, △DEF의 둘레의 길이는 몇 cm일까요?', n * k,
              '둘레의 길이의 비도 닮음비와 같아요. ${m * k} × $n ÷ $m = ${n * k} (cm)',
              figure: geoFig(pts, poly: 'ABC', seg: const ['DE', 'EF', 'FD']));
      }
    }),
    stage('중2-닮음-01', 'compute2', _c, '넓이의 비와 부피의 비', 16, 'M2-SIM-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final (m, n) = _ratio(r);
          final k = rnd(r, 1, 6);
          final b = geoShape(m * 10 + n, 45, 75), c = geoShape(k, 40, 70);
          return numQ('닮음비가 $m : $n인 두 닮은 삼각형에서 작은 삼각형의 넓이가 ${m * m * k} cm²일 때, 큰 삼각형의 넓이는 몇 cm²일까요?', n * n * k,
              '넓이의 비는 닮음비의 제곱 ${m * m} : ${n * n}${_yo(n * n)}. ${m * m * k} × ${n * n} ÷ ${m * m} = ${n * n * k} (cm²)',
              figure: geoFig(_pair(b, c, 2.0 * m, 2.0 * n), poly: 'ABC', seg: const ['DE', 'EF', 'FD']));
        case 1:
          final (m, n) = _ratio(r, maxN: 7);
          final ans = '$m : $n';
          final b = geoShape(m + n, 45, 75);
          return midChoiceQ(r, '두 닮은 삼각형의 넓이의 비가 ${m * m} : ${n * n}일 때, 닮음비는?', ans, ['${m * m} : ${n * n}', '$n : $m', '${m * m * m} : ${n * n * n}'],
              '넓이의 비가 닮음비의 제곱이에요. ${m * m} = $m × $m, ${n * n} = $n × $n이므로 닮음비는 $m : $n',
              figure: geoFig(_pair(b, 60, 2.0 * m, 2.0 * n), poly: 'ABC', seg: const ['DE', 'EF', 'FD']));
        case 2:
          final (m, n) = _ratio(r, maxN: 4);
          final k = rnd(r, 1, 6);
          return numQ('닮음비가 $m : $n인 두 닮은 직육면체에서 작은 직육면체의 부피가 ${m * m * m * k} cm³일 때, 큰 직육면체의 부피는 몇 cm³일까요?', n * n * n * k,
              '부피의 비는 닮음비의 세제곱 ${m * m * m} : ${n * n * n}${_yo(n * n * n)}. ${m * m * m * k} × ${n * n * n} ÷ ${m * m * m} = ${n * n * n * k} (cm³)',
              figure: _cubes(m * 2, n * 2, box: true));
        default:
          final (m, n) = _ratio(r, maxN: 6);
          final k = rnd(r, 1, 3);
          final vol = r.nextBool();
          final ans = vol ? '${m * m * m} : ${n * n * n}' : '${m * m} : ${n * n}';
          final pool = <String>{'$m : $n', '${m * m} : ${n * n}', '${m * m * m} : ${n * n * n}', '${n * n} : ${m * m}'}..remove(ans);
          return midChoiceQ(r, '한 모서리의 길이가 각각 ${m * k} cm, ${n * k} cm인 두 정육면체의 ${vol ? '부피' : '겉넓이'}의 비를 가장 간단한 자연수의 비로 나타내면?', ans, pool.toList(),
              '닮음비가 $m : $n이므로 ${vol ? '부피의 비는 세제곱' : '겉넓이의 비는 제곱'}인 $ans${_yo(int.parse(ans.split(' ').last))}.',
              figure: _cubes(m * k, n * k));
      }
    }),
  ],
);

// ───────────────────────── 02 삼각형의 닮음 조건 ─────────────────────────

const _conds = ['SSS 닮음', 'SAS 닮음', 'AA 닮음', '닮음이라고 할 수 없다'];
const _condExtra = 'ASA 닮음'; // 합동 조건을 닮음으로 잘못 옮긴 오답

final ElemTree _m2Sim2 = manuscriptTree(
  id: '중2-닮음-02',
  title: '삼각형의 닮음 조건',
  codes: const ['9수03-12'],
  summary: '세 쌍의 대응변의 길이의 비가 같거나(SSS), 두 쌍의 대응변의 길이의 비와 그 끼인각이 같거나(SAS), 두 쌍의 대응각이 같으면(AA) 두 삼각형은 닮음이에요.',
  legacy: const ['M-GEO-39'],
  stages: [
    stage('중2-닮음-02', 'compute', _c, '닮음 조건 찾기', 16, 'M2-SIM-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          final (m, n) = _ratio(r);
          final kind = r.nextInt(4);
          final sides = _pick(r, const [(2, 3, 4), (3, 4, 5), (3, 5, 7), (4, 5, 6), (2, 4, 5), (3, 4, 6)]);
          final (p, q, s) = (sides.$1 * m, sides.$2 * m, sides.$3 * m);
          final (p2, q2, s2) = (sides.$1 * n, sides.$2 * n, sides.$3 * n);
          final ang = rnd(r, 40, 80), ang2 = rnd(r, 30, 140 - ang);
          final (text, why) = switch (kind) {
            0 => ('AB = $p cm, BC = $q cm, CA = $s cm, DE = $p2 cm, EF = $q2 cm, FD = $s2 cm', '세 쌍의 대응변의 길이의 비가 모두 $m : $n${_yo(n)}.'),
            1 => ('AB = $p cm, BC = $q cm, DE = $p2 cm, EF = $q2 cm이고 ∠B와 ∠E가 모두 $ang°', '두 쌍의 대응변의 길이의 비가 $m : $n이고 그 끼인각 ∠B와 ∠E가 같아요.'),
            2 => ('∠A = $ang°, ∠B = $ang2°, ∠D = $ang°, ∠E = $ang2°', '두 쌍의 대응각의 크기가 각각 같아요.'),
            _ => ('AB = $p cm, BC = $q cm, CA = $s cm, DE = $p2 cm, EF = $q2 cm, FD = ${s2 + 1} cm', 'AB : DE와 BC : EF는 $m : $n인데 CA : FD는 $s : ${s2 + 1}${_ig(s2 + 1)} 되어 같지 않아요.'),
          };
          return midChoiceQ(r, '△ABC와 △DEF에서 $text일 때, 두 삼각형이 닮음인 조건은?', _conds[kind], [for (var k = 0; k < 4; k++) if (k != kind) _conds[k], _condExtra], why);
        case 1:
          // △ACD ∽ △ABC (∠A 공통, ∠ACD = ∠ABC) → AC² = AD × AB
          while (true) {
            final c = rnd(r, 4, 12), p = rnd(r, 2, c - 1);
            if (c * c % p != 0) continue;
            final ab = c * c ~/ p;
            if (ab > 3 * c || ab >= c + 2 * c) continue;
            final angA = geoShape(c + p, 50, 75);
            final pts = _byAngleA(angA, ab, c);
            pts['D'] = gLerp(pts['A']!, pts['B']!, p / ab);
            return numQ('△ABC의 변 AB 위에 ∠ACD와 ∠ABC의 크기가 같도록 점 D를 잡았어요. AC = $c cm, AD = $p cm일 때, AB의 길이는 몇 cm일까요?', ab,
                '△ACD와 △ABC는 ∠A가 공통이고 ∠ACD = ∠ABC라서 AA 닮음이에요. AD : AC = AC : AB, $p : $c = $c : AB, AB = ${c * c} ÷ $p = $ab (cm)',
                figure: geoFig(pts, poly: 'ABC', seg: const ['CD'], ang: const [('ACD', '•'), ('ABC', '•')], side: [('AC', '$c cm'), ('AD', '$p cm')]));
          }
        case 2:
          while (true) {
            final (m, n) = _ratio(r);
            final u = rnd(r, 2, 5), v = rnd(r, 2, 5), w = rnd(r, 2, 5);
            if (u == v || n * w >= n * u + n * v || n * u >= n * v + n * w || n * v >= n * u + n * w) continue;
            if (m * v >= n * u || m * u >= n * v) continue;
            final pts = _bySides(n * w, n * v, n * u);
            pts['D'] = gLerp(pts['A']!, pts['B']!, m * v / (n * u));
            pts['E'] = gLerp(pts['A']!, pts['C']!, m * u / (n * v));
            return numQ('△ABC에서 AB = ${n * u} cm, AC = ${n * v} cm이고, 변 AB 위의 점 D와 변 AC 위의 점 E에 대하여 AD = ${m * v} cm, AE = ${m * u} cm예요. DE = ${m * w} cm일 때, BC의 길이는 몇 cm일까요?', n * w,
                'AD : AC = AE : AB = $m : $n이고 ∠A가 공통이라 △ADE ∽ △ACB (SAS 닮음)예요. DE : CB = $m : $n이므로 BC = ${m * w} × $n ÷ $m = ${n * w} (cm)',
                figure: geoFig(pts, poly: 'ABC', seg: const ['DE'], side: [('AB', '${n * u} cm'), ('AC', '${n * v} cm'), ('AD', '${m * v} cm'), ('AE', '${m * u} cm'), ('DE', '${m * w} cm')]));
          }
        default:
          while (true) {
            final h = rnd(r, 2, 12), p = rnd(r, 1, h);
            if (h * h % p != 0) continue;
            final q = h * h ~/ p;
            if (q == p || q > 40) continue;
            final pts = <String, GeoPt>{'A': (p.toDouble(), h.toDouble()), 'B': (0, 0), 'C': ((p + q).toDouble(), 0), 'D': (p.toDouble(), 0)};
            return numQ('∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, BD = $p cm, CD = $q cm이면 AD의 길이는 몇 cm일까요?', h,
                '△DBA ∽ △DAC (AA 닮음)라서 BD : AD = AD : CD예요. AD × AD = $p × $q = ${p * q}이므로 AD = $h cm',
                figure: geoFig(pts, poly: 'ABC', seg: const ['AD'], right: const ['BAC', 'ADB'], side: [('BD', '$p cm'), ('CD', '$q cm')]));
          }
      }
    }),
    stage('중2-닮음-02', 'compute2', _c, '닮음의 활용', 16, 'M2-SIM-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final h = rnd(r, 1, 3), s = rnd(r, 1, 4), big = rnd(r, 4, 20);
            if (h == s || big * h % s != 0 || big == s) continue;
            final tree = big * h ~/ s;
            if (tree > 30) continue;
            final pts = <String, GeoPt>{
              'A': (0, h.toDouble()), 'B': (0, 0), 'C': (s.toDouble(), 0),
              'D': (s + 2.0, tree * 1.0), 'E': (s + 2.0, 0), 'F': (s + 2.0 + big, 0),
            };
            return numQ('같은 시각에 높이가 $h m인 막대의 그림자의 길이는 $s m이고, 나무의 그림자의 길이는 $big m예요. 나무의 높이는 몇 m일까요?', tree,
                '햇빛이 같은 각도로 비치니 막대와 나무가 만드는 두 직각삼각형은 AA 닮음이에요. 높이 : 그림자 = $h : $s, 나무의 높이 = $big × $h ÷ $s = $tree (m)',
                figure: geoFig(pts, seg: const ['AB', 'BC', 'CA', 'DE', 'EF', 'FD'], right: const ['ABC', 'DEF'], side: [('AB', '$h m'), ('BC', '$s m'), ('EF', '$big m'), ('DE', '?')]));
          }
        case 1:
          final n = rnd(r, 1, 30) * 2;
          return numQ('축척이 1 : 50000인 지도에서 두 지점 사이의 거리가 $n cm일 때, 실제 거리는 몇 km일까요?', n ~/ 2,
              '실제 거리는 $n × 50000 = ${n * 50000} (cm)예요. 100000 cm가 1 km이므로 ${n ~/ 2} km');
        case 2:
          while (true) {
            final c = rnd(r, 3, 15), p = rnd(r, 1, c - 1);
            if (c * c % p != 0) continue;
            final bc = c * c ~/ p;
            if (bc > 45) continue;
            final h = sqrt(c * c - p * p);
            final pts = <String, GeoPt>{'A': (p.toDouble(), h), 'B': (0, 0), 'C': (bc.toDouble(), 0), 'D': (p.toDouble(), 0)};
            return numQ('∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, BD = $p cm, BC = $bc cm이면 AB의 길이는 몇 cm일까요?', c,
                '△ABC ∽ △DBA (AA 닮음)라서 AB : BC = BD : AB예요. AB × AB = $p × $bc = ${p * bc}이므로 AB = $c cm',
                figure: geoFig(pts, poly: 'ABC', seg: const ['AD'], right: const ['BAC', 'ADB'], side: [('BD', '$p cm'), ('BC', '$bc cm')]));
          }
        default:
          while (true) {
            final c = rnd(r, 3, 15), bc = rnd(r, c + 1, 45);
            if (c * c % bc != 0) continue;
            final cd = c * c ~/ bc;
            final h = sqrt(c * c - cd * cd);
            final pts = <String, GeoPt>{'A': (bc - cd.toDouble(), h), 'B': (0, 0), 'C': (bc.toDouble(), 0), 'D': (bc - cd.toDouble(), 0)};
            return numQ('∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, AC = $c cm, BC = $bc cm이면 CD의 길이는 몇 cm일까요?', cd,
                '△ABC ∽ △DAC (AA 닮음)라서 AC : BC = CD : AC예요. CD = $c × $c ÷ $bc = $cd (cm)',
                figure: geoFig(pts, poly: 'ABC', seg: const ['AD'], right: const ['BAC', 'ADC'], side: [('AC', '$c cm'), ('BC', '$bc cm')]));
          }
      }
    }),
  ],
);

// ───────────────────────── 03 평행선과 선분의 길이의 비 ─────────────────────────

/// 변 AB 위의 D, AC 위의 E (DE // BC). AD : DB = AE : EC = m : n. AB 를 [ab], AC 를 [ac] 로 둔다.
Map<String, GeoPt> _deTri(num angA, num ab, num ac, num t) {
  final p = _byAngleA(angA, ab, ac);
  p['D'] = gLerp(p['A']!, p['B']!, t);
  p['E'] = gLerp(p['A']!, p['C']!, t);
  return p;
}

const _isPar = '평행하다';
const _notPar = '평행하지 않다';

/// 평행한 세 직선(가로)과 두 직선: 한 직선 위 A, B, C (AB = [a], BC = [b]), 다른 직선 위 D, E, F (DE = [c]).
ElemGeoFigure _threeLines(int a, int b, int c, {required String efLabel}) {
  final f = b * c / a;
  late GeoPt pa, pb, pc, pd, pe, pf;
  if (a <= c) {
    // 첫 직선을 세로로: 간격 a, b. 둘째 직선의 기울기로 DE = c.
    final sn = a / c, cs = sqrt(1 - sn * sn);
    pa = (0, a + b.toDouble());
    pb = (0, b.toDouble());
    pc = (0, 0);
    pd = (3, a + b.toDouble());
    pe = (3 + c * cs, b.toDouble());
    pf = (3 + (c + f) * cs, 0);
  } else {
    final sn = c / a, cs = sqrt(1 - sn * sn);
    final h1 = c.toDouble(), h2 = f;
    pa = (0, h1 + h2);
    pb = (a * cs, h2);
    pc = ((a + b) * cs, 0);
    pd = (pc.$1 + 3, h1 + h2);
    pe = (pc.$1 + 3, h2);
    pf = (pc.$1 + 3, 0);
  }
  final xs = [pa, pb, pc, pd, pe, pf].map((p) => p.$1);
  final lo = xs.reduce(min) - 1.5, hi = xs.reduce(max) + 1.5;
  return geoFig({
    'A': pa, 'B': pb, 'C': pc, 'D': pd, 'E': pe, 'F': pf,
    'p': (lo, pa.$2), 'q': (hi, pa.$2), 's': (lo, pb.$2), 't': (hi, pb.$2), 'u': (lo, 0), 'v': (hi, 0),
  }, seg: const ['pq', 'st', 'uv', 'AC', 'DF'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('DE', '$c cm'), ('EF', efLabel)]);
}

final ElemTree _m2Sim3 = manuscriptTree(
  id: '중2-닮음-03',
  title: '평행선과 선분의 길이의 비',
  codes: const ['9수03-13'],
  summary: '삼각형의 한 변에 평행한 직선은 다른 두 변을 같은 비로 나누고, 두 변의 중점을 이은 선분은 나머지 변과 평행하고 길이는 그 절반이에요.',
  legacy: const ['M-GEO-75', 'M-GEO-31'],
  stages: [
    stage('중2-닮음-03', 'compute', _c, '평행선과 선분의 길이의 비', 16, 'M2-SIM-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final (m, n) = _ratio(r);
          final s = rnd(r, 1, 4), t = rnd(r, 1, 4);
          final pts = _deTri(geoShape(s * 5 + t, 50, 75), (m + n) * s, (m + n) * t, m / (m + n));
          return numQ('△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE // BC이고 AD = ${m * s} cm, DB = ${n * s} cm, AE = ${m * t} cm일 때, EC의 길이는 몇 cm일까요?', n * t,
              'DE // BC이면 AD : DB = AE : EC예요. ${m * s} : ${n * s} = ${m * t} : EC, EC = ${n * t} cm',
              figure: geoFig(pts, poly: 'ABC', seg: const ['DE'], side: [('AD', '${m * s} cm'), ('DB', '${n * s} cm'), ('AE', '${m * t} cm'), ('EC', '?')]));
        case 1:
          final (m, n) = _ratio(r);
          final s = rnd(r, 1, 3), w = rnd(r, 1, 4);
          final ab = (m + n) * s;
          final pts = _deTri(geoShape(s + w * 3, 50, 75), ab, geoShape(m + n + w, 5, 9), m / (m + n));
          return numQ('△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE // BC이고 AD = ${m * s} cm, AB = $ab cm, DE = ${m * w} cm일 때, BC의 길이는 몇 cm일까요?', (m + n) * w,
              '△ADE ∽ △ABC (AA 닮음)이고 닮음비는 AD : AB = $m : ${m + n}${_yo(m + n)}. BC = ${m * w} × ${m + n} ÷ $m = ${(m + n) * w} (cm)',
              figure: geoFig(pts, poly: 'ABC', seg: const ['DE'], side: [('AD', '${m * s} cm'), ('AB', '$ab cm'), ('BC', '?')]));
        case 2:
          final (m, n) = _ratio(r);
          final s = rnd(r, 1, 4), t = rnd(r, 1, 4);
          final yes = r.nextBool();
          final ec = yes ? n * t : n * t + 1;
          return choiceQ(r, '△ABC에서 변 AB, AC 위의 점 D, E에 대하여 AD = ${m * s} cm, DB = ${n * s} cm, AE = ${m * t} cm, EC = $ec cm일 때, DE와 BC는 평행할까요?', yes ? _isPar : _notPar, [yes ? _notPar : _isPar],
              yes ? 'AD : DB = AE : EC = $m : $n이라 DE // BC예요.' : 'AD : DB는 $m : $n인데 AE : EC는 ${m * t} : $ec라서 같지 않아요.', count: 2);
        default:
          // 절반은 EF가 기약분수(분모 2~9, 분자 50 이하)가 되게 한다.
          final frac = i % 8 == 7;
          while (true) {
            final a = rnd(r, 2, 9), b = rnd(r, 2, 12), c = rnd(r, 2, 12);
            if (a == c) continue;
            if (frac) {
              if (b * c % a == 0 || b * c ~/ _gcd(b * c, a) > 50) continue;
              return _fq('평행한 세 직선 l, m, n이 두 직선과 만나는 점을 그림과 같이 A, B, C와 D, E, F라 해요. AB = $a cm, BC = $b cm, DE = $c cm일 때, EF의 길이는 몇 cm일까요?', b * c, a,
                  '평행선 사이의 선분의 길이의 비는 같아요. AB : BC = DE : EF, $a : $b = $c : EF, EF = $b × $c ÷ $a = ${_fs(b * c, a)} (cm)',
                  figure: _threeLines(a, b, c, efLabel: '?'));
            }
            if (b * c % a != 0) continue;
            return numQ('평행한 세 직선 l, m, n이 두 직선과 만나는 점을 그림과 같이 A, B, C와 D, E, F라 해요. AB = $a cm, BC = $b cm, DE = $c cm일 때, EF의 길이는 몇 cm일까요?', b * c ~/ a,
                '평행선 사이의 선분의 길이의 비는 같아요. AB : BC = DE : EF, $a : $b = $c : EF, EF = $b × $c ÷ $a = ${b * c ~/ a} (cm)',
                figure: _threeLines(a, b, c, efLabel: '?'));
          }
      }
    }),
    stage('중2-닮음-03', 'compute2', _c, '삼각형의 두 변의 중점을 연결한 선분', 16, 'M2-SIM-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final k = rnd(r, 2, 15);
          final b = geoShape(k, 45, 75), c = geoShape(k + 3, 40, 70);
          final pts = <String, GeoPt>{'A': gApex(b, c, base: 2.0 * k), 'B': (0, 0), 'C': (2.0 * k, 0)};
          pts['M'] = gMid(pts['A']!, pts['B']!);
          pts['N'] = gMid(pts['A']!, pts['C']!);
          return numQ('△ABC에서 두 변 AB, AC의 중점을 각각 M, N이라 할 때, BC = ${2 * k} cm이면 MN의 길이는 몇 cm일까요?', k,
              '두 변의 중점을 이은 선분은 나머지 변과 평행하고 길이는 그 절반이에요. MN = ${2 * k} ÷ 2 = $k (cm)',
              figure: geoFig(pts, poly: 'ABC', seg: const ['MN'], tick: const [('AM', 1), ('MB', 1), ('AN', 2), ('NC', 2)], side: [('BC', '${2 * k} cm')]));
        case 1:
          final k = rnd(r, 2, 15);
          final b = geoShape(k, 45, 75), c = geoShape(k + 5, 40, 70);
          final pts = <String, GeoPt>{'A': gApex(b, c), 'B': (0, 0), 'C': (10, 0)};
          pts['M'] = gMid(pts['A']!, pts['B']!);
          pts['N'] = gMid(pts['A']!, pts['C']!);
          return numQ('△ABC에서 변 AB의 중점 M을 지나고 변 BC에 평행한 직선이 변 AC와 만나는 점을 N이라 할 때, AC = ${2 * k} cm이면 AN의 길이는 몇 cm일까요?', k,
              '한 변의 중점을 지나 다른 한 변에 평행한 직선은 나머지 변의 중점을 지나요. AN = ${2 * k} ÷ 2 = $k (cm)',
              figure: geoFig(pts, poly: 'ABC', seg: const ['MN'], tick: const [('AM', 1), ('MB', 1)], side: [('AC', '${2 * k} cm')]));
        case 2:
          final p = rnd(r, 4, 16), q = rnd(r, 4, 16);
          // 대각선 AC = p (가로), BD = q (기울기 75°), 교점은 AC 의 [t] 지점 · BD 의 [u] 지점.
          final t = geoShape(p, 3, 6) / 10, u = geoShape(q, 3, 6) / 10;
          final o = (p * t, 0.0);
          final dir = gPolar(1, 75);
          final pts = <String, GeoPt>{'A': (0, 0), 'C': (p.toDouble(), 0), 'B': gSub(o, gMul(dir, q * u)), 'D': gAdd(o, gMul(dir, q * (1 - u)))};
          pts['E'] = gMid(pts['A']!, pts['B']!);
          pts['F'] = gMid(pts['B']!, pts['C']!);
          pts['G'] = gMid(pts['C']!, pts['D']!);
          pts['H'] = gMid(pts['D']!, pts['A']!);
          return numQ('두 대각선의 길이가 각각 $p cm, $q cm인 □ABCD의 네 변의 중점을 차례로 이어 만든 사각형의 둘레의 길이는 몇 cm일까요?', p + q,
              '△ABC에서 EF는 AC의 절반, △ACD에서 HG도 AC의 절반이에요. 같은 방법으로 EH와 FG는 BD의 절반이라 둘레 = $p + $q = ${p + q} (cm)',
              figure: geoFig(pts, poly: 'ABCD', seg: const ['EF', 'FG', 'GH', 'HE'], dash: const ['AC', 'BD'], side: [('AC', '$p cm'), ('BD', '$q cm')]));
        default:
          while (true) {
            final a = rnd(r, 4, 16), b = rnd(r, 4, 16), c = rnd(r, 4, 16);
            if ((a + b + c).isOdd || a >= b + c || b >= a + c || c >= a + b) continue;
            final pts = _bySides(a, b, c);
            pts['D'] = gMid(pts['B']!, pts['C']!);
            pts['E'] = gMid(pts['C']!, pts['A']!);
            pts['F'] = gMid(pts['A']!, pts['B']!);
            return numQ('세 변의 길이가 각각 $a cm, $b cm, $c cm인 삼각형의 세 변의 중점을 이어 만든 삼각형의 둘레의 길이는 몇 cm일까요?', (a + b + c) ~/ 2,
                '중점을 이은 세 선분은 각각 마주 보는 변의 절반이에요. ($a + $b + $c) ÷ 2 = ${(a + b + c) ~/ 2} (cm)',
                figure: geoFig(pts, poly: 'ABC', seg: const ['DE', 'EF', 'FD'], side: [('BC', '$a cm'), ('CA', '$b cm'), ('AB', '$c cm')]));
          }
      }
    }),
  ],
);

// ───────────────────────── 04 삼각형의 무게중심 ─────────────────────────

/// 삼각형 ABC 와 중점 D(BC) · E(CA) · F(AB), 무게중심 G.
Map<String, GeoPt> _centroid(num b, num c, {num base = 12}) {
  final a = gApex(b, c, base: base);
  final p = <String, GeoPt>{'A': a, 'B': (0, 0), 'C': (base.toDouble(), 0)};
  p['D'] = gMid(p['B']!, p['C']!);
  p['E'] = gMid(p['C']!, p['A']!);
  p['F'] = gMid(p['A']!, p['B']!);
  p['G'] = ((a.$1 + base) / 3, a.$2 / 3);
  return p;
}

final ElemTree _m2Sim4 = manuscriptTree(
  id: '중2-닮음-04',
  title: '삼각형의 무게중심',
  codes: const ['9수03-14'],
  summary: '세 중선은 한 점(무게중심)에서 만나고, 무게중심은 각 중선을 꼭짓점으로부터 2 : 1로 나눠요. 세 중선은 삼각형을 넓이가 같은 여섯 조각으로 나눠요.',
  legacy: const ['M-GEO-30', 'M-GEO-76'],
  stages: [
    stage('중2-닮음-04', 'compute', _c, '무게중심과 중선의 길이', 14, 'M2-SIM-04-C', (r, i) {
      final k = rnd(r, 1, 20);
      final pts = _centroid(geoShape(k + i % 3, 50, 75), geoShape(k * 3, 45, 70));
      switch (i % 3) {
        case 0:
          final (given, gv, ask, av) = _pick(r, [('AD', 3 * k, 'AG', 2 * k), ('AD', 3 * k, 'GD', k), ('AG', 2 * k, 'GD', k), ('GD', k, 'AD', 3 * k)]);
          return numQ('△ABC의 무게중심을 G, 중선을 AD라 할 때, $given = $gv cm이면 $ask의 길이는 몇 cm일까요?', av,
              '무게중심은 중선을 꼭짓점으로부터 2 : 1로 나눠요. AG : GD : AD = 2 : 1 : 3이므로 $ask = $av cm',
              figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['AD'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1)], side: [(given, '$gv cm')])));
        case 1:
          return numQ('△ABC의 무게중심을 G, 변 AC의 중점을 E라 할 때, BG = ${2 * k} cm이면 GE의 길이는 몇 cm일까요?', k,
              'BE는 중선이고 BG : GE = 2 : 1이에요. GE = ${2 * k} ÷ 2 = $k (cm)',
              figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['BE'], dot: const ['G'], tick: const [('AE', 1), ('EC', 1)], side: [('BG', '${2 * k} cm')])));
        default:
          final pts2 = Map<String, GeoPt>.of(pts);
          final g = pts['G']!;
          pts2['P'] = gMeet(g, (1, 0), pts['A']!, gSub(pts['B']!, pts['A']!));
          pts2['Q'] = gMeet(g, (1, 0), pts['A']!, gSub(pts['C']!, pts['A']!));
          return numQ('△ABC의 무게중심 G를 지나고 변 BC에 평행한 직선이 두 변 AB, AC와 만나는 점을 각각 P, Q라 할 때, BC = ${3 * k} cm이면 PQ의 길이는 몇 cm일까요?', 2 * k,
              'AG : AD = 2 : 3이라 △APQ ∽ △ABC의 닮음비도 2 : 3이에요. PQ = ${3 * k} × 2 ÷ 3 = ${2 * k} (cm)',
              figure: geoUsed(geoFig(pts2, poly: 'ABC', seg: const ['PQ'], dot: const ['G'], side: [('BC', '${3 * k} cm'), ('PQ', '?')])))
              .withSolution(geoFig(pts2, poly: 'ABC', seg: const ['PQ'], dash: const ['AD'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1)], side: [('BC', '${3 * k} cm')]));
      }
    }),
    stage('중2-닮음-04', 'compute2', _c, '무게중심과 넓이', 14, 'M2-SIM-04-C2', (r, i) {
      final k = rnd(r, 2, 15);
      final pts = _centroid(geoShape(k + i % 4, 50, 75), geoShape(k * 3, 45, 70));
      switch (i % 4) {
        case 0:
          return numQ('넓이가 ${6 * k} cm²인 △ABC의 무게중심을 G라 할 때, △GAB의 넓이는 몇 cm²일까요?', 2 * k,
              '△GAB, △GBC, △GCA의 넓이는 모두 같아서 △ABC의 3분의 1이에요. ${6 * k} ÷ 3 = ${2 * k} (cm²)',
              figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['GA', 'GB'], dot: const ['G'])))
              .withSolution(geoFig(pts, poly: 'ABC', seg: const ['GA', 'GB', 'GC'], dot: const ['G']));
        case 1:
          return numQ('넓이가 ${6 * k} cm²인 △ABC의 무게중심을 G, 변 BC의 중점을 D라 할 때, △GBD의 넓이는 몇 cm²일까요?', k,
              '세 중선이 △ABC를 넓이가 같은 6개의 삼각형으로 나눠요. ${6 * k} ÷ 6 = $k (cm²)',
              figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['AD', 'BG'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1)])))
              .withSolution(geoFig(pts, poly: 'ABC', seg: const ['AD', 'BE', 'CF'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1)]));
        case 2:
          return numQ('△ABC의 무게중심을 G라 할 때, △GBC의 넓이가 $k cm²이면 △ABC의 넓이는 몇 cm²일까요?', 3 * k,
              '△GBC는 △ABC의 3분의 1이에요. $k × 3 = ${3 * k} (cm²)',
              figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['GB', 'GC'], dot: const ['G'])));
        default:
          return numQ('넓이가 ${6 * k} cm²인 △ABC의 무게중심을 G, 두 변 BC, CA의 중점을 각각 D, E라 할 때, □GDCE의 넓이는 몇 cm²일까요?', 2 * k,
              '□GDCE는 넓이가 같은 6조각 중 2개(△GDC, △GCE)예요. ${6 * k} ÷ 6 × 2 = ${2 * k} (cm²)',
              figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['AD', 'BE'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1), ('CE', 2), ('EA', 2)])))
              .withSolution(geoFig(pts, poly: 'ABC', seg: const ['AD', 'BE', 'GC'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1), ('CE', 2), ('EA', 2)]));
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m2SimApplied = appliedTree(
  id: '중2-닮음-응용',
  title: '도형의 닮음 응용·심화',
  codes: const ['9수03-12', '9수03-13', '9수03-14'],
  summary: '닮음비로 길이 · 넓이 · 부피를 구하고, 평행선이 여러 개인 그림과 무게중심이 있는 그림에서 닮은 삼각형을 찾아 이어서 풀어요.',
  legacy: const ['M-GEO-74'],
  remember: '닮음비 m : n → 넓이의 비 m² : n², 부피의 비 m³ : n³ · 무게중심은 중선을 2 : 1로 나눈다',
  core: '평행선이 보이면 닮은 삼각형, 닮음비를 먼저 구한다',
  typePrefix: 'M2-SIMX',
  titles: const ['□ 안의 수', '넓이의 비와 부피의 비', '평행선이 여러 개일 때', '무게중심과 닮음', '시간 단축 도전'],
  blank: (r, i) {
    final (m, n) = _ratio(r);
    final k = rnd(r, 1, 5);
    final pts = _deTri(geoShape(m * 7 + k, 50, 75), 2.0 * (m + n), geoShape(k + n, 5, 9), m / (m + n));
    return numQ('△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE // BC이고 AD와 DB의 길이의 비가 $m : $n, BC = ${(m + n) * k} cm일 때, DE = □ cm예요. □에 알맞은 수는?', m * k,
        '△ADE ∽ △ABC이고 닮음비는 AD : AB = $m : ${m + n}${_yo(m + n)}. DE = ${(m + n) * k} × $m ÷ ${m + n} = ${m * k}',
        figure: geoFig(pts, poly: 'ABC', seg: const ['DE'], side: [('BC', '${(m + n) * k} cm'), ('DE', '□ cm')]));
  },
  reverse: (r, i) {
    final (m, n) = _ratio(r, maxN: 4);
    final k = rnd(r, 1, 8);
    final vol = i.isEven;
    return numQ(
        vol
            ? '두 닮은 직육면체의 겉넓이의 비가 ${m * m} : ${n * n}이고 작은 직육면체의 부피가 ${m * m * m * k} cm³일 때, 큰 직육면체의 부피는 몇 cm³일까요?'
            : '두 닮은 직육면체의 부피의 비가 ${m * m * m} : ${n * n * n}이고 작은 직육면체의 겉넓이가 ${m * m * k} cm²일 때, 큰 직육면체의 겉넓이는 몇 cm²일까요?',
        vol ? n * n * n * k : n * n * k,
        vol
            ? '겉넓이의 비 ${m * m} : ${n * n}에서 닮음비는 $m : $n, 부피의 비는 ${m * m * m} : ${n * n * n}${_yo(n * n * n)}. ${m * m * m * k} × ${n * n * n} ÷ ${m * m * m} = ${n * n * n * k} (cm³)'
            : '부피의 비 ${m * m * m} : ${n * n * n}에서 닮음비는 $m : $n, 겉넓이의 비는 ${m * m} : ${n * n}${_yo(n * n)}. ${m * m * k} × ${n * n} ÷ ${m * m} = ${n * n * k} (cm²)',
        figure: _cubes(m * 2, n * 2, box: true));
  },
  mix: (r, i) {
    // 사다리꼴 ABCD (AD // EF // BC), AE : EB = m : n → EF = (n·AD + m·BC) ÷ (m + n)
    while (true) {
      final m = rnd(r, 1, 4), n = rnd(r, 1, 4), ad = rnd(r, 2, 12), bc = rnd(r, ad + 2, 24);
      if (_gcd(m, n) != 1 || (n * ad + m * bc) % (m + n) != 0) continue;
      final ef = (n * ad + m * bc) ~/ (m + n);
      final h = 6.0, sh = geoShape(ad + bc, 1, 3).toDouble();
      final pts = <String, GeoPt>{'A': (sh, h), 'B': (0, 0), 'C': (bc.toDouble(), 0), 'D': (sh + ad, h)};
      pts['E'] = gLerp(pts['A']!, pts['B']!, m / (m + n));
      pts['F'] = gLerp(pts['D']!, pts['C']!, m / (m + n));
      return numQ('AD // BC인 사다리꼴 ABCD에서 변 AB, DC 위의 점 E, F에 대하여 AD // EF이고 AE와 EB의 길이의 비가 $m : $n${_yo(n)}. AD = $ad cm, BC = $bc cm일 때, EF의 길이는 몇 cm일까요?', ef,
          '대각선 AC가 EF와 만나는 점을 P라 하면 △AEP ∽ △ABC에서 EP : BC = $m : ${m + n}, △CPF ∽ △CAD에서 PF : AD = $n : ${m + n}${_yo(m + n)}. EF = ($bc × $m + $ad × $n) ÷ ${m + n} = $ef (cm)',
          figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['EF'], side: [('AD', '$ad cm'), ('BC', '$bc cm'), ('EF', '?')])))
              .withSolution(geoFig(pts, poly: 'ABCD', seg: const ['EF'], dash: const ['AC'], side: [('AD', '$ad cm'), ('BC', '$bc cm')]));
    }
  },
  twoStep: (r, i) {
    final k = rnd(r, 1, 20);
    final pts = _centroid(geoShape(k, 50, 75), geoShape(k + 4, 45, 70));
    switch (i % 4) {
      case 0:
        return numQ('넓이가 ${12 * k} cm²인 △ABC의 두 중선 AD, BE의 교점을 G라 할 때, △GDE의 넓이는 몇 cm²일까요?', k,
            '△ABE는 △ABC의 절반이라 ${6 * k} cm², G는 BE를 2 : 1로 나눠서 △AGE = ${2 * k} cm². DE // AB, DE는 AB의 절반이라 △GDE ∽ △GAB (닮음비 1 : 2), △GAB = ${4 * k} cm²이므로 △GDE = ${4 * k} ÷ 4 = $k (cm²)',
            figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['AD', 'BE', 'DE'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1), ('CE', 2), ('EA', 2)])));
      case 1:
        final g = pts['G']!;
        pts['P'] = gMeet(g, (1, 0), pts['A']!, gSub(pts['B']!, pts['A']!));
        pts['Q'] = gMeet(g, (1, 0), pts['A']!, gSub(pts['C']!, pts['A']!));
        return numQ('넓이가 ${9 * k} cm²인 △ABC의 무게중심 G를 지나고 변 BC에 평행한 직선이 두 변 AB, AC와 만나는 점을 각각 P, Q라 할 때, △APQ의 넓이는 몇 cm²일까요?', 4 * k,
            'AG : AD = 2 : 3이라 △APQ ∽ △ABC의 닮음비는 2 : 3, 넓이의 비는 4 : 9예요. ${9 * k} × 4 ÷ 9 = ${4 * k} (cm²)',
            figure: geoUsed(geoFig(pts, poly: 'ABC', seg: const ['PQ'], dot: const ['G'])))
              .withSolution(geoFig(pts, poly: 'ABC', seg: const ['PQ'], dash: const ['AD'], dot: const ['G'], tick: const [('BD', 1), ('DC', 1)]));
      case 2:
        // △GBC 의 무게중심 G′: 중선 GM 위, GG′ : G′M = 2 : 1 → AG′ = AM 의 9분의 8.
        final c = rnd(r, 1, 15);
        final pc = _centroid(geoShape(c, 50, 75), geoShape(c + 4, 45, 70)), g = pc['G']!;
        final q = <String, GeoPt>{'A': pc['A']!, 'B': pc['B']!, 'C': pc['C']!, 'M': pc['D']!, 'G': g};
        q['G′'] = ((g.$1 + q['B']!.$1 + q['C']!.$1) / 3, (g.$2 + q['B']!.$2 + q['C']!.$2) / 3);
        final f = geoFig(q, poly: 'ABC', seg: const ['AM', 'GB', 'GC'], dot: const ['G', 'G′'], tick: const [('BM', 1), ('MC', 1)]);
        const head = '△ABC의 무게중심을 G, 변 BC의 중점을 M이라 하고, △GBC의 무게중심을 G′이라 할 때';
        final am = 9 * c;
        final steps = 'AG = $am × 2 ÷ 3 = ${6 * c}, GM = $am ÷ 3 = ${3 * c}${_yo(3 * c)}. G′은 △GBC의 중선 GM을 2 : 1로 나누므로 GG′ = ${3 * c} × 2 ÷ 3 = ${2 * c}';
        switch (rnd(r, 0, 2)) {
          case 0:
            return numQ('$head, AM = $am cm이면 AG′의 길이는 몇 cm일까요?', 8 * c,
                '$steps. AG′ = AG + GG′ = ${6 * c} + ${2 * c} = ${8 * c} (cm), 곧 AM의 {8/9}${_yo(8)}.', figure: f);
          case 1:
            return numQ('$head, AM = $am cm이면 GG′의 길이는 몇 cm일까요?', 2 * c, '$steps (cm)', figure: f);
          default:
            return numQ('$head, G′M = $c cm이면 AM의 길이는 몇 cm일까요?', am,
                'G′M은 GM의 {1/3}, GM은 AM의 {1/3}이라 G′M은 AM의 {1/9}${_yo(1)}. AM = $c × 9 = $am (cm)', figure: f);
        }
      default:
        // 중점연결 MN 과 중선 AD 를 한 그림에: MN 은 AD 를 이등분(AP = PD), G 는 AD 를 2 : 1 로 → PG = AD 의 6분의 1.
        final c = rnd(r, 1, 15);
        final pc = _centroid(geoShape(c + 2, 50, 75), geoShape(c + 6, 45, 70)), g = pc['G']!;
        final q = <String, GeoPt>{'A': pc['A']!, 'B': pc['B']!, 'C': pc['C']!, 'D': pc['D']!, 'G': g};
        q['M'] = gMid(q['A']!, q['B']!);
        q['N'] = gMid(q['A']!, q['C']!);
        q['P'] = gMid(q['A']!, q['D']!);
        final f = geoFig(q, poly: 'ABC', seg: const ['MN', 'AD'], dot: const ['G'], tick: const [('AM', 1), ('MB', 1), ('AN', 2), ('NC', 2), ('BD', 3), ('DC', 3)]);
        const head = '△ABC에서 두 변 AB, AC의 중점을 각각 M, N이라 하고, 중선 AD와 MN이 만나는 점을 P, △ABC의 무게중심을 G라 할 때';
        final ad = 6 * c;
        const why = 'MN // BC이고 M은 AB의 중점이라 P는 AD의 중점이에요. G는 AD를 2 : 1로 나눠요.';
        switch (rnd(r, 0, 2)) {
          case 0:
            return numQ('$head, AD = $ad cm이면 PG의 길이는 몇 cm일까요?', c,
                '$why AP = $ad ÷ 2 = ${3 * c}, AG = $ad × 2 ÷ 3 = ${4 * c}, PG = ${4 * c} − ${3 * c} = $c (cm)', figure: f);
          case 1:
            return numQ('$head, PG = $c cm이면 AD의 길이는 몇 cm일까요?', ad,
                '$why AP는 AD의 {1/2}, AG는 AD의 {2/3}이라 PG는 AD의 {1/6}${_yo(1)}. AD = $c × 6 = $ad (cm)', figure: f);
          default:
            final a = rnd(r, 2, 12);
            return numQ('$head, BC = ${2 * a} cm, AD = $ad cm이면 MN과 PG의 길이의 합은 몇 cm일까요?', a + c,
                '$why MN = ${2 * a} ÷ 2 = $a, PG = AD의 {1/6} = $c, 합은 $a + $c = ${a + c} (cm)', figure: f);
        }
    }
  },
  speed: (r, i) {
    final k = rnd(r, 2, 20);
    if (i.isEven) return numQ('△ABC에서 두 변 AB, AC의 중점을 각각 M, N이라 할 때, BC = ${2 * k} cm이면 MN의 길이는 몇 cm일까요?', k, '${2 * k} ÷ 2 = $k');
    return numQ('△ABC의 무게중심을 G, 중선을 AD라 할 때, AD = ${3 * k} cm이면 AG의 길이는 몇 cm일까요?', 2 * k, '${3 * k} × 2 ÷ 3 = ${2 * k}');
  },
);

final ElemUnit unitM2Similar = ElemUnit(
  id: 'm2-similar',
  grade: 8,
  term: 2,
  title: '도형의 닮음',
  achievementCodes: const ['9수03-12', '9수03-13', '9수03-14'],
  trees: [_m2Sim1, _m2Sim2, _m2Sim3, _m2Sim4],
  applied: _m2SimApplied,
);
