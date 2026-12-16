import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_companion_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_town_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final units = allSkillLevels
    .where(
      (l) => l.implemented && !l.isAdvanced && l.kind == SkillLevelKind.normal,
    )
    .map((l) => l.id)
    .toSet()
    .take(16)
    .toList();
const perfect = {'score': 100, 'grade': 's'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'keeps genuine grades, separates subjects and does not write saves',
    () async {
      final advanced = allSkillLevels.firstWhere(
        (l) =>
            l.isAdvanced &&
            l.kind == SkillLevelKind.normal &&
            allSkillLevels.any(
              (base) => base.id == l.advancedOf && base.implemented,
            ),
      );
      final math = jsonEncode({
        advanced.advancedOf!: perfect,
        advanced.id: perfect,
        'not-a-curriculum-level': perfect,
        units.firstWhere((u) => u != advanced.advancedOf): 100,
      });
      SharedPreferences.setMockInitialValues({
        StorageKeys.mathBestScores: math,
        StorageKeys.wordBestScores: jsonEncode({
          'theme_one': perfect,
          'practice_test:theme_one,theme_two': perfect,
          'theme_two': {'score': 100, 'grade': 'a'},
        }),
        SailRepository.stateKey: 'untouched',
      });
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final ranks = SailCompanionProgress.read(prefs);
      expect(ranks['guard']!.score, 55);
      expect(ranks['negotiator']!.score, 58);
      expect(ranks['guard']!.rank, SailCompanionRank.c);
      expect(ranks['secretary']!.source, isNull);
      expect(prefs.getKeys(), keys);
      expect(prefs.getString(SailRepository.stateKey), 'untouched');
      expect(prefs.getString(StorageKeys.mathBestScores), math);
    },
  );

  test(
    'rank thresholds and exact next rank do not depend on repeated attempts',
    () {
      for (final (n, rank) in [
        (0, SailCompanionRank.c),
        (49, SailCompanionRank.c),
        (50, SailCompanionRank.b),
        (249, SailCompanionRank.b),
        (250, SailCompanionRank.a),
        (500, SailCompanionRank.a),
      ]) {
        expect(SailCompanionProgress(n, '수학', '정산력').rank, rank);
      }
      expect(SailCompanionRank.a.next, isNull);
    },
  );

  testWidgets('Lisbon lodging shows earned grade and next target without art', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.mathBestScores: jsonEncode({
        for (final id in units.take(10)) id: perfect,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    const now = 1798761600000;
    final c = SailController(
      repo: SailRepository(prefs),
      notifier: SailInAppNotifier(),
      isDeveloper: false,
      initial: SailEngine.newState(seed: 91, nowMs: now),
      clock: () => now,
      autoTick: false,
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SailTownDialog(c: c)),
      ),
    );
    await t.tap(find.byKey(const ValueKey('sail-town-lodging')));
    await t.pumpAndSettle();
    final member = find.byKey(const ValueKey('sail-lodging-accountant'));
    await t.ensureVisible(member);
    await t.tap(member);
    await t.pumpAndSettle();
    expect(find.textContaining('회계사 · B등급'), findsOneWidget);
    expect(find.text('다음 A등급까지 200점'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
