import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/quiz_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (id, title, size) in [
    ('M-GEO-45', '도형', const Size(915, 412)),
    ('H-DER-18', '그래프', const Size(1280, 800)),
  ]) {
    testWidgets('real math quiz exposes $id $title reference', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      await tester.runAsync(
        () => SettingsRepository(prefs).setBackgroundMusicEnabled(false),
      );
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final problem = id == 'M-GEO-45'
          ? MiddleGeometryProblemGenerator(random: Random(7)).generate(id, 3)[2]
          : HighCalculusProblemGenerator(
              random: Random(7),
            ).generate(id, 1).first;
      final e = problem.geometryExtras!;
      if (id == 'M-GEO-45') {
        expect(e.labels, contains('diagonalComparison'));
        final values = e.markedSides.map(int.parse).toList();
        expect(values[1] + values[2], values[0] * 2);
        expect(values[1], isNot(values[2]));
      } else {
        expect(e.rateGraph, isNotNull);
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            locale: const Locale('ko'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: QuizScreen(
              levelId: id,
              problemCount: 1,
              retryProblems: [problem],
              isRetryMode: true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final tab = find.byKey(const ValueKey('quiz-reference-tab'));
      expect(tab, findsOneWidget);
      expect(
        find.descendant(of: tab, matching: find.text(title)),
        findsOneWidget,
      );
      await tester.tap(tab);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(GeometryDiagramPanel).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  }
}
