// 2차 핵심 기능 단위 테스트:
// 수요·공급 곡선 모델 · 지역 분쟁(시드 결정론) · 기업 결정 · 브랜드 이미지 효과
// · 호롱의 구슬 전문가(회계사·항해 전문가) · 블록깨기 공용 아이템 · 어댑터 · 분쟁 켠 밸런스.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_adapters.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_core.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_corp.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_curve.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ItemsClosingSeason extends SailLocalItems {
  _ItemsClosingSeason({required super.prefs, required this.onConsume});

  final void Function() onConsume;

  @override
  Future<bool> consume(SailItemKind item, {required String reason}) async {
    final used = await super.consume(item, reason: reason);
    if (used) onConsume();
    return used;
  }
}

const int t0 = 1767225600000;
int at(double day) => t0 + (day * kSailMsPerGameDay).round();

SailEngine eng({int seed = 42, bool conflicts = true, int brand = kSailBrandStart}) {
  final e = SailEngine(SailEngine.newState(
      seed: seed, nowMs: t0, conflicts: conflicts, brand: brand, unlockedLevel: 4));
  e.state.posts = {for (final p in kSailPorts) p.id};
  return e;
}

SailEngine clone(SailEngine e) =>
    SailEngine(SailState.fromJson(jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>));

/// 독립 계산: 분쟁 배율.
double refConflict(SailConflict c, String port, String good) {
  const ess = {'sugar', 'tea', 'wool', 'timber'};
  const lux = {'silk', 'porcelain', 'ginseng', 'clove'};
  if (port == c.portId) return ess.contains(good) ? 1.45 : (lux.contains(good) ? 0.85 : 1.0);
  final near = <String>{
    for (final r in kSailRoutes)
      if (r.a == c.portId) r.b else if (r.b == c.portId) r.a,
  };
  return ess.contains(good) && near.contains(port) ? 1.15 : 1.0;
}

void main() {
  group('지역 분쟁 일정(시드 결정론)', () {
    test('같은 시드·시즌이면 같은 일정, 시즌마다 4번·겹치지 않고·시즌 안·첫 분쟁은 리스본이 아니에요', () {
      for (var seed = 1; seed <= 300; seed++) {
        final a = sailConflictsForSeason(seed, 1);
        final b = sailConflictsForSeason(seed, 1);
        expect(a.length, 4);
        for (var i = 0; i < 4; i++) {
          expect(a[i].portId, b[i].portId);
          expect(a[i].startDay, b[i].startDay);
          expect(a[i].endDay - a[i].startDay, inInclusiveRange(28, 47));
          expect(a[i].startDay, greaterThanOrEqualTo(i * 252.0));
          expect(a[i].endDay, lessThan((i + 1) * 252.0));
          if (i > 0) expect(a[i].startDay, greaterThan(a[i - 1].endDay));
        }
        expect(a.first.portId, isNot('lisbon'));
        expect(a.last.endDay, lessThan(kSailSeasonRealMs / kSailMsPerGameDay));
      }
      // 시드가 다르면 일정도 달라요(전부 같을 수는 없어요).
      final ports = {for (var s = 1; s <= 50; s++) sailConflictsForSeason(s, 1).first.portId};
      expect(ports.length, greaterThan(3));
      final s2 = sailConflictsForSeason(7, 2);
      expect(s2.first.id, 's2-c0');
    });

    test('분쟁 이벤트가 꺼져 있으면 시세·위험이 1차와 똑같아요', () {
      final off = eng(conflicts: false);
      final c = sailConflictsForSeason(42, 1).first;
      final now = at(c.startDay + 1);
      expect(off.activeConflict(now), isNull);
      expect(off.pendingConflict(now), isNull);
      for (final p in kSailPorts) {
        for (final g in kSailGoods) {
          expect(off.quote(p.id, g.id, now).buy, sailBuyUnit(42, p.id, g.id, off.dayAt(now), 0));
        }
      }
    });

    test('분쟁 중 시세: 분쟁 항구 필수품 ×1.45 · 사치품 ×0.85, 이웃 항구 필수품 ×1.15 (독립 계산과 같아요)', () {
      for (final seed in [42, 7, 1234, 99]) {
        final e = eng(seed: seed);
        for (final c in sailConflictsForSeason(seed, 1)) {
          final day = c.startDay + 2.5;
          final now = at(day);
          expect(e.activeConflict(now)?.id, c.id);
          for (final p in kSailPorts) {
            for (final g in kSailGoods) {
              final raw = sailPriceParts(seed, p.id, g.id, day, 0).total;
              // Patch 4A: 정부 사건 가격 배율도 함께 곱해요.
              final gov = sailGovernmentEventAt(seed, 1, day);
              final want = math.max(
                  1,
                  (raw *
                          refConflict(c, p.id, g.id) *
                          (gov?.priceFactor(p.id, g.id) ?? 1.0))
                      .round());
              expect(e.quote(p.id, g.id, now).buy, want, reason: '$seed ${c.id} ${p.id} ${g.id}');
            }
          }
          // 분쟁 끝나면 원래대로
          final after = at(c.endDay + 0.1);
          expect(e.activeConflict(after), isNull);
        }
      }
    });

    test('분쟁 인근 항로는 습격 위험 +15%p, 중립·우회를 고르면 위험 대신 시간 +25%', () {
      final e = eng();
      final off = eng(conflicts: false);
      final c = sailConflictsForSeason(42, 1).first;
      final now = at(c.startDay + 1);
      final from = c.nearPorts.first;
      final ship = e.state.ships.first;
      ship.portId = from;
      off.state.ships.first.portId = from;
      const crew = SailCrew(sailors: 6);
      final a = e.routeOptions(from, c.portId, crew, ship.id, now);
      final b = off.routeOptions(from, c.portId, crew, ship.id, now);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].raidChance, closeTo(math.min(0.95, b[i].raidChance + 0.15), 1e-9));
        expect(a[i].baseDays, b[i].baseDays);
        expect(a[i].conflictNote, contains('습격'));
      }
      e.decideConflict(SailConflictChoice.neutral, now);
      final n = e.routeOptions(from, c.portId, crew, ship.id, now);
      for (var i = 0; i < n.length; i++) {
        expect(n[i].raidChance, closeTo(b[i].raidChance, 1e-9));
        expect(n[i].baseDays, closeTo(math.max(0.5, b[i].baseDays * 1.25), 1e-9));
        expect(n[i].detour, isTrue);
      }
    });

    test('동기화하면 분쟁 시작이 사건으로 드러나고 결정 전에는 대기 중이에요', () {
      final e = eng();
      final c = sailConflictsForSeason(42, 1).first;
      final r = e.sync(at(c.startDay + 0.2));
      expect(r.conflictsStarted.map((x) => x.id), [c.id]);
      expect(e.state.feed.last.text, contains('지역 분쟁'));
      expect(e.pendingConflict(at(c.startDay + 0.3))?.id, c.id);
      final r2 = e.sync(at(c.startDay + 0.4));
      expect(r2.conflictsStarted, isEmpty);
    });
  });

  group('기업 의사결정 · 브랜드 이미지', () {
    test('인도적 지원: 지원금 지출 · 브랜드 +25 · 분쟁 항구 신뢰도 +8 / 금화가 모자라면 못 해요', () {
      final c = sailConflictsForSeason(42, 1).first;
      final now = at(c.startDay + 1);
      final poor = eng();
      poor.state.gold = 100;
      expect(poor.decideConflict(SailConflictChoice.aid, now).ok, isFalse);
      expect(poor.pendingConflict(now), isNotNull);

      final e = eng();
      final g0 = e.state.gold, t0 = e.trustOf(c.portId);
      final r = e.decideConflict(SailConflictChoice.aid, now);
      expect(r.ok, isTrue);
      expect(e.state.gold, g0 - kSailAidCost);
      expect(e.state.brand, 75);
      expect(e.trustOf(c.portId), math.min(100, t0 + kSailAidTrust));
      expect(e.pendingConflict(now), isNull);
      expect(e.decideConflict(SailConflictChoice.profiteer, now).ok, isFalse, reason: '한 분쟁에 한 번만');
    });

    test('전쟁 특수 고가 판매: 납품 수익 · 브랜드 -30 · 이웃 항구 신뢰도 하락, 중립: 아무것도 안 바뀌어요', () {
      final c = sailConflictsForSeason(42, 1).first;
      final now = at(c.startDay + 1);
      final e = eng();
      final before = {for (final p in c.nearPorts) p: e.trustOf(p)};
      final g0 = e.state.gold;
      e.decideConflict(SailConflictChoice.profiteer, now);
      expect(e.state.gold, g0 + kSailProfiteerGain);
      expect(e.state.brand, 20);
      for (final p in c.nearPorts) {
        expect(e.trustOf(p), math.max(0, before[p]! + kSailProfiteerTrust));
      }
      final n = eng();
      final snap = jsonEncode(n.state.trust);
      n.decideConflict(SailConflictChoice.neutral, now);
      expect(n.state.brand, 50);
      expect(n.state.gold, kSailStartGold);
      expect(jsonEncode(n.state.trust), snap);
    });

    test('브랜드 등급 경계와 효과', () {
      expect(sailBrandGrade(0).label, '불매 위기');
      expect(sailBrandGrade(19).label, '불매 위기');
      expect(sailBrandGrade(20).label, '평판 주의');
      expect(sailBrandGrade(39).label, '평판 주의');
      expect(sailBrandGrade(40).label, '보통');
      expect(sailBrandGrade(69).premiumBonus, 0);
      expect(sailBrandGrade(70).label, '믿음직한 상단');
      expect(sailBrandGrade(85).label, '존경받는 상단');
      expect(sailBrandGrade(100).taxMul, 0.7);
      for (var b = 0; b <= 100; b++) {
        final g = sailBrandGrade(b);
        if (b >= 40 && b < 70) {
          expect([g.premiumBonus, g.haggleBonus, g.taxMul, g.saleMul], [0, 0, 1.0, 1.0]);
        }
      }
      // 거래 혜택: 파는 값 배율(사는 값은 그대로)
      for (final brand in [5, 25, 50, 75, 95]) {
        final e = eng(conflicts: false, brand: brand);
        final mul = sailBrandGrade(brand).saleMul;
        for (final g in kSailGoods) {
          final q = e.quote('lisbon', g.id, t0);
          final total = sailPriceParts(42, 'lisbon', g.id, 0, 0).total;
          expect(q.buy, math.max(1, total.round()));
          expect(q.sell, math.max(1, (total * 0.9 * mul).round()), reason: '$brand ${g.id}');
        }
      }
    });

    test('브랜드가 높으면 프리미엄 판매율↑, 낮으면↓ (시장가 이하는 그대로)', () {
      for (final brand in [10, 30, 50, 75, 90]) {
        final e = eng(conflicts: false, brand: brand);
        e.buy('lisbon', 'pepper', 20, t0);
        final g = sailBrandGrade(brand);
        for (final tier in SailPriceTier.values) {
          for (final d in SailDiffStrategy.values) {
            final pv = e.previewSale('lisbon', 'pepper', 20, tier, d, t0);
            final base = eng(conflicts: false)..buy('lisbon', 'pepper', 20, t0);
            final ref = base.previewSale('lisbon', 'pepper', 20, tier, d, t0);
            if (!tier.isPremium) {
              expect(pv.rate, 1.0);
            } else {
              expect(pv.parts.brandBonus, g.premiumBonus);
              expect(pv.rate, closeTo((ref.parts.base + ref.parts.diffBonus + g.premiumBonus - ref.parts.heatPenalty).clamp(0.0, 1.0), 1e-9));
            }
          }
        }
      }
    });

    test('브랜드 입항세: 예상 정산서와 실제 정산이 같은 배율(출발 때 고정)을 써요', () {
      final e = eng(conflicts: false, brand: 90);
      final plan = SailPlan(origin: 'lisbon', dest: 'london', routeId: 'lis-lon-safe', shipId: 's1', cargo: const {}, crew: const SailCrew(sailors: 6));
      final est = e.estimate(plan, t0);
      final base = eng(conflicts: false).estimate(plan, t0);
      expect(est.ledger.costOf('tax'), (base.ledger.costOf('tax') * 0.7).round());
      final r = e.launch(plan, t0);
      expect(r.ok, isTrue);
      e.state.brand = 10; // 출발 뒤 브랜드가 바뀌어도 이번 항해는 출발 때 배율
      e.sync(r.voyage!.arriveMs + 1);
      expect(r.voyage!.settlement!.ledger.costOf('tax'), est.ledger.costOf('tax'));
    });

    test('흥정: 브랜드 보정 + 행운의 나침반 +20%p', () {
      final mid = eng(conflicts: false);
      final hi = eng(conflicts: false, brand: 90);
      final lo = eng(conflicts: false, brand: 5);
      for (final tier in const [5, 10, 15]) {
        final m = mid.haggleChance('lisbon', tier);
        expect(hi.haggleChance('lisbon', tier), closeTo((m + 0.08).clamp(0.03, 0.95), 1e-9));
        expect(lo.haggleChance('lisbon', tier), closeTo((m - 0.08).clamp(0.03, 0.95), 1e-9));
        expect(mid.haggleChance('lisbon', tier, bonus: kSailCompassBonus), closeTo((m + 0.2).clamp(0.03, 0.95), 1e-9));
      }
      // 나침반을 쓰면 실제 성공 횟수도 늘어요.
      var plain = 0, lucky = 0;
      for (var s = 1; s <= 400; s++) {
        final a = eng(seed: s, conflicts: false);
        final b = eng(seed: s, conflicts: false);
        if (a.haggle('lisbon', 10, t0).status == SailHaggleStatus.success) plain++;
        if (b.haggle('lisbon', 10, t0, bonus: kSailCompassBonus).status == SailHaggleStatus.success) lucky++;
      }
      expect(lucky, greaterThan(plain + 40));
    });

    test('저장(JSON) 왕복: 분쟁 켬·브랜드·결정·전문가·항해 아이템이 그대로예요, 예전 저장본은 분쟁을 켜요', () {
      final c = sailConflictsForSeason(42, 1).first;
      final e = eng();
      e.decideConflict(SailConflictChoice.aid, at(c.startDay + 1));
      e.hireAdvisor(SailAdvisor.navigator, at(c.startDay + 1));
      e.buy('lisbon', 'timber', 10, at(c.startDay + 1));
      final plan = SailPlan(
          origin: 'lisbon', dest: 'london', routeId: 'lis-lon-safe', shipId: 's1',
          cargo: const {'timber': 10}, crew: const SailCrew(sailors: 6), items: const {SailItemKind.shield, SailItemKind.tailwind});
      expect(e.launch(plan, at(c.startDay + 1)).ok, isTrue);
      final j = jsonEncode(e.state.toJson());
      final back = SailState.fromJson(jsonDecode(j) as Map<String, dynamic>);
      expect(jsonEncode(back.toJson()), j);
      expect(back.conflictsOn, isTrue);
      expect(back.brand, 75);
      expect(back.conflictChoices[c.id], SailConflictChoice.aid);
      expect(back.advisorUntil.keys, ['navigator']);
      expect(back.voyages.last.items, [SailItemKind.shield, SailItemKind.tailwind]);
      final old = e.state.toJson()..remove('cf')..remove('br');
      final legacy = SailState.fromJson(jsonDecode(jsonEncode(old)) as Map<String, dynamic>);
      expect(legacy.conflictsOn, isTrue);
      expect(legacy.brand, 50);
    });

    test('다음 시즌에도 분쟁 설정·브랜드 이미지가 이어져요', () {
      final e = eng(brand: 80);
      e.startNextSeason(t0 + kSailSeasonRealMs + 5);
      expect(e.state.seasonNo, 2);
      expect(e.state.conflictsOn, isTrue);
      expect(e.state.brand, 80);
      expect(e.seasonConflicts.first.id, 's2-c0');
    });
  });

  group('수요·공급 곡선', () {
    test('옮긴 뒤 균형가격 = 기준가 × 모든 배율(=지금 시세), 방향이 맞아요(무작위 500번)', () {
      final rnd = math.Random(7);
      for (var i = 0; i < 500; i++) {
        final p0 = 10 + rnd.nextDouble() * 150;
        final f = <SailCurveFactor>[
          for (var k = 0; k < rnd.nextInt(4); k++)
            SailCurveFactor(
              source: 'x$k',
              side: rnd.nextBool() ? SailCurveSide.demand : SailCurveSide.supply,
              mul: 0.7 + rnd.nextDouble() * 0.8,
              text: '',
            ),
        ];
        final m = SailCurveModel(p0: p0, factors: f, goodName: 'g');
        final total = f.fold(1.0, (a, x) => a * x.mul);
        expect(m.p1, closeTo(p0 * total, 1e-6));
        // 곡선 위의 점인지
        expect(m.demandAt(m.q1), closeTo(m.p1, 1e-6));
        expect(m.supplyAt(m.q1), closeTo(m.p1, 1e-6));
        expect(m.demandAt(SailCurveModel.q0, shifted: false), closeTo(p0, 1e-9));
        expect(m.supplyAt(SailCurveModel.q0, shifted: false), closeTo(p0, 1e-9));
        if (m.demandMoved) expect(m.shiftD > 0, m.demandMul > 1);
        if (m.supplyMoved) expect(m.shiftS < 0, m.supplyMul > 1, reason: '공급이 줄면(값↑) 왼쪽');
      }
    });

    test('엔진 시세로 만든 곡선: 분쟁 항구 필수품은 공급 곡선이 왼쪽, 설명 1~2줄과 균형가격 = 사는 값', () {
      final c = sailConflictsForSeason(42, 1).first;
      final e = eng();
      final now = at(c.startDay + 1);
      final day = e.dayAt(now);
      for (final g in kSailGoods) {
        final q = e.quote(c.portId, g.id, now);
        final m = sailCurveFor(
          goodId: g.id,
          goodName: g.name,
          portName: sailPort(c.portId).name,
          role: q.role,
          season: e.seasonAt(now),
          parts: q.parts!,
          pressure: 0,
          news: e.newsAt(now),
          conflict: c,
          conflictPortName: sailPort(c.portId).name,
        );
        expect(m.p1, closeTo(q.parts!.total, 1e-6));
        expect((m.p1).round(), q.buy);
        expect(m.explain.length, inInclusiveRange(1, 2));
        final war = m.factors.where((f) => f.source == '분쟁').toList();
        if (kSailEssentials.contains(g.id)) {
          expect(war.single.side, SailCurveSide.supply);
          expect(war.single.right, isFalse);
          expect(war.single.text, contains('왼쪽'));
        } else if (kSailLuxuries.contains(g.id)) {
          expect(war.single.side, SailCurveSide.demand);
          expect(war.single.right, isFalse);
        } else {
          expect(war, isEmpty);
        }
        expect(day, greaterThan(0));
      }
    });

    test('계절: 특산 항구는 공급 곡선, 수요 항구는 수요 곡선이 움직여요 · 아무 일 없으면 기본 균형 설명', () {
      for (final season in SailSeason.values) {
        for (final p in kSailPorts) {
          for (final g in kSailGoods) {
            final role = p.roleOf(g.id);
            final s = sailSeasonFactor(g.id, season, role);
            final parts = SailPriceParts(raw: sailRawPrice(p.id, g.id), season: s, news: 1, pressure: 1);
            final m = sailCurveFor(
                goodId: g.id, goodName: g.name, portName: p.name, role: role, season: season, parts: parts, pressure: 0);
            if ((s - 1).abs() < 0.004) {
              expect(m.factors, isEmpty);
              expect(m.explain.single, contains('기본 균형가격'));
            } else {
              expect(m.factors.single.side, role == SailGoodRole.producer ? SailCurveSide.supply : SailCurveSide.demand);
              expect(m.explain.first, contains(s > 1 ? '올랐어요' : '내렸어요'));
            }
          }
        }
      }
    });
  });

  group('블록깨기 공용 아이템 · 전문가', () {
    test('순풍 부스트: 기본 소요 ×0.75 · 항해 보호막: 폭풍·해적 피해가 절반 가까이 줄어요(같은 항해 비교)', () {
      var lostPlain = 0, lostShield = 0, events = 0;
      for (var s = 1; s <= 120; s++) {
        final e = eng(seed: s, conflicts: false);
        e.state.gold = 50000;
        e.buy('lisbon', 'wool', 40, t0);
        final plan = SailPlan(
            origin: 'lisbon', dest: 'alexandria', routeId: 'lis-alx', shipId: 's1',
            cargo: const {'wool': 40}, crew: const SailCrew(sailors: 6));
        final a = clone(e), b = clone(e), w = clone(e);
        final va = a.launch(plan, t0).voyage!;
        final vb = b.launch(plan.copyWith(items: {SailItemKind.shield}), t0).voyage!;
        final vw = w.launch(plan.copyWith(items: {SailItemKind.tailwind}), t0).voyage!;
        expect(vw.baseDays, closeTo(math.max(0.5, va.baseDays * 0.75), 1e-9));
        expect(vw.plannedDays, lessThanOrEqualTo(va.plannedDays));
        expect(vb.baseDays, va.baseDays);
        // Patch 4B: 조우는 자동전투로 해결한 뒤 손실을 비교해요.
        // 보호막은 폭풍 피해와 전투 패배 손실을 절반으로 줄여요.
        for (final e in [a, b]) {
          final v = e.activeVoyages.first;
          e.resolvePendingEncountersAuto(v.arriveMs);
          e.sync(v.arriveMs + 1);
        }
        int lost(SailVoyage v) => v.events.fold(0, (x, ev) => x + ev.lost.values.fold(0, (p, q) => p + q));
        lostPlain += lost(va);
        lostShield += lost(vb);
        if (lost(va) > 0) events++;
      }
      expect(events, greaterThan(0));
      expect(lostShield, lessThanOrEqualTo(lostPlain));
    });

    test('나침반은 항해 아이템으로 기록하지 않아요 · 아이템 메모가 정산 이유에 남아요', () {
      final e = eng(conflicts: false);
      final v = e
          .launch(
              SailPlan(
                  origin: 'lisbon', dest: 'london', routeId: 'lis-lon-safe', shipId: 's1',
                  cargo: const {}, crew: const SailCrew(sailors: 6), items: const {SailItemKind.compass, SailItemKind.tailwind}),
              t0)
          .voyage!;
      expect(v.items, [SailItemKind.tailwind]);
      expect(v.conflictNote, contains('순풍'));
    });

    test('전문가 고용: 게임 3일 동안 유효하고, 다시 고용하면 이어서 늘어요', () {
      final e = eng();
      expect(e.advisorActive(SailAdvisor.accountant, t0), isFalse);
      e.hireAdvisor(SailAdvisor.accountant, t0);
      expect(e.advisorActive(SailAdvisor.accountant, at(2.9)), isTrue);
      expect(e.advisorActive(SailAdvisor.accountant, at(3.01)), isFalse);
      expect(e.advisorActive(SailAdvisor.navigator, at(1)), isFalse);
      e.hireAdvisor(SailAdvisor.accountant, at(1));
      expect(e.advisorActive(SailAdvisor.accountant, at(5.9)), isTrue);
      expect(e.advisorRemainingMs(SailAdvisor.accountant, at(5)), (1 * kSailMsPerGameDay));
    });

    test('회계사 추천 = 판매가 4단계 × 차별화 4가지 전부 계산한 것 중 최대 순이익', () {
      for (var s = 1; s <= 40; s++) {
        final e = eng(seed: s, conflicts: s.isEven);
        final g = kSailGoods[s % kSailGoods.length].id;
        final now = at(s * 9.0);
        e.buy('lisbon', g, 12, now);
        final rec = e.recommendSale('lisbon', g, 12, now)!;
        var best = -1 << 30;
        for (final t in SailPriceTier.values) {
          for (final d in SailDiffStrategy.values) {
            final pv = e.previewSale('lisbon', g, 12, t, d, now);
            if (pv.ok) best = math.max(best, pv.netProfit);
          }
        }
        expect(rec.netProfit, best);
        // 추천대로 팔면 미리보기와 같은 결과
        final r = e.sellPriced('lisbon', g, 12, rec.tier, rec.diff, now);
        expect(r.sale.netProfit, rec.netProfit);
      }
    });

    test('항해 전문가: 목적지마다 가장 안전한 항로, 추천은 습격 손실을 뺀 순이익이 가장 큰 곳 · 분쟁 경고', () {
      final c = sailConflictsForSeason(42, 1).first;
      final e = eng();
      final now = at(c.startDay + 1);
      final from = c.nearPorts.first;
      e.state.ships.first.portId = from;
      e.state.gold = 20000;
      final g = kSailGoods.firstWhere((x) => e.quote(from, x.id, now).buy != null).id;
      e.buy(from, g, 20, now);
      final base = SailPlan(
          origin: from, dest: sailNeighbors(from).first, routeId: sailRoutesBetween(from, sailNeighbors(from).first).first.id,
          shipId: 's1', cargo: {g: 20}, crew: const SailCrew(sailors: 6, guards: 1));
      final adv = e.adviseVoyage(base, now);
      expect(adv.warnings.first, contains('분쟁'));
      expect(adv.options, isNotEmpty);
      for (final o in adv.options) {
        final all = e.routeOptions(from, o.dest, base.crew, 's1', now).where((x) => x.usable);
        final minRisk = all.map((x) => x.riskScore).reduce(math.min);
        expect(o.option.riskScore, closeTo(minRisk, 1e-12));
      }
      final known = adv.options.where((o) => o.riskAdjustedNet != null).toList();
      if (known.isNotEmpty) {
        final top = known.map((o) => o.riskAdjustedNet!).reduce(math.max);
        expect(adv.best!.riskAdjustedNet, top);
      }
    });
  });

  group('어댑터 · 컨트롤러', () {
    test('기본 지갑: 처음 10개, 모자라면 실패, 저장소에 남아요', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final w = SailLocalWallet(prefs: prefs);
      expect(await w.balance(), 10);
      expect(await w.spend(3, reason: 't'), isTrue);
      expect(await w.spend(8, reason: 't'), isFalse);
      expect(await w.balance(), 7);
      expect(await SailLocalWallet(prefs: prefs).balance(), 7);
      expect(prefs.getKeys().every((k) => k.startsWith('social_sim_sail_v1:')), isTrue);
      final items = SailLocalItems(prefs: prefs);
      expect(await items.count(SailItemKind.shield), 2);
      expect(await items.consume(SailItemKind.shield, reason: 't'), isTrue);
      expect(await items.consume(SailItemKind.shield, reason: 't'), isTrue);
      expect(await items.consume(SailItemKind.shield, reason: 't'), isFalse);
      expect(await SailLocalItems(prefs: prefs).count(SailItemKind.shield), 0);
      expect(await SailLocalItems(prefs: prefs).count(SailItemKind.compass), 2);
    });

    test('컨트롤러: 구슬로 고용(모자라면 실패) · 아이템 출항은 계획이 맞을 때만 아이템을 써요 · 나침반 흥정', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final wallet = SailLocalWallet(starter: 4);
      final items = SailLocalItems(initial: {SailItemKind.shield: 1, SailItemKind.tailwind: 1, SailItemKind.compass: 1});
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => t0,
        initial: SailEngine.newState(seed: 42, nowMs: t0, unlockedLevel: 4),
        autoTick: false,
        wallet: wallet,
        items: items,
      );
      addTearDown(c.dispose);
      await c.refreshAssets();
      expect(c.orbs, 4);
      expect(await c.hireAdvisor(SailAdvisor.navigator), isNull);
      expect(c.orbs, 1);
      expect(c.engine.advisorActive(SailAdvisor.navigator, c.now()), isTrue);
      expect(await c.hireAdvisor(SailAdvisor.accountant), contains('모자라요'));
      expect(c.orbs, 1);

      // 잘못된 계획(선원 부족)은 아이템을 쓰지 않아요.
      final bad = SailPlan(
          origin: 'lisbon', dest: 'london', routeId: 'lis-lon-safe', shipId: 's1',
          cargo: const {}, crew: const SailCrew(sailors: 0), items: const {SailItemKind.shield});
      expect((await c.launchWithItems(bad)).ok, isFalse);
      expect(c.itemCounts[SailItemKind.shield], 1);
      final good = bad.copyWith(crew: const SailCrew(sailors: 6), items: {SailItemKind.shield, SailItemKind.tailwind});
      final r = await c.launchWithItems(good);
      expect(r.ok, isTrue);
      expect(r.voyage!.items, [SailItemKind.shield, SailItemKind.tailwind]);
      expect(c.itemCounts[SailItemKind.shield], 0);
      expect(c.itemCounts[SailItemKind.tailwind], 0);

      final h = await c.haggleWith(5, compass: true);
      expect(h.chance, closeTo(c.engine.haggleChance('lisbon', 5, bonus: kSailCompassBonus), 1e-9));
      expect(c.itemCounts[SailItemKind.compass], 0);
    });

    test('전문가 중복 고용에서 구슬은 첫 요청만 차감돼요', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final wallet = SailLocalWallet(starter: 10);
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => t0,
        autoTick: false,
        wallet: wallet,
      );
      addTearDown(c.dispose);
      final first = c.hireAdvisor(SailAdvisor.navigator);
      expect(await c.hireAdvisor(SailAdvisor.navigator), contains('처리 중'));
      expect(await first, isNull);
      expect(await c.hireAdvisor(SailAdvisor.navigator), contains('고용 중'));
      expect(await wallet.balance(), 7);
    });

    test('출항 재검증이 실패하면 이번에 꺼낸 아이템만 저장소에 복원해요', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var now = t0;
      final items = _ItemsClosingSeason(prefs: prefs, onConsume: () {
        now = t0 + const Duration(days: 7).inMilliseconds;
      });
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => now,
        autoTick: false,
        items: items,
      );
      addTearDown(c.dispose);
      final plan = SailPlan(
        origin: 'lisbon', dest: 'london', routeId: 'lis-lon-safe', shipId: 's1',
        cargo: const {}, crew: const SailCrew(sailors: 6),
        items: const {SailItemKind.shield, SailItemKind.tailwind},
      );
      final result = await c.launchWithItems(plan);
      expect(result.error, contains('시즌'));
      expect(c.state.voyages, isEmpty);
      final stored = SailLocalItems(prefs: prefs);
      expect(await stored.count(SailItemKind.shield), 2);
      expect(await stored.count(SailItemKind.tailwind), 2);
      expect(await stored.count(SailItemKind.compass), 2);
    });

    test('컨트롤러: 새 게임은 분쟁 켬, 분쟁이 시작되면 결정 팝업을 한 번 띄우고 결정하면 닫혀요', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var now = t0;
      // 실제 새 게임 진입점(컨트롤러)은 분쟁 설정을 켜요.
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => now,
        autoTick: false,
      );
      addTearDown(c.dispose);
      expect(c.state.conflictsOn, isTrue);
      final cf = sailConflictsForSeason(c.state.seed, 1).first;
      now = c.state.seasonStartMs + ((cf.startDay + 0.5) * kSailMsPerGameDay).round();
      c.tick();
      // 설정이 켜져도 Lv1에서는 분쟁이 잠겨 있어 팝업이 없어요.
      expect(c.engine.level, 1);
      expect(c.engine.pendingConflict(c.now()), isNull);
      expect(c.conflictPrompt, isNull);

      // 실제 분쟁이 개방된 Lv3 진도를 구성하고 팝업 동작을 검증해요.
      c.state.voyageProgress =
          c.state.voyageProgress.copyWith(unlockedLevel: 3);
      c.tick();
      expect(c.conflictPrompt?.id, cf.id);
      c.closeConflict();
      c.tick();
      expect(c.conflictPrompt, isNull, reason: '한 번만 자동으로 떠요');
      c.openConflict();
      expect(c.conflictPrompt?.id, cf.id);
      expect(c.decideConflict(SailConflictChoice.neutral).ok, isTrue);
      expect(c.conflictPrompt, isNull);
      expect(c.engine.pendingConflict(c.now()), isNull);
    });
  });

  test('밸런스(분쟁 켬): 결정 성향별 1주일 순이익 중앙값이 모두 흑자예요', () {
    final lines = <String>[];
    final meds = <int>[];
    for (final policy in SailConflictChoice.values) {
      final res = <int>[];
      for (var s = 1; s <= 6; s++) {
        res.add(_play(s * 97, const [7, 16, 20], policy));
      }
      res.sort();
      final med = res[res.length ~/ 2];
      lines.add('${policy.label}: 중앙값 ${sailFmt(med)} (범위 ${sailFmt(res.first)} ~ ${sailFmt(res.last)})');
      expect(med, greaterThan(0));
      meds.add(med);
    }
    // 어느 한 결정이 압도하지 않아요(가치 판단이 남도록 중앙값 차이 25% 이내).
    expect(meds.reduce(math.max) / meds.reduce(math.min), lessThan(1.25));
    // ignore: avoid_print
    print('BALANCE_CONFLICT(하루 3번)\n${lines.join('\n')}');
  });
}

const int _hour = 60 * 60 * 1000;

int _play(int seed, List<int> hours, SailConflictChoice policy) {
  final e = SailEngine(
      SailEngine.newState(seed: seed, nowMs: t0, conflicts: true, unlockedLevel: 4));
  for (var d = 0; d < 7; d++) {
    for (final h in hours) {
      final now = t0 + d * 24 * _hour + h * _hour;
      e.sync(now);
      e.resolvePendingEncountersAuto(now);
      if (e.state.ended) break;
      if (e.pendingConflict(now) != null) {
        final ok = e.decideConflict(policy, now).ok;
        if (!ok) e.decideConflict(SailConflictChoice.neutral, now);
      }
      _bot(e, now);
    }
  }
  e.sync(t0 + kSailSeasonRealMs + 1);
  return e.report().profit;
}

void _bot(SailEngine e, int now) {
  if (e.state.debt > 0 && e.state.gold > e.state.debt + 2000) e.repay(now);
  if (e.state.gold < 400 && e.activeVoyages.isEmpty) e.borrow(now);
  for (final ship in [...e.state.ships.where((s) => s.portId != null)]) {
    final from = ship.portId!;
    final st = sailShipType(ship.typeId);
    for (final g in kSailGoods) {
      final q = e.state.lot(from, g.id).qty;
      if (q > 0) e.sell(from, g.id, q, now);
    }
    SailPlan? best;
    var bestScore = -1e9;
    for (final dest in sailNeighbors(from)) {
      for (final r in sailRoutesBetween(from, dest)) {
        if (r.kind != SailRouteKind.sea) continue;
        final crew = SailCrew(sailors: st.minCrew, guards: math.min(2, st.maxGuards), navigators: 1);
        final empty = SailPlan(origin: from, dest: dest, routeId: r.id, shipId: ship.id, cargo: const {}, crew: crew);
        final trip = e.estimate(empty, now);
        final days = math.max(1, trip.plannedDays);
        for (final g in kSailGoods) {
          final qb = e.quote(from, g.id, now).buy;
          if (qb == null) continue;
          final qs = e.quote(dest, g.id, now).sell ?? (sailRawPrice(dest, g.id) * 0.9).round();
          final qty = math.min(st.capacity, (e.state.gold - trip.prepaid - 100) ~/ math.max(1, (qb * 1.25).round()));
          if (qty <= 0) continue;
          final cost = e.previewTrade(from, g.id, qty, true, now).discounted;
          final score = ((qs * qty * 0.8).round() - cost - trip.ledger.totalCost) / days;
          if (score > bestScore) {
            bestScore = score;
            best = SailPlan(origin: from, dest: dest, routeId: r.id, shipId: ship.id, cargo: {g.id: qty}, crew: crew);
          }
        }
      }
    }
    if (best == null || bestScore <= 5) continue;
    for (final c in best.cargo.entries) {
      if (!e.buy(from, c.key, c.value, now).ok) return;
    }
    e.launch(best, now);
  }
}
