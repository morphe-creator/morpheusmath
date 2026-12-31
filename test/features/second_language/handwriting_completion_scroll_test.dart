import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/kana_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/stroke_tracing_canvas.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sound implements QuizSoundService {
  int correct=0;
  int wrong=0;
  @override bool get shouldPlaySfx=>true;
  @override Future<void> playCorrect() async {correct++;}
  @override Future<void> playWrong() async {wrong++;}
  @override dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
const words = [LanguageExampleWord(word:'Japanese word 1',reading:'reading 1',romaji:'abc',meaningKo:'meaning 1'),LanguageExampleWord(word:'Japanese word 2',reading:'reading 2',romaji:'xyz',meaningKo:'meaning 2')];
const _line = [Offset(.2, .5), Offset(.8, .5)];
const _stroke = [StrokeGuide(points: _line)];

class _Ink implements JapaneseInkRecognizer {
  _Ink(this.target);
  final String target;
  @override
  bool get isSupported => true;
  int calls = 0;
  bool disposed = false;

  @override
  Future<List<String>> recognizeCandidates(
    List<List<Offset>> strokes,
    Size canvasSize,
  ) async {
    calls++;
    expect(strokes.single.first.dx, closeTo(canvasSize.width * .2, 3));
    expect(strokes.single.first.dy, closeTo(canvasSize.height * .5, 3));
    return [target];
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class _Recorder implements PronunciationRecorderService {
  @override
  Future<RecordingStartStatus> startRecording(String clipId) async =>
      RecordingStartStatus.unsupported;
  @override
  Future<String?> stopRecording() async => null;
  @override
  Future<bool> playRecording(String filePath) async => false;
  @override
  Future<void> stopPlayback() async {}
  @override
  Future<bool> startJapaneseStt({
    required void Function(String, bool) onResult,
    required void Function(String) onError,
  }) async => false;
  @override
  Future<void> stopJapaneseStt() async {}
  @override
  Future<void> dispose() async {}
}

class _Tts implements JapaneseTtsClient {
  @override
  Future<bool> speakNormal(String text) async => true;

  @override
  Future<bool> speakSlow(String text) async => true;

  @override
  Future<void> stop() async {}
}

void main() {
  test(
    'path validation distinguishes exact, reversed, displaced and scribbled marks',
    () {
      expect(followsJapaneseStroke(_line, _line), isTrue);
      expect(followsJapaneseStroke(_line.reversed.toList(), _line), isFalse);
      expect(
        followsJapaneseStroke(const [Offset(.2, .78), Offset(.8, .78)], _line),
        isFalse,
      );
      expect(
        followsJapaneseStroke(const [
          Offset(.2, .5),
          Offset(.45, .05),
          Offset(.8, .5),
        ], _line),
        isFalse,
      );

      const hook = [Offset(.2, .3), Offset(.75, .3), Offset(.7, .7)];
      expect(followsJapaneseStroke(hook, hook), isTrue);
      expect(followsJapaneseStroke([hook.first, hook.last], hook), isFalse);
    },
  );

  for (final kana in [true, false]) {
    testWidgets(
      '${kana ? 'kana' : 'kanji'} requires 3 shadow + 2 freehand recognition and passes completed result',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1024, 600);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final target = kana ? 'ー' : '一';
        final sound=Sound();
        final ink = _Ink(target);
        final tts = _Tts();
        final recorder = _Recorder();
        bool? finished;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs),quizSoundServiceProvider.overrideWithValue(sound)],
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () async {
                        finished = await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) => kana
                                ? KanaStudyScreen(
                                    unit: const KanaUnit(
                                      id: 'test_kana',
                                      number: 1,
                                      title: '가나 활동',
                                      script: KanaScript.katakana,
                                      summary: '',
                                      characters: [
                                        KanaCharacter(
                                          id: 'test_kana_1',
                                          char: 'ー',
                                          script: KanaScript.katakana,
                                          rowId: 'test_kana',
                                          romaji: '-',
                                          koreanPronunciation: '장음',
                                          mnemonic: '모음 소리를 길게 이어요.',
                                          strokes: _stroke,
                                          examples: words,
                                        ),
                                      ],
                                    ),
                                    inkRecognizer: ink,
                                    ttsClient: tts,
                                    recorderService: recorder,
                                  )
                                : KanjiStudyScreen(
                                    unit: const KanjiUnit(
                                      id: 'test_kanji',
                                      number: 1,
                                      title: '한자 활동',
                                      summary: '',
                                      entries: [
                                        KanjiEntry(
                                          id: 'test_kanji_1',
                                          char: '一',
                                          koreanHunEum: '한 일',
                                          radical: '一',
                                          radicalMeaning: '한 일',
                                          onyomi: ['イチ'],
                                          kunyomi: ['ひと'],
                                          jlptLevel: 'N5',
                                          strokes: _stroke,
                                          japaneseExamples: words,
                                          comparisonNote: 'Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note Long note',
                                        ),
                                      ],
                                    ),
                                    inkRecognizer: ink,
                                    ttsClient: tts,
                                    recorderService: recorder,
                                  ),
                          ),
                        );
                      },
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final done = find.byKey(const ValueKey('second-lang-complete-study'));
        expect(tester.widget<TextButton>(done).onPressed, isNull);
        if (kana) expect(find.text('호롱이의 모양 힌트'), findsOneWidget);

        Future<void> dragLine({required bool reversed}) async {
          final pad = find.byKey(const ValueKey('second-lang-tracing-pad'));
          final rect = tester.getRect(pad);
          final start = reversed
              ? rect.topLeft + Offset(rect.width * .8, rect.height * .5)
              : rect.topLeft + Offset(rect.width * .2, rect.height * .5);
          final end = reversed
              ? rect.topLeft + Offset(rect.width * .2, rect.height * .5)
              : rect.topLeft + Offset(rect.width * .8, rect.height * .5);
          final gesture = await tester.startGesture(start);
          await tester.pump();
          for (var s = 1; s <= 10; s++) {
            await gesture.moveTo(Offset.lerp(start, end, s / 10)!);
            await tester.pump();
          }
          await gesture.up();
          await tester.pumpAndSettle();
        }

        // 반대 방향 획은 실패
        await dragLine(reversed: true);
        expect(find.textContaining('모양을 조금 더 천천히'), findsOneWidget);
        expect(tester.widget<TextButton>(done).onPressed, isNull);
        expect(finished, isNull);

        // 그림자 따라쓰기 3회
        for (var i = 0; i < 3; i++) {
          await dragLine(reversed: false);
        }
        expect(find.textContaining('그림자 없이 필기 인식 (1 / 2)'), findsOneWidget);
        expect(tester.widget<TextButton>(done).onPressed, isNull);

        // 무가이드 필기 인식 2회
        for (var i = 0; i < 2; i++) {
          await dragLine(reversed: false);
          final inkButton = find.byKey(const ValueKey('second-lang-ink-check'));
          await tester.ensureVisible(inkButton);
          await tester.tap(inkButton);
          await tester.pumpAndSettle();
        }

        expect(ink.calls, 2);
        expect(sound.correct, 2);
        expect(sound.wrong, 0);
        final panel=find.byKey(const ValueKey('second-lang-explain-panel'));
        final scroll=find.descendant(of:panel,matching:find.byType(Scrollable)).first;
        final state=tester.state<ScrollableState>(scroll);
        final title=find.text('대표 단어 · 발음 듣기');
        expect(title,findsOneWidget);
        expect(tester.getRect(title).top,greaterThanOrEqualTo(tester.getRect(panel).top));
        expect(tester.getRect(title).bottom,lessThanOrEqualTo(tester.getRect(panel).bottom));
        expect(state.position.pixels,greaterThan(0));
        state.position.jumpTo(0);
        await tester.pumpAndSettle();
        expect(state.position.pixels,0);
        expect(sound.correct,2);
        expect(tester.widget<TextButton>(done).onPressed, isNotNull);

        await tester.tap(done);
        await tester.pumpAndSettle();
        expect(finished, isTrue);
        expect(ink.disposed, isFalse);
      },
    );
  }
}
