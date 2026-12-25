/// 오른쪽 글래스 패널들: 시장(거래·흥정) · 출항 계획(경로·화물·인력·정산서) · 선단/조선소 · 선술집 · 항구 정보.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/sail_core.dart';
import '../domain/sail_crew_dialogue.dart';
import 'sail_crew_line.dart';
import '../domain/sail_corp.dart';
import '../domain/sail_departure_guidance.dart';
import '../domain/sail_contribution.dart';
import '../domain/sail_engine.dart';
import '../domain/sail_fatigue.dart';
import '../domain/sail_models.dart';
import '../domain/sail_types.dart';
import '../domain/sail_voyage_sim.dart';
import '../domain/sail_voyage_progress.dart';
import '../domain/sail_world.dart';
import 'sail_art.dart';
import 'sail_controller.dart';
import 'sail_corp_ui.dart';
import 'sail_dialogs.dart';
import 'sail_sound_ui.dart';
import 'sail_info_button.dart';
import 'sail_role_panel.dart';
import 'sail_theme.dart';

/// 패널 틀(제목 + 닫기 + 스크롤 본문).
class SailPanelFrame extends StatelessWidget {
  const SailPanelFrame({super.key, required this.title, required this.icon, required this.onClose, required this.children, this.footer});
  final String title;
  final IconData icon;
  final VoidCallback onClose;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SailGlass(
      color: SailColors.glassDeep,
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(icon, color: SailColors.holo, size: 20),
            const SizedBox(width: 6),
            Expanded(child: Text(title, style: kSailTitle, maxLines: 1, overflow: TextOverflow.ellipsis)),
            IconButton(
              key: const ValueKey('sail-panel-close'),
              tooltip: '닫기',
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded, color: SailColors.textDim),
            ),
          ]),
          Expanded(
            child: sailFadeBottom(ListView(padding: const EdgeInsets.only(right: 6, bottom: 18), children: children)),
          ),
          if (footer != null) Padding(padding: const EdgeInsets.only(top: 6, right: 6), child: footer),
        ],
      ),
    );
  }
}

class SailStepper extends StatelessWidget {
  const SailStepper({super.key, required this.label, required this.value, required this.min, required this.max, required this.onChanged, this.step = 1, this.keyName, this.hint, this.leading});
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;
  final String? keyName;
  final String? hint;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, int delta, String k) => IconButton(
          key: keyName == null ? null : ValueKey('$keyName-$k'),
          visualDensity: VisualDensity.compact,
          onPressed: (value + delta < min || value + delta > max) && !(delta.abs() > 1 && value != (delta > 0 ? max : min))
              ? null
              : () => onChanged((value + delta).clamp(min, max)),
          icon: Icon(i, size: 18, color: SailColors.holo),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 7),
        ],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: kSailBody),
            if (hint != null) Text(hint!, style: kSailDim.copyWith(fontSize: 11)),
          ]),
        ),
        if (step > 1) btn(Icons.keyboard_double_arrow_left_rounded, -step, 'mm'),
        btn(Icons.remove_rounded, -1, 'm'),
        SizedBox(width: 34, child: Text('$value', textAlign: TextAlign.center, style: kSailBody.copyWith(fontWeight: FontWeight.w900))),
        btn(Icons.add_rounded, 1, 'p'),
        if (step > 1) btn(Icons.keyboard_double_arrow_right_rounded, step, 'pp'),
      ]),
    );
  }
}

void _toast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
}

// ───────────────────────── 시장 ─────────────────────────

class SailMarketPanel extends StatefulWidget {
  const SailMarketPanel({super.key, required this.c});
  final SailController c;

  @override
  State<SailMarketPanel> createState() => _SailMarketPanelState();
}

class _SailMarketPanelState extends State<SailMarketPanel> {
  int qty = 5;
  bool useCompass = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final e = c.engine;
    final now = c.now();
    final port = c.portId;
    final post = c.state.posts.contains(port);
    final h = c.state.haggle;
    final pending = e.pendingDiscount(port, now);
    final lock = c.state.haggleLocks[port];
    final haggleUnlocked = e.variableUnlocked(SailVariable.haggle);
    final locked = !haggleUnlocked || (lock != null && lock > e.dayAt(now));
    return SailPanelFrame(
      title: '${sailPort(port).name} 시장',
      icon: Icons.storefront_rounded,
      onClose: () => c.openPanel(SailPanel.none),
      children: [
        if (!post)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('아직 이 항구에 상관이 없어요. 배나 카라반이 한 번 도착하면 거래할 수 있어요.', style: kSailBody),
          ),
        if (post) ...[
          // 흥정
          SailGlass(
            glow: SailColors.gold.withValues(alpha: 0.6),
            padding: const EdgeInsets.all(8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Text(haggleUnlocked ? '흥정하기 · 신뢰도 ${e.trustScoreOf(port)}' : '흥정하기 · Lv2부터', style: kSailBody.copyWith(fontWeight: FontWeight.w800)),
                ),
                const SailInfoButton(
                  key: ValueKey('sail-info-haggle'),
                  title: '흥정',
                  lines: [
                    '성공하면 다음 거래 한 번을 깎아 줘요(살 때 할인, 팔 때 웃돈).',
                    '5%는 언제나, 10%는 신뢰도 30 이상, 15%는 신뢰도 60 이상이어야 시도할 수 있어요.',
                    '신뢰도가 높을수록 성공 확률이 올라가요. 거절당하면 신뢰도 −3, 그 항구는 하루 동안 흥정할 수 없어요.',
                    '행운의 나침반을 쓰면 다음 흥정 성공률이 +20%p 올라가요(흥정할 때 1개 써요).',
                  ],
                ),
              ]),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final tier in const [5, 10, 15])
                  SailHoloButton(
                    key: ValueKey('sail-haggle-$tier'),
                    dense: true,
                    color: SailColors.gold,
                    label: '$tier% (성공 ${(e.haggleChance(port, tier, bonus: useCompass ? kSailCompassBonus : 0) * 100).round()}%)',
                    onPressed: locked || pending > 0
                        ? null
                        : () async {
                            if (useCompass) {
                              await c.haggleWith(tier, compass: true);
                              if (mounted) setState(() => useCompass = false);
                            } else {
                              setState(() => c.haggle(tier));
                            }
                          },
                  ),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                SailItemChip(
                  key: const ValueKey('sail-item-compass'),
                  kind: SailItemKind.compass,
                  count: c.itemCounts[SailItemKind.compass] ?? 0,
                  selected: useCompass,
                  onChanged: (v) => setState(() => useCompass = v),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(useCompass ? '다음 흥정 성공률 +20%p (흥정할 때 1개 써요)' : '항해 전용 아이템', style: kSailDim)),
              ]),
              if (pending > 0) Text('흥정 성공! 다음 거래에 $pending%가 적용돼요.', style: kSailBody.copyWith(color: SailColors.good)),
              if (!haggleUnlocked) Text(e.lockedMessage(SailVariable.haggle), style: kSailBody.copyWith(color: SailColors.warn)),
              if (haggleUnlocked && locked) Text(h.portId == port && h.message.isNotEmpty ? h.message : '오늘은 흥정할 수 없어요.', style: kSailBody.copyWith(color: SailColors.danger)),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            const Text('수량', style: kSailBody),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(spacing: 6, children: [
                for (final q in const [1, 5, 10, 20])
                  ChoiceChip(
                    key: ValueKey('sail-qty-$q'),
                    label: Text('$q상자'),
                    selected: qty == q,
                    onSelected: (_) => setState(() => qty = q),
                  ),
              ]),
            ),
          ]),
          const SizedBox(height: 4),
        ],
        for (final q in e.quotes(port, now)) _row(context, q, post),
      ],
    );
  }

  Widget _row(BuildContext context, SailQuote q, bool post) {
    final c = widget.c;
    final lot = c.state.lot(c.portId, q.goodId);
    final role = switch (q.role) {
      SailGoodRole.producer => ('특산', SailColors.good),
      SailGoodRole.consumer => ('수요', SailColors.gold),
      SailGoodRole.neutral => ('보통', SailColors.textDim),
    };
    final season = q.parts?.season ?? 1.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0x2243E0FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SailColors.holoDim),
      ),
      child: Row(children: [
        SailGoodBadge(q.goodId, size: 32),
        const SizedBox(width: 6),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(sailGood(q.goodId).name, style: kSailBody.copyWith(fontWeight: FontWeight.w800)),
              SailChip(role.$1, color: role.$2),
              if (season != 1.0)
                SailChip(season > 1 ? '계절 ▲${((season - 1) * 100).round()}%' : '계절 ▼${((1 - season) * 100).round()}%',
                    color: season > 1 ? SailColors.danger : SailColors.good),
              if ((q.parts?.conflict ?? 1.0) != 1.0)
                SailChip(q.parts!.conflict > 1 ? '분쟁 ▲${((q.parts!.conflict - 1) * 100).round()}%' : '분쟁 ▼${((1 - q.parts!.conflict) * 100).round()}%',
                    color: q.parts!.conflict > 1 ? SailColors.danger : SailColors.good),
              if (q.parts != null)
                SailCurveButton(key: ValueKey('sail-curve-${q.goodId}'), onTap: () => showSailCurveDialog(context, c, q.goodId)),
            ]),
            Text(q.buy == null ? '시세 모름' : '사기 ${sailFmt(q.buy!)} · 팔기 ${sailFmt(q.sell!)}두캇', style: kSailBody.copyWith(color: SailColors.gold)),
            Text(lot.qty > 0 ? '창고 ${lot.qty}상자 · 총원가 ${sailFmt(lot.avgCost)}' : '창고 비어 있음', style: kSailDim),
            if (q.sellLow != null)
              Text('바이올렛 예상 판매가 ${sailFmt(q.sellLow!)}~${sailFmt(q.sellHigh!)}두캇', style: kSailDim),
            if (q.infoNote.isNotEmpty) Text(q.infoNote, style: kSailDim),
          ]),
        ),
        if (post)
          Column(mainAxisSize: MainAxisSize.min, children: [
            SailHoloButton(
              key: ValueKey('sail-buy-${q.goodId}'),
              dense: true,
              label: '사기',
              onPressed: () {
                final r = c.buy(q.goodId, qty);
                if (!r.ok) _toast(context, r.message);
                setState(() {});
              },
            ),
            const SizedBox(height: 4),
            SailHoloButton(
              key: ValueKey('sail-sell-${q.goodId}'),
              dense: true,
              color: SailColors.gold,
              label: '팔기',
              onPressed: lot.qty == 0
                  ? null
                  : () async {
                      await showSailSellDialog(context, c, q.goodId, math.min(qty, lot.qty));
                      if (mounted) setState(() {});
                    },
            ),
          ]),
      ]),
    );
  }
}

// ───────────────────────── 출항 계획 ─────────────────────────

class SailVoyagePanel extends StatefulWidget {
  const SailVoyagePanel({super.key, required this.c});
  final SailController c;

  @override
  State<SailVoyagePanel> createState() => _SailVoyagePanelState();
}

class _SailVoyagePanelState extends State<SailVoyagePanel> {
  late String dest;
  String? routeId;
  String? shipId;
  final Map<String, int> cargo = {};
  int sailors = 0, navigators = 0, guards = 0, margin = 1;
  bool autoSell = true;
  bool insured = false;

  Set<SailItemKind> useItems = {};

  SailController get c => widget.c;

  @override
  void initState() {
    super.initState();
    final n = sailNeighbors(c.portId);
    dest = c.plannedDest != null && n.contains(c.plannedDest) ? c.plannedDest! : n.first;
    final ships = c.engine.shipsAt(c.portId);
    shipId = ships.isEmpty ? null : ships.first.id;
    _pickRoute();
    _resetCrew();
  }

  void _pickRoute() {
    final opts = sailRoutesBetween(c.portId, dest);
    final usable = opts.where((r) => r.kind == SailRouteKind.land || shipId != null).toList();
    routeId = (usable.isEmpty ? opts.first : usable.first).id;
  }

  bool get isLand => sailRoute(routeId!).kind == SailRouteKind.land;

  void _resetCrew() {
    final ship = c.engine.shipById(shipId);
    if (isLand || ship == null) {
      sailors = 0;
      guards = guards.clamp(0, kSailCaravanMaxGuards);
    } else {
      final t = sailShipType(ship.typeId);
      sailors = sailors.clamp(t.minCrew, t.maxCrew);
      guards = guards.clamp(0, t.maxGuards);
    }

  }

  SailPlan get plan => SailPlan(
        origin: c.portId,
        dest: dest,
        routeId: routeId!,
        shipId: isLand ? null : shipId,
        cargo: Map.of(cargo),
        crew: SailCrew(sailors: isLand ? 0 : sailors, navigators: navigators, guards: guards),
        marginDays: margin,
        autoSell: autoSell,
        items: useItems,
        insured: insured && c.engine.variableUnlocked(SailVariable.insurance),
      );

  void _changed(VoidCallback f) => setState(f);

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final from = c.portId;
    final ships = e.shipsAt(from);
    final t = e.transportFor(plan);
    final opts = e.routeOptions(from, dest, plan.crew, isLand ? null : shipId, now, items: useItems);
    final est = e.estimate(plan, now);
    final wh = c.state.warehouses[from] ?? const {};
    final pt = isLand ? SailTransport.caravanSpec : t;
    return SailPanelFrame(
      title: '출항 계획 · ${sailPort(from).name} → ${sailPort(dest).name}',
      icon: Icons.sailing_rounded,
      onClose: () => c.openPanel(SailPanel.none),
      footer: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final err in est.errors.take(2)) Text('• $err', style: kSailBody.copyWith(color: SailColors.danger, fontSize: 12.5)),
        SailHoloButton(
          key: const ValueKey('sail-launch'),
          color: SailColors.gold,
          icon: Icons.sailing_rounded,
          label: '출항! (출발 비용 ${sailFmt(est.prepaid)}두캇)',
          onPressed: est.ok
              ? () async {
                  final r = useItems.isEmpty
                      ? c.launch(plan, useEstimateQuiz: true)
                      : await c.launchWithItems(plan, useEstimateQuiz: true);
                  if (!r.ok && context.mounted) _toast(context, r.error ?? '출항할 수 없어요.');
                }
              : null,
        ),
      ]),
      children: [
        Text(
          '${e.levelProgressText} · 누적 거래 순이익 ${sailSigned(c.state.voyageProgress.net)}두캇',
          key: const ValueKey('sail-voyage-progress'),
          style: kSailDim,
        ),
        if (est.windNote.isNotEmpty)
          Text('바람: ${est.windNote}', style: kSailDim),
        if (est.governmentNote.isNotEmpty)
          Text('정부 세율·순찰: ${est.governmentNote}',
              key: const ValueKey('sail-estimate-government'),
              style: kSailDim.copyWith(color: SailColors.warn)),
        if (est.tutorialMinutes != null)
          Text('첫 왕복 튜토리얼: 현실 약 ${est.tutorialMinutes}분으로 압축돼요. 이후 항해는 비동기 시간이에요.',
              style: kSailDim.copyWith(color: SailColors.gold)),
        for (final contrib in est.contributions)
          Text(contrib.displayText, style: kSailDim),
        if (e.variableUnlocked(SailVariable.fatigue))
          for (final id in c.state.hiredCompanions)
            if ((c.state.companionFatigue[id] ?? 0) >= 50)
              Text(sailFatigueAdvice(sailCompanionName(id), c.state.companionFatigue[id]!),
                  style: kSailDim.copyWith(color: SailColors.warn)),
        SailCrewLine(
          compact: true,
          beat: sailCrewBeat(
            c.state.voyageProgress.level2Unlocked
                ? (plan.crates == 0 ? SailCrewCue.routeCompare : SailCrewCue.cargoSpace)
                : SailCrewCue.costsCompare,
            encounter: sailNeighbors(from).indexOf(dest) + 1,
          ),
        ),
        const Text('① 목적지', style: kSailDim),
        Wrap(spacing: 6, runSpacing: 4, children: [
          for (final n in sailNeighbors(from))
            ChoiceChip(
              key: ValueKey('sail-dest-$n'),
              avatar: SailFlag(n, width: 18),
              showCheckmark: false,
              label: Text(sailPort(n).name),
              selected: dest == n,
              onSelected: (_) => _changed(() {
                dest = n;
                _pickRoute();
                _resetCrew();
              }),
            ),
        ]),
        const SizedBox(height: 8),
        const Text('② 배', style: kSailDim),
        if (isLand)
          const Text('육로는 낙타 대상(카라반)을 빌려요. 배는 필요 없어요.', style: kSailBody)
        else if (ships.isEmpty)
          const Text('이 항구에 정박한 배가 없어요.', style: kSailBody)
        else
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final s in ships)
              ChoiceChip(
                key: ValueKey('sail-ship-pick-${s.id}'),
                avatar: SailShipGlyph(typeId: s.typeId, size: 24),
                showCheckmark: false,
                label: Text('${s.name} · ${sailShipType(s.typeId).capacity}상자'),
                selected: shipId == s.id,
                onSelected: (_) => _changed(() {
                  shipId = s.id;
                  _resetCrew();
                }),
              ),
          ]),
        const SizedBox(height: 8),
        const Text('③ 경로', style: kSailDim),
        for (final o in opts) _routeCard(o),
        const SizedBox(height: 8),
        Text('④ 화물 (${plan.crates} / ${pt.caravan ? '제한 없음' : '${pt.capacity}상자'})', style: kSailDim),
        if (wh.values.every((l) => l.qty == 0))
          const Text('창고가 비어 있어요. 시장에서 먼저 물건을 사요(빈 배로 옮기기만 할 수도 있어요).', style: kSailBody),
        for (final entry in wh.entries)
          if (entry.value.qty > 0)
            SailStepper(
              keyName: 'sail-cargo-${entry.key}',
              label: '${sailGood(entry.key).name} (창고 ${entry.value.qty})',
              value: cargo[entry.key] ?? 0,
              min: 0,
              max: entry.value.qty,
              step: 10,
              onChanged: (v) => _changed(() => cargo[entry.key] = v),
            ),
        const SizedBox(height: 8),
        const Text('⑤ 인원', style: kSailDim),
        if (!isLand && shipId != null)
          SailStepper(
            keyName: 'sail-crew-sailors',
            label: '선원 (최소 ${pt.minCrew}명)',
            hint: '고용 ${kSailSailor.hireFee}두캇 · 하루 임금 ${kSailSailor.wagePerDay}두캇',
            leading: const SailCrewPortrait('sailor', semanticLabel: '선원 대표 초상화'),
            value: sailors,
            min: pt.minCrew,
            max: pt.maxCrew,
            onChanged: (v) => _changed(() => sailors = v),
          ),
        SailStepper(
          keyName: 'sail-crew-nav',
          label: isLand ? '길잡이' : '항해사',
          hint: '고용 ${kSailNavigator.hireFee}두캇 · 하루 임금 ${kSailNavigator.wagePerDay}두캇',
          leading: const SailCrewPortrait('navigator', size: 44, semanticLabel: '항해사 대표 초상화'),
          value: navigators,
          min: 0,
          max: kSailMaxNavigators,
          onChanged: (v) => _changed(() => navigators = v),
        ),
        SailStepper(
          keyName: 'sail-crew-guard',
          label: '호위병',
          hint: '고용 ${kSailGuard.hireFee}두캇 · 하루 임금 ${kSailGuard.wagePerDay}두캇',
          leading: const SailCrewPortrait('guard', size: 44, semanticLabel: '호위병 대표 초상화'),
          value: guards,
          min: 0,
          max: pt.maxGuards,
          onChanged: (v) => _changed(() => guards = v),
        ),
        const SizedBox(height: 8),
        SailAdvisorSection(
          c: c,
          plan: plan,
          est: est,
          items: useItems,
          onItems: (s) => _changed(() => useItems = s),
          onApplyAdvice: (d, r) => _changed(() {
            dest = d;
            routeId = r;
            if (sailRoute(r).kind == SailRouteKind.sea && shipId == null) {
              final ships = c.engine.shipsAt(c.portId);
              shipId = ships.isEmpty ? null : ships.first.id;
            }
            _resetCrew();
          }),
        ),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: const ValueKey('sail-advanced'),
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            iconColor: SailColors.holo,
            collapsedIconColor: SailColors.holo,
            title: const Text('고급 설정', style: TextStyle(color: SailColors.holo, fontSize: 13, fontWeight: FontWeight.w800)),
            subtitle: Text('보급품 여유 $margin일 · 도착하면 ${autoSell ? '바로 팔기' : '창고에 넣기'}', style: kSailDim),
            children: [
              SailStepper(
                keyName: 'sail-margin',
                label: '보급품 여유 일수',
                hint: '날씨가 나빠 늦어지면 모자란 보급품을 2배 값에 사야 해요.',
                value: margin,
                min: 0,
                max: 3,
                onChanged: (v) => _changed(() => margin = v),
              ),
              SwitchListTile(
                key: const ValueKey('sail-autosell'),
                contentPadding: EdgeInsets.zero,
                activeThumbColor: SailColors.holo,
                activeTrackColor: SailColors.holoDim,
                title: const Text('도착하면 바로 팔기(위탁 판매)', style: kSailBody),
                subtitle: const Text('끄면 화물을 도착 항구 창고에 넣고, 운송비가 원가에 더해져요.', style: kSailDim),
                value: autoSell,
                onChanged: (v) => _changed(() => autoSell = v),
              ),
              SwitchListTile(
                key: const ValueKey('sail-insurance'),
                contentPadding: EdgeInsets.zero,
                activeThumbColor: SailColors.holo,
                activeTrackColor: SailColors.holoDim,
                title: const Text('화물 보험 가입', style: kSailBody),
                subtitle: Text(
                  e.variableUnlocked(SailVariable.insurance)
                      ? '보험료는 화물 가치의 5.5%예요. 해적·산적 습격과 폭풍으로 잃은 화물의 65%를 보상해요. 관세·세금·가격 하락은 보상하지 않아요.${est.insurancePremium > 0 ? ' 이번 보험료 ${sailFmt(est.insurancePremium)}두캇.' : ''}'
                      : e.lockedMessage(SailVariable.insurance),
                  style: kSailDim,
                ),
                value: insured && e.variableUnlocked(SailVariable.insurance),
                onChanged: e.variableUnlocked(SailVariable.insurance)
                    ? (v) => _changed(() => insured = v)
                    : null,
              ),
              const Text('해적 조우 자동전투 태도', style: kSailBody),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 4, children: [
                for (final mode in SailAutoBattleMode.values)
                  GestureDetector(
                    key: ValueKey('sail-auto-mode-${mode.name}'),
                    onTap: () => c.setAutoBattleMode(mode),
                    child: SailChip(mode.label,
                        color: c.state.autoBattleMode == mode
                            ? SailColors.holo
                            : SailColors.textDim),
                  ),
              ]),
              Text(
                'Lv2 약한 해적부터 탐지·도주·전투 선택이 열려요. ${c.state.autoBattleMode.description}',
                style: kSailDim,
              ),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('선원·항해사·호위병 수수료와 하루 임금은 경로 「세부 정보」에서 볼 수 있어요.', style: kSailDim),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          sailDepartureChecklist(
            autoSell: autoSell,
            crates: plan.crates,
            prices: sailDeparturePrices(e, plan, now),
          ),
          key: const ValueKey('sail-departure-guidance'),
          style: kSailDim,
        ),
        const SizedBox(height: 4),
        SailGlass(
          padding: const EdgeInsets.all(8),
          glow: SailColors.gold.withValues(alpha: 0.5),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('출발할 때 드는 돈', style: kSailDim),
                Text('${sailFmt(est.prepaid)}두캇',
                    key: const ValueKey('sail-prepaid'),
                    style: kSailTitle.copyWith(color: SailColors.gold)),
                if (est.freeDeparturesRemaining > 0)
                  Text('첫 출항 지원 · ${est.freeDeparturesRemaining}회 남음', style: kSailDim),
              ]),
            ),
            SailHoloButton(
              key: const ValueKey('sail-estimate-open'),
              dense: true,
              icon: Icons.receipt_long_rounded,
              label: '예상 정산서',
              onPressed: () => _openEstimate(),
            ),
          ]),
        ),
      ],
    );
  }

  Future<void> _openEstimate() async {
    // Freeze the displayed card for this dialog: an hourly quote change must
    // not alter the question or permit a new selection after seeing the answer.
    final now = c.now();
    final snapshot = plan;
    final est = c.engine.estimate(snapshot, now);
    final quiz = est.revenueKnown
        ? c.engine.quizChoices(est)
        : const <SailQuizChoice>[];
    final assisted = c.engine.advisorActive(SailAdvisor.accountant, now);
    final rewards = c.engine.variableUnlocked(SailVariable.trust);
    final prices = sailDeparturePrices(c.engine, snapshot, now);
    if (assisted) await c.recordEstimateAnswer(est, null);
    if (!mounted) return;
    showSailDialog<void>(context, builder: (_) {
      return StatefulBuilder(builder: (ctx, setD) {
        final answer = c.estimateAnswer(est);
        final picked = quiz.indexWhere((q) => q.value == answer?.value);
        final finished = c.estimateAnswered(est);
        return SailEstimateDialog(
          est: est,
          quiz: quiz,
          quizPick: picked < 0 ? null : picked,
          reveal: finished,
          trustReward: rewards,
          advisorAssisted: assisted,
          autoSell: snapshot.autoSell,
          plannedCrates: snapshot.crates,
          prices: prices,
          onPick: (i) async {
            if (finished || assisted) return;
            await c.recordEstimateAnswer(est, quiz[i]);
            if (ctx.mounted) setD(() {});
          },
          onSkip: () async {
            if (finished) return;
            await c.recordEstimateAnswer(est, null);
            if (ctx.mounted) setD(() {});
          },
        );
      });
    });
  }

  /// 경로 카드(기본): 이름 · 한 줄 요약(예상 시간·위험 배지) · 「세부 정보」 버튼.
  Widget _routeCard(SailRouteOption o) {
    final selected = o.route.id == routeId;
    final r = o.route;
    final risk = o.riskLevel;
    return GestureDetector(
      key: ValueKey('sail-route-${r.id}'),
      onTap: o.usable
          ? () => _changed(() {
                routeId = r.id;
                _resetCrew();
              })
          : null,
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0x3343E0FF) : const Color(0x1143E0FF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? SailColors.holo : SailColors.holoDim, width: selected ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(r.kind == SailRouteKind.sea ? Icons.sailing_rounded : Icons.landscape_rounded, color: SailColors.gold, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text('${r.kind == SailRouteKind.sea ? '해로' : '육로'} · ${r.name}',
                  style: kSailBody.copyWith(fontWeight: FontWeight.w800), maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(
              child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.schedule_rounded, size: 14, color: SailColors.textDim),
                  const SizedBox(width: 3),
                  Text('${o.baseDays.toStringAsFixed(1)}일', style: kSailBody.copyWith(fontSize: 12.5)),
                ]),
                SailChip('위험 ${risk.label}', color: sailRiskColor(risk), icon: Icons.warning_amber_rounded),
                if (o.windLabel.isNotEmpty)
                  SailChip(o.windLabel, color: SailColors.holo, icon: Icons.air_rounded),
                if (o.conflictNote.isNotEmpty)
                  SailChip(o.detour ? '분쟁 우회' : '분쟁 인근', color: o.detour ? SailColors.holo : SailColors.danger, icon: Icons.local_fire_department_rounded),
                if (o.governmentNote.isNotEmpty)
                  SailChip(
                      o.pirateActivityMul > 1
                          ? '순찰 약화 · 해적 증가'
                          : '정부 순찰 · 세율',
                      color: o.pirateActivityMul > 1
                          ? SailColors.danger
                          : SailColors.holo,
                      icon: Icons.shield_outlined),
              ]),
            ),
            SailHoloButton(
              key: ValueKey('sail-route-detail-${r.id}'),
              dense: true,
              icon: Icons.info_outline_rounded,
              label: '세부 정보',
              onPressed: () {
                final alt = SailPlan(
                  origin: plan.origin,
                  dest: plan.dest,
                  routeId: r.id,
                  shipId: r.kind == SailRouteKind.land ? null : shipId,
                  cargo: plan.cargo,
                  crew: plan.crew,
                  marginDays: plan.marginDays,
                  autoSell: plan.autoSell,
                );
                showSailRouteDetail(
                  context,
                  c: c,
                  option: o,
                  estimate: c.engine.estimate(alt, c.now()),
                  selected: selected,
                  onSelect: () => _changed(() {
                    routeId = r.id;
                    _resetCrew();
                  }),
                );
              },
            ),
          ]),
          if (!o.usable) Text(o.reason, style: kSailBody.copyWith(color: SailColors.danger, fontSize: 12)),
        ]),
      ),
    );
  }
}

Widget sailLedgerBox(SailLedger l, {required bool showTotal}) {
  Widget line(SailLedgerLine x, Color col) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(x.label, style: kSailBody.copyWith(fontSize: 12.5)),
              if (x.formula.isNotEmpty) Text(x.formula, style: kSailDim.copyWith(fontSize: 11)),
            ]),
          ),
          Text('${sailFmt(x.amount)}두캇', style: kSailBody.copyWith(color: col, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
      );
  return Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0x22FFFFFF),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: SailColors.parchment.withValues(alpha: 0.5)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('비용 목록', style: kSailDim.copyWith(color: SailColors.danger)),
      for (final x in l.costs) line(x, SailColors.danger),
      const Divider(color: SailColors.holoDim, height: 10),
      Text('수익 목록', style: kSailDim.copyWith(color: SailColors.good)),
      if (l.revenues.isEmpty) const Text('-', style: kSailDim),
      for (final x in l.revenues) line(x, SailColors.good),
      if (showTotal) ...[
        const Divider(color: SailColors.holoDim, height: 10),
        Row(children: [
          const Expanded(child: Text('순이익 = 수입 − 비용', style: kSailBody)),
          Text('${l.net >= 0 ? '+' : ''}${sailFmt(l.net)}두캇',
              key: const ValueKey('sail-ledger-net'),
              style: kSailTitle.copyWith(color: l.net >= 0 ? SailColors.good : SailColors.danger)),
        ]),
      ],
    ]),
  );
}

/// 정산서(도착 뒤): 실제 비용·수익과 출발 전 예상 비교.
Widget sailLedgerView(SailLedger l, {bool showTotal = true}) => sailLedgerBox(l, showTotal: showTotal);

// ───────────────────────── 선단·조선소 ─────────────────────────

class SailFleetPanel extends StatelessWidget {
  const SailFleetPanel({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final post = c.state.posts.contains(c.portId);
    final history = e.settledVoyages.reversed.take(6).toList();
    return SailPanelFrame(
      title: '선단 · ${sailPort(c.portId).name} 조선소',
      icon: Icons.directions_boat_filled_rounded,
      onClose: () => c.openPanel(SailPanel.none),
      children: [
        Text('내 선단 ${c.state.ships.length} / $kSailMaxShips척', style: kSailDim),
        for (final s in c.state.ships) _shipRow(context, s, now),
        for (final v in e.activeVoyages.where((v) => v.isCaravan)) _caravanRow(v, now),
        const SizedBox(height: 10),
        Text(post ? '조선소에서 배 사기${SailEngine.shipyardMul(c.portId) < 1 ? ' (베네치아 조선소 10% 할인!)' : ''}' : '상관이 있는 항구에서만 배를 살 수 있어요.', style: kSailDim),
        if (c.state.ships.isNotEmpty && !e.variableUnlocked(SailVariable.multipleShips))
          Text(e.lockedMessage(SailVariable.multipleShips), style: kSailDim.copyWith(color: SailColors.warn)),
        if (post)
          for (final t in kSailShipTypes.where((t) => t.id != 'sloop' || c.state.ships.isEmpty))
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0x1143E0FF), borderRadius: BorderRadius.circular(10), border: Border.all(color: SailColors.holoDim)),
              child: Row(children: [
                SailShipGlyph(typeId: t.id, size: 54),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${t.name} · ${sailFmt(e.shipPriceAt(c.portId, t.id))}두캇', style: kSailBody.copyWith(fontWeight: FontWeight.w800)),
                    Text('적재 ${t.capacity}상자 · 선원 ${t.minCrew}~${t.maxCrew}명 · 속도 ×${t.speed} · 운항비 하루 ${t.upkeep} · 방어 ${t.defense} · 호위병 최대 ${t.maxGuards}',
                        style: kSailDim),
                  ]),
                ),
                SailHoloButton(
                  key: ValueKey('sail-buyship-${t.id}'),
                  dense: true,
                  color: SailColors.gold,
                  label: '사기',
                  onPressed: c.state.ships.isNotEmpty &&
                          !e.variableUnlocked(SailVariable.multipleShips)
                      ? null
                      : () {
                          final r = c.buyShip(t.id);
                          _toast(context, r.message);
                        },
                ),
              ]),
            ),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text('최근 정산서', style: kSailDim),
          for (final v in history)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              onTap: () {
                c.openSettlement = v.settlement;
                c.openPanel(SailPanel.none);
              },
              leading: Icon(v.isCaravan ? Icons.landscape_rounded : Icons.sailing_rounded, color: SailColors.gold),
              title: Text('${sailPort(v.origin).name} → ${sailPort(v.dest).name}', style: kSailBody),
              trailing: Text(v.settlement!.autoSold ? '${v.settlement!.net >= 0 ? '+' : ''}${sailFmt(v.settlement!.net)}' : '창고',
                  style: kSailBody.copyWith(color: v.settlement!.net >= 0 ? SailColors.good : SailColors.danger)),
            ),
        ],
      ],
    );
  }

  Widget _shipRow(BuildContext context, SailShip s, int now) {
    final e = c.engine;
    final t = sailShipType(s.typeId);
    SailVoyage? v;
    for (final x in e.activeVoyages) {
      if (x.shipId == s.id) v = x;
    }
    final view = v == null ? null : e.view(v, now);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0x1143E0FF), borderRadius: BorderRadius.circular(10), border: Border.all(color: SailColors.holoDim)),
      child: Row(children: [
        SailShipGlyph(typeId: s.typeId, size: 48),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${s.name} · ${t.name}', style: kSailBody.copyWith(fontWeight: FontWeight.w800)),
            if (view == null) Text('${sailPort(s.portId!).name}에 정박 중', style: kSailDim),
            if (e.variableUnlocked(SailVariable.fatigue) &&
                (c.state.crewFatigue[s.id] ?? 0) > 0)
              Text('선원 피로도 ${c.state.crewFatigue[s.id]!.round()} · 정박·숙소 휴식으로 회복해요',
                  style: kSailDim.copyWith(color: SailColors.warn)),
            if (view != null) ...[
              Text('${sailPort(v!.origin).name} → ${sailPort(v.dest).name} · ${view.weather.label} · 남은 ${sailDuration(view.remainingMs)}', style: kSailDim),
              const SizedBox(height: 3),
              LinearProgressIndicator(value: view.progress, color: SailColors.holo, backgroundColor: SailColors.holoDim),
            ],
          ]),
        ),
        if (view == null && c.state.ships.length > 1)
          SailHoloButton(
            key: ValueKey('sail-sellship-${s.id}'),
            dense: true,
            color: SailColors.textDim,
            label: '팔기 ${sailFmt((t.price * kSailShipResale).round())}',
            onPressed: () => _toast(context, c.sellShip(s.id).message),
          ),
      ]),
    );
  }

  Widget _caravanRow(SailVoyage v, int now) {
    final view = c.engine.view(v, now);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0x11FFC857), borderRadius: BorderRadius.circular(10), border: Border.all(color: SailColors.gold)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('카라반 · ${sailPort(v.origin).name} → ${sailPort(v.dest).name} · ${view.weather.label} · 남은 ${sailDuration(view.remainingMs)}', style: kSailBody),
        LinearProgressIndicator(value: view.progress, color: SailColors.gold, backgroundColor: SailColors.holoDim),
      ]),
    );
  }
}

// ───────────────────────── 선술집 ─────────────────────────

class SailTavernPanel extends StatelessWidget {
  const SailTavernPanel({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final upcoming = e.projectNotices(now).take(4).toList();
    return SailPanelFrame(
      title: '${sailPort(c.portId).name} 선술집',
      icon: Icons.local_bar_rounded,
      onClose: () => c.openPanel(SailPanel.none),
      children: [
        Row(children: [
          const Expanded(child: Text('소문 사기 · 다른 항구 시세', style: kSailDim)),
          SailInfoButton(
            key: const ValueKey('sail-info-rumor'),
            title: '소문과 은행',
            lines: [
              '상관이 없는 항구의 시세를 알아봐요. 산 순간의 시세라서 시간이 지나면 달라질 수 있어요.',
              '소문 값은 ${SailEngine.rumorFee}두캇이에요. 바이올렛(정보 품질)을 고용하면 정보판단력 1점마다 1두캇씩 깎고, B등급부터 신선도·가격 범위를, A등급부터 뉴스 선행 확인을 해요.',
              '은행에서 ${sailFmt(SailEngine.loanUnit)}두캇을 빌리면 이자 ${SailEngine.loanInterestPct}%를 더해 갚아야 해요. 시즌 성적에서 빚은 빼고 계산해요.',
            ],
          ),
        ]),
        for (final p in kSailPorts.where((p) => !c.state.posts.contains(p.id)))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: SailFlag(p.id, width: 30),
            title: Text(p.name, style: kSailBody),
            subtitle: Text(
              c.state.rumors[p.id] == null
                  ? '소문 없음'
                  : e.variableUnlocked(SailVariable.rumorFreshness)
                      ? '${(e.dayAt(now) - c.state.rumors[p.id]!.day).floor()}일 전 소문${e.effectiveCrewPerks.violetInfoQuality > 0 ? ' · 바이올렛 정보 품질 ${(e.effectiveCrewPerks.violetInfoQuality * 100).round()}%' : ''}'
                      : '소문 있음 · 신선도는 Lv2부터',
              style: kSailDim,
            ),
            trailing: SailHoloButton(
              key: ValueKey('sail-rumor-${p.id}'),
              dense: true,
              label: '${e.rumorFeeNow}두캇',
              onPressed: () => _toast(context, c.buyRumor(p.id).message),
            ),
          ),
        if (e.violetNextNewsPreview(now) != null)
          Text('바이올렛 선행 확인: ${e.violetNextNewsPreview(now)!.headline}',
              style: kSailBody.copyWith(color: SailColors.holo)),
        if (e.violetConflictPreview(now) != null)
          Text('바이올렛 선행 확인: ${e.violetConflictPreview(now)!.headline}',
              style: kSailBody.copyWith(color: SailColors.warn)),
        const Divider(color: SailColors.holoDim),
        Text('은행 · 빚 ${sailFmt(c.state.debt)}두캇', style: kSailDim),
        if (!e.variableUnlocked(SailVariable.loan))
          Text(e.lockedMessage(SailVariable.loan), style: kSailDim.copyWith(color: SailColors.warn)),
        Text('${sailFmt(SailEngine.loanUnit)}두캇 대출 · 이자 ${SailEngine.loanInterestPct}% · 빚 한도 ${sailFmt(SailEngine.debtLimit)}두캇', style: kSailBody),
        Text(e.bankruptcyPolicyText, style: kSailDim),
        Text(e.serverRecordText, key: const ValueKey('sail-server-record'), style: kSailDim),
        const SizedBox(height: 4),
        Wrap(spacing: 6, children: [
          SailHoloButton(key: const ValueKey('sail-borrow'), dense: true, color: SailColors.warn, label: '빌리기', onPressed: e.variableUnlocked(SailVariable.loan) ? () => _toast(context, c.borrow().message) : null),
          SailHoloButton(key: const ValueKey('sail-repay'), dense: true, label: '갚기', onPressed: c.state.debt > 0 ? () => _toast(context, c.repay().message) : null),
        ]),
        const Divider(color: SailColors.holoDim),
        Text('숙소 휴식 · 피로도 회복', style: kSailDim),
        Text(
          e.variableUnlocked(SailVariable.fatigue)
              ? '쉬면 정상 성능으로 돌아와요. 오래 쉬어도 현금 보너스는 없어요.'
              : e.lockedMessage(SailVariable.fatigue),
          style: kSailBody,
        ),
        const SizedBox(height: 4),
        SailHoloButton(
          key: const ValueKey('sail-rest-lodging'),
          dense: true,
          icon: Icons.hotel_rounded,
          label: '숙소에서 쉬기',
          onPressed: e.variableUnlocked(SailVariable.fatigue) && e.activeVoyages.isEmpty
              ? () => _toast(context, c.restAtLodging().message)
              : null,
        ),
        if (c.sound != null) ...[
          const Divider(color: SailColors.holoDim),
          Text('소리', style: kSailDim.copyWith(color: SailColors.holo, fontWeight: FontWeight.w800)),
          SailSoundControls(sound: c.sound!),
        ],
        const Divider(color: SailColors.holoDim),
        SwitchListTile(
          key: const ValueKey('sail-daily'),
          contentPadding: EdgeInsets.zero,
          activeThumbColor: SailColors.holo,
          activeTrackColor: SailColors.holoDim,
          title: const Text('하루 1번 선단 보고 알림(저녁 8시)', style: kSailBody),
          value: c.state.dailyReport,
          onChanged: c.setDailyReport,
        ),
        Text(c.notifier.deliversToDevice ? '휴대폰 알림으로 보내요.' : '지금은 앱 안 알림함으로만 보여요(휴대폰 알림 연결 준비됨).', style: kSailDim),
        for (final n in upcoming)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text('• ${sailDuration(n.atMs - now)} 뒤 — ${n.title} ${n.body}', style: kSailBody.copyWith(fontSize: 12)),
          ),
        if (c.isDeveloper) ...[
          const Divider(color: SailColors.holoDim),
          const Text('개발자 도구', style: TextStyle(color: SailColors.danger, fontWeight: FontWeight.w900)),
          Wrap(spacing: 6, runSpacing: 6, children: [
            SailHoloButton(key: const ValueKey('sail-dev-fast'), dense: true, color: SailColors.danger, label: c.devFast ? '×60 끄기' : '시간 ×60', onPressed: c.devToggleFast),
            SailHoloButton(key: const ValueKey('sail-dev-arrive'), dense: true, color: SailColors.danger, label: '즉시 도착', onPressed: c.devArriveNext),
            SailHoloButton(key: const ValueKey('sail-dev-gold'), dense: true, color: SailColors.danger, label: '+1,000두캇', onPressed: c.devAddGold),
            SailHoloButton(key: const ValueKey('sail-dev-end'), dense: true, color: SailColors.danger, label: '시즌 끝내기', onPressed: c.devEndSeason),
          ]),
        ],
      ],
    );
  }
}

// ───────────────────────── 항구 정보 ─────────────────────────

class SailInfoPanel extends StatelessWidget {
  const SailInfoPanel({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final p = sailPort(c.portId);
    final season = e.seasonAt(now);
    final news = e.newsAt(now);
    final weather = sailWeatherAt(c.state.seed, sailPortRegion(p.id), e.dayAt(now).floor(),
        weatherRiskOn: e.variableUnlocked(SailVariable.weatherRisk),
        newsOn: e.variableUnlocked(SailVariable.news));
    return SailPanelFrame(
      title: '${p.name} 항구 정보',
      icon: Icons.info_outline_rounded,
      onClose: () => c.openPanel(SailPanel.none),
      children: [
        Row(children: [
          SailFlag(p.id, width: 52),
          const SizedBox(width: 10),
          Expanded(child: Text('${p.country} · ${p.landmark}\n입항세 배율 ×${p.taxMul}', style: kSailBody)),
        ]),
        const SizedBox(height: 6),
        Text(p.intro, style: kSailBody),
        const SizedBox(height: 6),
        Text(
          e.variableUnlocked(SailVariable.season)
              ? '지금 ${season.label} · 다음 계절까지 ${SailClock.daysToNextSeason(e.dayAt(now)).ceil()}일 · 앞바다 ${weather.label}'
              : '계절 시세·날씨 위험은 항해 Lv 2부터 열려요. 지금은 핵심 무역 판단에 집중해요.',
          style: kSailDim,
        ),
        Text(e.levelProgressText, style: kSailDim),
        const SizedBox(height: 8),
        SailRoleGateCard(c: c),
        if (news != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(news.headline, style: kSailBody.copyWith(color: SailColors.warn))),
        if (e.activeConflict(now) != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(e.activeConflict(now)!.headline, style: kSailBody.copyWith(color: SailColors.danger))),
        const SizedBox(height: 8),
        if (e.variableUnlocked(SailVariable.brand))
          SailBrandCard(c: c)
        else
          Text(e.lockedMessage(SailVariable.brand), style: kSailDim),
        const SizedBox(height: 8),
        Text(e.variableUnlocked(SailVariable.trust) ? '신뢰도 지도' : e.lockedMessage(SailVariable.trust),
            style: kSailDim),
        if (e.variableUnlocked(SailVariable.trust))
          for (final q in kSailPorts)
            Padding(
              padding: const EdgeInsets.only(top: 3),
            child: Row(children: [
              SailFlag(q.id, width: 22),
              const SizedBox(width: 6),
              SizedBox(width: 84, child: Text(q.name, style: kSailBody.copyWith(fontSize: 12.5), overflow: TextOverflow.ellipsis)),
              Expanded(
                child: LinearProgressIndicator(
                  value: e.trustScoreOf(q.id) / 100,
                  color: SailColors.gold,
                  backgroundColor: SailColors.holoDim,
                ),
              ),
              SizedBox(width: 48, child: Text('${e.trustScoreOf(q.id)}', textAlign: TextAlign.right, style: kSailBody.copyWith(fontSize: 12.5))),
            ]),
          ),
      ],
    );
  }
}
