import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/social/sim_room/sail/data/sail_adapters.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_corp.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_dialogs.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_overlays.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_panels.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_theme.dart';

const t0 = 1798761600000;
const dest = 'london';

Future<SailController> makeController({SailSharedItemAdapter? items}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final e = SailEngine(SailEngine.newState(seed: 81, nowMs: t0));
  expect(e.buyRumor(dest, t0).ok, isTrue);
  expect(e.buy('lisbon', 'sugar', 3, t0).ok, isTrue);
  final c = SailController(
    repo: SailRepository(prefs),
    notifier: SailInAppNotifier(),
    isDeveloper: false,
    clock: () => t0,
    initial: e.state,
    autoTick: false,
    items: items,
  );
  addTearDown(c.dispose);
  c.planTo(dest);
  return c;
}

SailPlan planFor(SailController c, {int crates = 1}) => SailPlan(
      origin: 'lisbon',
      dest: dest,
      routeId: sailRoutesBetween('lisbon', dest).first.id,
      shipId: c.state.ships.first.id,
      cargo: {'sugar': crates},
      crew: const SailCrew(sailors: 8),
    );

Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(f, 110, scrollable: find.byType(Scrollable).last);
  }
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  for (final outcome in ['skip', 'wrong', 'correct']) {
    testWidgets('actual estimate dialog: $outcome is final, survives re-opening and launches once', (t) async {
      final c = await makeController();
      await t.pumpWidget(MaterialApp(home: Scaffold(body: SailVoyagePanel(c: c))));
      await tapKey(t, 'sail-cargo-sugar-pp');
      await tapKey(t, 'sail-estimate-open');
      final buttons = find.byWidgetPredicate((w) =>
          w is SailHoloButton && (w.key.toString().contains('sail-quiz-')) &&
          w.key != const ValueKey('sail-quiz-skip'));
      expect(buttons.evaluate().length, greaterThan(1));
      expect(find.byKey(const ValueKey('sail-ledger-net')), findsNothing);
      // Match the displayed choice rather than coupling the test to shuffled index.
      final dialog = t.widget<SailEstimateDialog>(find.byType(SailEstimateDialog));
      final choices = dialog.quiz;
      final index = choices.indexWhere((q) => q.correct == (outcome == 'correct'));
      await tapKey(t, outcome == 'skip' ? 'sail-quiz-skip' : 'sail-quiz-$index');
      expect(find.byKey(const ValueKey('sail-ledger-net')), findsOneWidget);
      expect(find.byKey(const ValueKey('sail-quiz-feedback')), findsOneWidget);
      expect(find.byKey(const ValueKey('sail-quiz-skip')), findsNothing);
      expect(t.widgetList<SailHoloButton>(buttons).every((b) => b.onPressed == null), isTrue);
      await tapKey(t, 'sail-dialog-close');
      await tapKey(t, 'sail-estimate-open');
      expect(t.widgetList<SailHoloButton>(buttons).every((b) => b.onPressed == null), isTrue);
      await tapKey(t, 'sail-dialog-close');
      await tapKey(t, 'sail-launch');
      expect(c.engine.activeVoyages, hasLength(1));
      expect(c.state.quizTried, outcome == 'skip' ? 0 : 1);
      expect(c.state.quizRight, outcome == 'correct' ? 1 : 0);
      expect(t.takeException(), isNull);
    });
  }

  test('revealed or selected quote cannot be overwritten; changed ledger has no old answer', () async {
    final c = await makeController();
    final p = planFor(c);
    final estimate = c.engine.estimate(p, t0);
    final good = c.engine.quizChoices(estimate).firstWhere((q) => q.correct);
    await c.recordEstimateAnswer(estimate, null);
    await c.recordEstimateAnswer(estimate, good);
    expect(c.estimateAnswered(estimate), isTrue);
    expect(c.estimateAnswer(estimate), isNull);
    final reloaded = c.repo.load()!;
    final resumed = SailController(
      repo: c.repo,
      notifier: SailInAppNotifier(),
      isDeveloper: false,
      clock: () => t0,
      initial: reloaded,
      autoTick: false,
    );
    addTearDown(resumed.dispose);
    expect(resumed.estimateAnswered(estimate), isTrue);
    await resumed.recordEstimateAnswer(estimate, good);
    expect(resumed.estimateAnswer(estimate), isNull);
    final changed = c.engine.estimate(planFor(c, crates: 2), t0);
    expect(c.estimateAnswered(changed), isFalse);
    expect(c.estimateAnswer(changed), isNull);
    expect(c.launch(planFor(c, crates: 2), useEstimateQuiz: true).ok, isTrue);
    expect(c.state.quizTried, 0);
    expect(c.state.estimateQuizAttempts, isEmpty);
  });

  test('changed launch net does not grade a stale numerical answer', () async {
    final c = await makeController();
    final p = planFor(c);
    final est = c.engine.estimate(p, t0);
    final result = c.engine.launch(p, t0,
        quizAnswer: est.ledger.net,
        quizNetAtQuestion: est.ledger.net + 1);
    expect(result.ok, isTrue);
    expect(result.quizCorrect, isNull);
    expect(c.state.quizTried, 0);
  });

  test('ended season cannot consume a compass', () async {
    final items = SailLocalItems();
    final c = await makeController(items: items);
    c.state.ended = true;
    final old = await items.count(SailItemKind.compass);
    final r = await c.haggleWith(5, compass: true);
    expect(r.status, SailHaggleStatus.locked);
    expect(await items.count(SailItemKind.compass), old);
  });

  const estimated = SailLedger(
    costs: [SailLedgerLine('wages', '급여', 100)],
    revenues: [SailLedgerLine('sale', '판매', 300)],
  );
  const actual = SailLedger(
    costs: [SailLedgerLine('wages', '급여', 150)],
    revenues: [SailLedgerLine('sale', '판매', 280)],
  );
  for (final autoSold in [false, true]) {
    testWidgets('settlement coaching is based on accounting, autoSold=$autoSold', (t) async {
      final s = SailSettlement(
        voyageId: 'test', arriveMs: t0, ledger: actual,
        sold: autoSold ? const {'sugar': 2} : const {},
        lost: const {'sugar': 1}, reasons: const [], autoSold: autoSold,
      );
      await t.pumpWidget(MaterialApp(home: Scaffold(
        body: SailSettlementCoach(settlement: s, estimate: estimated),
      )));
      expect(find.text('호롱이의 항해 돌아보기'), findsOneWidget);
      if (autoSold) {
        expect(find.textContaining('총수입 280두캇 − 총비용 150두캇 = 실제 순이익 +130두캇'), findsOneWidget);
        expect(find.textContaining('순이익 차이는 -70두캇'), findsOneWidget);
      } else {
        expect(find.textContaining('아직 판매하지 않았어요'), findsOneWidget);
        expect(find.textContaining('실제 순이익'), findsNothing);
      }
      expect(t.takeException(), isNull);
    });
  }
}