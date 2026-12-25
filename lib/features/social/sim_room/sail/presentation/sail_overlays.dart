/// 연출 레이어: 사건 배너(FX 큐) · 도착 정산서 · 시즌 리포트.
///
/// [SailController.currentFx]가 바뀔 때마다 배너가 미끄러져 들어와요.
/// 나중에 WebP 연출(폭풍 컷인, 해적 깃발 등)을 붙일 때는 [SailFxBanner]의
/// `kind/severity/event.type`으로 분기하면 돼요.
library;

import 'package:flutter/material.dart';

import '../domain/sail_engine.dart';
import '../domain/sail_models.dart';
import '../domain/sail_world.dart';
import 'sail_art.dart';
import 'sail_controller.dart';
import 'sail_panels.dart';
import 'sail_practice_ranking_dialog.dart';
import 'sail_theme.dart';

Color sailSeverityColor(int s) => switch (s) {
      1 => SailColors.good,
      2 => SailColors.warn,
      3 => SailColors.danger,
      _ => SailColors.holo,
    };

class SailFxBanner extends StatelessWidget {
  const SailFxBanner({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final fx = c.currentFx;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      transitionBuilder: (child, a) => SlideTransition(
        position: Tween(begin: const Offset(0, -1.2), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
        child: FadeTransition(opacity: a, child: child),
      ),
      child: fx == null
          ? const SizedBox.shrink(key: ValueKey('sail-fx-none'))
          : GestureDetector(
              key: ValueKey('sail-fx-${identityHashCode(fx)}'),
              onTap: c.dismissFx,
              child: SailGlass(
                glow: sailSeverityColor(fx.severity),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _FxIcon(fx: fx),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      fx.voyage == null ? fx.text : '[${sailPort(fx.voyage!.origin).name}→${sailPort(fx.voyage!.dest).name}] ${fx.text}',
                      style: kSailBody.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (c.fxCount > 1) Padding(padding: const EdgeInsets.only(left: 6), child: SailChip('+${c.fxCount - 1}')),
                  const SizedBox(width: 4),
                  const Icon(Icons.check_rounded, size: 18, color: SailColors.textDim),
                ]),
              ),
            ),
    );
  }
}

/// 사건 아이콘: 위험할수록 크게 흔들려요(애니메이션 골격).
class _FxIcon extends StatefulWidget {
  const _FxIcon({required this.fx});
  final SailFx fx;

  @override
  State<_FxIcon> createState() => _FxIconState();
}

class _FxIconState extends State<_FxIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fx = widget.fx;
    final icon = switch (fx.kind) {
      SailFxKind.voyageEvent => sailEventIcon(fx.event!.type),
      SailFxKind.settlement => Icons.receipt_long_rounded,
      SailFxKind.haggle => Icons.handshake_rounded,
      SailFxKind.trade => Icons.inventory_2_rounded,
      SailFxKind.season => Icons.emoji_events_rounded,
      SailFxKind.info => Icons.info_outline_rounded,
    };
    final amp = fx.severity >= 3 ? 0.35 : (fx.severity == 2 ? 0.18 : 0.0);
    return AnimatedBuilder(
      animation: _a,
      builder: (_, child) {
        final t = _a.value;
        final shake = amp * (1 - t) * (t * 40).remainder(2 * 3.14159).clamp(-1.0, 1.0);
        return Transform.rotate(angle: shake, child: Transform.scale(scale: 0.7 + 0.3 * Curves.elasticOut.transform(t), child: child));
      },
      child: Icon(icon, color: sailSeverityColor(fx.severity), size: 26),
    );
  }
}

/// 도착 정산서(실제) + 출발 전 예상과 비교.
class SailSettlementSheet extends StatelessWidget {
  const SailSettlementSheet({super.key, required this.c, required this.s});
  final SailController c;
  final SailSettlement s;

  @override
  Widget build(BuildContext context) {
    SailVoyage? v;
    for (final x in c.state.voyages) {
      if (x.id == s.voyageId) v = x;
    }
    // Older saves only store the ledger. Revenue rows are one per known
    // cargo quote, so do not compare a partial estimate as a total forecast.
    final knownEstimate = v != null && v.autoSell &&
        v.cargo.isNotEmpty &&
        v.estimate.revenues.where((line) => line.key == 'sale').length ==
            v.cargo.values.where((qty) => qty > 0).length
        ? v.estimate
        : null;
    final est = knownEstimate?.net;
    return _Modal(
      keyName: 'sail-settlement',
      onClose: c.closeSettlement,
      title: v == null ? '정산서' : '정산서 · ${sailPort(v.origin).name} → ${sailPort(v.dest).name}',
      icon: Icons.receipt_long_rounded,
      children: [
        if (v != null)
          Text('항해 ${v.actualDays.toStringAsFixed(1)}일(계획 ${v.plannedDays}일) · ${v.isCaravan ? '카라반' : c.engine.shipById(v.shipId)?.name ?? '배'}', style: kSailDim),
        if (s.reasons.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text('무슨 일이 있었나요?', style: kSailDim),
          for (final r in s.reasons) Text('• $r', style: kSailBody.copyWith(color: SailColors.warn)),
        ],
        if (s.contributions.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text('동료 기여', style: kSailDim),
          for (final contrib in s.contributions)
            Text('• ${contrib.displayText}', style: kSailBody),
        ],
        if (s.battleOutcome.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text('전투 결과(무역 손익과 분리)', style: kSailDim),
          Text('• 결과: ${s.battleOutcome} · 선원은 모두 안전해요.', style: kSailBody),
          if (s.battleCargoLossValue > 0)
            Text('• 전투 화물 손실 가치: ${sailFmt(s.battleCargoLossValue)}두캇', style: kSailBody),
          if (s.surrenderValue > 0)
            Text('• 양도한 화물 가치: ${sailFmt(s.surrenderValue)}두캇 (보험 보상 대상이 아니에요)', style: kSailBody),
          if (s.negotiationPaid > 0)
            Text('• 협상금: ${sailFmt(s.negotiationPaid)}두캇 (보험 보상 대상이 아니에요)', style: kSailBody),
          if (s.bounty > 0)
            Text('• 현상금: +${sailFmt(s.bounty)}두캇', style: kSailBody),
          if (s.insurancePayout > 0)
            Text('• 보험 보상: +${sailFmt(s.insurancePayout)}두캇 (검증된 전투·폭풍 손실의 65%)', style: kSailBody),
        ],
        const SizedBox(height: 6),
        sailLedgerView(s.ledger),
        if (!s.autoSold) const Text('화물은 도착 항구 창고에 넣었어요. 운송비가 원가에 더해졌으니 그보다 비싸게 팔아야 남아요.', style: kSailDim),
        if (s.autoSold && est != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '출발 전 예상 ${sailFmt(est)}두캇 → 실제 ${sailFmt(s.net)}두캇 (차이 ${s.net - est >= 0 ? '+' : ''}${sailFmt(s.net - est)})',
              style: kSailBody,
            ),
          ),
        const SizedBox(height: 8),
        SailSettlementCoach(settlement: s, estimate: knownEstimate),
      ],
    );
  }
}

/// Teach from the saved ledger, not assumptions about the actual voyage.
class SailSettlementCoach extends StatelessWidget {
  const SailSettlementCoach({
    super.key,
    required this.settlement,
    this.estimate,
  });
  final SailSettlement settlement;
  final SailLedger? estimate;

  @override
  Widget build(BuildContext context) {
    final l = settlement.ledger;
    final e = estimate;
    final lost = settlement.lost.values.fold(0, (a, b) => a + b);
    final lines = <String>[];
    if (!settlement.autoSold) {
      lines.add('창고에 넣은 화물은 아직 판매하지 않았어요. 도착 정산 금액을 판매 순이익으로 생각하면 안 돼요.');
      if (lost > 0) lines.add('잃은 화물은 $lost상자예요. 남은 화물의 상자당 원가와 판매가를 확인해 다음 판매를 계획해 봐요.');
    } else {
      lines.add('총수입 ${sailFmt(l.totalRevenue)}두캇 − 총비용 ${sailFmt(l.totalCost)}두캇 = 실제 순이익 ${sailSigned(l.net)}두캇이에요.');
      if (e != null) {
        final revenueDelta = l.totalRevenue - e.totalRevenue;
        final costDelta = l.totalCost - e.totalCost;
        lines.add('예상과 달라진 이유를 수입과 비용으로 나눠 봐요. 수입 차이 ${sailSigned(revenueDelta)}, 비용 차이 ${sailSigned(costDelta)}두캇이므로 순이익 차이는 ${sailSigned(revenueDelta - costDelta)}두캇이에요.');
      }
      if (lost > 0) lines.add('화물 $lost상자를 잃었어요. 다음에는 화물 가치와 호위·보급 비용을 비교해 봐요. 손실 금액을 정산서에서 또 빼면 안 돼요.');
      if (l.net < 0) {
        lines.add('손실은 ${sailFmt(-l.net)}두캇이에요. 다음 항해에서는 판매액이 총비용을 넘는지, 손실을 감당할 여유 자금이 있는지 먼저 확인해요.');
      } else {
        lines.add('다음 항해에서도 수입만 보지 말고 총비용과 손실 위험을 비교해요. 이번 이익만으로 같은 선택이 늘 성공한다고 단정할 수는 없어요.');
      }
    }
    return SailGlass(
      padding: const EdgeInsets.all(8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SailHorong(size: 54),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('호롱이의 항해 돌아보기', style: kSailTitle.copyWith(fontSize: 15)),
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  lines[i],
                  key: ValueKey('sail-settlement-coach-$i'),
                  style: kSailBody,
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// 시즌 리포트.
class SailReportSheet extends StatelessWidget {
  const SailReportSheet({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final r = c.engine.report();
    final best = c.lastBest;
    final gradeColor = switch (r.grade) {
      'S' => SailColors.gold,
      'A' => SailColors.good,
      'B' => SailColors.holo,
      _ => SailColors.textDim,
    };
    return _Modal(
      keyName: 'sail-report',
      onClose: c.closeReport,
      title: c.state.ended ? '시즌 ${c.state.seasonNo} 결산 리포트' : '시즌 ${c.state.seasonNo} 중간 리포트',
      icon: Icons.emoji_events_rounded,
      footer: c.state.ended
          ? SailHoloButton(
              key: const ValueKey('sail-next-season'),
              color: SailColors.gold,
              icon: Icons.restart_alt_rounded,
              label: '다음 시즌 시작',
              onPressed: c.startNextSeason,
            )
          : null,
      children: [
        Row(children: [
          Container(
            key: const ValueKey('sail-grade'),
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gradeColor, width: 3), boxShadow: [BoxShadow(color: gradeColor.withValues(alpha: 0.5), blurRadius: 16)]),
            child: Text(r.grade, style: kSailTitle.copyWith(fontSize: 32, color: gradeColor)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('순이익 ${r.profit >= 0 ? '+' : ''}${sailFmt(r.profit)}두캇', style: kSailTitle.copyWith(color: r.profit >= 0 ? SailColors.good : SailColors.danger)),
              Text('총자산 ${sailFmt(r.totalAssets)} = 두캇 ${sailFmt(r.gold)} + 배 ${sailFmt(r.shipValue)} + 화물 ${sailFmt(r.goodsValue)} − 빚 ${sailFmt(r.debt)}', style: kSailDim),
              Text('시작 자산 ${sailFmt(r.startAssets)} · 거래 ${r.trades}번 · 항해 ${r.voyages}번 · 계산 미션 ${r.quizRight}/${r.quizTried}', style: kSailDim),
            ]),
          ),
        ]),
        if (r.bestVoyage != null) ...[
          const SizedBox(height: 6),
          Text('최고의 거래: ${sailSigned(r.bestVoyage!.net)}두캇 (${r.bestVoyage!.sold.entries.map((e) => '${sailGood(e.key).name} ${e.value}상자').join(', ')})', style: kSailBody),
        ],
        const SizedBox(height: 8),
        Text(c.engine.levelProgressText, style: kSailDim),
        const SizedBox(height: 8),
        const Text('신뢰도 지도', style: kSailDim),
        Wrap(spacing: 6, runSpacing: 4, children: [
          for (final e in r.trust.entries)
            Row(mainAxisSize: MainAxisSize.min, children: [
              SailFlag(e.key, width: 20),
              const SizedBox(width: 3),
              Text('${sailPort(e.key).name} ${e.value}', style: kSailBody.copyWith(fontSize: 12.5)),
            ]),
        ]),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SailHorong(size: 54),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('호롱이의 한마디', style: kSailDim),
              for (final f in r.feedback) Text('• $f', style: kSailBody),
            ]),
          ),
        ]),
        if (c.state.ended && c.state.warpMs == 0) ...[
          const SizedBox(height: 8),
          SailHoloButton(
            key: const ValueKey('sail-share-completed-season'),
            icon: Icons.leaderboard_rounded,
            label: '서버 연습 순위에 공유',
            onPressed: () => SailPracticeRankingDialog.open(
              context,
              run: (
                seasonNo: c.state.seasonNo,
                startedAtMs: c.state.seasonStartMs,
                profit: r.profit,
              ),
            ),
          ),
        ],
        if (best != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('최고 기록: 시즌 ${best.seasonNo} · ${best.grade}등급 · ${sailSigned(best.profit)}두캇', style: kSailBody.copyWith(color: SailColors.gold)),
          ),
      ],
    );
  }
}

class _Modal extends StatelessWidget {
  const _Modal({required this.keyName, required this.onClose, required this.title, required this.icon, required this.children, this.footer});
  final String keyName;
  final VoidCallback onClose;
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      key: ValueKey(keyName),
      child: ColoredBox(
        color: const Color(0x99000814),
        child: Center(
          child: LayoutBuilder(builder: (context, box) {
            return ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 640, maxHeight: box.maxHeight - 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SailPanelFrame(title: title, icon: icon, onClose: onClose, footer: footer, children: children),
              ),
            );
          }),
        ),
      ),
    );
  }
}
