import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_quiz_view.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_topic_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 2400×1080 폰(밀도 2.625)의 논리 크기.
const _landscape = Size(914, 411);
const _pixelRatio = 2400 / 914;
const _shotKey = ValueKey('ey-shot');

bool _fontLoaded = false;

Future<void> _loadKoreanFont() async {
  if (_fontLoaded) return;
  final file = File('test/fonts/NanumBarunGothicBold.ttf');
  if (!file.existsSync()) return;
  final bytes = Uint8List.fromList(file.readAsBytesSync());
  final loader = FontLoader('Roboto');
  loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  await loader.load();
  // 아이콘 글꼴(없으면 네모로 찍힌다).
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final iconBytes = Uint8List.fromList(icons.readAsBytesSync());
      final iconLoader = FontLoader('MaterialIcons');
      iconLoader.addFont(Future<ByteData>.value(ByteData.sublistView(iconBytes)));
      await iconLoader.load();
    }
  }
  _fontLoaded = true;
}

Future<SharedPreferences> _prefs({int yellow = 0}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.blueStars: 0,
    StorageKeys.yellowStars: yellow,
  });
  return SharedPreferences.getInstance();
}

class _SilentSound extends QuizSoundService {
  @override
  Future<void> playCorrect() async {}

  @override
  Future<void> playWrong() async {}
}

Future<void> _pump(WidgetTester tester, Widget child, {int yellow = 0}) async {
  final prefs = await _prefs(yellow: yellow);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.binding.setSurfaceSize(_landscape);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        gamificationRepositoryProvider.overrideWithValue(
          GamificationRepository(prefs),
        ),
        quizSoundServiceProvider.overrideWith((ref) => _SilentSound()),
      ],
      child: MediaQuery(
        data: const MediaQueryData(size: _landscape),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          // 대화상자(그림 팝업)까지 찍히도록 Navigator 바깥을 감싼다.
          builder: (context, nav) =>
              RepaintBoundary(key: _shotKey, child: nav),
          home: child,
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pump(const Duration(milliseconds: 600));
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shotKey),
  );
  final png = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  });
  final dir = Directory('build/mech_app');
  dir.createSync(recursive: true);
  final file = File('${dir.path}/$name.png');
  file.writeAsBytesSync(png!);
  expect(file.lengthSync(), greaterThan(1000));
}

void main() {
  setUpAll(_loadKoreanFont);

  testWidgets('개념: 왼쪽 요점, 오른쪽 학생–선생님 문답, 그림은 버튼으로만', (
    tester,
  ) async {
    await _pump(tester, const EyTopicScreen(levelId: 'P-EY-01A-T'));
    expect(find.byKey(const ValueKey('ey-points')), findsOneWidget);
    expect(find.byKey(const ValueKey('ey-dialogue')), findsOneWidget);
    final left = tester.getRect(find.byKey(const ValueKey('ey-points')));
    final right = tester.getRect(find.byKey(const ValueKey('ey-dialogue')));
    expect(left.right, lessThan(right.left));
    expect(find.text('핵심'), findsOneWidget);
    expect(find.text('왜 그럴까?'), findsOneWidget);
    expect(find.text('학생'), findsWidgets);
    expect(find.text('선생님'), findsWidgets);
    expect(find.byType(Image), findsNothing);
    expect(find.text('도형 보기'), findsWidgets);
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_01A_p1_concept');

    // 평행사변형 쪽(5번째)으로 이동: 수식(근호·첨자)이 조판된다.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const ValueKey('ey-next')));
      await tester.pump();
    }
    expect(find.textContaining('평행사변형'), findsWidgets);
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_01A_p5_parallelogram');

    // 버튼은 아래 한 줄에 있다.
    final prev = tester.getRect(find.byKey(const ValueKey('ey-prev')));
    final next = tester.getRect(find.byKey(const ValueKey('ey-next')));
    expect((prev.center.dy - next.center.dy).abs(), lessThan(1));
  });

  testWidgets('개념: 각 단원 모든 쪽이 가로 화면에서 넘치지 않는다', (tester) async {
    for (final u in MechEnergyCatalog.units) {
      await _pump(tester, EyTopicScreen(levelId: '${u.topicId}-T'));
      for (var i = 0; i < u.sections.length; i++) {
        expect(tester.takeException(), isNull, reason: '${u.topicId} $i');
        if (i < u.sections.length - 1) {
          await tester.tap(find.byKey(const ValueKey('ey-next')));
          await tester.pump();
        }
      }
      expect(find.byKey(const ValueKey('ey-start-quiz')), findsOneWidget);
    }
  });

  testWidgets('그림 팝업과 다른 단원 화면 캡처', (tester) async {
    await _pump(tester, const EyTopicScreen(levelId: 'P-EY-02A-T'));
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const ValueKey('ey-next')));
      await tester.pump();
    }
    await _shot(tester, 'ey_02A_p5_range');
    final unit = MechEnergyCatalog.unitFor('P-EY-02A-T')!;
    final fig = unit.figures['E4']!;
    final ctx = tester.element(find.byType(EyTopicScreen));
    await tester.runAsync(() => precacheImage(AssetImage(fig.asset), ctx));
    await tester.tap(find.byKey(const ValueKey('ey-figure-E4')));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    await _shot(tester, 'ey_02A_figure_popup');
  });

  testWidgets('개념 문제·연습 문제 화면(보기·해설·도형 보기)', (tester) async {
    final unit = MechEnergyCatalog.unitFor('P-EY-01B-P')!;
    final item = unit.practiceItems.firstWhere((i) => i.figureId != null);
    final wrong = (item.correctIndex + 1) % item.choices.length;
    await _pump(
      tester,
      Theme(
        data: EyChrome.theme(AppTheme.dark),
        child: Scaffold(
          backgroundColor: EyChrome.paper,
          body: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: EyQuizView(
              unit: unit,
              item: item,
              index: 3,
              total: unit.practiceItems.length,
              selected: wrong,
              answered: true,
              onSelect: (_) {},
              onPrimary: () {},
              onPrev: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('도형 보기'), findsOneWidget);
    expect(find.text('해설'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_01B_practice_answered');
  });

  testWidgets('3A~6 개념 쪽 캡처(10쪽짜리 6단원 포함)', (tester) async {
    await _pump(tester, const EyTopicScreen(levelId: 'P-EY-03A-T'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('ey-next')));
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_03A_p4_centripetal');
    await _pump(tester, const EyTopicScreen(levelId: 'P-EY-05-T'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('ey-next')));
      await tester.pump();
    }
    await _shot(tester, 'ey_05_p4_escape');
    await _pump(tester, const EyTopicScreen(levelId: 'P-EY-06-T'));
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const ValueKey('ey-next')));
      await tester.pump();
    }
    expect(find.text('10'), findsWidgets);
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_06_p6_equivalence');
  });

  testWidgets('대단원 Ⅱ·Ⅲ 개념 쪽 캡처', (tester) async {
    Future<void> openAt(String id, int page, String name) async {
      await _pump(tester, EyTopicScreen(levelId: id));
      for (var i = 0; i < page; i++) {
        await tester.tap(find.byKey(const ValueKey('ey-next')));
        await tester.pump();
      }
      expect(tester.takeException(), isNull, reason: id);
      await _shot(tester, name);
    }

    await openAt('P-EY-09-T', 3, 'ey_09_p4_first_law');
    await openAt('P-EY-11-T', 5, 'ey_11_p6_entropy');
    await openAt('P-EY-15-T', 2, 'ey_15_p3_interference');
    await openAt('P-EY-16-T', 6, 'ey_16_p7_closed_pipe');
  });

  testWidgets('통합 모의: 노랑별 10개(20문항) 확인 뒤 20문항을 푼다', (tester) async {
    await _pump(
      tester,
      const EyTopicScreen(levelId: 'P-EY-I-M1'),
      yellow: 12,
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.textContaining('10개 사용'), findsWidgets);
    await tester.tap(find.textContaining('10개 사용').last);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('1 / 20'), findsOneWidget);
    final mock = MechEnergyCatalog.mockFor('P-EY-I-M1')!;
    expect(mock.slots.length, 20);
    await tester.tap(find.byKey(const ValueKey('ey-choice-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ey-quiz-primary')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_mock_I_M1_q1');
    // 별 사용 안내(스낵바) 타이머가 끝나기를 기다린다.
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('개념 문제로 넘어가 풀고 결과까지 간다', (tester) async {
    await _pump(tester, const EyTopicScreen(levelId: 'P-EY-02B-T'));
    final unit = MechEnergyCatalog.unitFor('P-EY-02B-T')!;
    for (var i = 0; i < unit.sections.length - 1; i++) {
      await tester.tap(find.byKey(const ValueKey('ey-next')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('ey-start-quiz')));
    await tester.pump();
    final first = unit.conceptItems.first;
    await tester.tap(find.byKey(ValueKey('ey-choice-${first.correctIndex}')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ey-quiz-primary')));
    await tester.pump();
    expect(find.text('정답이에요'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _shot(tester, 'ey_02B_concept_quiz');
  });
}
