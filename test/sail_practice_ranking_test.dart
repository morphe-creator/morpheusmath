import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_game_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_practice_ranking_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'local history de-duplicates a restart without discarding legitimate runs',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repo = SailRepository(await SharedPreferences.getInstance());
      const first = SailBestRecord(
        profit: 20,
        grade: 'D',
        seasonNo: 1,
        atMs: 123,
      );
      const second = SailBestRecord(
        profit: 70,
        grade: 'D',
        seasonNo: 1,
        atMs: 124,
      );
      await repo.addHistory(first);
      await repo.addHistory(first);
      await repo.addHistory(second);
      expect(repo.history().map((r) => r.atMs), [123, 124]);
    },
  );

  testWidgets(
    'explicit publish uses completed season identity once, not on opening',
    (t) async {
      final sent = <Map<String, Object>>[];
      await t.pumpWidget(
        MaterialApp(
          home: SailPracticeRankingDialog(
            run: (seasonNo: 2, startedAtMs: 10, profit: 15000),
            call: (name, args) async {
              if (name == 'submitSailPracticeScore') {
                sent.add(args);
                return {'status': 'bestUpdated'};
              }
              return {'entries': <Object>[], 'myBestProfit': null};
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      final publish = find.byKey(const ValueKey('sail-practice-publish'));
      expect(sent, isEmpty);
      await t.tap(publish);
      await t.pumpAndSettle();
      expect(sent, [
        {'seasonNo': 2, 'startedAtMs': 10, 'profit': 15000},
      ]);
      expect(publish, findsNothing);
    },
  );

  testWidgets('Sail HUD opens ranking and in-progress report cannot publish', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(1200, 650));
    addTearDown(() => t.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.utc(2026, 12, 1).millisecondsSinceEpoch;
    final c = SailController(
      repo: SailRepository(prefs),
      notifier: SailInAppNotifier(),
      isDeveloper: false,
      clock: () => now,
      initial: SailEngine.newState(seed: 400, nowMs: now),
      autoTick: false,
    );
    addTearDown(c.dispose);
    await t.pumpWidget(MaterialApp(home: SailGameScreen(controller: c)));
    await t.pump();
    final rank = find.byKey(const ValueKey('sail-open-practice-ranking'));
    expect(rank, findsOneWidget);
    await t.tap(rank);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SailPracticeRankingDialog), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-practice-publish')), findsNothing);
    Navigator.of(t.element(find.byType(SailPracticeRankingDialog))).pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    c.openReport();
    await t.pump();
    expect(
      find.byKey(const ValueKey('sail-share-completed-season')),
      findsNothing,
    );
  });
}
