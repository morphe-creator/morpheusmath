
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';

List<String> _options(String question) => [
  for (final line in question.split('\n'))
    if (RegExp(r'^\d+\. ').hasMatch(line))
      line.replaceFirst(RegExp(r'^\d+\. '), ''),
];

bool _validTriangle(List<int> sides) {
  final copy = [...sides]..sort();
  return copy[0] + copy[1] > copy[2];
}

void main() {
  test('신규 레벨은 모두 10문항·이론·라우팅을 갖는다', () {
    const ids = [
      'E-GEO-11', 'E-GEO-12', 'E-GEO-13', 'E-GEO-14', 'E-GEO-15', 'E-GEO-16',
      'E-SYM-01', 'E-SYM-02', 'E-SYM-03',
      'E-SOL-13', 'E-SOL-14', 'E-SOL-15', 'E-SOL-16', 'E-SOL-17', 'E-SOL-18',
      'E-QUAD-13', 'E-QUAD-14', 'E-QUAD-15', 'E-CIR-11', 'E-SHP-01', 'E-CMP-01',
    ];
    final generator = MathProblemGenerator();
    for (final id in ids) {
      final problems = generator.generate(id, 10);
      expect(problems, hasLength(10), reason: id);
      expect(problems.map((p) => p.question).toSet(), hasLength(10), reason: '$id 질문 중복');
      expect(ElementaryGeometryTheoryPages.pagesFor(id), isNotEmpty, reason: '$id 개념정리');
      expect(curriculumPlacementFor(id), isNotNull, reason: '$id 배치');
    }
  });

  test('원 객관식 보기는 같은 값이 두 번 나오지 않는다', () {
    final generator = ElementaryGeometryProblemGenerator();
    for (var n = 1; n <= 10; n++) {
      final id = 'E-CIR-${n.toString().padLeft(2, '0')}';
      for (final problem in generator.generate(id, 200)) {
        final options = _options(problem.question);
        if (options.isEmpty) continue; // 원주율 3 주관식
        expect(options.toSet(), hasLength(options.length), reason: id);
        final answerIndex = int.parse(problem.answer);
        expect(answerIndex, inInclusiveRange(1, options.length), reason: id);
      }
    }
  });

  test('삼각형 둘레 문항의 세 변은 엄격한 삼각형 부등식을 만족한다', () {
    final generator = ElementaryGeometryProblemGenerator();
    for (final id in ['E-TRM-01', 'E-TRM-03', 'E-TRM-04', 'E-TRM-09', 'E-TRM-10']) {
      for (final problem in generator.generate(id, 200)) {
        final match = RegExp(r'세 변이 (\d+)cm, (\d+)cm, (\d+)cm').firstMatch(problem.question);
        if (match != null) {
          expect(_validTriangle([for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)]), isTrue, reason: id);
        }
        final iso = RegExp(r'두 변이 (\d+)cm, 밑변이 (\d+)cm').firstMatch(problem.question);
        if (iso != null) {
          expect(_validTriangle([int.parse(iso.group(1)!), int.parse(iso.group(1)!), int.parse(iso.group(2)!)]), isTrue, reason: id);
        }
        final missing = RegExp(r'둘레가 (\d+)cm인 삼각형에서 두 변이 (\d+)cm, (\d+)cm').firstMatch(problem.question);
        if (missing != null) {
          final sides = [int.parse(missing.group(2)!), int.parse(missing.group(3)!), int.parse(problem.answer)];
          expect(sides.reduce((a, b) => a + b), int.parse(missing.group(1)!));
          expect(_validTriangle(sides), isTrue, reason: id);
        }
      }
    }
  });

  test('수직·평행 객관식은 정답이 하나이고 중학 용어가 섞이지 않는다', () {
    final problems = ElementaryCurriculumGapGenerator().generate('E-ANG-05', 200);
    final positions = <int>{};
    for (final problem in problems) {
      expect(problem.question, isNot(contains('꼬인 위치')));
      final options = _options(problem.question);
      if (options.isEmpty) continue;
      final index = int.parse(problem.answer);
      expect(index, inInclusiveRange(1, options.length));
      positions.add(index);
      if (problem.question.startsWith('두 직선이 만나서') && problem.question.contains('90°')) {
        expect(options[index - 1], '수직');
      }
      if (problem.question.startsWith('같은 평면 위에서')) {
        expect(options[index - 1], '평행');
      }
      if (problem.question.contains('다음 중 옳은')) {
        expect(options[index - 1], contains('90°'));
      }
    }
    expect(positions.length, greaterThan(1));
  });

  test('초등 원·삼각형 측정 답은 반올림 없는 정수 또는 허용된 정확값이다', () {
    final generator = ElementaryGeometryProblemGenerator();
    for (final id in [
      ...[for (var i = 1; i <= 15; i++) 'E-QUAD-${i.toString().padLeft(2, '0')}'],
      ...[for (var i = 1; i <= 10; i++) 'E-TRM-${i.toString().padLeft(2, '0')}'],
    ]) {
      for (final problem in generator.generate(id, 100)) {
        expect(problem.question, isNot(contains('반올림')));
        if (id.startsWith('E-QUAD-') || id.startsWith('E-TRM-')) {
          expect(problem.answer, matches(RegExp(r'^\d+$')), reason: id);
        }
      }
    }
  });

  test('초등 원주율 문구는 출력에서 한 번만 안내되고 π·반올림은 나오지 않는다', () {
    final generator = ElementaryGeometryProblemGenerator();
    final ids = [
      ...[for (var i = 1; i <= 11; i++) 'E-CIR-${i.toString().padLeft(2, '0')}'],
      ...[for (var i = 1; i <= 12; i++) 'E-SOL-${i.toString().padLeft(2, '0')}'],
    ];
    for (final id in ids) {
      for (final problem in generator.generate(id, 50)) {
        final output = '${problem.question}\n${problem.explanation}';
        expect(output, isNot(contains('π')), reason: id);
        expect(output, isNot(contains('≈')), reason: id);
        expect(output, isNot(contains('반올림')), reason: id);
        expect('원주율'.allMatches(problem.question).length, lessThanOrEqualTo(1), reason: id);
      }
    }
  });

  test('초등 도형 트리에서 신규 ID가 정확히 한 번만 나온다', () {
    final ids = [
      for (final section in elementaryGeometrySkillTreeSections) ...section.levelIds,
    ];
    const expected = [
      'E-GEO-11', 'E-GEO-12', 'E-GEO-13', 'E-GEO-14', 'E-GEO-15', 'E-GEO-16',
      'E-SYM-01', 'E-SYM-02', 'E-SYM-03', 'E-SOL-13', 'E-SOL-14', 'E-SOL-15',
      'E-SOL-16', 'E-SOL-17', 'E-SOL-18', 'E-QUAD-13', 'E-QUAD-14', 'E-QUAD-15',
      'E-CIR-11', 'E-SHP-01', 'E-CMP-01',
    ];
    for (final id in expected) expect(ids.where((value) => value == id), hasLength(1));
    expect(allSkillLevels.map((level) => level.id).toSet(), containsAll(expected));
  });
}
