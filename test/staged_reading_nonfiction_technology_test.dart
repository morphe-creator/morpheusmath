import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/nonfiction_corner_hub_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_field_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_quiz_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const field = 'technology';

  group('비문학 기술 분야 카탈로그', () {
    test('기술 분야가 분야 목록에 등록되어 있다', () {
      expect(StagedReadingField.byId(field), StagedReadingField.technology);
      expect(StagedReadingField.technology.labelKo, '기술');
      expect(StagedReadingCatalog.fields, contains(StagedReadingField.technology));
    });

    test('기술 분야는 1~10단계를 예술·인물·사회과학과 같은 편수로 갖춘다', () {
      expect(StagedReadingCatalog.stagesFor(field), [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
      ]);
      const expectedPerStage = {
        1: 2, 2: 2, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 3, 9: 3, 10: 3,
      };
      for (final entry in expectedPerStage.entries) {
        expect(
          StagedReadingCatalog.regularUnits(field, entry.key).length,
          entry.value,
          reason: '${entry.key}단계',
        );
        for (final other in ['arts', 'people', 'social_science']) {
          expect(
            StagedReadingCatalog.regularUnits(field, entry.key).length,
            StagedReadingCatalog.regularUnits(other, entry.key).length,
            reason: '${entry.key}단계 $other 비교',
          );
        }
      }
      final units = StagedReadingCatalog.unitsFor(field: field);
      expect(units.length, 18);
      expect(
        units.fold<int>(0, (sum, u) => sum + u.questions.length),
        96,
      );
    });

    test('기술 분야 단원과 문항이 유효하고 정답 번호가 고르게 분포한다', () {
      final unitIds = <String>{};
      final questionIds = <String>{};
      final four = <int, int>{0: 0, 1: 0, 2: 0, 3: 0};
      final five = <int, int>{0: 0, 1: 0, 2: 0, 3: 0, 4: 0};

      for (final unit in StagedReadingCatalog.unitsFor(field: field)) {
        expect(unitIds.add(unit.id), isTrue, reason: unit.id);
        expect(unit.id, startsWith('SR-technology-S'));
        expect(unit.fieldLabelKo, '기술');
        expect(unit.title.trim(), isNotEmpty, reason: unit.id);
        expect(unit.storyParagraphs, isNotEmpty, reason: unit.id);
        expect(unit.frontHint, isNotEmpty, reason: unit.id);
        if (unit.stage < 8) {
          expect(unit.explainParagraphs, isNotEmpty, reason: unit.id);
          expect(unit.questions.length, 5, reason: unit.id);
        }
        final expectedChoices = unit.stage >= 8 ? 5 : 4;
        for (final q in unit.questions) {
          expect(questionIds.add(q.id), isTrue, reason: q.id);
          expect(q.prompt.trim(), isNotEmpty, reason: q.id);
          expect(q.choices.length, expectedChoices, reason: q.id);
          expect(q.choices.every((c) => c.trim().isNotEmpty), isTrue, reason: q.id);
          expect(q.choices.toSet().length, q.choices.length, reason: q.id);
          expect(q.answerIndex, inInclusiveRange(0, q.choices.length - 1), reason: q.id);
          expect(q.explanation.trim(), isNotEmpty, reason: q.id);
          expect(q.passageRef, 'story', reason: q.id);
          final bucket = expectedChoices == 4 ? four : five;
          bucket[q.answerIndex] = bucket[q.answerIndex]! + 1;
          for (final text in [q.prompt, q.explanation, ...q.choices]) {
            expect(text.contains('카드가'), isFalse, reason: q.id);
            expect(RegExp(r'\^[0-9A-Za-z]').hasMatch(text), isFalse, reason: q.id);
          }
        }
      }

      expect(four.values.reduce((a, b) => a + b), 45);
      expect(five.values.reduce((a, b) => a + b), 51);
      for (final count in four.values) {
        expect(count, inInclusiveRange(10, 13), reason: '4지선다 정답 분포 $four');
      }
      for (final count in five.values) {
        expect(count, inInclusiveRange(9, 12), reason: '5지선다 정답 분포 $five');
      }
    });

    test('기술 분야 단계 사이 이전 단원 연결이 이어진다', () {
      final first = StagedReadingCatalog.regularUnits(field, 1).first;
      expect(StagedReadingCatalog.previousOf(first), isNull);
      for (var stage = 2; stage <= 10; stage++) {
        final unit = StagedReadingCatalog.regularUnits(field, stage).first;
        final prev = StagedReadingCatalog.previousOf(unit);
        expect(prev, isNotNull, reason: unit.id);
        expect(prev!.field, field, reason: unit.id);
        expect(prev.stage, stage - 1, reason: unit.id);
      }
    });
  });

  group('비문학 기술 분야 화면', () {
    Future<void> pump(WidgetTester tester, Widget home) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.nonfictionTreeOwned: true,
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(home: home),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('초등·중등·고등 분야 선택 화면에 기술 분야가 보인다', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final track in [
        StagedReadingTrack.elementary,
        StagedReadingTrack.middle,
        StagedReadingTrack.high,
      ]) {
        await pump(tester, StagedReadingFieldScreen(track: track));
        final tile = find.byKey(const ValueKey('staged-reading-field-technology'));
        await tester.scrollUntilVisible(tile, 180);
        expect(tile, findsOneWidget, reason: track.id);
        expect(find.text('기술'), findsWidgets, reason: track.id);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('고등 비문학 허브에 기술 장문 카드가 보인다', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pump(tester, const NonfictionCornerHubScreen());
      final card = find.byKey(
        const ValueKey('nonfiction-hub-high-technology'),
      );
      await tester.scrollUntilVisible(card, 180);
      expect(card, findsOneWidget);
      expect(find.textContaining('8~10단계 실전 기술 장문 · 9편'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('기술 분야 고등 장문 문제 화면이 ⑤까지 렌더링된다', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pump(
        tester,
        const StagedReadingQuizScreen(
          fieldId: 'technology',
          unitId: 'SR-technology-S10-03',
        ),
      );
      expect(find.textContaining('⑤'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
