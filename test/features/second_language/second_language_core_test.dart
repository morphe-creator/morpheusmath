import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/speaking_practice_panel.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/stroke_tracing_canvas.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTts implements JapaneseTtsClient {
  _FakeTts({this.available = true});
  final bool available;
  final List<String> calls = [];

  @override
  Future<bool> speakNormal(String text) async {
    calls.add('normal:$text');
    return available;
  }

  @override
  Future<bool> speakSlow(String text) async {
    calls.add('slow:$text');
    return available;
  }

  @override
  Future<void> stop() async {}
}

class _FakeRecorder implements PronunciationRecorderService {
  _FakeRecorder({
    this.startStatus = RecordingStartStatus.started,
    this.sttSupported = true,
    this.sttOutput = 'あ',
  });

  final RecordingStartStatus startStatus;
  final bool sttSupported;
  final String sttOutput;
  final List<String> events = [];

  @override
  Future<RecordingStartStatus> startRecording(String clipId) async {
    events.add('start:$clipId');
    return startStatus;
  }

  @override
  Future<String?> stopRecording() async {
    events.add('stop');
    return '/tmp/fake_voice.m4a';
  }

  @override
  Future<bool> playRecording(String filePath) async {
    events.add('play:$filePath');
    return true;
  }

  @override
  Future<void> stopPlayback() async {}

  @override
  Future<bool> startJapaneseStt({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String message) onError,
  }) async {
    if (!sttSupported) return false;
    onResult(sttOutput, true);
    return true;
  }

  @override
  Future<void> stopJapaneseStt() async {}

  @override
  Future<void> dispose() async {}
}

class _MemoryBundle extends CachingAssetBundle {
  _MemoryBundle(this.assets);

  final Map<String, Object> assets;

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(
    Uint8List.fromList(utf8.encode(jsonEncode(assets[key]))),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('optional curriculum data loads without changing legacy IDs', () async {
    Map<String, Object> word(String jp, String ko) => {
      'word': jp,
      'reading': jp,
      'romaji': 'sample',
      'meaningKo': ko,
    };
    final twin = {
      'id': 'pair_01',
      'prompt': '자유롭게 비교해 보세요.',
      'choices': ['さ', 'き', 'た', 'ち'],
      'correctIndex': 0,
      'explanation': '세 획으로 쓴 글자예요.',
    };
    final catalog = await SecondLanguageRepository(
      bundle: _MemoryBundle({
        SecondLanguageRepository.manifestPath: {
          'kanaFiles': ['kata', 'hira'],
          'vocabFiles': ['school', 'intro'],
        },
        'hira': {
          'units': [
            {
              'id': 'hira_sa',
              'number': 3,
              'reviewWords': [
                word('あさ', '아침'),
                word('かさ', '우산'),
                word('すし', '초밥'),
                word('せき', '자리'),
              ],
              'questions': [twin],
            },
          ],
        },
        'kata': {
          'units': [
            {'id': 'kata_ka', 'number': 2, 'script': 'katakana'},
          ],
        },
        'school': {
          'units': [
            {
              'id': 'school_ja_01',
              'number': 10,
              'questions': [twin],
            },
          ],
        },
        'intro': {
          'units': [
            {
              'id': 'vocab_greetings',
              'number': 1,
              'title': '새 인사 단원',
              'isReady': true,
              'words': [word('こんにちは', '안녕하세요')],
            },
          ],
        },
      }),
    ).loadCatalog();

    expect(catalog.kanaUnits.map((u) => u.id), ['hira_sa', 'kata_ka']);
    final hira = catalog.kanaUnits.first;
    expect(hira.questions.single.id, 'pair_01');
    expect(hira.questions.single.isListening, isFalse);
    final boss = SecondLanguageRepository.buildKanaBossQuiz(hira);
    expect(boss.length, 4);
    expect(boss.first.prompt, 'あさ');
    expect(boss.first.id, 'hira_sa_boss_0');
    expect(boss.first.choices.length, 4);
    expect(boss.first.choices[boss.first.correctIndex], '아침');
    expect(catalog.vocabUnits.map((u) => u.id), [
      'vocab_greetings',
      'vocab_daily',
      'school_ja_01',
    ]);
    expect(catalog.vocabUnits.first.words.single.word, 'こんにちは');
    expect(catalog.vocabUnits.last.questions.single.id, 'pair_01');
  });

  testWidgets('청해 대본은 화면에 노출하지 않고 보통/느린 듣기로 재생한다', (tester) async {
    final tts = _FakeTts();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ReadingQuizScreen(
            title: '청해',
            unitId: 'test_listening',
            items: const [
              ReadingQuizItem(
                id: 'listening_1',
                prompt: '두 사람이 어디에서 만나요?',
                ttsText: 'えきで あいます。',
                isListening: true,
                choices: ['역', '공원', '학교', '병원'],
                correctIndex: 0,
                explanation: '역에서 만난다고 했어요.',
              ),
            ],
            accentColor: Colors.teal,
            ttsClient: tts,
          ),
        ),
      ),
    );
    expect(find.text('えきで あいます。'), findsNothing);
    await tester.tap(find.text('청해 듣기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('second-lang-play-slow')));
    await tester.pumpAndSettle();
    expect(tts.calls, ['normal:えきで あいます。', 'slow:えきで あいます。']);
  });

  test('시범 JSON 카탈로그(히라가나 10자·가타카나 5자·한자 5자·JLPT N5 5문항)가 정상 로드된다', () async {
    final catalog = await SecondLanguageRepository().loadCatalog();

    final hiraA = catalog.kanaUnits.firstWhere((u) => u.id == 'hira_a');
    final hiraKa = catalog.kanaUnits.firstWhere((u) => u.id == 'hira_ka');
    final kataA = catalog.kanaUnits.firstWhere((u) => u.id == 'kata_a');
    expect(hiraA.characters.length, 5);
    expect(hiraKa.characters.length, 5);
    expect(kataA.characters.length, 5);

    // 모든 획 좌표가 0~1 범위이고 최소 2점 이상인지 검증
    for (final unit in [hiraA, hiraKa, kataA]) {
      for (final ch in unit.characters) {
        expect(ch.strokes, isNotEmpty, reason: ch.char);
        for (final s in ch.strokes) {
          expect(s.points.length, greaterThanOrEqualTo(2));
          for (final p in s.points) {
            expect(p.dx, inInclusiveRange(0.0, 1.0));
            expect(p.dy, inInclusiveRange(0.0, 1.0));
          }
        }
      }
    }

    final kanji1 = catalog.kanjiUnits.firstWhere(
      (u) => u.id == 'kanji_basic_01',
    );
    expect(kanji1.entries.map((e) => e.char).toList(), [
      '日',
      '月',
      '火',
      '水',
      '木',
    ]);
    for (final entry in kanji1.entries) {
      expect(entry.onyomi, isNotEmpty);
      expect(entry.kunyomi, isNotEmpty);
      expect(entry.strokes, isNotEmpty);
    }

    final n5 = catalog.jlptTracks.firstWhere((t) => t.id == 'jlpt_n5');
    expect(n5.isReady, isTrue);
    expect(n5.questions.length, 5);

    // 자동 퀴즈 생성 검증
    final kanaQuiz = SecondLanguageRepository.buildKanaQuiz(hiraA);
    expect(kanaQuiz.length, greaterThanOrEqualTo(8));
    final kanjiQuiz = SecondLanguageRepository.buildKanjiQuiz(kanji1);
    expect(kanjiQuiz.length, greaterThanOrEqualTo(6));
  });

  test(
    'SecondLanguageProgress는 RevisedClassroomProgress에 최고 점수를 저장한다',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await SecondLanguageProgress.recordDirect(
        prefs,
        unitId: 'hira_a',
        part: SecondLanguageProgress.partQuiz,
        correct: 4,
        total: 5,
      );
      expect(
        SecondLanguageProgress.bestScore(
          prefs,
          'hira_a',
          SecondLanguageProgress.partQuiz,
        ),
        80,
      );

      // 더 낮은 점수는 덮어쓰지 않고, 더 높은 점수만 갱신
      await SecondLanguageProgress.recordDirect(
        prefs,
        unitId: 'hira_a',
        part: SecondLanguageProgress.partQuiz,
        correct: 2,
        total: 5,
      );
      expect(
        SecondLanguageProgress.bestScore(
          prefs,
          'hira_a',
          SecondLanguageProgress.partQuiz,
        ),
        80,
      );
    },
  );

  testWidgets('StrokeTracingCanvas: 따라쓰기·획 수 피드백·되돌리기·지우기·획순 재생 동작', (
    tester,
  ) async {
    var goalReached = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StrokeTracingCanvas(
              character: 'い',
              strokes: const [
                StrokeGuide(points: [Offset(0.25, 0.2), Offset(0.3, 0.75)]),
                StrokeGuide(points: [Offset(0.68, 0.3), Offset(0.75, 0.65)]),
              ],
              onStrokeGoalReached: () => goalReached = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('번호 순서대로 그림자 위를 따라 써 보세요.'), findsOneWidget);
    expect(find.textContaining('총 2획'), findsNothing);

    final pad = find.byKey(const ValueKey('second-lang-tracing-pad'));
    final padRect = tester.getRect(pad);
    await tester.dragFrom(
      padRect.topLeft + Offset(padRect.width * .25, padRect.height * .20),
      Offset(padRect.width * .05, padRect.height * .55),
    );
    await tester.pump();
    expect(find.textContaining('1 / 2획'), findsOneWidget);

    await tester.dragFrom(
      padRect.topLeft + Offset(padRect.width * .68, padRect.height * .30),
      Offset(padRect.width * .07, padRect.height * .35),
    );
    await tester.pump();
    expect(goalReached, isTrue);
    expect(find.textContaining('따라쓰기 완료!'), findsOneWidget);

    // 되돌리기 → 1획
    await tester.tap(find.byKey(const ValueKey('second-lang-undo-stroke')));
    await tester.pump();
    expect(find.textContaining('1 / 2획'), findsOneWidget);

    // 지우기 → 0획
    await tester.tap(find.byKey(const ValueKey('second-lang-clear-stroke')));
    await tester.pump();
    expect(find.textContaining('번호 순서대로'), findsOneWidget);

    // 획순 보기 애니메이션 실행
    await tester.tap(
      find.byKey(const ValueKey('second-lang-play-stroke-order')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SpeakingPracticePanel: TTS 보통/느리게·녹음·내 녹음 비교·선택 STT 동작', (
    tester,
  ) async {
    final tts = _FakeTts();
    final recorder = _FakeRecorder(sttOutput: 'あ');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpeakingPracticePanel(
            clipId: 'hira_a_1',
            targetJapanese: 'あ',
            pronunciationGuide: '아 (a)',
            ttsClient: tts,
            recorderService: recorder,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('second-lang-tts-normal')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('second-lang-tts-slow')));
    await tester.pump();
    expect(tts.calls, ['normal:あ', 'slow:あ']);

    // 녹음 시작 → 중지
    await tester.tap(find.byKey(const ValueKey('second-lang-record-btn')));
    await tester.pump();
    expect(find.text('녹음 중지'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('second-lang-record-btn')));
    await tester.pump();
    expect(find.byKey(const ValueKey('second-lang-play-mine')), findsOneWidget);

    // 내 녹음 듣기
    await tester.tap(find.byKey(const ValueKey('second-lang-play-mine')));
    await tester.pump();
    expect(recorder.events, contains('play:/tmp/fake_voice.m4a'));

    // STT 일치 확인
    await tester.tap(find.byKey(const ValueKey('second-lang-stt-btn')));
    await tester.pump();
    expect(find.textContaining('목표 발음과 일치해요'), findsOneWidget);
  });

  testWidgets('ReadingQuizScreen: 두 번 탭 확정 후 해설 및 결과 화면 전환', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final tts = _FakeTts();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: ReadingQuizScreen(
            title: '테스트 퀴즈',
            unitId: 'hira_a',
            ttsClient: tts,
            items: const [
              ReadingQuizItem(
                id: 'q1',
                prompt: 'あ',
                subPrompt: '알맞은 발음은?',
                choices: ['아 (a)', '이 (i)', '우 (u)', '에 (e)'],
                correctIndex: 0,
                explanation: 'あ는 아(a)입니다.',
              ),
            ],
          ),
        ),
      ),
    );

    // 첫 번째 탭: 확정 대기
    await tester.tap(find.byKey(const ValueKey('second-lang-choice-0')));
    await tester.pump();
    expect(find.textContaining('한 번 더 눌러 확정'), findsOneWidget);

    // 두 번째 탭: 제출 및 해설 표시
    await tester.tap(find.byKey(const ValueKey('second-lang-choice-0')));
    await tester.pump();
    expect(find.text('정답이에요!'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('second-lang-quiz-next')),
    );
    await tester.tap(find.byKey(const ValueKey('second-lang-quiz-next')));
    await tester.pump();
    expect(find.text('퀴즈 완료! 100점'), findsOneWidget);
  });

  testWidgets('SecondLanguageHubScreen: 3개 단계 전환 및 시범 단원 표시', (tester) async {
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: SecondLanguageHubScreen()),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.text('제2외국어관 · 일본어 · 한자'), findsOneWidget);
    expect(find.textContaining('히라가나 あ행'), findsWidgets);

    // 한자 학습소 탭 전환
    await tester.tap(find.text('2단계 · 기초'));
    await tester.pumpAndSettle();
    expect(find.textContaining('명사문과 지시어'), findsWidgets);
    expect(find.textContaining('기초 한자'), findsNothing);

    // JLPT 대비 탭 전환
    await tester.tap(find.text('3단계 · 실전'));
    await tester.pumpAndSettle();
    expect(find.textContaining('JLPT N5 입문'), findsWidgets);
  });

  testWidgets('SpeakingPracticePanel: TTS 미지원·마이크 권한 거부·STT 미지원 시 크래시 없이 안내', (
    tester,
  ) async {
    final tts = _FakeTts(available: false);
    final recorder = _FakeRecorder(
      startStatus: RecordingStartStatus.permissionDenied,
      sttSupported: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpeakingPracticePanel(
            clipId: 'fallback_1',
            targetJapanese: 'あ',
            pronunciationGuide: '아 (a)',
            ttsClient: tts,
            recorderService: recorder,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('second-lang-tts-normal')));
    await tester.pump();
    expect(find.textContaining('일본어 음성(ja-JP)이 없어'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('second-lang-record-btn')));
    await tester.pump();
    expect(find.textContaining('마이크 권한이 필요합니다'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('second-lang-stt-btn')));
    await tester.pump();
    expect(find.textContaining('음성 인식이 지원되지 않아요'), findsOneWidget);
  });
}
