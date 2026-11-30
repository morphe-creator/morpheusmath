// 중2 도형 단원(사각형 · 닮음) 테스트 공용 도구: 좌표 계산 · 그림 검사 · 조사 검사.
// 생성기 코드(mid2_geo_kit.dart)를 쓰지 않고 따로 만든다.
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

typedef V = (double, double);

const double deg = pi / 180;
V vAdd(V a, V b) => (a.$1 + b.$1, a.$2 + b.$2);
V vSub(V a, V b) => (a.$1 - b.$1, a.$2 - b.$2);
V vMul(V a, num k) => (a.$1 * k, a.$2 * k);
V vLerp(V a, V b, num t) => (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);
V vMid(V a, V b) => vLerp(a, b, 0.5);
V polar(num l, num d) => (l * cos(d * deg), l * sin(d * deg));
double len(V a, V b) => sqrt(pow(a.$1 - b.$1, 2) + pow(a.$2 - b.$2, 2));

V unit(V a) {
  final l = sqrt(a.$1 * a.$1 + a.$2 * a.$2);
  return (a.$1 / l, a.$2 / l);
}

/// 꼭짓점 [v] 에서 잰 ∠PVQ (도, 0~180).
double angAt(V p, V v, V q) {
  final a = vSub(p, v), b = vSub(q, v);
  return atan2((a.$1 * b.$2 - a.$2 * b.$1).abs(), a.$1 * b.$1 + a.$2 * b.$2) / deg;
}

double angOf(Map<String, V> t, String n) => angAt(t[n[0]]!, t[n[1]]!, t[n[2]]!);

/// 두 직선 p + t·u, q + s·w 의 교점.
V meet(V p, V u, V q, V w) {
  final det = u.$1 * (-w.$2) - u.$2 * (-w.$1);
  final rx = q.$1 - p.$1, ry = q.$2 - p.$2;
  final t = (rx * (-w.$2) - ry * (-w.$1)) / det;
  return (p.$1 + t * u.$1, p.$2 + t * u.$2);
}

V meetSeg(V a, V b, V c, V d) => meet(a, vSub(b, a), c, vSub(d, c));

/// 꼭짓점 [v] 에서 두 점 쪽으로 가는 각의 이등분선 방향.
V bisectDir(V v, V p, V q) {
  final u = unit(vSub(p, v)), w = unit(vSub(q, v));
  return (u.$1 + w.$1, u.$2 + w.$2);
}

/// 다각형 넓이(신발끈 공식).
double area(List<V> ps) {
  var s = 0.0;
  for (var i = 0; i < ps.length; i++) {
    final a = ps[i], b = ps[(i + 1) % ps.length];
    s += a.$1 * b.$2 - a.$2 * b.$1;
  }
  return s.abs() / 2;
}

bool near(num a, num b, [double eps = 1e-6]) => (a - b).abs() < eps;

/// 직선 ab 와 점 p 의 거리.
double distLine(V p, V a, V b) {
  final u = vSub(b, a), w = vSub(p, a);
  return (u.$1 * w.$2 - u.$2 * w.$1).abs() / len(a, b);
}

bool parallel(V a, V b, V c, V d) {
  final u = vSub(b, a), w = vSub(d, c);
  return (u.$1 * w.$2 - u.$2 * w.$1).abs() < 1e-9 * (1 + len(a, b) * len(c, d));
}

/// □ABCD 가 평행사변형인지 직접 잰다(두 쌍의 대변이 평행).
bool isParallelogram(Map<String, V> q) => parallel(q['A']!, q['B']!, q['D']!, q['C']!) && parallel(q['A']!, q['D']!, q['B']!, q['C']!);

/// 「(k)x ± m」 꼴 식 읽기.
(int, int) readLin(String g1, String sign, String g3) => (g1.isEmpty ? 1 : int.parse(g1), (sign == '−' ? -1 : 1) * int.parse(g3));

const linRe = r'(\d*)[xy] ([+−]) (\d+)';

Iterable<(ElemStage, ElemProblem)> unitProblems(String unitId, int seeds) sync* {
  final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == unitId);
  for (final t in u.allTrees) {
    for (final s in t.stages) {
      for (var seed = 0; seed < seeds; seed++) {
        for (final p in s.buildSet(Random(seed * 13 + 5), count: 30)) {
          yield (s, p);
        }
      }
    }
  }
}

/// 그림이 실제 모양과 맞는지: 각 표시 · 직각 표시 · 같은 길이 표시 · 길이 비율 · 원.
String? geoFigureProblem(ElemGeoFigure f) {
  final pts = {for (final (n, x, y) in f.points) n: (x, y)};
  for (final n in [
    ...f.polygon,
    for (final s in f.segments) ...[s.$1, s.$2],
    for (final s in f.dashed) ...[s.$1, s.$2],
    for (final s in f.ticks) ...[s.$1, s.$2],
    for (final s in f.sideLabels) ...[s.$1, s.$2],
    for (final s in f.angles) ...[s.$1, s.$2, s.$3],
    for (final s in f.rightAngles) ...[s.$1, s.$2, s.$3],
    ...f.dots,
  ]) {
    if (!pts.containsKey(n)) return '없는 점 $n';
  }
  double ang(String a, String b, String c) => angAt(pts[a]!, pts[b]!, pts[c]!);
  for (final (a, b, c, label) in f.angles) {
    final m = RegExp(r'^(\d+)°$').firstMatch(label);
    if (m != null && (ang(a, b, c) - int.parse(m[1]!)).abs() > 0.6) return '∠$a$b$c 표시 $label, 실제 ${ang(a, b, c).toStringAsFixed(1)}';
  }
  for (final (a, b, c) in f.rightAngles) {
    if ((ang(a, b, c) - 90).abs() > 0.6) return '직각 표시 ∠$a$b$c 실제 ${ang(a, b, c).toStringAsFixed(1)}';
  }
  final byCount = <int, List<double>>{};
  for (final (a, b, k) in f.ticks) {
    byCount.putIfAbsent(k, () => []).add(len(pts[a]!, pts[b]!));
  }
  for (final e in byCount.entries) {
    final l = e.value;
    if (l.any((v) => (v - l.first).abs() > l.first * 0.01)) return '같은 길이 표시 ${e.key}: $l';
  }
  final ratios = <double>[];
  for (final (a, b, label) in f.sideLabels) {
    final m = RegExp(r'^(\d+) cm$').firstMatch(label);
    if (m != null) ratios.add(int.parse(m[1]!) / len(pts[a]!, pts[b]!));
  }
  if (ratios.length >= 2 && ratios.any((r) => (r - ratios.first).abs() > ratios.first * 0.02)) return '길이 비율이 다름 $ratios';
  // 같은 각 표시(• · ∘ · ×)는 실제로 같은 크기.
  final marks = <String, List<double>>{};
  for (final (a, b, c, label) in f.angles) {
    if (const ['•', '∘', '×'].contains(label)) marks.putIfAbsent(label, () => []).add(ang(a, b, c));
  }
  for (final e in marks.entries) {
    if (e.value.any((v) => (v - e.value.first).abs() > 0.6)) return '같은 각 표시 ${e.key}: ${e.value}';
  }
  return null;
}

/// 수 뒤 조사(을/를, 이/가, 은/는, 과/와, 이에요/예요)가 받침과 맞는지.
String? numJosa(String text) {
  const jong = [true, true, false, true, false, false, true, true, true, false];
  final re = RegExp(r'(\d)(을|를|이|가|은|는|과|와)(?![가-힣])');
  for (final m in re.allMatches(text)) {
    final j = m[2]!;
    final ok = switch (j) { '을' || '이' || '은' || '과' => jong[int.parse(m[1]!)], _ => !jong[int.parse(m[1]!)] };
    if (!ok) return m[0];
  }
  for (final m in RegExp(r'(\d)(이에요|예요)').allMatches(text)) {
    if (jong[int.parse(m[1]!)] != (m[2] == '이에요')) return m[0];
  }
  return null;
}
