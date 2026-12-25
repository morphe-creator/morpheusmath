import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/nonfiction_corner_hub_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_field_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_quiz_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('비문학 확장 원고 카탈로그 무결성', () {
    test('전체 단원·문항 ID 중복이 없고 필수 필드가 유효하다', () {
      final unitIds = <String>{};
      final questionIds = <String>{};

      for (final unit in StagedReadingCatalog.allUnits) {
        expect(unitIds.add(unit.id), isTrue, reason: '중복 unitId: ${unit.id}');
        expect(unit.title.trim(), isNotEmpty, reason: unit.id);
        expect(unit.questions, isNotEmpty, reason: unit.id);
        if (!unit.isExam) {
          expect(unit.storyParagraphs, isNotEmpty, reason: unit.id);
        }

        final expectedChoices = unit.stage >= 8 ? 5 : 4;
        for (final q in unit.questions) {
          expect(
            questionIds.add(q.id),
            isTrue,
            reason: '중복 questionId: ${q.id}',
          );
          expect(q.prompt.trim(), isNotEmpty, reason: q.id);
          expect(q.choices.length, expectedChoices, reason: q.id);
          expect(
            q.choices.every((c) => c.trim().isNotEmpty),
            isTrue,
            reason: q.id,
          );
          expect(
            q.answerIndex,
            inInclusiveRange(0, q.choices.length - 1),
            reason: q.id,
          );
          expect(q.explanation.trim(), isNotEmpty, reason: q.id);
        }
      }
    });

    test('분야별·단계별 단원 수와 고등 장문 45편(257문항)이 정확하다', () {
      expect(
        StagedReadingCatalog.unitsFor(field: 'philosophy').length,
        98,
      );
      expect(StagedReadingCatalog.unitsFor(field: 'science').length, 25);
      expect(StagedReadingCatalog.unitsFor(field: 'people').length, 18);
      expect(StagedReadingCatalog.unitsFor(field: 'arts').length, 18);
      expect(
        StagedReadingCatalog.unitsFor(field: 'social_science').length,
        18,
      );
      expect(StagedReadingCatalog.unitsFor(field: 'technology').length, 18);

      for (final field in [
        'science',
        'people',
        'arts',
        'social_science',
        'technology',
      ]) {
        expect(
          StagedReadingCatalog.stagesFor(field),
          [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
          reason: field,
        );
      }

      final highUnits = StagedReadingCatalog.allUnits
          .where((u) => StagedReadingTrack.high.containsStage(u.stage))
          .toList();
      expect(highUnits.length, 45);
      final highQuestions = highUnits.fold<int>(
        0,
        (sum, u) => sum + u.questions.length,
      );
      expect(highQuestions, 257);
      expect(StagedReadingCatalog.byId('SR-science-S5-01'), isNotNull);
    });
  });

  group('비문학 확장 UI 연결', () {
    testWidgets('고등 비문학 허브에 철학 계보와 5개 분야 장문 카드가 가로모드에서 정상 표시된다', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: NonfictionCornerHubScreen()),
        ),
      );
      expect(
        find.byKey(const ValueKey('nonfiction-hub-lineage')),
        findsOneWidget,
      );
      for (final field in [
        'science',
        'social_science',
        'arts',
        'people',
        'technology',
      ]) {
        expect(
          find.byKey(ValueKey('nonfiction-hub-high-$field')),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('중등은 6개 분야, 고등은 5개 분야를 표시한다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: StagedReadingFieldScreen(track: StagedReadingTrack.middle),
          ),
        ),
      );
      for (final field in [
        'philosophy',
        'science',
        'people',
        'arts',
        'social_science',
        'technology',
      ]) {
        final tile = find.byKey(ValueKey('staged-reading-field-$field'));
        await tester.scrollUntilVisible(tile, 180);
        expect(tile, findsOneWidget);
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: StagedReadingFieldScreen(track: StagedReadingTrack.high),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('staged-reading-field-philosophy')),
        findsNothing,
      );
      for (final field in [
        'science',
        'people',
        'arts',
        'social_science',
        'technology',
      ]) {
        final tile = find.byKey(ValueKey('staged-reading-field-$field'));
        await tester.scrollUntilVisible(tile, 180);
        expect(tile, findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('고등 장문 5지선다 문제 화면이 오류 없이 ⑤까지 렌더링된다', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        StorageKeys.nonfictionTreeOwned: true,
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: StagedReadingQuizScreen(
              fieldId: 'arts',
              unitId: 'SR-arts-S10-01',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('⑤'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
