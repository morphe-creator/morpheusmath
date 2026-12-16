/// 초6 「원기둥, 원뿔, 구」(대단원 `g6-round`, 저장 기준 `초6-원기둥-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 원주율은 기본 단원과 같이 3.14로 쓰고, 원주율이 필요한 문제는 첫 문장에 「원주율은 3.14이다.」를 밝힌다.
/// 원기둥 전개도의 옆면은 직사각형(가로 = 밑면의 둘레, 세로 = 높이), 원뿔의 옆면은 펼치면 부채꼴(호의 길이 = 밑면의 둘레)이다.
/// 6학년 범위에 맞춰 부피는 다루지 않고 길이 · 넓이(옆넓이 · 겉넓이 · 단면)만 묻는다. 답은 자연수 또는 끝자리 0이 없는 유한소수다.
/// - Lv 2 응용: 전개도 옆면의 가로 · 반지름 역산, 원뿔의 모선과 높이, 앞에서 본 모양, 돌려 만든 원기둥, 구의 단면
/// - Lv 3 심화: 원기둥의 옆넓이 · 겉넓이, 자른 단면의 모양과 넓이, 롤러로 칠한 넓이, 캔에 붙인 상표
/// - Lv 4 최상위: 축을 바꾸어 돌린 두 원기둥, 원뿔 전개도의 중심각, 구의 반지름 변화, 자른 원기둥의 늘어난 겉넓이, 원뿔 굴리기
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_round_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _pi = '원주율은 3.14이다. ';

int _p(int v) => v * 314;
String _d(int v100) => dq(v100, 2);

ElemAdvancedItem _ans(String prompt, int v100, String Function(String) expl, List<String> Function(String) facts,
    {ElemFigure? figure, int places = 2}) {
  var a = v100, b = places;
  while (b > 0 && a % 10 == 0) {
    a ~/= 10;
    b--;
  }
  final s = dq(a, b);
  return b == 0 ? advNum(prompt, a, expl(s), facts(s), figure: figure) : advDec(prompt, a, b, expl(s), facts(s), figure: figure);
}

const _cyl = ElemSolidFigure('cylinder');
const _cone = ElemSolidFigure('cone');
const _sphere = ElemSolidFigure('sphere');
const _cylNet = ElemNetFigure('cylinder');
const _coneNet = ElemNetFigure('cone');

/// 직각삼각형(밑변 a, 높이 b, 빗변 c)의 세 변: 피타고라스 수.
(int, int, int) _tri(Random r) {
  final (a, b, c) = pick<(int, int, int)>(r, const [(3, 4, 5), (6, 8, 10), (5, 12, 13), (9, 12, 15), (8, 15, 17), (12, 16, 20), (7, 24, 25), (15, 20, 25)]);
  return r.nextBool() ? (a, b, c) : (b, a, c);
}

ElemPolyFigure _rect(String w, String h) => ElemPolyFigure(kRectPts, sideLabels: [w, h, '', '']);

ElemAdvancedItem g6RoundLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final rr = rnd(r, 2, 25), h = rnd(r, 3, 30);
      return _ans('$_pi밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥의 전개도를 그렸다. 전개도에서 옆면의 가로는 몇 cm인지 구하시오.', _p(2 * rr),
          (s) => '옆면의 가로는 밑면의 둘레와 같아요. ${2 * rr} × 3.14 = ${s}cm예요.', (s) => ['$rr × 2 × 3.14 = $s'],
          figure: _cylNet);
    case 1:
      final rr = rnd(r, 2, 20), h = rnd(r, 3, 25);
      return advNum('$_pi원기둥의 전개도에서 옆면의 넓이가 ${_d(_p(2 * rr * h))}cm²이고 높이가 ${h}cm이다. 이 원기둥의 밑면의 반지름은 몇 cm인지 구하시오.', rr,
          '옆면의 가로는 ${_d(_p(2 * rr * h))} ÷ $h = ${_d(_p(2 * rr))}cm이고, 이것이 밑면의 둘레예요. ${_d(_p(2 * rr))} ÷ 3.14 ÷ 2 = ${rr}cm예요.',
          ['${_d(_p(2 * rr * h))} ÷ $h ÷ 3.14 ÷ 2 = $rr'],
          figure: _cylNet);
    case 2:
      final (a, b, c) = _tri(r);
      final k = rnd(r, 1, 3);
      return advNum('밑변이 ${a * k}cm, 높이가 ${b * k}cm, 빗변이 ${c * k}cm인 직각삼각형을 높이를 축으로 한 바퀴 돌려 원뿔을 만들었다. 이 원뿔을 앞에서 본 모양의 둘레는 몇 cm인지 구하시오.', 2 * c * k + 2 * a * k,
          '앞에서 보면 모선 두 개와 밑면의 지름으로 된 이등변삼각형이에요. 모선은 ${c * k}cm, 지름은 ${a * k} × 2 = ${2 * a * k}cm이니 둘레는 ${c * k} × 2 + ${2 * a * k} = ${2 * c * k + 2 * a * k}cm예요.',
          ['${c * k} × 2 + ${a * k} × 2 = ${2 * c * k + 2 * a * k}'],
          figure: ElemPolyFigure(kRightTriPts, sideLabels: ['${b * k}cm', '${a * k}cm', '${c * k}cm'], rightAngles: const [1]));
    case 3:
      final (a, b, _) = _tri(r);
      final k = rnd(r, 1, 3);
      return advNum('밑면의 반지름이 ${a * k}cm, 높이가 ${b * k}cm인 원뿔을 앞에서 본 모양의 넓이는 몇 cm²인지 구하시오.', a * b * k * k,
          '앞에서 본 모양은 밑변이 지름 ${2 * a * k}cm, 높이가 ${b * k}cm인 삼각형이에요. ${2 * a * k} × ${b * k} ÷ 2 = ${a * b * k * k}cm²예요.',
          ['${2 * a * k} × ${b * k} ÷ 2 = ${a * b * k * k}'],
          figure: _cone);
    case 4:
      final rr = rnd(r, 2, 20), h = rnd(r, 3, 30);
      return advNum('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥을 앞에서 본 모양의 둘레는 몇 cm인지 구하시오.', (2 * rr + h) * 2,
          '앞에서 본 모양은 가로가 지름 ${2 * rr}cm, 세로가 높이 ${h}cm인 직사각형이에요. (${2 * rr} + $h) × 2 = ${(2 * rr + h) * 2}cm예요.',
          ['($rr × 2 + $h) × 2 = ${(2 * rr + h) * 2}'],
          figure: _cyl);
    case 5:
      final rr = rnd(r, 2, 20);
      return _ans('$_pi반지름이 ${rr}cm인 구를 구의 중심을 지나는 평면으로 잘랐다. 잘린 면의 넓이는 몇 cm²인지 구하시오.', _p(rr * rr),
          (s) => '구의 중심을 지나게 자르면 잘린 면은 반지름이 구의 반지름과 같은 원이에요. $rr × $rr × 3.14 = ${s}cm²예요.', (s) => ['$rr × $rr × 3.14 = $s'],
          figure: _sphere);
    case 6:
      final a = rnd(r, 2, 15), b = rnd(r, 3, 20);
      return _ans('$_pi가로가 ${a}cm, 세로가 ${b}cm인 직사각형 모양의 종이를 세로를 축으로 한 바퀴 돌려 원기둥을 만들었다. 이 원기둥의 밑면의 둘레는 몇 cm인지 구하시오.', _p(2 * a),
          (s) => '가로가 밑면의 반지름이 되니 지름은 ${2 * a}cm예요. ${2 * a} × 3.14 = ${s}cm예요.', (s) => ['$a × 2 × 3.14 = $s'],
          figure: _rect('${a}cm', '${b}cm'));
    case 7:
      final rr = rnd(r, 2, 15), x = rnd(r, 1, 6);
      final w = _p(2 * rr);
      if (w <= x * 100) return g6RoundLv2(r, i + 10);
      return _ans('$_pi밑면의 반지름이 ${rr}cm인 원기둥의 전개도에서 옆면의 가로가 세로보다 ${x}cm 더 길다. 이 원기둥의 높이는 몇 cm인지 구하시오.', w - x * 100,
          (s) => '옆면의 가로는 밑면의 둘레 ${2 * rr} × 3.14 = ${_d(w)}cm예요. 세로(높이)는 ${_d(w)} − $x = ${s}cm예요.', (s) => ['$rr × 2 × 3.14 − $x = $s'],
          figure: _cylNet);
    case 8:
      final (a, b, c) = _tri(r);
      final k = rnd(r, 1, 3);
      return advNum('밑면의 지름이 ${2 * a * k}cm, 모선의 길이가 ${c * k}cm, 높이가 ${b * k}cm인 원뿔이 있다. 모선의 길이와 밑면의 반지름의 합은 몇 cm인지 구하시오.', c * k + a * k,
          '밑면의 반지름은 ${2 * a * k} ÷ 2 = ${a * k}cm예요. ${c * k} + ${a * k} = ${c * k + a * k}cm예요.', ['${c * k} + ${2 * a * k} ÷ 2 = ${c * k + a * k}'],
          figure: _cone);
    default:
      final rr = rnd(r, 2, 15);
      return _ans('$_pi반지름이 ${rr}cm인 구가 꼭 맞게 들어가는 원기둥 모양의 통이 있다. 이 통의 옆면의 넓이는 몇 cm²인지 구하시오.', _p(4 * rr * rr),
          (s) => '통의 밑면의 지름과 높이는 모두 구의 지름 ${2 * rr}cm예요. 옆면은 가로 ${2 * rr} × 3.14 = ${_d(_p(2 * rr))}cm, 세로 ${2 * rr}cm이니 ${_d(_p(2 * rr))} × ${2 * rr} = ${s}cm²예요.',
          (s) => ['${2 * rr} × 3.14 × ${2 * rr} = $s'],
          figure: _sphere);
  }
}

ElemAdvancedItem g6RoundLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final rr = rnd(r, 2, 15), h = rnd(r, 3, 25);
      return _ans('$_pi밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥의 옆넓이는 몇 cm²인지 구하시오.', _p(2 * rr * h),
          (s) => '옆면을 펼치면 가로 ${2 * rr} × 3.14 = ${_d(_p(2 * rr))}cm, 세로 ${h}cm인 직사각형이에요. ${_d(_p(2 * rr))} × $h = ${s}cm²예요.',
          (s) => ['$rr × 2 × 3.14 × $h = $s'],
          figure: _cyl);
    case 1:
      final rr = rnd(r, 2, 12), h = rnd(r, 3, 20);
      return _ans('$_pi밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥의 겉넓이는 몇 cm²인지 구하시오.', _p(2 * rr * rr + 2 * rr * h),
          (s) => '두 밑면 $rr × $rr × 3.14 × 2 = ${_d(_p(2 * rr * rr))}cm²와 옆면 ${2 * rr} × 3.14 × $h = ${_d(_p(2 * rr * h))}cm²를 더하면 ${s}cm²예요.',
          (s) => ['$rr × $rr × 3.14 × 2 + $rr × 2 × 3.14 × $h = $s'],
          figure: _cylNet);
    case 2:
      final rr = rnd(r, 2, 12), h = rnd(r, 3, 20);
      return _ans('$_pi원기둥을 앞에서 본 모양이 가로 ${2 * rr}cm, 세로 ${h}cm인 직사각형이다. 이 원기둥의 겉넓이는 몇 cm²인지 구하시오.', _p(2 * rr * rr + 2 * rr * h),
          (s) => '밑면의 지름이 ${2 * rr}cm이니 반지름은 ${rr}cm, 높이는 ${h}cm예요. 두 밑면 ${_d(_p(2 * rr * rr))}cm²와 옆면 ${_d(_p(2 * rr * h))}cm²를 더하면 ${s}cm²예요.',
          (s) => ['${2 * rr} ÷ 2 × (${2 * rr} ÷ 2) × 3.14 × 2 + ${2 * rr} × 3.14 × $h = $s'],
          figure: _rect('${2 * rr}cm', '${h}cm'));
    case 3:
      final rr = rnd(r, 2, 15), h = rnd(r, 3, 25);
      return advNum('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥을 두 밑면의 중심을 지나는 평면으로 밑면에 수직으로 잘랐다. 잘린 면의 넓이는 몇 cm²인지 구하시오.', 2 * rr * h,
          '잘린 면은 가로가 지름 ${2 * rr}cm, 세로가 높이 ${h}cm인 직사각형이에요. ${2 * rr} × $h = ${2 * rr * h}cm²예요.', ['$rr × 2 × $h = ${2 * rr * h}'],
          figure: _cyl);
    case 4:
      final (a, b, _) = _tri(r);
      final k = rnd(r, 1, 3);
      return advNum('밑면의 반지름이 ${a * k}cm, 높이가 ${b * k}cm인 원뿔을 꼭짓점과 밑면의 중심을 지나는 평면으로 잘랐다. 잘린 면의 넓이는 몇 cm²인지 구하시오.', a * b * k * k,
          '잘린 면은 밑변이 지름 ${2 * a * k}cm, 높이가 ${b * k}cm인 이등변삼각형이에요. ${2 * a * k} × ${b * k} ÷ 2 = ${a * b * k * k}cm²예요.',
          ['${a * k} × 2 × ${b * k} ÷ 2 = ${a * b * k * k}'],
          figure: _cone);
    case 5:
      final kind = rnd(r, 0, 4);
      final rr = rnd(r, 2, 15), h = rnd(r, 3, 20);
      final (solid, how, ans) = switch (kind) {
        0 => ('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥', '밑면에 평행한 평면으로', '원'),
        1 => ('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥', '두 밑면의 중심을 지나며 밑면에 수직인 평면으로', '직사각형'),
        2 => ('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원뿔', '밑면에 평행한 평면으로', '원'),
        3 => ('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원뿔', '꼭짓점과 밑면의 중심을 지나는 평면으로', '이등변삼각형'),
        _ => ('반지름이 ${rr}cm인 구', '어느 방향의 평면으로', '원'),
      };
      return advChoice(r, '${eulReul(solid)} $how 잘랐을 때 잘린 면의 모양으로 알맞은 것을 고르시오.', ans, const ['원', '직사각형', '이등변삼각형', '사다리꼴'],
          '${eulReul(solid)} $how 자르면 잘린 면은 ${yeyo(ans)}.', ['$rr > 0']);
    case 6:
      final rr = rnd(r, 2, 12), h = rnd(r, 3, 20);
      return _ans('$_pi밑면의 반지름이 ${rr}cm인 원기둥의 옆넓이가 ${_d(_p(2 * rr * h))}cm²이다. 이 원기둥의 겉넓이는 몇 cm²인지 구하시오.', _p(2 * rr * rr + 2 * rr * h),
          (s) => '두 밑면의 넓이 $rr × $rr × 3.14 × 2 = ${_d(_p(2 * rr * rr))}cm²를 옆넓이에 더하면 ${s}cm²예요.',
          (s) => ['${_d(_p(2 * rr * h))} + $rr × $rr × 3.14 × 2 = $s'],
          figure: _cyl);
    case 7:
      final rr = rnd(r, 2, 8), h = rnd(r, 10, 30), n = rnd(r, 2, 10);
      return _ans('$_pi밑면의 반지름이 ${rr}cm, 길이(높이)가 ${h}cm인 원기둥 모양의 롤러에 페인트를 묻혀 벽에 $n바퀴 굴렸다. 페인트가 칠해진 부분의 넓이는 몇 cm²인지 구하시오.', _p(2 * rr * h * n),
          (s) => '한 바퀴에 옆넓이 ${2 * rr} × 3.14 × $h = ${_d(_p(2 * rr * h))}cm²만큼 칠해져요. $n바퀴면 ${s}cm²예요.',
          (s) => ['$rr × 2 × 3.14 × $h × $n = $s'],
          figure: _cyl);
    case 8:
      final rr = rnd(r, 2, 6), h = rnd(r, 5, 15), x = rnd(r, 1, 3);
      return _ans('$_pi밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥 모양 캔의 옆면을 상표 종이로 빈틈없이 한 바퀴 두르고 ${x}cm만큼 겹쳐 붙였다. 사용한 상표 종이의 넓이는 몇 cm²인지 구하시오.', (_p(2 * rr) + x * 100) * h,
          (s) => '종이의 가로는 밑면의 둘레 ${_d(_p(2 * rr))}cm에 겹친 ${x}cm를 더한 ${_d(_p(2 * rr) + x * 100)}cm, 세로는 ${h}cm예요. ${_d(_p(2 * rr) + x * 100)} × $h = ${s}cm²예요.',
          (s) => ['($rr × 2 × 3.14 + $x) × $h = $s'],
          figure: _cyl);
    default:
      final a = rnd(r, 2, 10), b = rnd(r, 3, 15);
      return _ans('$_pi가로가 ${a}cm, 세로가 ${b}cm인 직사각형을 세로를 축으로 한 바퀴 돌려 만든 원기둥의 겉넓이는 몇 cm²인지 구하시오.', _p(2 * a * a + 2 * a * b),
          (s) => '밑면의 반지름은 ${a}cm, 높이는 ${b}cm예요. $a × $a × 3.14 × 2 + ${2 * a} × 3.14 × $b = ${s}cm²예요.',
          (s) => ['$a × $a × 3.14 × 2 + $a × 2 × 3.14 × $b = $s'],
          figure: _rect('${a}cm', '${b}cm'));
  }
}

ElemAdvancedItem g6RoundLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final a = rnd(r, 3, 12), b = rnd(r, 2, a - 1);
      return _ans('$_pi가로가 ${a}cm, 세로가 ${b}cm인 직사각형을 세로를 축으로 돌려 만든 원기둥 가와, 가로를 축으로 돌려 만든 원기둥 나가 있다. 두 원기둥의 겉넓이의 차는 몇 cm²인지 구하시오.', _p(2 * (a * a - b * b)),
          (s) => '두 원기둥의 옆넓이는 ${2 * a} × 3.14 × $b = ${2 * b} × 3.14 × ${euro(a)} 같아요. 차는 밑면에서만 생기니 ($a × $a − $b × $b) × 3.14 × 2 = ${s}cm²예요.',
          (s) => ['($a × $a × 3.14 × 2 + $a × 2 × 3.14 × $b) − ($b × $b × 3.14 × 2 + $b × 2 × 3.14 × $a) = $s'],
          figure: _rect('${a}cm', '${b}cm'));
    case 1:
      while (true) {
        final rr = rnd(r, 2, 12), l = rnd(r, rr + 1, 30);
        if (360 * rr % l != 0) continue;
        final deg = 360 * rr ~/ l;
        return advNum('밑면의 반지름이 ${rr}cm, 모선의 길이가 ${l}cm인 원뿔의 전개도에서 옆면인 부채꼴의 중심각은 몇 도인지 구하시오.', deg,
            '부채꼴의 호의 길이는 밑면의 둘레 ${2 * rr} × 원주율과 같고, 반지름이 ${l}cm인 원의 둘레는 ${2 * l} × 원주율이에요. 중심각은 360° × $rr ÷ $l = $deg°예요.',
            ['360 × $rr ÷ $l = $deg'],
            figure: _coneNet);
      }
    case 2:
      while (true) {
        final l = rnd(r, 6, 30), deg = pick<int>(r, const [60, 72, 90, 120, 144, 150, 180, 216, 240, 270]);
        if (l * deg % 360 != 0) continue;
        final rr = l * deg ~/ 360;
        if (rr < 1 || rr >= l) continue;
        return advNum('원뿔의 전개도에서 옆면은 반지름이 ${l}cm, 중심각이 $deg°인 부채꼴이다. 이 원뿔의 밑면의 반지름은 몇 cm인지 구하시오.', rr,
            '부채꼴의 호의 길이 = 밑면의 둘레이니 (반지름 $l인 원의 둘레) × $deg ÷ 360 = (밑면의 둘레)예요. 밑면의 반지름은 $l × $deg ÷ 360 = ${rr}cm예요.',
            ['$l × $deg ÷ 360 = $rr'],
            figure: _coneNet);
      }
    case 3:
      final a = rnd(r, 2, 15), b = rnd(r, a + 1, 25);
      return _ans('$_pi반지름이 ${a}cm인 구에 바람을 넣었더니 반지름이 ${b}cm인 구가 되었다. 구의 중심을 지나는 평면으로 자른 단면의 둘레는 몇 cm 늘어났는지 구하시오.', _p(2 * (b - a)),
          (s) => '단면은 구와 반지름이 같은 원이에요. ${2 * b} × 3.14 − ${2 * a} × 3.14 = ${2 * (b - a)} × 3.14 = ${s}cm 늘어났어요.',
          (s) => ['$b × 2 × 3.14 − $a × 2 × 3.14 = $s'],
          figure: _sphere);
    case 4:
      final w = rnd(r, 2, 10), h = rnd(r, 3, 12), t = rnd(r, 2, 10);
      return advNum('그림과 같이 직사각형 위에 직각삼각형을 붙인 도형을 왼쪽 변을 축으로 한 바퀴 돌려 원기둥 위에 원뿔이 놓인 입체를 만들었다. 직사각형은 가로 ${w}cm, 세로 ${h}cm이고 원뿔의 높이는 ${t}cm이다. 이 입체를 앞에서 본 모양의 넓이는 몇 cm²인지 구하시오.', 2 * w * h + w * t,
          '앞에서 보면 처음 도형과 그것을 축에 대해 뒤집은 도형이 붙은 모양이에요. 직사각형 ${2 * w} × $h = ${2 * w * h}cm²와 삼각형 ${2 * w} × $t ÷ 2 = ${w * t}cm²를 더하면 ${2 * w * h + w * t}cm²예요.',
          ['($w × $h + $w × $t ÷ 2) × 2 = ${2 * w * h + w * t}'],
          figure: ElemPolyFigure(const [(0.2, 1), (0.8, 1), (0.8, 0.45), (0.2, 0)],
              sideLabels: ['${w}cm', '${h}cm', '', ''], rightAngles: const [0, 1]));
    case 5:
      final rr = rnd(r, 2, 15), h = rnd(r, 3, 25);
      return advNum('밑면의 반지름이 ${rr}cm, 높이가 ${h}cm인 원기둥을 두 밑면의 중심을 지나는 평면으로 밑면에 수직으로 잘라 두 조각으로 나누었다. 두 조각의 겉넓이의 합은 처음 원기둥의 겉넓이보다 몇 cm² 늘어났는지 구하시오.', 4 * rr * h,
          '잘린 면(가로 ${2 * rr}cm, 세로 ${h}cm인 직사각형)이 2개 새로 생겨요. ${2 * rr} × $h × 2 = ${4 * rr * h}cm²예요.', ['$rr × 2 × $h × 2 = ${4 * rr * h}'],
          figure: _cyl);
    case 6:
      final rr = rnd(r, 2, 10), n = rnd(r, 2, 6);
      return _ans('$_pi밑면의 반지름이 ${rr}cm인 원기둥을 밑면에 평행한 평면으로 잘라 $n조각으로 나누었다. 조각들의 겉넓이의 합은 처음 원기둥의 겉넓이보다 몇 cm² 늘어났는지 구하시오.', _p(2 * (n - 1) * rr * rr),
          (s) => '한 번 자를 때마다 밑면과 같은 원이 2개씩 생기고, $n조각이면 ${n - 1}번 잘라요. $rr × $rr × 3.14 × 2 × ${n - 1} = ${s}cm²예요.',
          (s) => ['$rr × $rr × 3.14 × 2 × ${n - 1} = $s'],
          figure: _cyl);
    case 7:
      final rr = rnd(r, 2, 12);
      return _ans('$_pi반지름이 ${rr}cm인 구가 꼭 맞게 들어가는 원기둥이 있다. 이 원기둥의 겉넓이는 몇 cm²인지 구하시오.', _p(6 * rr * rr),
          (s) => '원기둥의 밑면 반지름은 ${rr}cm, 높이는 ${2 * rr}cm예요. 두 밑면 $rr × $rr × 3.14 × 2와 옆면 ${2 * rr} × 3.14 × ${eulReul(2 * rr)} 더하면 ${s}cm²예요.',
          (s) => ['$rr × $rr × 3.14 × 2 + $rr × 2 × 3.14 × ($rr × 2) = $s'],
          figure: _sphere);
    case 8:
      final rr = rnd(r, 2, 8), n = rnd(r, 2, 6);
      return advNum('밑면의 반지름이 ${rr}cm인 원뿔을 바닥에 눕혀 꼭짓점을 중심으로 굴렸더니 정확히 $n바퀴 돌고 처음 자리로 돌아왔다. 이 원뿔의 모선의 길이는 몇 cm인지 구하시오.', rr * n,
          '밑면의 둘레가 지나간 길은 반지름이 모선의 길이인 원이에요. (모선) × 2 × 원주율 = $rr × 2 × 원주율 × $n이니 모선은 $rr × $n = ${rr * n}cm예요.',
          ['$rr × $n = ${rr * n}'],
          figure: _cone);
    default:
      final rr = rnd(r, 2, 10);
      return _ans('$_pi밑면의 반지름이 ${rr}cm인 원기둥의 전개도에서 옆면이 정사각형이다. 이 원기둥을 앞에서 본 모양의 둘레는 몇 cm인지 구하시오.', (2 * rr * 100 + _p(2 * rr)) * 2,
          (s) => '옆면이 정사각형이니 높이는 밑면의 둘레 ${2 * rr} × 3.14 = ${_d(_p(2 * rr))}cm예요. 앞에서 본 모양은 가로 ${2 * rr}cm, 세로 ${_d(_p(2 * rr))}cm인 직사각형이니 둘레는 ${s}cm예요.',
          (s) => ['($rr × 2 + $rr × 2 × 3.14) × 2 = $s'],
          figure: _cylNet);
  }
}

final ElemAdvancedLadder g6RoundLadder = ElemAdvancedLadder(
  unitId: 'g6-round',
  treeId: '초6-원기둥-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '전개도 · 모선 기초',
      summary: '원기둥 전개도에서 옆면의 가로가 밑면의 둘레인 것을 쓰고, 원뿔의 모선 · 높이 · 지름과 앞에서 본 모양, 돌려 만든 입체를 구해요.',
      typeTitles: const ['원기둥 전개도', '원뿔의 모선과 높이', '돌려 만든 입체 · 구'],
      seconds: 50,
      gen: g6RoundLv2,
      guideSource: g6RoundGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '옆넓이 · 겉넓이 · 단면',
      summary: '원기둥의 옆넓이와 겉넓이를 전개도로 구하고, 자르는 방향에 따른 단면의 모양과 넓이를 따져요.',
      typeTitles: const ['옆넓이 · 겉넓이', '자른 단면', '롤러 · 상표'],
      seconds: 80,
      gen: g6RoundLv3,
      guideSource: g6RoundGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '회전축 · 원뿔 전개도 · 반지름 변화',
      summary: '축을 바꾸어 돌린 두 원기둥을 비교하고, 원뿔 전개도의 중심각과 반지름, 구의 반지름 변화, 자른 원기둥의 늘어난 겉넓이를 해결해요.',
      typeTitles: const ['축 바꾸어 돌리기', '원뿔 전개도', '자르기 · 굴리기'],
      seconds: 100,
      gen: g6RoundLv4,
      guideSource: g6RoundGuideLv4,
    ),
  ],
);
