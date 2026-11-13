import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';

class _RecordingSound extends QuizSoundService {
  final events = <String>[];

  @override
  Future<void> playCorrect() async {
    events.add('correct');
  }

  @override
  Future<void> playWrong() async {
    events.add('wrong');
  }
}

Future<void> _pumpQuiz(
  WidgetTester tester, {
  required bool effects,
  required QuizSoundService sound,
}) async {
  final router = GoRouter(
    initialLocation: '/quiz?unit=INT2-01&layer=concept',
    routes: [
      GoRoute(
        path: '/quiz',
        builder: (_, state) => SocialIntegratedQuizScreen(
          unitId: state.uri.queryParameters['unit'] ?? '',
          layerName: state.uri.queryParameters['layer'] ?? '',
          assessmentId: state.uri.queryParameters['assessment'],
          assessmentUnits: state.uri.queryParameters['units'] ?? '',
          assessmentCount:
              int.tryParse(state.uri.queryParameters['count'] ?? '') ?? 0,
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        soundEffectsEnabledProvider.overrideWithBuild(
          (ref, notifier) => effects,
        ),
        quizSoundServiceProvider.overrideWith((ref) => sound),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('맞히면 정답음, 틀리면 오답음이 난다', (tester) async {
    final sound = _RecordingSound();
    addTearDown(sound.dispose);

    await _pumpQuiz(tester, effects: true, sound: sound);
    await tester.tap(find.text('X'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(sound.events, ['correct']);

    await _pumpQuiz(tester, effects: true, sound: sound);
    await tester.tap(find.text('O'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(sound.events, ['correct', 'wrong']);
  });

  testWidgets('효과음이 꺼져 있으면 정답음과 오답음을 내지 않는다', (tester) async {
    final sound = _RecordingSound();
    addTearDown(sound.dispose);

    await _pumpQuiz(tester, effects: false, sound: sound);
    await tester.tap(find.text('X'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(sound.events, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
