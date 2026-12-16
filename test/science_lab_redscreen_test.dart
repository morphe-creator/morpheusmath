import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/domain/electric_lab.dart';
import 'package:morpheusmath/features/science/domain/heat_flow.dart';
import 'package:morpheusmath/features/science/presentation/boat_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/cart_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/electric_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/fall_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/flame_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/gas_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/heat_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/optics_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/pile_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/pressure_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/projectile_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/redox_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/science_training_screen.dart';
import 'package:morpheusmath/features/science/presentation/titration_lab_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  final screens = <String, Widget Function()>{
    'cart': () => const CartLabScreen(),
    'boat': () => const BoatLabScreen(),
    'fall': () => const FallLabScreen(),
    'pile': () => const PileLabScreen(),
    'gas': () => const GasLabScreen(),
    'mirror': () => const OpticsLabScreen.mirrors(),
    'lens': () => const OpticsLabScreen.lenses(),
    'titration': () => const TitrationLabScreen(),
    'redox': () => const RedoxLabScreen(),
    'flame': () => const FlameLabScreen(),
    'heat-paths': () => const HeatLabScreen(),
    'heat-expand': () => const HeatLabScreen(initialMode: HeatLabMode.expand),
    'pressure': () => const PressureLabScreen(),
    'projectile': () => const ProjectileLabScreen(),
    'electric-charge': () => const ElectricLabScreen(),
    'electric-circuit': () =>
        const ElectricLabScreen(initialMode: ElectricMode.circuit),
    'electric-magnet': () =>
        const ElectricLabScreen(initialMode: ElectricMode.magnet),
  };

  for (final size in [
    const Size(412, 915),
    const Size(915, 412),
    const Size(800, 360),
    const Size(740, 360),
  ]) {
    for (final e in screens.entries) {
      testWidgets('${e.key} $size 빨간 화면 없이 그려진다', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final router = GoRouter(
          routes: [GoRoute(path: '/', builder: (c, s) => e.value())],
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
        final errors = <Object>[];
        Object? ex;
        while ((ex = tester.takeException()) != null) {
          errors.add(ex!);
        }
        expect(errors, isEmpty);
        expect(find.byType(ErrorWidget), findsNothing);
      });
    }
  }

  for (final size in [
    const Size(412, 915),
    const Size(915, 412),
    const Size(800, 360),
  ]) {
    testWidgets('과학실험소 지도 $size 물리·화학 칩 전환에도 빨간 화면이 없다', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (c, s) =>
                const ScienceTrainingScreen(campus: ScienceCampus.lab),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('화학'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('물리'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      expect(find.byType(ErrorWidget), findsNothing);
    });
  }
}