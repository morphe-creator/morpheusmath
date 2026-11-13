import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_trig_theory.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  final gen = HighGeometryProblemGenerator();
  const ids = [
    'H-GEO-65',
    'H-GEO-02',
    'H-GEO-03',
    'H-GEO-04',
    'H-GEO-05',
  ];

  test('trig Lv6-10 theory: DualPane, types, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-65'), 6);
    expect(highGeometryDisplayLevel('H-GEO-02'), 7);
    expect(highGeometryDisplayLevel('H-GEO-03'), 8);
    expect(highGeometryDisplayLevel('H-GEO-04'), 9);
    expect(highGeometryDisplayLevel('H-GEO-05'), 10);
    expect(findSkillLevel('H-GEO-65')!.titleKo, contains('Lv6'));
    expect(findSkillLevel('H-GEO-02')!.titleKo, contains('Lv7'));
    expect(findSkillLevel('H-GEO-05')!.titleKo, contains('Lv10'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-65'), contains('Lv6'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-05'), contains('Lv10'));

    for (final id in ids) {
      final pages = HighGeometryTheoryPages.pagesFor(id);
      expect(pages.any((p) => DualPaneText.tryParse(p) != null), isTrue, reason: id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('【5. 예제 · 다른 유형】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('유형1')), isTrue, reason: '$id 유형1');
      expect(pages.any((p) => p.contains('유형2')), isTrue, reason: '$id 유형2');
      expect(pages.any((p) => p.contains('유형3')), isTrue, reason: '$id 유형3');
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(pages.any((p) => p.trim().startsWith('__DIAGRAM:')), isFalse, reason: id);
    }
    expect(HighTrigTheory.extrasFor('__DIAGRAM:htrig65_co__'), isNotNull);
    expect(HighTrigTheory.extrasFor('__DIAGRAM:htrig02_arc__'), isNotNull);
    expect(HighTrigTheory.extrasFor('__DIAGRAM:htrig05_cos__'), isNotNull);
    expect(
      HighGeometryTheoryPages.pagesFor('H-GEO-65').join('\n').contains('부채꼴'),
      isTrue,
    );
    expect(
      HighGeometryTheoryPages.pagesFor('H-GEO-05').join('\n').contains('상호관계'),
      isTrue,
    );
  });

  test('trig Lv6-10 quizzes: 24 unique, no Hangul typed, MC graph right', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in ids) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      expect(ps.map((p) => p.question).toSet().length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final isMc = multipleChoiceOptionCount(p) != null;
        if (!isMc) {
          expect(coordPair.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        }
        if (p.geometryExtras == null) continue;
        if (isMc) {
          expect(geometryDiagramPrefersLeft(p, levelId: id), isFalse, reason: id);
          expect(geometryDiagramShowsOnRightTab(p, levelId: id), isTrue, reason: id);
        } else {
          expect(geometryDiagramPrefersLeft(p, levelId: id), isTrue, reason: id);
        }
      }
    }
    expect(gen.generate('H-GEO-65', 24).any((p) => p.question.contains('개수')), isTrue);
    expect(gen.generate('H-GEO-02', 24).any((p) => p.question.contains('호의 길이')), isTrue);
    expect(gen.generate('H-GEO-03', 24).any((p) => p.question.contains('넓이')), isTrue);
    expect(gen.generate('H-GEO-04', 24).any((p) => p.question.contains('2R') || p.question.contains('외접')), isTrue);
    expect(gen.generate('H-GEO-05', 24).any((p) => p.question.contains('120') || p.question.contains('cos')), isTrue);
  });
}
