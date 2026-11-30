/// 중1 2학기 — 기본 도형, 작도와 합동, 평면도형·입체도형, 통계 (중1 과정 grade 7).
///
/// 개념 화면은 docs/elementary_concepts/m1-geo·m1-construct·m1-plane·m1-stat.md 에서 읽고
/// 연습 단계만 여기서 만든다. 성취기준 코드는 교육부 고시 제2022-33호 [별책 8] 수학과 교육과정에 맞춰 적었다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

/// 정확히 나누어떨어지는 값 (num / den) 을 소수 문자열로. den 은 1000 의 약수 꼴.
String _dec(int num, int den) {
  final whole = num ~/ den;
  final frac = (num % den) * 1000 ~/ den;
  if (frac == 0) return '$whole';
  var s = frac.toString().padLeft(3, '0');
  while (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  return '$whole.$s';
}

ElemProblem _decQ(String prompt, String answer, String explanation) =>
    ElemProblem(prompt: prompt, answer: answer, explanation: explanation);

ElemProblem piQ(String prompt, int coef, String explanation, {ElemFigure? figure}) =>
    ElemProblem(prompt: prompt, answer: '${coef}π', explanation: explanation, figure: figure, signed: coef < 0);

// ───────────────────────── 문항 조각: 기본 도형 ─────────────────────────

ElemProblem _footOf(Random r) {
  return choiceQ(r, '점 A에서 직선 l에 수선을 내렸을 때, 수선의 발은 어느 점일까요?', 'H', ['A', 'B', 'C'],
      '수선의 발은 수선과 직선이 만나는 점 H예요.',
      figure: const ElemLinesFigure('foot', labels: ['A', 'H', 'l']), count: 4);
}

ElemProblem _midpoint(Random r) {
  final k = rnd(r, 3, 60);
  return numQ('선분 AB의 길이가 ${2 * k}cm이고 점 M이 AB의 중점일 때, AM은 몇 cm일까?', k, 'AM = ${2 * k} ÷ 2 = $k(cm)');
}

ElemProblem _supplement(Random r) {
  var a = rnd(r, 10, 170);
  if (a == 90) a = 95;
  return numQ('한 직선 위에서 ∠a = $a°일 때, 이웃한 ∠b는 몇 도일까?', 180 - a, '180° − $a° = ${180 - a}°');
}

ElemProblem _complement(Random r) {
  final a = rnd(r, 5, 85);
  return numQ('∠A = $a°일 때, ∠A와 합하여 직각이 되는 각은 몇 도일까?', 90 - a, '90° − $a° = ${90 - a}°');
}

ElemProblem _segSum(Random r) {
  final x = rnd(r, 3, 30), y = rnd(r, 3, 30);
  return numQ('세 점 A, B, C가 한 직선 위에 있고 B는 A와 C 사이에 있어요. AB = ${x}cm, BC = ${y}cm이면 AC는 몇 cm일까?', x + y,
      '$x + $y = ${x + y}(cm)');
}

ElemProblem _vertEq(Random r) {
  late int x, m, n, p, q, ang;
  do {
    x = rnd(r, 5, 25);
    m = rnd(r, 3, 5);
    n = rnd(r, 1, 2);
    p = rnd(r, 5, 30);
    q = p + (m - n) * x;
    ang = m * x + p;
  } while (ang <= 0 || ang >= 180 || n * x + q <= 0 || n * x + q >= 180);
  final right = n == 1 ? 'x' : '${n}x';
  return numQ('두 직선이 만나서 생긴 맞꼭지각의 크기가 (${m}x + $p)°, ($right + $q)°일 때 x의 값은?', x,
      '맞꼭지각은 같아요: ${m}x + $p = $right + $q, ${m - n}x = ${q - p}, x = $x');
}

ElemProblem _parallelNeighbor(Random r) {
  final a = rnd(r, 20, 160);
  return numQ('l // m이고 ∠a = $a°일 때, ∠a의 동위각과 이웃한 각의 크기는 몇 도일까?', 180 - a, '동위각은 $a°, 이웃한 각은 180° − $a° = ${180 - a}°');
}

ElemProblem _crossSum(Random r) {
  final a = rnd(r, 20, 160);
  return numQ('두 직선이 만나서 네 각이 생겼어요. 한 각이 $a°일 때 나머지 세 각의 합은 몇 도일까?', 360 - a, '네 각의 합은 360°: 360° − $a° = ${360 - a}°');
}

ElemProblem _corrEq(Random r) {
  final a = rnd(r, 5, 20), b = rnd(r, 30, 80);
  final x = b - a;
  return numQ('l // m이고 동위각이 (2x + $a)°, (x + $b)°일 때 x의 값은?', x, '동위각은 같아요: 2x + $a = x + $b, x = ${b - a}');
}

ElemProblem _spaceParallel(Random r) {
  final n = rnd(r, 3, 20);
  return numQ('$n각기둥에서 한 옆모서리와 평행한 다른 모서리는 모두 몇 개일까?', n - 1, '옆모서리는 $n개이고 자기 자신을 빼면 ${n - 1}개');
}

ElemProblem _spaceSkew(Random r) {
  final n = rnd(r, 3, 20);
  return numQ('$n각기둥에서 한 옆모서리와 꼬인 위치에 있는 모서리는 모두 몇 개일까?', 2 * n - 4,
      '전체 ${3 * n}개 − 자신 1 − 평행 ${n - 1} − 만나는 4 = ${2 * n - 4}(개)');
}

ElemProblem _spaceSide(Random r) {
  final n = rnd(r, 3, 20);
  return numQ('$n각기둥에서 밑면과 수직으로 만나는 면은 모두 몇 개일까?', n, '옆면은 모두 밑면에 수직이라서 $n개');
}

ElemProblem _spaceDist(Random r) {
  final a = rnd(r, 2, 15), b = rnd(r, 2, 15), c = rnd(r, 2, 30);
  return numQ('가로 ${a}cm, 세로 ${b}cm, 높이 ${c}cm인 직육면체에서 서로 평행한 두 밑면 사이의 거리는 몇 cm일까?', c, '두 밑면 사이의 거리는 높이 ${c}cm');
}

// ───────────────────────── 문항 조각: 작도와 합동 ─────────────────────────

ElemProblem _bisect(Random r) {
  final a = rnd(r, 10, 85);
  return numQ('∠XOY = ${2 * a}°의 이등분선을 작도했을 때 나뉜 각 하나는 몇 도일까?', a, '${2 * a}° ÷ 2 = $a°');
}

ElemProblem _segAdd(Random r) {
  final a = rnd(r, 2, 30), b = rnd(r, 2, 30);
  return numQ('AB = ${a}cm, CD = ${b}cm일 때 PQ = AB + CD가 되도록 작도했어요. PQ는 몇 cm일까?', a + b, '$a + $b = ${a + b}(cm)');
}

ElemProblem _equilateral(Random r) {
  final s = rnd(r, 2, 40);
  return numQ('한 변이 ${s}cm인 정삼각형을 작도했어요. 세 변의 길이의 합은 몇 cm일까?', 3 * s, '$s × 3 = ${3 * s}(cm)');
}

ElemProblem _perpHalf(Random r) {
  final k = rnd(r, 3, 60);
  return numQ('AB = ${2 * k}cm인 선분의 수직이등분선이 AB와 만나는 점을 M이라 할 때 AM은 몇 cm일까?', k, '중점이라서 ${2 * k} ÷ 2 = $k(cm)');
}

ElemProblem _angleLeft(Random r) {
  final a = rnd(r, 20, 90), b = rnd(r, 20, 80);
  final c = 180 - a - b;
  if (c <= 0) return _angleLeft(r);
  return numQ('삼각형 ABC에서 ∠B = $a°, ∠C = $b°일 때 ∠A는 몇 도일까?', c, '180° − $a° − $b° = $c°');
}

ElemProblem _triMax(Random r) {
  final a = rnd(r, 2, 15), b = a + rnd(r, 1, 15);
  return numQ('두 변의 길이가 ${a}cm, ${b}cm인 삼각형에서 나머지 한 변의 길이를 자연수로 할 때 가장 클 수 있는 값은?', a + b - 1,
      '나머지 한 변 < $a + $b = ${a + b} → 최댓값 ${a + b - 1}');
}

ElemProblem _triMin(Random r) {
  final a = rnd(r, 2, 15), b = a + rnd(r, 1, 15);
  return numQ('두 변의 길이가 ${a}cm, ${b}cm인 삼각형에서 나머지 한 변의 길이를 자연수로 할 때 가장 작을 수 있는 값은?', b - a + 1,
      '나머지 한 변 > $b − $a = ${b - a} → 최솟값 ${b - a + 1}');
}

ElemProblem _triCan(Random r) {
  final a = rnd(r, 2, 12), b = rnd(r, 2, 12);
  final c = rnd(r, 2, 24);
  final s = [a, b, c]..sort();
  final yes = s[0] + s[1] > s[2];
  return choiceQ(r, '세 변의 길이가 ${a}cm, ${b}cm, ${c}cm인 삼각형을 만들 수 있을까요?', yes ? '만들 수 있다' : '만들 수 없다', [yes ? '만들 수 없다' : '만들 수 있다'],
      '가장 긴 변 ${s[2]} ${yes ? '<' : '≥'} 나머지 두 변의 합 ${s[0]} + ${s[1]} = ${s[0] + s[1]}',
      count: 2);
}

ElemProblem _corrSide(Random r) {
  final pairs = [('AB', 'DE'), ('BC', 'EF'), ('CA', 'FD')];
  final (p, q) = _pick(r, pairs);
  final a = rnd(r, 3, 50);
  return numQ('△ABC ≡ △DEF이고 $p = ${a}cm일 때 $q는 몇 cm일까?', a, '$p의 대응변이 $q라서 같아요: ${a}cm');
}

ElemProblem _corrAngle(Random r) {
  final pairs = [('A', 'D'), ('B', 'E'), ('C', 'F')];
  final (p, q) = _pick(r, pairs);
  final a = rnd(r, 20, 120);
  return numQ('△ABC ≡ △DEF이고 ∠$p = $a°일 때 ∠$q는 몇 도일까?', a, '∠$p의 대응각이 ∠$q라서 같아요: $a°');
}

ElemProblem _congCond(Random r) {
  var a = rnd(r, 3, 12), b = rnd(r, 3, 12), c = rnd(r, 3, 12);
  while (a + b <= c || b + c <= a || c + a <= b) {
    a = rnd(r, 3, 12);
    b = rnd(r, 3, 12);
    c = rnd(r, 3, 12);
  }
  final x = rnd(r, 30, 80), y = rnd(r, 30, 80);
  switch (r.nextInt(3)) {
    case 0:
      return choiceQ(r, 'AB = DE = ${a}cm, BC = EF = ${b}cm, CA = FD = ${c}cm이면 두 삼각형이 합동인 조건은?', 'SSS', ['SAS', 'ASA'], '세 변이 각각 같으면 SSS 합동');
    case 1:
      return choiceQ(r, 'AB = DE = ${a}cm, ∠B = ∠E = $x°, BC = EF = ${b}cm이면 두 삼각형이 합동인 조건은?', 'SAS', ['SSS', 'ASA'],
          '두 변과 끼인각이 같으면 SAS 합동');
    default:
      return choiceQ(r, '∠B = ∠E = $x°, BC = EF = ${a}cm, ∠C = ∠F = $y°이면 두 삼각형이 합동인 조건은?', 'ASA', ['SSS', 'SAS'],
          '한 변과 양 끝각이 같으면 ASA 합동');
  }
}

ElemProblem _congNot(Random r) {
  final a = rnd(r, 3, 12), b = rnd(r, 3, 12);
  final x = rnd(r, 30, 80);
  const yes = '합동이다';
  const no = '합동이라고 할 수 없다';
  switch (r.nextInt(4)) {
    case 0:
      return choiceQ(r, 'AB = DE = ${a}cm, BC = EF = ${b}cm, ∠A = ∠D = $x°이면 두 삼각형은 합동일까요?', no, [yes], '∠A는 두 변 사이의 각이 아니라서 SAS가 아니에요', count: 2);
    case 1:
      return choiceQ(r, '∠A = ∠D = $x°, ∠B = ∠E, ∠C = ∠F이면 두 삼각형은 합동일까요?', no, [yes], '각만 같으면 크기가 다른 삼각형도 있어요', count: 2);
    case 2:
      return choiceQ(r, 'AB = DE = ${a}cm, ∠B = ∠E = $x°, BC = EF = ${b}cm이면 두 삼각형은 합동일까요?', yes, [no], '두 변과 끼인각이 같아서 SAS 합동', count: 2);
    default:
      return choiceQ(r, 'AB = DE = ${a}cm, BC = EF = ${b}cm, CA = FD = ${a + b - 1}cm이면 두 삼각형은 합동일까요?', yes, [no], '세 변이 각각 같아서 SSS 합동', count: 2);
  }
}

// ───────────────────────── 문항 조각: 평면도형·입체도형 ─────────────────────────

ElemProblem _polyInner(Random r) {
  final n = rnd(r, 3, 20);
  return numQ('$n각형의 내각의 크기의 합은 몇 도일까?', 180 * (n - 2), '180° × ($n − 2) = ${180 * (n - 2)}°');
}

const _regularN = [3, 4, 5, 6, 8, 9, 10, 12, 15, 18, 20, 24, 30, 36, 40, 45, 60, 72, 90, 120];

ElemProblem _regOuter(Random r) {
  final n = _pick(r, _regularN);
  return numQ('정$n각형의 한 외각의 크기는 몇 도일까?', 360 ~/ n, '360° ÷ $n = ${360 ~/ n}°');
}

ElemProblem _regInner(Random r) {
  final n = _pick(r, _regularN.where((n) => n > 3).toList());
  return numQ('정$n각형의 한 내각의 크기는 몇 도일까?', 180 - 360 ~/ n, '180° − 360° ÷ $n = ${180 - 360 ~/ n}°');
}

ElemProblem _diag(Random r) {
  final n = rnd(r, 4, 30);
  return numQ('$n각형의 대각선은 모두 몇 개일까?', n * (n - 3) ~/ 2, '$n × ${n - 3} ÷ 2 = ${n * (n - 3) ~/ 2}(개)');
}

ElemProblem _polyFromSum(Random r) {
  final n = rnd(r, 3, 40);
  return numQ('내각의 크기의 합이 ${180 * (n - 2)}°인 다각형은 몇 각형일까? (변의 수)', n, '${180 * (n - 2)} ÷ 180 + 2 = $n');
}

ElemProblem _arc(Random r) {
  const angles = [30, 45, 60, 72, 90, 120, 135, 150, 180];
  for (;;) {
    final a = _pick(r, angles), rad = rnd(r, 2, 30);
    if ((rad * a) % 180 == 0) {
      return piQ('반지름이 ${rad}cm이고 중심각이 $a°인 부채꼴의 호의 길이는 몇 π cm일까? (π를 써서)', rad * a ~/ 180,
          '2π × $rad × {$a/360} = ${rad * a ~/ 180}π');
    }
  }
}

ElemProblem _sector(Random r) {
  const angles = [30, 45, 60, 72, 90, 120, 135, 150, 180];
  for (;;) {
    final a = _pick(r, angles), rad = rnd(r, 2, 30);
    if ((rad * rad * a) % 360 == 0) {
      return piQ('반지름이 ${rad}cm이고 중심각이 $a°인 부채꼴의 넓이는 몇 π cm²일까? (π를 써서)', rad * rad * a ~/ 360,
          'π × $rad² × {$a/360} = ${rad * rad * a ~/ 360}π');
    }
  }
}

ElemProblem _arcRatio(Random r) {
  final a1 = rnd(r, 2, 6) * 10, m = rnd(r, 2, 6), l1 = rnd(r, 2, 15);
  return numQ('같은 원에서 중심각이 $a1°인 부채꼴의 호의 길이가 ${l1}cm일 때, 중심각이 ${a1 * m}°인 부채꼴의 호의 길이는 몇 cm일까?', l1 * m,
      '${a1 * m}° ÷ $a1° = $m배 → $l1 × $m = ${l1 * m}(cm)');
}

ElemProblem _sectorRatio(Random r) {
  final a1 = rnd(r, 2, 6) * 10, m = rnd(r, 2, 6), s1 = rnd(r, 2, 15);
  return numQ('같은 원에서 중심각이 $a1°인 부채꼴의 넓이가 ${s1}cm²일 때, 중심각이 ${a1 * m}°인 부채꼴의 넓이는 몇 cm²일까?', s1 * m,
      '${a1 * m}° ÷ $a1° = $m배 → $s1 × $m = ${s1 * m}(cm²)');
}

ElemProblem _whichNet(Random r) {
  final items = [
    ('cube', '정육면체', 4),
    ('cylinder', '원기둥', 4),
    ('cone', '원뿔', 4),
    ('prism', '삼각기둥', 3),
  ];
  final (kind, label, sides) = items[r.nextInt(items.length)];
  final pool = ['정육면체', '원기둥', '원뿔', '삼각기둥', '구']..remove(label);
  return choiceQ(r, '이 전개도는 어떤 입체도형일까요?', label, pool,
      '전개도의 면 모양을 보면 ${label}이에요.',
      figure: ElemNetFigure(kind, sides: sides), count: 4);
}

ElemProblem _prismCount(Random r) {
  final n = rnd(r, 3, 20);
  switch (r.nextInt(3)) {
    case 0:
      return numQ('$n각기둥의 면은 모두 몇 개일까?', n + 2, '$n + 2 = ${n + 2}(개)');
    case 1:
      return numQ('$n각기둥의 모서리는 모두 몇 개일까?', 3 * n, '3 × $n = ${3 * n}(개)');
    default:
      return numQ('$n각기둥의 꼭짓점은 모두 몇 개일까?', 2 * n, '2 × $n = ${2 * n}(개)');
  }
}

ElemProblem _pyramidCount(Random r) {
  final n = rnd(r, 3, 20);
  switch (r.nextInt(3)) {
    case 0:
      return numQ('$n각뿔의 면은 모두 몇 개일까?', n + 1, '$n + 1 = ${n + 1}(개)');
    case 1:
      return numQ('$n각뿔의 모서리는 모두 몇 개일까?', 2 * n, '2 × $n = ${2 * n}(개)');
    default:
      return numQ('$n각뿔의 꼭짓점은 모두 몇 개일까?', n + 1, '$n + 1 = ${n + 1}(개)');
  }
}

ElemProblem _platonic(Random r) {
  const names = ['정사면체', '정육면체', '정팔면체', '정십이면체', '정이십면체'];
  const faces = [4, 6, 8, 12, 20], verts = [4, 8, 6, 20, 12], edges = [6, 12, 12, 30, 30];
  final k = r.nextInt(5);
  switch (r.nextInt(3)) {
    case 0:
      return numQ('${names[k]}의 면은 모두 몇 개일까?', faces[k], '${names[k]}의 면은 ${faces[k]}개');
    case 1:
      return numQ('${names[k]}의 꼭짓점은 모두 몇 개일까?', verts[k], '${names[k]}의 꼭짓점은 ${verts[k]}개');
    default:
      return numQ('${names[k]}의 모서리는 모두 몇 개일까?', edges[k], '${names[k]}의 모서리는 ${edges[k]}개');
  }
}

ElemProblem _euler(Random r) {
  final n = rnd(r, 3, 15);
  if (r.nextBool()) {
    return numQ('꼭짓점이 ${2 * n}개, 모서리가 ${3 * n}개인 다면체의 면은 몇 개일까? (꼭짓점 − 모서리 + 면 = 2)', n + 2,
        '${2 * n} − ${3 * n} + 면 = 2, 면 = ${n + 2}');
  }
  return numQ('꼭짓점이 ${n + 1}개, 모서리가 ${2 * n}개인 다면체의 면은 몇 개일까? (꼭짓점 − 모서리 + 면 = 2)', n + 1,
      '${n + 1} − ${2 * n} + 면 = 2, 면 = ${n + 1}');
}

ElemProblem _rotateArea(Random r) {
  final a = rnd(r, 2, 15), b = rnd(r, 2, 15);
  return piQ('가로 ${a}cm, 세로 ${b}cm인 직사각형을 세로를 축으로 한 바퀴 돌렸어요. 회전축에 수직인 평면으로 자른 단면의 넓이는 몇 π cm²일까? (π를 써서)', a * a,
      '단면은 반지름 ${a}cm인 원: π × $a² = ${a * a}π');
}

ElemProblem _prismVolume(Random r) {
  if (r.nextBool()) {
    final a = rnd(r, 2, 15), b = rnd(r, 2, 15), c = rnd(r, 2, 15);
    return numQ('가로 ${a}cm, 세로 ${b}cm, 높이 ${c}cm인 직육면체의 부피는 몇 cm³일까?', a * b * c, '$a × $b × $c = ${a * b * c}(cm³)');
  }
  final s = rnd(r, 3, 40), h = rnd(r, 2, 20);
  return numQ('밑넓이가 ${s}cm²이고 높이가 ${h}cm인 기둥의 부피는 몇 cm³일까?', s * h, '$s × $h = ${s * h}(cm³)');
}

ElemProblem _cylSurface(Random r) {
  final rad = rnd(r, 2, 12), h = rnd(r, 2, 15);
  return piQ('반지름이 ${rad}cm, 높이가 ${h}cm인 원기둥의 겉넓이는 몇 π cm²일까? (π를 써서)', 2 * rad * rad + 2 * rad * h,
      '2π × $rad² + 2π × $rad × $h = ${2 * rad * rad + 2 * rad * h}π');
}

ElemProblem _coneVolume(Random r) {
  final s = rnd(r, 3, 30);
  final h = s % 3 == 0 ? rnd(r, 2, 20) : rnd(r, 1, 10) * 3;
  return numQ('밑넓이가 ${s}cm²이고 높이가 ${h}cm인 뿔의 부피는 몇 cm³일까?', s * h ~/ 3, '{1/3} × $s × $h = ${s * h ~/ 3}(cm³)');
}

ElemProblem _sphere(Random r) {
  if (r.nextBool()) {
    final rad = _pick(r, [3, 6, 9, 12]);
    return piQ('반지름이 ${rad}cm인 구의 부피는 몇 π cm³일까? (π를 써서)', 4 * rad * rad * rad ~/ 3, '{4/3} × $rad³ = ${4 * rad * rad * rad ~/ 3}π');
  }
  final rad = rnd(r, 2, 20);
  return piQ('반지름이 ${rad}cm인 구의 겉넓이는 몇 π cm²일까? (π를 써서)', 4 * rad * rad, '4 × $rad² = ${4 * rad * rad}π');
}

ElemProblem _triExterior(Random r) {
  var a = rnd(r, 20, 80), b = rnd(r, 20, 80);
  while (a + b >= 160) {
    a = rnd(r, 20, 80);
    b = rnd(r, 20, 80);
  }
  return numQ('삼각형에서 ∠A = $a°, ∠B = $b°일 때, 꼭짓점 C의 외각은 몇 도일까?', a + b,
      '이웃하지 않는 두 내각의 합 $a + $b = ${a + b}');
}
ElemProblem _coneSurface(Random r) {
  final rad = rnd(r, 3, 12), l = rad + rnd(r, 1, 10);
  return piQ('밑면의 반지름이 ${rad}cm, 모선의 길이가 ${l}cm인 원뿔의 겉넓이는 몇 π cm²일까? (π를 써서)', rad * rad + rad * l,
      'π × $rad² + π × $rad × $l = ${rad * rad + rad * l}π');
}

// ───────────────────────── 문항 조각: 통계 ─────────────────────────

ElemProblem _meanOf(Random r) {
  final n = rnd(r, 3, 5), mean = rnd(r, 5, 20);
  var xs = List<int>.filled(n, mean);
  for (var t = 0; t < 40; t++) {
    final head = [for (var i = 0; i < n - 1; i++) rnd(r, 1, 30)];
    final last = n * mean - head.fold<int>(0, (a, b) => a + b);
    if (last >= 1 && last <= 40) {
      xs = [...head, last]..shuffle(r);
      break;
    }
  }
  return numQ('자료 ${xs.join(', ')}의 평균은?', mean, '(${xs.join(' + ')}) ÷ $n = $mean');
}

ElemProblem _medianOdd(Random r) {
  final xs = <int>{};
  while (xs.length < 5) {
    xs.add(rnd(r, 1, 30));
  }
  final v = xs.toList()..shuffle(r);
  final s = [...v]..sort();
  return numQ('자료 ${v.join(', ')}의 중앙값은?', s[2], '작은 것부터 ${s.join(', ')}이므로 한가운데는 ${s[2]}');
}

ElemProblem _medianEven(Random r) {
  final a = rnd(r, 1, 20);
  final b = a + 2 * rnd(r, 1, 6);
  final lo = rnd(r, 1, a);
  final hi = b + rnd(r, 1, 10);
  final v = [lo, a, b, hi]..shuffle(r);
  final mid = (a + b) ~/ 2;
  return numQ('자료 ${v.join(', ')}의 중앙값은?', mid, '가운데 두 값 $a와 $b의 평균은 $mid');
}

ElemProblem _modeOf(Random r) {
  final mode = rnd(r, 1, 20);
  var other = rnd(r, 1, 20);
  while (other == mode) {
    other = rnd(r, 1, 20);
  }
  final rest = <int>{};
  while (rest.length < 3) {
    final x = rnd(r, 1, 20);
    if (x != mode && x != other) rest.add(x);
  }
  final v = [mode, mode, mode, other, other, ...rest]..shuffle(r);
  return numQ('자료 ${v.join(', ')}의 최빈값은?', mode, '$mode이(가) 가장 많이 나와요.');
}

ElemProblem _whichRep(Random r) {
  final mid = rnd(r, 8, 20);
  final xs = [mid - 3, mid - 1, mid, mid + 2, mid + 40];
  return choiceQ(r, '자료 ${xs.join(', ')}에서 극단값의 영향을 덜 받는 대푯값은?', '중앙값', ['평균'],
      '아주 큰 값 ${mid + 40} 때문에 평균이 흔들려요. 중앙값은 $mid이에요.', count: 2);
}


ElemProblem _freqTotal(Random r) {
  final k = rnd(r, 3, 5);
  final xs = [for (var i = 0; i < k; i++) rnd(r, 2, 15)];
  final sum = xs.fold<int>(0, (a, b) => a + b);
  return numQ('도수분포표의 도수가 ${xs.join(', ')}일 때 전체 자료의 수는 몇 개일까?', sum, '${xs.join(' + ')} = $sum');
}

ElemProblem _classSize(Random r) {
  final s = _pick(r, [5, 10, 20]);
  final lo = s * rnd(r, 1, 30);
  return numQ('계급이 $lo 이상 ${lo + s} 미만일 때 계급의 크기는 얼마일까?', s, '${lo + s} − $lo = $s');
}

ElemProblem _whichClass(Random r) {
  final s = _pick(r, [5, 10]);
  final start = s == 5 ? 5 * rnd(r, 24, 37) : 10 * rnd(r, 12, 18);
  final x = r.nextInt(3) == 0 ? start : start + rnd(r, 0, s - 1);
  String lab(int a) => '$a 이상 ${a + s} 미만';
  return choiceQ(r, '키가 ${x}cm인 학생이 속하는 계급은? (계급의 크기 $s cm)', lab(start), [lab(start - s), lab(start + s)],
      '$x cm는 $start 이상 ${start + s} 미만에 들어가요');
}

ElemProblem _freqMissing(Random r) {
  final t = rnd(r, 20, 60), a = rnd(r, 3, 12), b = rnd(r, 3, 12);
  final m = t - a - b;
  if (m <= 0) return _freqMissing(r);
  return numQ('도수의 총합이 $t이고 나머지 두 계급의 도수가 $a, $b일 때 남은 계급의 도수는?', m, '$t − $a − $b = $m');
}

ElemProblem _classValue(Random r) {
  final s = _pick(r, [10, 20]);
  final lo = s * rnd(r, 1, 15);
  return numQ('계급이 $lo 이상 ${lo + s} 미만일 때 계급값은 얼마일까?', lo + s ~/ 2, '($lo + ${lo + s}) ÷ 2 = ${lo + s ~/ 2}');
}

ElemProblem _histArea(Random r) {
  final s = _pick(r, [5, 10, 20]);
  final n = rnd(r, 3, 5);
  final lo = s * rnd(r, 10, 20);
  final xs = [for (var i = 0; i < n; i++) rnd(r, 2, 12)];
  final tot = xs.fold<int>(0, (a, b) => a + b);
  final labels = [for (var i = 0; i < n; i++) '${lo + i * s}~${lo + (i + 1) * s}'];
  return numQ('아래 히스토그램에서 계급의 크기는 $s, 도수의 총합은 ${yeyo('$tot')}. 직사각형의 넓이의 합은?', s * tot, '$s × $tot = ${s * tot}',
      figure: ElemBarGraphFigure(labels, xs, step: 2, histogram: true));
}

ElemProblem _classCount(Random r) {
  final s = _pick(r, [5, 10]);
  final n = rnd(r, 3, 9);
  final lo = s * rnd(r, 8, 20);
  return numQ('$lo 이상 ${lo + n * s} 미만의 자료를 계급의 크기 $s로 나누면 계급은 몇 개일까?', n, '(${lo + n * s} − $lo) ÷ $s = $n(개)');
}

ElemProblem _atLeast(Random r) {
  final xs = [for (var i = 0; i < 4; i++) rnd(r, 2, 15)];
  final k = rnd(r, 1, 3);
  final tail = xs.sublist(4 - k);
  final sum = tail.fold<int>(0, (a, b) => a + b);
  return numQ('네 계급의 도수가 차례로 ${xs.join(', ')}일 때, 가장 큰 쪽의 $k개 계급에 속한 자료는 모두 몇 개일까?', sum, '${tail.join(' + ')} = $sum');
}

const _relDen = [4, 5, 8, 10, 20, 25, 40, 50, 100, 200];

ElemProblem _relFreq(Random r) {
  final t = _pick(r, _relDen);
  final d = rnd(r, 1, t - 1);
  return _decQ('도수가 $d이고 도수의 총합이 $t일 때 상대도수는?', _dec(d, t), '$d ÷ $t = ${_dec(d, t)}');
}

ElemProblem _freqFromRel(Random r) {
  final t = _pick(r, [20, 25, 40, 50, 100, 200]);
  final d = rnd(r, 1, t - 1);
  return numQ('도수의 총합이 $t이고 상대도수가 ${_dec(d, t)}인 계급의 도수는?', d, '$t × ${_dec(d, t)} = $d');
}

ElemProblem _totalFromRel(Random r) {
  final t = _pick(r, [20, 25, 40, 50, 100, 200]);
  final d = rnd(r, 1, t - 1);
  return numQ('도수가 $d이고 상대도수가 ${_dec(d, t)}일 때 도수의 총합은?', t, '$d ÷ ${_dec(d, t)} = $t');
}

ElemProblem _relRest(Random r) {
  final p1 = rnd(r, 1, 8) * 5, p2 = rnd(r, 1, 8) * 5;
  if (p1 + p2 >= 100) return _relRest(r);
  return _decQ('세 계급의 상대도수가 ${_dec(p1, 100)}, ${_dec(p2, 100)}, □일 때 □는? (상대도수의 총합은 1)', _dec(100 - p1 - p2, 100),
      '1 − ${_dec(p1, 100)} − ${_dec(p2, 100)} = ${_dec(100 - p1 - p2, 100)}');
}

ElemProblem _relCompare(Random r) {
  for (;;) {
    final t1 = _pick(r, [20, 25, 40, 50]), t2 = _pick(r, [20, 25, 40, 50, 100]);
    final d1 = rnd(r, 2, t1 - 2), d2 = rnd(r, 2, t2 - 2);
    if (d1 * t2 == d2 * t1) continue;
    final first = d1 * t2 > d2 * t1;
    return choiceQ(r, '1반은 $t1명 중 $d1명, 2반은 $t2명 중 $d2명이 안경을 썼어요. 안경 쓴 비율이 더 높은 반은?', first ? '1반' : '2반', [first ? '2반' : '1반'],
        '1반 ${_dec(d1 * 1000 ~/ t1, 1000)}, 2반 ${_dec(d2 * 1000 ~/ t2, 1000)} (소수 셋째 자리까지)',
        count: 2);
  }
}

// ───────────────────────── 1. 기본 도형 ─────────────────────────

final ElemTree _m1Geo1 = manuscriptTree(
  id: '중1-도형-01',
  title: '점·선·면과 각',
  codes: const ['9수03-01'],
  summary: '직선·반직선·선분의 차이와 중점, 각의 종류, 수선의 발, 평각을 이용한 각의 크기 계산을 해요.',
  legacy: const ['M-GEO-01', 'M-GEO-02', 'M-GEO-03', 'M-GEO-04'],
  stages: [
    stage('중1-도형-01', 'compute', _c, '선분 · 각 계산', 10, 'M1-GEO-01-C', (r, i) {
      switch (i % 5) {
        case 0:
          return _midpoint(r);
        case 1:
          return _supplement(r);
        case 2:
          return _complement(r);
        case 3:
          return _footOf(r);
        default:
          return _segSum(r);
      }
    }),
  ],
);

final ElemTree _m1Geo2 = manuscriptTree(
  id: '중1-도형-02',
  title: '맞꼭지각·동위각·엇각',
  codes: const ['9수03-02'],
  summary: '맞꼭지각, 동위각, 엇각을 찾고 평행선에서 같은 각의 크기를 구해요.',
  legacy: const ['M-GEO-05', 'M-GEO-11', 'M-GEO-07'],
  stages: [
    stage('중1-도형-02', 'compute', _c, '평행선과 각', 12, 'M1-GEO-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _vertEq(r);
        case 1:
          return _parallelNeighbor(r);
        case 2:
          return _crossSum(r);
        default:
          return _corrEq(r);
      }
    }),
  ],
);

final ElemTree _m1Geo3 = manuscriptTree(
  id: '중1-도형-03',
  title: '공간에서의 위치 관계',
  codes: const ['9수03-01'],
  summary: '직육면체·각기둥에서 평행·꼬인 위치와 직선·평면의 위치 관계를 세어 봐요.',
  legacy: const ['M-GEO-08', 'M-GEO-09', 'M-GEO-10'],
  stages: [
    stage('중1-도형-03', 'compute', _c, '위치 관계 세기', 12, 'M1-GEO-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _spaceParallel(r);
        case 1:
          return _spaceSkew(r);
        case 2:
          return _spaceSide(r);
        default:
          return _spaceDist(r);
      }
    }),
  ],
);

final ElemTree _m1GeoApplied = appliedTree(
  id: '중1-도형-응용',
  title: '기본 도형 응용·심화',
  codes: const ['9수03-01', '9수03-02'],
  summary: '직선·평행선에서 각을 식으로 세워 풀고, 보각·맞꼭지각을 거꾸로 찾아요.',
  legacy: const ['M-GEO-06'],
  remember: '직선 위의 두 각의 합은 180°',
  core: '평행선에서 동위각·엇각은 같고, 맞꼭지각은 항상 같다',
  figure: const ElemLinesFigure('transversal', labels: ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']),
  typePrefix: 'M1-GEOX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '식 세워 풀기', '평행선과 식', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 20, 160);
    return numQ('한 직선 위에서 두 각의 합은 180°예요. 한 각이 □°이고 이웃한 각이 $b°일 때 □는?', 180 - b, '180° − $b° = ${180 - b}°');
  },
  reverse: (r, i) => _crossSum(r),
  mix: (r, i) => _vertEq(r),
  twoStep: (r, i) => _corrEq(r),
  speed: (r, i) => i.isEven ? _midpoint(r) : _supplement(r),
  speedSeconds: 7,
);

final ElemUnit unitM1Geo = ElemUnit(
  id: 'm1-geo',
  grade: 7,
  term: 2,
  title: '기본 도형',
  achievementCodes: const ['9수03-01', '9수03-02'],
  trees: [_m1Geo1, _m1Geo2, _m1Geo3],
  applied: _m1GeoApplied,
);

// ───────────────────────── 2. 작도와 합동 ─────────────────────────

final ElemTree _m1Con1 = manuscriptTree(
  id: '중1-작도-01',
  title: '작도와 기본 작도',
  codes: const ['9수03-03'],
  summary: '눈금 없는 자와 컴퍼스로 선분 옮기기, 각의 이등분선, 수직이등분선을 작도해요.',
  legacy: const ['M-GEO-12', 'M-GEO-13'],
  stages: [
    stage('중1-작도-01', 'compute', _c, '작도 결과 계산', 10, 'M1-CON-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _bisect(r);
        case 1:
          return _perpHalf(r);
        case 2:
          return _segAdd(r);
        default:
          return _equilateral(r);
      }
    }),
  ],
);

final ElemTree _m1Con2 = manuscriptTree(
  id: '중1-작도-02',
  title: '삼각형의 작도',
  codes: const ['9수03-03'],
  summary: '삼각형이 만들어지는 조건과 하나로 정해지는 세 경우, 내각의 합 180°를 써요.',
  legacy: const ['M-GEO-14'],
  stages: [
    stage('중1-작도-02', 'compute', _c, '삼각형의 조건', 12, 'M1-CON-02-C', (r, i) {
      switch (i % 5) {
        case 0:
          return _angleLeft(r);
        case 1:
          return _triMax(r);
        case 2:
          return _triCan(r);
        case 3:
          return _angleLeft(r);
        default:
          return _triMin(r);
      }
    }),
  ],
);

final ElemTree _m1Con3 = manuscriptTree(
  id: '중1-작도-03',
  title: '삼각형의 합동',
  codes: const ['9수03-04'],
  summary: '합동인 도형의 대응변·대응각과 SSS·SAS·ASA 합동 조건을 알아요.',
  legacy: const ['M-GEO-58', 'M-GEO-59', 'M-GEO-60'],
  stages: [
    stage('중1-작도-03', 'compute', _c, '대응 · 합동 조건', 12, 'M1-CON-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _corrSide(r);
        case 1:
          return _corrAngle(r);
        case 2:
          return _congCond(r);
        default:
          return _congNot(r);
      }
    }),
  ],
);

final ElemTree _m1ConApplied = appliedTree(
  id: '중1-작도-응용',
  title: '작도와 합동 응용·심화',
  codes: const ['9수03-03', '9수03-04'],
  summary: '삼각형의 내각, 이등변삼각형, 삼각형 부등식, 합동의 대응을 섞어서 풀어요.',
  legacy: const ['M-GEO-60'],
  remember: '삼각형의 세 내각의 합은 180°',
  core: '가장 긴 변은 나머지 두 변의 합보다 짧아야 하고, 합동이면 대응변·대응각이 같다',
  figure: const ElemPolyFigure(
    [(0.5, 0.02), (0.05, 0.98), (0.95, 0.98)],
    vertexLabels: ['A', 'B', 'C'],
  ),
  typePrefix: 'M1-CONX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '삼각형의 부등식', '합동의 대응', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 20, 90), c = rnd(r, 20, 80);
    final b = 180 - a - c;
    if (b <= 0) return numQ('삼각형의 세 각이 □°, 60°, 60°일 때 □는?', 60, '180° − 60° − 60° = 60°');
    return numQ('삼각형의 세 각이 $a°, □°, $c°일 때 □는?', b, '180° − $a° − $c° = $b°');
  },
  reverse: (r, i) => _angleLeft(r),
  mix: (r, i) => i.isEven ? _triMax(r) : _triMin(r),
  twoStep: (r, i) => i.isEven ? _corrSide(r) : _corrAngle(r),
  speed: (r, i) => i.isEven ? _bisect(r) : _equilateral(r),
  speedSeconds: 7,
);

final ElemUnit unitM1Construct = ElemUnit(
  id: 'm1-construct',
  grade: 7,
  term: 2,
  title: '작도와 합동',
  achievementCodes: const ['9수03-03', '9수03-04'],
  trees: [_m1Con1, _m1Con2, _m1Con3],
  applied: _m1ConApplied,
);

// ───────────────────────── 3. 평면도형과 입체도형 ─────────────────────────

final ElemTree _m1Pl1 = manuscriptTree(
  id: '중1-평면-01',
  title: '다각형의 내각과 외각',
  codes: const ['9수03-05'],
  summary: 'n각형 내각의 합 180°×(n−2), 외각의 합 360°, 삼각형의 한 외각은 이웃하지 않는 두 내각의 합, 정다각형의 한 각과 대각선의 개수를 구해요.',
  legacy: const ['M-GEO-41', 'M-GEO-73', 'M-GEO-65'],
  stages: [
    stage('중1-평면-01', 'compute', _c, '다각형의 각 · 대각선', 12, 'M1-PL-01-C', (r, i) {
      switch (i % 6) {
        case 0:
          return _polyInner(r);
        case 1:
          return _regOuter(r);
        case 2:
          return _diag(r);
        case 3:
          return _regInner(r);
        case 4:
          return _triExterior(r);
        default:
          return _polyFromSum(r);
      }
    }),
  ],
);

final ElemTree _m1Pl2 = manuscriptTree(
  id: '중1-평면-02',
  title: '원과 부채꼴',
  codes: const ['9수03-06'],
  summary: '호·현·중심각의 관계, 부채꼴의 호의 길이와 넓이를 구해요. (π를 써서 답해요)',
  legacy: const ['M-GEO-64', 'M-GEO-69', 'M-GEO-66', 'M-GEO-70'],
  stages: [
    stage('중1-평면-02', 'compute', _c, '호의 길이 · 부채꼴 넓이', 14, 'M1-PL-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _arc(r);
        case 1:
          return _sector(r);
        case 2:
          return _arcRatio(r);
        default:
          return _sectorRatio(r);
      }
    }),
  ],
);

final ElemTree _m1Pl3 = manuscriptTree(
  id: '중1-평면-03',
  title: '다면체와 회전체',
  codes: const ['9수03-07'],
  summary: '각기둥·각뿔의 면·모서리·꼭짓점의 수, 정다면체 5가지, 회전체의 단면을 알아요.',
  legacy: const ['M-GEO-68', 'M-GEO-62', 'M-GEO-63', 'M-GEO-57'],
  stages: [
    stage('중1-평면-03', 'compute', _c, '다면체 · 회전체', 12, 'M1-PL-03-C', (r, i) {
      switch (i % 6) {
        case 0:
          return _whichNet(r);
        case 1:
          return _prismCount(r);
        case 2:
          return _pyramidCount(r);
        case 3:
          return _platonic(r);
        case 4:
          return _euler(r);
        default:
          return _rotateArea(r);
      }
    }),
  ],
);

final ElemTree _m1Pl4 = manuscriptTree(
  id: '중1-평면-04',
  title: '기둥·뿔·구의 겉넓이와 부피',
  codes: const ['9수03-08'],
  summary: '기둥·뿔·구의 겉넓이와 부피를 구해요. (π를 써서 답해요)',
  legacy: const ['M-GEO-52', 'M-GEO-53', 'M-GEO-54', 'M-GEO-56', 'M-GEO-71', 'M-GEO-72'],
  stages: [
    stage('중1-평면-04', 'compute', _c, '겉넓이 · 부피', 14, 'M1-PL-04-C', (r, i) {
      switch (i % 5) {
        case 0:
          return _prismVolume(r);
        case 1:
          return _cylSurface(r);
        case 2:
          return _coneVolume(r);
        case 3:
          return _sphere(r);
        default:
          return _coneSurface(r);
      }
    }),
  ],
);

final ElemTree _m1PlApplied = appliedTree(
  id: '중1-평면-응용',
  title: '평면도형·입체도형 응용·심화',
  codes: const ['9수03-05', '9수03-06', '9수03-07', '9수03-08'],
  summary: '정다각형의 변의 수를 거꾸로 구하고, 호·겉넓이·모서리 문제를 섞어서 풀어요.',
  legacy: const ['M-GEO-55'],
  remember: '외각의 합은 360°, 부채꼴은 원의 {a/360}',
  core: '겉넓이 = 밑넓이 × 2 + 옆넓이, 뿔의 부피는 같은 기둥의 {1/3}',
  figure: const ElemSolidFigure('cylinder'),
  typePrefix: 'M1-PLX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '호의 길이', '겉넓이', '시간 단축 도전'],
  blank: (r, i) {
    final n = _pick(r, _regularN.where((n) => n > 3 && n < 120).toList());
    if (i.isOdd) {
      return numQ('한 내각의 크기가 ${180 - 360 ~/ n}°인 정다각형은 정□각형이에요. □는?', n, '한 외각 = 180° − ${180 - 360 ~/ n}° = ${360 ~/ n}°, 360° ÷ ${360 ~/ n}° = $n');
    }
    return numQ('한 외각의 크기가 ${360 ~/ n}°인 정다각형은 정□각형이에요. □는?', n, '360° ÷ ${360 ~/ n}° = $n');
  },
  reverse: (r, i) => _polyFromSum(r),
  mix: (r, i) => _arc(r),
  twoStep: (r, i) => i.isEven ? _cylSurface(r) : _coneSurface(r),
  speed: (r, i) => i.isEven ? _prismCount(r) : _diag(r),
  speedSeconds: 7,
);

final ElemUnit unitM1Plane = ElemUnit(
  id: 'm1-plane',
  grade: 7,
  term: 2,
  title: '평면도형과 입체도형',
  achievementCodes: const ['9수03-05', '9수03-06', '9수03-07', '9수03-08'],
  trees: [_m1Pl1, _m1Pl2, _m1Pl3, _m1Pl4],
  applied: _m1PlApplied,
);

// ───────────────────────── 4. 통계 ─────────────────────────

final ElemTree _m1St1 = manuscriptTree(
  id: '중1-통계-01',
  title: '줄기와 잎 그림과 도수분포표',
  codes: const ['9수04-02'],
  summary: '줄기와 잎 그림을 읽고, 도수분포표에서 계급·계급의 크기·도수를 구해요.',
  legacy: const ['M-ST-01', 'M-ST-11', 'M-ST-02'],
  stages: [
    stage('중1-통계-01', 'compute', _c, '도수분포표 읽기', 10, 'M1-ST-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _freqTotal(r);
        case 1:
          return _classSize(r);
        case 2:
          return _whichClass(r);
        default:
          return _freqMissing(r);
      }
    }),
  ],
);

final ElemTree _m1St2 = manuscriptTree(
  id: '중1-통계-02',
  title: '히스토그램과 도수분포다각형',
  codes: const ['9수04-02'],
  summary: '히스토그램의 넓이의 합, 계급값, 도수분포다각형을 읽어요.',
  legacy: const ['M-ST-03', 'M-ST-12'],
  stages: [
    stage('중1-통계-02', 'compute', _c, '히스토그램 · 계급값', 12, 'M1-ST-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          return _classValue(r);
        case 1:
          return _histArea(r);
        case 2:
          return _classCount(r);
        default:
          return _atLeast(r);
      }
    }),
  ],
);

final ElemTree _m1St3 = manuscriptTree(
  id: '중1-통계-03',
  title: '상대도수',
  codes: const ['9수04-03'],
  summary: '상대도수 = 도수 ÷ 도수의 총합. 총합은 1이고, 크기가 다른 두 집단은 상대도수로 비교해요.',
  legacy: const ['M-ST-04'],
  stages: [
    stage('중1-통계-03', 'compute', _c, '상대도수 구하기', 12, 'M1-ST-03-C', (r, i) {
      switch (i % 5) {
        case 0:
          return _relFreq(r);
        case 1:
          return _freqFromRel(r);
        case 2:
          return _totalFromRel(r);
        case 3:
          return _relRest(r);
        default:
          return _relCompare(r);
      }
    }),
  ],
);

final ElemTree _m1StApplied = appliedTree(
  id: '중1-통계-응용',
  title: '통계 응용·심화',
  codes: const ['9수04-01', '9수04-02', '9수04-03'],
  summary: '도수분포표의 빈칸을 거꾸로 찾고, 상대도수로 도수와 총합을 구해요.',
  legacy: const ['M-ST-02'],
  remember: '도수의 총합은 모든 도수를 더한 값',
  core: '상대도수 = 도수 ÷ 도수의 총합, 상대도수의 총합은 1',
  figure: const ElemBarGraphFigure(['140~150', '150~160', '160~170'], [3, 8, 4], step: 2, histogram: true),
  typePrefix: 'M1-STX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '상대도수', '도수와 총합', '시간 단축 도전'],
  blank: (r, i) {
    final t = rnd(r, 20, 60), a = rnd(r, 3, 12), b = rnd(r, 3, 12);
    final m = t - a - b;
    if (m <= 0) return numQ('도수의 총합이 20이고 도수가 5, 8, □일 때 □는?', 7, '20 − 5 − 8 = 7');
    return numQ('도수의 총합이 $t이고 도수가 $a, $b, □일 때 □는?', m, '$t − $a − $b = $m');
  },
  reverse: (r, i) => _totalFromRel(r),
  mix: (r, i) => _relFreq(r),
  twoStep: (r, i) => _freqFromRel(r),
  speed: (r, i) => i.isEven ? _classSize(r) : _classValue(r),
  speedSeconds: 7,
);

final ElemTree _m1St4 = manuscriptTree(
  id: '중1-통계-04',
  title: '평균·중앙값·최빈값',
  codes: const ['9수04-01'],
  summary: '평균은 합÷자료의 수, 중앙값은 한가운데(짝수면 가운데 둘의 평균), 최빈값은 가장 많이 나온 값이에요.',
  legacy: const ['M-ST-05', 'M-ST-06'],
  stages: [
    stage('중1-통계-04', 'compute', _c, '대푯값 구하기', 12, 'M1-ST-04-C', (r, i) {
      switch (i % 5) {
        case 0:
          return _meanOf(r);
        case 1:
          return _medianOdd(r);
        case 2:
          return _medianEven(r);
        case 3:
          return _modeOf(r);
        default:
          return _whichRep(r);
      }
    }),
  ],
);
final ElemUnit unitM1Stat = ElemUnit(
  id: 'm1-stat',
  grade: 7,
  term: 2,
  title: '통계',
  achievementCodes: const ['9수04-01', '9수04-02', '9수04-03'],
  trees: [_m1St4, _m1St1, _m1St2, _m1St3],
  applied: _m1StApplied,
);