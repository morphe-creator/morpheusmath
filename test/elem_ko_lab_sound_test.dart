import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_lab_entry_screen.dart';
import 'package:morpheusmath/features/korean/elementary_v2/src/widgets/common.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_elementary_topic_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder key(String id) => find.byKey(ValueKey(id));

class _Sound implements QuizSoundService {
  final answers = <bool>[];
  var bgmStops = 0;
  @override
  Future<void> playCorrect() async => answers.add(true);
  @override
  Future<void> playWrong() async => answers.add(false);
  @override
  Future<void> setBackgroundVolume(double volume) async {}
  @override
  Future<void> stopBackground() async {
    bgmStops++;
  }

  @override
  Future<void> setSfxEnabled(bool enabled) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Voice implements WordTtsService {
  int begins = 0;
  int stops = 0;
  Completer<void>? _utterance;
  @override
  Future<void> speakKoreanWhile(String text, bool Function() shouldSpeak) {
    if (!shouldSpeak()) return Future.value();
    begins++;
    return (_utterance = Completer<void>()).future;
  }

  @override
  Future<void> stop() async {
    stops++;
    if (_utterance?.isCompleted == false) _utterance!.complete();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> tapKey(WidgetTester t, String id) async {
  final f = key(id);
  expect(f, findsOneWidget);
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('국어 공용 연습은 보기 선택이 아니라 첫 확정에서만 정오답음을 낸다', (t) async {
    SharedPreferences.setMockInitialValues({
    'direct_content_unlocks_v1': <String>['learningPass:elem_korean_12:all'],
  });
    final prefs = await SharedPreferences.getInstance();
    final sound = _Sound();
    await t.binding.setSurfaceSize(const Size(820, 420));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final topic = KoreanElementaryGrammar.topicsFor(
      KoreanElementaryGradeBand.grade1to2,
    ).first;
    final qs = [
      for (var i = 0; i < 2; i++)
        KoreanElementaryPracticeQuestion(
          id: 'sound-test-$i',
          topicId: topic.id,
          gradeBand: KoreanElementaryGradeBand.grade1to2,
          question: '맞는 보기를 골라요 $i',
          choices: const ['맞는보기', '틀린보기'],
          correctIndex: 0,
          explanation: '연습용 해설',
        ),
    ];
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          quizSoundServiceProvider.overrideWithValue(sound),
        ],
        child: MaterialApp(
          home: KoreanElementaryTopicScreen(
            topic: topic,
            showPractice: true,
            practiceQuestions: qs,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.textContaining('틀린보기'));
    expect(sound.answers, isEmpty);
    await tap(find.text('정답·해설 보기'));
    expect(sound.answers, [false]);
    await tap(find.text('해설 닫기'));
    expect(sound.answers, [false]);
    await tap(find.text('다음'));
    await tap(find.textContaining('맞는보기'));
    expect(sound.answers, [false]);
    await tap(find.text('정답·해설 보기'));
    expect(sound.answers, [false, true]);
    expect(t.takeException(), isNull);
  });

  for (final (grade, size) in [
    (1, const Size(390, 844)),
    (2, const Size(820, 390)),
  ]) {
    testWidgets('초등 국어 $grade학년의 타이틀 설정과 실제 낭독 정지', (t) async {
      SharedPreferences.setMockInitialValues({
    'direct_content_unlocks_v1': <String>['learningPass:elem_korean_12:all'],
  });
      final prefs = await SharedPreferences.getInstance();
      final sound = _Sound();
      final voice = _Voice();
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quizSoundServiceProvider.overrideWithValue(sound),
            wordTtsServiceProvider.overrideWithValue(voice),
          ],
          child: const MaterialApp(home: ElemKoLabEntryScreen()),
        ),
      );
      await t.pumpAndSettle();
      final term = kElemKoTerms.firstWhere((term) => term.grade == grade);
      final chapter = term.chapters.first;
      final settings = key('elem-ko-sound-settings');
      expect(
        t.getTopLeft(settings).dx,
        greaterThan(t.getTopLeft(key('select-title')).dx),
      );
      await tapKey(t, 'elem-ko-sound-settings');
      final bgm = key('elem-ko-bgm-switch');
      if (t.widget<SwitchListTile>(bgm).value)
        await tapKey(t, 'elem-ko-bgm-switch');
      expect(t.widget<SwitchListTile>(bgm).value, isFalse);
      expect(
        t.widget<SwitchListTile>(key('elem-ko-narration-switch')).value,
        isTrue,
      );
      await t.tap(find.text('닫기'));
      await t.pumpAndSettle();
      if (grade == 2) await tapKey(t, 'term-tab-${term.code}');
      await tapKey(t, 'unit-card-${chapter.unitCode}');
      await tapKey(t, 'elem-ko-read-aloud');
      expect(voice.begins, 1);
      await tapKey(t, 'elem-ko-sound-settings');
      await tapKey(t, 'elem-ko-narration-switch');
      expect(voice.stops, 1);
      expect(prefs.getBool('elem_ko_grade12_narration_enabled'), isFalse);
      await t.tap(find.text('닫기'));
      await t.pumpAndSettle();
      expect(t.widget<BigButton>(key('elem-ko-read-aloud')).onTap, isNull);
      for (var i = 0; i < 2; i++) {
        await tapKey(t, 's1-advance');
      }
      final choices = chapter.stories.first.choices;
      await tapKey(
        t,
        's1-choice-${choices.firstWhere((c) => !c.correct).word}',
      );
      expect(sound.answers, [false]);
      await tapKey(t, 's1-retry');
      expect(sound.answers, [false]);
      await tapKey(t, 's1-choice-${choices.firstWhere((c) => c.correct).word}');
      expect(sound.answers, [false, true]);
      expect(t.takeException(), isNull);
    });
  }
}
