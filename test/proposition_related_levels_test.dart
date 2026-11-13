import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/proposition_related_levels.dart';

void main() {
  group('명제 계산 도움 바로가기', () {
    test('대상 레벨 ID가 스킬·개념에 존재한다', () {
      for (final id in PropositionRelatedLevels.allTargetIds) {
        expect(findSkillLevel(id), isNotNull, reason: id);
        expect(
          MathTheoryPagesCatalog.hasTheory(id),
          isTrue,
          reason: 'theory $id',
        );
        expect(
          MathTheoryPagesCatalog.pagesFor(id),
          isNotEmpty,
          reason: 'pages $id',
        );
      }
    });

    test('관련 PROP 화면에 칩 목록이 비어 있지 않다', () {
      for (final id in PropositionRelatedLevels.targetPropIds) {
        expect(
          PropositionRelatedLevels.forPropLevel(id),
          isNotEmpty,
          reason: id,
        );
        expect(PropositionRelatedLevels.showsChips(id), isTrue);
      }
      expect(PropositionRelatedLevels.showsChips('H-PROP-01'), isFalse);
    });
  });

  group('H-PROP-05 범위 유형 다양성', () {
    test('세트에서 모듈이 고르고 같은 정답 번호 3연속이 없다', () {
      final g = HighSetPropositionGenerator(random: Random(42));
      final problems = g.generate('H-PROP-05', 12);
      expect(problems.length, 12);

      final answers = <int>[];
      for (final p in problems) {
        if (p.isOxQuiz) continue;
        final a = int.tryParse(p.answer);
        expect(a, isNotNull, reason: p.question);
        expect(a! >= 1 && a <= 4, isTrue);
        answers.add(a);
      }
      expect(answers, isNotEmpty);
      for (var i = 0; i + 2 < answers.length; i++) {
        expect(
          answers[i] == answers[i + 1] && answers[i + 1] == answers[i + 2],
          isFalse,
          reason: '3연속 ${answers.sublist(i, i + 3)}',
        );
      }

      // 새 유형 발문이 섞여 나오는지(시드 고정 시 확률적으로 포함)
      final joined = problems.map((p) => p.question).join('\n');
      final hasRange = joined.contains('이면') &&
          (joined.contains('|x') || joined.contains('(x'));
      expect(hasRange, isTrue, reason: '범위·절댓값/이차 유형이 보여야 함');
    });
  });

  group('H-PROP-09·10 생성', () {
    test('심화·모의가 문항을 만든다', () {
      final g = HighSetPropositionGenerator(random: Random(7));
      for (final id in ['H-PROP-09', 'H-PROP-10']) {
        final ps = g.generate(id, 8);
        expect(ps.length, 8, reason: id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });
  });
}
