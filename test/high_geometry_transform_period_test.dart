import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  final highGen = HighGeometryProblemGenerator(random: Random(7));
  final mathGen = MathProblemGenerator(highGeometry: highGen);

  String mcText(question, answer) {
    final idx = int.tryParse(answer as String);
    if (idx == null) return answer;
    final opts = RegExp(r'^\d+\.\s+(.+)$', multiLine: true)
        .allMatches(question as String)
        .map((m) => m.group(1)!.trim())
        .toList();
    if (idx < 1 || idx > opts.length) return answer;
    return opts[idx - 1];
  }

  // 객관식(보기 1~4, 정답은 번호)과 주관식(좌표·이동량 등 정수, 음수 가능)이 섞여 나온다.
  void expectMcIndexOrNumber(p) {
    final isMc =
        RegExp(r'^1\.\s', multiLine: true).hasMatch(p.question as String) &&
        RegExp(r'^4\.\s', multiLine: true).hasMatch(p.question as String);
    final n = int.tryParse(p.answer as String);
    expect(n, isNotNull, reason: '${p.answer}');
    if (isMc) expect(n, inInclusiveRange(1, 4), reason: p.question as String);
  }
  group('H-GEO-50 평행이동', () {
    test('생성·4지선다·도형', () {
      final ps = highGen.generate('H-GEO-50', 12);
      expect(ps.length, 12);
      for (var i = 0; i < ps.length; i++) {
        final p = ps[i];
        expectMcIndexOrNumber(p);
        expect(p.explanation, isNotEmpty);
      }
      // 도형은 앞 N문항 중 도형을 쓰는 유형에만 붙는다(주관식 좌표·이동량 문항에는 없음).
      expect(
        ps.take(HighGeometryProblemGenerator.scaffoldDiagramProblemCount).any(
          (p) => p.geometryExtras != null,
        ),
        isTrue,
      );
    });

    test('점 이동·원 이동 정답 샘플', () {
      final ps = HighGeometryProblemGenerator(
        random: Random(7),
      ).generate('H-GEO-50', 30);
      // 주관식: 평행이동한 점의 y좌표 (음수 정답).
      final pt = ps.firstWhere(
        (p) =>
            p.question.contains('점 (2, -1)를 x축 방향으로 3, y축 방향으로 -2') &&
            p.question.contains('y좌표'),
      );
      expect(mcText(pt.question, pt.answer), '-3');

      final circle = ps.firstWhere(
        (p) =>
            p.question.contains('x²+y²=4') &&
            p.question.contains('평행이동한 원의 방정식'),
      );
      final ans = mcText(circle.question, circle.answer);
      expect(
        ans.contains('(x−1)') || ans.contains('(x-1)'),
        isTrue,
        reason: ans,
      );
      expect(ans.contains('(y+2)'), isTrue, reason: ans);
    });

    test('MathProblemGenerator 라우팅', () {
      final ps = mathGen.generate('H-GEO-50', 5);
      expect(ps, isNotEmpty);
    });
  });

  group('H-GEO-51 대칭이동', () {
    test('생성·4지선다', () {
      final ps = highGen.generate('H-GEO-51', 12);
      expect(ps.length, 12);
      for (var i = 0; i < ps.length; i++) {
        final p = ps[i];
        expectMcIndexOrNumber(p);
      }
      // 도형은 앞 N문항 중 도형을 쓰는 유형에만 붙는다(주관식 좌표·이동량 문항에는 없음).
      expect(
        ps.take(HighGeometryProblemGenerator.scaffoldDiagramProblemCount).any(
          (p) => p.geometryExtras != null,
        ),
        isTrue,
      );
    });

    test('축·원점 대칭 샘플', () {
      final ps = HighGeometryProblemGenerator(
        random: Random(7),
      ).generate('H-GEO-51', 30);
      // 주관식: 점의 대칭이동 후 좌표 한 성분.
      final xAxis = ps.firstWhere(
        (p) => p.question.contains('점 (4, 1)를 x축 에 대하여') && p.question.contains('y좌표'),
      );
      expect(mcText(xAxis.question, xAxis.answer), '-1');

      final origin = ps.firstWhere(
        (p) => p.question.contains('점 (5, -1)를 원점 에 대하여') && p.question.contains('x좌표'),
      );
      expect(mcText(origin.question, origin.answer), '-5');

      final yx = ps.firstWhere(
        (p) => p.question.contains('점 (1, 4)를 y=x 에 대하여') && p.question.contains('x좌표'),
      );
      expect(mcText(yx.question, yx.answer), '4');

      // 객관식: 일반 점 (a, b)의 원점 대칭.
      final general = ps.firstWhere((p) => p.question.contains('점 (a, b)를 원점에 대하여'));
      expect(mcText(general.question, general.answer), '(−a, −b)');
    });
  });

  group('H-GEO-52 주기함수', () {
    test('생성·4지선다·π 기호 레벨', () {
      final ps = highGen.generate('H-GEO-52', 14);
      expect(ps.length, 14);
      for (var i = 0; i < ps.length; i++) {
        final p = ps[i];
        expectMcIndexOrNumber(p);
        if (i < HighGeometryProblemGenerator.scaffoldDiagramProblemCount &&
            p.geometryExtras != null) {
          expect(
            p.geometryExtras!.kind,
            GeometryDiagramKind.coordinateDivision,
          );
        }
      }
    });

    test('기본주기 샘플', () {
      final ps = highGen.generate('H-GEO-52', 30);
      final sin2 = ps.firstWhere((p) => p.question.contains('sin(2x)'));
      expect(mcText(sin2.question, sin2.answer), 'π');

      final tan3 = ps.firstWhere((p) => p.question.contains('tan(3x)'));
      expect(mcText(tan3.question, tan3.answer), 'π/3');

      final def = ps.firstWhere(
        (p) =>
            p.question.contains('주기 p를 가질 때') &&
            p.question.contains('성립하는 식'),
      );
      expect(mcText(def.question, def.answer), 'f(x+p)=f(x)');
    });

    test('MathProblemGenerator 라우팅 50~52·60', () {
      for (final id in ['H-GEO-50', 'H-GEO-51', 'H-GEO-52', 'H-GEO-60']) {
        expect(mathGen.generate(id, 3), isNotEmpty, reason: id);
      }
    });
  });
}
