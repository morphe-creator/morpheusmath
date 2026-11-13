import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_generator.dart';

List<String> _options(String question) => [
      for (final line in question.split('\n'))
        if (RegExp(r'^\d+\. ').hasMatch(line))
          line.replaceFirst(RegExp(r'^\d+\. '), ''),
    ];

void main() {
  test('초등·중1 후속 개념 레벨은 4지선다·반복 금지 계약을 지킨다', () {
    const ids = [
      'E-GEO-11', 'E-GEO-12', 'E-GEO-13', 'E-GEO-14', 'E-GEO-15', 'E-GEO-16',
      'E-SYM-01', 'E-SYM-02', 'E-SYM-03',
      'E-SOL-13', 'E-SOL-14', 'E-SOL-15', 'E-SOL-16', 'E-SOL-17', 'E-SOL-18',
      'E-QUAD-13', 'E-QUAD-14', 'E-QUAD-15', 'E-CIR-11', 'E-SHP-01', 'E-CMP-01',
    ];
    final generator = MathProblemGenerator();
    for (final id in ids) {
      final problems = generator.generate(id, 30);
      expect(problems, hasLength(30), reason: id);
      expect(problems.map((p) => p.question).toSet().length, greaterThanOrEqualTo(8), reason: id);
      for (final problem in problems) {
        expect(problem.question, isNot(contains('(연습')),
            reason: '$id 가짜 반복');
        final options = _options(problem.question);
        expect(options, hasLength(4), reason: '$id 보기 수');
        expect(options.toSet(), hasLength(4), reason: '$id 보기 중복');
        expect(int.tryParse(problem.answer), inInclusiveRange(1, 4), reason: id);
      }
    }
  });

  test('E-ANG-05는 8개 이상 유형을 같은 객관식 방식으로 낸다', () {
    final problems = ElementaryCurriculumGapGenerator().generate('E-ANG-05', 120);
    expect(problems.map((p) => p.question.split('\n').first).toSet().length,
        greaterThanOrEqualTo(8));
    for (final problem in problems) {
      final options = _options(problem.question);
      expect(options, hasLength(4));
      expect(problem.answer, matches(RegExp(r'^[1-4]$')));
    }
  });

  test('초등 도형 개념서는 레벨별 이유와 유형별 예제로 끝난다', () {
    const ids = [
      'E-GEO-11', 'E-GEO-12', 'E-GEO-13', 'E-GEO-14', 'E-GEO-15', 'E-GEO-16',
      'E-SYM-01', 'E-SYM-02', 'E-SYM-03',
      'E-SOL-13', 'E-SOL-14', 'E-SOL-15', 'E-SOL-16', 'E-SOL-17', 'E-SOL-18',
      'E-QUAD-13', 'E-QUAD-14', 'E-QUAD-15', 'E-CIR-11', 'E-SHP-01', 'E-CMP-01',
    ];
    for (final id in ids) {
      final pages = ElementaryGeometryTheoryPages.pagesFor(id);
      expect(pages, hasLength(3), reason: id);
      final text = pages.join('\n');
      expect(text, contains('뜻과 이유'), reason: id);
      expect(text, contains('【유형별 예제】'), reason: id);
      expect(text, isNot(contains('습니다')), reason: id);
      expect(text, isNot(contains('입니다')), reason: id);
    }
  });
}
