import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_levels.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  test('실전학습소 중1 1단원 레벨 12개 · PE- 접두', () {
    expect(practicalExamSkillLevels.length, 12);
    expect(
      practicalExamSkillLevels.every((l) => l.id.startsWith('PE-')),
      isTrue,
    );
    expect(
      practicalExamSkillLevels.where((l) => l.id.startsWith('PE-PF-')).length,
      3,
    );
    expect(
      practicalExamSkillLevels.where((l) => l.id.startsWith('PE-GCD-')).length,
      3,
    );
    expect(
      practicalExamSkillLevels.where((l) => l.id.startsWith('PE-LCM-')).length,
      5,
    );
    expect(practicalExamSkillLevels.any((l) => l.id == 'PE-MIX-01'), isTrue);
  });

  test('각 유형 개념정리는 DualPane · 풀이 순서 · 습니다', () {
    for (final level in practicalExamSkillLevels) {
      expect(
        PracticalExamTheoryPages.hasTheory(level.id),
        isTrue,
        reason: level.id,
      );
      final pages = PracticalExamTheoryPages.pagesFor(level.id);
      expect(pages.length, greaterThanOrEqualTo(4), reason: level.id);
      for (final p in pages) {
        final pane = DualPaneText.tryParse(p);
        expect(pane, isNotNull, reason: level.id);
        expect(
          pane!.left.contains('한 줄') ||
              pane.left.contains('요점') ||
              pane.left.contains('순서') ||
              pane.left.contains('1단원 종합') ||
              pane.left.contains('①'),
          isTrue,
          reason: '${level.id} 요점',
        );
        expect(pane.right.length, greaterThan(20), reason: '${level.id} 설명');
      }
    }
  });

  test('각 유형 문항 생성 · 객관식 번호 답 · DualPane 해설', () {
    final gen = PracticalExamProblemGenerator(random: math.Random(1));
    for (final level in practicalExamSkillLevels) {
      final ps = gen.generate(level.id, 8);
      expect(ps.length, greaterThanOrEqualTo(2), reason: level.id);
      for (final p in ps) {
        expect(int.tryParse(p.answer), isNotNull, reason: p.question);
        expect(p.question.contains('(답: 번호만'), isTrue, reason: p.question);
        expect(
          DualPaneText.tryParse(p.explanation),
          isNotNull,
          reason: p.explanation,
        );
        expect(p.multipleChoiceGridLayout, isTrue);
      }
    }
  });
}
