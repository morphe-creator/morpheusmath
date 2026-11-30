import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_quiz_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingSound extends QuizSoundService {
  final events = <String>[];

  @override
  Future<void> playCorrect() async => events.add('correct');

  @override
  Future<void> playWrong() async => events.add('wrong');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpQuiz(
    WidgetTester tester, {
    required String unitId,
    required QuizSoundService sound,
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
      StorageKeys.soundEffectsEnabled: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final unit = StagedReadingCatalog.byId(unitId)!;
    await StagedReadingPlacementStore.savePlacement(
      prefs,
      StagedReadingPlacement(
        field: unit.field,
        startStage: unit.stage,
        pace: StagedReadingPace.steady,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        key: ValueKey('scope-$unitId'),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => true,
          ),
          quizSoundServiceProvider.overrideWith((ref) => sound),
        ],
        child: MaterialApp(
          home: StagedReadingQuizScreen(
            key: ValueKey(unitId),
            fieldId: 'philosophy',
            unitId: unitId,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  Finder choiceContaining(WidgetTester tester, String text) {
    for (var index = 0; index < 4; index++) {
      final finder = find.byKey(ValueKey('staged-reading-choice-0-$index'));
      final chip = tester.widget<ChoiceChip>(finder);
      final label = chip.label as SizedBox;
      final child = label.child! as Text;
      if ((child.data ?? '').contains(text)) return finder;
    }
    throw StateError('선택지에서 찾지 못함: $text');
  }

  List<String> displayedChoices(WidgetTester tester) {
    return [
      for (var index = 0; index < 4; index++)
        () {
          final chip = tester.widget<ChoiceChip>(
            find.byKey(ValueKey('staged-reading-choice-0-$index')),
          );
          final label = chip.label as SizedBox;
          final text = (label.child! as Text).data ?? '';
          return text.replaceFirst(RegExp(r'^\S+\s+'), '');
        }(),
    ];
  }

  testWidgets('초등·중등 정답은 효과음과 동그라미를 한 번 표시한다', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final unitId in const ['SR-philosophy-S1-01', 'SR-philosophy-S6-01']) {
      final sound = _RecordingSound();
      addTearDown(sound.dispose);
      await pumpQuiz(tester, unitId: unitId, sound: sound);
      final unit = StagedReadingCatalog.byId(unitId)!;
      final shown = displayedChoices(tester).toSet();
      final question = unit.questions.firstWhere(
        (question) => question.choices.toSet().containsAll(shown),
      );
      final answer = question.choices[question.answerIndex];
      final choice = choiceContaining(tester, answer);

      await tester.tap(choice);
      await tester.pump();

      expect(sound.events, ['correct']);
      expect(
        find.byKey(const ValueKey('staged-reading-correct-circle-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('staged-reading-wrong-star-0')),
        findsNothing,
      );

      await tester.tap(choice, warnIfMissed: false);
      await tester.pump();
      expect(sound.events, ['correct']);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('초등·중등 오답은 효과음과 별 애니메이션을 한 번 표시한다', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final unitId in const ['SR-philosophy-S1-01', 'SR-philosophy-S6-01']) {
      final sound = _RecordingSound();
      addTearDown(sound.dispose);
      await pumpQuiz(tester, unitId: unitId, sound: sound);
      final unit = StagedReadingCatalog.byId(unitId)!;
      final shown = displayedChoices(tester).toSet();
      final question = unit.questions.firstWhere(
        (question) => question.choices.toSet().containsAll(shown),
      );
      final answer = question.choices[question.answerIndex];
      final wrong = question.choices.firstWhere((choice) => choice != answer);
      final choice = choiceContaining(tester, wrong);

      await tester.tap(choice);
      await tester.pump();

      expect(sound.events, ['wrong']);
      expect(
        find.byKey(const ValueKey('staged-reading-wrong-star-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('staged-reading-correct-circle-0')),
        findsNothing,
      );

      await tester.tap(choice, warnIfMissed: false);
      await tester.pump();
      expect(sound.events, ['wrong']);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('결과창의 다시 풀기와 다음으로는 같은 행이다', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final sound = _RecordingSound();
    addTearDown(sound.dispose);
    const unitId = 'SR-philosophy-S1-01';
    await pumpQuiz(tester, unitId: unitId, sound: sound);
    final questionCount = StagedReadingCatalog.byId(unitId)!.questions.length;

    for (var index = 0; index < questionCount; index++) {
      await tester.tap(find.byKey(ValueKey('staged-reading-choice-$index-0')));
      await tester.pump();
      await tester.tap(find.byKey(ValueKey('staged-reading-quiz-next-$index')));
      await tester.pumpAndSettle();
    }

    final retry = find.byKey(
      const ValueKey('staged-reading-result-retry-SR-philosophy-S1-01'),
    );
    final next = find.byKey(
      const ValueKey('staged-reading-result-continue-SR-philosophy-S1-01'),
    );
    await tester.scrollUntilVisible(retry, 300);
    await tester.pumpAndSettle();

    final retryRect = tester.getRect(retry);
    final nextRect = tester.getRect(next);
    expect((retryRect.center.dy - nextRect.center.dy).abs(), lessThan(1));
    expect(retryRect.right, lessThan(nextRect.left));
    expect(find.text('다시 풀기'), findsOneWidget);
    expect(find.text('다음으로'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
