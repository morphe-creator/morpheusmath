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
    'H-GEO-01',
    'H-GEO-61',
    'H-GEO-62',
    'H-GEO-63',
    'H-GEO-64',
  ];

  test('trig Lv1-5 theory: DualPane, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-01'), 1);
    expect(highGeometryDisplayLevel('H-GEO-61'), 2);
    expect(highGeometryDisplayLevel('H-GEO-62'), 3);
    expect(highGeometryDisplayLevel('H-GEO-63'), 4);
    expect(highGeometryDisplayLevel('H-GEO-64'), 5);
    expect(findSkillLevel('H-GEO-01')!.titleKo, contains('Lv1'));
    expect(findSkillLevel('H-GEO-61')!.titleKo, contains('Lv2'));
    expect(findSkillLevel('H-GEO-64')!.titleKo, contains('Lv5'));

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
    expect(
      HighGeometryTheoryPages.pagesFor('H-GEO-01').join('\n').contains('일반각'),
      isTrue,
    );
    expect(HighTrigTheory.extrasFor('__DIAGRAM:htrig01_pi__'), isNotNull);
    expect(HighTrigTheory.extrasFor('__DIAGRAM:htrig61_co__'), isNotNull);
    expect(HighTrigTheory.extrasFor('__DIAGRAM:htrig64_opp__'), isNotNull);
    expect(
      HighGeometryTheoryPages.pagesFor('H-GEO-63').join('\n').contains('120°'),
      isTrue,
    );
    expect(
      HighGeometryTheoryPages.pagesFor('H-GEO-63').join('\n').contains('유형5'),
      isTrue,
    );
  });

  test('trig Lv1-5 quizzes: 24 unique, no Hangul/coord typed, MC graph right', () {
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
    expect(gen.generate('H-GEO-01', 24).any((p) => p.question.contains('라디안')), isTrue);
    expect(gen.generate('H-GEO-61', 24).any((p) => p.question.contains('α')), isTrue);
    expect(gen.generate('H-GEO-62', 24).any((p) => p.question.contains('Q') || p.question.contains('축')), isTrue);
  });
}
