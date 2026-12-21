import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_listening_audio_player.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';

class _FakeTts implements JapaneseTtsClient {
  final List<String> spoken = [];
  bool succeed = true;

  @override
  Future<bool> speakNormal(String text) async {
    spoken.add('normal:$text');
    return succeed;
  }

  @override
  Future<bool> speakSlow(String text) async {
    spoken.add('slow:$text');
    return succeed;
  }

  @override
  Future<void> stop() async {}
}

class _FakeAudioPlayer implements JapaneseListeningAudioPlayer {
  final _ctrl = StreamController<bool>.broadcast();
  final List<String> calls = [];
  bool succeed = true;
  int stopCount = 0;

  @override
  Stream<bool> get playingStream => _ctrl.stream;

  @override
  Future<bool> playAsset(String assetPath, {double rate = 1.0}) async {
    calls.add('$assetPath@${rate.toStringAsFixed(1)}');
    if (succeed) {
      _ctrl.add(true);
      return true;
    }
    _ctrl.add(false);
    return false;
  }

  @override
  Future<void> stop() async {
    stopCount++;
    _ctrl.add(false);
  }

  @override
  Future<void> dispose() async {
    await _ctrl.close();
  }
}

class _FakeRecorder implements PronunciationRecorderService {
  @override
  Future<void> dispose() async {}
  @override
  Future<bool> playRecording(String filePath) async => false;
  @override
  Future<RecordingStartStatus> startRecording(String clipId) async =>
      RecordingStartStatus.unsupported;
  @override
  Future<void> stopPlayback() async {}
  @override
  Future<String?> stopRecording() async => null;
  @override
  Future<bool> startJapaneseStt({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String message) onError,
  }) async => false;
  @override
  Future<void> stopJapaneseStt() async {}
}

class _FakeInk implements JapaneseInkRecognizer {
  @override
  bool get isSupported => true;
  @override
  Future<List<String>> recognizeCandidates(
    List<List<Offset>> strokes,
    Size canvasSize,
  ) async => const [];
  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('N5 and N4 JLPT tracks have Horong guides and valid MP3 audio assets', () async {
    final catalog = await SecondLanguageRepository().loadCatalog();
    final targetIds = {
      'jlpt_n5_vocab',
      'jlpt_n5_grammar',
      'jlpt_n5_reading',
      'jlpt_n5_listening',
      'jlpt_n5_mock',
      'jlpt_n4_vocab',
      'jlpt_n4_grammar',
      'jlpt_n4_reading',
      'jlpt_n4_listening',
      'jlpt_n4_mock',
    };
    final tracks = catalog.jlptTracks.where((t) => targetIds.contains(t.id)).toList();
    expect(tracks.length, targetIds.length);

    final listeningTypesSeen = <String>{};
    var audioCount = 0;
    for (final t in tracks) {
      expect(t.horongGuide, isNotNull, reason: t.id);
      expect(t.horongGuide!.solvingSteps, isNotEmpty, reason: t.id);
      if (t.id == 'jlpt_n5_listening' || t.id == 'jlpt_n4_listening') {
        expect(t.questions.length, greaterThanOrEqualTo(12), reason: t.id);
      }
      for (final q in t.questions.where((q) => q.isListening)) {
        expect(q.listeningType, isNotEmpty, reason: q.id);
        listeningTypesSeen.add(q.listeningType!);
        expect(q.listeningLines, isNotEmpty, reason: q.id);
        expect(q.audioAsset, isNotEmpty, reason: q.id);
        expect(File(q.audioAsset!).existsSync(), isTrue, reason: q.audioAsset);
        expect(q.listeningPoint, isNotEmpty, reason: q.id);
        expect(q.trapAnalysis, isNotEmpty, reason: q.id);
        audioCount++;
      }
    }
    expect(audioCount, 37);
    expect(
      listeningTypesSeen,
      containsAll(['과제 이해', '포인트 이해', '발화 표현', '즉시 응답']),
    );
  });

  testWidgets('Kanji with empty kunyomi omits empty kunyomi label cleanly', (tester) async {
    const unit = KanjiUnit(
      id: 'kanji_test_hyaku',
      number: 1,
      title: '숫자 한자',
      summary: '테스트',
      isReady: true,
      entries: [
        KanjiEntry(
          id: 'k_hyaku',
          char: '百',
          koreanHunEum: '일백 백',
          radical: '白',
          radicalMeaning: '흰 백',
          onyomi: ['ひゃく'],
          kunyomi: [],
          jlptLevel: 'N5',
          strokes: [
            StrokeGuide(points: [Offset(0.2, 0.2), Offset(0.8, 0.2)]),
          ],
          japaneseExamples: [
            LanguageExampleWord(
              word: '三百',
              reading: 'さんびゃく',
              romaji: 'sanbyaku',
              meaningKo: '삼백',
            ),
          ],
        ),
      ],
    );

    final tts = _FakeTts();
    await tester.pumpWidget(
      MaterialApp(
        home: KanjiStudyScreen(
          unit: unit,
          ttsClient: tts,
          recorderService: _FakeRecorder(),
          inkRecognizer: _FakeInk(),
          leftHanded: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('훈독 「」'), findsNothing);
    expect(find.textContaining('음독 「ひゃく」'), findsOneWidget);
    expect(find.textContaining('三百'), findsOneWidget);
  });

  testWidgets(
    'JLPT Horong guide, listening audio/fallback, and post-answer transcript reveal',
    (tester) async {
      final tts = _FakeTts();
      final player = _FakeAudioPlayer();

      const guide = JlptHorongGuide(
        title: '호롱이의 N5 청해 공략',
        greeting: '처음 들린 답에 속지 말고 끝까지 들어 봐!',
        examPurpose: '일상 대화의 최종 결론을 파악합니다.',
        solvingSteps: ['질문 먼저 읽기', '끝까지 듣기'],
        listeningPoints: ['〜はちょっと…는 거절 신호'],
        trapPatterns: ['초반 시간 변경 함정'],
      );

      const item = ReadingQuizItem(
        id: 'test_listen_1',
        badge: 'JLPT N5 · 청해',
        listeningType: '과제 이해',
        audioAsset: 'assets/second_language/audio/jlpt/n5_listening_01.mp3',
        prompt: '두 사람이 만나기로 한 시각은?',
        subPrompt: '대화를 듣고 고르세요.',
        ttsText: '二時はちょっと……。三時はどうですか。',
        isListening: true,
        listeningLines: [
          ListeningTranscriptLine(
            speaker: 'M',
            ja: '二時に会いませんか。',
            ko: '2시에 만날까요?',
          ),
          ListeningTranscriptLine(
            speaker: 'F',
            ja: '二時はちょっと……。三時はどうですか。',
            ko: '2시는 좀…. 3시는 어때요?',
          ),
        ],
        choices: ['1시', '3시', '2시', '4시'],
        correctIndex: 1,
        explanation: '2시는 거절하고 3시로 결정했습니다.',
        listeningPoint: '〜はちょっと… 뒤의 제안을 잡으세요.',
        trapAnalysis: '처음 들린 2시가 함정입니다.',
      );

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: ReadingQuizScreen(
            title: 'JLPT N5 · 청해 집중',
            unitId: 'jlpt_n5_listening',
            items: const [item],
            horongGuide: guide,
            ttsClient: tts,
            audioPlayer: player,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Horong guide shown initially
      expect(find.byKey(const ValueKey('second-lang-guide-view')), findsOneWidget);
      expect(find.text('호롱이의 N5 청해 공략'), findsOneWidget);

      // Start quiz
      await tester.tap(find.byKey(const ValueKey('second-lang-guide-start')));
      await tester.pumpAndSettle();

      // 2. Transcript must be hidden before answering
      expect(find.text('유형 · 과제 이해'), findsOneWidget);
      expect(find.byKey(const ValueKey('second-lang-listening-transcript')), findsNothing);
      expect(find.textContaining('二時に会いませんか'), findsNothing);

      // Play normal & slow via audioPlayer
      await tester.tap(find.byKey(const ValueKey('second-lang-play-normal')));
      await tester.pump();
      expect(player.calls.last, 'assets/second_language/audio/jlpt/n5_listening_01.mp3@1.0');

      await tester.tap(find.byKey(const ValueKey('second-lang-play-slow')));
      await tester.pump();
      expect(player.calls.last, 'assets/second_language/audio/jlpt/n5_listening_01.mp3@0.8');

      // Fallback to TTS when audioPlayer fails
      player.succeed = false;
      await tester.tap(find.byKey(const ValueKey('second-lang-play-normal')));
      await tester.pump();
      expect(tts.spoken, isNotEmpty);
      player.succeed = true;

      // 3. Double-tap choice 1 to submit answer
      await tester.tap(find.byKey(const ValueKey('second-lang-choice-1')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('second-lang-choice-1')));
      await tester.pumpAndSettle();

      // 4. Transcript + Horong explanation revealed!
      expect(find.byKey(const ValueKey('second-lang-listening-transcript')), findsOneWidget);
      expect(find.text('남자'), findsOneWidget);
      expect(find.text('여자'), findsOneWidget);
      expect(find.text('二時に会いませんか。'), findsOneWidget);
      expect(find.textContaining('핵심 포인트:'), findsOneWidget);
      expect(find.textContaining('오답 함정:'), findsOneWidget);
    },
  );
}
