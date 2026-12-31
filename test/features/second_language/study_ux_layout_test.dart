import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/kana_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/vocab_practice_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/stroke_tracing_canvas.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _down = [Offset(.5, .15), Offset(.5, .85)];

const _kanaUnit = KanaUnit(
  id: 'ux_kana',
  number: 1,
  title: '히라가나 あ행',
  script: KanaScript.hiragana,
  summary: '',
  characters: [
    KanaCharacter(
      id: 'ux_a',
      char: 'あ',
      script: KanaScript.hiragana,
      rowId: 'ux_kana',
      romaji: 'a',
      koreanPronunciation: '아',
      mnemonic: '사과에 꼬치를 꽂은 모양! 아(a) 하고 한입!',
      strokes: [StrokeGuide(points: _down)],
      examples: [
        LanguageExampleWord(
          word: 'あめ',
          reading: '아메',
          romaji: 'ame',
          meaningKo: '비 · 사탕',
        ),
      ],
    ),
    KanaCharacter(
      id: 'ux_i',
      char: 'い',
      script: KanaScript.hiragana,
      rowId: 'ux_kana',
      romaji: 'i',
      koreanPronunciation: '이',
      strokes: [StrokeGuide(points: _down)],
    ),
    KanaCharacter(
      id: 'ux_u',
      char: 'う',
      script: KanaScript.hiragana,
      rowId: 'ux_kana',
      romaji: 'u',
      koreanPronunciation: '우',
      strokes: [StrokeGuide(points: _down)],
    ),
    KanaCharacter(
      id: 'ux_e',
      char: 'え',
      script: KanaScript.hiragana,
      rowId: 'ux_kana',
      romaji: 'e',
      koreanPronunciation: '에',
      strokes: [StrokeGuide(points: _down)],
    ),
    KanaCharacter(
      id: 'ux_o',
      char: 'お',
      script: KanaScript.hiragana,
      rowId: 'ux_kana',
      romaji: 'o',
      koreanPronunciation: '오',
      strokes: [StrokeGuide(points: _down)],
    ),
  ],
);

const _kanjiUnit = KanjiUnit(
  id: 'ux_kanji',
  number: 1,
  title: '기초 한자',
  summary: '',
  entries: [
    KanjiEntry(
      id: 'ux_kawa',
      char: '川',
      koreanHunEum: '내 천',
      radical: '巛',
      radicalMeaning: '내',
      onyomi: ['セン'],
      kunyomi: ['かわ'],
      jlptLevel: 'N5',
      strokes: [StrokeGuide(points: _down)],
    ),
    KanjiEntry(
      id: 'ux_yama',
      char: '山',
      koreanHunEum: '메 산',
      radical: '山',
      radicalMeaning: '메',
      onyomi: ['サン'],
      kunyomi: ['やま'],
      jlptLevel: 'N5',
      strokes: [StrokeGuide(points: _down)],
    ),
  ],
);

class _MockInk implements JapaneseInkRecognizer {
  _MockInk({this.supported = true, this.nextCandidates});

  final bool supported;
  List<String>? nextCandidates;
  int calls = 0;

  @override
  bool get isSupported => supported;

  @override
  Future<List<String>> recognizeCandidates(
    List<List<Offset>> strokes,
    Size canvasSize,
  ) async {
    calls++;
    return nextCandidates ?? const [];
  }

  @override
  Future<void> dispose() async {}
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

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(1024, 480),
  Map<String, Object> prefs = const {},
  ThemeData? theme,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      child: MaterialApp(theme: theme ?? ThemeData.dark(), home: home),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _drawDownStroke(WidgetTester tester) async {
  final pad = find.byKey(const ValueKey('second-lang-tracing-pad'));
  final rect = tester.getRect(pad);
  final gesture = await tester.startGesture(
    rect.topLeft + Offset(rect.width * .5, rect.height * .15),
  );
  await tester.pump();
  for (var i = 1; i <= 14; i++) {
    await gesture.moveBy(Offset(0, rect.height * .05));
    await tester.pump();
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

Widget _kana({bool? leftHanded, JapaneseInkRecognizer? ink}) => KanaStudyScreen(
  unit: _kanaUnit,
  ttsClient: _Tts(),
  recorderService: _Recorder(),
  inkRecognizer: ink ?? _MockInk(supported: false),
  leftHanded: leftHanded,
);

Widget _kanji({bool? leftHanded, JapaneseInkRecognizer? ink}) =>
    KanjiStudyScreen(
      unit: _kanjiUnit,
      ttsClient: _Tts(),
      recorderService: _Recorder(),
      inkRecognizer: ink ?? _MockInk(supported: false),
      leftHanded: leftHanded,
    );

void main() {
  testWidgets('따라쓰기 캔버스 위 세로 드래그는 바깥 스크롤을 움직이지 않고 획으로 기록된다', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final active = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: controller,
            child: Column(
              children: [
                StrokeTracingCanvas(
                  character: 'い',
                  strokes: const [StrokeGuide(points: _down)],
                  onTracingActiveChanged: active.add,
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    await _drawDownStroke(tester);

    expect(controller.offset, 0, reason: '캔버스 드래그가 바깥 스크롤로 새면 안 된다');
    expect(find.textContaining('따라쓰기 완료!'), findsOneWidget);
    expect(active, [true, false]);

    // 안내 줄이 글씨판 위로 올라가 화면 가운데가 글씨판 안이 되었으므로, 글씨판 아래 바깥에서 끈다.
    final padBottom = tester.getRect(find.byKey(const ValueKey('second-lang-tracing-pad'))).bottom;
    await tester.dragFrom(Offset(400, padBottom + 60), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('수학 템플릿 가로 화면: 기본(오른손잡이)은 필기가 왼쪽, 호롱이 설명이 오른쪽', (
    tester,
  ) async {
    await _pump(tester, _kana(leftHanded: false));
    expect(
      find.byKey(const ValueKey('second-lang-layout-right-handed')),
      findsOneWidget,
    );
    final tracing = tester.getRect(
      find.byKey(const ValueKey('second-lang-tracing-panel')),
    );
    final explain = tester.getRect(
      find.byKey(const ValueKey('second-lang-explain-panel')),
    );
    expect(tracing.left, lessThan(explain.left));
    expect(find.text('호롱이의 모양 힌트'), findsOneWidget);
    expect(find.text('Step 1 あ'), findsOneWidget);
    expect(find.text('마무리 테스트'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('수학 템플릿 가로 화면: 왼손잡이면 호롱이 설명이 왼쪽, 필기가 오른쪽', (
    tester,
  ) async {
    await _pump(tester, _kana(leftHanded: true));
    expect(
      find.byKey(const ValueKey('second-lang-layout-left-handed')),
      findsOneWidget,
    );
    final tracing = tester.getRect(
      find.byKey(const ValueKey('second-lang-tracing-panel')),
    );
    final explain = tester.getRect(
      find.byKey(const ValueKey('second-lang-explain-panel')),
    );
    expect(explain.left, lessThan(tracing.left));
  });

  testWidgets('한자 가로 화면: 저장된 왼손잡이 설정을 읽어 좌우를 바꾼다', (tester) async {
    await _pump(tester, _kanji(), prefs: {'left_handed': true});
    expect(
      find.byKey(const ValueKey('second-lang-layout-left-handed')),
      findsOneWidget,
    );
    final tracing = tester.getRect(
      find.byKey(const ValueKey('second-lang-tracing-panel')),
    );
    final explain = tester.getRect(
      find.byKey(const ValueKey('second-lang-explain-panel')),
    );
    expect(explain.left, lessThan(tracing.left));
  });

  testWidgets('한자 가로 화면: 설정이 없으면 오른손잡이 기본 배치', (tester) async {
    await _pump(tester, _kanji());
    expect(
      find.byKey(const ValueKey('second-lang-layout-right-handed')),
      findsOneWidget,
    );
  });

  testWidgets('상단 바 & 하단 Step 바: 잉크색 대비, 글씨 크기, 이전/다음 이동', (
    tester,
  ) async {
    await _pump(tester, _kana(leftHanded: false));
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.foregroundColor, SecondLanguageChrome.ink);
    expect(appBar.iconTheme?.color, SecondLanguageChrome.ink);

    final prev = find.byKey(const ValueKey('second-lang-prev-item'));
    final next = find.byKey(const ValueKey('second-lang-next-item'));
    expect(tester.widget<OutlinedButton>(prev).onPressed, isNull);
    expect(tester.widget<FilledButton>(next).onPressed, isNotNull);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(prev).onPressed, isNotNull);
    expect(find.text('Step 2 / 6'), findsOneWidget);

    final scaleBefore = MediaQuery.of(
      tester.element(find.text('호롱이의 모양 힌트')),
    ).textScaler.scale(10);
    await tester.tap(find.byKey(const ValueKey('second-lang-font-larger')));
    await tester.pumpAndSettle();
    final scaleAfter = MediaQuery.of(
      tester.element(find.text('호롱이의 모양 힌트')),
    ).textScaler.scale(10);
    expect(scaleAfter, greaterThan(scaleBefore));
  });

  testWidgets('순차 필기 훈련: 그림자 3회 → 그림자 없이 필기 인식 2회 → 행 마무리 5글자 테스트', (
    tester,
  ) async {
    final ink = _MockInk(supported: true, nextCandidates: ['あ']);
    await _pump(tester, _kana(leftHanded: false, ink: ink));

    // 1단계: 그림자 따라쓰기 3회
    expect(find.textContaining('그림자 따라쓰기 (1 / 3)'), findsOneWidget);
    await _drawDownStroke(tester);
    expect(find.textContaining('그림자 따라쓰기 (2 / 3)'), findsOneWidget);
    await _drawDownStroke(tester);
    expect(find.textContaining('그림자 따라쓰기 (3 / 3)'), findsOneWidget);
    await _drawDownStroke(tester);

    // 2단계: 그림자 없이 필기 인식 2회 (자동 전환 + 핵심 표시에서 글자 숨김)
    expect(find.textContaining('그림자 없이 필기 인식 (1 / 2)'), findsOneWidget);
    // 띠 아래 중간 행(발음 표기·총 N획·느리게)은 제거되었고, 듣기는 진한 띠 오른쪽에 있다.
    expect(find.text('?  ·  아 [a]'), findsNothing);
    expect(find.textContaining('총 3획'), findsNothing);
    expect(find.text('느리게'), findsNothing);
    expect(find.byKey(const ValueKey('second-lang-banner-listen')), findsOneWidget);

    await _drawDownStroke(tester);
    await tester.tap(find.byKey(const ValueKey('second-lang-ink-check')));
    await tester.pumpAndSettle();
    expect(find.textContaining('그림자 없이 필기 인식 (2 / 2)'), findsOneWidget);

    await _drawDownStroke(tester);
    await tester.tap(find.byKey(const ValueKey('second-lang-ink-check')));
    await tester.pumpAndSettle();
    expect(find.textContaining('글자 학습 완료!'), findsOneWidget);

    // 3단계: 행 마무리 5글자 순차 필기 테스트
    await tester.tap(find.byKey(const ValueKey('second-lang-step-chip-test')));
    await tester.pumpAndSettle();
    expect(find.textContaining('행 마무리 필기 테스트 · 문제 1 / 5'), findsOneWidget);

    // 오답 시 현재 문제 유지
    ink.nextCandidates = ['い'];
    await _drawDownStroke(tester);
    await tester.tap(find.byKey(const ValueKey('second-lang-ink-check')));
    await tester.pumpAndSettle();
    expect(find.textContaining('행 마무리 필기 테스트 · 문제 1 / 5'), findsOneWidget);

    // 5글자 순차 정답 통과
    const targets = ['あ', 'い', 'う', 'え', 'お'];
    for (var i = 0; i < targets.length; i++) {
      ink.nextCandidates = [targets[i]];
      await _drawDownStroke(tester);
      await tester.tap(find.byKey(const ValueKey('second-lang-ink-check')));
      await tester.pumpAndSettle();
    }
    expect(
      find.byKey(const ValueKey('second-lang-final-test-passed')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('세로 좁은 화면: 필기 연습 / 호롱이 설명 탭 전환', (tester) async {
    await _pump(tester, _kana(leftHanded: false), size: const Size(420, 860));
    expect(
      find.byKey(const ValueKey('second-lang-layout-portrait')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('second-lang-tracing-pad')), findsOneWidget);

    await tester.tap(find.text('호롱이 설명 · 단어'));
    await tester.pumpAndSettle();
    expect(find.text('호롱이의 모양 힌트'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('전역 다크 테마에서도 어휘·독해 밝은 카드 본문이 진한 잉크색이다', (
    tester,
  ) async {
    const vocabUnit = VocabConversationUnit(
      id: 'dark_vocab',
      number: 1,
      title: '인사 표현',
      summary: '입문',
      conceptCards: [
        LanguageGuideCard(title: '아침 인사', text: 'おはようございます라고 인사해요.'),
      ],
      words: [
        LanguageExampleWord(
          word: 'おはよう',
          reading: '오하요',
          romaji: 'ohayou',
          meaningKo: '안녕',
        ),
      ],
    );
    await _pump(
      tester,
      VocabPracticeScreen(
        unit: vocabUnit,
        ttsClient: _Tts(),
        recorderService: _Recorder(),
      ),
      theme: ThemeData.dark(),
    );
    final conceptTitle = tester.widget<Text>(
      find.byKey(const ValueKey('second-lang-concept-title')),
    );
    expect(conceptTitle.style?.color, SecondLanguageChrome.ink);

    await _pump(
      tester,
      ReadingQuizScreen(
        title: '다크테마 퀴즈',
        unitId: 'q1',
        accentColor: SecondLanguageChrome.seal,
        ttsClient: _Tts(),
        items: const [
          ReadingQuizItem(
            id: 'qi1',
            prompt: 'あ의 발음은?',
            choices: ['아', '이'],
            correctIndex: 0,
            explanation: 'あ는 아라고 읽어요.',
          ),
        ],
      ),
      theme: ThemeData.dark(),
    );
    final choiceHeader = tester.widget<Text>(find.text('보기'));
    expect(choiceHeader.style?.color, SecondLanguageChrome.ink);
  });

  testWidgets('허브: 앱바 잉크색, 단계 탭과 진도·이어서 하기가 한 줄', (tester) async {
    await _pump(tester, const SecondLanguageHubScreen());
    for (
      var k = 0;
      k < 40 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      k++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.foregroundColor, const Color(0xFF2A241C));
    expect(find.byTooltip('가나 도감'), findsOneWidget);
    final tab = tester.getCenter(find.text('1단계 · 입문').first);
    final cont = tester.getCenter(
      find.byKey(const ValueKey('second-lang-continue')),
    );
    expect((tab.dy - cont.dy).abs(), lessThan(24));
    expect(find.textContaining('전체 진척도'), findsNothing);
  });
}
