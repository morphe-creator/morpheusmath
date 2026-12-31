import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/tts/english_reading_voice.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_eraser_guided_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_eraser_messenger.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _capture = ValueKey('eraser-capture-surface');
const _scene = 'assets/english_reading/grade2.webp';
Finder k(String id) => find.byKey(ValueKey(id));

class _QuietTts implements WordTtsService {
  @override
  Future<void> speakReadingRoleAtRateWhile(String line,double rate,bool Function() guard,EnglishReadingRole role,bool korean) async {}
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

void _serveProjectAssets(WidgetTester t) {
  final messenger = t.binding.defaultBinaryMessenger;
  messenger.setMockMessageHandler('flutter/assets', (message) async {
    if (message == null) return null;
    final key = const StringCodec().decodeMessage(message);
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object>{});
    }
    if (key == null || !key.startsWith('assets/')) return null;
    final file = File(key);
    if (!file.existsSync()) return null;
    return ByteData.sublistView(file.readAsBytesSync());
  });
  addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
  rootBundle.clear();
  addTearDown(rootBundle.clear);
}

Future<void> _fonts(WidgetTester t) async {
  await t.runAsync(() async {
    final regular = ByteData.sublistView(
      File('assets/fonts/worksheet/GothicA1-Regular.ttf').readAsBytesSync(),
    );
    final bold = ByteData.sublistView(
      File('assets/fonts/worksheet/GothicA1-Bold.ttf').readAsBytesSync(),
    );
    for (final name in ['MopheCapture', 'Roboto', 'Noto Sans KR']) {
      final korean = FontLoader(name)
        ..addFont(Future.value(regular))
        ..addFont(Future.value(bold));
      await korean.load();
    }
    final path =
        Platform.environment['MOPHE_TEST_ICONS'] ??
        r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf';
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    await icons.load();
  });
}

Future<void> _settle(WidgetTester t) async {
  await t.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 22));
    await t.pump();
  });
  await t.pumpAndSettle();
}

void _viewport(WidgetTester t) {
  t.view.physicalSize = const Size(1024, 480);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

Widget _app(Widget home, {bool capture = false}) {
  final theme = AppTheme.dark;
  return RepaintBoundary(
    key: _capture,
    child: ProviderScope(
      overrides: [
        wordTtsServiceProvider.overrideWithValue(_QuietTts()),
        quizSoundServiceProvider.overrideWithValue(_QuietSounds()),
      ],
      child: MaterialApp(
        theme: !capture
            ? theme
            : theme.copyWith(
                textTheme: theme.textTheme.apply(fontFamily: 'MopheCapture'),
                appBarTheme: theme.appBarTheme.copyWith(
                  titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
                    fontFamily: 'MopheCapture',
                  ),
                ),
              ),
        debugShowCheckedModeBanner: false,
        home: home,
      ),
    ),
  );
}

Future<void> _tap(WidgetTester t, String key) async {
  final target = k(key);
  expect(target, findsOneWidget, reason: key);
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget, reason: key);
  await t.tap(target);
  await _settle(t);
}

Future<void> _save(WidgetTester t, String? path, String name) async {
  if (path == null) return;
  // Wait for full-size decoded lesson illustrations before rasterizing.
  await t.runAsync(() async {
    final scene = find.byType(Image).evaluate().toList();
    await Future.wait([
      for (final element in scene)
        precacheImage((element.widget as Image).image, element),
    ]).timeout(const Duration(seconds: 7));
  });
  await t.pumpAndSettle();
  expect(t.takeException(), isNull, reason: name);
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(
      find.byKey(_capture),
    );
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final dir = Directory(path)..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
}

void main() {
  final path = Platform.environment['MOPHE_ERASER_SCREENSHOTS'];

  testWidgets('public grade-2 catalog entry opens guided lesson', (t) async {
    _viewport(t);
    _serveProjectAssets(t);
    // This test exercises the entitled reader route; it must not bypass the live gate.
    SharedPreferences.setMockInitialValues({
      'direct_content_unlocks_v1': <String>[
        'learningPass:elem_english_reading:all',
      ],
    });
    await t.pumpWidget(
      _app(const ElementaryEnglishReadingScreen(enableReviewedPreview: false)),
    );
    await _settle(t);
    if (k('english-travel-skip').evaluate().isNotEmpty) {
      await _tap(t, 'english-travel-skip');
    }
    await _tap(t, 'english-reading-grade-2');
    // Landscape grade tabs select the catalog; opening its recommended lesson
    // is the second tap (portrait's old direct entry is a different route).
    await _tap(t, 'english-reading-recommend');
    expect(find.byType(EnglishEraserGuidedScreen), findsOneWidget);
    expect(k('eraser-next'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'guided eraser lesson reaches recap and a map with wrong-answer retry and two search paths',
    (t) async {
      _viewport(t);
      _serveProjectAssets(t);
      if (path != null) await _fonts(t);
      final english = <String>[];
      final korean = <String>[];
      var sounds = 0;
      final cues = <EraserSpeaker>[];
      List<EraserChatLine> chat() =>
          t.widget<EraserMessenger>(k('eraser-messenger')).lines;
      Future<void> open() async {
        await t.pumpWidget(
          _app(
            Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  key: const ValueKey('eraser-open-test'),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => EnglishEraserGuidedScreen(
                        title: '문구점에서 지우개 고르기',
                        imageAsset: _scene,
                        hotspot: const Rect.fromLTWH(.069, .585, .085, .105),
                        speakKorean: (line) async {
                          korean.add(line);
                        },
                        speakEnglish: (line) async {
                          english.add(line);
                        },
                        stopSpeaking: () async {},
                        dialogueCue: (actor) async {
                          cues.add(actor);
                        },
                        correctSound: () async {
                          sounds++;
                        },
                      ),
                    ),
                  ),
                  child: const Text('지도'),
                ),
              ),
            ),
            capture: path != null,
          ),
        );
        await _settle(t);
        await _tap(t, 'eraser-open-test');
      }

      Future<void> next() => _tap(t, 'eraser-next');
      Future<void> throughIntro() async {
        for (var n = 0; n < 13; n++) {
          await next();
        }
      }

      await open();
      await next();
      await _save(t, path, '01_한국어_상황극');
      for (var n = 1; n < 5; n++) {
        await next();
      }
      expect(find.textContaining('Which eraser do you want?'), findsWidgets);
      await _save(t, path, '02_영어_말풍선');
      for (var n = 5; n < 9; n++) {
        await next();
      }
      expect(
        chat().map((e) => e.text),
        containsAllInOrder([
          '어떤 지우개를 원해?',
          '파란색 지우개를 부탁해.',
          '여기, 받아.',
          'Which eraser do you want?',
          'The blue one, please.',
          'Here you go.',
        ]),
      );
      expect(cues, containsAll(EraserSpeaker.values));
      final count = chat().length;
      final preListen = cues.length;
      await _tap(t, 'eraser-listen');
      expect(
        chat().length,
        count,
        reason: 'relistening does not duplicate chat',
      );
      expect(
        cues.length,
        preListen,
        reason: 'manual listening is not a new message',
      );
      final chatScroll = find.descendant(
        of: k('eraser-messenger-scroll'),
        matching: find.byType(Scrollable),
      );
      final position = t.state<ScrollableState>(chatScroll).position;
      expect(position.pixels, greaterThan(0));
      position.jumpTo(0);
      await _settle(t);
      expect(find.textContaining('어떤 지우개를 원해?'), findsWidgets);
      position.jumpTo(position.maxScrollExtent);
      await _settle(t);
      await _save(t, path, '03_호롱이_문장해설');
      for (var n = 9; n < 13; n++) {
        await next();
      }
      expect(k('eraser-hint'), findsOneWidget);
      await _tap(t, 'eraser-hotspot');
      expect(k('eraser-found-ring'), findsOneWidget);
      expect(sounds, 1);
      await _save(t, path, '04_호롱이_찾기_정답표시');
      await next();
      await _tap(t, 'eraser-cue-toggle');
      final mutedAt = cues.length;
      await _tap(t, 'eraser-option-2');
      expect(cues.length, mutedAt);
      expect(sounds, 1);
      expect(chat().last.text, contains('파란 연필'));
      expect(chat().first.speaker, EraserSpeaker.horongi);
      await _tap(t, 'eraser-cue-toggle');
      expect(k('eraser-option-1'), findsOneWidget);
      await _save(t, path, '05_기본문제_오답해설');
      await _tap(t, 'eraser-option-1');
      expect(sounds, 2);
      await next();
      await next();
      expect(find.textContaining('Which eraser do you want?'), findsWidgets);
      await _save(t, path, '06_응용문제_같은보기');
      await _tap(t, 'eraser-option-1');
      expect(sounds, 2);
      await _tap(t, 'eraser-option-0');
      expect(sounds, 3);
      await next();
      await next();
      expect(k('eraser-map'), findsOneWidget);
      if (path != null) {
        await _save(t, path, '07_전체정리');
      }
      await _tap(t, 'eraser-map');
      expect(k('eraser-open-test'), findsOneWidget);
      expect(find.byType(EnglishEraserGuidedScreen), findsNothing);
      expect(korean, isNotEmpty);
      expect(english, contains('Which eraser do you want?'));
      expect(english, contains('The blue one, please.'));
      expect(english, contains('Here you go.'));
      expect(t.takeException(), isNull);

      await _tap(t, 'eraser-open-test');
      await throughIntro();
      await _tap(t, 'eraser-hint');
      expect(k('eraser-found-ring'), findsNothing);
      expect(k('english-reading-horongi-hint-ring'), findsOneWidget);
      expect(sounds, 3, reason: 'revealing the hint is not scored as a hit');
      await _tap(t, 'eraser-hotspot');
      expect(k('eraser-found-ring'), findsOneWidget);
      expect(sounds, 4, reason: 'actual hit after hint is scored exactly once');
      await next();
      expect(k('eraser-option-1'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
