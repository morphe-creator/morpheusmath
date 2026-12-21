import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/domain/word_speaking_items.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_theme_launch_dialog.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speaking_test_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

const word = WordEntry(en: 'apple', ko: '사과');

class FakeSpeech implements WordSpeechInput {
  FakeSpeech({this.ready = true});
  final bool ready;
  int starts = 0;
  int cancels = 0;
  void Function(String, bool)? report;
  void Function(String)? error;

  @override
  Future<bool> prepare(void Function(String) onError) async {
    error = onError;
    return ready;
  }

  @override
  Future<void> start(void Function(String, bool) onResult) async {
    starts++;
    report = onResult;
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> cancel() async {
    cancels++;
  }
}

Future<void> showExam(WidgetTester tester, FakeSpeech speech) =>
    tester.pumpWidget(
      MaterialApp(
        home: WordSpeakingTestScreen(
          themeIds: const ['one'],
          count: 1,
          sourceWords: const [word],
          speechInput: speech,
        ),
      ),
    );

void main() {
  test(
    'ambiguous prompts and non-spoken placeholders never become exam items',
    () {
      final items = buildWordSpeakingItems(
        const [
          word,
          WordEntry(en: 'APPLE', ko: '사과'),
          WordEntry(en: 'begin', ko: '시작하다'),
          WordEntry(en: 'start', ko: '시작하다'),
          WordEntry(en: 'look up', ko: '찾아보다'),
          WordEntry(en: 'word3', ko: '예시'),
        ],
        50,
        random: Random(1),
      );
      expect(items.map((e) => e.en), unorderedEquals(['APPLE', 'look up']));
      expect(normalizeSpokenWord(' Look  up. '), 'look up');
      expect(normalizeSpokenWord('cast'), isNot('cats'));
    },
  );

  testWidgets(
    'mic is opt-in; partial result never grades; confirmed word does',
    (tester) async {
      final speech = FakeSpeech();
      await showExam(tester, speech);
      await tester.pumpAndSettle();
      expect(speech.starts, 0);
      await tester.tap(find.text('마이크로 말하기'));
      await tester.pumpAndSettle();
      speech.report!('app', false);
      await tester.pump();
      expect(find.text('인식한 답으로 채점'), findsNothing);
      speech.report!('Apple.', true);
      await tester.pump();
      expect(find.text('정답이에요!'), findsNothing);
      await tester.tap(find.text('인식한 답으로 채점'));
      await tester.pumpAndSettle();
      expect(find.text('정답이에요!'), findsOneWidget);
      await tester.tap(find.text('결과 보기'));
      await tester.pumpAndSettle();
      expect(find.text('정답 1개 · 오답 0개 · 건너뜀 0개'), findsOneWidget);
    },
  );

  testWidgets('unavailable mic can skip; no false wrong answer', (
    tester,
  ) async {
    final speech = FakeSpeech(ready: false);
    await showExam(tester, speech);
    await tester.pumpAndSettle();
    await tester.tap(find.text('마이크로 말하기'));
    await tester.pumpAndSettle();
    expect(speech.starts, 0);
    expect(find.textContaining('마이크 권한'), findsOneWidget);
    await tester.tap(find.text('채점 없이 건너뛰기'));
    await tester.pumpAndSettle();
    expect(find.text('정답 0개 · 오답 0개 · 건너뜀 1개'), findsOneWidget);
  });

  testWidgets(
    'no match permits retry; route exit cancels and late result is ignored',
    (tester) async {
      final speech = FakeSpeech();
      await showExam(tester, speech);
      await tester.pumpAndSettle();
      await tester.tap(find.text('마이크로 말하기'));
      await tester.pumpAndSettle();
      final stale = speech.report!;
      speech.error!('error_no_match');
      await tester.pumpAndSettle();
      stale('apple', true);
      await tester.pump();
      expect(find.text('인식한 답으로 채점'), findsNothing);
      await tester.tap(find.text('마이크로 말하기'));
      await tester.pumpAndSettle();
      expect(speech.starts, 2);
      await tester.pumpWidget(const SizedBox.shrink());
      speech.report!('apple', true);
      await tester.pump();
      expect(speech.cancels, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('wordbook launch keeps speaking opt-in under written mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    WordTestFormat? chosen;
    const theme = WordTheme(
      id: 'one',
      gradeBand: GradeBand.elementary,
      nameKo: '단어장',
      nameEn: 'Wordbook',
      words: [word],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => WordThemeLaunchDialog.show(
                  context,
                  theme: theme,
                  locale: 'ko',
                  onStart: (mode, count, vocab, format) {
                    chosen = format;
                  },
                ),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    final testChoice = find.text('테스트').last;
    await tester.ensureVisible(testChoice);
    await tester.tap(testChoice);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('word-theme-speaking')), findsNothing);
    final written = find.text('주관식');
    await tester.ensureVisible(written);
    await tester.tap(written);
    await tester.pumpAndSettle();
    final speaking = find.byKey(const ValueKey('word-theme-speaking'));
    await tester.ensureVisible(speaking);
    await tester.tap(speaking);
    await tester.pumpAndSettle();
    await tester.tap(find.text('시작').last);
    await tester.pumpAndSettle();
    expect(chosen, WordTestFormat.speaking);
  });
}
