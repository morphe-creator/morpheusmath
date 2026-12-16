import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_classroom.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_topic_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reuse ten bundled figures from old resources in eight revised units',
    () async {
      final catalog = await loadScienceTxtCatalog(rootBundle);
      expect(catalog.invalidLessons, 0);
      expect(catalog.plans, hasLength(44));
      final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
      final bundled = assets.listAssets().toSet();
      final seen = <String>{};
      for (final (folder, ids) in [
        (science1FinalDirectory, ['SCI1-21', 'SCI1-22']),
        (
          science2FinalDirectory,
          ['SCI2-01', 'SCI2-04', 'SCI2-10', 'SCI2-11', 'SCI2-14', 'SCI2-17'],
        ),
      ]) {
        for (final id in ids) {
          final source = await rootBundle.loadString('$folder$id.txt');
          final paths = RegExp(
            r'^그림: (assets/[^ |]+[.]webp) [|]',
            multiLine: true,
          ).allMatches(source).map((match) => match[1]!).toList();
          expect(paths, isNotEmpty, reason: id);
          for (final path in paths) {
            expect(bundled, contains(path));
            expect(seen.add(path), isTrue);
            expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
          }
          expect(
            parseScienceTxt(source, id, imageExists: bundled.contains).unitId,
            id,
          );
        }
      }
      expect(seen, hasLength(10));
    },
  );

  testWidgets(
    'new course opens canonical mechanics lesson and retains prior record',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final scores = ScienceScoreRepository(prefs);
      await scores.saveTheoryBest(levelId: 'P-EY-01A-T', correct: 4, total: 5);
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            gamificationRepositoryProvider.overrideWithValue(
              GamificationRepository(prefs),
            ),
          ],
          child: const MaterialApp(
            home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final scroll = find.descendant(
        of: find.byKey(const ValueKey('subject-lab-scroll-science')),
        matching: find.byType(Scrollable),
      );
      final card = find.byKey(const ValueKey('subject-lab-science-역학과 에너지'));
      await tester.scrollUntilVisible(card, 240, scrollable: scroll);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byType(EyClassroom), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      final first = find.byKey(const ValueKey('P-EY-01A-T'));
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EyTopicScreen>(find.byType(EyTopicScreen)).levelId,
        'P-EY-01A-T',
      );
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.byType(EyClassroom), findsOneWidget);
      for (final i in [1, 2]) {
        await tester.tap(find.byKey(ValueKey('ey-group-$i')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            ValueKey('ey-classroom-${MechEnergyCatalog.groups[i].zoneId}'),
          ),
          findsOneWidget,
        );
      }
      expect(scores.bestFor('P-EY-01A-T')?.percent, 80);
      expect(tester.takeException(), isNull);
    },
  );
}
