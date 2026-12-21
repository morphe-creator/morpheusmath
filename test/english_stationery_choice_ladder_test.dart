import 'dart:ui' as ui;

import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';

Finder k(String value) => find.byKey(ValueKey(value));
const keys = ['pink_eraser', 'blue_eraser', 'blue_pencil'];

Future<ElementaryEnglishLesson> actualLesson() async =>
    ElementaryEnglishLesson.parseCatalog(
      await rootBundle.loadString(
        'assets/english_reading/elementary_pilot.json',
      ),
    ).singleWhere((lesson) => lesson.grade == 2);

void main() {
  test(
    'the authored grade 2 opts in and three transparent WebP choices decode',
    () async {
      final lesson = await actualLesson();
      expect(lesson.usesStationeryLadder, isTrue);
      expect(lesson.audioLines, contains('The blue one, please.'));
      for (final item in keys) {
        final data = await rootBundle.load(
          'assets/english_reading/grade2_$item.webp',
        );
        expect(data.getUint32(0), 0x52494646);
        expect(data.getUint32(8), 0x57454250);
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        expect((frame.image.width, frame.image.height), (384, 288));
        frame.image.dispose();
        codec.dispose();
      }
    },
  );

  testWidgets(
    'stationery completes all five support levels, speech fallback and replay',
    (t) async {
      await t.binding.setSurfaceSize(const Size(1000, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final lesson = (await t.runAsync(actualLesson))!;
      final spoken = <String>[];
      var effects = 0;
      var game = 0;
      await t.pumpWidget(
        MaterialApp(
          home: ElementaryEnglishLessonScreen(
            lesson: lesson,
            sceneImage: const ColoredBox(color: Colors.teal),
            speak: (line) async => spoken.add(line),
            stopSpeaking: () async {},
            correctSound: () async => effects++,
            onStageGame: () => game++,
            speechInput: _UnavailableSpeech(),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tapKey(String value) async {
        final target = k(value);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tapKey('english-reading-start-script');
      await tapKey('english-reading-open-questions');
      final pink = k('stationery-choice-pink_eraser');
      final blue = k('stationery-choice-blue_eraser');
      final pencil = k('stationery-choice-blue_pencil');
      expect(find.text('1 / 5 · 그림 + 한글'), findsOneWidget);
      expect(find.text('파란 지우개'), findsOneWidget);
      expect(find.text('a blue eraser'), findsNothing);
      expect(t.getTopLeft(pink).dx, lessThan(t.getTopLeft(blue).dx));
      await tapKey('english-reading-open-speech');
      await tapKey('english-reading-speech-record');
      expect(find.textContaining('영어 음성인식을 쓸 수 없어요'), findsOneWidget);
      await tapKey('english-reading-speech-skip');
      await tapKey('stationery-choice-pink_eraser');
      expect(effects, 0);
      expect(find.textContaining('괜찮아요.'), findsOneWidget);
      await tapKey('stationery-choice-blue_eraser');
      expect(effects, 1);
      expect(k('stationery-correct-0'), findsOneWidget);
      expect(k('english-reading-stage-game'), findsNothing);
      await tapKey('stationery-next');
      expect(find.text('2 / 5 · 그림 + 한글·영어'), findsOneWidget);
      await tapKey('english-reading-tab-script');
      expect(find.text('The blue one, please.'), findsOneWidget);
      expect(k('stationery-ladder'), findsNothing);
      await tapKey('english-reading-tab-questions');
      expect(find.text('2 / 5 · 그림 + 한글·영어'), findsOneWidget);
      expect(find.text('파란 지우개'), findsOneWidget);
      expect(find.text('a blue eraser'), findsOneWidget);
      expect(t.getTopLeft(blue).dx, lessThan(t.getTopLeft(pink).dx));
      await tapKey('stationery-choice-blue_eraser');
      await tapKey('stationery-next');
      expect(find.text('3 / 5 · 그림 + 영어'), findsOneWidget);
      expect(find.text('파란 지우개'), findsNothing);
      expect(find.text('a blue eraser'), findsOneWidget);
      expect(t.getTopLeft(pencil).dx, lessThan(t.getTopLeft(blue).dx));
      await tapKey('stationery-choice-blue_eraser');
      await tapKey('stationery-next');
      expect(find.text('4 / 5 · 혼자 풀기 · 그림만'), findsOneWidget);
      expect(find.text('A pink eraser, please.'), findsOneWidget);
      expect(find.text('분홍 지우개'), findsNothing);
      expect(find.text('a pink eraser'), findsNothing);
      expect(k('english-reading-open-speech'), findsNothing);
      await tapKey('stationery-transfer-listen');
      expect(spoken, ['A pink eraser, please.']);
      await tapKey('stationery-choice-pink_eraser');
      await tapKey('stationery-next');
      expect(find.text('5 / 5 · 혼자 풀기 · 영어만'), findsOneWidget);
      expect(find.text('I need a blue pencil.'), findsOneWidget);
      expect(find.text('a blue pencil'), findsOneWidget);
      expect(
        find.descendant(of: pencil, matching: find.byType(Image)),
        findsNothing,
      );
      await tapKey('stationery-choice-blue_pencil');
      expect(effects, 5);
      await tapKey('english-reading-stage-game');
      expect(game, 1);
      await tapKey('stationery-replay');
      expect(find.text('1 / 5 · 그림 + 한글'), findsOneWidget);
      expect(k('english-reading-stage-game'), findsNothing);
      await tapKey('stationery-skip-hints');
      expect(find.text('4 / 5 · 혼자 풀기 · 그림만'), findsOneWidget);
      expect(effects, 5);
    },
  );
  testWidgets(
    'paper reading panels preserve readable ink within real dark AppTheme',
    (t) async {
      await t.binding.setSurfaceSize(const Size(1000, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final lesson = (await t.runAsync(actualLesson))!;
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: ElementaryEnglishLessonScreen(
            lesson: lesson,
            sceneImage: const ColoredBox(color: Colors.teal),
            speak: (_) async {},
            stopSpeaking: () async {},
            correctSound: () async {},
          ),
        ),
      );
      await t.pumpAndSettle();

      await t.tap(k('english-reading-start-script'));
      await t.pumpAndSettle();
      final panel = t.element(k('english-reading-text-pane'));
      expect(Theme.of(panel).brightness, Brightness.light);
      final header = t.element(find.text('초등 2학년 · ${lesson.title}'));
      double ratio(Color fg, Color bg) {
        final a = fg.computeLuminance();
        final b = bg.computeLuminance();
        return ((a > b ? a : b) + .05) / ((a > b ? b : a) + .05);
      }

      void labelReadable(String text, Color background) {
        final target = find.text(text);
        final ink =
            t.widget<Text>(target).style?.color ??
            DefaultTextStyle.of(t.element(target)).style.color!;
        expect(ratio(ink, background), greaterThanOrEqualTo(4.5), reason: text);
      }

      final appbarTheme = Theme.of(header).appBarTheme;
      expect(
        ratio(appbarTheme.titleTextStyle!.color!, appbarTheme.backgroundColor!),
        greaterThanOrEqualTo(4.5),
      );
      labelReadable('영어로 읽기', Colors.white);
      labelReadable('전체 읽어주기', Colors.white);
      labelReadable('호롱이의 읽기 힌트', Colors.white);

      final speaker = find.descendant(
        of: k('english-reading-listen-0'),
        matching: find.byType(Icon),
      );
      final speakerInk =
          t.widget<Icon>(speaker).color ??
          IconTheme.of(t.element(speaker)).color!;
      expect(ratio(speakerInk, Colors.white), greaterThanOrEqualTo(3));

      await t.tap(k('english-reading-open-questions'));
      await t.pumpAndSettle();
      labelReadable('파란 지우개', Colors.white);
      final skip = k('stationery-skip-hints');
      await t.ensureVisible(skip);
      await t.tap(skip);
      await t.pumpAndSettle();
      labelReadable('4 / 5 · 혼자 풀기 · 그림만', Colors.white);
      labelReadable('A pink eraser, please.', Colors.white);
    },
  );
}

class _UnavailableSpeech implements WordSpeechInput {
  @override
  Future<bool> prepare(void Function(String) onError) async => false;

  @override
  Future<void> start(void Function(String, bool) onResult) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}
