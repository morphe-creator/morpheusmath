import 'dart:ui' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/tts/english_reading_voice.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/elementary_horongi_game_screen.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_eraser_guided_screen.dart';

Finder k(String key) => find.byKey(ValueKey(key));

Future<void> tapVisible(WidgetTester t, String id) async {
  final target = k(id);
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

Map<String, Object> sample(int grade) => {
  'grade': grade,
  'title': 'Practice $grade',
  'scene': 'Watch the garden.',
  'image': 'grade$grade.webp',
  'hotspot': [.7, .6, .1, .1],
  'audioLines': ['The flower is red.', 'The pot is green.'],
  'note': 'Look at each noun.',
  'question': 'What is red?',
  'choices': ['The pot', 'The flower'],
  'answer': 1,
  'feedback': 'The flower is red.',
  'findLine': 'Found!',
};

void main() {
  testWidgets('legacy grade six speed menu and bilingual line order', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(1000, 500));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final lessons = await t.runAsync(
      () async => ElementaryEnglishLesson.parseCatalog(
        await rootBundle.loadString(
          'assets/english_reading/elementary_pilot.json',
        ),
      ),
    );
    final lesson = lessons!.last;
    final spoken = <String>[];
    final rates = <double>[];
    await t.pumpWidget(
      MaterialApp(
        home: ElementaryEnglishLessonScreen(
          lesson: lesson,
          sceneImage: const ColoredBox(color: Colors.white),
          speak: (_) async {},
          speakAtRate: (line, rate, guard) async {
            if (guard()) {
              spoken.add('EN:$line');
              rates.add(rate);
            }
          },
          speakKoreanAtRate: (line, rate, guard) async {
            if (guard()) {
              spoken.add('KO:$line');
              rates.add(rate);
            }
          },
          stopSpeaking: () async {},
          correctSound: () async {},
        ),
      ),
    );
    await tapVisible(t, 'english-reading-start-script');
    for (final speed in [0.5, 0.75, 1.0, 1.25, 1.5]) {
      await t.tap(k('english-reading-speed'));
      await t.pumpAndSettle();
      for (final v in [0.5, 0.75, 1.0, 1.25, 1.5]) {
        expect(k('english-reading-speed-$v'), findsOneWidget);
      }
      await t.tap(k('english-reading-speed-$speed'));
      await t.pumpAndSettle();
      spoken.clear();
      rates.clear();
      await tapVisible(t, 'english-reading-listen-0');
      expect(spoken, ['EN:${lesson.audioLines.first}']);
      expect(rates.single, closeTo(.45 * speed, .00001));
    }
    spoken.clear();
    rates.clear();
    await tapVisible(t, 'english-reading-listen-bilingual');
    expect(spoken, [
      for (var i = 0; i < lesson.audioLines.length; i++) ...[
        'EN:${lesson.audioLines[i]}',
        'KO:${lesson.fullKo[i]}',
      ],
    ]);
    expect(rates.every((r) => (r - .675).abs() < .00001), isTrue);
    expect(t.takeException(), isNull);
  });
  test('catalog has one per grade and rejects off-image hotspots', () {
    final docs = [for (var i = 6; i >= 1; i--) sample(i)];
    final ordered = ElementaryEnglishLesson.parseCatalog(
      jsonEncode({'lessons': docs}),
    );
    expect(ordered.map((e) => e.grade), [1, 2, 3, 4, 5, 6]);
    expect(ordered.first.answer, 1);
    docs.first['hotspot'] = [.8, .2, .5, .1];
    expect(
      () => ElementaryEnglishLesson.parseCatalog(jsonEncode({'lessons': docs})),
      throwsFormatException,
    );
  });

  test(
    'bundled pilot has six readable lesson images and one answer per lesson',
    () async {
      final catalog = ElementaryEnglishLesson.parseCatalog(
        await rootBundle.loadString(
          'assets/english_reading/elementary_pilot.json',
        ),
      );
      for (final lesson in catalog) {
        final webp = await rootBundle.load(
          'assets/english_reading/${lesson.image}',
        );
        expect(webp.getUint32(0), 0x52494646);
        expect(webp.getUint32(8), 0x57454250);
        final codec = await ui.instantiateImageCodec(
          webp.buffer.asUint8List(webp.offsetInBytes, webp.lengthInBytes),
          targetWidth: 96,
        );
        final frame = await codec.getNextFrame();
        expect(frame.image.width / frame.image.height, closeTo(16 / 9, .1));
        frame.image.dispose();
        codec.dispose();
        expect(lesson.choices[lesson.answer], isNotEmpty);
        expect(lesson.audioLines, isNotEmpty);
      }
    },
  );

  testWidgets(
    'actual English hub opens live grade lessons and the final game',
    (t) async {
      await t.binding.setSurfaceSize(const Size(1000, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      // 허브·수업 흐름 검사라 초등 영어 독해 전단원 이용권을 가진 상태로 연다.
      SharedPreferences.setMockInitialValues({
        'direct_content_unlocks_v1': <String>[
          'learningPass:elem_english_reading:all',
        ],
      });
      final spoken = <String>[];
      final tts = _FixtureTts(spoken);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const ClassroomHubScreen.english(),
          ),
          GoRoute(
            path: AppRoutes.elementaryEnglishReading,
            builder: (context, state) => const ElementaryEnglishReadingScreen(
              enableReviewedPreview: false,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.runAsync(() async {
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              wordTtsServiceProvider.overrideWithValue(tts),
              quizSoundServiceProvider.overrideWithValue(_FixtureSounds()),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        final entrance = find.text('영어 독해 훈련소');
        await t.pump(const Duration(milliseconds: 250));
        await t.ensureVisible(entrance);
        await t.tap(entrance);
        for (
          var i = 0;
          i < 100 && k('english-reading-grade-1').evaluate().isEmpty;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 15));
          await t.pump();
        }
      });
      await t.pumpAndSettle();
      expect(k('english-reading-grade-1'), findsOneWidget);
      expect(k('english-travel-invitation'), findsOneWidget);
      expect(spoken, isEmpty);
      await tapVisible(t, 'english-travel-start');
      expect(k('english-reading-intro'), findsOneWidget);
      expect(k('english-reading-scene'), findsOneWidget);
      expect(k('english-reading-listen-all'), findsNothing);
      expect(k('english-reading-answer-0'), findsNothing);
      expect(spoken, isEmpty);
      await t.pageBack();
      await t.pumpAndSettle();
      await tapVisible(t, 'english-travel-skip');
      expect(k('english-travel-invitation'), findsNothing);
      expect(k('english-reading-grade-1'), findsOneWidget);
      final catalog = await t.runAsync(
        () async => ElementaryEnglishLesson.parseCatalog(
          await rootBundle.loadString(
            'assets/english_reading/elementary_pilot.json',
          ),
        ),
      );
      for (final grade in [1, 3, 4, 5, 6]) {
        final chooseGrade = k('english-reading-grade-$grade');
        await t.ensureVisible(chooseGrade);
        await t.tap(chooseGrade);
        await t.pumpAndSettle();
        expect(k('english-reading-scene'), findsOneWidget);
        expect(k('english-reading-intro'), findsOneWidget);
        expect(find.text(grade == 5 ? '지문 읽기' : '대화 시작'), findsOneWidget);
        final beforeStarting = spoken.length;
        await tapVisible(t, 'english-reading-start-script');
        expect(spoken.length, beforeStarting);
        expect(k('english-reading-script-pane'), findsOneWidget);
        expect(k('english-reading-question-pane'), findsNothing);
        expect(k('english-reading-listen-all'), findsOneWidget);
        final n = spoken.length;
        await t.tap(k('english-reading-listen-0'));
        await t.pumpAndSettle();
        expect(spoken.length, n + 1);
        final correct = catalog!
            .singleWhere((lesson) => lesson.grade == grade)
            .answer;
        await tapVisible(t, 'english-reading-open-questions');
        expect(k('english-reading-script-pane'), findsNothing);
        expect(k('english-reading-question-pane'), findsOneWidget);
        final choice = k('english-reading-answer-$correct');
        await t.ensureVisible(choice);
        await t.tap(choice);
        await t.pumpAndSettle();
        final launch = k('english-reading-stage-game');
        await t.ensureVisible(launch);
        await t.tap(launch);
        await t.pumpAndSettle();
        expect(
          t
              .widget<ElementaryHorongiGameScreen>(
                find.byType(ElementaryHorongiGameScreen),
              )
              .grade,
          grade,
        );
        await t.pageBack();
        await t.pumpAndSettle();
        await t.pageBack();
        await t.pumpAndSettle();
      }
      final grade2 = k('english-reading-grade-2');
      await t.ensureVisible(grade2);
      await t.tap(grade2);
      await t.pumpAndSettle();
      // 2학년 문구점 편은 단계별 안내 수업(EnglishEraserGuidedScreen)으로 열린다.
      expect(find.byType(EnglishEraserGuidedScreen), findsOneWidget);
      expect(k('eraser-next'), findsOneWidget);
      expect(find.text('한국어 듣기'), findsWidgets);
      expect(t.takeException(), isNull);
    },
  );

  test('reviewed assets keep stable IDs and valid transfer routes', () async {
    final source = await rootBundle.loadString(
      'assets/english_reading/elementary_reviewed_preview.json',
    );
    final objects =
        (jsonDecode(source) as Map<String, dynamic>)['lessons'] as List;
    final lessons = objects
        .map((o) => ElementaryEnglishLesson.fromJson(o as Map<String, dynamic>))
        .toList();
    expect(lessons, hasLength(12));
    expect(lessons.take(6).map((e) => e.id), [
      'E1-02',
      'E2-06',
      'E3-05',
      'E4-05',
      'E5-05',
      'E6-03',
    ]);
    expect(lessons.take(6).map((e) => e.answer), [2, 0, 1, 2, 0, 1]);
    expect(lessons.take(6).map((e) => e.transfer!.steps.length), [
      1,
      1,
      3,
      2,
      4,
      2,
    ]);
    expect(lessons[1].transfer!.steps.single.clarify.keys.toSet(), {0, 2});
    expect(lessons[2].transfer!.map[1][1], '┼');
    expect(lessons[2].transfer!.map[1][0], '①');
    expect(lessons[5].choices, hasLength(4));
    expect(lessons[5].audioLines.first, contains('Room 12'));
    expect(lessons[5].audioLines.last, contains('the same room'));
  });

  testWidgets(
    'new class episodes, reply clarification, transfer and local resume work',
    (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => t.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({
        'direct_content_unlocks_v1': <String>[
          'learningPass:elem_english_reading:all',
        ],
      });
      final spoken = <String>[];
      Widget makeApp() => ProviderScope(
        overrides: [
          wordTtsServiceProvider.overrideWithValue(_FixtureTts(spoken)),
          quizSoundServiceProvider.overrideWithValue(_FixtureSounds()),
        ],
        child: const MaterialApp(
          home: ElementaryEnglishReadingScreen(enableReviewedPreview: true),
        ),
      );
      Future<void> waitForReading() async {
        await t.runAsync(() async {
          for (
            var n = 0;
            n < 600 && k('english-reading-grade-1').evaluate().isEmpty;
            n++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 25));
            await t.pump();
          }
        });
        await t.pumpAndSettle();
      }

      await t.pumpWidget(makeApp());
      await waitForReading();
      await tapVisible(t, 'english-travel-skip');
      final ids = ['E1-02', 'E2-06', 'E3-05', 'E4-05', 'E5-05', 'E6-03'];
      final key = [2, 0, 1, 2, 0, 1];
      final answers = [
        [1],
        [1],
        [1, 2, 0],
        [1, 2],
        [2, 0, 1, 0],
        [1, 2],
      ];
      for (var i = 0; i < 6; i++) {
        await tapVisible(t, 'english-reading-grade-${i + 1}');
        expect(k('english-reading-episode-E${i + 1}-01'), findsOneWidget);
        await tapVisible(t, 'english-reading-episode-${ids[i]}');
        expect(k('english-reading-preview-scene'), findsOneWidget);
        await tapVisible(t, 'english-reading-start-script');
        await tapVisible(t, 'english-reading-listen-0');
        await tapVisible(t, 'english-reading-open-questions');
        await tapVisible(t, 'english-reading-answer-${key[i]}');
        expect(k('english-reading-correct'), findsOneWidget);
        expect(k('english-reading-stage-game'), findsNothing);
        await tapVisible(t, 'english-reading-open-transfer');
        expect(k('english-reading-script-pane'), findsNothing);
        if (i == 1) {
          await tapVisible(t, 'english-transfer-answer-0');
          expect(
            find.text('Clerk: The red notebook or the red pencil?'),
            findsOneWidget,
          );
        }
        if (i >= 4) await tapVisible(t, 'english-transfer-listen');
        for (final j in answers[i]) {
          await tapVisible(t, 'english-transfer-answer-$j');
          await tapVisible(t, 'english-transfer-next');
        }
        expect(k('english-transfer-complete'), findsOneWidget);
        await t.pageBack();
        await t.pumpAndSettle();
        await t.pageBack();
        await t.pumpAndSettle();
        expect(find.text('새 장면 완료'), findsOneWidget);
        await tapVisible(t, 'english-reading-back-to-grades');
      }
      expect(
        spoken.any((s) => s.startsWith('Monday notice: The chess club')),
        isTrue,
      );
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await t.pumpWidget(makeApp());
      await waitForReading();
      await tapVisible(t, 'english-reading-resume-episode');
      expect(find.textContaining('포스터 만들기 시간이 바뀌었어요'), findsWidgets);
      expect(t.takeException(), isNull);
    },
  );

  Future<void> mount(
    WidgetTester t,
    Size size, {
    List<String>? spoken,
    VoidCallback? correct,
    bool reduce = false,
    bool questions = false,
    double aspect = 16 / 9,
    WordSpeechInput? speech,
    VoidCallback? game,
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: ElementaryEnglishLessonScreen(
          lesson: ElementaryEnglishLesson.fromJson({
            ...sample(1),
            if (speech != null) ...{
              'speakingPrompt': 'What is red? Say a short answer.',
              'speakingAnswers': ['the flower', 'flower'],
            },
          }),
          speechInput: speech,
          onStageGame: game,
          sceneImage: const ColoredBox(color: Colors.teal),
          sceneAspectRatio: aspect,
          speak: (line) async => spoken?.add(line),
          stopSpeaking: () async {},
          correctSound: () async => correct?.call(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tapVisible(t, 'english-reading-start-script');
    if (questions) await tapVisible(t, 'english-reading-open-questions');
  }

  testWidgets('wide: image left, text right, listening reads in order', (
    t,
  ) async {
    final spoken = <String>[];
    await mount(t, const Size(1110, 850), spoken: spoken);
    final image = t.getTopLeft(k('english-reading-image-pane'));
    final text = t.getTopLeft(k('english-reading-text-pane'));
    expect(image.dx, lessThan(text.dx));
    expect(image.dy, closeTo(text.dy, 1));
    await t.tap(k('english-reading-listen-all'));
    await t.pumpAndSettle();
    expect(spoken, ['The flower is red.', 'The pot is green.']);
    await t.tap(k('english-reading-listen-1'));
    await t.pumpAndSettle();
    expect(spoken.last, 'The pot is green.');
  });

  testWidgets('wide: hotspot uses normalized scene coordinates', (t) async {
    await mount(t, const Size(1110, 850));
    final scene = k('english-reading-scene');
    final origin = t.getTopLeft(scene);
    final size = t.getSize(scene);
    await t.tapAt(origin + Offset(size.width * .2, size.height * .2));
    await t.pumpAndSettle();
    expect(k('english-reading-skip'), findsOneWidget);
    await t.tapAt(origin + Offset(size.width * .75, size.height * .65));
    await t.pumpAndSettle();
    expect(find.textContaining('Found!'), findsOneWidget);
    expect(k('english-reading-correct'), findsNothing);
  });

  testWidgets('letterbox taps use the actual image rectangle', (t) async {
    await mount(t, const Size(1110, 850), aspect: 1);
    final scene = k('english-reading-scene');
    final origin = t.getTopLeft(scene);
    final size = t.getSize(scene);
    await t.tapAt(origin + Offset(size.width * .05, size.height * .65));
    await t.pumpAndSettle();
    expect(find.textContaining('아직 못 찾았어요'), findsNothing);
    await t.tapAt(
      origin + Offset(size.width * .5 + size.height * .25, size.height * .65),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Found!'), findsOneWidget);
  });

  testWidgets(
    'narrow: skipping does not penalize, retry then play correct once',
    (t) async {
      var correct = 0;
      await mount(
        t,
        const Size(390, 850),
        correct: () => correct++,
        reduce: true,
        questions: true,
      );
      final image = t.getTopLeft(k('english-reading-image-pane'));
      final text = t.getTopLeft(k('english-reading-text-pane'));
      expect(image.dx, closeTo(text.dx, 1));
      expect(image.dy, lessThan(text.dy));
      await tapVisible(t, 'english-reading-skip');
      await t.pumpAndSettle();
      for (final i in [0, 1]) {
        final choice = k('english-reading-answer-$i');
        await t.ensureVisible(choice);
        await t.pumpAndSettle();
        await t.tap(choice);
        await t.pumpAndSettle();
        expect(correct, i);
      }
      expect(k('english-reading-correct'), findsOneWidget);
      expect(
        t
            .widget<TweenAnimationBuilder<double>>(k('english-reading-correct'))
            .duration,
        Duration.zero,
      );
      final finalOption = t.widget<OutlinedButton>(
        k('english-reading-answer-1'),
      );
      expect(finalOption.onPressed, isNull);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('speech waits for confirmation and keeps the choice route', (
    t,
  ) async {
    var effects = 0;
    var games = 0;
    final recognition = _FixtureRecognition();
    await mount(
      t,
      const Size(950, 950),
      correct: () => effects++,
      speech: recognition,
      questions: true,
      game: () => games++,
    );
    final open = k('english-reading-open-speech');
    final record = k('english-reading-speech-record');
    await t.ensureVisible(open);
    await t.tap(open);
    await t.pumpAndSettle();
    expect(k('english-reading-answer-0'), findsOneWidget);
    expect(k('english-reading-speech-skip'), findsOneWidget);
    await t.ensureVisible(record);
    await t.tap(record);
    await t.pumpAndSettle();
    recognition.deliver('the', false);
    await t.pumpAndSettle();
    expect(k('english-reading-speech-confirm'), findsNothing);
    recognition.deliver('The flower.', true);
    await t.pumpAndSettle();
    expect(effects, 0);
    final confirm = k('english-reading-speech-confirm');
    await t.ensureVisible(confirm);
    await t.tap(confirm);
    await t.pumpAndSettle();
    expect(effects, 1);
    expect(k('english-reading-correct'), findsOneWidget);
    final game = k('english-reading-stage-game');
    await t.ensureVisible(game);
    await t.tap(game);
    await t.pumpAndSettle();
    expect(games, 1);
  });

  testWidgets('unavailable microphone can use choices without penalty', (
    t,
  ) async {
    var effects = 0;
    final recognition = _FixtureRecognition(ready: false);
    await mount(
      t,
      const Size(950, 950),
      speech: recognition,
      questions: true,
      correct: () => effects++,
    );
    final open = k('english-reading-open-speech');
    await t.ensureVisible(open);
    await t.tap(open);
    await t.pumpAndSettle();
    final record = k('english-reading-speech-record');
    await t.ensureVisible(record);
    await t.tap(record);
    await t.pumpAndSettle();
    expect(find.textContaining('영어 음성인식을 쓸 수 없어요'), findsOneWidget);
    expect(k('english-reading-speech-confirm'), findsNothing);
    final skip = k('english-reading-speech-skip');
    await t.ensureVisible(skip);
    await t.tap(skip);
    await t.pumpAndSettle();
    expect(effects, 0);
    final answer = k('english-reading-answer-1');
    await t.ensureVisible(answer);
    await t.tap(answer);
    await t.pumpAndSettle();
    expect(effects, 1);
  });
  testWidgets(
    'tab switch stops an active microphone and keeps choice progress',
    (t) async {
      var effects = 0;
      final recognition = _FixtureRecognition();
      await mount(
        t,
        const Size(950, 950),
        questions: true,
        speech: recognition,
        correct: () => effects++,
      );
      await tapVisible(t, 'english-reading-open-speech');
      await tapVisible(t, 'english-reading-speech-record');
      recognition.deliver('The', false);
      await t.pumpAndSettle();
      expect(find.textContaining('인식한 말:'), findsOneWidget);
      await tapVisible(t, 'english-reading-tab-script');
      expect(recognition.cancellations, 1);
      expect(k('english-reading-speech-confirm'), findsNothing);
      expect(k('english-reading-script-pane'), findsOneWidget);
      await tapVisible(t, 'english-reading-tab-questions');
      expect(k('english-reading-speech-record'), findsNothing);
      expect(effects, 0);
      await tapVisible(t, 'english-reading-answer-1');
      await tapVisible(t, 'english-reading-tab-script');
      await tapVisible(t, 'english-reading-open-questions');
      expect(k('english-reading-correct'), findsOneWidget);
      expect(effects, 1);
    },
  );
  test(
    'reviewed catalog adds a third episode per grade with balanced answers',
    () async {
      final source = await rootBundle.loadString(
        'assets/english_reading/elementary_reviewed_preview.json',
      );
      final objects =
          (jsonDecode(source) as Map<String, dynamic>)['lessons'] as List;
      final lessons = objects
          .map(
            (o) => ElementaryEnglishLesson.fromJson(o as Map<String, dynamic>),
          )
          .toList();
      final added = lessons.skip(6).toList();
      expect(added.map((e) => e.id), [
        'E1-03',
        'E2-02',
        'E3-02',
        'E4-02',
        'E5-02',
        'E6-02',
      ]);
      expect(lessons.every((e) => e.transfer != null), isTrue);
      final counts = <int, int>{0: 0, 1: 0, 2: 0};
      for (final lesson in lessons) {
        counts[lesson.answer] = (counts[lesson.answer] ?? 0) + 1;
        final lengths = [for (final c in lesson.choices) c.length];
        final correctLength = lengths[lesson.answer];
        final uniquelyLongest =
            correctLength == lengths.reduce((a, b) => a > b ? a : b) &&
            lengths.where((n) => n == correctLength).length == 1;
        expect(uniquelyLongest, isFalse, reason: lesson.id);
      }
      expect(counts.values, everyElement(4));
    },
  );

  testWidgets(
    'release reading list preserves all three legacy episodes for each grade',
    (t) async {
      rootBundle.clear();
      await t.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => t.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({
        'direct_content_unlocks_v1': <String>[
          'learningPass:elem_english_reading:all',
        ],
      });
      await t.runAsync(() async {
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              wordTtsServiceProvider.overrideWithValue(_FixtureTts(<String>[])),
              quizSoundServiceProvider.overrideWithValue(_FixtureSounds()),
            ],
            child: const MaterialApp(home: ElementaryEnglishReadingScreen()),
          ),
        );
        for (
          var n = 0;
          n < 600 && k('english-reading-grade-1').evaluate().isEmpty;
          n++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          await t.pump();
        }
      });
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('학년별 체험 1편 · 원하는 단계부터 시작할 수 있어요.'), findsNothing);
      await tapVisible(t, 'english-travel-skip');
      const third = {
        1: 'E1-03',
        2: 'E2-02',
        3: 'E3-02',
        4: 'E4-02',
        5: 'E5-02',
        6: 'E6-02',
      };
      const second = {
        1: 'E1-02',
        2: 'E2-06',
        3: 'E3-05',
        4: 'E4-05',
        5: 'E5-05',
        6: 'E6-03',
      };
      for (var grade = 1; grade <= 6; grade++) {
        await tapVisible(t, 'english-reading-grade-$grade');
        expect(k('english-reading-episode-E$grade-01'), findsOneWidget);
        expect(k('english-reading-episode-${second[grade]}'), findsOneWidget);
        expect(k('english-reading-episode-${third[grade]}'), findsOneWidget);
        expect(find.textContaining('개발 미리보기'), findsNothing);
        await tapVisible(t, 'english-reading-episode-${third[grade]}');
        expect(k('english-reading-preview-scene'), findsOneWidget);
        await t.pageBack();
        await t.pump(const Duration(milliseconds: 600));
        await tapVisible(t, 'english-reading-back-to-grades');
      }
      expect(t.takeException(), isNull);
    },
  );
}

class _FixtureTts implements WordTtsService {
  _FixtureTts(this.spoken);
  final List<String> spoken;
  @override
  Future<void> speakReadingRoleAtRateWhile(String line,double rate,bool Function() guard,EnglishReadingRole role,bool korean) async {
    if(guard())spoken.add(line);
  }

  @override
  Future<void> speakEnglish(String line) async => spoken.add(line);

  @override
  Future<void> speakEnglishAtRateWhile(
    String line,
    double rate,
    bool Function() guard,
  ) async {
    if (guard()) spoken.add(line);
  }

  @override
  Future<void> speakKoreanAtRateWhile(
    String line,
    bool Function() guard, {
    required double rate,
  }) async {
    if (guard()) spoken.add(line);
  }

  @override
  Future<void> stop() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixtureSounds implements QuizSoundService {
  @override
  Future<void> playCorrect() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixtureRecognition implements WordSpeechInput {
  _FixtureRecognition({this.ready = true});
  final bool ready;
  void Function(String, bool)? _result;
  int cancellations = 0;
  void deliver(String transcript, bool finalResult) =>
      _result?.call(transcript, finalResult);

  @override
  Future<bool> prepare(void Function(String) onError) async => ready;

  @override
  Future<void> start(void Function(String, bool) onResult) async {
    _result = onResult;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {
    _result = null;
    cancellations++;
  }
}
