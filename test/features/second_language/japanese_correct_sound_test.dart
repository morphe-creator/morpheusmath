import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/sentence_study_screen.dart';
import 'package:morpheusmath/features/second_language/services/japanese_listening_audio_player.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sound implements QuizSoundService {
  Sound(this.events);
  final List<String> events;
  Completer<void>? gate;
  @override
  bool get shouldPlaySfx => true;
  @override
  Future<void> playCorrect() async {
    events.add('correct');
    await gate?.future;
  }
  @override
  Future<void> playWrong() async => events.add('wrong');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Tts implements JapaneseTtsClient {
  Tts(this.events);
  final List<String> events;
  @override
  Future<bool> speakNormal(String text) async {
    events.add('tts:$text');
    return true;
  }
  @override
  Future<bool> speakSlow(String text) => speakNormal(text);
  @override
  Future<void> stop() async => events.add('tts-stop');
}

class Player implements JapaneseListeningAudioPlayer {
  Player(this.events);
  final List<String> events;
  @override
  Stream<bool> get playingStream => const Stream.empty();
  @override
  Future<bool> playAsset(String assetPath, {double rate = 1.0}) async {
    events.add('audio:$assetPath');
    return true;
  }
  @override
  Future<void> stop() async => events.add('audio-stop');
  @override
  Future<void> dispose() async {}
}

const q = ReadingQuizItem(
  id: 'test', prompt: 'Question', choices: ['A', 'B', 'C', 'D'],
  correctIndex: 0, explanation: 'Explanation', isListening: true,
  audioAsset: 'assets/fake.mp3', ttsText: 'voice',
);
const unit = VocabConversationUnit(
  id: 'school_test', number: 1, title: 'School', summary: '', words: [],
  questions: [q], lesson: SchoolLessonSteps(sentenceBuilds: [
    SentenceBuildItem(id: 'b', promptKo: 'Build', tokens: ['A','B'],
      answer: ['B','A'], meaningKo: 'Answer'),
  ]),
);

Future<void> open(WidgetTester t, Widget child, Sound sound, {bool enabled=true}) async {
  t.view.physicalSize=const Size(1280,760);
  t.view.devicePixelRatio=1;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs=await SharedPreferences.getInstance();
  await t.pumpWidget(ProviderScope(overrides:[
    sharedPreferencesProvider.overrideWithValue(prefs),
    quizSoundServiceProvider.overrideWithValue(sound),
  ], child: MaterialApp(home: child)));
  await t.pumpAndSettle();
  if (!enabled) {
    final context=t.element(find.byType(child.runtimeType));
    await ProviderScope.containerOf(context,listen:false).read(soundEffectsEnabledProvider.notifier).setEnabled(false);
    await t.pumpAndSettle();
  }
}
Future<void> tap(WidgetTester t,String id) async {
  final f=find.byKey(ValueKey(id));
  expect(f,findsOneWidget);
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}
void main() {
  for(final enabled in [true,false]) {
    testWidgets('reading listening confirmation plays once, SFX setting=$enabled',(t) async {
      final events=<String>[];
      final sound=Sound(events);
      await open(t,ReadingQuizScreen(title:'Read',unitId:'test',items:[q],ttsClient:Tts(events),audioPlayer:Player(events)),sound,enabled:enabled);
      await tap(t,'second-lang-choice-0');
      expect(events.where((e)=>e=='correct'),isEmpty);
      await tap(t,'second-lang-choice-0');
      expect(events.where((e)=>e=='correct').length,enabled?1:0);
      if (enabled) expect(events,containsAllInOrder(['audio-stop','tts-stop','correct']));
      expect(events, isNot(contains('wrong')));
      final next=find.byKey(const ValueKey('second-lang-quiz-next'));
      await t.ensureVisible(next);
      await t.tap(next);
      await t.pumpAndSettle();
      expect(events.where((e)=>e=='correct').length,enabled?1:0);
    });
  }
  testWidgets('wrong answer does not add SFX',(t) async {
    final events=<String>[];
    await open(t,ReadingQuizScreen(title:'Read',unitId:'test',items:[q],ttsClient:Tts(events),audioPlayer:Player(events)),Sound(events));
    await tap(t,'second-lang-choice-1');
    await tap(t,'second-lang-choice-1');
    expect(events.where((e)=>e=='correct'||e=='wrong'),isEmpty);
  });
  testWidgets('sentence quiz confirmation plays once',(t) async {
    final events=<String>[];
    await open(t,SentenceStudyScreen(unit:unit,ttsClient:Tts(events),initialStep:4),Sound(events));
    await tap(t,'sentence-quiz-choice-0');
    expect(events, isEmpty);
    await tap(t,'sentence-quiz-choice-0');
    expect(events, ['tts-stop','correct']);
  });
  testWidgets('sentence build wrong silent; correct cue precedes Japanese voice',(t) async {
    final events=<String>[];
    final sound=Sound(events)..gate=Completer<void>();
    await open(t,SentenceStudyScreen(unit:unit,ttsClient:Tts(events),initialStep:3),sound);
    await tap(t,'sentence-build-token-0');
    await tap(t,'sentence-build-token-1');
    await tap(t,'sentence-build-check');
    expect(events,isEmpty);
    await tap(t,'sentence-build-reset');
    await tap(t,'sentence-build-token-1');
    await tap(t,'sentence-build-token-0');
    await tap(t,'sentence-build-check');
    expect(events,['tts-stop','correct']);
    sound.gate!.complete();
    await t.pumpAndSettle();
    expect(events,['tts-stop','correct','tts:BA']);
  });
}
