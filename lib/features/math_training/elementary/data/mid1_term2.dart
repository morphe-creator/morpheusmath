/// 중1 2학기 — 기본 도형, 작도와 합동, 평면도형·입체도형, 통계 (중1 과정 grade 7).
///
/// 개념 화면은 docs/elementary_concepts/m1-geo·m1-construct·m1-plane·m1-stat.md 에서 읽고
/// 연습 단계만 여기서 만든다. 성취기준 코드는 교육부 고시 제2022-33호 [별책 8] 수학과 교육과정에 맞춰 적었다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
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
  return midChoiceQ(r, '점 A에서 직선 l에 수선을 내렸을 때, 수선의 발은 어느 점일까요?', 'H', ['A', 'B', 'C', 'P'],
      '수선의 발은 수선과 직선이 만나는 점 H예요.',
      figure: const ElemLinesFigure('foot', labels: ['A', 'H', 'l']));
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
  return midChoiceQ(r, '이 전개도는 어떤 입체도형일까요?', label, pool,
      '전개도의 면 모양을 보면 ${label}이에요.',
      figure: ElemNetFigure(kind, sides: sides));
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
  return choiceQ(
    r,
    '자료 ${xs.join(', ')}에서 극단값의 영향을 덜 받는 대푯값은?',
    '중앙값',
    ['평균', '최빈값'],
    '아주 큰 값 ${mid + 40} 때문에 평균이 흔들려요. 자료를 순서대로 놓았을 때 가운데 값인 중앙값은 $mid이에요.',
    count: 3,
  );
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
  return midChoiceQ(r, '키가 ${x}cm인 학생이 속하는 계급은? (계급의 크기 $s cm)', lab(start), [lab(start - s), lab(start + s)],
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
  final hi = lo + s;
  final mid = lo + s ~/ 2;
  return numQ(
    '계급이 $lo 이상 $hi 미만일 때 계급값은 얼마일까?',
    mid,
    '① 계급값은 그 계급을 대표하는 한가운데 값이에요. '
    '공식은 (계급의 양 끝 값의 합) ÷ 2이고, 이 계급의 양 끝은 ${waGwa(lo)} $hi이에요.\n'
    '② ($lo + $hi) ÷ 2 = ${lo + hi} ÷ 2 = $mid.\n'
    '③ 확인: 계급의 크기가 $s이므로 시작값에 절반인 ${s ~/ 2}를 더해도 $lo + ${s ~/ 2} = ${yeyo('$mid')}. '
    '도수분포다각형을 그릴 때 점을 찍는 가로 위치가 바로 이 계급값이에요.',
  );
}

ElemProblem _histArea(Random r) {
  final s = _pick(r, [5, 10, 20]);
  final n = rnd(r, 3, 5);
  final lo = s * rnd(r, 10, 20);
  final xs = [for (var i = 0; i < n; i++) rnd(r, 2, 12)];
  final tot = xs.fold<int>(0, (a, b) => a + b);
  final area = s * tot;
  final labels = [for (var i = 0; i < n; i++) '${lo + i * s}~${lo + (i + 1) * s}'];
  final parts = [for (final x in xs) '$s × $x'];
  final partSums = [for (final x in xs) s * x];
  return numQ(
    '아래 히스토그램에서 계급의 크기는 $s, 도수의 총합은 ${yeyo('$tot')}. 직사각형의 넓이의 합은?',
    area,
    '① 그래프에서 읽기: 히스토그램의 직사각형 가로 너비는 계급의 크기로 모두 ${yeyo('$s')}. '
    '막대 높이가 각 계급의 도수이고, 도수는 차례로 ${xs.join(', ')}예요. '
    '도수의 총합은 ${xs.join(' + ')} = ${yeyo('$tot')}.\n'
    '② 직사각형 하나의 넓이는 (계급의 크기) × (도수)이므로, '
    '넓이의 합은 계급의 크기 × 도수의 총합 = $s × $tot = ${yeyo('$area')}.\n'
    '③ 확인: 각 직사각형의 넓이를 더해도 ${parts.join(' + ')} = ${partSums.join(' + ')} = ${euro(area)} 같아요. '
    '도수분포다각형과 가로축으로 둘러싸인 넓이도 이 값과 같아요.',
    figure: ElemBarGraphFigure(labels, xs, step: 2, histogram: true),
  );
}

ElemProblem _classCount(Random r) {
  final s = _pick(r, [5, 10]);
  final n = rnd(r, 3, 9);
  final lo = s * rnd(r, 8, 20);
  final hi = lo + n * s;
  final span = n * s;
  return numQ(
    '$lo 이상 $hi 미만의 자료를 계급의 크기 $s로 나누면 계급은 몇 개일까?',
    n,
    '① 자료가 놓인 구간은 $lo 이상 $hi 미만이고, 한 계급의 크기(가로 너비)는 ${yeyo('$s')}. '
    '구간의 길이는 $hi − $lo = ${yeyo('$span')}.\n'
    '② 계급의 개수 = (구간의 길이) ÷ (계급의 크기) = $span ÷ $s = ${yeyo('$n개')}.\n'
    '③ 확인: $lo 이상 ${lo + s} 미만, ${lo + s} 이상 ${lo + 2 * s} 미만, …, ${hi - s} 이상 $hi 미만으로 나누면 모두 ${yeyo('$n개')}.',
  );
}

ElemProblem _atLeast(Random r) {
  final xs = [for (var i = 0; i < 4; i++) rnd(r, 2, 15)];
  final k = rnd(r, 1, 3);
  final head = xs.sublist(0, 4 - k);
  final tail = xs.sublist(4 - k);
  final sum = tail.fold<int>(0, (a, b) => a + b);
  final total = xs.fold<int>(0, (a, b) => a + b);
  final headSum = head.fold<int>(0, (a, b) => a + b);
  return numQ(
    '네 계급의 도수가 차례로 ${xs.join(', ')}일 때, 가장 큰 쪽의 $k개 계급에 속한 자료는 모두 몇 개일까?',
    sum,
    '① 계급이 작은 값부터 큰 값 순으로 놓여 있고, 각 계급의 도수(히스토그램이라면 막대 높이)는 차례로 ${xs.join(', ')}예요. '
    '‘가장 큰 쪽의 $k개 계급’은 도수가 큰 계급이 아니라, 값이 큰 쪽에 있는 마지막 $k개 계급이에요. '
    '그 도수는 ${tail.join(', ')}예요.\n'
    '② 그 계급에 속한 자료의 수는 도수를 모두 더하면 ${tail.join(' + ')} = ${yeyo('$sum')}.\n'
    '③ 확인: 네 도수 ${xs.join(' + ')} = $total에서 작은 쪽 ${4 - k}개 계급의 도수 ${head.join(' + ')} = ${eulReul(headSum)} 빼도 '
    '$total − $headSum = ${yeyo('$sum')}.',
  );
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
    final groups = <(int, int)>[
      for (var i = 0; i < 3; i++)
        (() {
          final total = _pick(r, [20, 25, 40, 50, 100]);
          return (total, rnd(r, 2, total - 2));
        })(),
    ];
    final ratios = [for (final (total, count) in groups) count / total];
    if (ratios.toSet().length != 3) continue;
    final highFirst = r.nextBool();
    final order = [0, 1, 2]
      ..sort((a, b) => highFirst ? ratios[b].compareTo(ratios[a]) : ratios[a].compareTo(ratios[b]));
    String orderText(List<int> xs) => xs.map((i) => '${i + 1}반').join(' → ');
    final answer = orderText(order);
    final permutations = <List<int>>[
      [0, 1, 2],
      [0, 2, 1],
      [1, 0, 2],
      [1, 2, 0],
      [2, 0, 1],
      [2, 1, 0],
    ];
    final wrongs = permutations.map(orderText).where((e) => e != answer).toList()..shuffle(r);
    final choices = [answer, ...wrongs.take(4)]..shuffle(r);
    return ElemProblem(
      prompt: '${[for (var i = 0; i < groups.length; i++) '${i + 1}반은 ${groups[i].$1}명 중 ${groups[i].$2}명'].join(', ')}이 안경을 썼어요. 안경 쓴 비율이 ${highFirst ? '높은' : '낮은'} 반부터 차례대로 나열한 것은?',
      answer: answer,
      choices: choices,
      explanation: '${[for (var i = 0; i < groups.length; i++) '${i + 1}반 ${_dec(groups[i].$2 * 1000 ~/ groups[i].$1, 1000)}'].join(', ')}이므로 ${highFirst ? '높은' : '낮은'} 순서는 $answer입니다.',
    );
  }
}

// ───────────────────────── 그림 문항: 기본 도형 · 작도와 합동 · 입체 (2026-11-30) ─────────────────────────
//
// 그림은 실제 좌표로 그린다(mid2_geo_kit). 문장에는 구할 값이 나오지 않고, 학생이 그림에서 수를 읽어
// 대응 · 관계를 찾게 한다. 이름표가 없는 보조점은 소문자 한 글자, 직선 이름 l · m 은 짧은 보조 변의 글자로 단다.

/// 일직선 위의 점 이름표가 길이 글자와 겹치지 않도록, 글자가 위로 가게 아래쪽에 둔 보조점.
GeoPt _below(num cx, num w) => (cx.toDouble(), -0.45 * w);

ElemProblem _midpointFig(Random r) {
  final k = rnd(r, 3, 60);
  final u = 6.0;
  final pts = <String, GeoPt>{'A': (0, 0), 'M': (u, 0), 'B': (2 * u, 0), 'z': _below(u, 2 * u)};
  return numQ('그림에서 점 M이 선분 AB의 중점일 때, AM은 몇 cm일까?', k, '중점은 선분을 똑같이 둘로 나눠요: AM = ${2 * k} ÷ 2 = $k(cm)',
      figure: geoFig(pts, seg: const ['AB'], dot: const ['A', 'M', 'B'], tick: const [('AM', 1), ('MB', 1)], side: [('AB', '${2 * k} cm')]));
}

ElemProblem _segSum(Random r) {
  late int x, y;
  do {
    x = rnd(r, 3, 30);
    y = rnd(r, 3, 30);
  } while (max(x, y) > 3 * min(x, y));
  final pts = <String, GeoPt>{'A': (0, 0), 'B': (x.toDouble(), 0), 'C': ((x + y).toDouble(), 0), 'z': _below((x + y) / 2, x + y)};
  return numQ('그림에서 세 점 A, B, C가 한 직선 위에 있을 때, AC는 몇 cm일까?', x + y, 'AC = AB + BC = $x + $y = ${x + y}(cm)',
      figure: geoFig(pts, seg: const ['AC'], dot: const ['A', 'B', 'C'], side: [('AB', '$x cm'), ('BC', '$y cm')]));
}

ElemProblem _supplementFig(Random r) {
  var a = rnd(r, 25, 155);
  if (a == 90) a = 95;
  final right = r.nextBool(); // 아는 각이 오른쪽인지
  final t = right ? a : 180 - a;
  final pts = <String, GeoPt>{'p': (-6, 0), 'O': (0, 0), 'q': (6, 0), 'r': gPolar(5, t)};
  return numQ('그림과 같이 직선 위의 한 점 O에서 반직선을 그었어요. ∠x의 크기는 몇 도일까?', 180 - a,
      '한 직선이 이루는 각은 180°예요: x = 180° − $a° = ${180 - a}°',
      figure: geoFig(pts, seg: const ['pq', 'Or'], ang: right ? [('qOr', '$a°'), ('rOp', 'x')] : [('qOr', 'x'), ('rOp', '$a°')]));
}

ElemProblem _complement(Random r) {
  final a = rnd(r, 30, 60);
  final low = r.nextBool(); // 아는 각이 아래쪽(밑변 쪽)인지
  final t = low ? a : 90 - a;
  final pts = <String, GeoPt>{'O': (0, 0), 'p': (6, 0), 'q': (0, 6), 'r': gPolar(5.5, t)};
  return numQ('그림에서 ∠x의 크기는 몇 도일까?', 90 - a, '직각은 90°예요: x = 90° − $a° = ${90 - a}°',
      figure: geoFig(pts, seg: const ['Op', 'Oq', 'Or'], right: const ['pOq'], ang: low ? [('pOr', '$a°'), ('rOq', 'x')] : [('pOr', 'x'), ('rOq', '$a°')]));
}

/// 두 직선이 O에서 만나는 그림. [ang] 은 ∠pOs, 맞꼭지각은 ∠qOt. [side] 가 참이면 그 각이 왼쪽 · 오른쪽에 온다.
Map<String, GeoPt> _crossPts(int ang, {required bool side}) {
  final t0 = (side ? 180 : 90) - ang / 2;
  return {'O': (0, 0), 'p': gPolar(5, t0), 's': gPolar(5, t0 + ang), 'q': gPolar(5, t0 + 180), 't': gPolar(5, t0 + ang + 180)};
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
  } while (ang < 35 || ang > 145);
  final right = n == 1 ? 'x' : '${n}x';
  final pts = _crossPts(ang, side: r.nextBool());
  return numQ('그림에서 ∠a = (${m}x + $p)°, ∠b = ($right + $q)°일 때 x의 값은?', x,
      '∠a와 ∠b는 맞꼭지각이라서 같아요: ${m}x + $p = $right + $q, ${m - n}x = ${q - p}, x = $x',
      figure: geoFig(pts, seg: const ['pq', 'st'], dot: const ['O'], ang: const [('pOs', 'a'), ('qOt', 'b')]));
}

ElemProblem _crossSum(Random r) {
  final a = rnd(r, 30, 150);
  final pts = _crossPts(a, side: r.nextBool());
  return numQ('그림과 같이 두 직선이 한 점에서 만나요. 표시하지 않은 나머지 세 각의 크기의 합은 몇 도일까?', 360 - a,
      '한 점에 모인 네 각의 합은 360°예요: 360° − $a° = ${360 - a}°',
      figure: geoFig(pts, seg: const ['pq', 'st'], dot: const ['O'], ang: [('pOs', '$a°')]));
}

/// 평행한 두 직선 l(위) · m(아래)과 기울기 [theta]° 인 직선. 위 교점 p, 아래 교점 q.
/// 교점의 네 각 자리: 0 오른쪽 위, 1 왼쪽 위, 2 왼쪽 아래, 3 오른쪽 아래. 자리 0 · 2 는 theta, 1 · 3 은 180 − theta.
Map<String, GeoPt> _parallelPts(int theta) {
  const h = 3.0;
  final run = 2 * h / tan(theta * geoDeg); // 위 교점이 아래 교점보다 오른쪽으로 간 거리
  final px = run / 2, qx = -run / 2;
  final dir = gPolar(1, theta);
  return {
    'a': (-6.5, h), 'b': (6.5, h), 'c': (-6.5, -h), 'd': (6.5, -h),
    'p': (px, h), 'q': (qx, -h),
    'e': gAdd((px, h), gMul(dir, 2.4)), 'f': gAdd((qx, -h), gMul(dir, -2.4)),
    // 직선 이름 글자를 다는 짧은 보조 변(그리지 않음)
    'g': (5.4, h), 'i': (6.5, h), 'j': (5.4, -h), 'k': (6.5, -h),
  };
}

/// 교점 [v](p 또는 q)의 자리 [pos] 각을 이루는 두 점.
(String, String) _seat(String v, int pos) {
  final up = v == 'p' ? 'e' : 'p';
  final down = v == 'p' ? 'q' : 'f';
  final rt = v == 'p' ? 'b' : 'd';
  final lf = v == 'p' ? 'a' : 'c';
  return switch (pos) { 0 => (rt, up), 1 => (up, lf), 2 => (lf, down), _ => (down, rt) };
}

(String, String) _seatAng(String v, int pos, String label) {
  final (s, t) = _seat(v, pos);
  return ('$s$v$t', label);
}

ElemGeoFigure _parallelFig(int theta, List<(String, String)> ang) => geoFig(_parallelPts(theta),
    seg: const ['ab', 'cd', 'ef'], side: const [('gi', 'l'), ('jk', 'm')], ang: ang);

/// 위 교점 자리 [i], 아래 교점 자리 [j] 가 어떤 관계인지(같은 크기일 때).
String _sameName(int i, int j) => i == j ? '동위각' : ((i == 2 && j == 0) || (i == 3 && j == 1)) ? '엇각' : '';

ElemProblem _parallelNeighbor(Random r) {
  final theta = rnd(r, 35, 145);
  if (theta == 90) return _parallelNeighbor(r);
  final i = r.nextInt(4), j = r.nextInt(4);
  int at(int pos) => pos.isEven ? theta : 180 - theta;
  final a = at(i), x = at(j);
  final known = r.nextBool(); // 아는 각이 위 교점에 있는지
  final ang = known ? [_seatAng('p', i, '$a°'), _seatAng('q', j, 'x')] : [_seatAng('q', i, '$a°'), _seatAng('p', j, 'x')];
  final name = known ? _sameName(i, j) : _sameName(j, i);
  final why = a == x
      ? (name.isEmpty ? '평행선의 동위각 · 엇각과 맞꼭지각은 크기가 같아요: x = $a°' : 'x는 $a°인 각과 $name이라서 같아요: x = $a°')
      : '∠x와 한 직선 위에서 이웃한 각은 $a°인 각과 크기가 같아요. 그래서 x = 180° − $a° = $x°';
  return numQ('그림에서 l // m일 때, ∠x의 크기는 몇 도일까?', x, why, figure: _parallelFig(theta, ang));
}

ElemProblem _corrEq(Random r) {
  final a = rnd(r, 5, 20), b = rnd(r, 30, 80);
  final x = b - a, angle = x + b;
  // 같은 크기인 두 자리: 동위각(같은 자리) 또는 엇각(위 2 · 아래 0, 위 3 · 아래 1)
  final pairs = [(0, 0), (1, 1), (2, 2), (3, 3), (2, 0), (3, 1)];
  final (i, j) = pairs[r.nextInt(pairs.length)];
  final theta = i.isEven ? angle : 180 - angle;
  return numQ('그림에서 l // m이고 ∠a = (2x + $a)°, ∠b = (x + $b)°일 때 x의 값은?', x,
      '∠a와 ∠b는 ${_sameName(i, j)}이라서 같아요: 2x + $a = x + $b, x = $x',
      figure: _parallelFig(theta, [_seatAng('p', i, 'a'), _seatAng('q', j, 'b')]));
}

/// 밑변 BC 위에 ∠B = [b]°, ∠C = [c]° 인 삼각형.
Map<String, GeoPt> _triByAngles(int b, int c) => {'B': (0, 0), 'C': (10, 0), 'A': gApex(b, c)};

ElemProblem _angleLeft(Random r) {
  late int b, c;
  do {
    b = rnd(r, 30, 95);
    c = rnd(r, 30, 85);
  } while (180 - b - c < 30);
  final a = 180 - b - c;
  return numQ('그림의 △ABC에서 ∠x의 크기는 몇 도일까?', a, '삼각형의 세 내각의 합은 180°예요: x = 180° − $b° − $c° = $a°',
      figure: geoFig(_triByAngles(b, c), poly: 'ABC', ang: [('ABC', '$b°'), ('ACB', '$c°'), ('BAC', 'x')]));
}

ElemProblem _triExterior(Random r) {
  late int a, b;
  do {
    a = rnd(r, 30, 85);
    b = rnd(r, 30, 85);
  } while (a + b > 150);
  final pts = _triByAngles(b, 180 - a - b)..['d'] = (14.5, 0);
  return numQ('그림에서 ∠x의 크기는 몇 도일까?', a + b, '삼각형의 한 외각은 이웃하지 않는 두 내각의 합이에요: x = $a° + $b° = ${a + b}°',
      figure: geoFig(pts, poly: 'ABC', seg: const ['Cd'], ang: [('BAC', '$a°'), ('ABC', '$b°'), ('ACd', 'x')]));
}

/// 앞으로 기울지 않게 그린 직육면체 겨냥도 비율(가로 > 높이, 세로는 짧게 그림)에 맞는 세 길이.
(int, int, int) _boxDims(Random r) {
  for (;;) {
    final w = rnd(r, 6, 15), h = rnd(r, 3, 12), d = rnd(r, 3, 12);
    if (h >= w || h * 10 < w * 4 || d > w || {w, h, d}.length < 3) continue;
    return (w, d, h);
  }
}

ElemProblem _spaceDist(Random r) {
  final (w, d, h) = _boxDims(r);
  final faces = [('윗면과 아랫면', h, '높이'), ('앞면과 뒷면', d, '세로'), ('왼쪽 옆면과 오른쪽 옆면', w, '가로')];
  final (name, v, edge) = faces[r.nextInt(3)];
  return numQ('그림의 직육면체에서 서로 평행한 $name 사이의 거리는 몇 cm일까?', v, '두 면에 수직인 모서리의 길이가 거리예요: $edge ${v}cm',
      figure: ElemCuboidFigure(w: '$w cm', d: '$d cm', h: '$h cm'));
}

ElemProblem _prismVolume(Random r) {
  if (r.nextBool()) {
    final (a, b, c) = _boxDims(r);
    return numQ('그림의 직육면체의 부피는 몇 cm³일까?', a * b * c, '가로 × 세로 × 높이 = $a × $b × $c = ${a * b * c}(cm³)',
        figure: ElemCuboidFigure(w: '$a cm', d: '$b cm', h: '$c cm'));
  }
  final s = rnd(r, 3, 40), h = rnd(r, 2, 20);
  return numQ('밑넓이가 ${s}cm²이고 높이가 ${h}cm인 기둥의 부피는 몇 cm³일까?', s * h, '$s × $h = ${s * h}(cm³)');
}

ElemProblem _rotateArea(Random r) {
  late int a, b;
  do {
    a = rnd(r, 2, 15);
    b = rnd(r, 2, 15);
  } while (a == b || max(a, b) > 3 * min(a, b));
  final pts = <String, GeoPt>{'p': (0, 0), 'q': (a.toDouble(), 0), 's': (a.toDouble(), b.toDouble()), 't': (0, b.toDouble())};
  final leftAxis = r.nextBool(); // 왼쪽 세로를 축으로(아니면 아래 가로를 축으로)
  final rad = leftAxis ? a : b;
  if (leftAxis) {
    pts['u'] = (0, -1.5);
    pts['v'] = (0, b + 1.5);
  } else {
    pts['u'] = (-1.5, 0);
    pts['v'] = (a + 1.5, 0);
  }
  return piQ('그림의 직사각형을 점선을 축으로 하여 한 바퀴 돌렸어요. 회전축에 수직인 평면으로 자른 단면의 넓이는 몇 π cm²일까? (π를 써서)', rad * rad,
      '축과 마주 보는 변까지의 거리 ${rad}cm가 반지름이라서 단면은 반지름 ${rad}cm인 원: π × $rad² = ${rad * rad}π',
      figure: geoFig(pts, poly: 'pqst', dash: const ['uv'], side: [(leftAxis ? 'pq' : 'ts', '$a cm'), ('qs', '$b cm')]));
}

// ── 합동인 두 삼각형 ──

/// 세 변 a(BC) · b(CA) · c(AB)의 맞은편 각 A · B · C(도).
List<double> _anglesOf(num a, num b, num c) {
  double at(num x, num y, num z) => acos((y * y + z * z - x * x) / (2 * y * z)) / geoDeg;
  return [at(a, b, c), at(b, c, a), at(c, a, b)];
}

/// 세 변이 모두 2 cm 이상 다르고, 가장 작은 각이 32° 이상 · 가장 큰 각이 110° 이하인 삼각형 (BC, CA, AB).
(int, int, int) _scalene(Random r) {
  for (;;) {
    final a = rnd(r, 5, 15), b = rnd(r, 5, 15), c = rnd(r, 5, 15);
    if ((a - b).abs() < 2 || (b - c).abs() < 2 || (c - a).abs() < 2) continue;
    if (a + b <= c || b + c <= a || c + a <= b) continue;
    final angs = _anglesOf(a, b, c);
    if (angs.reduce(min) < 32 || angs.reduce(max) > 110) continue;
    return (a, b, c);
  }
}

/// 세 각이 모두 35°~100° 이고 서로 8° 이상 다른 삼각형의 ∠B, ∠C (∠A = 180 − B − C).
(int, int) _anglesTri(Random r) {
  for (;;) {
    final b = rnd(r, 35, 100), c = rnd(r, 35, 100);
    final a = 180 - b - c;
    if (a < 35 || a > 100) continue;
    if ((a - b).abs() < 8 || (b - c).abs() < 8 || (c - a).abs() < 8) continue;
    return (b, c);
  }
}

/// 돌리기(도) · 뒤집기. 그대로 옮긴 것(0°, 안 뒤집음)은 빼서 꼭짓점 이름 순서를 따져 보게 한다.
const _moves = [(0, true), (180, false), (180, true), (90, false), (270, false), (90, true), (270, true), (150, false), (210, true), (40, true), (320, false)];

/// △ABC 오른쪽에 합동인 삼각형을 돌리거나 뒤집어 놓는다. [img] 는 A, B, C 의 대응점 이름.
Map<String, GeoPt> _pairPts(Random r, Map<String, GeoPt> abc, List<String> img) {
  final (turn, flip) = _moves[r.nextInt(_moves.length)];
  const names = ['A', 'B', 'C'];
  final g = gMul(gAdd(gAdd(abc['A']!, abc['B']!), abc['C']!), 1 / 3);
  final cs = cos(turn * geoDeg), sn = sin(turn * geoDeg);
  final moved = [
    for (final n in names)
      () {
        var p = gSub(abc[n]!, g);
        if (flip) p = (-p.$1, p.$2);
        return (p.$1 * cs - p.$2 * sn, p.$1 * sn + p.$2 * cs);
      }(),
  ];
  final xs1 = [for (final n in names) abc[n]!.$1];
  final width = xs1.reduce(max) - xs1.reduce(min);
  final dx = xs1.reduce(max) + width * 0.55 + 2.5 - moved.map((p) => p.$1).reduce(min);
  return {
    for (final n in names) n: abc[n]!,
    for (var i = 0; i < 3; i++) img[i]: (moved[i].$1 + dx, moved[i].$2 + g.$2),
  };
}

/// 합동인 두 삼각형 문항의 공통 재료.
class _Cong {
  _Cong(Random r, {required bool bySides}) {
    img = ['D', 'E', 'F']..shuffle(r);
    corr = {'A': img[0], 'B': img[1], 'C': img[2]};
    if (bySides) {
      final (x, y, z) = _scalene(r);
      bc = x;
      ca = y;
      ab = z;
      final angs = _anglesOf(x, y, z);
      angA = angs[0].round();
      angB = angs[1].round();
      angC = angs[2].round();
      pts = _pairPts(r, {'B': (0, 0), 'C': (x.toDouble(), 0), 'A': gApexBySides(x, y, z)}, img);
    } else {
      final (b, c) = _anglesTri(r);
      angB = b;
      angC = c;
      angA = 180 - b - c;
      pts = _pairPts(r, _triByAngles(b, c), img);
    }
  }

  late final List<String> img;
  late final Map<String, String> corr;
  late final Map<String, GeoPt> pts;
  int bc = 0, ca = 0, ab = 0;
  late final int angA, angB, angC;

  String get right => img.join();
  String get statement => '△ABC ≡ △$right';

  /// 변 이름(두 글자)의 대응변.
  String side(String s) => '${corr[s[0]]}${corr[s[1]]}';

  /// 꼭짓점 이름 → 그 꼭짓점의 각 표시(점1, 꼭짓점, 점2). 오른쪽 삼각형 이름도 받는다.
  String angAt(String v) {
    const left = ['A', 'B', 'C'];
    final group = left.contains(v) ? left : img;
    final others = group.where((n) => n != v).toList();
    return '${others[0]}$v${others[1]}';
  }

  String vertex(String v) => corr[v]!;

  List<(String, int)> get sides => [('AB', ab), ('BC', bc), ('CA', ca)];
  List<(String, int)> get angles => [('A', angA), ('B', angB), ('C', angC)];

  String get pairText => 'A와 ${img[0]}, B와 ${img[1]}, C와 ${img[2]}가 대응해요.';

  List<String> get segs => [side('AB'), side('BC'), side('CA')];

  ElemGeoFigure fig({List<(String, String)> side = const [], List<(String, String)> ang = const [], List<(String, int)> tick = const []}) =>
      geoFig(pts, poly: 'ABC', seg: segs, side: side, ang: ang, tick: tick);
}

ElemProblem _corrSide(Random r) {
  final t = _Cong(r, bySides: true);
  final k = r.nextInt(3);
  final (ps, pv) = t.sides[k];
  final other = t.sides[(k + 1 + r.nextInt(2)) % 3];
  if (r.nextBool()) {
    // 왼쪽 삼각형의 세 변이 모두 보이고, 오른쪽 삼각형의 한 변을 묻는다.
    final q = t.side(ps);
    return numQ('${t.statement}일 때, 그림에서 $q의 길이는 몇 cm일까?', pv,
        '꼭짓점 순서대로 ${t.pairText} 그래서 $q의 대응변은 $ps이고, $q = $ps = ${pv}cm',
        figure: t.fig(side: [for (final (s, v) in t.sides) (s, '$v cm'), (q, '?')]));
  }
  // 오른쪽 삼각형에 두 변이 보이고, 왼쪽 삼각형의 한 변을 묻는다.
  final q = t.side(ps);
  return numQ('${t.statement}일 때, 그림에서 $ps의 길이는 몇 cm일까?', pv,
      '꼭짓점 순서대로 ${t.pairText} 그래서 $ps의 대응변은 $q이고, $ps = $q = ${pv}cm',
      figure: t.fig(side: [(ps, '?'), (q, '$pv cm'), (t.side(other.$1), '${other.$2} cm')]));
}

ElemProblem _corrAngle(Random r) {
  final t = _Cong(r, bySides: false);
  final shown = [...t.angles]..shuffle(r);
  final (v, val) = shown[0];
  final (w, wval) = shown[1];
  final q = t.vertex(v);
  if (r.nextBool()) {
    // 왼쪽에 두 각, 오른쪽에서 하나를 묻는다.
    return numQ('${t.statement}일 때, 그림에서 ∠$q의 크기는 몇 도일까?', val,
        '꼭짓점 순서대로 ${t.pairText} 그래서 ∠$q의 대응각은 ∠$v이고, ∠$q = ∠$v = $val°',
        figure: t.fig(ang: [(t.angAt(v), '$val°'), (t.angAt(w), '$wval°'), (t.angAt(q), '?')]));
  }
  // 오른쪽에 두 각, 왼쪽에서 하나를 묻는다.
  return numQ('${t.statement}일 때, 그림에서 ∠$v의 크기는 몇 도일까?', val,
      '꼭짓점 순서대로 ${t.pairText} 그래서 ∠$v의 대응각은 ∠$q이고, ∠$v = ∠$q = $val°',
      figure: t.fig(ang: [(t.angAt(v), '?'), (t.angAt(q), '$val°'), (t.angAt(t.vertex(w)), '$wval°')]));
}

/// 응용 「합동의 대응」: 두 삼각형에 흩어진 수를 대응으로 모아 둘레 · 나머지 각을 구한다.
ElemProblem _corrTwoStep(Random r, int i) {
  if (i.isEven) {
    final t = _Cong(r, bySides: true);
    final order = [...t.sides]..shuffle(r);
    final (s1, v1) = order[0];
    final (s2, v2) = order[1];
    final (s3, v3) = order[2];
    final askRight = r.nextBool();
    final tri = askRight ? '△${t.right}' : '△ABC';
    // 왼쪽에 두 변, 오른쪽에 나머지 한 변(대응변)이 보인다.
    return numQ('${t.statement}일 때, $tri의 둘레의 길이는 몇 cm일까?', v1 + v2 + v3,
        '$s3의 대응변이 ${t.side(s3)}라서 $s3 = ${v3}cm. 둘레는 $v1 + $v2 + $v3 = ${v1 + v2 + v3}(cm)',
        figure: t.fig(side: [(s1, '$v1 cm'), (s2, '$v2 cm'), (t.side(s3), '$v3 cm')]));
  }
  final t = _Cong(r, bySides: false);
  final order = [...t.angles]..shuffle(r);
  final (v1, a1) = order[0];
  final (v2, a2) = order[1];
  final (v3, a3) = order[2];
  final askRight = r.nextBool();
  final q = askRight ? t.vertex(v3) : v3;
  return numQ('${t.statement}일 때, 그림에서 ∠$q의 크기는 몇 도일까?', a3,
      '∠${t.vertex(v2)}의 대응각이 ∠$v2라서 ∠$v2 = $a2°. ∠$v3 = 180° − $a1° − $a2° = $a3°${askRight ? ', ∠$q = ∠$v3 = $a3°' : ''}',
      figure: t.fig(ang: [(t.angAt(v1), '$a1°'), (t.angAt(t.vertex(v2)), '$a2°'), (t.angAt(q), '?')]));
}

/// 합동 조건 표시: 변은 눈금 수(1 · 2 · 3), 각은 • · ∘ · ×. 두 삼각형에 같은 표시를 단다.
({List<(String, int)> tick, List<(String, String)> ang}) _marks(_Cong t, List<String> sides, List<String> verts) {
  const am = ['•', '∘', '×'];
  return (
    tick: [for (var k = 0; k < sides.length; k++) ...[(sides[k], k + 1), (t.side(sides[k]), k + 1)]],
    ang: [for (var k = 0; k < verts.length; k++) ...[(t.angAt(verts[k]), am[k]), (t.angAt(t.vertex(verts[k])), am[k])]],
  );
}

/// 꼭짓점 [v] 를 낀 두 변.
List<String> _sidesAt(String v) => switch (v) { 'A' => ['AB', 'CA'], 'B' => ['AB', 'BC'], _ => ['BC', 'CA'] };

/// 변의 양 끝 꼭짓점.
List<String> _ends(String s) => [s[0], s[1]];

ElemProblem _congCond(Random r) {
  final t = _Cong(r, bySides: true);
  const stem = '그림에서 같은 표시를 한 변끼리, 각끼리 크기가 같아요.';
  switch (r.nextInt(3)) {
    case 0:
      final ss = ['AB', 'BC', 'CA']..shuffle(r);
      final m = _marks(t, ss, const []);
      return midChoiceQ(r, '$stem ${t.statement}가 되는 합동 조건은?', 'SSS', ['SAS', 'ASA', 'AAS', 'RHS'], '세 쌍의 대응변의 길이가 각각 같아서 SSS 합동',
          figure: t.fig(tick: m.tick));
    case 1:
      final v = _pick(r, const ['A', 'B', 'C']);
      final ss = _sidesAt(v)..shuffle(r);
      final m = _marks(t, ss, [v]);
      return midChoiceQ(r, '$stem ${t.statement}가 되는 합동 조건은?', 'SAS', ['SSS', 'ASA', 'AAS', 'RHS'],
          '${ss[0]} = ${t.side(ss[0])}, ${ss[1]} = ${t.side(ss[1])}이고 그 끼인각 ∠$v = ∠${t.vertex(v)}라서 SAS 합동',
          figure: t.fig(tick: m.tick, ang: m.ang));
    default:
      final s = _pick(r, const ['AB', 'BC', 'CA']);
      final vs = _ends(s)..shuffle(r);
      final m = _marks(t, [s], vs);
      return midChoiceQ(r, '$stem ${t.statement}가 되는 합동 조건은?', 'ASA', ['SSS', 'SAS', 'AAS', 'RHS'],
          '$s = ${t.side(s)}이고 그 양 끝 각 ∠${vs[0]} = ∠${t.vertex(vs[0])}, ∠${vs[1]} = ∠${t.vertex(vs[1])}라서 ASA 합동',
          figure: t.fig(tick: m.tick, ang: m.ang));
  }
}

ElemProblem _congNot(Random r) {
  final t = _Cong(r, bySides: true);
  const yes = '합동이다';
  const no = '합동이라고 할 수 없다';
  const stem = '그림에서 같은 표시를 한 것끼리만 크기가 같다고 알 때, 두 삼각형은 합동일까요?';
  switch (r.nextInt(4)) {
    case 0:
      // 두 변과 끼인각이 아닌 각
      final v = _pick(r, const ['A', 'B', 'C']);
      final ss = _sidesAt(v)..shuffle(r);
      final w = _pick(r, const ['A', 'B', 'C'].where((n) => n != v).toList());
      final m = _marks(t, ss, [w]);
      return choiceQ(r, stem, no, [yes], '∠$w는 ${ss[0]}, ${ss[1]} 두 변의 끼인각이 아니라서 SAS가 아니에요. 이것만으로는 모양이 다른 삼각형도 생길 수 있어요',
          figure: t.fig(tick: m.tick, ang: m.ang), count: 2);
    case 1:
      final m = _marks(t, const [], const ['A', 'B', 'C']);
      return choiceQ(r, stem, no, [yes], '세 각만 같으면 모양은 같아도 크기가 다른 삼각형이 있어요',
          figure: t.fig(ang: m.ang), count: 2);
    case 2:
      final v = _pick(r, const ['A', 'B', 'C']);
      final ss = _sidesAt(v)..shuffle(r);
      final m = _marks(t, ss, [v]);
      return choiceQ(r, stem, yes, [no], '두 변과 그 끼인각 ∠$v가 같아서 SAS 합동이에요', figure: t.fig(tick: m.tick, ang: m.ang), count: 2);
    default:
      if (r.nextBool()) {
        final m = _marks(t, ['AB', 'BC', 'CA']..shuffle(r), const []);
        return choiceQ(r, stem, yes, [no], '세 쌍의 변이 각각 같아서 SSS 합동이에요', figure: t.fig(tick: m.tick), count: 2);
      }
      final s = _pick(r, const ['AB', 'BC', 'CA']);
      final m = _marks(t, [s], _ends(s)..shuffle(r));
      return choiceQ(r, stem, yes, [no], '한 변 $s와 그 양 끝 각이 같아서 ASA 합동이에요', figure: t.fig(tick: m.tick, ang: m.ang), count: 2);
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
          return _midpointFig(r);
        case 1:
          return _supplementFig(r);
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
  twoStep: _corrTwoStep,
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
  summary: '볼록한 n각형의 내각의 합은 180°×(n−2)이고, 꼭짓점마다 같은 방향의 외각 하나씩을 더하면 360°예요. 삼각형의 한 외각은 이웃하지 않는 두 내각의 합이고, 정다각형의 한 외각은 360°를 변의 수로 나눠요.',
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
  summary: '상대도수 = 도수 ÷ 도수의 총합. 총합은 1이고, 크기가 다른 여러 집단은 상대도수로 비교해요.',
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
