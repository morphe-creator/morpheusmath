import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_departure_guidance.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_panels.dart';

const now = 1798761600000;
const dest = 'london';

SailEngine makeEngine({int level = 2}) => SailEngine(SailEngine.newState(seed: 81, nowMs: now, unlockedLevel: level));

void main() {
  test('destination guidance reports unknown, historical rumor, and current quote', () {
    final e = makeEngine();
    final p = SailPlan(
      origin: 'lisbon', dest: dest,
      routeId: sailRoutesBetween('lisbon', dest).first.id,
      shipId: e.state.ships.first.id,
      cargo: const {'sugar': 1, 'pepper': 0},
      crew: const SailCrew(sailors: 8),
    );
    expect(sailDeparturePrices(e, p, now).single.source, SailDeparturePriceSource.unknown);
    expect(e.buyRumor(dest, now).ok, isTrue);
    final later = now + 2 * kSailMsPerGameDay;
    final stale = sailDeparturePrices(e, p, later).single;
    expect(stale.source, SailDeparturePriceSource.rumor);
    expect(stale.ageDays, closeTo(2, 0.001));
    expect(stale.unitPrice, e.state.rumors[dest]!.sell['sugar']);
    e.state.posts.add(dest);
    final current = sailDeparturePrices(e, p, later).single;
    expect(current.source, SailDeparturePriceSource.current);
    expect(current.unitPrice, e.quote(dest, 'sugar', later).sell);
    expect(sailDeparturePrices(e, p.copyWith(autoSell: false), later), isEmpty);
  });

  for (final hasQuote in [false, true]) {
    testWidgets('departure screen uses observed prices, known=$hasQuote', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final e = makeEngine();
      // Rumors cannot be bought before the start of a season. Buy at day
      // zero and open the departure planning screen two game days later.
      final departureNow = hasQuote ? now + 2 * kSailMsPerGameDay : now;
      if (hasQuote) {
        expect(e.buyRumor(dest, now).ok, isTrue);
      }
      expect(e.buy('lisbon', 'sugar', 2, departureNow).ok, isTrue);
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => departureNow,
        initial: e.state,
        autoTick: false,
      );
      addTearDown(c.dispose);
      c.planTo(dest);
      await t.pumpWidget(MaterialApp(home: Scaffold(body: SailVoyagePanel(c: c))));

      Future<void> tap(String key) async {
        final f = find.byKey(ValueKey(key));
        if (f.evaluate().isEmpty) {
          await t.scrollUntilVisible(f, 110, scrollable: find.byType(Scrollable).last);
        }
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('sail-cargo-sugar-pp');
      await tap('sail-estimate-open');
      expect(find.textContaining('출발할 때 내는 돈 0두캇'), findsOneWidget);
      expect(find.textContaining('첫 출항 지원 3회 남음'), findsOneWidget);
      expect(find.byKey(const ValueKey('sail-departure-costs')), findsOneWidget);
      expect(find.byKey(const ValueKey('sail-estimate-quote-sugar')), findsOneWidget);
      expect(find.byKey(const ValueKey('sail-ledger-net')), findsNothing);
      if (hasQuote) {
        expect(find.textContaining('구매한 소문 · 2일 전'), findsOneWidget);
        await tap('sail-quiz-skip');
        expect(find.byKey(const ValueKey('sail-ledger-net')), findsOneWidget);
      } else {
        expect(find.textContaining('시세 미확인'), findsOneWidget);
        expect(find.byKey(const ValueKey('sail-quiz-0')), findsNothing);
      }
      expect(c.engine.activeVoyages, isEmpty);
      expect(t.takeException(), isNull);
    });
  }
}
