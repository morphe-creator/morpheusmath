import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_topic_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingSound extends QuizSoundService {
  final events = <String>[];

  @override
  Future<void> playCorrect() async => events.add('correct');

  @override
  Future<void> playWrong() async => events.add('wrong');
}

const _landscape = Size(1200, 540);

Future<void> _openConceptQuiz(
  WidgetTester tester, {
  required bool effects,
  required QuizSoundService sound,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
  });
  final prefs = await SharedPreferences.getInstance();
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.binding.setSurfaceSize(_landscape);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundEffectsEnabledProvider.overrideWithBuild((ref, n) => effects),
        quizSoundServiceProvider.overrideWith((ref) => sound),
      ],
      child: const MaterialApp(home: EyTopicScreen(levelId: 'P-EY-01A-T')),
    ),
  );
  await tester.pump();
  final unit = MechEnergyCatalog.unitFor('P-EY-01A-T')!;
  final summary = find.byKey(ValueKey('ey-page-${unit.sections.length - 1}'));
  await tester.ensureVisible(summary);
  await tester.tap(summary);
  await tester.pump();
  for (var i = 1; i < unit.sections.last.turns.length; i++) {
    await tester.tap(find.byKey(const ValueKey('ey-next')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('ey-start-quiz')));
  await tester.pump();
}

Future<void> _answer(WidgetTester tester, int choice) async {
  await tester.tap(find.byKey(ValueKey('ey-choice-$choice')));
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('ey-quiz-primary')));
  await tester.pump();
}

void main() {
  testWidgets('역학과 에너지 문제도 정답음·오답음을 낸다', (tester) async {
    final sound = _RecordingSound();
    await _openConceptQuiz(tester, effects: true, sound: sound);
    final items = MechEnergyCatalog.unitFor('P-EY-01A-T')!.conceptItems;
    await _answer(tester, items[0].correctIndex);
    expect(sound.events, ['correct']);
    // 다음 문제로 넘어가 오답을 고른다.
    await tester.tap(find.byKey(const ValueKey('ey-quiz-primary')));
    await tester.pump();
    await _answer(tester, (items[1].correctIndex + 1) % items[1].choices.length);
    expect(sound.events, ['correct', 'wrong']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('효과음을 끄면 소리를 내지 않는다', (tester) async {
    final sound = _RecordingSound();
    await _openConceptQuiz(tester, effects: false, sound: sound);
    final items = MechEnergyCatalog.unitFor('P-EY-01A-T')!.conceptItems;
    await _answer(tester, items[0].correctIndex);
    expect(sound.events, isEmpty);
  });
}
