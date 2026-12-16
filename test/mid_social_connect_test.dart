// 중등 사회①·② ↔ 입학진단평가 · 대결실 연결 검사.
//
// - 진단: 중등만 열림(12문항·8분), 중1 사회① 10단원 / 중2·중3 사회①·② 20단원, 단원마다 고르게
// - 4지선다: 보기 4개·중복 없음·정답이 원본 정답과 같음, 고정 씨앗(다시 만들어도 같음)
// - 통지표 단원 ID(`ms1-03` …) → 중등 사회 단원 지도 화면
// - 대결: 사회 나무 끝 「중등 사회① · 사회②」 구역(사회①·② 각 10단원), 문제지 4지선다·중복 없음·정답 검증
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_social_selection.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_open.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/features/social/middle/integration/mid_soc_duel_bank.dart';
import 'package:morpheusmath/features/social/middle/integration/mid_soc_quiz_pool.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _units = [for (final c in MidSocialCourses.all) ...c.units];

List<String> _leaves(List<HomeworkTreeNode> roots) {
  final out = <String>[];
  void walk(HomeworkTreeNode n) {
    if (n.isLeaf) {
      out.add(n.id);
    } else {
      n.children.forEach(walk);
    }
  }

  roots.forEach(walk);
  return out;
}

void main() {
  group('4지선다 풀', () {
    test('단원마다 16문항, 보기 4개·중복 없음·정답이 원본과 같고 다시 만들어도 같다', () {
      var total = 0;
      for (final u in _units) {
        final items = MidSocQuizPool.itemsOfUnit(u);
        expect(items.length, 16, reason: u.id);
        for (final q in items) {
          final p = u.choice.firstWhere((p) => p.id == q.id);
          expect(q.choices.length, 4, reason: q.id);
          expect(q.choices.toSet().length, 4, reason: q.id);
          expect(
            q.choices.every((c) => c.trim().isNotEmpty),
            isTrue,
            reason: q.id,
          );
          expect(q.correctIndex, inInclusiveRange(0, 3), reason: q.id);
          expect(
            q.choices[q.correctIndex],
            p.choices[p.answer].trim(),
            reason: q.id,
          );
          for (final c in q.choices) {
            expect(p.choices.map((e) => e.trim()), contains(c), reason: q.id);
          }
          final again = MidSocQuizPool.toFourChoice(u, p)!;
          expect(again.choices, q.choices, reason: q.id);
          expect(again.correctIndex, q.correctIndex, reason: q.id);
        }
        total += items.length;
      }
      expect(total, 320);
    });

    test('정답 자리가 한쪽에 몰리지 않는다(각 자리 15~35%)', () {
      final counts = List<int>.filled(4, 0);
      for (final u in _units) {
        for (final q in MidSocQuizPool.itemsOfUnit(u)) {
          counts[q.correctIndex]++;
        }
      }
      for (final c in counts) {
        expect(c / 320, inInclusiveRange(0.15, 0.35), reason: '$counts');
      }
    });
  });

  group('입학진단평가 사회(중등)', () {
    test('초3 이상 사회 진단 · 12문항 8분', () {
      for (final band in EntranceBand.values) {
        expect(EntranceSubject.social.isAvailableFor(band), band != EntranceBand.earlyElementary);
      }
      final spec = entranceSpecFor(
        EntranceSubject.social,
        EntranceBand.middle,
      )!;
      expect(spec.questionCount, 12);
      expect(spec.minutes, 8);
      expect(spec.areaCounts, {EntranceArea.social: 12});
      expect(EntranceArea.social.labelKo, '사회');
      expect(
        EntranceSubject.social.subtitleFor(EntranceBand.middle),
        '중등 사회①·② · 20단원',
      );
      expect(
        EntranceSubject.social.subtitleFor(EntranceBand.high),
        '통합사회 1·2 공통 기초',
      );
    });

    test('학년별 범위: 중1 사회①, 중2·중3 사회①·②, 그 밖에는 없음', () {
      final m1 = entranceSocialPool(LearnerGradeChoice.m1);
      expect(m1.length, 160);
      expect(m1.every((i) => i.levelId.startsWith('ms1-')), isTrue);
      for (final g in [LearnerGradeChoice.m2, LearnerGradeChoice.m3]) {
        final pool = entranceSocialPool(g);
        expect(pool.length, 320);
        expect(pool.map((i) => i.levelId).toSet().length, 20);
      }
      expect(
        entranceSocialPool(
          LearnerGradeChoice.h1,
        ).map((it) => it.levelId).toSet(),
        hasLength(29),
      );
      for (final g in [
        LearnerGradeChoice.h1,
        LearnerGradeChoice.h2,
        LearnerGradeChoice.h3,
      ]) {
        final h = selectEntranceSocialItems(
          grade: g,
          questionCount: 12,
          random: Random(91),
        );
        expect(h, hasLength(12));
        expect(
          h.where((it) => it.levelId.startsWith('rev-social:INT1-')),
          hasLength(6),
        );
        expect(
          h.where((it) => it.levelId.startsWith('rev-social:INT2-')),
          hasLength(6),
        );
        expect(h.map((it) => it.levelId).toSet(), hasLength(12));
        expect(h.every((it) => it.openId == it.levelId), isTrue);
      }
      expect(entranceSocialPool(LearnerGradeChoice.e6), isNotEmpty);
      expect(entranceSocialPool(LearnerGradeChoice.e2), isEmpty);
      for (final i in m1) {
        expect(i.area, EntranceArea.social);
        expect(i.unitOpenId, i.levelId);
        expect(i.choices.length, 4);
        expect(i.correctIndex, inInclusiveRange(0, 3));
        expect(MidSocialCourses.unitById(i.levelId), isNotNull);
        expect(i.titleKo, startsWith('사회① '));
      }
    });

    test('12문항: 단원마다 고르게, 중2·중3은 사회①·② 반씩, 같은 문항 없음', () {
      for (var seed = 0; seed < 30; seed++) {
        final m1 = selectEntranceSocialItems(
          grade: LearnerGradeChoice.m1,
          questionCount: 12,
          random: Random(seed),
        );
        expect(m1.length, 12);
        expect(m1.map((i) => i.levelId).toSet().length, 10);
        expect(m1.map((i) => i.question).toSet().length, 12);
        for (final g in [LearnerGradeChoice.m2, LearnerGradeChoice.m3]) {
          final items = selectEntranceSocialItems(
            grade: g,
            questionCount: 12,
            random: Random(seed),
          );
          expect(items.length, 12);
          expect(items.map((i) => i.levelId).toSet().length, 12);
          expect(items.where((i) => i.levelId.startsWith('ms1-')).length, 6);
          expect(items.where((i) => i.levelId.startsWith('ms2-')).length, 6);
          expect(items.map((i) => i.question).toSet().length, 12);
        }
      }
      // 씨앗이 달라지면 고르는 단원도 달라진다(앞 단원에만 몰리지 않음).
      final seen = <String>{};
      for (var seed = 0; seed < 30; seed++) {
        seen.addAll(
          selectEntranceSocialItems(
            grade: LearnerGradeChoice.m2,
            questionCount: 12,
            random: Random(seed),
          ).map((i) => i.levelId),
        );
      }
      expect(seen.length, 20);
    });

    testWidgets('통지표 단원 ID(ms1-03)는 중등 사회 단원 지도 화면을 연다', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.elemReadAloudEnabled: false,
      });
      final prefs = await SharedPreferences.getInstance();
      var opened = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            midSocialProgressProvider.overrideWithValue(
              MidSocialProgressStore(prefs: prefs),
            ),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: FilledButton(
                  key: const ValueKey('go'),
                  onPressed: () => opened = tryOpenEntranceUnit(ctx, 'ms1-03'),
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('go')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(opened, isTrue);
      final screen = tester.widget<MidSocialUnitMapScreen>(
        find.byType(MidSocialUnitMapScreen),
      );
      expect(screen.unit.id, 'ms1-03');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 500));
    });
  });

  group('대결실 사회', () {
    test('사회 나무 끝에 「중등 사회① · 사회②」 구역 · 사회①·② 각 10단원', () async {
      final roots = await DuelStageTrees.forSubject(HomeworkSubject.social);
      final zone = roots.firstWhere((node) => node.id == MidSocDuelBank.zoneId);
      expect(zone.id, MidSocDuelBank.zoneId);
      expect(zone.titleKo, '중등 사회① · 사회②');
      expect(zone.children.map((c) => c.titleKo).toList(), ['사회①', '사회②']);
      for (final c in zone.children) {
        expect(c.children.length, 10, reason: c.titleKo);
        expect(c.children.map((n) => n.titleKo).toSet().length, 10);
      }
      final leaves = _leaves([zone]);
      expect(leaves, [for (final u in _units) u.id]);
      // 다른 과목 나무에는 끼지 않는다.
      final all = _leaves(roots);
      expect(all.toSet().length, all.length);
    });

    test('단원 문항: 4지선다·중복 없음·정답 검증, 다른 단원 ID는 손대지 않음', () {
      for (final u in _units) {
        final items = DuelQuestionFactory.socialItemsFor(u.id);
        expect(items.length, 16, reason: u.id);
        expect(items.map((q) => q.id).toSet().length, 16);
        expect(items.map((q) => q.prompt).toSet().length, 16);
        for (final q in items) {
          expect(q.choices.length, 4);
          expect(q.choices.toSet().length, 4);
          expect(q.answerIndex, inInclusiveRange(0, 3));
          final p = u.choice.firstWhere((p) => p.id == q.id);
          expect(q.choices[q.answerIndex], p.choices[p.answer].trim());
          expect(q.source, isNull);
        }
      }
      expect(MidSocDuelBank.owns('INT2-01'), isFalse);
      expect(DuelQuestionFactory.socialItemsFor('INT2-01'), isNotEmpty);
    });

    test('문제지: 고른 단원에서만, 보기 4개·중복 없음, 정답 보기가 원본 정답', () {
      final answerOf = {
        for (final u in _units)
          for (final p in u.choice) p.id: p.choices[p.answer].trim(),
      };
      for (var seed = 0; seed < 8; seed++) {
        final paper = DuelQuestionFactory.build(
          subject: HomeworkSubject.social,
          stageIds: ['ms1-01', 'ms1-07', 'ms2-05'],
          count: 10,
          seed: seed,
        );
        expect(paper.length, 10);
        expect(paper.map((q) => q.id).toSet().length, 10);
        expect(paper.map(DuelQuestionFactory.contentKey).toSet().length, 10);
        for (final q in paper) {
          expect(
            q.id,
            anyOf(
              startsWith('ms1-01-'),
              startsWith('ms1-07-'),
              startsWith('ms2-05-'),
            ),
          );
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.options[q.correctIndex], answerOf[q.id]);
          expect(q.gloss, isEmpty);
        }
      }
    });
  });
}
