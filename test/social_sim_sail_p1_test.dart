// P1 개선 검증: 첫 항해 안내(온보딩) · ⓘ 정보 팝업 · 7일 시즌 밸런스(푹 쉰 선원 보너스·등급 컷) · 동료 C등급 고용 + 학습 S 보너스.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_adapters.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_companion_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_companion_stats.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_game_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_town_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kT0 = 1798761600000;
const int kHour = 60 * 60 * 1000;

SailEngine _engine() => SailEngine(SailEngine.newState(seed: 4242, nowMs: kT0));

SailEngine _roundTrip(SailEngine e) =>
    SailEngine(SailState.fromJson(jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>));

/// 리스본에서 이웃 항구로 가는 바닷길 계획(배 s1).
SailPlan _plan(SailEngine e, Map<String, int> cargo) {
  final dest = sailNeighbors('lisbon').firstWhere(
      (d) => sailRoutesBetween('lisbon', d).any((r) => r.kind == SailRouteKind.sea));
  final route = sailRoutesBetween('lisbon', dest).firstWhere((r) => r.kind == SailRouteKind.sea);
  return SailPlan(
    origin: 'lisbon',
    dest: dest,
    routeId: route.id,
    shipId: 's1',
    cargo: cargo,
    crew: SailCrew(sailors: sailShipType('sloop').minCrew),
  );
}

String _lisbonGood() => kSailGoods.firstWhere((g) => sailPort('lisbon').roleOf(g.id) == SailGoodRole.producer).id;

Future<void> _pumps(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('① 첫 항해 안내', () {
    test('새 게임만 켜고 ① 매입 → ② 소문 → ③ 출항 → ④ 도착 정산 순서로 자동으로 넘어가요', () {
      final e = _engine();
      expect(e.state.onboardStep, -1, reason: '엔진 기본값은 안내 없음(예전 저장본 보호)');
      expect(e.onboardingActive, isFalse);
      e.startOnboarding();
      expect(e.state.onboardStep, 0);
      // 순서보다 먼저 선술집을 열어도 ① 단계는 그대로예요.
      e.onboardComplete(1);
      expect(e.state.onboardStep, 0);
      final good = _lisbonGood();
      expect(e.buy('lisbon', good, 5, kT0).ok, isTrue);
      expect(e.state.onboardStep, 1);
      final target = kSailPorts.firstWhere((p) => !e.state.posts.contains(p.id)).id;
      expect(e.buyRumor(target, kT0).ok, isTrue);
      expect(e.state.onboardStep, 2);
      final r = e.launch(_plan(e, {good: 5}), kT0);
      expect(r.error, isNull);
      expect(e.state.onboardStep, 3);
      e.sync(r.voyage!.arriveMs + 1);
      expect(e.state.onboardStep, SailEngine.onboardDone);
      expect(e.onboardingActive, isFalse);
    });

    test('건너뛰기 · 저장 왕복 · 예전 저장본(ob 없음)은 안내가 뜨지 않아요', () {
      final e = _engine()..startOnboarding();
      expect(_roundTrip(e).state.onboardStep, 0);
      e.skipOnboarding();
      expect(e.onboardingActive, isFalse);
      expect(_roundTrip(e).state.onboardStep, SailEngine.onboardDone);
      final old = _engine().state.toJson()..remove('ob');
      expect(SailState.fromJson(old).onboardStep, -1);
      // 소문 없이 바로 출항해도(③) 안내가 막히지 않아요.
      final j = _engine()..startOnboarding();
      final good = _lisbonGood();
      j.buy('lisbon', good, 5, kT0);
      j.launch(_plan(j, {good: 5}), kT0);
      expect(j.state.onboardStep, 3);
    });

    testWidgets('화면: 새 게임 카드 표시 → 시장에서 사면 ②단계 → 건너뛰기로 닫혀요', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => kT0,
        autoTick: false,
        wallet: SailLocalWallet(starter: 0),
        items: SailLocalItems(),
      );
      addTearDown(c.dispose);
      t.view.physicalSize = const Size(1280, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(home: SailGameScreen(controller: c)));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('sail-onboard')), findsOneWidget);
      expect(find.text('① 시장에서 특산품 사기'), findsOneWidget);
      c.buy(_lisbonGood(), 5);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('② 선술집에서 소문·시세 보기'), findsOneWidget);
      c.openPanel(SailPanel.tavern);
      await t.pump(const Duration(milliseconds: 300));
      expect(c.state.onboardStep, 2);
      c.openPanel(SailPanel.none);
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const ValueKey('sail-onboard-skip')));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('sail-onboard')), findsNothing);
      expect(c.onboardingActive, isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets('화면: 이미 진행 중인 저장본(initial)에는 안내 카드가 없어요', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => kT0,
        initial: SailEngine.newState(seed: 7, nowMs: kT0),
        autoTick: false,
      );
      addTearDown(c.dispose);
      t.view.physicalSize = const Size(1280, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(home: SailGameScreen(controller: c)));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('sail-onboard')), findsNothing);
    });
  });

  group('② ⓘ 정보 버튼', () {
    testWidgets('HUD ⓘ · 시장 흥정 ⓘ 팝업이 열리고 닫혀요(긴 설명은 팝업 안에만)', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        clock: () => kT0,
        initial: SailEngine.newState(seed: 7, nowMs: kT0),
        autoTick: false,
      );
      addTearDown(c.dispose);
      t.view.physicalSize = const Size(1280, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(home: SailGameScreen(controller: c)));
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const ValueKey('sail-hud-info')));
      await _pumps(t);
      expect(find.byKey(const ValueKey('sail-info-dialog')), findsOneWidget);
      expect(find.textContaining('등급 컷(7일 시즌)'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('sail-info-close')));
      await _pumps(t);
      c.openPanel(SailPanel.market);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('성공하면 다음 거래 한 번을 깎아'), findsNothing);
      await t.tap(find.byKey(const ValueKey('sail-info-haggle')));
      await _pumps(t);
      expect(find.textContaining('성공하면 다음 거래 한 번을 깎아'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('sail-info-close')));
      await _pumps(t);
      expect(find.byKey(const ValueKey('sail-info-dialog')), findsNothing);
      expect(t.takeException(), isNull);
    });
  });

  group('③ 7일 시즌 밸런스', () {
    test('등급 컷: S 20,000 · A 6,000 · B 3,000 · C 1,000', () {
      expect(sailGradeOf(20000), 'S');
      expect(sailGradeOf(19999), 'A');
      expect(sailGradeOf(6000), 'A');
      expect(sailGradeOf(5999), 'B');
      expect(sailGradeOf(3000), 'B');
      expect(sailGradeOf(2999), 'C');
    });

    test('푹 쉰 선원 보너스: 오래 쉬었다 떠난 배는 도착 때 남은 화물 원가 × % 보너스를 받아요', () {
      final e = _engine();
      final good = _lisbonGood();
      final launchAt = kT0 + 24 * kHour; // 하루 내내 쉬었어요.
      expect(e.restPctFor('s1', launchAt), kSailRestMaxPct);
      expect(e.restPctFor('s1', kT0 + kSailRestFreeHours * kHour), 0, reason: '처음 몇 시간은 보너스 없음');
      e.buy('lisbon', good, 5, launchAt);
      final r = e.launch(_plan(e, {good: 5}), launchAt);
      expect(e.state.restBonus[r.voyage!.id], kSailRestMaxPct);
      expect(_roundTrip(e).state.restBonus[r.voyage!.id], kSailRestMaxPct);
      final res = e.sync(r.voyage!.arriveMs + 1);
      final line = res.settled.single.ledger.revenues.where((l) => l.key == 'rest').toList();
      expect(line, hasLength(1));
      expect(line.single.amount, greaterThan(0));
      expect(e.state.restBonus, isEmpty);
      // 같은 배가 도착하자마자 다시 떠나면 보너스가 없어요.
      expect(e.restPctFor('s1', r.voyage!.arriveMs + kHour), 0);
    });
  });

  group('④ 동료 C등급 고용 + 학습 S 보너스', () {
    test('능력치 = 기본 3 + S등급 개수(상한 +12), 등급 외형 C → B(S 4) → A(S 8)', () {
      expect(sailCompanionStat(0), kSailCompanionBaseStat);
      expect(sailCompanionStat(5), kSailCompanionBaseStat + 5);
      expect(sailCompanionStat(99), kSailCompanionBaseStat + kSailCompanionStudyCap);
      expect(sailCompanionGrade(3), 'C');
      expect(sailCompanionGrade(4), 'B');
      expect(sailCompanionGrade(8), 'A');
    });

    test('고용 전에는 효과가 없고 매매·출항이 그대로예요 · 두캇이 모자라면 고용 실패', () {
      final e = _engine()..studyS = {'negotiator': 10};
      expect(e.companionStat('negotiator'), 0);
      final good = _lisbonGood();
      final before = e.previewTrade('lisbon', good, 10, true, kT0).discounted;
      expect(e.buy('lisbon', good, 5, kT0).ok, isTrue);
      expect(e.launch(_plan(e, {good: 5}), kT0).error, isNull);
      final poor = _engine()..state.gold = kSailCompanionHireCost - 1;
      expect(poor.hireCompanion('negotiator', kT0).ok, isFalse);
      expect(poor.state.hiredCompanions, isEmpty);
      expect(before, greaterThan(0));
    });

    test('협상가: 고용하면 매입가 할인, S등급이 많을수록 더 싸요(실제 지불액 반영)', () {
      final good = _lisbonGood();
      int paid(int sCount, {bool hire = true}) {
        final e = _engine()
          ..studyS = {'negotiator': sCount}
          ..state.gold = 100000;
        if (hire) expect(e.hireCompanion('negotiator', kT0).ok, isTrue);
        final preview = e.previewTrade('lisbon', good, 20, true, kT0).discounted;
        final r = e.buy('lisbon', good, 20, kT0);
        expect(r.total, preview, reason: '미리보기와 실제 지불액이 같아요');
        return r.total;
      }
      final none = paid(0, hire: false);
      final c0 = paid(0);
      final s10 = paid(10);
      expect(c0, lessThan(none));
      expect(s10, lessThan(c0));
      expect(s10, ((none * (1000 - sailCompanionStat(10) * 5)) / 1000).round());
    });

    test('회계사 판매 대금↑ · 항해사 항해 시간↓ · 호위 습격 확률↓ · 비서 소문 값↓ · 고용 저장·다음 시즌 유지', () {
      final e = _engine()
        ..state.gold = 100000
        ..studyS = {'accountant': 2, 'navigator': 6, 'guard': 4, 'secretary': 12, 'sailor': 1};
      final good = _lisbonGood();
      e.buy('lisbon', good, 10, kT0);
      final sellBefore = e.previewTrade('lisbon', good, 10, false, kT0).discounted;
      final plan = _plan(e, {good: 5});
      final route = sailRoute(plan.routeId);
      final modsBefore = e.voyageMods(route, const {}, 0);
      for (final id in ['accountant', 'navigator', 'guard', 'secretary', 'sailor']) {
        expect(e.hireCompanion(id, kT0).ok, isTrue, reason: id);
      }
      expect(e.hireCompanion('guard', kT0).ok, isFalse, reason: '같은 직군은 한 번만');
      expect(e.previewTrade('lisbon', good, 10, false, kT0).discounted, greaterThan(sellBefore));
      final mods = e.voyageMods(route, const {}, 0);
      expect(mods.daysMul, closeTo(modsBefore.daysMul * (1 - sailCompanionStat(6) * 0.01), 1e-9));
      expect(mods.raidAdd, closeTo(modsBefore.raidAdd - sailCompanionStat(4) * 0.01, 1e-9));
      expect(e.crewPerks.stormMul, closeTo(1 - sailCompanionStat(1) * 0.04, 1e-9));
      expect(e.rumorFeeNow, SailEngine.rumorFee - sailCompanionStat(12));
      final back = _roundTrip(e);
      expect(back.state.hiredCompanions, containsAll(['accountant', 'navigator', 'guard', 'secretary', 'sailor']));
      e.startNextSeason(kT0 + kSailSeasonRealMs + 1);
      expect(e.state.hiredCompanions, hasLength(5));
      final old = _engine().state.toJson()..remove('hc');
      expect(SailState.fromJson(old).hiredCompanions, isEmpty);
    });

    test('학습 기록 → 직군별 S등급 개수(수학 S만 세요)', () async {
      final units = allSkillLevels
          .where((l) => l.implemented && !l.isAdvanced && l.kind == SkillLevelKind.normal)
          .map((l) => l.id)
          .toSet()
          .take(6)
          .toList();
      SharedPreferences.setMockInitialValues({
        StorageKeys.mathBestScores: jsonEncode({
          for (final id in units.take(4)) id: {'score': 100, 'grade': 's'},
          for (final id in units.skip(4)) id: {'score': 80, 'grade': 'a'},
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final all = SailCompanionProgress.read(prefs);
      expect(all['accountant']!.sCount, 4);
      expect(all['accountant']!.stat, kSailCompanionBaseStat + 4);
      expect(all['accountant']!.grade, 'B');
      expect(all['navigator']!.sCount, 0);
      expect(SailCompanionProgress.sCounts(all)['guard'], 4);
    });

    testWidgets('숙소: 기본+학습 보너스=현재 능력치 표시 → C등급 고용 → 적용 중인 효과', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = SailController(
        repo: SailRepository(prefs),
        notifier: SailInAppNotifier(),
        isDeveloper: false,
        initial: SailEngine.newState(seed: 91, nowMs: kT0),
        clock: () => kT0,
        autoTick: false,
      );
      addTearDown(c.dispose);
      await t.pumpWidget(MaterialApp(home: Scaffold(body: SailTownDialog(c: c))));
      await t.tap(find.byKey(const ValueKey('sail-town-lodging')));
      await t.pumpAndSettle();
      final member = find.byKey(const ValueKey('sail-lodging-negotiator'));
      await t.ensureVisible(member);
      await t.tap(member);
      await t.pumpAndSettle();
      expect(find.text('교섭력: 기본 3 + 학습 S 보너스 +0 = 현재 3'), findsOneWidget);
      expect(find.byKey(const ValueKey('sail-companion-effect-negotiator')), findsNothing);
      final gold = c.state.gold;
      final hire = find.byKey(const ValueKey('sail-hire-companion-negotiator'));
      await t.ensureVisible(hire);
      await t.tap(hire);
      await t.pumpAndSettle();
      expect(c.state.gold, gold - kSailCompanionHireCost);
      expect(c.engine.companionHired('negotiator'), isTrue);
      expect(find.text('적용 중인 효과: 매입가 −1.5%'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}
