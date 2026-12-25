/// 화면과 엔진을 잇는 컨트롤러(ChangeNotifier).
///
/// - 1초마다 엔진을 동기화해서 드러난 사건·정산을 [SailFx] 큐에 쌓아요 → 화면 연출 트리거.
/// - 상태가 바뀔 때마다 저장하고, 알림 예약을 통째로 다시 계산해요.
/// - 개발자 계정이면 ×60 가속·즉시 도착·금화 추가를 쓸 수 있어요.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/sail_adapters.dart';
import '../data/sail_notifier.dart';
import '../data/sail_repository.dart';
import '../data/sail_sound.dart';
import '../data/sail_companion_progress.dart';
import '../domain/sail_corp.dart';
import '../domain/sail_engine.dart';
import '../domain/sail_models.dart';
import '../domain/sail_pricing.dart';
import '../domain/sail_types.dart';
import '../domain/sail_world.dart';

enum SailView { port, map }

enum SailPanel { none, market, voyage, fleet, tavern, info }

enum SailFxKind { voyageEvent, settlement, haggle, trade, season, info }

/// 연출 한 건(배너·팝업·이펙트 트리거).
class SailFx {
  const SailFx({
    required this.kind,
    required this.text,
    this.severity = 0,
    this.event,
    this.settlement,
    this.voyage,
    this.haggle,
  });

  final SailFxKind kind;
  final String text;
  final int severity;
  final SailVoyageEvent? event;
  final SailSettlement? settlement;
  final SailVoyage? voyage;
  final SailHaggleState? haggle;
}

class SailController extends ChangeNotifier {
  SailController({
    required this.repo,
    required this.notifier,
    required this.isDeveloper,
    int Function()? clock,
    SailState? initial,
    bool autoTick = true,
    this.sound,
    SailWalletAdapter? wallet,
    SailSharedItemAdapter? items,
  })  : wallet = wallet ?? SailLocalWallet(),
        items = items ?? SailLocalItems(),
        _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch) {
    final now = _clock();
    final loaded = initial ?? repo.load();
    // 저장은 있었지만 해석하지 못해 새로 시작한 경우(원본은 백업 키에 보존됨).
    recoveredCorruptSave = initial == null && repo.lastLoadCorrupt;
    // 새 게임은 지역 분쟁 이벤트를 켜요.
    final fresh = loaded == null;
    engine = SailEngine(loaded ?? SailEngine.newState(seed: now & 0x7FFFFFFF, nowMs: now, conflicts: true));
    if (fresh) engine.startOnboarding();
    refreshStudy();
    unawaited(refreshAssets());
    portId = engine.shipsAt('lisbon').isNotEmpty || engine.state.ships.isEmpty
        ? 'lisbon'
        : (engine.state.ships.first.portId ?? 'lisbon');
    tick(save: loaded == null);
    if (autoTick) _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  final SailRepository repo;
  final SailNotifier notifier;
  final bool isDeveloper;

  /// 소리(없으면 무음). 이벤트가 일어난 바로 그 지점에서 [SailSoundController.play]를 불러요.
  final SailSoundController? sound;

  /// 호롱의 구슬 지갑(전문가 고용).
  final SailWalletAdapter wallet;

  /// 항해 전용 아이템(보호막·순풍·나침반).
  final SailSharedItemAdapter items;

  /// 화면에 보일 구슬·아이템 개수(어댑터에서 읽어 둔 값).
  int orbs = 0;
  Map<SailItemKind, int> itemCounts = {for (final k in SailItemKind.values) k: 0};

  /// 띄울 분쟁 결정 팝업(없으면 null).
  SailConflict? conflictPrompt;
  final Set<String> _promptedConflicts = {};
  bool _disposed = false;
  final int Function() _clock;
  late SailEngine engine;
  Timer? _timer;

  SailView view = SailView.port;
  SailPanel panel = SailPanel.none;
  String portId = 'lisbon';

  /// 지도에서 누른 항구(나라 카드).
  String? mapSelected;

  /// 출항 계획 패널을 열 때 미리 고른 목적지.
  String? plannedDest;

  // One attempt per actual question until departure. It lives in the save,
  // not the widget/controller, so closing the app cannot reset an attempt.
  Map<String, int?> get _estimateAttempts => state.estimateQuizAttempts;

  String _estimateKey(SailEstimate estimate) => jsonEncode([
        [for (final l in estimate.ledger.costs) [l.key, l.amount]],
        [for (final l in estimate.ledger.revenues) [l.key, l.amount]],
      ]);

  bool estimateAnswered(SailEstimate estimate) =>
      _estimateAttempts.containsKey(_estimateKey(estimate));

  SailQuizChoice? estimateAnswer(SailEstimate estimate) {
    final value = _estimateAttempts[_estimateKey(estimate)];
    if (value == null) return null;
    for (final choice in engine.quizChoices(estimate)) {
      if (choice.value == value) return choice;
    }
    return null;
  }

  Future<void> recordEstimateAnswer(
      SailEstimate estimate, SailQuizChoice? choice) async {
    if (_disposed || state.ended || now() >= state.seasonEndMs ||
        !estimate.revenueKnown || estimateAnswered(estimate)) return;
    if (choice != null &&
        !engine.quizChoices(estimate).any((c) =>
            c.value == choice.value && c.correct == choice.correct)) return;
    _estimateAttempts[_estimateKey(estimate)] = choice?.value;
    // Store before displaying the solution.
    await repo.save(state);
  }

  /// 시즌 리포트를 띄울지.
  bool showReport = false;

  /// 개발자 ×60 가속.
  bool devFast = false;

  /// 이전 저장 데이터가 손상되어 백업 후 새 게임으로 시작했으면 true.
  bool recoveredCorruptSave = false;
  bool _recoveryNoticeShown = false;

  /// 손상 복구 안내를 아직 보여 주지 않았으면 true를 돌려주고, 이후에는 false.
  bool takeSaveRecoveryNotice() {
    if (!recoveredCorruptSave || _recoveryNoticeShown) return false;
    _recoveryNoticeShown = true;
    return true;
  }

  /// 학습 기록에서 동료 S등급 개수를 다시 읽어요.
  void refreshStudy() {
    engine.studyS = SailCompanionProgress.sCounts(SailCompanionProgress.read(repo.prefs));
  }

  bool get onboardingActive => engine.onboardingActive;

  void skipOnboarding() {
    engine.skipOnboarding();
    _after();
  }

  String? hireCompanion(String id) {
    final r = engine.hireCompanion(id, now());
    if (!r.ok) return r.message;
    sound?.play(SailSfx.coin);
    _after();
    return null;
  }


  final List<SailFx> _fx = [];
  SailSettlement? openSettlement;
  bool _reportSubmitted = false;
  SailBestRecord? lastBest;

  SailState get state => engine.state;
  int now() => engine.virtualNow(_clock());

  SailFx? get currentFx => _fx.isEmpty ? null : _fx.first;
  int get fxCount => _fx.length;

  void dismissFx() {
    if (_fx.isNotEmpty) _fx.removeAt(0);
    notifyListeners();
  }

  void pushFx(SailFx fx) {
    _fx.add(fx);
    if (_fx.length > 12) _fx.removeAt(0);
    notifyListeners();
  }

  /// 시간 흘리기(1초마다).
  void tick({bool save = false}) {
    if (_advisorPurchasePending) return;
    if (devFast) engine.devWarp(59 * 1000);
    final res = engine.sync(now());
    var changed = save || devFast;
    var alertPlayed = false;
    for (final r in res.revealed) {
      if (r.event.type == SailVoyageEventType.depart || r.event.type == SailVoyageEventType.arrive) continue;
      if (!alertPlayed && sailIsDangerEvent(r.event)) {
        alertPlayed = true;
        sound?.play(SailSfx.alert);
      }
      _fx.add(SailFx(kind: SailFxKind.voyageEvent, text: r.event.text, severity: r.event.severity, event: r.event, voyage: r.voyage));
      changed = true;
    }
    for (final s in res.settled) {
      sound?.play(SailSfx.arrive);
      if (s.autoSold && s.sold.isNotEmpty) sound?.play(SailSfx.coin);
      _fx.add(SailFx(
        kind: SailFxKind.settlement,
        text: s.autoSold ? '정산 완료! 순이익 ${s.net >= 0 ? '+' : ''}${sailFmt(s.net)}두캇' : '화물을 창고에 넣었어요.',
        severity: s.net >= 0 ? 1 : 3,
        settlement: s,
      ));
      openSettlement ??= s;
      changed = true;
    }
    for (final m in res.levelMessages) {
      _fx.add(SailFx(kind: SailFxKind.info, text: m, severity: 1));
      changed = true;
    }
    final pc = engine.pendingConflict(now());
    if (pc != null && !_promptedConflicts.contains(pc.id)) {
      _promptedConflicts.add(pc.id);
      conflictPrompt = pc;
      sound?.play(SailSfx.alert);
      _fx.add(SailFx(kind: SailFxKind.info, text: pc.headline, severity: 2));
      changed = true;
    }
    if (_fx.length > 12) _fx.removeRange(0, _fx.length - 12);
    if (res.seasonEnded) {
      showReport = true;
      changed = true;
    }
    if (state.ended && !_reportSubmitted) {
      _reportSubmitted = true;
      final r = engine.report();
      final rec = SailBestRecord(profit: r.profit, grade: r.grade, seasonNo: state.seasonNo, atMs: state.seasonEndMs);
      unawaited(repo.submitBest(rec));
      unawaited(repo.addHistory(rec));
    }
    if (changed) _persist();
    notifyListeners();
  }

  void _persist() {
    unawaited(repo.save(state));
    unawaited(notifier.replaceAll(engine.projectNotices(now())));
    lastBest = repo.best();
  }

  void _after() {
    _persist();
    notifyListeners();
  }

  // ── 화면 상태 ──

  void setView(SailView v) {
    view = v;
    panel = SailPanel.none;
    notifyListeners();
  }

  void openPanel(SailPanel p) {
    panel = panel == p ? SailPanel.none : p;
    // 첫 항해 안내 ②: 선술집에서 소문·시세를 확인해요.
    if (panel == SailPanel.tavern && engine.onboardingActive && state.onboardStep == 1) {
      engine.onboardComplete(1);
      _persist();
    }
    notifyListeners();
  }

  void selectOnMap(String? id) {
    mapSelected = id;
    notifyListeners();
  }

  void goToPort(String id) {
    portId = id;
    view = SailView.port;
    panel = SailPanel.none;
    mapSelected = null;
    notifyListeners();
  }

  void planTo(String dest) {
    plannedDest = dest;
    view = SailView.port;
    mapSelected = null;
    panel = SailPanel.voyage;
    notifyListeners();
  }

  void closeSettlement() {
    openSettlement = null;
    notifyListeners();
  }

  void openReport() {
    showReport = true;
    notifyListeners();
  }

  void closeReport() {
    showReport = false;
    notifyListeners();
  }

  // ── 공용 구슬 · 항해 아이템 ──

  Future<void> refreshAssets() async {
    final m = {for (final k in SailItemKind.values) k: await items.count(k)};
    final o = await wallet.balance();
    if (_disposed) return;
    orbs = o;
    itemCounts = m;
    notifyListeners();
  }

  bool _advisorPurchasePending = false;

  /// 호롱의 구슬로 전문가 고용. 결제 중 재입력과 아직 고용 중인 중복 요청은 차감하지 않아요.
  Future<String?> hireAdvisor(SailAdvisor a) async {
    if (_disposed || _advisorPurchasePending) return '고용 처리 중이에요.';
    final acceptedAt = now();
    if (state.ended || acceptedAt >= state.seasonEndMs) return '시즌이 끝났어요.';
    if (engine.advisorActive(a, acceptedAt)) return '이미 고용 중이에요.';

    _advisorPurchasePending = true;
    try {
      final paid = await wallet.spend(a.orbCost, reason: 'sail_advisor_${a.name}');
      if (!paid) {
        await refreshAssets();
        return '${wallet.currencyLabel}이 모자라요(${a.orbCost}개 필요).';
      }

      // 결제 완료 후 다시 거절할 조건은 두지 않아요. 결제 시작 시점으로 승인된 고용을 반영합니다.
      engine.hireAdvisor(a, acceptedAt);
      _persist();
      if (!_disposed) {
        sound?.play(SailSfx.coin);
        pushFx(SailFx(kind: SailFxKind.info, text: '${a.label}를 고용했어요!', severity: 1));
        await refreshAssets();
      }
      return null;
    } finally {
      _advisorPurchasePending = false;
    }
  }

  bool _departurePending = false;

  /// 계획을 검증하고 아이템을 사용합니다. 출항하지 못하면 이번에 꺼낸 것만 돌려줘요.
  Future<SailLaunchResult> launchWithItems(SailPlan plan,
      {int? quizAnswer, bool useEstimateQuiz = false}) async {
    if (_departurePending) return const SailLaunchResult(error: '출항 처리 중이에요.');
    final errs = engine.validate(plan, nowMs: now());
    if (errs.isNotEmpty) return SailLaunchResult(error: errs.first);
    _departurePending = true;
    final used = <SailItemKind>{};
    try {
      String? abortReason;
      for (final k in plan.items) {
        if (k == SailItemKind.compass) continue;
        if (!await items.consume(k, reason: 'sail_voyage')) {
          abortReason = '${k.label}이 모자라요.';
          break;
        }
        used.add(k);
      }
      if (_disposed) {
        abortReason = '출항이 취소됐어요.';
      } else if (now() >= state.seasonEndMs) {
        abortReason = '시즌이 끝났어요.';
      }
      final result = abortReason != null
          ? SailLaunchResult(error: abortReason)
          : launch(plan.copyWith(items: used),
              quizAnswer: quizAnswer, useEstimateQuiz: useEstimateQuiz);
      if (!result.ok) await items.restoreDepartureItems(used);
      await refreshAssets();
      return result;
    } finally {
      _departurePending = false;
    }
  }

  /// 흥정(행운의 나침반을 쓰면 성공률 +20%p).
  Future<SailHaggleState> haggleWith(int tier, {bool compass = false}) async {
    bool expired() => _disposed || state.ended || now() >= state.seasonEndMs;
    SailHaggleState ended() => SailHaggleState(
          portId: portId,
          tier: tier,
          status: SailHaggleStatus.locked,
          untilDay: engine.dayAt(now()),
          chance: 0,
          message: '시즌이 끝났거나 흥정이 취소됐어요.',
        );
    if (expired()) return ended();
    if (!engine.variableUnlocked(SailVariable.haggle)) return haggle(tier);
    final used = compass &&
        await items.consume(SailItemKind.compass, reason: 'sail_haggle');
    if (expired()) {
      if (used) await items.restoreDepartureItems({SailItemKind.compass});
      if (compass) await refreshAssets();
      return ended();
    }
    final result = haggle(tier, bonus: used ? kSailCompassBonus : 0);
    if (result.status == SailHaggleStatus.locked && used) {
      await items.restoreDepartureItems({SailItemKind.compass});
    }
    if (compass) await refreshAssets();
    return result;
  }

  // ── 지역 분쟁 결정 ──

  void openConflict() {
    conflictPrompt = engine.pendingConflict(now());
    notifyListeners();
  }

  void closeConflict() {
    conflictPrompt = null;
    notifyListeners();
  }

  SailTradeResult decideConflict(SailConflictChoice choice) {
    final r = engine.decideConflict(choice, now());
    if (r.ok) {
      conflictPrompt = null;
      sound?.play(choice == SailConflictChoice.profiteer ? SailSfx.coin : SailSfx.haggleOk);
      pushFx(SailFx(kind: SailFxKind.info, text: r.message, severity: choice == SailConflictChoice.profiteer ? 2 : 1));
    }
    _after();
    return r;
  }

  // ── 명령(엔진 호출 → 저장·알림 재예약) ──

  SailTradeResult buyTownBook(String id) {
    final r = engine.buyTownBook(portId, id, now());
    if (r.ok) {
      sound?.play(r.total > 0 ? SailSfx.coin : SailSfx.tap);
      _after();
    }
    return r;
  }

  bool? readLodgingStory(String companionId, int story) {
    final first = engine.readLodgingStory(portId, companionId, story, now());
    if (first != null) _after();
    return first;
  }

  bool lockTownAnswer(String shop, int order, int? answer) {
    final accepted = engine.lockTownAnswer(portId, shop, order, answer);
    if (accepted) _after();
    return accepted;
  }

  SailTradeResult checkoutTownCart(String shop, Map<String, int> items, {
    required int expectedOrder, required int expectedPaid, int? answer,
  }) {
    final result = engine.checkoutTownCart(portId, shop, items, now(),
        expectedOrder: expectedOrder, expectedPaid: expectedPaid, answer: answer);
    if (result.ok) {
      sound?.play(SailSfx.coin);
      _after();
    }
    return result;
  }

  SailTradeResult buy(String good, int qty) {
    final r = engine.buy(portId, good, qty, now());
    if (r.ok) {
      sound?.play(SailSfx.coin);
      _tradeFx(r);
    }
    _after();
    return r;
  }

  SailTradeResult sell(String good, int qty) {
    final r = engine.sell(portId, good, qty, now());
    if (r.ok) {
      sound?.play(SailSfx.coin);
      _tradeFx(r);
    }
    _after();
    return r;
  }

  /// 내 판매가·차별화 전략으로 파는 판매(시장 패널 「팔기」 팝업이 불러요).
  ({SailSalePreview sale, int trustGain, int trustChange, List<String> rivalsHurt}) sellPriced(
      String good, int qty, SailPriceTier tier, SailDiffStrategy diff) {
    final r = engine.sellPriced(portId, good, qty, tier, diff, now());
    if (r.sale.ok) {
      if (r.sale.sold > 0) sound?.play(SailSfx.coin);
      final s = r.sale;
      final rival = r.rivalsHurt.isEmpty ? '' : ' · ${r.rivalsHurt.join('·')} 신뢰도 -1';
      pushFx(SailFx(
        kind: SailFxKind.trade,
        text: '${sailGood(good).name} ${s.sold}/${s.offered}상자를 ${s.tier.label}로 팔았어요 · 순이익 ${sailSigned(s.netProfit)}두캇'
            '${s.unsold > 0 ? ' · 안 팔린 ${s.unsold}상자는 창고에' : ''}'
            '${r.trustChange != 0 ? ' · ${sailPort(portId).name} 신뢰도 ${sailSigned(r.trustChange)}' : ''}$rival',
        severity: s.netProfit >= 0 && r.trustChange >= 0 ? 1 : 2,
      ));
    }
    _after();
    return r;
  }

  void _tradeFx(SailTradeResult r) {
    final rival = r.rivalsHurt.isEmpty ? '' : ' · ${r.rivalsHurt.join('·')} 신뢰도 -1';
    final contrib = r.contributions.isEmpty
        ? ''
        : ' · ${r.contributions.map((c) => c.displayText).join(' · ')}';
    pushFx(SailFx(
      kind: SailFxKind.trade,
      text: '${r.message} ${sailFmt(r.total)}두캇${r.discountPct > 0 ? ' (흥정 ${r.discountPct}%)' : ''} · '
          '${sailPort(portId).name} 신뢰도 +${r.trustGain}$rival$contrib',
      severity: r.rivalsHurt.isEmpty ? 1 : 2,
    ));
  }

  SailHaggleState haggle(int tier, {double bonus = 0}) {
    final h = engine.haggle(portId, tier, now(), bonus: bonus);
    sound?.play(h.status == SailHaggleStatus.success ? SailSfx.haggleOk : SailSfx.haggleFail);
    pushFx(SailFx(
      kind: SailFxKind.haggle,
      text: h.message,
      severity: h.status == SailHaggleStatus.success ? 1 : 2,
      haggle: h,
    ));
    _after();
    return h;
  }

  SailLaunchResult launch(SailPlan plan,
      {int? quizAnswer, bool useEstimateQuiz = false}) {
    final at = now();
    int? quizNetAtQuestion;
    if (useEstimateQuiz) {
      final estimate = engine.estimate(plan, at);
      // Match the actual ledger, not the index in a freshly shuffled list.
      // Changed quotes or assisted estimates do not count as an attempt.
      quizAnswer = estimate.revenueKnown &&
              !engine.advisorActive(SailAdvisor.accountant, at)
          ? estimateAnswer(estimate)?.value
          : null;
      if (quizAnswer != null) quizNetAtQuestion = estimate.ledger.net;
    }
    final r = engine.launch(plan, at,
        quizAnswer: quizAnswer, quizNetAtQuestion: quizNetAtQuestion);
    if (r.ok) {
      _estimateAttempts.clear();
      sound?.play(SailSfx.depart);
      plannedDest = null;
      panel = SailPanel.none;
      pushFx(SailFx(
        kind: SailFxKind.info,
        text: '${sailPort(plan.origin).name} → ${sailPort(plan.dest).name} 출항! 도착하면 알림으로 알려 줄게요.',
        severity: 0,
        voyage: r.voyage,
      ));
    }
    _after();
    return r;
  }

  SailTradeResult buyShip(String typeId) {
    final r = engine.buyShip(portId, typeId, now());
    if (r.ok) sound?.play(SailSfx.coin);
    _after();
    return r;
  }

  SailTradeResult sellShip(String id) {
    final r = engine.sellShip(id, now());
    if (r.ok) sound?.play(SailSfx.coin);
    _after();
    return r;
  }

  SailTradeResult buyRumor(String target) {
    final r = engine.buyRumor(target, now());
    _after();
    return r;
  }

  SailTradeResult borrow() {
    final r = engine.borrow(now());
    _after();
    return r;
  }

  SailTradeResult restAtLodging() {
    final r = engine.restAtLodging(now());
    if (r.ok) {
      pushFx(SailFx(kind: SailFxKind.info, text: r.message, severity: 1));
    }
    _after();
    return r;
  }

  SailTradeResult repay() {
    final r = engine.repay(now());
    _after();
    return r;
  }

  void setDailyReport(bool on) {
    state.dailyReport = on;
    _after();
  }

  void startNextSeason() {
    if (_advisorPurchasePending) return;
    engine.startNextSeason(now());
    _estimateAttempts.clear();
    _reportSubmitted = false;
    showReport = false;
    portId = 'lisbon';
    view = SailView.port;
    panel = SailPanel.none;
    _fx.clear();
    _after();
  }

  // ── Patch 4B 해적 조우 전투 ──

  /// 지금 보여 줄 조우 항해(탐지 시각이 지났고 미해결).
  SailVoyage? get pendingEncounter => engine.pendingEncounterVoyage(now());

  void setAutoBattleMode(SailAutoBattleMode mode) {
    engine.setAutoBattleMode(mode);
    _after();
  }

  void setBattleParty(List<String> ids) {
    engine.setBattleParty(ids);
    _after();
  }

  void _encounterAfter(SailTradeResult r) {
    if (r.ok) {
      pushFx(SailFx(kind: SailFxKind.info, text: r.message, severity: 2));
    }
    _after();
    // 결과가 정해졌으면 도착 정산까지 이어서 동기화해요.
    tick(save: true);
  }

  void chooseEncounter(SailEncounterChoice choice) {
    final v = pendingEncounter;
    if (v == null) return;
    _encounterAfter(engine.chooseEncounter(v.id, choice, now()));
  }

  void battleSkill(String skillId, {String? targetId}) {
    final v = pendingEncounter;
    if (v == null) return;
    _encounterAfter(engine.battleSkill(v.id, skillId, now(), targetId: targetId));
  }

  void battleFlee() {
    final v = pendingEncounter;
    if (v == null) return;
    _encounterAfter(engine.battleFlee(v.id, now()));
  }

  void battleSurrender() {
    final v = pendingEncounter;
    if (v == null) return;
    _encounterAfter(engine.battleSurrender(v.id, now()));
  }

  void battleSignal() {
    final v = pendingEncounter;
    if (v == null) return;
    _encounterAfter(engine.battleSignal(v.id, now()));
  }

  void runAutoBattle() {
    final v = pendingEncounter;
    if (v == null) return;
    _encounterAfter(engine.runAutoBattle(v.id, now(),
        mode: state.autoBattleMode == SailAutoBattleMode.manual
            ? SailAutoBattleMode.balanced
            : state.autoBattleMode));
  }

  // ── 개발자 ──

  void devToggleFast() {
    if (!isDeveloper) return;
    devFast = !devFast;
    notifyListeners();
  }

  void devArriveNext() {
    if (!isDeveloper) return;
    engine.devArriveNext(now());
    tick(save: true);
  }

  void devAddGold() {
    if (!isDeveloper) return;
    engine.devAddGold(1000);
    _after();
  }

  void devEndSeason() {
    if (!isDeveloper) return;
    engine.devWarp(engine.seasonRemainingMs(now()) + 1000);
    tick(save: true);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
