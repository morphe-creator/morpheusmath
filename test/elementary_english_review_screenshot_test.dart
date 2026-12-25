// Developer screenshot harness; skipped unless an output directory is requested.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';

class _QuietTts implements WordTtsService {
  @override
  Future<void> speakEnglish(String line) async {}
  @override
  Future<void> stop() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _QuietSounds implements QuizSoundService {
  @override
  Future<void> playCorrect() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final dir = Platform.environment['MOPHE_ENGLISH_SCREENSHOTS'];
  testWidgets(
    'capture current app lesson, clarification, and two-source task',
    (t) async {
      t.view.physicalSize = const Size(960, 540);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      await t.runAsync(() async {
        final korean = FontLoader('MopheCapture')
          ..addFont(
            rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'),
          );
        await korean.load();
        final icons = FontLoader('MaterialIcons')
          ..addFont(
            Future.value(
              ByteData.sublistView(
                File(
                  Platform.environment['MOPHE_TEST_ICONS']!,
                ).readAsBytesSync(),
              ),
            ),
          );
        await icons.load();
      });
      final theme = AppTheme.dark;
      await t.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('mophe-capture-screen'),
          child: ProviderScope(
            overrides: [
              wordTtsServiceProvider.overrideWithValue(_QuietTts()),
              quizSoundServiceProvider.overrideWithValue(_QuietSounds()),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme.copyWith(
                textTheme: theme.textTheme.apply(fontFamily: 'MopheCapture'),
                appBarTheme: theme.appBarTheme.copyWith(
                  titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
                    fontFamily: 'MopheCapture',
                  ),
                ),
              ),
              home: const ElementaryEnglishReadingScreen(
                enableReviewedPreview: true,
              ),
            ),
          ),
        ),
      );
      Finder byKey(String id) => find.byKey(ValueKey(id));
      await t.runAsync(() async {
        for (
          var i = 0;
          i < 100 && byKey('english-reading-grade-1').evaluate().isEmpty;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 15));
          await t.pump();
        }
      });
      await t.pumpAndSettle();
      Future<void> tap(String id) async {
        final target = byKey(id);
        expect(target, findsOneWidget, reason: id);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      Future<void> image(String name) async {
        await t.pumpAndSettle();
        await t.runAsync(() async {
          final boundary = t.renderObject<RenderRepaintBoundary>(
            byKey('mophe-capture-screen'),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          try {
            final data = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!;
            File('$dir/$name.png').writeAsBytesSync(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
          } finally {
            image.dispose();
          }
        });
      }

      Future<void> back() async {
        await t.pageBack();
        await t.pumpAndSettle();
      }

      await tap('english-travel-skip');
      await tap('english-reading-grade-2');
      await tap('english-reading-episode-E2-06');
      await tap('english-reading-start-script');
      expect(find.text('The blue pencil or the blue eraser?'), findsOneWidget);
      final mainScroll = t.state<ScrollableState>(
        find
            .descendant(
              of: byKey('english-reading-scroll'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      mainScroll.position.jumpTo(0);
      expect(
        t.getRect(byKey('english-reading-material')).right,
        lessThan(t.getRect(byKey('english-reading-activity')).left),
      );
      expect(byKey('english-reading-stationery-illustrations'), findsOneWidget);
      await t.runAsync(() async {
        final context = t.element(
          byKey('english-reading-stationery-illustrations'),
        );
        await Future.wait([
          for (final image in t.widgetList<Image>(
            find.descendant(
              of: byKey('english-reading-stationery-illustrations'),
              matching: find.byType(Image),
            ),
          ))
            precacheImage(image.image, context),
        ]);
      });
      await t.pumpAndSettle();
      await image('01_초2_가로_대본과보기탭');

      await tap('english-reading-tab-questions');
      await tap('english-reading-answer-1');
      await tap('english-reading-open-transfer');
      await tap('english-transfer-answer-0');
      expect(
        find.text('Clerk: The red notebook or the red pencil?'),
        findsOneWidget,
      );
      expect(
        t.getRect(byKey('english-transfer-material')).right,
        lessThan(t.getRect(byKey('english-transfer-activity')).left),
      );
      await image('02_초2_가로_문구점_되묻기');

      await back();
      await back();
      await tap('english-reading-back-to-grades');
      await tap('english-reading-grade-6');
      await tap('english-reading-episode-E6-03');
      await tap('english-reading-start-script');
      await tap('english-reading-tab-questions');
      await tap('english-reading-answer-1');
      await tap('english-reading-open-transfer');
      expect(
        find.textContaining('Monday notice: The chess club'),
        findsOneWidget,
      );
      expect(find.textContaining('Tuesday update: Room 2'), findsOneWidget);
      expect(
        t.getRect(byKey('english-transfer-material')).right,
        lessThan(t.getRect(byKey('english-transfer-activity')).left),
      );
      t.view.physicalSize = const Size(844, 390);
      await t.pumpAndSettle();
      expect(
        t.getRect(byKey('english-transfer-material')).right,
        lessThan(t.getRect(byKey('english-transfer-activity')).left),
      );
      await image('03_초6_가로_공지두장_비교하기');
      expect(t.takeException(), isNull);
    },
    skip: dir == null,
  );
}
