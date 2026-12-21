import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/sentence_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/vocab_practice_screen.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTts implements JapaneseTtsClient {
  final spoken = <String>[];
  @override
  Future<bool> speakNormal(String text) async {
    spoken.add(text);
    return true;
  }

  @override
  Future<bool> speakSlow(String text) async {
    spoken.add(text);
    return true;
  }

  @override
  Future<void> stop() async {}
}

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final existing = paths.where((p) => File(p).existsSync()).toList();
    if (existing.isEmpty) return;
    final loader = FontLoader(family);
    for (final p in existing) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  const win = r'C:\Windows\Fonts';
  await load('CaptureKo', [
    'assets/fonts/worksheet/GothicA1-Regular.ttf',
    'assets/fonts/worksheet/GothicA1-Bold.ttf',
    'assets/fonts/elem_ko/GothicA1-ExtraBold.ttf',
    'assets/fonts/worksheet/NotoSansKR-Hanja-Regular.ttf',
    r'C:\Windows\Fonts\YuGothM.ttc',
  ]);
  await load('Malgun Gothic', ['$win\\malgun.ttf', '$win\\malgunbd.ttf']);
  await load('Yu Gothic', ['$win\\YuGothM.ttc', '$win\\YuGothR.ttc']);
  // 버튼·앱바 글자 스타일은 글꼴을 지정하지 않아 앱의 대체 글꼴 이름을 따른다.
  await load('Roboto', ['$win\\malgun.ttf']);
  await load('Noto Sans KR', ['$win\\malgun.ttf']);
  await load('Noto Sans JP', ['$win\\YuGothM.ttc']);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await load('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}

final _captureKey = GlobalKey();

Future<void> _capture(WidgetTester tester, String name) async {
  final dir = Platform.environment['SL_CAPTURE_DIR'];
  if (dir == null || dir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary =
        _captureKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(dir).createSync(recursive: true);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<SharedPreferences> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(1280, 760),
  Map<String, Object> initial = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          typography: Typography.material2021(
            platform: TargetPlatform.windows,
          ),
          fontFamily: 'CaptureKo',
          fontFamilyFallback: const ['Malgun Gothic', 'Yu Gothic'],
        ),
        home: RepaintBoundary(key: _captureKey, child: child),
      ),
    ),
  );
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 150)),
  );
  await tester.pumpAndSettle();
  return prefs;
}

Future<VocabConversationUnit> _unit(WidgetTester tester, String id) async {
  late SecondLanguageCatalog catalog;
  await tester.runAsync(() async {
    catalog = await SecondLanguageRepository().loadCatalog();
  });
  return catalog.vocabUnits.firstWhere((u) => u.id == id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  test('중등·고등 교과서 일본어 전체 14단원 Step 데이터가 무결하게 로드된다', () async {
    final catalog = await SecondLanguageRepository().loadCatalog();
    final schoolUnits = catalog.vocabUnits
        .where((u) => u.id.startsWith('school_'))
        .toList();
    expect(schoolUnits.length, 14);
    expect(
      schoolUnits.map((u) => u.id).toList(),
      List.generate(14, (i) => 'school_ja_${(i + 1).toString().padLeft(2, '0')}'),
    );

    final kanjiIds = {
      for (final u in catalog.kanjiUnits)
        for (final e in u.entries) e.id,
    };

    for (final unit in schoolUnits) {
      expect(unit.isReady, isTrue, reason: unit.id);
      expect(unit.hasStepLesson, isTrue, reason: unit.id);
      expect(unit.conceptCards, isNotEmpty, reason: unit.id);
      expect(
        unit.lesson.dialogue.length,
        inInclusiveRange(5, 6),
        reason: unit.id,
      );
      expect(
        unit.lesson.dialogue
            .where((t) => t.alternativeResponses.length >= 2)
            .length,
        greaterThanOrEqualTo(2),
        reason: unit.id,
      );
      expect(unit.lesson.patternExamples.length, inInclusiveRange(4, 5), reason: unit.id);
      expect(unit.lesson.vocabulary.length, greaterThanOrEqualTo(8), reason: unit.id);
      for (final v in unit.lesson.vocabulary) {
        for (final kid in v.kanjiIds) {
          expect(kanjiIds, contains(kid), reason: '${unit.id}:${v.word}:$kid');
        }
      }
      expect(unit.lesson.commonMistakes.length, inInclusiveRange(2, 3), reason: unit.id);
      expect(unit.lesson.sentenceBuilds.length, 4, reason: unit.id);
      for (final b in unit.lesson.sentenceBuilds) {
        for (final token in b.answer) {
          expect(b.tokens, contains(token), reason: b.id);
        }
      }
      for (final key in ['vocab', 'dialogue', 'pattern', 'build', 'quiz']) {
        expect(unit.lesson.stepGuides[key], isNotEmpty, reason: '${unit.id}:$key');
      }
      expect(unit.lesson.linkedKanji, isNotEmpty, reason: unit.id);
      for (final k in unit.lesson.linkedKanji) {
        expect(kanjiIds, contains(k.kanjiId), reason: '${unit.id}:${k.kanjiId}');
        expect(
          catalog.kanjiUnits.any(
            (u) => u.id == k.unitId && u.entries.any((e) => e.id == k.kanjiId),
          ),
          isTrue,
          reason: '${unit.id}:${k.kanjiId}',
        );
      }
      final listening = unit.questions.where((q) => q.isListening).toList();
      expect(listening.length, greaterThanOrEqualTo(2), reason: unit.id);
      for (final q in listening) {
        expect(q.ttsText, isNotEmpty, reason: q.id);
        expect(q.prompt.contains(q.ttsText!), isFalse, reason: q.id);
      }
    }
  });

  testWidgets('허브: 한자 탭이 분리되고 기초 탭에는 문형 단원만 보인다', (tester) async {
    await _pump(tester, const SecondLanguageHubScreen());
    for (final label in ['1단계 · 입문', '2단계 · 기초', '한자', '3단계 · 실전']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    await tester.tap(find.text('2단계 · 기초').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('명사문과 지시어'), findsWidgets);
    expect(find.textContaining('기초 한자'), findsNothing);
    await _capture(tester, 'hub_school_tab');

    await tester.tap(find.text('한자').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('기초 한자'), findsWidgets);
    expect(find.textContaining('명사문과 지시어'), findsNothing);
    await _capture(tester, 'hub_kanji_tab');
    expect(tester.takeException(), isNull);
  });

  testWidgets('허브: 교과서 일본어 단원은 새 5-Step 화면으로 열린다', (tester) async {
    await _pump(tester, const SecondLanguageHubScreen());
    // 개발자 잠금 해제로 앞 단계 진도와 관계없이 기초 단원을 연다.
    await tester.pumpWidget(const SizedBox());
    await _pump(
      tester,
      const SecondLanguageHubScreen(),
      initial: {'google_user_email': 'morpheschool@gmail.com'},
    );
    final bypass = find.byKey(const ValueKey('second-lang-bypass'));
    if (bypass.evaluate().isNotEmpty) {
      await tester.tap(bypass);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('2단계 · 기초').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('명사문과 지시어').first);
    await tester.pumpAndSettle();
    final stage = find.textContaining('Step 학습');
    expect(stage, findsWidgets);
    await tester.ensureVisible(stage.first);
    await tester.tap(stage.first);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SentenceStudyScreen), findsOneWidget);
    expect(find.byType(VocabPracticeScreen), findsNothing);
  });

  testWidgets('시범 단원: Step 1 핵심 단어 · 아이우에오식 한 단어씩 · 좌우 배치', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    final tts = _FakeTts();
    await _pump(
      tester,
      SentenceStudyScreen(unit: unit, ttsClient: tts, leftHanded: false),
    );
    for (final label in [
      'Step 1 핵심 단어',
      'Step 2 상황 대화',
      'Step 3 핵심 문형 · 실수 교정',
      'Step 4 문장 조합',
      'Step 5 확인 퀴즈',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.byKey(const ValueKey('second-lang-back')), findsOneWidget);
    expect(find.byKey(const ValueKey('second-lang-top-prev')), findsOneWidget);
    expect(find.byKey(const ValueKey('second-lang-top-next')), findsOneWidget);
    expect(find.byKey(const ValueKey('second-lang-font-smaller')), findsOneWidget);
    expect(find.byKey(const ValueKey('second-lang-font-larger')), findsOneWidget);

    final study = tester.getCenter(
      find.byKey(const ValueKey('sentence-step-study-panel')),
    );
    final explain = tester.getCenter(
      find.byKey(const ValueKey('sentence-step-explain-panel')),
    );
    expect(study.dx, lessThan(explain.dx));

    final words = unit.lesson.vocabulary;
    String current() => tester
        .widget<Text>(find.byKey(const ValueKey('sentence-word-current')))
        .data!;
    // 한 번에 한 단어만 보인다.
    expect(current(), words[0].word);
    expect(find.byKey(const ValueKey('sentence-word-current')), findsOneWidget);
    expect(find.byKey(const ValueKey('sentence-word-guide-text')), findsOneWidget);
    final pad = find.byKey(const ValueKey('sentence-word-pad-0'));
    expect(pad, findsOneWidget);

    // 따라쓰기: 패드를 끌면 획이 남고 「지우기」로 지운다.
    await tester.drag(pad, const Offset(60, 40));
    await tester.pumpAndSettle();
    final clear = find.byKey(const ValueKey('sentence-word-clear'));
    expect(tester.widget<OutlinedButton>(clear).onPressed, isNotNull);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(clear).onPressed, isNull);

    // 흐린 글자 숨기기 / 보기
    await tester.tap(find.byKey(const ValueKey('sentence-word-guide-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sentence-word-guide-text')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sentence-word-guide-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sentence-word-guide-text')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sentence-word-0-normal')));
    await tester.pump();
    expect(tts.spoken, contains(words[0].word));

    // 오른쪽 호롱이 「다음 단어」로 다음 단어로 넘어간다.
    await tester.tap(find.byKey(const ValueKey('sentence-word-next')));
    await tester.pumpAndSettle();
    expect(current(), words[1].word);
    expect(find.byKey(const ValueKey('sentence-word-pad-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sentence-word-chip-0')));
    await tester.pumpAndSettle();
    expect(current(), words[0].word);
    await _capture(tester, 'school_ja_01_step1_core_words');

    await tester.tap(find.byKey(const ValueKey('second-lang-top-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sentence-dialogue-progress')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('시범 단원: Step 1 단어의 연계 한자를 누르면 해당 한자 학습으로 이동', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    await _pump(
      tester,
      SentenceStudyScreen(unit: unit, ttsClient: _FakeTts(), leftHanded: false),
    );
    final index = unit.lesson.vocabulary.indexWhere(
      (w) => w.kanjiIds.contains('kanji_u672c'),
    );
    expect(index, greaterThanOrEqualTo(0));
    final chip = find.byKey(ValueKey('sentence-word-chip-$index'));
    await tester.scrollUntilVisible(
      chip,
      120,
      scrollable: find.descendant(
        of: find.byType(ListView).first,
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(chip);
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('sentence-kanji-kanji_u672c'));
    expect(card, findsOneWidget);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    final screen = tester.widget<KanjiStudyScreen>(find.byType(KanjiStudyScreen));
    expect(screen.initialEntryId, 'kanji_u672c');
    expect(screen.unit.id, 'kanji_basic_10');
  });

  testWidgets('시범 단원: Step 2 상황 대화는 1턴씩 열리고 호롱이 설명이 동기화된다', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    final turns = unit.lesson.dialogue;
    await _pump(
      tester,
      SentenceStudyScreen(
        unit: unit,
        ttsClient: _FakeTts(),
        leftHanded: false,
        initialStep: 1,
      ),
    );
    expect(find.text(turns[0].japanese), findsOneWidget);
    expect(find.text(turns[1].japanese), findsNothing);
    expect(find.text(turns[0].horongTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('sentence-dialogue-play-all')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('sentence-dialogue-next')));
    await tester.pumpAndSettle();
    expect(find.text(turns[0].japanese), findsOneWidget);
    expect(find.text(turns[1].japanese), findsOneWidget);
    expect(find.text(turns[2].japanese), findsNothing);
    expect(find.text(turns[1].horongTitle), findsOneWidget);
    expect(find.text(turns[0].horongTitle), findsNothing);
    expect(turns[1].alternativeResponses.length, greaterThanOrEqualTo(2));
    expect(find.byKey(const ValueKey('sentence-alternatives-card')), findsOneWidget);
    for (final alt in turns[1].alternativeResponses) {
      expect(find.textContaining(alt.impression), findsWidgets, reason: alt.japanese);
    }
    await _capture(tester, 'school_ja_01_step2_dialogue_turn2');

    await tester.tap(find.byKey(const ValueKey('sentence-dialogue-prev')));
    await tester.pumpAndSettle();
    expect(find.text(turns[1].japanese), findsNothing);

    for (var i = 1; i < turns.length; i++) {
      await tester.tap(find.byKey(const ValueKey('sentence-dialogue-next')));
      await tester.pumpAndSettle();
    }
    // 마지막 턴은 목록 아래에 있을 수 있어 대화 목록을 내려서 확인한다.
    await tester.drag(
      find.byKey(ValueKey('sentence-dialogue-list-${turns.length}')),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    // 마지막 턴 문장은 「다양한 대답」 카드에도 실릴 수 있다.
    expect(find.text(turns.last.japanese, skipOffstage: false), findsWidgets);
    expect(find.byKey(const ValueKey('sentence-dialogue-play-all')), findsOneWidget);

    // 「전체 보기」 토글
    await tester.tap(find.byKey(const ValueKey('sentence-dialogue-show-all')));
    await tester.pumpAndSettle();
    expect(find.text(turns.last.japanese, skipOffstage: false), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('시범 단원: Step 3 핵심 문형 · 한국인 실수 교정 카드', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    expect(unit.lesson.commonMistakes.length, greaterThanOrEqualTo(2));
    await _pump(
      tester,
      SentenceStudyScreen(
        unit: unit,
        ttsClient: _FakeTts(),
        leftHanded: false,
        initialStep: 2,
      ),
    );
    final title = find.byKey(const ValueKey('sentence-mistakes-title'));
    expect(title, findsOneWidget);
    final examples = find.text('대표 예문');
    await tester.dragUntilVisible(
      examples,
      find.ancestor(of: title, matching: find.byType(Scrollable)).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(examples, findsOneWidget);
    await tester.dragUntilVisible(
      title,
      find.ancestor(of: examples, matching: find.byType(Scrollable)).first,
      const Offset(0, 200),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < unit.lesson.commonMistakes.length; i++) {
      expect(find.byKey(ValueKey('sentence-mistake-$i'), skipOffstage: false), findsOneWidget);
    }
    expect(find.text('❌ 흔한 실수', skipOffstage: false), findsWidgets);
    expect(find.text('⭕ 자연스러운 표현', skipOffstage: false), findsWidgets);
    await tester.scrollUntilVisible(
      examples,
      200,
      scrollable: find.ancestor(of: title, matching: find.byType(Scrollable)).first,
    );
    expect(examples, findsOneWidget);
    await tester.dragUntilVisible(
      examples,
      find.ancestor(of: title, matching: find.byType(Scrollable)).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(examples, findsOneWidget);
    await tester.dragUntilVisible(
      title,
      find.ancestor(of: examples, matching: find.byType(Scrollable)).first,
      const Offset(0, 200),
    );
    await tester.pumpAndSettle();
    await _capture(tester, 'school_ja_01_step3_pattern_mistakes');
    expect(tester.takeException(), isNull);
  });

  testWidgets('시범 단원: 왼손잡이면 호롱이 설명이 왼쪽', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    await _pump(
      tester,
      SentenceStudyScreen(unit: unit, ttsClient: _FakeTts(), leftHanded: true),
    );
    final study = tester.getCenter(
      find.byKey(const ValueKey('sentence-step-study-panel')),
    );
    final explain = tester.getCenter(
      find.byKey(const ValueKey('sentence-step-explain-panel')),
    );
    expect(explain.dx, lessThan(study.dx));
  });

  testWidgets('시범 단원: Step 4 문장 조합 정답·오답 피드백', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    await _pump(
      tester,
      SentenceStudyScreen(
        unit: unit,
        ttsClient: _FakeTts(),
        leftHanded: false,
        initialStep: 3,
      ),
    );
    final item = unit.lesson.sentenceBuilds.first;

    Future<void> tapToken(String token, {bool skipUsed = true}) async {
      for (var i = 0; i < item.tokens.length; i++) {
        final f = find.byKey(ValueKey('sentence-build-token-$i'));
        if (f.evaluate().isEmpty) continue;
        if (tester.widget<Material>(f).child is InkWell &&
            item.tokens[i] == token) {
          await tester.tap(f);
          await tester.pumpAndSettle();
          return;
        }
      }
      fail('token $token not found');
    }

    // 틀린 순서: 마지막 토큰부터
    for (final token in item.answer.reversed) {
      await tapToken(token);
    }
    await tester.tap(find.byKey(const ValueKey('sentence-build-check')));
    await tester.pumpAndSettle();
    expect(find.text('호롱 · 다시 볼까요?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sentence-build-reset')));
    await tester.pumpAndSettle();
    for (final token in item.answer) {
      await tapToken(token);
    }
    await _capture(tester, 'school_ja_01_step4_build_before_check');
    await tester.tap(find.byKey(const ValueKey('sentence-build-check')));
    await tester.pumpAndSettle();
    expect(find.text('호롱 · 정답!'), findsOneWidget);
    expect(find.text('맞힌 문장 1 / ${unit.lesson.sentenceBuilds.length}'), findsOneWidget);
    await _capture(tester, 'school_ja_01_step4_sentence_build');
    expect(tester.takeException(), isNull);
  });

  testWidgets('시범 단원: Step 5 확인 퀴즈 두 번 탭 채점과 결과 기록', (tester) async {
    final unit = await _unit(tester, 'school_ja_01');
    final prefs = await _pump(
      tester,
      SentenceStudyScreen(
        unit: unit,
        ttsClient: _FakeTts(),
        leftHanded: false,
        initialStep: 4,
      ),
    );
    for (var q = 0; q < unit.questions.length; q++) {
      final item = unit.questions[q];
      if (item.isListening) {
        expect(find.text('듣기 문제 · 소리를 듣고 알맞은 답을 골라요.'), findsOneWidget);
      }
      final choice = find.byKey(
        ValueKey('sentence-quiz-choice-${item.correctIndex}'),
      );
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sentence-quiz-explanation')), findsNothing);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sentence-quiz-explanation')), findsOneWidget);
      final next = find.byKey(const ValueKey('sentence-quiz-next'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('sentence-quiz-result')), findsOneWidget);
    expect(
      prefs.getInt('classroom_result_v1:second_language:school_ja_01:quiz'),
      100,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('고등 일본어 14단원(기본 경어)도 5-Step 화면으로 정상 로드된다', (tester) async {
    final unit = await _unit(tester, 'school_ja_14');
    final tts = _FakeTts();
    await _pump(
      tester,
      SentenceStudyScreen(unit: unit, ttsClient: tts, leftHanded: false),
    );
    expect(find.text('Step 1 핵심 단어'), findsWidgets);
    expect(find.text('Step 5 확인 퀴즈'), findsWidgets);
    expect(find.byKey(const ValueKey('sentence-word-current')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
