import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/science_grade.dart';
import 'package:morpheusmath/features/science/presentation/science_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<String> _levelIds(ScienceGradeFilter grade) => [
  for (final zone in ScienceGradeView.zonesFor(grade))
    for (final level in zone.levels) level.id,
];

List<String> _catalogIds() => [
  for (final group in MechEnergyCatalog.groups)
    for (final level in MechEnergyCatalog.levelsOf(group)) level.id,
];

void main() {
  final catalogIds = _catalogIds();

  test('고2·3 선택 칸에 역학과 에너지가 같은 ID로 보인다', () {
    final zones = ScienceGradeView.zonesFor(
      ScienceGradeFilter.high2High3Elective,
    );
    expect(zones.map((z) => z.id).toList(), MechEnergyCatalog.zoneIds);
    expect(zones.every((z) => z.titleKo == '역학과 에너지'), isTrue);
    expect(zones.map((z) => z.subtitleKo).toList(), [
      '시공간과 운동',
      '열과 에너지',
      '탄성파와 소리',
    ]);

    final ids = _levelIds(ScienceGradeFilter.high2High3Elective);
    expect(ids, catalogIds);
    expect(ids.toSet().length, ids.length);
    expect(ids, isNotEmpty);
    expect(ids.every((id) => id.startsWith('P-EY-')), isTrue);
  });

  test('전체 학년에도 같은 역학과 에너지 ID가 있고, 다른 학년 칸에는 없다', () {
    final inAll = _levelIds(
      ScienceGradeFilter.all,
    ).where((id) => id.startsWith('P-EY-')).toList();
    expect(inAll, catalogIds);

    for (final grade in [
      ScienceGradeFilter.middle1,
      ScienceGradeFilter.middle2,
      ScienceGradeFilter.high1IntegratedScience2,
    ]) {
      expect(
        _levelIds(grade).where((id) => id.startsWith('P-EY-')),
        isEmpty,
        reason: ScienceGradeView.labelKo(grade),
      );
    }
  });

  test('고2·3 선택 칸은 역학과 에너지만 담고 레벨을 복제하지 않는다', () {
    final ids = _levelIds(ScienceGradeFilter.high2High3Elective);
    expect(ids.any((id) => id.startsWith('IS2-')), isFalse);
    expect(ids.any((id) => id.startsWith('P-ME-')), isFalse);
    expect(ids.where((id) => id == 'P-EY-01A-T').length, 1);
  });

  testWidgets('학년별 보기에서 고2·3 선택을 누르면 역학과 에너지 존이 열린다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('학년별'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('고2·3 선택'), findsOneWidget);

    await tester.ensureVisible(find.text('고2·3 선택'));
    await tester.tap(find.text('고2·3 선택'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('역학과 에너지'), findsNWidgets(3));
    expect(find.text('시공간과 운동'), findsOneWidget);
    expect(find.text('열과 에너지'), findsOneWidget);
    expect(find.text('탄성파와 소리'), findsOneWidget);

    await tester.tap(find.text('중1'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('역학과 에너지'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
