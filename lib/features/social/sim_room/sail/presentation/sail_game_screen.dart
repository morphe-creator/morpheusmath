/// 「대항해 모페 거상」 게임 화면(가로 전용, 홀로그램 글래스 HUD).
///
/// 구성: 배경(항구 전경 또는 세계 항로 지도) + 위쪽 HUD + 오른쪽 메뉴 레일
/// + 아래쪽 호롱이·뉴스·항해 진행 칩 + 오른쪽 패널 + 사건 배너 + 정산서/리포트.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sail_adapters.dart';
import '../data/sail_dev_gate.dart';
import '../data/sail_audioplayers_backend.dart';
import '../data/sail_notifier.dart';
import '../data/sail_repository.dart';
import '../data/sail_sound.dart';
import '../domain/sail_core.dart';
import '../domain/sail_engine.dart';
import '../domain/sail_types.dart';
import '../domain/sail_world.dart';
import 'sail_art.dart';
import 'sail_controller.dart';
import 'sail_corp_ui.dart';
import 'sail_info_button.dart';
import 'sail_onboarding.dart';
import 'sail_overlays.dart';
import 'sail_pirate_battle_ui.dart';
import 'sail_panels.dart';
import 'sail_practice_ranking_dialog.dart';
import 'sail_sound_ui.dart';
import 'sail_theme.dart';
import 'sail_town_ui.dart';
import 'sail_world_map.dart';
import '../../sim_room_leave.dart';

class SailGameScreen extends StatefulWidget {
  const SailGameScreen({
    super.key,
    this.controller,
    this.notifier,
    this.sound,
    this.onGameBgmStart,
    this.onGameBgmStop,
    this.wallet,
    this.sharedOrbBalance,
    this.items,
  });

  /// 호롱의 구슬 지갑 어댑터(없으면 게임 전용 기본 지갑).
  final SailWalletAdapter? wallet;

  /// When supplied by the app, keeps the display on the same reactive wallet.
  final int? sharedOrbBalance;

  /// 항해 아이템 어댑터(없으면 게임 전용 기본 보관함).
  final SailSharedItemAdapter? items;

  /// 테스트·미리보기용으로 컨트롤러를 직접 넣을 수 있어요.
  final SailController? controller;

  /// 휴대폰 알림 어댑터(없으면 앱 안 알림함).
  final SailNotifier? notifier;

  /// 소리 컨트롤러(테스트용으로 넣을 수 있어요). 없으면 audioplayers로 직접 만들어요.
  final SailSoundController? sound;

  /// (선택) 게임 BGM 시작/정지 때 앱 전체 배경음을 멈추고 켜는 연결 지점(→ [SailSoundController.onGameBgmStart]).
  final FutureOr<void> Function()? onGameBgmStart;
  final FutureOr<void> Function()? onGameBgmStop;

  @override
  State<SailGameScreen> createState() => _SailGameScreenState();
}

class _SailGameScreenState extends State<SailGameScreen> with WidgetsBindingObserver {
  SailController? _c;
  SailSoundController? _sound;
  bool _owns = false;
  bool _ownsSound = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.controller != null) {
      _c = widget.controller;
      _sound = widget.sound ?? widget.controller!.sound;
      _sound?.enter();
      _scheduleSaveRecoveryNotice();
    } else {
      _load();
    }
  }

  /// 이전 저장이 손상되어 백업 후 새로 시작했으면 학생에게 한 번 알려 줘요.
  void _scheduleSaveRecoveryNotice() {
    final c = _c;
    if (c == null || !c.takeSaveRecoveryNotice()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const ValueKey('sail-save-recovered'),
          backgroundColor: SailColors.ink,
          title: const Text('저장 데이터 안내', style: kSailTitle),
          content: const Text(
            '이전 저장 데이터가 손상되어 백업해 두고 새로 시작했어요.',
            style: kSailBody,
          ),
          actions: [
            TextButton(
              key: const ValueKey('sail-save-recovered-ok'),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    });
  }

  @override
  void didUpdateWidget(covariant SailGameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final balance = widget.sharedOrbBalance;
    if (balance != null && balance != oldWidget.sharedOrbBalance) {
      _c?.orbs = balance;
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final sound = widget.sound ?? SailSoundController(
          backend: SailAudioPlayersBackend(),
          prefs: prefs,
          onGameBgmStart: widget.onGameBgmStart,
          onGameBgmStop: widget.onGameBgmStop,
        );
    setState(() {
      _owns = true;
      _ownsSound = widget.sound == null;
      _sound = sound;
      _c = SailController(
        repo: SailRepository(prefs),
        notifier: widget.notifier ?? SailInAppNotifier(),
        isDeveloper: sailIsDeveloper(prefs),
        sound: sound,
        wallet: widget.wallet ?? SailLocalWallet(prefs: prefs),
        items: widget.items ?? SailLocalItems(prefs: prefs),
      );
      if (widget.sharedOrbBalance case final balance?) _c!.orbs = balance;
    });
    sound.enter();
    _scheduleSaveRecoveryNotice();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 앱이 뒤로 가면 BGM을 멈추고, 돌아오면 이어서 틀어요.
    _sound?.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sound?.exit();
    if (_owns) _c?.dispose();
    if (_ownsSound) _sound?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SimLeaveScope(
        title: '잠시 나갈까요?',
        message: '항해를 잠시 중단하고 시뮬레이션 룸으로 돌아가요. 진행 상황은 저장되어 다시 들어오면 이어서 할 수 있어요.',
        child: SailSoundScope(
          sound: _sound,
          child: Scaffold(
            backgroundColor: SailColors.ink,
            body: c == null
                ? const Center(child: CircularProgressIndicator(color: SailColors.holo))
                : ListenableBuilder(listenable: c, builder: (context, _) => _Game(c: c)),
          ),
        ),
      ),
    );
  }
}

class _Game extends StatelessWidget {
  const _Game({required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final now = c.now();
    final e = c.engine;
    final region = sailPortRegion(c.portId);
    final weather = sailWeatherAt(c.state.seed, region, e.dayAt(now).floor(),
        weatherRiskOn: e.variableUnlocked(SailVariable.weatherRisk),
        newsOn: e.variableUnlocked(SailVariable.news));
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final panelW = (w * 0.62).clamp(300.0, 600.0);
      final compact = h < 420;
      final hudH = compact ? 44.0 : 52.0;
      final bottomH = compact ? 58.0 : 70.0;
      // 오른쪽 패널·지도 카드가 있으면 배너를 왼쪽으로 비켜 줘요.
      final double? rightBlock = c.panel != SailPanel.none
          ? panelW + 16
          : (c.view == SailView.map && c.mapSelected != null ? math.min(380.0, w * 0.46) + 18 : null);
      return SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 배경
            if (c.view == SailView.map)
              Positioned(
                left: 0,
                right: 0,
                top: hudH + 6,
                bottom: c.panel == SailPanel.none ? bottomH + 6 : 0,
                child: SailWorldMap(c: c),
              )
            else
              SailPortBackdrop(key: ValueKey('sail-backdrop-${c.portId}'), portId: c.portId, season: e.seasonAt(now), weather: weather),
            if (c.view == SailView.port && c.panel == SailPanel.none)
              Positioned(left: 12, top: hudH + 12, child: _PortTitle(c: c)),
            if (c.view == SailView.port && c.panel == SailPanel.none)
              Positioned(
                left: 12, top: hudH + 94,
                child: Wrap(spacing: 6, children: [
                  if (c.portId == 'lisbon')
                    SailHoloButton(key: const ValueKey('sail-open-town'), label: '마을',
                      icon: Icons.location_city_outlined, dense: true, tapSound: true,
                      onPressed: () => SailTownDialog.open(context, c)),
                  SailHoloButton(key: const ValueKey('sail-open-possessions'), label: '창고',
                    icon: Icons.inventory_2_outlined, dense: true, tapSound: true,
                    onPressed: () => SailTownDialog.open(context, c, warehouse: true)),
                ]),
              ),
            if (c.view == SailView.port && c.panel == SailPanel.none && !c.onboardingActive && h >= 420)
              Positioned(
                left: 12,
                top: hudH + 150,
                width: math.min(330.0, w * 0.40),
                child: _OpportunityCard(c: c),
              ),
            // 위쪽 HUD
            Positioned(left: 8, right: 8, top: 6, height: hudH, child: _Hud(c: c)),
            // 오른쪽 메뉴 레일
            if (c.panel == SailPanel.none && c.view == SailView.port)
              Positioned(right: 8, top: hudH + 12, bottom: bottomH + 14, width: compact ? 118 : 136, child: _Rail(c: c)),
            // 아래쪽 바
            if (c.panel == SailPanel.none)
              Positioned(left: 8, right: 8, bottom: 6, height: bottomH, child: _BottomBar(c: c)),
            // 패널
            if (c.panel != SailPanel.none)
              Positioned(
                right: 8,
                top: hudH + 12,
                bottom: 8,
                width: panelW,
                child: switch (c.panel) {
                  SailPanel.market => SailMarketPanel(key: ValueKey('sail-market-${c.portId}'), c: c),
                  SailPanel.voyage => SailVoyagePanel(key: ValueKey('sail-voyage-${c.portId}-${c.plannedDest}'), c: c),
                  SailPanel.fleet => SailFleetPanel(c: c),
                  SailPanel.tavern => SailTavernPanel(c: c),
                  SailPanel.info => SailInfoPanel(c: c),
                  SailPanel.none => const SizedBox.shrink(),
                },
              ),
            // 첫 항해 안내(새 게임에서만, 건너뛰기 가능)
            if (c.view == SailView.port && c.onboardingActive && c.openSettlement == null && !c.showReport)
              Positioned(
                left: 12,
                bottom: c.panel == SailPanel.none ? bottomH + 14 : 8,
                width: c.panel == SailPanel.none
                    ? math.min(360.0, w * 0.42)
                    : math.max(0.0, math.min(320.0, w - panelW - 36)),
                child: c.panel != SailPanel.none && w - panelW - 36 < 200
                    ? const SizedBox.shrink()
                    : SailOnboardingCard(c: c),
              ),
            // 사건 배너
            Positioned(
              top: c.view == SailView.port ? hudH + 12 : null,
              bottom: c.view == SailView.map ? bottomH + 12 : null,
              left: rightBlock == null ? w * 0.18 : 8,
              right: rightBlock ?? w * 0.18,
              child: Center(child: SailFxBanner(c: c)),
            ),
            if (c.pendingEncounter != null && !c.showReport)
              SailPirateBattleSheet(c: c, voyage: c.pendingEncounter!),
            if (c.openSettlement != null && c.pendingEncounter == null && !c.showReport) SailSettlementSheet(c: c, s: c.openSettlement!),
            if (c.conflictPrompt != null && c.openSettlement == null && !c.showReport)
              SailConflictSheet(c: c, conflict: c.conflictPrompt!),
            if (c.showReport) SailReportSheet(c: c),
          ],
        ),
      );
    });
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final now = c.now();
    final e = c.engine;
    final cal = e.calendarAt(now);
    final weather = sailWeatherAt(c.state.seed, sailPortRegion(c.portId), e.dayAt(now).floor(),
        weatherRiskOn: e.variableUnlocked(SailVariable.weatherRisk),
        newsOn: e.variableUnlocked(SailVariable.news));
    Widget item(IconData i, String t, {Color color = SailColors.text, Key? key}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 18, color: color),
            const SizedBox(width: 4),
            Text(t, key: key, style: kSailBody.copyWith(fontWeight: FontWeight.w800, color: color)),
          ]),
        );
    return SailGlass(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(children: [
        IconButton(
          key: const ValueKey('sail-back'),
          tooltip: '나가기',
          onPressed: () => SimLeaveScope.request(context),
          icon: const Icon(Icons.arrow_back_rounded, color: SailColors.holo),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(children: [
              item(Icons.monetization_on_rounded, '${sailFmt(c.state.gold)}두캇', color: SailColors.gold, key: const ValueKey('sail-hud-gold')),
              if (c.state.debt > 0) item(Icons.account_balance_rounded, '빚 ${sailFmt(c.state.debt)}', color: SailColors.danger),
              item(sailSeasonIcon(cal.season), cal.label, key: const ValueKey('sail-hud-calendar')),
              item(Icons.hourglass_bottom_rounded, '시즌 끝까지 ${sailDuration(e.seasonRemainingMs(now))}', color: SailColors.textDim),
              item(Icons.sailing_rounded, '항해 Lv ${e.level}', color: SailColors.holo,
                  key: const ValueKey('sail-hud-level')),
              if (e.variableUnlocked(SailVariable.trust))
                item(Icons.star_rounded, '평판 ${e.reputation}', color: SailColors.holo),
              if (e.variableUnlocked(SailVariable.brand))
                item(Icons.workspace_premium_rounded, '브랜드 ${c.state.brand} · ${e.brandGrade.label}',
                    color: sailBrandColor(c.state.brand), key: const ValueKey('sail-hud-brand')),
              if (e.variableUnlocked(SailVariable.weatherRisk))
                item(sailWeatherIcon(weather), weather.label, color: sailWeatherColor(weather)),
              if (c.devFast) item(Icons.fast_forward_rounded, '×60', color: SailColors.danger),
            ]),
          ),
        ),
        SailInfoButton(
          key: const ValueKey('sail-hud-info'),
          title: '상단 정보 읽는 법',
          lines: [
            '두캇: 지금 가진 돈이에요. 시즌 성적은 「총자산(두캇+배+창고 화물 원가−빚) − 시작 자산」인 순이익으로 매겨요.',
            '등급 컷(7일 시즌): ${[for (final g in kSailGradeCut) '${g.$1} ${sailFmt(g.$2)}'].join(' · ')}두캇',
            '평판은 상관을 연 항구들의 신뢰도 평균이에요. 신뢰도가 높을수록 흥정 성공 확률이 올라가요.',
            '브랜드는 지역 분쟁 때 고른 기업 결정으로 바뀌어요. 자세한 효과는 「정보」 패널의 브랜드 카드 ⓘ에서 볼 수 있어요.',
            '휴식과 피로도: 오래 쉬었다고 현금 보너스를 받지는 않아요. 피로도가 쌓이면 동료의 유효 능력치가 낮아지고, 쉬면 정상 성능으로 돌아와요.',
          ],
        ),
        if (e.pendingConflict(now) != null)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: SailHoloButton(
              key: const ValueKey('sail-hud-conflict'),
              dense: true,
              color: SailColors.danger,
              icon: Icons.local_fire_department_rounded,
              label: '분쟁 결정',
              onPressed: c.openConflict,
            ),
          ),
        SailHoloButton(
          key: const ValueKey('sail-toggle-view'),
          dense: true,
          tapSound: true,
          icon: c.view == SailView.map ? Icons.anchor_rounded : Icons.public_rounded,
          label: c.view == SailView.map ? '항구' : '세계 지도',
          onPressed: () => c.setView(c.view == SailView.map ? SailView.port : SailView.map),
        ),
        if (c.sound != null)
          ListenableBuilder(
            listenable: c.sound!,
            builder: (context, _) {
              final st = c.sound!.settings;
              final off = !st.bgmOn && !st.sfxOn;
              return IconButton(
                key: const ValueKey('sail-open-sound'),
                tooltip: '소리 설정',
                onPressed: () => showSailSoundDialog(context, c.sound!),
                icon: Icon(off ? Icons.volume_off_rounded : Icons.music_note_rounded, color: off ? SailColors.textDim : SailColors.holo),
              );
            },
          ),
        IconButton(
          key: const ValueKey('sail-open-practice-ranking'),
          tooltip: '서버 연습 순위',
          onPressed: () => SailPracticeRankingDialog.open(context),
          icon: const Icon(Icons.leaderboard_rounded, color: SailColors.holo),
        ),
        IconButton(
          key: const ValueKey('sail-open-report'),
          tooltip: '시즌 리포트',
          onPressed: c.openReport,
          icon: const Icon(Icons.emoji_events_rounded, color: SailColors.gold),
        ),
      ]),
    );
  }
}

/// 메인 화면 기회 카드(단순화): 오늘의 기회·핵심 위험·동료 기여·바로 출항.
class _OpportunityCard extends StatelessWidget {
  const _OpportunityCard({required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final card = c.engine.opportunityCard(c.portId, c.now());
    return SailGlass(
      key: const ValueKey('sail-opportunity'),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(card.headline,
              style: kSailBody.copyWith(fontWeight: FontWeight.w900),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(
            card.netLow == null
                ? '${card.cargoLabel} · ${card.infoLabel}'
                : '예상 순이익 ${sailSigned(card.netLow!)}~${sailSigned(card.netHigh!)}두캇'
                    '${card.perDay == null ? '' : ' · 하루 ${sailSigned(card.perDay!)}두캇'} · ${card.riskLabel}',
            style: kSailDim,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text('${card.cargoLabel} · ${card.infoLabel}',
              style: kSailDim, maxLines: 1, overflow: TextOverflow.ellipsis),
          for (final chip in card.companionChips)
            Text(chip, style: kSailDim, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (card.warning.isNotEmpty)
            Text(card.warning,
                style: kSailDim.copyWith(color: SailColors.warn),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          SailHoloButton(
            key: const ValueKey('sail-opportunity-go'),
            dense: true,
            tapSound: true,
            icon: Icons.sailing_rounded,
            label: card.dest.isEmpty ? '출항 준비' : '바로 출항 준비',
            onPressed: () {
              if (card.dest.isNotEmpty) {
                c.planTo(card.dest);
              } else {
                c.openPanel(SailPanel.voyage);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _PortTitle extends StatelessWidget {
  const _PortTitle({required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final p = sailPort(c.portId);
    final docked = c.engine.shipsAt(p.id).length;
    final post = c.state.posts.contains(p.id);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: SailGlass(
        padding: const EdgeInsets.all(10),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SailFlag(p.id, width: 40),
          const SizedBox(width: 8),
          Flexible(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(p.name, key: const ValueKey('sail-port-name'), style: kSailTitle.copyWith(fontSize: 20)),
              Text('${p.country} · ${p.landmark}', style: kSailDim, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(post ? '상관 운영 중 · 정박 $docked척' : '상관 없음 · 정박 $docked척', style: kSailDim.copyWith(color: post ? SailColors.good : SailColors.warn)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    Widget b(SailPanel p, IconData i, String t) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: _RailButton(key: ValueKey('sail-rail-${p.name}'), icon: i, label: t, onPressed: () => c.openPanel(p)),
        );
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        b(SailPanel.market, Icons.storefront_rounded, '시장'),
        b(SailPanel.voyage, Icons.sailing_rounded, '출항'),
        b(SailPanel.fleet, Icons.directions_boat_filled_rounded, '선단'),
        b(SailPanel.tavern, Icons.local_bar_rounded, '선술집'),
        b(SailPanel.info, Icons.info_outline_rounded, '정보'),
      ]),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final now = c.now();
    final e = c.engine;
    final news = e.newsAt(now);
    final tip = news?.headline ??
        (e.activeVoyages.isEmpty
            ? '시장에서 싸게 사서 출항해 봐요. 정산서의 순이익을 먼저 계산하면 신뢰도 보너스가 있어요!'
            : '배가 바다 위에 있어요. 도착하면 알려 줄게요.');
    return Row(children: [
      const SailHorong(size: 52),
      const SizedBox(width: 6),
      Expanded(
        flex: 5,
        child: SailGlass(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(tip, key: const ValueKey('sail-ticker'), style: kSailBody.copyWith(fontSize: 12.5), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
      if (e.activeVoyages.isNotEmpty) ...[
        const SizedBox(width: 6),
        Expanded(
          flex: 4,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final v in e.activeVoyages)
                Builder(builder: (context) {
                  final view = e.view(v, now);
                  return GestureDetector(
                    key: ValueKey('sail-chip-${v.id}'),
                    onTap: () => c.setView(SailView.map),
                    child: Container(
                      width: 150,
                      margin: const EdgeInsets.only(right: 6),
                      child: SailGlass(
                        glow: sailWeatherColor(view.weather),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Row(children: [
                            Icon(sailWeatherIcon(view.weather), size: 14, color: sailWeatherColor(view.weather)),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text('${sailPort(v.dest).name}행 ${sailDuration(view.remainingMs)}',
                                  style: kSailDim.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ]),
                          const SizedBox(height: 3),
                          LinearProgressIndicator(value: view.progress, color: SailColors.holo, backgroundColor: SailColors.holoDim),
                        ]),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    ]);
  }
}

/// 오른쪽 메뉴 버튼: 밝은 배경 위에서도 또렷하게 보이도록 짙은 네이비 스크림(알파 0.64) + 선명한 테두리.
class _RailButton extends StatelessWidget {
  const _RailButton({super.key, required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// 짙은 네이비 반투명 바탕(알파 0.64).
  static const Color scrim = Color(0xA3061224);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          SailSoundScope.maybeOf(context)?.play(SailSfx.tap);
          onPressed();
        },
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            color: scrim,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SailColors.holo, width: 1.6),
            boxShadow: const [BoxShadow(color: Color(0x99000814), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 22, color: SailColors.holo),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  shadows: [Shadow(color: Color(0xCC000814), blurRadius: 3)],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
