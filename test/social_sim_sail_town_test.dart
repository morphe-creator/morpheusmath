import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_core.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_curve.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_town.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_lodging.dart';

void main() {
  test(
    'new news affects only its port and good and shifts the matching curve',
    () {
      const cases = {
        SailNewsType.drought: (SailCurveSide.supply, 1.30),
        SailNewsType.shipmentLoss: (SailCurveSide.supply, 1.20),
        SailNewsType.festival: (SailCurveSide.demand, 1.25),
      };
      const seed = 20261203;
      final found = <SailNewsType>{};
      for (var epoch = 1; epoch <= 180; epoch++) {
        final n = sailNewsForEpoch(seed, epoch)!;
        final expected = cases[n.type];
        if (expected == null) continue;
        found.add(n.type);
        final port = sailPort(n.portId!);
        final good = sailGood(n.goodId!);
        expect(n.priceFactor(port.id, good.id), expected.$2);
        expect(
          n.priceFactor(
            kSailPorts.firstWhere((p) => p.id != port.id).id,
            good.id,
          ),
          1,
        );
        expect(
          n.priceFactor(
            port.id,
            kSailGoods.firstWhere((g) => g.id != good.id).id,
          ),
          1,
        );
        final price = sailPriceParts(seed, port.id, good.id, n.startDay, 0);
        final model = sailCurveFor(
          goodId: good.id,
          goodName: good.name,
          portName: port.name,
          role: port.roleOf(good.id),
          season: SailClock.seasonOf(n.startDay),
          parts: price,
          pressure: 0,
          news: n,
        );
        final newsFactor = model.factors.singleWhere((f) => f.source == '뉴스');
        expect(newsFactor.side, expected.$1);
        expect(newsFactor.right, expected.$1 == SailCurveSide.demand);
        expect(model.p1, closeTo(price.total, 0.001));
      }
      expect(found, cases.keys.toSet());
    },
  );
  const now = 1798761600000;
  SailEngine make() =>
      SailEngine(SailEngine.newState(seed: 20261203, nowMs: now));

  test('lodging saves two talks per companion per day without farming affinity', () {
    final e = make();
    final secretary = sailCompanions.first;
    expect(e.lodgingAffinity(secretary), 0);
    expect(e.lodgingHelpActive(now), isFalse);
    expect(e.readLodgingStory('london', 'secretary', 0, now), isNull);
    expect(e.readLodgingStory('lisbon', 'unregistered', 0, now), isNull);
    expect(e.readLodgingStory('lisbon', 'secretary', 9, now), isNull);
    expect(e.readLodgingStory('lisbon', 'secretary', 0, now), isTrue);
    expect(e.readLodgingStory('lisbon', 'secretary', 0, now), isFalse);
    expect(e.readLodgingStory('lisbon', 'secretary', 1, now), isNull);
    expect(e.readLodgingStory('lisbon', 'navigator', 0, now), isTrue);
    expect(e.lodgingAffinity(secretary), 1);
    expect(e.lodgingHelpActive(now), isTrue);

    final saved = jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>;
    e.state = SailState.fromJson(saved);
    expect(e.lodgingConversations('secretary', now), 2);
    expect(e.lodgingConversations('navigator', now), 1);
    expect(e.readLodgingStory('lisbon', 'secretary', 1, now), isNull);
    final tomorrow = now + kSailMsPerGameDay;
    expect(e.lodgingHelpActive(tomorrow), isFalse);
    expect(e.readLodgingStory('lisbon', 'secretary', 0, tomorrow), isFalse);
    expect(e.readLodgingStory('lisbon', 'secretary', 1, tomorrow), isTrue);
    expect(e.lodgingAffinity(secretary), 2);

    e.startNextSeason(tomorrow + 1);
    expect(e.lodgingAffinity(secretary), 2);
    expect(e.lodgingHelpActive(tomorrow + 1), isFalse);
    expect(e.lodgingConversations('secretary', tomorrow + 1), 0);
  });

  test('first checkout answer survives a reload and cannot be retried', () {
    final e = make();
    const shop = 'lisbon_grocery';
    const items = {'sugar': 1};
    final q = sailTownQuestion(sailLisbonShops.first, 0, e.state.seed)!;
    final wrong = (q.correct + 1) % q.options.length;
    expect(e.lockTownAnswer('lisbon', shop, 0, wrong), isTrue);
    final saved = jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>;
    e.state = SailState.fromJson(saved);
    expect(e.lockTownAnswer('lisbon', shop, 0, q.correct), isFalse);
    expect(e.state.merchantAnswers[shop], wrong);
    final price = e.previewTownCart('lisbon', shop, items, now);
    final result = e.checkoutTownCart('lisbon', shop, items, now,
        expectedOrder: 0, expectedPaid: price.paid, answer: q.correct);
    expect(result.ok, isTrue);
    expect(result.discountPct, 0);
    expect(e.state.merchantAnswers[shop], isNull);
    expect(e.lockTownAnswer('lisbon', shop, 0, q.correct), isFalse);
  });

  test(
    'retains original saves, books round-trip and survive a season change',
    () {
      final e = make();
      final before = e.state.gold;
      expect(e.state.townBooks, isEmpty);
      expect(e.buyTownBook('london', 'madeira_sugar', now).ok, isFalse);
      expect(e.buyTownBook('lisbon', 'madeira_sugar', now).ok, isTrue);
      expect(e.state.gold, before);
      expect(e.buyTownBook('lisbon', 'pacheco_routes', now).ok, isTrue);
      expect(e.buyTownBook('lisbon', 'pacheco_routes', now).ok, isFalse);
      expect(e.state.gold, before - 20);
      final save =
          jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>;
      e.state = SailState.fromJson(save);
      expect(e.state.townBooks, {'madeira_sugar', 'pacheco_routes'});
      e.startNextSeason(now + 1);
      expect(e.state.townBooks, {'madeira_sugar', 'pacheco_routes'});
    },
  );

  test(
    'cart commits same displayed total, earned discount, and merchant-only trust once',
    () {
      final e = make();
      const shop = 'lisbon_grocery';
      const items = {'sugar': 2, 'pepper': 1};
      final q = sailTownQuestion(sailLisbonShops.first, 0, e.state.seed)!;
      final standard = e.previewTownCart('lisbon', shop, items, now);
      final discount = e.previewTownCart(
        'lisbon',
        shop,
        items,
        now,
        earnedDiscount: true,
      );
      expect(discount.paid, lessThan(standard.paid));
      final before = e.state.gold;
      final stale = e.checkoutTownCart(
        'lisbon',
        shop,
        items,
        now,
        expectedOrder: 0,
        expectedPaid: discount.paid + 1,
        answer: q.correct,
      );
      expect(stale.ok, isFalse);
      expect(e.state.gold, before);
      expect(e.state.merchantTrust, isEmpty);
      final r = e.checkoutTownCart(
        'lisbon',
        shop,
        items,
        now,
        expectedOrder: 0,
        expectedPaid: discount.paid,
        answer: q.correct,
      );
      expect(r.ok, isTrue);
      expect(e.state.gold, before - discount.paid);
      expect(e.state.lot('lisbon', 'sugar').qty, 2);
      expect(e.state.lot('lisbon', 'pepper').qty, 1);
      expect(e.state.merchantTrust, {shop: 2.3});
      expect(r.trustGain, 2.3);
      expect(
        e
            .checkoutTownCart(
              'lisbon',
              shop,
              items,
              now,
              expectedOrder: 0,
              expectedPaid: discount.paid,
              answer: q.correct,
            )
            .ok,
        isFalse,
      );
      expect(e.state.gold, before - discount.paid);
    },
  );

  test(
    'insufficient money and goods outside a shop cause no partial checkout',
    () {
      final e = make();
      e.state.gold = 0;
      final r = e.checkoutTownCart(
        'lisbon',
        'lisbon_grocery',
        {'sugar': 2},
        now,
        expectedOrder: 0,
        expectedPaid: 0,
      );
      expect(r.ok, isFalse);
      expect(e.state.merchantOrders, isEmpty);
      expect(e.state.lot('lisbon', 'sugar').qty, 0);
      expect(
        e.previewTownCart('lisbon', 'lisbon_merchant', {'sugar': 1}, now).error,
        isNotNull,
      );
    },
  );

  test(
    'voyage price comparison uses a known quote and leaves warehouse untouched',
    () {
      final e = make();
      expect(e.compareTownPrice('lisbon', 'london', 'sugar', now), isNull);
      expect(e.buyRumor('london', now).ok, isTrue);
      final before = e.state.gold;
      final quote = e.compareTownPrice('lisbon', 'london', 'sugar', now);
      expect(quote!.revenueKnown, isTrue);
      expect(quote.ledger.costOf('cargo'), e.quote('lisbon', 'sugar', now).buy);
      expect(quote.ledger.totalCost, greaterThan(quote.ledger.costOf('cargo')));
      expect(e.state.gold, before);
      expect(e.state.lot('lisbon', 'sugar').qty, 0);
    },
  );
}
