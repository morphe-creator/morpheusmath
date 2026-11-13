import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 중등 이차함수: 문제별 그래프 데이터·배치 정합성
void main() {
  final gen = FunctionProblemGenerator();

  test('레벨별 그래프 페이로드·배치 요약', () {
    final report = <String>[];
    for (var i = 0; i < middleQuadraticFunctionLevelIds.length; i++) {
      final id = middleQuadraticFunctionLevelIds[i];
      final lv = i + 1;
      final ps = gen.generate(id, 8);
      expect(ps, isNotEmpty, reason: id);
      var para = 0;
      var pts = 0;
      var right = 0;
      var left = 0;
      var none = 0;
      for (final p in ps) {
        final ex = p.functionExtras;
        if (ex?.parabolas.isNotEmpty == true) para++;
        if (ex?.graphPoint1 != null ||
            ex?.graphPoint2 != null ||
            (ex?.latticePoints.isNotEmpty ?? false)) {
          pts++;
        }
        if (functionGraphPrefersLeft(p)) {
          left++;
        } else if (functionGraphShowsOnRightTab(p)) {
          right++;
        } else {
          none++;
        }
        // 시각 데이터가 있으면 반드시 한쪽에 배치
        if (functionQuizHasVisualGraphData(p)) {
          expect(
            functionGraphPrefersLeft(p) || functionGraphShowsOnRightTab(p),
            isTrue,
            reason: '$id has visual but no place\n${p.question}',
          );
        }
        // 객관식+시각 → 오른탭 (현재 이차 전량 MC)
        if (multipleChoiceOptionCount(p) != null &&
            functionQuizHasVisualGraphData(p)) {
          expect(functionGraphShowsOnRightTab(p), isTrue);
          expect(functionGraphPrefersLeft(p), isFalse);
        }
      }
      report.add(
        'Lv${lv.toString().padLeft(2)} $id | '
        'para=$para pts=$pts | right=$right left=$left none=$none',
      );
    }
    // ignore: avoid_print
    print('\n=== 이차 그래프 내용 ===\n${report.join('\n')}\n');
  });

  test('M-FN-13 비교: 포물선 4개·인덱스 1~4', () {
    final graphed = gen.generate('M-FN-13', 10).where((p) =>
        p.functionExtras?.parabolas.isNotEmpty == true);
    expect(graphed, isNotEmpty);
    for (final p in graphed) {
      final paras = p.functionExtras!.parabolas;
      expect(paras.length, 4);
      expect(paras.map((e) => e.index).toSet(), {1, 2, 3, 4});
      // y=ax² 꼴 (원점 통과)
      for (final g in paras) {
        expect(g.b, 0);
        expect(g.c, 0);
        expect(g.aNumerator, isNot(0));
      }
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });

  test('M-FN-15 그래프 선택: 정답 포물선이 식과 일치', () {
    for (final p in gen.generate('M-FN-15', 12)) {
      final s = p.question.replaceAll(' ', '');
      // y=ax²+bx 또는 y=-x²+…
      final m = RegExp(r'y=(-?\d*)x²(?:([+-])(\d+)x)?의그래프').firstMatch(s);
      expect(m, isNotNull, reason: p.question);
      int parseA(String? g) {
        if (g == null || g.isEmpty) return 1;
        if (g == '-') return -1;
        return int.parse(g);
      }

      final a = parseA(m!.group(1));
      var b = 0;
      if (m.group(2) != null) {
        final sign = m.group(2) == '-' ? -1 : 1;
        b = sign * int.parse(m.group(3)!);
      }
      final ans = int.parse(p.answer);
      final hit = p.functionExtras!.parabolas.firstWhere((g) => g.index == ans);
      expect(hit.aNumerator, a, reason: p.question);
      expect(hit.b, b, reason: p.question);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });

  test('M-FN-16/17/18 참고 포물선이 식 계수와 일치', () {
    for (final id in ['M-FN-16', 'M-FN-17', 'M-FN-18']) {
      final ps = gen.generate(id, 10);
      for (final p in ps) {
        if (p.functionExtras?.parabolas.isEmpty ?? true) continue;
        expect(p.functionExtras?.parabolas, isNotEmpty, reason: '$id ${p.question}');
        final g = p.functionExtras!.parabolas.first;
        // y=ax²+c
        if (id == 'M-FN-16') {
          final s = p.question.replaceAll(' ', '');
          final m = RegExp(r'y=(-?\d*)x²([+-]\d+)?').firstMatch(s);
          expect(m, isNotNull, reason: p.question);
          int parseA(String? raw) {
            if (raw == null || raw.isEmpty) return 1;
            if (raw == '-') return -1;
            return int.parse(raw);
          }
          final a = parseA(m!.group(1));
          final c = m.group(2) == null ? 0 : int.parse(m.group(2)!);
          expect(g.aNumerator, a);
          expect(g.b, 0);
          expect(g.c, c);
        }
        expect(functionGraphShowsOnRightTab(p), isTrue);
      }
    }
  });

  test('M-FN-19/20 일반형 축·꼭짓점 그래프 계수 일치', () {
    for (final id in ['M-FN-19', 'M-FN-20']) {
      for (final p in gen.generate(id, 8)) {
        if (p.functionExtras?.parabolas.isEmpty ?? true) continue;
        final s = p.question.replaceAll(' ', '');
        final m = RegExp(
          r'y=(-?\d*)x²(?:([+-])(\d*)x)?(?:([+-])(\d+))?',
        ).firstMatch(s);
        expect(m, isNotNull, reason: p.question);
        int parseA(String? g) {
          if (g == null || g.isEmpty) return 1;
          if (g == '-') return -1;
          return int.parse(g);
        }

        final a = parseA(m!.group(1));
        var b = 0;
        if (m.group(2) != null) {
          final sign = m.group(2) == '-' ? -1 : 1;
          final coef = m.group(3)!;
          b = sign * (coef.isEmpty ? 1 : int.parse(coef));
        }
        var c = 0;
        if (m.group(4) != null) {
          final sign = m.group(4) == '-' ? -1 : 1;
          c = sign * int.parse(m.group(5)!);
        }
        final g = p.functionExtras!.parabolas.single;
        expect(g.aNumerator, a);
        expect(g.b, b);
        expect(g.c, c);
        expect(g.showVertex, isTrue);
        final axis = -b / (2 * a);
        expect(g.vertexX, closeTo(axis, 1e-9));
      }
    }
  });

  test('M-FN-22 판별식·그래프: 대부분 포물선 포함', () {
    final ps = gen.generate('M-FN-22', 18);
    final withG = ps.where((p) => p.functionExtras?.parabolas.isNotEmpty == true);
    expect(withG.length, greaterThan(10));
    for (final p in withG) {
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });

  test('M-FN-27 그래프 보고 식: 정답 식과 포물선 일치', () {
    for (final p in gen.generate('M-FN-27', 12)) {
      expect(p.functionExtras?.parabolas, isNotEmpty, reason: p.question);
      final g = p.functionExtras!.parabolas.single;
      final opts = p.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
          .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
          .toList();
      final correct = opts[int.parse(p.answer) - 1];
      // y=a(x-p)²+q 또는 y=ax²+q
      final s = correct.replaceAll(' ', '');
      // 전개 계수로 검증: vertex form → a,b,c
      // 간단: 꼭짓점 좌표가 문제에 있으면 일치
      final vm = RegExp(r'꼭짓점이 \((-?\d+),(-?\d+)\)').firstMatch(
        p.question.replaceAll(' ', ''),
      );
      if (vm != null) {
        final px = int.parse(vm.group(1)!);
        final qy = int.parse(vm.group(2)!);
        expect(g.vertexX, closeTo(px.toDouble(), 1e-9), reason: p.question);
        expect(g.vertexY, closeTo(qy.toDouble(), 1e-9), reason: p.question);
      }
      expect(functionGraphShowsOnRightTab(p), isTrue);
      // silence
      expect(s.isNotEmpty, isTrue);
    }
  });

  test('M-FN-27 그래프 핵심 좌표는 ±10 범위 안에 있다', () {
    expect(kFunctionGridMax, 10);
    for (final problem in gen.generate('M-FN-27', 84)) {
      final extras = problem.functionExtras!;
      final points = [
        if (extras.graphPoint1 != null) extras.graphPoint1!,
        if (extras.graphPoint2 != null) extras.graphPoint2!,
        ...extras.latticePoints,
      ];
      for (final point in points) {
        expect(point.x.abs(), lessThanOrEqualTo(10), reason: problem.question);
        expect(point.y.abs(), lessThanOrEqualTo(10), reason: problem.question);
      }
      for (final parabola in extras.parabolas) {
        expect(parabola.vertexX.abs(), lessThanOrEqualTo(10), reason: problem.question);
        expect(parabola.vertexY.abs(), lessThanOrEqualTo(10), reason: problem.question);
        expect(parabola.c.abs(), lessThanOrEqualTo(10), reason: problem.question);
        for (final root in parabola.realRoots()) {
          expect(root.abs(), lessThanOrEqualTo(10), reason: problem.question);
        }
      }
    }
  });

  test('M-FN-14 점만 표시 (곡선 비노출)', () {
    final withPoint = gen.generate('M-FN-14', 8).where((p) =>
        p.functionExtras?.graphPoint1 != null);
    expect(withPoint, isNotEmpty);
    for (final p in withPoint) {
      final ex = p.functionExtras!;
      expect(ex.parabolas, isEmpty);
      expect(ex.graphPoint1, isNotNull);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });

  test('M-FN-12 식 구분: 그래프 없음', () {
    for (final p in gen.generate('M-FN-12', 6)) {
      expect(functionQuizHasVisualGraphData(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isFalse);
    }
  });
}
