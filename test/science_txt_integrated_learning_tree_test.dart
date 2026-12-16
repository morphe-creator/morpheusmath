import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

void main() {
  test(
    'all 44 revised integrated science units retain coarse purchase keys',
    () {
      for (final (grade, count, ownedGroups) in [(1, 25, 6), (2, 19, 5)]) {
        final legacy = LearningPassSubjects.highIntegratedScience(grade);
        expect(legacy.unitIds.length, ownedGroups);
        final actual = {
          for (var n = 1; n <= count; n++)
            integratedSciencePassUnitOf(
              'SCI$grade-${n.toString().padLeft(2, '0')}',
            ),
        };
        expect(actual, legacy.unitIds.toSet());
      }
      expect(integratedSciencePassUnitOf('SCI1-17'), 'high_is_c1_u05');
      expect(integratedSciencePassUnitOf('SCI1-20'), 'high_is_c1_u04');
      expect(integratedSciencePassUnitOf('SCI2-02'), 'high_is_c2_u02');
      expect(integratedSciencePassUnitOf('SCI2-04'), 'high_is_c2_u01');
      expect(integratedSciencePassUnitOf('SCI2-20'), isNull);
    },
  );

  test('worksheet preserves authored bank key, difficulty, and material', () {
    const plan = ElemLessonPlan(
      unitId: 'SCI2-12',
      treeId: 'tree',
      title: '기후 변화',
      steps: [
        ElemConceptStep(
          title: '근거 찾기',
          beats: [ElemStepBeat(speech: '같은 기간의 관측 자료를 비교해요.')],
        ),
      ],
    );
    final spec = integratedScienceWorksheet(
      plan,
      grade: 2,
      recap: '기후와 날씨를 구분해요.',
      infographic: null,
      pools: [
        (
          WorksheetDifficulty.easy,
          '자료해석',
          [
            AssessmentItem(
              id: 'SCI2-12-D01',
              prompt: '자료의 변화는?',
              explanation: '표의 처음과 나중 시기를 비교해요.',
              options: const ['가', '나', '다', '라', '마'],
              correctOption: 2,
              material: (_) => const Text('관측 표'),
            ),
            const AssessmentItem(id: 'ox', prompt: 'OX', explanation: '해설'),
          ],
        ),
      ],
    );
    expect(spec.id, plan.unitId);
    expect(spec.summary.single, isA<ConceptParagraph>());
    expect(spec.explanation.whereType<ConceptDialogue>(), isNotEmpty);
    expect(spec.sources.single.capacity, 1);
    final item = spec.sources.single.problemAt(0);
    expect(item.dedupeKey, 'SCI2-12-D01');
    expect(item.answerIndex, 2);
    expect(item.difficulty, WorksheetDifficulty.easy);
    expect(item.materials.single, isA<MaterialFigure>());
  });
}
