/// 초5 「합동과 대칭」(대단원 `g5-sym`, 저장 기준 `초5-합동-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 모두 깔끔한 자연수이고 검증식을 함께 낸다.
/// 그림에는 문제에 주어진 길이 · 각도와 구하는 자리(?)만 적는다(대칭축 · 보조선 · 답은 그리지 않는다).
/// - Lv 2 응용: 합동인 삼각형의 대응변 · 대응각, 선대칭도형의 둘레 · 각, 점대칭도형의 변 · 각, 대칭축의 수
/// - Lv 3 심화: 대칭도형 완성 둘레, 둘레 · 각도 역산, 합동인 삼각형으로 각 구하기, 합동인 도형을 이어 붙인 둘레
/// - Lv 4 최상위: 선대칭이면서 점대칭인 도형의 조건, 돌려서 겹치는 각(회전), 합동인 직각삼각형 4개로 만든 정사각형, 겹친 직사각형
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_sym_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _tri = [(0.5, 0.0), (0.05, 1.0), (0.95, 1.0)];
const _tri2 = [(1.0, 0.5), (0.0, 0.05), (0.0, 0.95)];
const _house = [(0.5, 0.0), (1.0, 0.4), (1.0, 1.0), (0.0, 1.0), (0.0, 0.4)];
const _kite = [(0.5, 0.0), (0.9, 0.35), (0.5, 1.0), (0.1, 0.35)];
const _para = [(0.25, 0.1), (1.0, 0.1), (0.75, 0.9), (0.0, 0.9)];
const _hexLong = [(0.25, 0.1), (0.75, 0.1), (1.0, 0.5), (0.75, 0.9), (0.25, 0.9), (0.0, 0.5)];

const Map<int, String> _poly = {3: '정삼각형', 4: '정사각형', 5: '정오각형', 6: '정육각형', 8: '정팔각형', 9: '정구각형', 10: '정십각형', 12: '정십이각형'};

/// (이름, 선대칭, 점대칭)
const _shapes = [
  ('정사각형', true, true),
  ('직사각형', true, true),
  ('마름모', true, true),
  ('평행사변형', false, true),
  ('정삼각형', true, false),
  ('이등변삼각형', true, false),
  ('정오각형', true, false),
  ('정육각형', true, true),
  ('원', true, true),
];

/// 선을 이어 그리는 그림(한 붓). 겹쳐 지나는 변으로 안쪽 선까지 그린다. 보조선 · 답은 그리지 않는다.
ElemPolyFigure _strokes(List<(double, double)> pts, {List<String> sideLabels = const [], List<String> vertexLabels = const []}) =>
    ElemPolyFigure(pts, sideLabels: sideLabels, vertexLabels: vertexLabels, closed: false, fill: false);

/// 점대칭도형(평행사변형)과 대응점을 이은 두 선분. 대칭의 중심 ㅇ에서 만난다.
ElemPolyFigure _pointSym({List<String> sideLabels = const []}) => _strokes(
      const [(0.25, 0.1), (1.0, 0.1), (0.75, 0.9), (0.0, 0.9), (0.25, 0.1), (0.5, 0.5), (0.75, 0.9), (1.0, 0.1), (0.5, 0.5), (0.0, 0.9), (0.75, 0.9)],
      sideLabels: sideLabels,
      vertexLabels: const ['ㄱ', 'ㄴ', 'ㄱ′', 'ㄴ′', '', 'ㅇ'],
    );

/// 정삼각형 [n]개를 위아래 번갈아 한 줄로 이은 띠(아랫변 → 지그재그 → 윗변).
ElemPolyFigure _triStrip(int n, String side) {
  final w = n * 0.5;
  final h = 0.866 / w;
  (double, double) at(int k) => (k * 0.5 / w, k.isEven ? 0.5 + h / 2 : 0.5 - h / 2);
  final lastBottom = n.isEven ? n : n - 1;
  return _strokes([
    at(lastBottom),
    at(0),
    for (var k = 1; k <= n; k++) at(k),
    if (n.isEven) at(n - 1),
    at(1),
  ], sideLabels: ['', side]);
}

/// 합동인 두 직사각형(가로 [a], 세로 [b])을 가운데에서 직각으로 엇갈려 놓은 십자 모양의 바깥선.
ElemPolyFigure _cross(int a, int b) {
  final x0 = (a - b) / 2 / a, x1 = x0 + b / a;
  return ElemPolyFigure([
    (x0, 0), (x1, 0), (x1, x0), (1, x0), (1, x1), (x1, x1),
    (x1, 1), (x0, 1), (x0, x1), (0, x1), (0, x0), (x0, x0),
  ], sideLabels: ['${b}cm']);
}

ElemFigure _triPair(List<String> s1, List<String> v1, List<String> s2, List<String> v2) => ElemRowFigure(
      [
        ElemPolyFigure(_tri, sideLabels: s1, vertexLabels: v1),
        ElemPolyFigure(_tri2, sideLabels: s2, vertexLabels: v2),
      ],
      joiner: '≡',
      caption: '두 삼각형은 서로 합동이에요.',
    );

/// 삼각형 세 변(삼각형이 되는 자연수).
(int, int, int) _sides(Random r) {
  while (true) {
    final a = rnd(r, 4, 20), b = rnd(r, 4, 20), c = rnd(r, 4, 20);
    if (a + b > c && b + c > a && a + c > b && {a, b, c}.length == 3) return (a, b, c);
  }
}

ElemAdvancedItem g5SymLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b, c) = _sides(r);
      final p = a + b + c;
      return advNum('삼각형 ㄱㄴㄷ과 삼각형 ㄹㅁㅂ은 서로 합동이다. 삼각형 ㄱㄴㄷ의 둘레가 ${p}cm일 때, 변 ㅂㄹ의 길이는 몇 cm인지 구하시오.', c,
          '변 ㄹㅁ은 변 ㄱㄴ, 변 ㅁㅂ은 변 ㄴㄷ과 대응해요. 변 ㄴㄷ = 변 ㅁㅂ = ${b}cm이니 변 ㅂㄹ = 변 ㄷㄱ = $p − $a − $b = ${c}cm예요.',
          ['$p − $a − $b = $c'],
          figure: _triPair(['${a}cm', '', ''], const ['ㄱ', 'ㄴ', 'ㄷ'], ['', '${b}cm', '?'], const ['ㄹ', 'ㅁ', 'ㅂ']));
    case 1:
      final a = rnd(r, 35, 85), b = rnd(r, 35, 85);
      final c = 180 - a - b;
      if (c < 20) return g5SymLv2(r, i + 10);
      return advNum('삼각형 ㄱㄴㄷ과 삼각형 ㄹㅁㅂ은 서로 합동이다. 각 ㅂ의 크기는 몇 도인지 구하시오.', c,
          '각 ㅁ은 각 ㄴ과 대응하니 각 ㄴ = $b°예요. 삼각형의 세 각의 합은 180°이니 각 ㄷ = 180° − $a° − $b° = $c°이고, 각 ㅂ은 각 ㄷ과 대응해 $c°예요.',
          ['180 − $a − $b = $c'],
          figure: _triPair(const ['', '', ''], ['ㄱ $a°', 'ㄴ', 'ㄷ'], const ['', '', ''], ['ㄹ', 'ㅁ $b°', 'ㅂ ?']));
    case 2:
      final a = rnd(r, 4, 15), b = rnd(r, 4, 15), c = rnd(r, 6, 24);
      final p = 2 * a + 2 * b + c;
      return advNum('그림은 세로로 반을 접으면 완전히 겹치는 선대칭도형이다. 이 도형의 둘레는 몇 cm인지 구하시오.', p,
          '대칭축을 기준으로 양쪽 변의 길이가 같아요. 왼쪽 변들도 ${a}cm, ${b}cm이니 둘레는 $a × 2 + $b × 2 + $c = ${p}cm예요.',
          ['$a × 2 + $b × 2 + $c = $p'],
          figure: ElemPolyFigure(_house, sideLabels: ['${a}cm', '${b}cm', '${c}cm', '', '']));
    case 3:
      final ns = (_poly.keys.toList()..shuffle(r)).take(3).toList()..sort();
      final s = ns.fold<int>(0, (x, y) => x + y);
      return advNum('${ns.map((n) => _poly[n]!).join(', ')}의 대칭축의 수를 모두 더하면 몇 개인지 구하시오.', s,
          '정다각형의 대칭축의 수는 변의 수와 같아요. ${ns.join(' + ')} = $s개예요.', ['${ns.join(' + ')} = $s']);
    case 4:
      final a = rnd(r, 5, 25), b = rnd(r, 4, 20);
      if (a == b) return g5SymLv2(r, i + 10);
      final p = 2 * (a + b);
      return advNum('점대칭도형인 평행사변형 ㄱㄴㄷㄹ의 둘레가 ${p}cm이고 변 ㄱㄴ이 ${a}cm이다. 변 ㄴㄷ의 길이는 몇 cm인지 구하시오.', b,
          '점대칭도형에서 대응변의 길이는 같아요. 변 ㄱㄴ = 변 ㄷㄹ, 변 ㄴㄷ = 변 ㄹㄱ이니 (변 ㄱㄴ) + (변 ㄴㄷ) = $p ÷ 2 = ${p ~/ 2}cm, 변 ㄴㄷ = ${p ~/ 2} − $a = ${b}cm예요.',
          ['$p ÷ 2 − $a = $b'],
          figure: ElemPolyFigure(_para, vertexLabels: const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'], sideLabels: ['${a}cm', '?', '', '']));
    case 5:
      final a = rnd(r, 3, 20), b = rnd(r, 3, 20);
      if (a == b) return g5SymLv2(r, i + 10);
      return advNum('점대칭도형에서 대칭의 중심 ㅇ과 점 ㄱ 사이의 거리는 ${a}cm, 점 ㅇ과 점 ㄴ 사이의 거리는 ${b}cm이다. 점 ㄱ과 대응점 ㄱ′ 사이의 거리와 점 ㄴ과 대응점 ㄴ′ 사이의 거리의 합은 몇 cm인지 구하시오.',
          2 * (a + b), '대칭의 중심은 대응점을 이은 선분을 똑같이 둘로 나눠요. ㄱㄱ′ = ${2 * a}cm, ㄴㄴ′ = ${2 * b}cm이니 합은 ${2 * (a + b)}cm예요.',
          ['$a × 2 + $b × 2 = ${2 * (a + b)}'],
          figure: _pointSym(sideLabels: ['', '', '', '', '${a}cm', '', '', '${b}cm']));
    case 6:
      final w = rnd(r, 4, 20), h = rnd(r, 3, 15);
      if (w == h) return g5SymLv2(r, i + 10);
      final p = 2 * (2 * w + h);
      return advNum('가로가 ${w}cm, 세로가 ${h}cm인 합동인 직사각형 2개를 세로끼리 맞닿게 옆으로 이어 붙여 큰 직사각형을 만들었다. 큰 직사각형의 둘레는 몇 cm인지 구하시오.', p,
          '합동이니 두 직사각형의 크기가 같아요. 큰 직사각형은 가로 $w × 2 = ${2 * w}cm, 세로 ${h}cm이니 둘레는 (${2 * w} + $h) × 2 = ${p}cm예요.',
          ['($w × 2 + $h) × 2 = $p'],
          figure: _strokes(const [(0.5, 0.2), (0, 0.2), (0, 0.8), (0.5, 0.8), (0.5, 0.2), (1, 0.2), (1, 0.8), (0.5, 0.8)],
              sideLabels: ['${w}cm', '${h}cm']));
    case 7:
      final a = rnd(r, 40, 100), b = rnd(r, 90, 130);
      final c = 360 - a - 2 * b;
      if (c < 25 || c > 120) return g5SymLv2(r, i + 10);
      return advNum('사각형 ㄱㄴㄷㄹ은 직선 ㄱㄷ을 대칭축으로 하는 선대칭도형이다. 각 ㄷ의 크기는 몇 도인지 구하시오.', c,
          '각 ㄹ은 각 ㄴ의 대응각이라 $b°예요. 사각형의 네 각의 합은 360°이니 각 ㄷ = 360° − $a° − $b° − $b° = $c°예요.',
          ['360 − $a − $b − $b = $c'],
          figure: ElemPolyFigure(_kite, vertexLabels: ['ㄱ $a°', 'ㄴ $b°', 'ㄷ ?', 'ㄹ']));
    case 8:
      final a = rnd(r, 50, 130);
      if (a == 90 || a == 120) return g5SymLv2(r, i + 10);
      return advNum('점대칭도형인 평행사변형 ㄱㄴㄷㄹ에서 각 ㄱ이 $a°이다. 각 ㄴ과 각 ㄹ의 크기의 합은 몇 도인지 구하시오.', 360 - 2 * a,
          '각 ㄷ은 각 ㄱ의 대응각이라 $a°예요. 네 각의 합은 360°이니 각 ㄴ + 각 ㄹ = 360° − $a° − $a° = ${360 - 2 * a}°예요.',
          ['360 − $a − $a = ${360 - 2 * a}'],
          figure: ElemPolyFigure(_para, vertexLabels: ['ㄱ $a°', 'ㄴ', 'ㄷ', 'ㄹ']));
    default:
      final pickd = (List.of(_shapes)..shuffle(r)).take(5).toList();
      final both = pickd.where((s) => s.$2 && s.$3).length;
      if (both == 0) return g5SymLv2(r, i + 10);
      return advNum('${pickd.map((s) => s.$1).join(', ')} 중에서 선대칭도형이면서 점대칭도형인 것은 모두 몇 개인지 구하시오.', both,
          '두 성질을 모두 가진 것은 ${euro(pickd.where((s) => s.$2 && s.$3).map((s) => s.$1).join(', '))} $both개예요.',
          ['${pickd.map((s) => s.$2 && s.$3 ? '1' : '0').join(' + ')} = $both']);
  }
}

ElemAdvancedItem g5SymLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final a = rnd(r, 3, 15), b = rnd(r, 3, 15), c = rnd(r, 3, 15), ax = rnd(r, 8, 30);
      final p = 2 * (a + b + c);
      return advNum('대칭축 위에 놓인 길이 ${ax}cm인 변을 사이에 두고, 대칭축의 한쪽에 길이가 ${a}cm, ${b}cm, ${c}cm인 변을 차례로 그렸다. 이 도형이 선대칭도형이 되도록 나머지 반쪽을 그려 완성했을 때, 완성한 도형의 둘레는 몇 cm인지 구하시오.', p,
          '대칭축 위의 변은 완성한 도형의 안쪽에 들어가 둘레에 넣지 않아요. 반대쪽에도 같은 길이의 변이 생기니 둘레는 ($a + $b + $c) × 2 = ${p}cm예요.',
          ['($a + $b + $c) × 2 = $p']);
    case 1:
      final a = rnd(r, 5, 20), b = rnd(r, 5, 20);
      if (a == b) return g5SymLv3(r, i + 10);
      final p = 2 * (a + b);
      return advNum('사각형 ㄱㄴㄷㄹ은 직선 ㄱㄷ을 대칭축으로 하는 선대칭도형이다. 둘레가 ${p}cm이고 변 ㄱㄴ이 ${a}cm일 때, 변 ㄷㄹ의 길이는 몇 cm인지 구하시오.', b,
          '변 ㄱㄹ = 변 ㄱㄴ = ${a}cm, 변 ㄷㄹ = 변 ㄷㄴ이에요. 그러니 (변 ㄱㄴ + 변 ㄴㄷ) × 2 = $p, 변 ㄷㄹ = $p ÷ 2 − $a = ${b}cm예요.',
          ['($a + $b) × 2 = $p'],
          figure: ElemPolyFigure(_kite, vertexLabels: const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'], sideLabels: ['${a}cm', '', '?', '']));
    case 2:
      final a = rnd(r, 4, 15), b = rnd(r, 4, 15), c = rnd(r, 4, 15);
      if ({a, b, c}.length < 3) return g5SymLv3(r, i + 10);
      final p = 2 * (a + b + c);
      return advNum('점대칭도형인 육각형 ㄱㄴㄷㄹㅁㅂ의 둘레가 ${p}cm이다. 변 ㄱㄴ이 ${a}cm, 변 ㄴㄷ이 ${b}cm일 때, 변 ㅂㄱ의 길이는 몇 cm인지 구하시오.', c,
          '점대칭도형에서 마주 보는 변이 대응변이에요. ㄱㄴ = ㄹㅁ, ㄴㄷ = ㅁㅂ, ㄷㄹ = ㅂㄱ이니 ㄱㄴ + ㄴㄷ + ㄷㄹ = $p ÷ 2 = ${p ~/ 2}cm, 변 ㅂㄱ = 변 ㄷㄹ = ${p ~/ 2} − $a − $b = ${c}cm예요.',
          ['$p ÷ 2 − $a − $b = $c'],
          figure: ElemPolyFigure(_hexLong, vertexLabels: const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ'], sideLabels: ['${a}cm', '${b}cm', '', '', '', '?']));
    case 3:
      final a = rnd(r, 40, 90), b = rnd(r, 30, 80);
      final c = 180 - a - b;
      if (c < 20 || c == a) return g5SymLv3(r, i + 10);
      return advNum('삼각형 ㄱㄴㄷ과 삼각형 ㄷㄹㄱ은 서로 합동이고, 꼭짓점 ㄱ은 꼭짓점 ㄷ과, 꼭짓점 ㄴ은 꼭짓점 ㄹ과 대응한다. 각 ㄱㄴㄷ이 $a°, 각 ㄴㄱㄷ이 $b°일 때, 각 ㄷㄱㄹ의 크기는 몇 도인지 구하시오.', c,
          '각 ㄷㄱㄹ은 삼각형 ㄷㄹㄱ에서 꼭짓점 ㄱ의 각이고, 이 꼭짓점은 삼각형 ㄱㄴㄷ의 꼭짓점 ㄷ과 대응해요. 각 ㄱㄷㄴ = 180° − $a° − $b° = $c°이니 각 ㄷㄱㄹ도 $c°예요.',
          ['180 − $a − $b = $c'],
          figure: _strokes(const [(0.3, 0.05), (0, 0.95), (0.7, 0.95), (1, 0.05), (0.3, 0.05), (0.7, 0.95)],
              vertexLabels: ['ㄱ', 'ㄴ $a°', 'ㄷ', 'ㄹ']));
    case 4:
      final a = rnd(r, 10, 70) * 2;
      final b = (180 - a) ~/ 2;
      if (b < 15) return g5SymLv3(r, i + 10);
      return advNum('선대칭도형인 삼각형 ㄱㄴㄷ에서 대칭축이 꼭짓점 ㄱ을 지나고, 각 ㄴㄱㄷ이 $a°이다. 각 ㄱㄴㄷ의 크기는 몇 도인지 구하시오.', b,
          '대칭축이 꼭짓점 ㄱ을 지나니 각 ㄱㄴㄷ과 각 ㄱㄷㄴ은 대응각으로 크기가 같아요. (180° − $a°) ÷ 2 = $b°예요.', ['(180 − $a) ÷ 2 = $b'],
          figure: ElemPolyFigure(const [(0.5, 0.05), (0.05, 0.95), (0.95, 0.95)], vertexLabels: ['ㄱ $a°', 'ㄴ ?', 'ㄷ']));
    case 5:
      final n = pick(r, _poly.keys.toList()), s = rnd(r, 3, 15);
      return advNum('대칭축이 $n개인 정다각형의 한 변의 길이가 ${s}cm이다. 이 정다각형의 둘레는 몇 cm인지 구하시오.', n * s,
          '정다각형의 대칭축의 수는 변의 수와 같으니 이 도형은 ${yeyo('${_poly[n]}')}. 둘레는 $s × $n = ${n * s}cm예요.', ['$s × $n = ${n * s}']);
    case 6:
      final b = rnd(r, 4, 20), h = rnd(r, 3, 15);
      final s = b * h;
      if (s.isOdd) return g5SymLv3(r, i + 10);
      return advNum('밑변이 ${b}cm, 높이가 ${h}cm인 평행사변형은 점대칭도형이다. 이 평행사변형을 대칭의 중심을 지나는 직선으로 잘라 합동인 두 조각으로 나누었을 때, 한 조각의 넓이는 몇 cm²인지 구하시오.', s ~/ 2,
          '대칭의 중심을 지나는 직선으로 자른 두 조각은 서로 합동이라 넓이가 같아요. 평행사변형의 넓이 $b × $h = ${s}cm²의 반이니 ${s ~/ 2}cm²예요.', ['$b × $h ÷ 2 = ${s ~/ 2}']);
    case 7:
      final n = rnd(r, 3, 12), s = rnd(r, 2, 12);
      return advNum('한 변의 길이가 ${s}cm인 합동인 정삼각형 $n개를 변끼리 맞닿게 위아래를 번갈아 가며 한 줄로 이어 붙였다. 만든 도형의 둘레는 몇 cm인지 구하시오.', (n + 2) * s,
          '정삼각형 하나를 더 붙일 때마다 둘레에 변 1개가 늘어나요. 정삼각형 1개일 때 변 3개, $n개일 때 $n + 2 = ${n + 2}개이니 둘레는 ${n + 2} × $s = ${(n + 2) * s}cm예요.',
          ['($n + 2) × $s = ${(n + 2) * s}'],
          figure: _triStrip(n, '${s}cm'));
    case 8:
      final a = rnd(r, 40, 110), c = rnd(r, 40, 110);
      final rest = 360 - a - c;
      if (rest.isOdd || rest ~/ 2 < 40 || rest ~/ 2 > 150) return g5SymLv3(r, i + 10);
      return advNum('사각형 ㄱㄴㄷㄹ은 직선 ㄱㄷ을 대칭축으로 하는 선대칭도형이다. 각 ㄱ이 $a°, 각 ㄷ이 $c°일 때, 각 ㄴ의 크기는 몇 도인지 구하시오.', rest ~/ 2,
          '각 ㄴ과 각 ㄹ은 대응각이라 크기가 같아요. (360° − $a° − $c°) ÷ 2 = ${rest ~/ 2}°예요.', ['(360 − $a − $c) ÷ 2 = ${rest ~/ 2}'],
          figure: ElemPolyFigure(_kite, vertexLabels: ['ㄱ $a°', 'ㄴ ?', 'ㄷ $c°', 'ㄹ']));
    default:
      final a = rnd(r, 3, 20) * 2, b = rnd(r, 3, 20) * 2;
      if (a == b) return g5SymLv3(r, i + 10);
      return advNum('점대칭도형에서 점 ㄱ과 대응점 ㄱ′ 사이의 거리는 ${a}cm, 점 ㄴ과 대응점 ㄴ′ 사이의 거리는 ${b}cm이다. 대칭의 중심을 ㅇ이라 할 때, 선분 ㅇㄱ과 선분 ㅇㄴ′의 길이의 합은 몇 cm인지 구하시오.', (a + b) ~/ 2,
          '대칭의 중심은 대응점을 이은 선분을 똑같이 둘로 나눠요. ㅇㄱ = $a ÷ 2 = ${a ~/ 2}cm, ㅇㄴ′ = $b ÷ 2 = ${b ~/ 2}cm이니 합은 ${(a + b) ~/ 2}cm예요.',
          ['$a ÷ 2 + $b ÷ 2 = ${(a + b) ~/ 2}'],
          figure: _pointSym());
  }
}

ElemAdvancedItem g5SymLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final a = rnd(r, 30, 80);
      final p = rnd(r, 3, 15) * 4;
      return advNum('선대칭도형이면서 점대칭도형인 사각형 ㄱㄴㄷㄹ은 네 변의 길이가 모두 같고, 각 ㄱ이 $a°이다. 이 사각형의 둘레가 ${p}cm일 때, (각 ㄴ의 크기) + (한 변의 길이)의 값을 구하시오.', 180 - a + p ~/ 4,
          '네 변의 길이가 같으니 마름모예요. 이웃한 두 각의 합은 180°이니 각 ㄴ = ${180 - a}°, 한 변은 $p ÷ 4 = ${p ~/ 4}cm예요. ${180 - a} + ${p ~/ 4} = ${yeyo('${180 - a + p ~/ 4}')}.',
          ['180 − $a + $p ÷ 4 = ${180 - a + p ~/ 4}'],
          figure: ElemPolyFigure(const [(0, 0.5), (0.5, 0.2), (1, 0.5), (0.5, 0.8)], vertexLabels: ['ㄱ $a°', 'ㄴ ?', 'ㄷ', 'ㄹ']));
    case 1:
      final n = pick(r, const [3, 4, 5, 6, 8, 9, 10, 12]);
      return advNum('${eulReul(_poly[n]!)} 한 점을 중심으로 돌릴 때, 처음 모양과 완전히 겹치게 되는 가장 작은 돌린 각의 크기는 몇 도인지 구하시오.', 360 ~/ n,
          '${eunNeun(_poly[n]!)} 꼭짓점이 $n개라 한 바퀴(360°)를 $n등분한 각만큼 돌릴 때마다 겹쳐요. 360° ÷ $n = ${360 ~/ n}°예요.',
          ['360 ÷ $n = ${360 ~/ n}']);
    case 2:
      final n = pick(r, const [3, 4, 5, 6, 8, 9, 10, 12]);
      final ang = 360 ~/ n;
      final pt = n.isEven ? 1 : 0;
      return advNum('어떤 정다각형을 한 점을 중심으로 $ang°씩 돌릴 때마다 처음 모양과 완전히 겹친다($ang°는 겹치는 가장 작은 각). 이 정다각형의 대칭축의 수와, 점대칭도형이면 1 · 아니면 0을 더한 값을 구하시오.', n + pt,
          '360° ÷ $ang° = $n이니 ${_poly[n]}이고 대칭축은 $n개예요. 변의 수가 ${n.isEven ? '짝수라 점대칭도형이에요(1)' : '홀수라 점대칭도형이 아니에요(0)'}. $n + $pt = ${yeyo('${n + pt}')}.',
          ['360 ÷ $ang = $n', '$n + $pt = ${n + pt}']);
    case 3:
      final a = rnd(r, 4, 15), b = rnd(r, 3, 12);
      if (a == b) return g5SymLv4(r, i + 10);
      final p = 2 * a + 4 * b;
      return advNum('육각형 ㄱㄴㄷㄹㅁㅂ은 선대칭도형이면서 점대칭도형이고, 변 ㄱㄴ과 변 ㄹㅁ은 서로 대응변이며 나머지 네 변의 길이는 모두 같다. 둘레가 ${p}cm이고 변 ㄱㄴ이 ${a}cm일 때, 변 ㄴㄷ의 길이는 몇 cm인지 구하시오.', b,
          '변 ㄹㅁ = 변 ㄱㄴ = ${a}cm이고 나머지 네 변은 같아요. ($p − $a × 2) ÷ 4 = ${b}cm예요.', ['($p − $a × 2) ÷ 4 = $b'],
          figure: ElemPolyFigure(_hexLong, vertexLabels: const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ'], sideLabels: ['${a}cm', '?', '', '', '', '']));
    case 4:
      final a = rnd(r, 2, 12), b = rnd(r, 2, 12);
      if (a == b) return g5SymLv4(r, i + 10);
      if ((a * b).isOdd) return g5SymLv4(r, i + 10);
      final big = (a + b) * (a + b), inner = big - 2 * a * b;
      return advNum('두 변이 ${a}cm, ${b}cm인 합동인 직각삼각형 4개를 겹치지 않게 돌려 놓아, 한 변이 ${a + b}cm인 큰 정사각형 안에 꼭 맞게 붙였더니 가운데에 정사각형 모양의 빈 곳이 생겼다. 가운데 빈 곳의 넓이는 몇 cm²인지 구하시오.', inner,
          '큰 정사각형의 넓이는 ${a + b} × ${a + b} = ${big}cm², 직각삼각형 하나의 넓이는 $a × $b ÷ 2 = ${a * b ~/ 2}cm²예요. 네 개를 빼면 $big − ${a * b ~/ 2} × 4 = ${inner}cm²예요.',
          ['($a + $b) × ($a + $b) − $a × $b ÷ 2 × 4 = $inner'],
          figure: _strokes([
            (0, 0), (1, 0), (1, 1), (0, 1), (0, 0),
            (a / (a + b), 0), (1, a / (a + b)), (1 - a / (a + b), 1), (0, 1 - a / (a + b)), (a / (a + b), 0),
          ], sideLabels: ['', '${a + b}cm', '', '', '${a}cm']));
    case 5:
      final a = rnd(r, 8, 25), b = rnd(r, 2, a - 3);
      final p = 4 * a;
      return advNum('가로가 ${a}cm, 세로가 ${b}cm인 합동인 직사각형 2개를 가운데가 꼭 맞게 겹치도록 직각으로 엇갈려 놓아 십자 모양을 만들었다. 십자 모양의 둘레는 몇 cm인지 구하시오.', p,
          '겹친 부분은 한 변이 ${b}cm인 정사각형이에요. 두 직사각형의 둘레의 합 ($a + $b) × 2 × 2에서 겹친 정사각형의 네 변(안쪽으로 들어간 부분) $b × 4를 빼면 ${p}cm예요.',
          ['($a + $b) × 2 × 2 − $b × 4 = $p'],
          figure: _cross(a, b));
    case 6:
      final a = rnd(r, 100, 150);
      final rest = 540 - a - 180;
      if (rest.isOdd) return g5SymLv4(r, i + 10);
      return advNum('오각형 ㄱㄴㄷㄹㅁ은 꼭짓점 ㄱ을 지나는 대칭축이 있는 선대칭도형이다. 각 ㄱ이 $a°이고 각 ㄷ과 각 ㄹ이 모두 직각일 때, 각 ㄴ의 크기는 몇 도인지 구하시오.', rest ~/ 2,
          '오각형의 다섯 각의 합은 540°예요. 각 ㄴ과 각 ㅁ은 대응각이라 같으니 (540° − $a° − 90° − 90°) ÷ 2 = ${rest ~/ 2}°예요.',
          ['(540 − $a − 90 − 90) ÷ 2 = ${rest ~/ 2}'],
          figure: ElemPolyFigure(_house, vertexLabels: ['ㄱ $a°', 'ㄴ ?', 'ㄷ', 'ㄹ', 'ㅁ'], rightAngles: const [2, 3]));
    case 7:
      final a = rnd(r, 3, 15), b = rnd(r, 3, 15);
      if (a == b) return g5SymLv4(r, i + 10);
      return advNum('밑변이 ${a}cm, 높이가 ${b}cm인 직각삼각형이 있다. 이 삼각형의 빗변의 가운데 점을 대칭의 중심으로 하는 점대칭도형이 되도록 나머지 부분을 그려 완성했다. 완성한 도형의 넓이는 몇 cm²인지 구하시오.', a * b,
          '빗변의 가운데 점을 중심으로 180° 돌리면 같은 직각삼각형이 하나 더 생겨 가로 ${a}cm, 세로 ${b}cm인 직사각형이 돼요. 넓이는 $a × $b = ${a * b}cm²예요.', ['$a × $b ÷ 2 × 2 = ${a * b}'],
          figure: ElemPolyFigure(const [(0.1, 0.05), (0.1, 0.95), (0.9, 0.95)], sideLabels: ['${b}cm', '${a}cm', ''], rightAngles: const [1]));
    case 8:
      final k = rnd(r, 5, 12);
      final hits = [for (final n in _poly.keys) if (n.isEven && n <= k) n];
      if (hits.isEmpty) return g5SymLv4(r, i + 10);
      return advNum('${_poly.values.join(', ')} 중에서 점대칭도형이면서 대칭축이 $k개 이하인 것은 모두 몇 개인지 구하시오.', hits.length,
          '정다각형은 변의 수가 짝수일 때만 점대칭도형이에요. 그중 대칭축(변의 수)이 $k개 이하인 것은 ${euro(hits.map((n) => _poly[n]!).join(', '))} ${hits.length}개예요.',
          ['${hits.map((_) => '1').join(' + ')} = ${hits.length}', for (final n in hits) '$n <= $k']);
    default:
      final s = rnd(r, 3, 12) * 3;
      final p = 4 * s ~/ 3;
      return advNum('대칭축이 3개인 삼각형의 둘레가 ${s}cm이다. 이 삼각형 2개를 한 변끼리 꼭 맞게 붙여 만든 사각형은 선대칭도형이면서 점대칭도형이다. 이 사각형의 둘레는 몇 cm인지 구하시오.', p,
          '대칭축이 3개인 삼각형은 정삼각형이니 한 변은 $s ÷ 3 = ${s ~/ 3}cm예요. 두 개를 붙이면 맞닿은 변이 안으로 들어가고 변 4개가 남아 ${s ~/ 3} × 4 = ${p}cm예요.',
          ['$s ÷ 3 × 4 = $p']);
  }
}

final ElemAdvancedLadder g5SymLadder = ElemAdvancedLadder(
  unitId: 'g5-sym',
  treeId: '초5-합동-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '대응변 · 대응각 · 대칭도형 기초 응용',
      summary: '합동인 도형의 대응변 · 대응각을 찾고, 선대칭 · 점대칭도형의 둘레와 각, 대칭축의 수를 구해요.',
      typeTitles: const ['합동인 도형의 대응변 · 대응각', '선대칭 · 점대칭도형의 둘레와 각', '대칭축의 수 · 성질'],
      seconds: 50,
      gen: g5SymLv2,
      guideSource: g5SymGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '대칭도형 완성 · 둘레 · 각도 역산',
      summary: '대칭도형을 완성한 둘레를 구하고, 둘레와 각도를 거꾸로 따지고, 합동인 삼각형으로 각을 찾고, 합동인 도형을 이어 붙인 둘레를 구해요.',
      typeTitles: const ['완성한 대칭도형의 둘레', '둘레 · 각도 역산', '합동인 도형 이어 붙이기'],
      seconds: 80,
      gen: g5SymLv3,
      guideSource: g5SymGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '선대칭 + 점대칭 복합 조건 · 돌려서 겹치기',
      summary: '선대칭이면서 점대칭인 도형의 조건을 쓰고, 돌려서 겹치는 각과 정다각형을 연결하고, 합동인 도형을 겹치거나 붙인 넓이 · 둘레를 구해요.',
      typeTitles: const ['선대칭 + 점대칭 복합 조건', '돌려서 겹치는 각', '합동인 도형의 조합'],
      seconds: 100,
      gen: g5SymLv4,
      guideSource: g5SymGuideLv4,
    ),
  ],
);
