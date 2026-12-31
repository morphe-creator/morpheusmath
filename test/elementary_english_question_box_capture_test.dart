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
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _QuietTts implements WordTtsService {
  @override
  Future<void> speakEnglish(String line) async {}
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
const _koAsset = 'assets/english_reading/elementary_reading_question_ko.json';
Finder k(String id) => find.byKey(ValueKey(id));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every approved English question has a Korean reading', () async {
    final rows =
        (jsonDecode(await rootBundle.loadString(_approved))['lessons'] as List)
            .cast<Map<String, dynamic>>();
    final ko = jsonDecode(await rootBundle.loadString(_koAsset)) as Map;
    var count = 0;
    for (final l in rows) {
      final id = l['episodeId'] as String;
      final qs = l['questions'] as List;
      final list = ko[id] as List?;
      expect(list, isNotNull, reason: id);
      expect(list!.length, qs.length, reason: id);
      for (var i = 0; i < qs.length; i++) {
        final t = (list[i] as String).trim();
        expect(t, isNotEmpty, reason: '$id #${i + 1}');
        expect(RegExp(r'[가-힣]').hasMatch(t), isTrue, reason: '$id #${i + 1}');
        final answer = (qs[i]['choices'] as List)[qs[i]['answerIndex'] as int]
            .toString()
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z ]'), '')
            .trim();
        // A reading must not leak an English answer word into the question.
        if (answer.length > 3 && !answer.contains(' ')) {
          expect(
            t.toLowerCase().contains(answer),
            isFalse,
            reason: '$id #${i + 1} leaks $answer',
          );
        }
        count++;
      }
    }
    expect(count, 520);
    expect(ko.length, 200);
  });

  for (final size in [const Size(915, 412), const Size(844, 390)]) {
    testWidgets(
      'question box, Korean reading and quiet Horongi note at ${size.width}',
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
                  wordTtsServiceProvider.overrideWithValue(_QuietTts()),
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
              if (avatar.backgroundImage != null) {
                await precacheImage(avatar.backgroundImage!, context);
              }
              if (avatar.foregroundImage != null) {
                await precacheImage(avatar.foregroundImage!, context);
              }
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
              File(
                '$dir/${size.width.toInt()}_$name.png',
              ).writeAsBytesSync(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              );
            } finally {
              image.dispose();
            }
          });
        }

        Future<void> openBySearch(int grade, String title, String id) async {
          await tap('english-reading-grade-$grade');
          await t.tap(find.byTooltip('수업 검색'));
          await t.pumpAndSettle();
          await t.enterText(find.byType(TextFormField), title);
          await t.tap(find.widgetWithText(FilledButton, '검색'));
          await t.pumpAndSettle();
          await tap('english-reading-episode-$id');
        }

        void checkQuestion(String prompt, String ko) {
          expect(k('english-reading-question-box'), findsOneWidget);
          expect(find.text(prompt), findsOneWidget);
          expect(find.text(ko), findsOneWidget);
          final box = t.getRect(k('english-reading-question-box'));
          final promptRect = t.getRect(find.text(prompt));
          final koRect = t.getRect(find.text(ko));
          expect(box.contains(promptRect.topLeft), isTrue);
          expect(box.contains(koRect.bottomRight - const Offset(1, 1)), isTrue);
          final note = t.getRect(k('english-reading-horongi-note'));
          // Horongi's note stays visually secondary to the question box.
          final promptStyle = t.widget<Text>(find.text(prompt)).style!;
          final noteStyle = t
              .widget<Text>(k('english-reading-horongi-note-text'))
              .style!;
          expect(noteStyle.fontSize!, lessThan(promptStyle.fontSize!));
          expect(note.top, greaterThanOrEqualTo(box.bottom));
          // Nothing is clipped: texts fit inside the screen.
          for (final f in [find.text(prompt), find.text(ko)]) {
            final para = t.renderObject<RenderParagraph>(f);
            expect(para.size.height, greaterThan(0));
            final r = t.getRect(f);
            expect(r.bottom, lessThanOrEqualTo(size.height + 0.5));
          }
          // Choices remain visible.
          expect(k('english-reading-answer-0'), findsOneWidget);
          final choice = t.getRect(k('english-reading-answer-0'));
          expect(choice.bottom, lessThanOrEqualTo(size.height + 0.5));
        }

        // Grade 1, the screenshot lesson.
        await openBySearch(1, '안녕, 엘리아', 'ER1-D01');
        await tap('english-reading-open-questions');
        for (var i = 0; i < 200 && find.text('엘리아의 친구는 누구인가요?').evaluate().isEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await t.pump();
        }
        await t.pumpAndSettle();
        checkQuestion("Who is Elia's friend?", '엘리아의 친구는 누구인가요?');
        expect(find.text('호롱이의 조언'), findsOneWidget);
        await capture('ER1-D01_q1_before');

        // Wrong answer shows the hint, still as a small note.
        await tap('english-reading-answer-1');
        await tap('english-reading-confirm');
        expect(find.text('호롱이의 힌트'), findsOneWidget);
        checkQuestion("Who is Elia's friend?", '엘리아의 친구는 누구인가요?');
        await capture('ER1-D01_q1_wrong');

        await tap('english-reading-answer-0');
        await tap('english-reading-confirm');
        expect(find.text('호롱이의 해설'), findsOneWidget);
        checkQuestion("Who is Elia's friend?", '엘리아의 친구는 누구인가요?');
        await capture('ER1-D01_q1_after');

        // Next question keeps its own reading.
        await tap('english-reading-confirm');
        checkQuestion('How old is Elia?', '엘리아는 몇 살인가요?');
        await capture('ER1-D01_q2_before');

        await t.tap(find.byTooltip('뒤로'));
        await t.pumpAndSettle();

        // Grade 6, longest question, second item.
        await openBySearch(6, '버스 시간표', 'ER6-D08');
        await tap('english-reading-open-questions');
        await tap('english-reading-answer-0');
        // Answer the first question correctly regardless of index.
        if (find.text('호롱이의 해설').evaluate().isEmpty) {
          for (var i = 1; i < 4; i++) {
            await tap('english-reading-answer-$i');
            await tap('english-reading-confirm');
            if (find.text('호롱이의 해설').evaluate().isNotEmpty) break;
          }
        }
        await tap('english-reading-confirm');
        const longQ =
            'If you leave School Gate at 8:10 on a weekday, when do you arrive?';
        checkQuestion(longQ, '평일 8시 10분에 학교 정문을 떠나면 언제 도착하나요?');
        expect(find.text('호롱이의 조언'), findsOneWidget);
        await capture('ER6-D08_q2_before');
        for (var i = 0; i < 4; i++) {
          await tap('english-reading-answer-$i');
          await tap('english-reading-confirm');
          if (find.text('호롱이의 해설').evaluate().isNotEmpty) break;
        }
        expect(find.text('호롱이의 해설'), findsOneWidget);
        checkQuestion(longQ, '평일 8시 10분에 학교 정문을 떠나면 언제 도착하나요?');
        await capture('ER6-D08_q2_after');
        expect(t.takeException(), isNull);
      },
    );
  }
}
