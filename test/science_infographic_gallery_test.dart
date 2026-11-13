import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_curriculum.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/presentation/science_infographic_gallery_screen.dart';
import 'package:morpheusmath/features/science/presentation/science_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 인포그래픽 모아보기: 학습 선택 화면에서 열리고, 고1·중1 모든 단원의 목록이 그려진다.
/// 문제에는 figureRequired가 true인 문항에만 그림이 붙는다(중1은 현재 없음).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpReal(WidgetTester tester, [int n = 4]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('학습 선택 화면(학년별 · 고1 통합과학)에서 단원 배너 버튼으로 모아보기가 열린다', (tester) async {
    tester.view.physicalSize = const Size(780, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ScienceTrainingScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('학년별'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('고1 통합과학'));
    await tester.pump(const Duration(milliseconds: 300));
    final button = find.byKey(const ValueKey('science-zone-gallery-button'));
    expect(button, findsWidgets, reason: '단원 배너에 인포그래픽 모아보기 버튼이 있어야 한다');
    await tester.tap(button.first);
    await pumpReal(tester);
    expect(
      find.byKey(const ValueKey('science-infographic-gallery')),
      findsOneWidget,
    );
    expect(find.text('인포그래픽 모아보기'), findsWidgets);
    expect(
      find.byKey(const ValueKey('science-gallery-card-0')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('중1 U01~U07 모아보기도 같은 화면으로 열린다', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var unit = 1; unit <= 7; unit++) {
      final figures = (await tester.runAsync(
        () => ScienceMiddle1Json.figuresForUnit(unit),
      ))!;
      expect(figures, isNotEmpty, reason: '중1 U0$unit');
      await tester.pumpWidget(
        MaterialApp(
          home: ScienceInfographicGalleryScreen(
            key: UniqueKey(),
            target: ScienceInfographicGalleryTarget(
              ScienceGallerySubject.middle1,
              unit,
            ),
            title: '중1 U0$unit',
          ),
        ),
      );
      await pumpReal(tester);
      expect(
        find.byKey(const ValueKey('science-gallery-card-0')),
        findsOneWidget,
        reason: '중1 U0$unit',
      );
      expect(tester.takeException(), isNull, reason: '중1 U0$unit');
    }
  });

  testWidgets('그림이 없는 단원은 안내 문구를 보여 준다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ScienceInfographicGalleryScreen(
          target: const ScienceInfographicGalleryTarget(
            ScienceGallerySubject.high1,
            1,
          ),
          title: '빈 목록',
          figuresLoader: () async => const [],
        ),
      ),
    );
    await pumpReal(tester, 2);
    expect(find.byKey(const ValueKey('science-gallery-empty')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('중1: 그림이 있는 문항마다 figureRequired가 있고, 문제 화면에는 그림이 붙지 않는다', () async {
    final units = await ScienceMiddle1Json.loadAll();
    expect(units, hasLength(7));
    final problems = <String>[];
    var withFigure = 0;
    var required = 0;
    for (final unit in units) {
      for (final map in [
        unit.practiceByTopic,
        unit.examByTopic,
        unit.advancedByTopic,
      ]) {
        for (final item in map.values.expand((e) => e)) {
          if (item.imageAsset != null) {
            problems.add('${item.id} 그림이 문제에 붙음');
          }
          if (RegExp(r'·\s*그림\s*\d+\s*\]').hasMatch(item.question)) {
            problems.add('${item.id} 숨긴 그림 번호가 문제에 남음');
          }
        }
      }
    }
    for (var u = 1; u <= 7; u++) {
      final root =
          jsonDecode(
                await rootBundle.loadString(
                  'assets/science/middle1/data/U0$u.json',
                ),
              )
              as Map<String, dynamic>;
      for (final section in ['practiceMc', 'exam', 'advanced']) {
        for (final raw in (root[section] as List? ?? const [])) {
          final row = raw as Map<String, dynamic>;
          final fid = row['figureId'];
          if (fid != null && '$fid'.isNotEmpty) {
            withFigure++;
            if (row['figureRequired'] is! bool) {
              problems.add('${row['itemId']} figureRequired 없음');
            }
            if (row['figureRequired'] == true) required++;
          }
        }
      }
    }
    // ignore: avoid_print
    print('중1: 그림 있는 문항 $withFigure개 중 필요 $required개');
    expect(withFigure, greaterThan(150));
    expect(problems, isEmpty, reason: problems.take(30).join('\n'));
  });

  test('zone id → 모아보기 단원 연결이 두 과목 모두 U01~U07을 덮는다', () {
    for (var u = 1; u <= 7; u++) {
      final n = u.toString().padLeft(2, '0');
      expect(
        ScienceInfographicGalleryTarget.fromZoneId(
          'integrated-science2-u$n',
        )?.unitNo,
        u,
      );
      expect(
        ScienceInfographicGalleryTarget.fromZoneId('middle1-u$n')?.subject,
        ScienceGallerySubject.middle1,
      );
    }
    expect(ScienceMiddle1Curriculum.zones.length, 7);
    expect(ScienceHigh1Json.excludedFigureIds, isEmpty);
  });
}
