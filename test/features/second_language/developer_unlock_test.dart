import 'dart:convert';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/presentation/kana_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/sentence_study_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _bypassKey = ValueKey('second-lang-bypass');
const _passSheet = ValueKey('learningPassSheet');

/// 테스트 환경에는 TTS·녹음·오디오 플러그인이 없다. 채널 호출을 빈 응답으로 받아
/// 학습 화면을 열 때 MissingPluginException이 테스트 실패로 잡히지 않게 한다.
void _mockPlatformPlugins() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final name in const [
    'flutter_tts',
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global',
    'com.llfbandit.record/messages',
    'com.llfbandit.record/events',
  ]) {
    messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
      if (call.method == 'create') return 'mock-player';
      return 1;
    });
  }
  for (final name in const [
    'xyz.luan/audioplayers.global/events',
    'com.llfbandit.record/events',
  ]) {
    messenger.setMockMethodCallHandler(MethodChannel(name), (call) async => null);
  }
}

Future<SharedPreferences> _pumpHub(
  WidgetTester tester, {
  required bool developer,
}) async {
  _mockPlatformPlugins();
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    if (developer) StorageKeys.googleUserEmail: AdminConfig.googleEmail,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: SecondLanguageHubScreen()),
    ),
  );
  await tester.pump();
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty &&
        find.textContaining('히라가나 あ행').evaluate().isNotEmpty) {
      break;
    }
  }
  await tester.pump(const Duration(milliseconds: 400));
  return prefs;
}

/// 목록이 길어 화면 밖에 있는 단원은 보일 때까지 스크롤해서 찾는다.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  final lists = find.byType(Scrollable);
  for (final list in lists.evaluate().toList()) {
    try {
      await tester.scrollUntilVisible(
        finder,
        240,
        scrollable: find.byWidget(list.widget),
        maxScrolls: 40,
      );
    } catch (_) {
      // 가로 스크롤 등 다른 스크롤 영역이면 다음 영역을 시도한다.
    }
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _selectSegment(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
}

Future<void> _openStage(
  WidgetTester tester, {
  required String unit,
  required String stage,
}) async {
  await _tapVisible(tester, find.textContaining(unit));
  await _tapVisible(tester, find.textContaining(stage));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pumpAndSettle();
}

/// 테스트 환경에는 TTS·녹음·오디오 플러그인이 없어 학습 화면을 열 때
/// MissingPluginException이 올라온다. 그 예외만 흘려보내고 나머지는 다시 던진다.
void _drainPluginExceptions(WidgetTester tester) {
  for (var i = 0; i < 10; i++) {
    final e = tester.takeException();
    if (e == null) return;
    if (e is MissingPluginException) continue;
    if (e is String && e.startsWith('Multiple exceptions')) continue;
    throw e;
  }
}

void main() {
  testWidgets('개발자 계정은 칩 없이 일본어 네 갈래의 뒤쪽 단원을 모두 연다', (tester) async {
    final prefs = await _pumpHub(tester, developer: true);
    expect(tester.widget<FilterChip>(find.byKey(_bypassKey)).selected, isTrue);

    // 1단계 · 입문: 뒤쪽 가나 행
    await _openStage(
      tester,
      unit: '히라가나 わ · を · ん',
      stage: '쓰기 · 듣기 · 말하기 학습',
    );
    expect(find.textContaining('잠김 · 앞 단원'), findsNothing);
    expect(find.byKey(_passSheet), findsNothing);
    _drainPluginExceptions(tester);
    expect(find.byType(KanaStudyScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(KanaStudyScreen))).pop();
    await tester.pumpAndSettle();

    // 2단계 · 기초: 마지막 교과서 단원
    await _selectSegment(tester, '2단계 · 기초');
    await _openStage(
      tester,
      unit: '기본 경어(존경어·겸양어)와 실전 회화',
      stage: 'Step 학습',
    );
    expect(find.textContaining('잠김 · 앞 단원'), findsNothing);
    expect(find.byKey(_passSheet), findsNothing);
    _drainPluginExceptions(tester);
    expect(find.byType(SentenceStudyScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(SentenceStudyScreen))).pop();
    await tester.pumpAndSettle();

    // 한자: 뒤쪽 단원
    await _selectSegment(tester, '한자');
    await _openStage(
      tester,
      unit: '기초 한자 16 · 거리와 교통',
      stage: '부수 · 획순 · 한일 비교 학습',
    );
    expect(find.textContaining('잠김 · 앞 단원'), findsNothing);
    expect(find.byKey(_passSheet), findsNothing);
    _drainPluginExceptions(tester);
    expect(find.byType(KanjiStudyScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(KanjiStudyScreen))).pop();
    await tester.pumpAndSettle();

    // 3단계 · 실전: JLPT 모의시험
    await _selectSegment(tester, '3단계 · 실전');
    await _openStage(
      tester,
      unit: 'JLPT N1 · 통합 미니 모의시험',
      stage: 'JLPT N1 실전 퀴즈',
    );
    expect(find.byKey(_passSheet), findsNothing);
    _drainPluginExceptions(tester);
    expect(find.byType(ReadingQuizScreen), findsOneWidget);

    // 개발자 확인만으로 진도·이용권 기록은 생기지 않는다.
    expect(
      prefs.getKeys().where((k) => k.startsWith('classroom_result_v1:')),
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('일반 계정은 일본어 순차 잠금이 그대로 유지된다', (tester) async {
    await tester.runAsync(() async {
      final manifest = jsonDecode(await rootBundle.loadString('assets/second_language/manifest.json')) as Map<String, dynamic>;
      for (final key in const ['kanaFiles', 'kanjiFiles', 'jlptFiles', 'vocabFiles']) {
        for (final path in (manifest[key] as List<dynamic>? ?? const [])) {
          // ignore: avoid_print
          print('DBG STEP ' + path.toString());
          final raw = await rootBundle.loadString(path as String).timeout(const Duration(seconds: 3), onTimeout: () => 'TIMEOUT');
          if (raw == 'TIMEOUT') {
            // ignore: avoid_print
            print('DBG TIMEOUT ' + path);
            return;
          }
          final data = jsonDecode(raw) as Map<String, dynamic>;
          for (final u in (data['units'] as List<dynamic>? ?? const [])) {
            if (u is Map<String, dynamic>) {
              if (key == 'kanaFiles') KanaUnit.fromJson(u);
              if (key == 'kanjiFiles') KanjiUnit.fromJson(u);
              if (key == 'vocabFiles') VocabConversationUnit.fromJson(u);
            }
          }
          for (final u in (data['tracks'] as List<dynamic>? ?? const [])) {
            if (u is Map<String, dynamic>) JlptLevelTrack.fromJson(u);
          }
        }
      }
      // ignore: avoid_print
      print('DBG STEPS done');
      try {
        final c = await SecondLanguageRepository().loadCatalog().timeout(const Duration(seconds: 3));
        // ignore: avoid_print
        print('DBG CAT ok ' + c.kanaUnits.length.toString());
      } catch (e) {
        // ignore: avoid_print
        print('DBG CAT err ' + e.toString());
      }
    });
    await _pumpHub(tester, developer: false);
    expect(find.byKey(_bypassKey), findsNothing);
    await _tapVisible(tester, find.textContaining('히라가나 わ · を · ん'));
    expect(find.textContaining('잠김 · 앞 단원'), findsOneWidget);

    await _selectSegment(tester, '2단계 · 기초');
    await _tapVisible(tester, find.textContaining('기본 경어(존경어·겸양어)와 실전 회화'));
    expect(find.textContaining('잠김 · 앞 단원'), findsOneWidget);
    expect(find.byType(SentenceStudyScreen), findsNothing);
  });
}
