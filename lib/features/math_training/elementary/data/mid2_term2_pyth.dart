/// 중2 2학기 — 피타고라스 정리(정리와 정당화, 정리의 역, 평면도형 · 입체도형 · 최단 거리 활용) (중2 과정 grade 8).
///
/// 개념 화면은 docs/elementary_concepts/m2-pyth.md 에서 읽고 연습 단계만 여기서 만든다.
/// 제곱근은 중3에서 배우므로 길이는 모두 자연수(피타고라스 수)로만 둔다. 정사각형의 넓이처럼 √ 가 필요 없는 값만 자연수가 아닌 길이에서 묻는다.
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

/// 수 뒤의 「이에요/예요」.
String _yo(int n) => _jong[n % 10] ? '이에요' : '예요';

/// 빗변이 30 이하인 피타고라스 수(두 직각변, 빗변).
const List<(int, int, int)> _tri = [
  (3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15), (8, 15, 17), (12, 16, 20),
  (7, 24, 25), (15, 20, 25), (10, 24, 26), (20, 21, 29), (18, 24, 30),
];

/// 빗변이 15 이하인 작은 피타고라스 수.
const List<(int, int, int)> _small = [(3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15)];

/// 직각변 순서를 무작위로 바꾼 피타고라스 수.
(int, int, int) _rt(Random r, [List<(int, int, int)> from = _tri]) {
  final (a, b, c) = _pick(r, from);
  return r.nextBool() ? (a, b, c) : (b, a, c);
}

/// 한 직각변을 나눠 가지는 두 피타고라스 수: (p, h, c1), (q, h, c2).
final List<(int, int, int, int, int)> _shareLeg = () {
  const big = [
    (3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15), (8, 15, 17), (12, 16, 20), (7, 24, 25), (15, 20, 25),
    (10, 24, 26), (20, 21, 29), (18, 24, 30), (16, 30, 34), (21, 28, 35), (12, 35, 37), (15, 36, 39), (24, 32, 40),
  ];
  final legs = <(int, int, int)>[for (final (a, b, c) in big) ...[(a, b, c), (b, a, c)]]; // (밑, 높이, 빗변)
  return [
    for (final (p, h, c1) in legs)
      for (final (q, h2, c2) in legs)
        if (h == h2 && p != q && p + q <= 40) (p, h, c1, q, c2),
  ];
}();

/// 세 수가 같은 비율로 커진 직육면체(가로, 세로, 높이, 대각선).
const List<(int, int, int, int)> _quad = [
  (1, 2, 2, 3), (2, 4, 4, 6), (3, 6, 6, 9), (4, 8, 8, 12), (2, 3, 6, 7), (4, 6, 12, 14), (1, 4, 8, 9), (4, 4, 7, 9),
  (2, 6, 9, 11), (6, 6, 7, 11), (3, 4, 12, 13), (2, 5, 14, 15), (2, 10, 11, 15), (8, 9, 12, 17), (6, 10, 15, 19), (6, 9, 18, 21),
];

/// ∠C = 90° 인 직각삼각형 ABC (C 원점, BC = [a] 가로, AC = [b] 세로).
Map<String, GeoPt> _abc(num a, num b) => {'A': (0, b.toDouble()), 'B': (a.toDouble(), 0), 'C': (0, 0)};

/// 직사각형 ABCD (B 원점, BC = [w], AB = [h]).
Map<String, GeoPt> _rect(num w, num h) => {'A': (0, h.toDouble()), 'B': (0, 0), 'C': (w.toDouble(), 0), 'D': (w.toDouble(), h.toDouble())};

/// 직육면체 겨냥도(가로 [a], 세로(깊이) [b], 높이 [c]). 깊이는 실제 길이로 비스듬히 그린다.
Map<String, GeoPt> _box(num a, num b, num c) {
  final d = gPolar(b, 35);
  final base = <String, GeoPt>{'A': (0, 0), 'B': (a.toDouble(), 0)};
  base['C'] = gAdd(base['B']!, d);
  base['D'] = gAdd(base['A']!, d);
  for (final (lo, hi) in const [('A', 'E'), ('B', 'F'), ('C', 'G'), ('D', 'H')]) {
    base[hi] = gAdd(base[lo]!, (0, c.toDouble()));
  }
  return base;
}

const _boxSeg = ['AB', 'BC', 'BF', 'CG', 'EF', 'FG', 'GH', 'HE', 'AE'];
const _boxHidden = ['AD', 'DC', 'DH'];

/// 원기둥 겨냥도(실을 감는 문제의 문제 그림). 펼친 그림은 해설에만 둔다.
const ElemFigure _cylinder = ElemSolidFigure('cylinder');

/// 정사각뿔 겨냥도: 밑면 한 변 2[a](앞 모서리), 높이 [h](점선), 옆면의 높이(구하는 것)는 ?.
/// 꼭짓점 이름은 글에 없으니 소문자(이름표 없음)로 둔다.
ElemGeoFigure _pyramid(num a, num h) {
  final s = 0.8 * a, t = 0.6 * a;
  final pts = <String, GeoPt>{
    'p': (-a.toDouble(), 0), 'q': (a.toDouble(), 0), 'u': (a + s, t), 'w': (-a + s, t),
    'o': (s / 2, t / 2), 'v': (s / 2, t / 2 + h), 'n': (0, 0),
  };
  return geoFig(pts, seg: const ['pq', 'qu', 'vp', 'vq', 'vu', 'vn'], dash: const ['uw', 'wp', 'vw', 'vo'], side: [('pq', '${2 * a} cm'), ('vo', '$h cm'), ('vn', '?')]);
}

/// 이등변삼각형 ABC (AB = AC, 밑변 BC = 2[a], 높이 [b]), H 는 BC 의 중점.
Map<String, GeoPt> _iso(num a, num b) => {'A': (a.toDouble(), b.toDouble()), 'B': (0, 0), 'C': (2.0 * a, 0), 'H': (a.toDouble(), 0)};

// ───────────────────────── 01 피타고라스 정리 ─────────────────────────

final ElemTree _m2Pyt1 = manuscriptTree(
  id: '중2-피타고라스-01',
  title: '피타고라스 정리',
  codes: const ['9수03-15'],
  summary: '직각삼각형에서 직각을 낀 두 변의 길이를 각각 a, b, 빗변의 길이를 c라 하면 a^{2} + b^{2} = c^{2}이에요. 세 변 위의 정사각형의 넓이로 보면 작은 두 정사각형의 넓이의 합이 큰 정사각형의 넓이와 같아요.',
  legacy: const ['M-GEO-34'],
  stages: [
    stage('중2-피타고라스-01', 'compute', _c, '빗변과 직각변의 길이', 16, 'M2-PYT-01-C', (r, i) {
      final (a, b, c) = _rt(r);
      final pts = _abc(a, b);
      switch (i % 4) {
        case 0:
          return numQ('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, AC = $b cm일 때, AB의 길이는 몇 cm일까요?', c,
              'AB^{2} = BC^{2} + AC^{2} = $a^{2} + $b^{2} = ${a * a} + ${b * b} = ${c * c} = $c^{2}이므로 AB = $c cm',
              figure: geoFig(pts, poly: 'ABC', right: const ['ACB'], side: [('BC', '$a cm'), ('AC', '$b cm'), ('AB', '?')]));
        case 1:
          return numQ('∠C = 90°인 직각삼각형 ABC에서 AB = $c cm, BC = $a cm일 때, AC의 길이는 몇 cm일까요?', b,
              'AC^{2} = AB^{2} − BC^{2} = $c^{2} − $a^{2} = ${c * c} − ${a * a} = ${b * b} = $b^{2}이므로 AC = $b cm',
              figure: geoFig(pts, poly: 'ABC', right: const ['ACB'], side: [('AB', '$c cm'), ('BC', '$a cm'), ('AC', '?')]));
        case 2:
          return numQ('∠C = 90°인 직각삼각형 ABC에서 AB = $c cm, AC = $b cm일 때, △ABC의 넓이는 몇 cm²일까요?', a * b ~/ 2,
              'BC^{2} = $c^{2} − $b^{2} = ${a * a} = $a^{2}이므로 BC = $a cm. 넓이 = $a × $b ÷ 2 = ${a * b ~/ 2} (cm²)',
              figure: geoFig(pts, poly: 'ABC', right: const ['ACB'], side: [('AB', '$c cm'), ('AC', '$b cm')]));
        default:
          return numQ('∠C = 90°인 직각삼각형 ABC에서 AB = $c cm, BC = $a cm일 때, △ABC의 둘레의 길이는 몇 cm일까요?', a + b + c,
              'AC^{2} = $c^{2} − $a^{2} = ${b * b} = $b^{2}이므로 AC = $b cm. 둘레 = $a + $b + $c = ${a + b + c} (cm)',
              figure: geoFig(pts, poly: 'ABC', right: const ['ACB'], side: [('AB', '$c cm'), ('BC', '$a cm')]));
      }
    }),
    stage('중2-피타고라스-01', 'compute2', _c, '정사각형의 넓이와 피타고라스 정리', 18, 'M2-PYT-01-C2', (r, i) {
      // 세 변 위에 정사각형을 바깥쪽으로 그린 그림. BC 위 □BCPQ(아래), AC 위 □ACRS(왼쪽), AB 위 □ABUV(오른쪽 위).
      ElemGeoFigure squares(num a, num b, List<(String, String)> labels) {
        final p = _abc(a, b);
        final ab = gSub(p['B']!, p['A']!), n = (ab.$2, -ab.$1); // A→B 를 시계 방향으로 돌린 방향(바깥)
        final out = gMul(n, -1);
        final pts = {
          ...p,
          'P': (a.toDouble(), -a.toDouble()), 'Q': (0.0, -a.toDouble()),
          'R': (-b.toDouble(), b.toDouble()), 'S': (-b.toDouble(), 0.0),
          'U': gAdd(p['B']!, out), 'V': gAdd(p['A']!, out),
        };
        return geoFig(pts, poly: 'ABC', seg: const ['BP', 'PQ', 'QC', 'AR', 'RS', 'SC', 'BU', 'UV', 'VA'], right: const ['ACB'], side: labels);
      }

      switch (i % 4) {
        case 0:
          final p = rnd(r, 4, 60), q = rnd(r, 4, 60);
          final a = sqrt(p), b = sqrt(q);
          return numQ('∠C = 90°인 직각삼각형 ABC의 세 변을 각각 한 변으로 하는 정사각형을 그렸어요. 변 BC, AC 위의 정사각형의 넓이가 각각 $p cm², $q cm²일 때, 변 AB 위의 정사각형의 넓이는 몇 cm²일까요?', p + q,
              'BC^{2} + AC^{2} = AB^{2}이므로 두 작은 정사각형의 넓이의 합이 큰 정사각형의 넓이예요. $p + $q = ${p + q} (cm²)',
              figure: squares(a, b, [('PQ', '$p cm²'), ('RS', '$q cm²'), ('UV', '?')]));
        case 1:
          final q = rnd(r, 4, 60), big = q + rnd(r, 4, 60);
          final b = sqrt(q), a = sqrt(big - q);
          return numQ('∠C = 90°인 직각삼각형 ABC의 세 변을 각각 한 변으로 하는 정사각형을 그렸어요. 변 AB, AC 위의 정사각형의 넓이가 각각 $big cm², $q cm²일 때, 변 BC 위의 정사각형의 넓이는 몇 cm²일까요?', big - q,
              'BC^{2} = AB^{2} − AC^{2}이므로 $big − $q = ${big - q} (cm²)',
              figure: squares(a, b, [('UV', '$big cm²'), ('RS', '$q cm²'), ('PQ', '?')]));
        case 2:
          final (a, b, c) = _rt(r);
          return numQ('∠C = 90°인 직각삼각형 ABC의 세 변을 각각 한 변으로 하는 정사각형을 그렸어요. 변 BC, AC 위의 정사각형의 넓이가 각각 ${a * a} cm², ${b * b} cm²일 때, 변 AB의 길이는 몇 cm일까요?', c,
              'AB 위의 정사각형의 넓이는 ${a * a} + ${b * b} = ${c * c} (cm²)예요. $c × $c = ${c * c}이므로 AB = $c cm',
              figure: squares(a, b, [('PQ', '${a * a} cm²'), ('RS', '${b * b} cm²')]));
        default:
          final (p, h, c1, q, c2) = _pick(r, _shareLeg);
          final pts = <String, GeoPt>{'A': (p.toDouble(), h.toDouble()), 'B': (0, 0), 'C': ((p + q).toDouble(), 0), 'D': (p.toDouble(), 0)};
          if (i % 8 == 3) {
            return numQ('△ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, AB = $c1 cm, BD = $p cm, DC = $q cm예요. AC의 길이는 몇 cm일까요?', c2,
                '△ABD에서 AD^{2} = $c1^{2} − $p^{2} = ${h * h}, △ADC에서 AC^{2} = AD^{2} + DC^{2} = ${h * h} + ${q * q} = ${c2 * c2} = $c2^{2}이므로 AC = $c2 cm',
                figure: geoFig(pts, poly: 'ABC', seg: const ['AD'], right: const ['ADC'], side: [('AB', '$c1 cm'), ('BD', '$p cm'), ('DC', '$q cm'), ('AC', '?')]));
          }
          return numQ('△ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, AB = $c1 cm, AC = $c2 cm, AD = $h cm예요. BC의 길이는 몇 cm일까요?', p + q,
              '△ABD에서 BD^{2} = $c1^{2} − $h^{2} = ${p * p}이므로 BD = $p cm, △ADC에서 DC^{2} = $c2^{2} − $h^{2} = ${q * q}이므로 DC = $q cm. BC = $p + $q = ${p + q} (cm)',
              figure: geoFig(pts, poly: 'ABC', seg: const ['AD'], right: const ['ADC'], side: [('AB', '$c1 cm'), ('AC', '$c2 cm'), ('AD', '$h cm')]));
      }
    }),
  ],
);

// ───────────────────────── 02 피타고라스 정리의 역 ─────────────────────────

/// 세 변으로 삼각형 종류: 0 예각, 1 직각, 2 둔각 (가장 긴 변 [c]).
int _kind(int a, int b, int c) => c * c < a * a + b * b ? 0 : (c * c == a * a + b * b ? 1 : 2);

const _kinds = ['예각삼각형', '직각삼각형', '둔각삼각형'];

/// 가장 긴 변이 [want] 종류가 되는 세 변 a ≤ b ≤ c (삼각형이 되는 것만).
(int, int, int) _sides(Random r, int want) {
  if (want == 1) {
    final (a, b, c) = _pick(r, _tri);
    return (a, b, c);
  }
  while (true) {
    final a = rnd(r, 3, 15), b = rnd(r, a, 18), c = rnd(r, b, min(a + b - 1, 25));
    if (c >= b && a + b > c && _kind(a, b, c) == want && (c > b || want == 0)) return (a, b, c);
  }
}

final ElemTree _m2Pyt2 = manuscriptTree(
  id: '중2-피타고라스-02',
  title: '피타고라스 정리의 역',
  codes: const ['9수03-15'],
  summary: '세 변의 길이가 a, b, c인 삼각형에서 a^{2} + b^{2} = c^{2}이면 길이가 c인 변의 대각이 직각인 직각삼각형이에요. 가장 긴 변의 제곱이 나머지 두 변의 제곱의 합보다 작으면 예각삼각형, 크면 둔각삼각형이에요.',
  legacy: const ['M-GEO-35'],
  stages: [
    stage('중2-피타고라스-02', 'compute', _c, '직각삼각형이 되는 조건', 16, 'M2-PYT-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          final right = r.nextBool();
          var (a, b, c) = _pick(r, _tri);
          if (!right) {
            switch (r.nextInt(3)) {
              case 0:
                c += 1;
              case 1:
                a += 1;
              default:
                b -= 1;
            }
          }
          final s = [a, b, c]..shuffle(r);
          final ans = right ? '직각삼각형이다' : '직각삼각형이 아니다';
          final big = [a, b, c].reduce(max);
          final rest = [a, b, c]..remove(big);
          final sum = rest[0] * rest[0] + rest[1] * rest[1];
          return choiceQ(r, '세 변의 길이가 ${s[0]} cm, ${s[1]} cm, ${s[2]} cm인 삼각형은 직각삼각형일까요?', ans, [right ? '직각삼각형이 아니다' : '직각삼각형이다'],
              '가장 긴 변은 $big cm예요. ${rest[0]}^{2} + ${rest[1]}^{2} = $sum, $big^{2} = ${big * big}. ${right ? '두 값이 같으므로 직각삼각형이에요.' : '두 값이 다르므로 직각삼각형이 아니에요.'}',
              count: 2);
        case 1:
          final (a, b, c) = _pick(r, _tri);
          final names = ['BC', 'CA', 'AB']..shuffle(r);
          final opp = {'BC': '∠A', 'CA': '∠B', 'AB': '∠C'};
          final lens = {names[0]: a, names[1]: b, names[2]: c};
          final order = ['AB', 'BC', 'CA'];
          return choiceQ(r, '△ABC에서 ${[for (final n in order) '$n = ${lens[n]} cm'].join(', ')}일 때, 크기가 90°인 각은?', opp[names[2]]!, [for (final n in names.take(2)) opp[n]!],
              '${names[0]}^{2} + ${names[1]}^{2} = ${a * a} + ${b * b} = ${c * c} = ${names[2]}^{2}이므로 가장 긴 변 ${names[2]}의 대각 ${opp[names[2]]}가 직각이에요.',
              count: 3);
        case 2:
          final (a, b, c) = _rt(r);
          return numQ('세 변의 길이가 $a cm, $b cm, x cm인 삼각형이 직각삼각형이고 x cm가 가장 긴 변의 길이일 때, x의 값은?', c,
              'x^{2} = $a^{2} + $b^{2} = ${a * a} + ${b * b} = ${c * c} = $c^{2}이므로 x = $c',
              figure: geoFig(_abc(a, b), poly: 'ABC', right: const ['ACB'], side: [('BC', '$a cm'), ('AC', '$b cm'), ('AB', 'x cm')]));
        default:
          final (a, b, c) = _rt(r);
          return numQ('세 변의 길이가 $b cm, $c cm, x cm인 삼각형이 직각삼각형이고 가장 긴 변의 길이가 $c cm일 때, x의 값은?', a,
              'x^{2} + $b^{2} = $c^{2}에서 x^{2} = ${c * c} − ${b * b} = ${a * a} = $a^{2}이므로 x = $a',
              figure: geoFig(_abc(a, b), poly: 'ABC', right: const ['ACB'], side: [('BC', 'x cm'), ('AC', '$b cm'), ('AB', '$c cm')]));
      }
    }),
    stage('중2-피타고라스-02', 'compute2', _c, '예각삼각형 · 둔각삼각형', 18, 'M2-PYT-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final want = r.nextInt(3);
          final (a, b, c) = _sides(r, want);
          final s = [a, b, c]..shuffle(r);
          final rel = want == 0 ? '<' : (want == 1 ? '=' : '>');
          return choiceQ(r, '세 변의 길이가 ${s[0]} cm, ${s[1]} cm, ${s[2]} cm인 삼각형은 어떤 삼각형일까요?', _kinds[want], [for (var k = 0; k < 3; k++) if (k != want) _kinds[k]],
              '가장 긴 변은 $c cm예요. $c^{2} = ${c * c}, $a^{2} + $b^{2} = ${a * a + b * b}이고 ${c * c} $rel ${a * a + b * b}이므로 ${_kinds[want]}이에요.',
              count: 3);
        case 1:
          final want = r.nextInt(3);
          final (a, b, c) = _sides(r, want);
          final rel = ['작다', '같다', '크다'];
          final ans = ['∠C의 크기는 90°보다 작다', '∠C의 크기는 90°이다', '∠C의 크기는 90°보다 크다'];
          return choiceQ(r, '△ABC에서 BC = $a cm, CA = $b cm, AB = $c cm일 때, ∠C에 대한 설명으로 옳은 것은?', ans[want], [for (var k = 0; k < 3; k++) if (k != want) ans[k]],
              'AB^{2} = ${c * c}, BC^{2} + CA^{2} = ${a * a + b * b}이고 AB^{2}이 BC^{2} + CA^{2}보다 ${rel[want]}. 그래서 ${ans[want]}.',
              count: 3);
        case 2:
          // 가장 긴 변이 x 인 예각 · 둔각삼각형의 자연수 x 의 개수
          while (true) {
            final a = rnd(r, 3, 12), b = rnd(r, a, 15);
            final obtuse = r.nextBool();
            final xs = [
              for (var x = b + 1; x < a + b; x++)
                if (obtuse ? x * x > a * a + b * b : x * x < a * a + b * b) x,
            ];
            if (xs.isEmpty) continue;
            final what = obtuse ? '둔각삼각형' : '예각삼각형';
            return numQ('세 변의 길이가 $a cm, $b cm, x cm인 삼각형이 $what이고 x가 $b보다 클 때, 자연수 x의 개수는?', xs.length,
                'x > $b이고, 삼각형이 되려면 x < $a + $b = ${a + b}${_yo(a + b)}. $what이려면 x^{2} ${obtuse ? '>' : '<'} $a^{2} + $b^{2} = ${a * a + b * b}${_yo(a * a + b * b)}. 두 조건을 모두 만족하는 x는 ${xs.join(', ')}이고 모두 ${xs.length}개',
            );
          }
        default:
          while (true) {
            final a = rnd(r, 3, 12), b = rnd(r, a, 15);
            final smallest = r.nextBool();
            final xs = [for (var x = b + 1; x < a + b; x++) if (x * x > a * a + b * b) x];
            if (xs.isEmpty) continue;
            final ans = smallest ? xs.first : xs.last;
            return numQ('세 변의 길이가 $a cm, $b cm, x cm인 삼각형이 둔각삼각형이고 x가 $b보다 클 때, 자연수 x의 값 중 가장 ${smallest ? '작은' : '큰'} 수는?', ans,
                smallest
                    ? 'x^{2} > $a^{2} + $b^{2} = ${a * a + b * b}이어야 해요. ${ans - 1}^{2} = ${(ans - 1) * (ans - 1)}, $ans^{2} = ${ans * ans}이므로 가장 작은 x는 $ans'
                    : '삼각형이 되려면 x < $a + $b = ${a + b}이고, $ans^{2} = ${ans * ans} > ${a * a + b * b}라서 둔각삼각형이에요. 가장 큰 x는 $ans',
            );
          }
      }
    }),
  ],
);

// ───────────────────────── 03 평면도형에서의 활용 ─────────────────────────

final ElemTree _m2Pyt3 = manuscriptTree(
  id: '중2-피타고라스-03',
  title: '평면도형에서의 활용',
  codes: const ['9수03-15'],
  summary: '직사각형의 대각선, 이등변삼각형의 높이, 마름모의 한 변, 사다리꼴의 높이처럼 도형 안에서 직각삼각형을 찾아 피타고라스 정리로 길이를 구해요.',
  stages: [
    stage('중2-피타고라스-03', 'compute', _c, '직사각형 · 이등변삼각형 · 마름모', 16, 'M2-PYT-03-C', (r, i) {
      final (a, b, c) = _rt(r);
      switch (i % 4) {
        case 0:
          return numQ('가로가 $a cm, 세로가 $b cm인 직사각형 ABCD의 대각선 AC의 길이는 몇 cm일까요?', c,
              '△ABC는 ∠B = 90°인 직각삼각형이에요. AC^{2} = $a^{2} + $b^{2} = ${c * c} = $c^{2}이므로 AC = $c cm',
              figure: geoFig(_rect(a, b), poly: 'ABCD', seg: const ['AC'], right: const ['ABC'], side: [('BC', '$a cm'), ('AB', '$b cm'), ('AC', '?')]));
        case 1:
          return numQ('대각선 AC의 길이가 $c cm이고 가로 BC의 길이가 $a cm인 직사각형 ABCD의 넓이는 몇 cm²일까요?', a * b,
              'AB^{2} = $c^{2} − $a^{2} = ${b * b} = $b^{2}이므로 세로는 $b cm예요. 넓이 = $a × $b = ${a * b} (cm²)',
              figure: geoFig(_rect(a, b), poly: 'ABCD', seg: const ['AC'], right: const ['ABC'], side: [('BC', '$a cm'), ('AC', '$c cm')]));
        case 2:
          final pts = _iso(a, b);
          if (i % 8 == 2) {
            return numQ('AB = AC = $c cm, BC = ${2 * a} cm인 이등변삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 H라 할 때, AH의 길이는 몇 cm일까요?', b,
                '이등변삼각형의 꼭짓점에서 밑변에 내린 수선은 밑변을 이등분해요. BH = $a cm, AH^{2} = $c^{2} − $a^{2} = ${b * b} = $b^{2}이므로 AH = $b cm',
                figure: geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHC'], tick: const [('AB', 1), ('AC', 1)], side: [('AB', '$c cm'), ('BC', '${2 * a} cm'), ('AH', '?')]))
            .withSolution(geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHC'], tick: const [('BH', 1), ('HC', 1)], side: [('AB', '$c cm'), ('BH', '$a cm'), ('AH', '$b cm')]));
          }
          return numQ('AB = AC = $c cm, BC = ${2 * a} cm인 이등변삼각형 ABC의 넓이는 몇 cm²일까요?', a * b,
              '꼭짓점 A에서 BC에 수선 AH를 그으면 BH = $a cm, AH^{2} = $c^{2} − $a^{2} = ${b * b}이므로 AH = $b cm. 넓이 = ${2 * a} × $b ÷ 2 = ${a * b} (cm²)',
              figure: geoUsed(geoFig(pts, poly: 'ABC', tick: const [('AB', 1), ('AC', 1)], side: [('AB', '$c cm'), ('BC', '${2 * a} cm')])))
          .withSolution(geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHC'], tick: const [('BH', 1), ('HC', 1)], side: [('AB', '$c cm'), ('BH', '$a cm'), ('AH', '$b cm')]));
        default:
          final pts = <String, GeoPt>{'A': (-a.toDouble(), 0), 'B': (0, -b.toDouble()), 'C': (a.toDouble(), 0), 'D': (0, b.toDouble()), 'O': (0, 0)};
          final perim = i % 8 == 7;
          return numQ('두 대각선의 길이가 ${2 * a} cm, ${2 * b} cm인 마름모 ABCD의 ${perim ? '둘레의 길이' : '한 변의 길이'}는 몇 cm일까요?', perim ? 4 * c : c,
              '마름모의 두 대각선은 서로를 수직이등분해요. OA = $a cm, OB = $b cm, AB^{2} = $a^{2} + $b^{2} = ${c * c} = $c^{2}이므로 AB = $c cm${perim ? '. 둘레 = $c × 4 = ${4 * c} (cm)' : ''}',
              figure: geoUsed(geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], side: [('AC', '${2 * a} cm'), ('BD', '${2 * b} cm')])))
          .withSolution(geoFig(pts, poly: 'ABCD', seg: const ['AC', 'BD'], right: const ['AOB'], tick: const [('OA', 1), ('OC', 1), ('OB', 2), ('OD', 2)], side: [('OA', '$a cm'), ('OB', '$b cm'), ('AB', '$c cm')]));
      }
    }),
    stage('중2-피타고라스-03', 'compute2', _c, '사다리꼴과 생활 속 길이', 18, 'M2-PYT-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final (a, b, c) = _rt(r);
          final d = rnd(r, 2, 12);
          final pts = <String, GeoPt>{'A': (0, b.toDouble()), 'B': (0, 0), 'C': ((d + a).toDouble(), 0), 'D': (d.toDouble(), b.toDouble()), 'H': (d.toDouble(), 0)};
          return numQ('AD // BC, ∠B = 90°인 사다리꼴 ABCD에서 AD = $d cm, BC = ${d + a} cm, AB = $b cm일 때, CD의 길이는 몇 cm일까요?', c,
              '꼭짓점 D에서 BC에 수선 DH를 그으면 DH = $b cm, HC = ${d + a} − $d = $a (cm)예요. CD^{2} = $a^{2} + $b^{2} = ${c * c} = $c^{2}이므로 CD = $c cm',
              figure: geoUsed(geoFig(pts, poly: 'ABCD', right: const ['ABC'], side: [('AD', '$d cm'), ('BC', '${d + a} cm'), ('AB', '$b cm'), ('CD', '?')])))
              .withSolution(geoFig(pts, poly: 'ABCD', dash: const ['DH'], right: const ['ABC', 'DHC'], side: [('AD', '$d cm'), ('DH', '$b cm'), ('HC', '$a cm'), ('CD', '$c cm')]));
        case 1:
          final (a, b, c) = _rt(r);
          final d = rnd(r, 2, 12);
          final pts = <String, GeoPt>{
            'A': (a.toDouble(), b.toDouble()), 'B': (0, 0), 'C': ((2 * a + d).toDouble(), 0), 'D': ((a + d).toDouble(), b.toDouble()),
            'H': (a.toDouble(), 0),
          };
          final area = i % 8 == 5;
          return numQ('AD // BC인 등변사다리꼴 ABCD에서 AB = DC = $c cm, AD = $d cm, BC = ${d + 2 * a} cm일 때, ${area ? '사다리꼴 ABCD의 넓이는 몇 cm²일까요?' : '높이는 몇 cm일까요?'}',
              area ? (d + a) * b : b,
              '꼭짓점 A에서 BC에 수선 AH를 그으면 BH = (${d + 2 * a} − $d) ÷ 2 = $a (cm), AH^{2} = $c^{2} − $a^{2} = ${b * b}이므로 높이는 $b cm${area ? '. 넓이 = ($d + ${d + 2 * a}) × $b ÷ 2 = ${(d + a) * b} (cm²)' : ''}',
              figure: area
                  ? geoUsed(geoFig(pts, poly: 'ABCD', tick: const [('AB', 1), ('DC', 1)], side: [('AB', '$c cm'), ('AD', '$d cm'), ('BC', '${d + 2 * a} cm')]))
                  : geoFig({for (final e in pts.entries) e.key == 'H' ? 'h' : e.key: e.value},
                      poly: 'ABCD', dash: const ['Ah'], right: const ['AhC'], tick: const [('AB', 1), ('DC', 1)], side: [('AB', '$c cm'), ('AD', '$d cm'), ('BC', '${d + 2 * a} cm'), ('Ah', '?')]))
              .withSolution(geoFig(pts, poly: 'ABCD', dash: const ['AH'], right: const ['AHC'], tick: const [('AB', 1), ('DC', 1)], side: [('AB', '$c cm'), ('BH', '$a cm'), ('AH', '$b cm'), ('AD', '$d cm')]));
        case 2:
          final ladder = r.nextBool();
          final (a, b, c) = _rt(r, ladder ? _small : _tri);
          final pts = <String, GeoPt>{'A': (0, b.toDouble()), 'B': (0, 0), 'C': (a.toDouble(), 0), 'D': (a + 2.0, 0)};
          return numQ(
              ladder
                  ? '길이가 $c m인 사다리를 벽에 기대어 세웠더니 사다리의 아래 끝이 벽에서 $a m 떨어져 있었어요. 사다리의 위 끝은 바닥에서 몇 m 높이에 있을까요?'
                  : '높이가 $b m인 깃대의 꼭대기에서 땅 위의 한 점까지 줄을 팽팽하게 매었더니 그 점이 깃대의 아래 끝에서 $a m 떨어져 있었어요. 줄의 길이는 몇 m일까요?',
              ladder ? b : c,
              ladder
                  ? '벽과 바닥이 직각이라 직각삼각형이에요. 높이를 h m라 하면 h^{2} = $c^{2} − $a^{2} = ${b * b} = $b^{2}이므로 $b m'
                  : '깃대와 땅이 직각이라 줄이 빗변이에요. 줄의 길이를 x m라 하면 x^{2} = $b^{2} + $a^{2} = ${c * c} = $c^{2}이므로 $c m',
              figure: geoFig(pts, seg: const ['AB', 'BD', 'AC'], right: const ['ABC'], side: ladder ? [('AC', '$c m'), ('BC', '$a m'), ('AB', '?')] : [('AB', '$b m'), ('BC', '$a m'), ('AC', '?')]));
        default:
          final (a, b, c) = _rt(r);
          final k = rnd(r, 1, 4);
          final pts = _rect(a * k, b * k);
          return numQ('가로가 ${a * k} m, 세로가 ${b * k} m인 직사각형 모양의 공원에서 꼭짓점 B에서 D까지 갈 때, 둘레를 따라 C를 거쳐 가는 것보다 대각선 BD를 따라 곧장 가면 몇 m 덜 걸을까요?', (a + b - c) * k,
              'BD^{2} = ${a * k}^{2} + ${b * k}^{2} = ${c * c * k * k} = ${c * k}^{2}이므로 BD = ${c * k} m예요. (${a * k} + ${b * k}) − ${c * k} = ${(a + b - c) * k} (m)',
              figure: geoFig(pts, poly: 'ABCD', dash: const ['BD'], right: const ['BCD'], side: [('BC', '${a * k} m'), ('CD', '${b * k} m')]));
      }
    }),
  ],
);

// ───────────────────────── 04 입체도형과 최단 거리 ─────────────────────────

final ElemTree _m2Pyt4 = manuscriptTree(
  id: '중2-피타고라스-04',
  title: '입체도형과 최단 거리',
  codes: const ['9수03-15'],
  summary: '직육면체의 대각선, 원뿔의 높이처럼 입체도형 속 직각삼각형을 찾고, 겉면을 따라가는 가장 짧은 거리는 전개도를 펼쳐 선분의 길이로 구해요.',
  stages: [
    stage('중2-피타고라스-04', 'compute', _c, '입체도형에서의 길이', 18, 'M2-PYT-04-C', (r, i) {
      switch (i % 4) {
        case 0:
        case 1:
          final (x, y, z, d) = _pick(r, _quad);
          final dims = [x, y, z]..shuffle(r);
          final (a, b, c) = (dims[0], dims[1], dims[2]);
          final pts = _box(a, b, c);
          if (i % 4 == 0) {
            return numQ('가로가 $a cm, 세로가 $b cm, 높이가 $c cm인 직육면체의 대각선 AG의 길이는 몇 cm일까요?', d,
                '밑면의 대각선 AC에서 AC^{2} = $a^{2} + $b^{2} = ${a * a + b * b}, △ACG에서 AG^{2} = AC^{2} + CG^{2} = ${a * a + b * b} + ${c * c} = ${d * d} = $d^{2}이므로 AG = $d cm',
                figure: geoFig(pts, seg: _boxSeg, dash: const [..._boxHidden, 'AG'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '$c cm'), ('AG', '?')]))
            .withSolution(geoFig(pts, seg: _boxSeg, dash: const [..._boxHidden, 'AG', 'AC'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '$c cm')]));
          }
          return numQ('가로가 $a cm, 세로가 $b cm인 직육면체의 대각선 AG의 길이가 $d cm일 때, 이 직육면체의 높이는 몇 cm일까요?', c,
              '높이를 h cm라 하면 AG^{2} = $a^{2} + $b^{2} + h^{2}에서 h^{2} = ${d * d} − ${a * a} − ${b * b} = ${c * c} = $c^{2}이므로 높이는 $c cm',
              figure: geoFig(pts, seg: _boxSeg, dash: const [..._boxHidden, 'AG'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '?')]));
        case 2:
          final (rad, h, l) = _rt(r);
          final pts = <String, GeoPt>{'A': (0, h.toDouble()), 'B': (-rad.toDouble(), 0), 'C': (rad.toDouble(), 0), 'O': (0, 0)};
          if (i % 8 == 2) {
            return numQ('밑면의 반지름의 길이가 $rad cm, 모선의 길이가 $l cm인 원뿔의 높이는 몇 cm일까요?', h,
                '꼭짓점 A, 밑면의 중심 O, 밑면의 둘레 위의 점 C로 직각삼각형 AOC가 생겨요. AO^{2} = $l^{2} − $rad^{2} = ${h * h} = $h^{2}이므로 높이는 $h cm',
                figure: geoFig(pts, poly: 'ABC', dash: const ['AO'], right: const ['AOC'], side: [('OC', '$rad cm'), ('AC', '$l cm'), ('AO', '?')]));
          }
          return numQ('밑면의 반지름의 길이가 $rad cm, 높이가 $h cm인 원뿔의 모선의 길이는 몇 cm일까요?', l,
              '직각삼각형 AOC에서 AC^{2} = $rad^{2} + $h^{2} = ${l * l} = $l^{2}이므로 모선의 길이는 $l cm',
              figure: geoFig(pts, poly: 'ABC', dash: const ['AO'], right: const ['AOC'], side: [('OC', '$rad cm'), ('AO', '$h cm'), ('AC', '?')]));
        default:
          final (a, h, c) = _rt(r);
          final pts = <String, GeoPt>{'A': (0, h.toDouble()), 'M': (-a.toDouble(), 0), 'N': (a.toDouble(), 0), 'H': (0, 0)};
          return numQ('밑면은 한 변의 길이가 ${2 * a} cm인 정사각형이고 높이가 $h cm인 정사각뿔이 있어요. 옆면인 이등변삼각형의 높이는 몇 cm일까요?', c,
              '꼭짓점 A에서 밑면에 내린 수선의 발 H는 밑면의 한가운데이고, 밑면의 한 변의 중점 N까지 HN = $a cm예요. 옆면의 높이 AN에서 AN^{2} = $h^{2} + $a^{2} = ${c * c} = $c^{2}이므로 $c cm',
              figure: _pyramid(a, h))
          .withSolution(geoFig(pts, poly: 'AMN', dash: const ['AH'], right: const ['AHN'], side: [('MN', '${2 * a} cm'), ('AH', '$h cm'), ('HN', '$a cm'), ('AN', '$c cm')]));
      }
    }),
    stage('중2-피타고라스-04', 'compute2', _c, '최단 거리', 18, 'M2-PYT-04-C2', (r, i) {
      switch (i % 4) {
        case 0:
          // 직육면체 앞면과 옆면을 펼친 그림: A─B─C 아래, E─F─G 위. 실은 A 에서 모서리 BF 를 지나 G 까지.
          final (p, c, s) = _pick(r, [for (final t in _tri) ...[(t.$1, t.$2, t.$3), (t.$2, t.$1, t.$3)]].where((t) => t.$1 >= 5).toList());
          final a = rnd(r, 2, p - 2), b = p - a;
          final pts = <String, GeoPt>{
            'A': (0, 0), 'B': (a.toDouble(), 0), 'C': (p.toDouble(), 0),
            'E': (0, c.toDouble()), 'F': (a.toDouble(), c.toDouble()), 'G': (p.toDouble(), c.toDouble()),
          };
          return numQ('가로가 $a cm, 세로가 $b cm, 높이가 $c cm인 직육면체의 겉면을 따라 꼭짓점 A에서 모서리 BF를 지나 꼭짓점 G까지 실을 감을 때, 실의 가장 짧은 길이는 몇 cm일까요?', s,
              '앞면과 옆면을 펼치면 실은 직사각형의 대각선 AG가 돼요. 가로는 $a + $b = $p (cm), 세로는 $c cm라서 AG^{2} = $p^{2} + $c^{2} = ${s * s} = $s^{2}, AG = $s cm',
              figure: geoFig(_box(a, b, c), seg: _boxSeg, dash: _boxHidden, side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '$c cm')]))
          .withSolution(geoFig(pts, seg: const ['AC', 'CG', 'GE', 'EA', 'BF'], dash: const ['AG'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '$c cm'), ('AG', '$s cm')]));
        case 1:
          final (l, h, s) = _rt(r);
          final pts = <String, GeoPt>{'A': (0, 0), 'C': (l.toDouble(), 0), 'B': (l.toDouble(), h.toDouble()), 'D': (0, h.toDouble())};
          return numQ('밑면의 둘레의 길이가 $l cm, 높이가 $h cm인 원기둥의 옆면을 따라 밑면의 한 점 A에서 바로 위의 점까지 실을 한 바퀴 감아 올라갈 때, 실의 가장 짧은 길이는 몇 cm일까요?', s,
              '옆면을 펼치면 가로 $l cm, 세로 $h cm인 직사각형이고 실은 그 대각선이에요. $l^{2} + $h^{2} = ${s * s} = $s^{2}이므로 $s cm',
              figure: _cylinder)
          .withSolution(geoFig(pts, poly: 'ACBD', dash: const ['AB'], right: const ['ACB'], side: [('AC', '$l cm'), ('CB', '$h cm'), ('AB', '$s cm')]));
        case 2:
          final (d, t, s) = _rt(r);
          final a = rnd(r, 1, t - 1), b = t - a;
          final pts = <String, GeoPt>{
            'A': (0, a.toDouble()), 'B': (d.toDouble(), b.toDouble()), 'H': (0, 0), 'K': (d.toDouble(), 0),
            'C': (d.toDouble(), -b.toDouble()), 'P': (d * a / t, 0), 'l': (-2, 0), 'm': (d + 2.0, 0),
          };
          return numQ('직선 l에서 점 A까지의 거리는 $a m, 점 B까지의 거리는 $b m이고, 두 점 A, B에서 l에 내린 수선의 발 사이의 거리는 $d m예요. A에서 l 위의 한 점 P에 들렀다가 B까지 갈 때, 가장 짧은 거리는 몇 m일까요?', s,
              'l에 대하여 B와 대칭인 점 C를 잡으면 PB = PC라서 AP + PB의 가장 짧은 값은 AC예요. AC^{2} = $d^{2} + ($a + $b)^{2} = ${d * d} + ${t * t} = ${s * s} = $s^{2}이므로 $s m',
              figure: geoUsed(geoFig(pts, seg: const ['lm', 'AH', 'BK', 'AP', 'PB'], right: const ['AHK', 'BKH'], side: [('AH', '$a m'), ('BK', '$b m'), ('HK', '$d m')])))
          .withSolution(geoFig(pts, seg: const ['lm', 'AH', 'BK', 'AP', 'PB'], dash: const ['KC', 'PC'], right: const ['AHK', 'BKH'], tick: const [('BK', 1), ('KC', 1)], side: [('AH', '$a m'), ('HK', '$d m')]));
        default:
          final (l2, h, s) = _pick(r, [for (final t in _tri) ...[(t.$1, t.$2, t.$3), (t.$2, t.$1, t.$3)]].where((t) => t.$1.isEven).toList());
          final l = l2 * 2;
          final pts = <String, GeoPt>{'A': (0, 0), 'C': (l2.toDouble(), 0), 'B': (l2.toDouble(), h.toDouble()), 'D': (0, h.toDouble())};
          return numQ('밑면의 둘레의 길이가 $l cm, 높이가 $h cm인 원기둥의 옆면을 따라 아래 밑면의 한 점 A에서 반 바퀴 돌아 맞은편 위 밑면의 점 B까지 갈 때, 가장 짧은 거리는 몇 cm일까요?', s,
              '옆면의 절반을 펼치면 가로 $l ÷ 2 = $l2 (cm), 세로 $h cm인 직사각형이에요. $l2^{2} + $h^{2} = ${s * s} = $s^{2}이므로 $s cm',
              figure: _cylinder)
          .withSolution(geoFig(pts, poly: 'ACBD', dash: const ['AB'], right: const ['ACB'], side: [('AC', '$l2 cm'), ('CB', '$h cm'), ('AB', '$s cm')]));
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

/// a^2 + b^2 = p^2 + q^2 (서로 다른 두 쌍, 모두 2 이상).
final List<(int, int, int, int)> _twoSums = () {
  final out = <(int, int, int, int)>[];
  for (var a = 2; a <= 15; a++) {
    for (var b = 2; b <= 15; b++) {
      for (var p = 2; p <= 15; p++) {
        final q2 = a * a + b * b - p * p;
        if (q2 < 4 || p == a || p == b) continue;
        final q = sqrt(q2).round();
        if (q * q == q2 && q <= 15) out.add((a, b, p, q));
      }
    }
  }
  return out;
}();

final ElemTree _m2PytApplied = appliedTree(
  id: '중2-피타고라스-응용',
  title: '피타고라스 정리 응용·심화',
  codes: const ['9수03-15'],
  summary: '직각삼각형을 두 번 이상 찾아 피타고라스 정리를 이어 쓰고, 세 변의 길이로 삼각형의 모양을 판별하고, 입체도형의 겉면을 펼쳐 가장 짧은 거리를 구해요.',
  remember: 'a^{2} + b^{2} = c^{2} (c는 빗변) · 가장 긴 변의 제곱이 작으면 예각, 같으면 직각, 크면 둔각',
  core: '도형 속에서 직각삼각형을 먼저 찾고, 빗변이 어느 변인지 확인한다',
  typePrefix: 'M2-PYTX',
  titles: const ['□ 안의 수', '삼각형의 모양과 x', '여러 번 쓰는 피타고라스 정리', '감아 올라가는 가장 짧은 거리', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final c = rnd(r, 5, 20), a = rnd(r, 2, c - 1);
      final b2 = c * c - a * a;
      final b = sqrt(b2);
      return numQ('∠C = 90°인 직각삼각형 ABC에서 AB = $c cm, BC = $a cm일 때, AC^{2} = □에서 □에 알맞은 수는?', b2,
          'AC^{2} = AB^{2} − BC^{2} = $c^{2} − $a^{2} = ${c * c} − ${a * a} = $b2',
          figure: geoFig(_abc(a, b), poly: 'ABC', right: const ['ACB'], side: [('AB', '$c cm'), ('BC', '$a cm')]));
    }
  },
  reverse: (r, i) {
    while (true) {
      final a = rnd(r, 3, 14), b = rnd(r, a, 16);
      final obtuse = i.isOdd;
      final xs = [
        for (var x = b + 1; x < a + b; x++)
          if (obtuse ? x * x > a * a + b * b : x * x < a * a + b * b) x,
      ];
      final right = [for (var x = b + 1; x < a + b; x++) if (x * x == a * a + b * b) x];
      if (xs.length < 2) continue;
      final what = obtuse ? '둔각삼각형' : '예각삼각형';
      return numQ('세 변의 길이가 $a cm, $b cm, x cm인 삼각형이 $what이고 x가 $b보다 클 때, 자연수 x를 모두 더하면?', xs.fold<int>(0, (s, x) => s + x),
          '$b < x < ${a + b}이고 x^{2} ${obtuse ? '>' : '<'} ${a * a + b * b}인 x는 ${xs.join(', ')}${_yo(xs.last)}${right.isEmpty ? '' : '(x = ${right.first}이면 직각삼각형)'}. 합은 ${xs.fold<int>(0, (s, x) => s + x)}');
    }
  },
  mix: (r, i) {
    final (a, b, p, q) = _pick(r, _twoSums);
    final ac = sqrt(a * a + b * b);
    final ta = acos(a / ac), tp = acos(p / ac);
    final pts = <String, GeoPt>{'A': (0, 0), 'C': (ac, 0), 'B': (a * cos(ta), -a * sin(ta)), 'D': (p * cos(tp), p * sin(tp))};
    return numQ('∠B = ∠D = 90°인 사각형 ABCD에서 AB = $a cm, BC = $b cm, AD = $p cm일 때, CD의 길이는 몇 cm일까요?', q,
        '대각선 AC를 그으면 △ABC와 △ADC가 모두 직각삼각형이라 AC^{2} = $a^{2} + $b^{2} = ${a * a + b * b}이고 AC^{2} = $p^{2} + CD^{2}이에요. CD^{2} = ${a * a + b * b} − ${p * p} = ${q * q} = $q^{2}이므로 CD = $q cm',
        figure: geoFig(pts, poly: 'ABCD', right: const ['ABC', 'ADC'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('AD', '$p cm'), ('CD', '?')]))
        .withSolution(geoFig(pts, poly: 'ABCD', dash: const ['AC'], right: const ['ABC', 'ADC'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('AD', '$p cm'), ('CD', '$q cm')]));
  },
  twoStep: (r, i) {
    final turns = i.isEven ? 2 : 3;
    // 펼친 직사각형(가로 w = 둘레 × 바퀴 수, 세로 h)의 대각선이 자연수인 경우(빗변 60 이하).
    final cands = [
      for (var w = 3 * turns; w <= 60; w += turns)
        for (var h = 3; h <= 60; h++)
          if (w * w + h * h <= 3600 && sqrt(w * w + h * h) == sqrt(w * w + h * h).roundToDouble()) (w, h, sqrt(w * w + h * h).round()),
    ];
    final (w, h, s) = _pick(r, cands);
    final l = w ~/ turns;
    final pts = <String, GeoPt>{'A': (0, 0), 'C': (w.toDouble(), 0), 'B': (w.toDouble(), h.toDouble()), 'D': (0, h.toDouble())};
    for (var k = 1; k < turns; k++) {
      pts['pqr'[k - 1]] = ((l * k).toDouble(), 0);
      pts['xyz'[k - 1]] = ((l * k).toDouble(), h.toDouble());
    }
    return numQ('밑면의 둘레의 길이가 $l cm, 높이가 $h cm인 원기둥의 옆면을 따라 밑면의 한 점 A에서 바로 위의 점까지 실을 $turns바퀴 감아 올라갈 때, 실의 가장 짧은 길이는 몇 cm일까요?', s,
        '옆면을 $turns번 이어 펼치면 가로 $l × $turns = $w cm, 세로 $h cm인 직사각형이고 실은 그 대각선이에요. $w^{2} + $h^{2} = ${s * s} = $s^{2}이므로 $s cm',
        figure: _cylinder)
        .withSolution(geoFig(pts, poly: 'ACBD', seg: [for (var k = 1; k < turns; k++) '${'pqr'[k - 1]}${'xyz'[k - 1]}'], dash: const ['AB'], side: [('AC', '$w cm'), ('CB', '$h cm'), ('AB', '$s cm')]));
  },
  speed: (r, i) {
    final (a, b, c) = _rt(r);
    if (i.isEven) return numQ('직각을 낀 두 변의 길이가 $a cm, $b cm인 직각삼각형의 빗변의 길이는 몇 cm일까요?', c, '$a^{2} + $b^{2} = ${c * c} = $c^{2}');
    return numQ('빗변의 길이가 $c cm이고 한 변의 길이가 $a cm인 직각삼각형의 나머지 한 변의 길이는 몇 cm일까요?', b, '$c^{2} − $a^{2} = ${b * b} = $b^{2}');
  },
);

final ElemUnit unitM2Pyth = ElemUnit(
  id: 'm2-pyth',
  grade: 8,
  term: 2,
  title: '피타고라스 정리',
  achievementCodes: const ['9수03-15'],
  trees: [_m2Pyt1, _m2Pyt2, _m2Pyt3, _m2Pyt4],
  applied: _m2PytApplied,
);
