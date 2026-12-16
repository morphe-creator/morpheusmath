/// 초5 「다각형의 둘레와 넓이」(대단원 `g5-area`, 저장 기준 `초5-넓이-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 답은 모두 깔끔한 자연수이고 검증식을 함께 낸다.
/// 그림은 바깥 변의 길이만 적는다(보조선 · 답이 보이는 표시는 넣지 않는다).
/// - Lv 2 응용: 둘레로 넓이 · 넓이로 둘레, 기본 도형 역산(높이 · 밑변 · 대각선), 넓이 단위, 길을 뺀 넓이
/// - Lv 3 심화: 복합 도형(ㄱ자 모양), 직각삼각형의 높이, 이웃한 변의 높이, 넓이가 같은 도형으로 역산
/// - Lv 4 최상위: 겹친 도형, 계단 모양 둘레, 사다리꼴 · 평행사변형 안의 삼각형(등적변형), 둘레 · 넓이 최대 · 최소
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_area_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 선을 이어 그리는 그림(꺾은선 한 붓). 겹쳐 지나는 변으로 안쪽 선까지 그린다. 보조선 · 답은 그리지 않는다.
ElemPolyFigure _strokes(List<(double, double)> pts, {List<String> sideLabels = const [], List<String> vertexLabels = const []}) =>
    ElemPolyFigure(pts, sideLabels: sideLabels, vertexLabels: vertexLabels, closed: false, fill: false);

/// 두 직사각형이 겹친 그림. [overlap] 이 있으면 겹친 부분의 가로 · 세로를 적는다.
ElemPolyFigure _overlapRects(String w1, String h1, String w2, String h2, {String a = '', String b = ''}) => _strokes(
      const [(0, 1), (0, 0.35), (0.4, 0.35), (0.4, 0), (1, 0), (1, 0.7), (0.4, 0.7), (0.4, 0.35), (0.62, 0.35), (0.62, 1), (0, 1)],
      sideLabels: [h1, '', '', w2, h2, '', b, a, '', '', w1],
    );

ElemAdvancedItem g5AreaLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w = rnd(r, 5, 25), h = rnd(r, 3, 20), p = 2 * (w + h);
      return advNum('둘레가 ${p}cm이고 가로가 ${w}cm인 직사각형의 넓이는 몇 cm²인지 구하시오.', w * h,
          '(가로) + (세로) = $p ÷ 2 = ${w + h}이니 세로는 ${w + h} − $w = ${h}cm예요. 넓이는 $w × $h = ${w * h}cm²예요.', ['($p ÷ 2 − $w) × $w = ${w * h}']);
    case 1:
      final s = rnd(r, 3, 25);
      return advNum('넓이가 ${s * s}cm²인 정사각형의 둘레는 몇 cm인지 구하시오.', 4 * s,
          '같은 수를 두 번 곱해 ${iGa(s * s)} 되는 수는 $s이니 한 변은 ${s}cm예요. 둘레는 $s × 4 = ${4 * s}cm예요.', ['$s × $s = ${s * s}', '$s × 4 = ${4 * s}']);
    case 2:
      final b = rnd(r, 3, 15) * 2, h = rnd(r, 3, 15);
      return advNum('밑변이 ${b}cm, 높이가 ${h}cm인 삼각형과 넓이가 같고 높이도 같은 평행사변형이 있다. 이 평행사변형의 밑변은 몇 cm인지 구하시오.', b ~/ 2,
          '삼각형의 넓이는 $b × $h ÷ 2 = ${b * h ~/ 2}cm²예요. 평행사변형은 (밑변) × $h = ${b * h ~/ 2}이니 밑변은 ${b ~/ 2}cm예요.',
          ['$b × $h ÷ 2 = ${b ~/ 2} × $h']);
    case 3:
      final a = rnd(r, 3, 12), c = a + rnd(r, 2, 12), h0 = rnd(r, 2, 14);
      final h = (a + c).isOdd && h0.isOdd ? h0 + 1 : h0;
      final ar = (a + c) * h ~/ 2;
      return advNum('넓이가 ${ar}cm²이고 윗변이 ${a}cm, 아랫변이 ${c}cm인 사다리꼴의 높이는 몇 cm인지 구하시오.', h,
          '(윗변 + 아랫변) × (높이) ÷ 2 = $ar이니 (높이) = $ar × 2 ÷ ($a + $c) = ${h}cm예요.', ['($a + $c) × $h ÷ 2 = $ar']);
    case 4:
      final p = rnd(r, 3, 15) * 2, q = rnd(r, 3, 20);
      return advNum('넓이가 ${p * q ~/ 2}cm²인 마름모의 한 대각선이 ${p}cm이다. 다른 대각선은 몇 cm인지 구하시오.', q,
          '(한 대각선) × (다른 대각선) ÷ 2 = (넓이)이니 ${p * q ~/ 2} × 2 ÷ $p = ${q}cm예요.', ['$p × $q ÷ 2 = ${p * q ~/ 2}']);
    case 5:
      final a = rnd(r, 2, 9), b = rnd(r, 2, 9) * 10;
      return advNum('가로가 ${a}m, 세로가 ${b}cm인 직사각형 모양 천의 넓이는 몇 cm²인지 구하시오.', a * 100 * b,
          '단위를 cm로 맞춰요. ${a}m = ${a * 100}cm이니 ${a * 100} × $b = ${a * 100 * b}cm²예요.', ['$a × 100 × $b = ${a * 100 * b}']);
    case 6:
      final w = rnd(r, 10, 30), h = rnd(r, 8, 25), p = rnd(r, 1, 3);
      return advNum('가로 ${w}m, 세로 ${h}m인 직사각형 모양 밭에 폭이 ${p}m인 길을 가로 방향으로 끝에서 끝까지 하나 냈다. 길을 뺀 밭의 넓이는 몇 m²인지 구하시오.', w * (h - p),
          '길을 한쪽으로 옮겨 붙여 생각하면 남은 밭은 가로 ${w}m, 세로 $h − $p = ${h - p}m인 직사각형이에요. $w × ${h - p} = ${w * (h - p)}m²예요.',
          ['$w × ($h − $p) = ${w * (h - p)}'],
          figure: _strokes(const [(0, 0), (1, 0), (1, 1), (0, 1), (0, 0.78), (1, 0.78), (1, 0.62), (0, 0.62), (0, 0)],
              sideLabels: ['${w}m', '${h}m', '', '', '', '${p}m', '', '']));
    case 7:
      final w = rnd(r, 6, 24), h0 = rnd(r, 3, w - 2);
      final h = (w + h0).isOdd ? h0 + 1 : h0;
      if (h >= w) return g5AreaLv2(r, i + 10);
      final s = (w + h) ~/ 2;
      return advNum('가로 ${w}cm, 세로 ${h}cm인 직사각형과 둘레가 같은 정사각형의 넓이는 몇 cm²인지 구하시오.', s * s,
          '직사각형의 둘레는 ($w + $h) × 2 = ${2 * (w + h)}cm예요. 정사각형의 한 변은 ${2 * (w + h)} ÷ 4 = ${s}cm이니 넓이는 $s × $s = ${s * s}cm²예요.',
          ['($w + $h) × 2 ÷ 4 = $s', '$s × $s = ${s * s}']);
    case 8:
      final p = rnd(r, 2, 10) * 2, q = rnd(r, 4, 20);
      return advNum('마름모의 네 꼭짓점을 지나고 두 대각선과 평행한 변으로 마름모를 둘러싼 직사각형을 그렸더니, 직사각형의 넓이가 ${p * q}cm²였다. 마름모의 넓이는 몇 cm²인지 구하시오.', p * q ~/ 2,
          '직사각형의 가로와 세로가 마름모의 두 대각선과 같아요. 마름모의 넓이는 직사각형 넓이의 반이니 ${p * q} ÷ 2 = ${(p * q) ~/ 2}cm²예요.', ['$p × $q ÷ 2 = ${(p * q) ~/ 2}']);
    default:
      for (var t = 0; t < 400; t++) {
        final b = rnd(r, 4, 20), h = rnd(r, 3, 15), b2 = rnd(r, 4, 30);
        if ((2 * b * h) % b2 != 0 || b2 == b) continue;
        final h2 = 2 * b * h ~/ b2;
        return advNum('밑변이 ${b}cm, 높이가 ${h}cm인 평행사변형과 넓이가 같은 삼각형이 있다. 삼각형의 밑변이 ${b2}cm일 때 높이는 몇 cm인지 구하시오.', h2,
            '평행사변형의 넓이는 $b × $h = ${b * h}cm²예요. 삼각형은 $b2 × (높이) ÷ 2 = ${b * h}이니 높이는 ${b * h} × 2 ÷ $b2 = ${h2}cm예요.',
            ['$b × $h = $b2 × $h2 ÷ 2']);
      }
      return g5AreaLv2(r, 0);
  }
}

/// ㄱ자 모양(직사각형 오른쪽 위 귀퉁이를 잘라 낸 도형). 바깥 변 길이만 적는다.
ElemFigure _lShape(int w, int h, int cw, int ch) {
  final fx = 1 - cw / w, fy = ch / h;
  return ElemPolyFigure(
    [(0, 0), (fx, 0), (fx, fy), (1, fy), (1, 1), (0, 1)],
    sideLabels: ['${w - cw}cm', '${ch}cm', '${cw}cm', '${h - ch}cm', '${w}cm', '${h}cm'],
  );
}

ElemAdvancedItem g5AreaLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w = rnd(r, 8, 20), h = rnd(r, 6, 16), cw = rnd(r, 2, w - 3), ch = rnd(r, 2, h - 3);
      return advNum('그림과 같이 모든 각이 직각인 도형의 넓이는 몇 cm²인지 구하시오.', w * h - cw * ch,
          '큰 직사각형 $w × $h = ${w * h}cm²에서 잘라 낸 귀퉁이 $cw × $ch = ${cw * ch}cm²를 빼요. ${w * h} − ${cw * ch} = ${w * h - cw * ch}cm²예요.',
          ['$w × $h − $cw × $ch = ${w * h - cw * ch}', '($w − $cw) + $cw = $w', '$ch + ($h − $ch) = $h'],
          figure: _lShape(w, h, cw, ch));
    case 1:
      final k = rnd(r, 1, 4);
      final a = 15 * k, b = 20 * k, c = 25 * k;
      return advNum('세 변의 길이가 ${a}cm, ${b}cm, ${c}cm인 직각삼각형이 있다. 가장 긴 변을 밑변으로 할 때 높이는 몇 cm인지 구하시오.', 12 * k,
          '직각을 낀 두 변 ${a}cm, ${b}cm로 넓이를 구하면 $a × $b ÷ 2 = ${a * b ~/ 2}cm²예요. 가장 긴 변 ${c}cm를 밑변으로 하면 높이는 ${a * b ~/ 2} × 2 ÷ $c = ${12 * k}cm예요.',
          ['$a × $b ÷ 2 = $c × ${12 * k} ÷ 2']);
    case 2:
      final a = rnd(r, 3, 12), c = a + rnd(r, 2, 14), h0 = rnd(r, 3, 14);
      final h = (a + c).isOdd && h0.isOdd ? h0 + 1 : h0;
      final ar = (a + c) * h ~/ 2;
      return advNum('넓이가 ${ar}cm²이고 높이가 ${h}cm인 사다리꼴의 윗변이 ${a}cm이다. 아랫변은 몇 cm인지 구하시오.', c,
          '(윗변 + 아랫변) = $ar × 2 ÷ $h = ${a + c}cm이니 아랫변은 ${a + c} − $a = ${c}cm예요.', ['($a + $c) × $h ÷ 2 = $ar']);
    case 3:
      final h = rnd(r, 3, 15), d = rnd(r, 1, 10), w = h + d, p = 2 * (w + h);
      return advNum('둘레가 ${p}cm인 직사각형의 가로가 세로보다 ${d}cm 더 길다. 이 직사각형의 넓이는 몇 cm²인지 구하시오.', w * h,
          '(가로) + (세로) = $p ÷ 2 = ${w + h}cm예요. 세로는 (${w + h} − $d) ÷ 2 = ${h}cm, 가로는 ${w}cm이니 넓이는 $w × $h = ${w * h}cm²예요.',
          ['($w + $h) × 2 = $p', '$w − $h = $d', '$w × $h = ${w * h}']);
    case 4:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 6, 24), b = rnd(r, 6, 24), ha = rnd(r, 3, 15);
        if (a == b || (a * ha) % b != 0) continue;
        final hb = a * ha ~/ b;
        return advNum('이웃한 두 변의 길이가 ${a}cm, ${b}cm인 평행사변형이 있다. ${a}cm인 변을 밑변으로 할 때 높이가 ${ha}cm이면, ${b}cm인 변을 밑변으로 할 때 높이는 몇 cm인지 구하시오.', hb,
            '평행사변형의 넓이는 어느 변을 밑변으로 해도 같아요. $a × $ha = ${a * ha}cm²이니 ${a * ha} ÷ $b = ${hb}cm예요.', ['$a × $ha = $b × $hb']);
      }
      return g5AreaLv3(r, 3);
    case 5:
      final w = rnd(r, 12, 30), h = rnd(r, 10, 25), p = rnd(r, 1, 3);
      return advNum('가로 ${w}m, 세로 ${h}m인 직사각형 모양 꽃밭에 폭이 ${p}m인 길을 가로와 세로로 하나씩 끝에서 끝까지 내어 십자 모양을 만들었다. 길을 뺀 꽃밭의 넓이는 몇 m²인지 구하시오.', (w - p) * (h - p),
          '길을 가장자리로 옮겨 붙이면 남은 꽃밭은 가로 $w − $p = ${w - p}m, 세로 $h − $p = ${h - p}m인 직사각형이에요. ${w - p} × ${h - p} = ${(w - p) * (h - p)}m²예요.',
          ['($w − $p) × ($h − $p) = ${(w - p) * (h - p)}'],
          figure: _strokes(
              const [(0, 0), (1, 0), (1, 1), (0, 1), (0, 0.8), (1, 0.8), (1, 0.66), (0, 0.66), (0, 0), (0.58, 0), (0.58, 1), (0.7, 1), (0.7, 0)],
              sideLabels: ['${w}m', '${h}m', '', '', '', '${p}m', '', '', '', '', '${p}m', '']));
    case 6:
      final w = rnd(r, 4, 20) * 2, h = rnd(r, 4, 20);
      return advNum('가로 ${w}cm, 세로 ${h}cm인 직사각형 ㄱㄴㄷㄹ이 있다. 변 ㄹㄷ 위의 한 점을 ㅁ이라 할 때, 삼각형 ㄱㄴㅁ의 넓이는 몇 cm²인지 구하시오.', w * h ~/ 2,
          '삼각형 ㄱㄴㅁ은 밑변이 ㄱㄴ(${w}cm)이고 높이가 직사각형의 세로(${h}cm)와 같아요. 점 ㅁ이 어디에 있든 $w × $h ÷ 2 = ${w * h ~/ 2}cm²예요.',
          ['$w × $h ÷ 2 = ${w * h ~/ 2}'],
          figure: _strokes(const [(0, 0), (1, 0), (1, 1), (0, 1), (0, 0), (0.62, 1), (1, 0)],
              sideLabels: ['${w}cm', '${h}cm'], vertexLabels: const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', '', 'ㅁ', '']));
    case 7:
      final d = rnd(r, 2, 15) * 2;
      return advNum('대각선의 길이가 ${d}cm인 정사각형의 넓이는 몇 cm²인지 구하시오.', d * d ~/ 2,
          '정사각형은 두 대각선의 길이가 같은 마름모이기도 해요. 넓이는 $d × $d ÷ 2 = ${d * d ~/ 2}cm²예요.', ['$d × $d ÷ 2 = ${d * d ~/ 2}']);
    case 8:
      final a = rnd(r, 1, 6), b = rnd(r, 2, 9);
      return advNum('가로가 ${a}km, 세로가 ${b}00m인 직사각형 모양 땅의 넓이는 몇 m²인지 구하시오.', a * 1000 * b * 100,
          '${a}km = ${a * 1000}m이니 ${a * 1000} × ${b * 100} = ${a * 1000 * b * 100}m²예요.', ['$a × 1000 × $b × 100 = ${a * 1000 * b * 100}']);
    default:
      for (var t = 0; t < 400; t++) {
        final b = rnd(r, 6, 30), h = rnd(r, 4, 20), a = rnd(r, 2, 12), c = a + rnd(r, 2, 12);
        if ((b * h) % (a + c) != 0 || (b * h).isOdd) continue;
        final th = b * h ~/ (a + c);
        return advNum('밑변이 ${b}cm, 높이가 ${h}cm인 삼각형과 넓이가 같은 사다리꼴이 있다. 사다리꼴의 윗변이 ${a}cm, 아랫변이 ${c}cm일 때 높이는 몇 cm인지 구하시오.', th,
            '삼각형의 넓이는 $b × $h ÷ 2 = ${b * h ~/ 2}cm²예요. 사다리꼴은 ($a + $c) × (높이) ÷ 2가 같아야 하니 높이는 $b × $h ÷ ${a + c} = ${th}cm예요.',
            ['$b × $h = ($a + $c) × $th']);
      }
      return g5AreaLv3(r, 3);
  }
}

ElemAdvancedItem g5AreaLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final w1 = rnd(r, 6, 15), h1 = rnd(r, 5, 12), w2 = rnd(r, 6, 15), h2 = rnd(r, 5, 12);
      final a = rnd(r, 2, min(w1, w2) - 2), b = rnd(r, 2, min(h1, h2) - 2);
      final v = w1 * h1 + w2 * h2 - a * b;
      return advNum('가로 ${w1}cm, 세로 ${h1}cm인 직사각형과 가로 ${w2}cm, 세로 ${h2}cm인 직사각형을 겹쳐 놓았더니 겹친 부분이 가로 ${a}cm, 세로 ${b}cm인 직사각형이 되었다. 두 직사각형이 덮고 있는 부분의 넓이는 몇 cm²인지 구하시오.', v,
          '두 넓이를 더하면 겹친 부분이 두 번 들어가요. ${w1 * h1} + ${w2 * h2} − ${a * b} = ${v}cm²예요.',           ['$w1 × $h1 + $w2 × $h2 − $a × $b = $v'],
          figure: _overlapRects('${w1}cm', '${h1}cm', '${w2}cm', '${h2}cm', a: '${a}cm', b: '${b}cm'));
    case 1:
      final s1 = rnd(r, 6, 15), s2 = rnd(r, 5, 12), x = rnd(r, 4, min(s1, s2) * min(s1, s2) ~/ 2);
      final v = s1 * s1 + s2 * s2 - 2 * x;
      return advNum('한 변이 ${s1}cm인 정사각형과 한 변이 ${s2}cm인 정사각형을 일부분이 겹치도록 놓았다. 겹친 부분의 넓이가 ${x}cm²일 때, 겹치지 않은 부분의 넓이의 합은 몇 cm²인지 구하시오.', v,
          '각 정사각형에서 겹친 부분을 빼요. (${s1 * s1} − $x) + (${s2 * s2} − $x) = ${v}cm²예요.',           ['$s1 × $s1 − $x + $s2 × $s2 − $x = $v'],
          figure: _overlapRects('${s1}cm', '${s1}cm', '${s2}cm', '${s2}cm'));
    case 2:
      final w = rnd(r, 8, 25), h = rnd(r, 6, 20);
      return advNum('그림은 가로 ${w}cm, 세로 ${h}cm인 직사각형의 한 귀퉁이를 계단 모양으로 잘라 낸 도형이다. 꺾인 곳은 모두 직각일 때 이 도형의 둘레는 몇 cm인지 구하시오.', 2 * (w + h),
          '계단의 가로 변들을 위로, 세로 변들을 오른쪽으로 옮기면 처음 직사각형의 둘레와 같아져요. ($w + $h) × 2 = ${2 * (w + h)}cm예요.',
          ['($w + $h) × 2 = ${2 * (w + h)}'],
          figure: ElemPolyFigure(
            const [(0, 0), (0.4, 0), (0.4, 0.25), (0.7, 0.25), (0.7, 0.55), (1, 0.55), (1, 1), (0, 1)],
            sideLabels: ['', '', '', '', '', '', '${w}cm', '${h}cm'],
          ));
    case 3:
      final n = rnd(r, 2, 8), s = rnd(r, 2, 10), p = (2 * n + 2) * s;
      return advNum('크기가 같은 정사각형 $n개를 한 줄로 겹치지 않게 이어 붙였더니 전체 둘레가 ${p}cm가 되었다. 이어 붙인 도형의 넓이는 몇 cm²인지 구하시오.', n * s * s,
          '정사각형 $n개를 한 줄로 이으면 둘레는 정사각형 한 변의 ($n × 2 + 2)배예요. 한 변은 $p ÷ ${2 * n + 2} = ${s}cm이니 넓이는 $s × $s × $n = ${n * s * s}cm²예요.',
          ['($n × 2 + 2) × $s = $p', '$s × $s × $n = ${n * s * s}'],
          figure: _strokes([
            (0, 0.5 + 0.5 / n), (0, 0.5 - 0.5 / n), (1, 0.5 - 0.5 / n), (1, 0.5 + 0.5 / n), (0, 0.5 + 0.5 / n),
            for (var k = 1; k < n; k++) ...[(k / n, k.isOdd ? 0.5 + 0.5 / n : 0.5 - 0.5 / n), (k / n, k.isOdd ? 0.5 - 0.5 / n : 0.5 + 0.5 / n)],
          ]));
    case 4:
      final a = rnd(r, 3, 12), c = a + rnd(r, 2, 14) , h0 = rnd(r, 3, 14);
      final h = (c - a).isOdd && h0.isOdd ? h0 + 1 : h0;
      final v = (c - a) * h ~/ 2;
      if (v == a || v == c) return g5AreaLv4(r, i + 10);
      return advNum('윗변이 ${a}cm, 아랫변이 ${c}cm, 높이가 ${h}cm인 사다리꼴에 대각선을 하나 그어 삼각형 두 개로 나누었다. 두 삼각형의 넓이의 차는 몇 cm²인지 구하시오.', v,
          '두 삼각형은 밑변이 각각 윗변 ${a}cm, 아랫변 ${c}cm이고 높이는 모두 ${h}cm예요. $c × $h ÷ 2 − $a × $h ÷ 2 = ($c − $a) × $h ÷ 2 = ${v}cm²예요.',
          ['$c × $h ÷ 2 − $a × $h ÷ 2 = $v'],
          figure: _strokes(const [(0.25, 0), (0.75, 0), (1, 1), (0, 1), (0.25, 0), (1, 1)], sideLabels: ['${a}cm', '', '${c}cm']));
    case 5:
      final s = rnd(r, 3, 12) * 2;
      return advNum('한 변이 ${s}cm인 정사각형의 네 변의 가운데 점을 차례로 이어 정사각형을 그렸다. 새로 그린 정사각형의 네 변의 가운데 점을 다시 이어 정사각형을 그렸을 때, 가장 작은 정사각형의 넓이는 몇 cm²인지 구하시오.', s * s ~/ 4,
          '가운데 점을 이어 만든 정사각형은 처음 정사각형 넓이의 반이에요. 두 번 반이 되니 $s × $s ÷ 2 ÷ 2 = ${s * s ~/ 4}cm²예요.', ['$s × $s ÷ 2 ÷ 2 = ${s * s ~/ 4}'],
          figure: _strokes(const [
            (0, 0), (1, 0), (1, 1), (0, 1), (0, 0), (0.5, 0), (1, 0.5), (0.5, 1), (0, 0.5), (0.5, 0),
            (0.75, 0.25), (0.75, 0.75), (0.25, 0.75), (0.25, 0.25), (0.75, 0.25),
          ], sideLabels: ['${s}cm']));
    case 6:
      for (var t = 0; t < 400; t++) {
        final w = rnd(r, 4, 12) * 2, h = rnd(r, 4, 12) * 2, x = rnd(r, 1, w ~/ 2 - 1) * 2, y = rnd(r, 1, h ~/ 2 - 1) * 2;
        final t1 = x * h ~/ 2, t2 = (w - x) * y ~/ 2, t3 = w * (h - y) ~/ 2;
        final v = w * h - t1 - t2 - t3;
        if (v <= 0 || {w, h, x, y}.contains(v)) continue;
        return advNum('가로 ${w}cm, 세로 ${h}cm인 직사각형 ㄱㄴㄷㄹ이 있다(ㄱ은 왼쪽 위, ㄴ은 오른쪽 위, ㄷ은 오른쪽 아래, ㄹ은 왼쪽 아래 꼭짓점). 변 ㄱㄴ 위에 ㄱㅁ이 ${x}cm인 점 ㅁ을, 변 ㄴㄷ 위에 ㄴㅂ이 ${y}cm인 점 ㅂ을 잡았다. 삼각형 ㄹㅁㅂ의 넓이는 몇 cm²인지 구하시오.', v,
            '직사각형에서 둘레의 직각삼각형 세 개를 빼요. ㄱㄹㅁ은 $x × $h ÷ 2 = $t1, ㅁㄴㅂ은 ${w - x} × $y ÷ 2 = $t2, ㄹㅂㄷ은 $w × ${h - y} ÷ 2 = ${yeyo('$t3')}. ${w * h} − $t1 − $t2 − $t3 = ${v}cm²예요.',
            ['$w × $h − $x × $h ÷ 2 − ($w − $x) × $y ÷ 2 − $w × ($h − $y) ÷ 2 = $v'],
            figure: _strokes([(0, 1), (0, 0), (x / w, 0), (1, 0), (1, y / h), (1, 1), (0, 1), (x / w, 0), (1, y / h), (0, 1)],
                sideLabels: ['${h}cm', '${x}cm', '', '${y}cm', '', '${w}cm'],
                vertexLabels: const ['ㄹ', 'ㄱ', 'ㅁ', 'ㄴ', 'ㅂ', 'ㄷ']));
      }
      return g5AreaLv4(r, 5);
    case 7:
      final b = rnd(r, 6, 20), h = rnd(r, 4, 15) * 2, a = b * h, tt = rnd(r, 3, a ~/ 2 - 3);
      return advNum('넓이가 ${a}cm²인 평행사변형 안에 점 ㅇ을 잡고 네 꼭짓점과 이었더니 삼각형 4개가 생겼다. 그중 한 삼각형의 넓이가 ${tt}cm²일 때, 이 삼각형과 마주 보는 삼각형의 넓이는 몇 cm²인지 구하시오.', a ~/ 2 - tt,
          '마주 보는 두 삼각형은 밑변이 평행사변형의 마주 보는 두 변이고, 높이의 합이 평행사변형의 높이와 같아요. 그래서 두 넓이의 합은 평행사변형 넓이의 반인 ${a ~/ 2}cm²예요. ${a ~/ 2} − $tt = ${a ~/ 2 - tt}cm²예요.',
          ['$a ÷ 2 − $tt = ${a ~/ 2 - tt}'],
          figure: _strokes(const [(0.25, 0), (1, 0), (0.75, 1), (0, 1), (0.25, 0), (0.45, 0.55), (1, 0), (0.45, 0.55), (0.75, 1), (0.45, 0.55), (0, 1)],
              vertexLabels: const ['', '', '', '', '', 'ㅇ']));
    case 8:
      final ar = pick(r, const [24, 30, 36, 40, 48, 60, 64, 72, 84, 90, 96, 100]);
      final pairs = [for (var x = 1; x * x <= ar; x++) if (ar % x == 0) (x, ar ~/ x)];
      final best = pairs.last;
      final p = 2 * (best.$1 + best.$2);
      return advNum('가로와 세로가 모두 자연수(cm)이고 넓이가 ${ar}cm²인 직사각형 중에서 둘레가 가장 짧은 직사각형의 둘레는 몇 cm인지 구하시오.', p,
          '넓이가 $ar인 (가로, 세로)는 ${yeyo([for (final (x, y) in pairs) '($x, $y)'].join(', '))}. 가로와 세로의 차가 가장 작은 (${best.$1}, ${best.$2})의 둘레 ${p}cm가 가장 짧아요.',
          ['${best.$1} × ${best.$2} = $ar', '(${best.$1} + ${best.$2}) × 2 = $p'],
          bound: [for (final (x, y) in pairs) '($x + $y) × 2'], boundMax: false);
    default:
      final p = rnd(r, 8, 30) * 2;
      final half = p ~/ 2;
      final w = half ~/ 2, h = half - w;
      return advNum('가로와 세로가 모두 자연수(cm)이고 둘레가 ${p}cm인 직사각형 중에서 넓이가 가장 넓은 직사각형의 넓이는 몇 cm²인지 구하시오.', w * h,
          '(가로) + (세로) = ${yeyo('$half')}. 합이 같으면 두 수의 차가 작을수록 곱이 커요. 가로 $w, 세로 $h일 때 $w × $h = ${w * h}cm²로 가장 넓어요.',
          ['$w + $h = $half', '$w × $h = ${w * h}'],
          bound: [for (var x = 1; x < half; x++) '$x × ($half − $x)']);
  }
}

final ElemAdvancedLadder g5AreaLadder = ElemAdvancedLadder(
  unitId: 'g5-area',
  treeId: '초5-넓이-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '둘레와 넓이 · 기본 도형 역산 · 단위',
      summary: '둘레로 넓이, 넓이로 둘레를 구하고, 높이 · 밑변 · 대각선을 거꾸로 구하고, 넓이 단위를 바꿔요.',
      typeTitles: const ['둘레 ↔ 넓이', '기본 도형 역산', '넓이 단위 · 길을 뺀 넓이'],
      seconds: 55,
      gen: g5AreaLv2,
      guideSource: g5AreaGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '복합 도형 · 높이 · 밑변 역산',
      summary: 'ㄱ자 모양 복합 도형의 넓이를 구하고, 직각삼각형 · 평행사변형의 다른 높이와 넓이가 같은 도형의 길이를 거꾸로 구해요.',
      typeTitles: const ['복합 도형의 넓이', '높이 · 밑변 역산', '넓이가 같은 도형'],
      seconds: 85,
      gen: g5AreaLv3,
      guideSource: g5AreaGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '겹친 도형 · 등적변형 · 최대 · 최소',
      summary: '겹친 도형과 계단 모양 둘레를 구하고, 사다리꼴 · 평행사변형 안 삼각형의 넓이를 옮겨 생각하고, 둘레 · 넓이의 최대 · 최소를 찾아요.',
      typeTitles: const ['겹친 도형 · 계단 모양 둘레', '도형 안 삼각형(등적변형)', '둘레 · 넓이 최대 · 최소'],
      seconds: 105,
      gen: g5AreaLv4,
      guideSource: g5AreaGuideLv4,
    ),
  ],
);
