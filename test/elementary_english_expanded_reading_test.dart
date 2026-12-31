import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/tts/english_reading_voice.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _QuietTts implements WordTtsService {
  final playback = <(String, double, String)>[];
  final roles = <EnglishReadingRole>[];
  @override
  Future<void> speakReadingRoleAtRateWhile(String line,double rate,bool Function() guard,EnglishReadingRole role,bool korean) async {
    if(guard()){roles.add(role);playback.add((korean?'KO':'EN',rate,line));}
  }
  @override
  Future<void> speakEnglish(String line) async {}
  @override
  Future<void> speakEnglishAtRateWhile(
    String line,
    double rate,
    bool Function() guard,
  ) async {
    if (guard()) playback.add(('EN', rate, line));
  }

  @override
  Future<void> speakKoreanAtRateWhile(
    String line,
    bool Function() guard, {
    required double rate,
  }) async {
    if (guard()) playback.add(('KO', rate, line));
  }

  @override
  Future<void> speakKorean(
    String line, {
    double rate = 0.45,
    double? volume,
  }) async {}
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

const _approved =
    'assets/english_reading/elementary_reading_e1_e6_reviewed.json';
Future<List<Map<String, dynamic>>> _rows() async =>
    (jsonDecode(await rootBundle.loadString(_approved))['lessons'] as List)
        .cast<Map<String, dynamic>>();
Finder k(String id) => find.byKey(ValueKey(id));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'all 200 approved episodes retain full text and all 520 reviewed questions',
    () async {
      final rows = await _rows();
      final lessons = rows.map(ElementaryEnglishLesson.fromJson).toList();
      expect(lessons.length, 200);
      expect(lessons.map((e) => e.id).toSet().length, 200);
      expect(lessons.fold<int>(0, (n, e) => n + e.questions.length), 520);
      final counts = <int, int>{};
      for (var i = 0; i < lessons.length; i++) {
        final raw = rows[i], l = lessons[i];
        counts.update(l.grade, (v) => v + 1, ifAbsent: () => 1);
        expect(l.id, raw['episodeId']);
        expect(
          l.audioLines,
          (raw['scriptLines'] as List).map((e) => e['fullEn']).toList(),
        );
        for (var j = 0; j < l.questions.length; j++) {
          final q = l.questions[j], source = raw['questions'][j];
          expect(q.prompt, source['prompt']);
          expect(q.choices, source['choices']);
          expect(q.answerIndex, source['answerIndex']);
          expect(q.feedback, source['feedback']);
        }
      }
      expect(counts, {1: 20, 2: 60, 3: 60, 4: 20, 5: 20, 6: 20});
    },
  );
  for (final size in [const Size(915, 412), const Size(844, 390)]) {
    testWidgets(
      'approved reader actual entry and quiz at ${size.width} x ${size.height}',
      (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({
          'direct_content_unlocks_v1': <String>[
            'learningPass:elem_english_reading:all',
          ],
        });
        final tts = _QuietTts();
        final dir = Platform.environment['ENGLISH_CAPTURE_DIR'];
        if (dir != null) {
          await t.runAsync(() async {
            final font = FontLoader('MopheCapture')
              ..addFont(
                rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'),
              );
            await font.load();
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
        }
        await t.runAsync(() async {
          await t.pumpWidget(
            RepaintBoundary(
              key: const ValueKey('english-capture'),
              child: ProviderScope(
                overrides: [
                  wordTtsServiceProvider.overrideWithValue(tts),
                  quizSoundServiceProvider.overrideWithValue(_QuietSounds()),
                ],
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: dir == null
                      ? null
                      : ThemeData(fontFamily: 'MopheCapture'),
                  home: const ElementaryEnglishReadingScreen(
                    enableReviewedPreview: true,
                  ),
                ),
              ),
            ),
          );
          for (
            var i = 0;
            i < 600 && k('english-reading-grade-1').evaluate().isEmpty;
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 25));
            await t.pump();
          }
        });
        expect(
          k('english-reading-grade-1'),
          findsOneWidget,
          reason: 'catalog load',
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        Future<void> tap(String id) async {
          expect(k(id), findsOneWidget, reason: id);
          await t.ensureVisible(k(id));
          await t.pumpAndSettle();
          await t.tap(k(id));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: id);
        }

        Future<void> capture(String name) async {
          if (dir == null) return;
          await t.runAsync(() async {
            final context = t.element(k('english-capture'));
            for (final image in t.widgetList<Image>(find.byType(Image))) {
              await precacheImage(image.image, context);
            }
            for (final avatar in t.widgetList<CircleAvatar>(
              find.byType(CircleAvatar),
            )) {
              if (avatar.backgroundImage != null)
                await precacheImage(avatar.backgroundImage!, context);
              if (avatar.foregroundImage != null)
                await precacheImage(avatar.foregroundImage!, context);
            }
          });
          await t.pumpAndSettle();
          await t.runAsync(() async {
            final b = t.renderObject<RenderRepaintBoundary>(
              k('english-capture'),
            );
            final image = await b.toImage(pixelRatio: 2);
            try {
              final data = (await image.toByteData(
                format: ui.ImageByteFormat.png,
              ))!;
              File('$dir/${size.width.toInt()}_${name}.png').writeAsBytesSync(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              );
            } finally {
              image.dispose();
            }
          });
        }

        await capture('catalog');
        if (size.width == 844) {
          await tap('english-reading-recommend');
          await t.runAsync(() async {
            await precacheImage(
              const AssetImage('assets/english_reading/grade1.webp'),
              t.element(k('english-reading-scene')),
            );
          });
          await t.pumpAndSettle();
          final map = t.getRect(k('english-reading-scene'));
          final imageFrame = Alignment.center.inscribe(
            applyBoxFit(
              BoxFit.contain,
              const Size(1672, 941),
              map.size,
            ).destination,
            map,
          );
          await t.tapAt(
            imageFrame.topLeft +
                Offset(imageFrame.width * .2, imageFrame.height * .5),
          );
          await t.pumpAndSettle();
          expect(k('english-reading-horongi-correct'), findsNothing);
          await tap('english-reading-horongi-hint');
          expect(k('english-reading-horongi-correct'), findsNothing);
          final hintedMap = t.getRect(k('english-reading-scene'));
          final hintedFrame = Alignment.center.inscribe(
            applyBoxFit(
              BoxFit.contain,
              const Size(1672, 941),
              hintedMap.size,
            ).destination,
            hintedMap,
          );
          await t.tapAt(
            hintedFrame.topLeft +
                Offset(hintedFrame.width * .54, hintedFrame.height * .294),
          );
          await t.pumpAndSettle();
          expect(k('english-reading-horongi-correct'), findsOneWidget);
          await tap('english-reading-speed');
          await tap('english-reading-speed-0.5');
          await tap('english-reading-listen-bilingual');
          expect(tts.playback.map((e) => e.$1), [
            'EN',
            'KO',
            'EN',
            'KO',
            'EN',
            'KO',
          ]);
          expect(
            tts.playback.every((e) => (e.$2 - .225).abs() < .00001),
            isTrue,
          );
          expect(tts.playback.first.$3, 'Can I have some milk?');
          expect(tts.roles.take(6), [EnglishReadingRole.elia,EnglishReadingRole.elia,EnglishReadingRole.narrator,EnglishReadingRole.narrator,EnglishReadingRole.elia,EnglishReadingRole.elia]);
          expect(tts.playback[1].$3, '우유 좀 주시겠어요?');
          await tap('english-reading-open-questions');
          await tap('english-reading-open-speech');
          expect(find.text('우유를 영어로 부탁해 보세요.'), findsOneWidget);
          await tap('english-reading-speech-skip');
          await t.tap(find.byTooltip('뒤로'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        await tap('english-reading-grade-2');
        await tap('english-reading-theme-사회');
        await tap('english-reading-episode-ER2-S01');
        expect(k('english-reading-script-pane'), findsOneWidget);
        expect(k('english-reading-question-bubble'), findsNothing);
        expect(
          k('english-reading-scene'),
          findsOneWidget,
          reason: 'approved illustrated passage now has a reviewed hotspot',
        );
        expect(
          t
              .widget<OutlinedButton>(k('english-reading-listen-bilingual'))
              .onPressed,
          isNull,
        );
        tts.playback.clear();
        await tap('english-reading-speed');
        await tap('english-reading-speed-0.75');
        await tap('english-reading-listen-0');
        expect(tts.playback.length, 1);
        expect(tts.playback.single.$1, 'EN');
        expect(tts.playback.single.$2, closeTo(.3375, .00001));
        expect(
          t.getRect(k('english-reading-speaker-0')).right + 5,
          lessThanOrEqualTo(t.getRect(k('english-reading-line-0')).left),
        );
        await capture('script');
        await tap('english-reading-open-questions');
        expect(k('english-reading-question-pane'), findsOneWidget);
        final rows = await t.runAsync(_rows);
        final lesson = ElementaryEnglishLesson.fromJson(
          rows!.firstWhere((e) => e['episodeId'] == 'ER2-S01'),
        );
        expect(k('english-reading-question-bubble'), findsNothing);
        expect(k('english-reading-decorative-scene-hidden'), findsOneWidget);
        expect(k('english-reading-scene'), findsNothing);
        await capture('quiz');
        for (final q in lesson.questions) {
          await tap('english-reading-answer-${q.answerIndex}');
          expect(find.text(q.feedback), findsNothing);
          await tap('english-reading-confirm');
          expect(find.text(q.feedback), findsOneWidget);
          await tap('english-reading-confirm');
        }
        await t.runAsync(() async {
          final prefs = await SharedPreferences.getInstance();
          expect(
            prefs.getBool('english_reading_transfer_done_ER2-S01'),
            isTrue,
          );
        });
        if (size.width == 844) {
          // Navigate via the actual search/catalog, not direct private widgets.
          await t.tap(find.byTooltip('뒤로'));
          await t.pumpAndSettle();
          Future<void> openBySearch(int grade, String title, String id) async {
            await tap('english-reading-grade-$grade');
            await t.tap(find.byTooltip('수업 검색'));
            await t.pumpAndSettle();
            await t.enterText(find.byType(TextFormField), title);
            await t.tap(find.widgetWithText(FilledButton, '검색'));
            await t.pumpAndSettle();
            await tap('english-reading-episode-$id');
          }

          void assertFits(Finder finder) {
            expect(finder, findsOneWidget);
            final para = t.renderObject<RenderParagraph>(finder);
            final painter = TextPainter(
              text: para.text,
              textDirection: para.textDirection,
              textScaler: para.textScaler,
              maxLines: para.maxLines,
            )..layout(maxWidth: para.size.width);
            expect(painter.didExceedMaxLines, isFalse);
            expect(painter.height, lessThanOrEqualTo(para.size.height + 1));
            painter.dispose();
          }

          await openBySearch(5, '나뭇잎 색이 바뀌는 이유', 'ER5-D02');
          expect(k('english-reading-scene'), findsNothing, reason: 'unillustrated grade5 retains fallback without a hotspot');
          assertFits(k('english-reading-line-2'));
          await capture('long_script_ER5-D02_line3');
          await t.tap(find.byTooltip('뒤로'));
          await t.pumpAndSettle();
          await openBySearch(6, '이사 가는 날', 'ER6-D04');
          for (var i = 0; i < 2; i++) {
            await t.tap(find.byTooltip('다음 문장 페이지'));
            await t.pumpAndSettle();
          }
          assertFits(k('english-reading-line-8'));
          await capture('long_script_ER6-D04_line9');
          await t.tap(find.byTooltip('뒤로'));
          await t.pumpAndSettle();
          await openBySearch(4, '사라진 열쇠', 'ER4-D04');
          await tap('english-reading-open-questions');
          final four = ElementaryEnglishLesson.fromJson(
            rows.firstWhere((e) => e['episodeId'] == 'ER4-D04'),
          );
          await tap(
            'english-reading-answer-${four.questions.first.answerIndex}',
          );
          await tap('english-reading-confirm');
          await tap('english-reading-confirm');
          for (final choice in four.questions[1].choices) {
            assertFits(find.text(choice));
          }
          await capture('long_choices_ER4-D04_Q2');
          expect(t.takeException(), isNull);
        }
      },
    );
  }
}
