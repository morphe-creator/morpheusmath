// 중등 과학(새 23단원) ↔ 입학진단평가 · 대결실 연결.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_science_selection.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/integration/mid_sci_v2_duel_bank.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

void main() {
  group('문항 은행', () {
    test('마크업 → 글자, 분수는 글자로 옮기지 않는다', () {
      expect(
        sciPlain(r'**물** $H_2O$ · $10^{3}$ $\times$ 2'),
        '물 H₂O · 10³ × 2',
      );
      expect(sciPlain(r'$\frac{1}{2}$'), isNull);
    });

    test('단원마다 글자 문항이 충분하고 형식이 바르다', () {
      for (var i = 0; i < allUnits.length; i++) {
        final all = sciQuizItemsOf(i);
        final duel = sciQuizItemsOf(i, withPassage: false);
        expect(duel.length, greaterThanOrEqualTo(6), reason: allUnits[i].title);
        final ids = <String>{};
        for (final q in all) {
          expect(ids.add(q.id), isTrue, reason: q.id);
          expect(q.correct, inInclusiveRange(0, q.choices.length - 1));
          expect(q.choices.toSet().length, q.choices.length, reason: q.id);
          for (final s in [
            q.question,
            q.explain,
            q.passage ?? '',
            ...q.choices,
          ]) {
            expect(
              s.contains('**') || s.contains(r'$') || s.contains(r'\'),
              isFalse,
              reason: '${q.id}: $s',
            );
          }
        }
      }
    });
  });

  group('입학진단평가 과학', () {
    test('중등과 고등 공통 기초만 열린다 · 12문항 8분', () {
      for (final band in EntranceBand.values) {
        final spec = entranceSpecFor(EntranceSubject.science, band);
        expect(spec, isNotNull);
        expect(spec!.questionCount, 12);
        expect(spec.minutes, 8);
        expect(spec.areaCounts, {EntranceArea.science: 12});
        expect(EntranceSubject.science.isComingSoonFor(band), isFalse);
      }
      // 중등 사회①·②가 연결되어 사회도 중등에서 열린다(초등·고등은 준비 중).
      expect(
        EntranceSubject.social.isComingSoonFor(EntranceBand.middle),
        isFalse,
      );
      expect(
        EntranceSubject.social.isComingSoonFor(EntranceBand.high),
        isFalse,
      );
      expect(EntranceArea.science.labelKo, '과학');
    });

    test('학년별 단원 범위에서 단원마다 고르게 12문항', () {
      for (final (grade, range) in [
        (LearnerGradeChoice.m1, (0, 7)),
        (LearnerGradeChoice.m2, (7, 15)),
        (LearnerGradeChoice.m3, (15, 23)),
      ]) {
        final items = selectEntranceScienceItems(
          grade: grade,
          questionCount: 12,
          random: Random(3),
        );
        expect(items.length, 12, reason: grade.name);
        final units = items.map((e) => sciUnitIndexOf(e.levelId)!).toSet();
        expect(
          units.every((u) => u >= range.$1 && u < range.$2),
          isTrue,
          reason: '$units',
        );
        expect(units.length, range.$2 - range.$1, reason: '모든 단원에서 한 문항 이상');
        for (final it in items) {
          expect(it.area, EntranceArea.science);
          expect(it.openId, it.levelId);
          expect(it.correctIndex, inInclusiveRange(0, it.choices.length - 1));
        }
      }
      final high = entranceSciencePool(LearnerGradeChoice.h1);
      expect(high, isNotEmpty);
      expect(high.map((item) => item.levelId).toSet(), hasLength(44));
      expect(high.every((item) => item.levelId.startsWith('SCI')), isTrue);
      expect(entranceSciencePool(LearnerGradeChoice.e5), isNotEmpty);
    });

    test('표 자료 문항은 지문 칸에 표를 글로 싣는다', () {
      final withPassage = entranceSciencePool(
        LearnerGradeChoice.m2,
      ).where((e) => e.passage != null).toList();
      expect(withPassage, isNotEmpty);
      expect(withPassage.first.passage, contains('|'));
    });
  });

  group('대결실 과학', () {
    test('과학 나무는 개정 중등과 고등 과목만 새 범위로 제공', () {
      final tree = DuelStageTrees.scienceTree();
      final tail = tree.take(3).toList();
      expect(
        [for (final z in tail) z.id],
        [
          for (final g in [1, 2, 3]) MidSciV2DuelBank.zoneId(g),
        ],
      );
      expect([for (final z in tail) z.children.length], [7, 8, 8]);
      final highByCourse = {
        for (final node in tree.skip(3)) node.titleKo: node.children.length,
      };
      // Earlier core courses keep the same units. Other registered courses
      // can grow independently, without rearranging the middle-school tree.
      const core = {'통합과학1': 25, '통합과학2': 19, '물리학': 18, '화학': 15};
      for (final entry in core.entries) {
        expect(highByCourse[entry.key], entry.value, reason: entry.key);
      }
      expect(
        highByCourse.keys,
        containsAll([
          '생명과학',
          '지구과학',
          '역학과 에너지',
          '전자기와 양자',
          '물질과 에너지',
          '화학 반응의 세계',
          '세포와 물질대사',
          '생물의 유전',
          '지구시스템과학',
        ]),
      );
      for (final z in tail) {
        final titles = [for (final c in z.children) c.titleKo];
        expect(titles.toSet().length, titles.length);
        for (final c in z.children) {
          expect(
            DuelQuestionFactory.scienceItemsFor(c.id),
            isNotEmpty,
            reason: c.id,
          );
        }
      }
    });

    test('대결 문항: 씨앗이 같으면 같고, 보기 안에 정답, 중복 없음', () {
      final ids = [for (final i in sciUnitsOfGrade(2)) sciUnitId(i)];
      final a = DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: ids,
        count: 20,
        seed: 7,
      );
      final b = DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: ids,
        count: 20,
        seed: 7,
      );
      expect(a.length, 20);
      expect([for (final q in a) q.toMap()], [for (final q in b) q.toMap()]);
      expect(a.map((q) => q.id).toSet().length, a.length);
      for (final q in a) {
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        expect(q.id.startsWith('mid_sci_v2_u'), isTrue);
      }
      final counts = List<int>.filled(6, 0);
      final many = DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: [for (var i = 0; i < 23; i++) sciUnitId(i)],
        count: 200,
        seed: 9,
      );
      for (final q in many) {
        counts[q.correctIndex]++;
      }
      expect(counts.first / many.length, lessThan(0.45), reason: '$counts');
    });
  });
}
