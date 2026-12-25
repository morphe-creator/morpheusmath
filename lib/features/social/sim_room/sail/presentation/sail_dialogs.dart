/// 게임 위에 뜨는 깔끔한 글래스 팝업: 판매(원가·판매가·차별화) · 경로 세부 정보 · 예상 정산서·계산 미션.
/// 기본 패널은 간단하게 두고, 자세한 숫자와 계산식은 여기서만 보여 줘요.
library;

import 'package:flutter/material.dart';

import '../domain/sail_engine.dart';
import '../domain/sail_departure_guidance.dart';
import '../domain/sail_models.dart';
import '../domain/sail_pricing.dart';
import '../domain/sail_types.dart';
import '../domain/sail_world.dart';
import 'sail_art.dart';
import 'sail_controller.dart';
import 'sail_corp_ui.dart';
import 'sail_panels.dart';
import 'sail_theme.dart';

/// 글래스 팝업을 띄워요(바깥을 누르거나 닫기 버튼으로 닫아요).
Future<T?> showSailDialog<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showDialog<T>(
    context: context,
    barrierColor: const Color(0xB3000814),
    builder: builder,
  );
}

/// 팝업 틀: 제목 + 닫기 + 스크롤 본문 + 아래 고정 버튼.
class SailDialogFrame extends StatelessWidget {
  const SailDialogFrame({
    super.key,
    required this.keyName,
    required this.title,
    required this.icon,
    required this.children,
    this.footer,
    this.onClose,
    this.maxWidth = 560,
  });

  final String keyName;
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? footer;
  final VoidCallback? onClose;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: ValueKey(keyName),
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SailGlass(
            color: SailColors.glassDeep,
            padding: const EdgeInsets.fromLTRB(14, 6, 8, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Icon(icon, color: SailColors.holo, size: 20),
                  const SizedBox(width: 6),
                  Expanded(child: Text(title, style: kSailTitle, maxLines: 2, overflow: TextOverflow.ellipsis)),
                  IconButton(
                    key: const ValueKey('sail-dialog-close'),
                    tooltip: '닫기',
                    onPressed: onClose ?? () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded, color: SailColors.textDim),
                  ),
                ]),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(right: 6, bottom: 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                  ),
                ),
                if (footer != null) Padding(padding: const EdgeInsets.only(top: 6, right: 6), child: footer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _section(String text) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(text, style: kSailDim.copyWith(color: SailColors.holo, fontWeight: FontWeight.w800)),
    );

Widget _kv(String k, String v, {Color? color, bool bold = false, String? keyName}) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(k, style: kSailBody.copyWith(fontSize: 12.5))),
        const SizedBox(width: 8),
        Flexible(
          child: Text(v,
              key: keyName == null ? null : ValueKey(keyName),
              textAlign: TextAlign.right,
              style: kSailBody.copyWith(fontSize: 12.5, color: color ?? SailColors.text, fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
        ),
      ]),
    );

Widget _box(Widget child, {Color border = SailColors.holoDim}) => Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: child,
    );

// ───────────────────────── 판매 팝업 ─────────────────────────

/// 「팔기」 팝업을 띄워요.
Future<void> showSailSellDialog(BuildContext context, SailController c, String goodId, int initialQty) =>
    showSailDialog<void>(context, builder: (_) => SailSellDialog(c: c, goodId: goodId, initialQty: initialQty));

class SailSellDialog extends StatefulWidget {
  const SailSellDialog({super.key, required this.c, required this.goodId, required this.initialQty});
  final SailController c;
  final String goodId;
  final int initialQty;

  @override
  State<SailSellDialog> createState() => _SailSellDialogState();
}

class _SailSellDialogState extends State<SailSellDialog> {
  late int qty;
  SailPriceTier tier = SailPriceTier.market;
  SailDiffStrategy diff = SailDiffStrategy.none;
  ({SailSalePreview sale, int trustGain, int trustChange, List<String> rivalsHurt})? result;

  SailController get c => widget.c;
  SailLot get lot => c.state.lot(c.portId, widget.goodId);

  @override
  void initState() {
    super.initState();
    qty = widget.initialQty.clamp(1, lot.qty < 1 ? 1 : lot.qty).toInt();
  }

  SailSalePreview get pv => c.engine.previewSale(c.portId, widget.goodId, qty, tier, diff, c.now());

  @override
  Widget build(BuildContext context) {
    final good = sailGood(widget.goodId);
    final port = sailPort(c.portId);
    if (result != null) return _resultView(good.name);
    if (lot.qty <= 0) {
      return SailDialogFrame(
        keyName: 'sail-sell-dialog',
        title: '${good.name} 팔기 · ${port.name}',
        icon: Icons.sell_rounded,
        children: const [Padding(padding: EdgeInsets.all(8), child: Text('창고에 팔 물건이 없어요.', style: kSailBody))],
      );
    }
    final p = pv;
    final marginColor = p.unitMargin >= 0 ? SailColors.good : SailColors.danger;
    return SailDialogFrame(
      keyName: 'sail-sell-dialog',
      title: '${good.name} 팔기 · ${port.name}',
      icon: Icons.sell_rounded,
      footer: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!p.ok) Text('• ${p.error}', style: kSailBody.copyWith(color: SailColors.danger, fontSize: 12.5)),
        SailHoloButton(
          key: const ValueKey('sail-sell-confirm'),
          color: SailColors.gold,
          icon: Icons.sell_rounded,
          label: '판매하기 (예상 순이익 ${sailSigned(p.netProfit)}두캇)',
          onPressed: p.ok ? () => setState(() => result = c.sellPriced(widget.goodId, qty, tier, diff)) : null,
        ),
      ]),
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SailGoodBadge(widget.goodId, size: 44),
          const SizedBox(width: 8),
          Expanded(
            child: Column(children: [
              Row(children: [
                Expanded(child: _stat('내 총원가', sailFmt(p.unitCost), SailColors.textDim, key: 'sail-sell-cost')),
                const SizedBox(width: 6),
                Expanded(child: _stat('시장가', sailFmt(p.marketUnit), SailColors.holo, key: 'sail-sell-market')),
                const SizedBox(width: 6),
                Expanded(child: _stat('내 판매가', sailFmt(p.listUnit), SailColors.gold, key: 'sail-sell-list')),
              ]),
            ]),
          ),
        ]),
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('가격은 한 상자 기준(두캇)이에요. 창고 재고 중에서 내놓아요.', style: kSailDim),
        ),
        SailStepper(
          keyName: 'sail-sell-qty',
          label: '내놓을 수량 (창고 ${lot.qty}상자)',
          value: qty,
          min: 1,
          max: lot.qty,
          step: 5,
          onChanged: (v) => setState(() => qty = v),
        ),
        SailAccountantSaleCard(
          c: c,
          goodId: widget.goodId,
          qty: qty,
          onHired: () {
            if (mounted) setState(() {});
          },
          onApply: (t, d) => setState(() {
            tier = t;
            diff = d;
          }),
        ),
        _section('① 내 판매가'),
        Wrap(spacing: 6, runSpacing: 4, children: [
          for (final t in SailPriceTier.values)
            ChoiceChip(
              key: ValueKey('sail-tier-${t.name}'),
              label: Text(t.isPremium &&
                      !c.engine.variableUnlocked(SailVariable.premiumSale)
                  ? '${t.label} · Lv3'
                  : t.label),
              selected: tier == t,
              onSelected: t.isPremium &&
                      !c.engine.variableUnlocked(SailVariable.premiumSale)
                  ? null
                  : (_) => setState(() => tier = t),
            ),
        ]),
        if (!c.engine.variableUnlocked(SailVariable.premiumSale))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(c.engine.lockedMessage(SailVariable.premiumSale),
                style: kSailDim.copyWith(color: SailColors.warn)),
          ),
        Padding(padding: const EdgeInsets.only(top: 4), child: Text(_tierHelp(tier), style: kSailDim)),
        _section('② 차별화 전략'),
        if (!tier.isPremium)
          const Text('시장가 이하로 팔 때는 차별화가 필요 없어요. 시장가보다 비싸게 팔 때 골라요.', style: kSailDim)
        else ...[
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final d in SailDiffStrategy.values)
              ChoiceChip(
                key: ValueKey('sail-diff-${d.name}'),
                label: Text(d.label),
                selected: diff == d,
                onSelected: (_) => setState(() => diff = d),
              ),
          ]),
          Padding(padding: const EdgeInsets.only(top: 4), child: Text(diff.help, style: kSailDim)),
        ],
        _section('예상 결과'),
        _box(
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _kv('팔리는 수량', '${p.sold}상자 (판매율 ${(p.rate * 100).round()}%)', keyName: 'sail-sell-sold', bold: true),
            _kv('안 팔리는 수량', p.unsold == 0 ? '없음' : '${p.unsold}상자 → 창고에 남아요', keyName: 'sail-sell-unsold',
                color: p.unsold == 0 ? SailColors.text : SailColors.warn),
            _kv('단위 마진 (판매가 − 총원가)', '${sailSigned(p.unitMargin)}두캇', color: marginColor, keyName: 'sail-sell-margin'),
            _kv('차별화 비용', p.diffCost == 0 ? '0두캇' : '${sailFmt(p.diffCost)}두캇', keyName: 'sail-sell-diffcost'),
            const Divider(color: SailColors.holoDim, height: 12),
            _kv('예상 순이익', '${sailSigned(p.netProfit)}두캇',
                color: p.netProfit >= 0 ? SailColors.good : SailColors.danger, bold: true, keyName: 'sail-sell-net'),
            if (p.trustDelta < 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('너무 비싸서 안 팔리면 ${sailPort(c.portId).name} 신뢰도가 ${-p.trustDelta} 떨어져요.',
                    style: kSailBody.copyWith(color: SailColors.danger, fontSize: 12.5)),
              ),
            if (p.trustDelta > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('박리다매 보너스! 신뢰도가 ${p.trustDelta} 더 올라요.', style: kSailBody.copyWith(color: SailColors.good, fontSize: 12.5)),
              ),
            if (p.heatCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('같은 물건을 계속 비싸게 내놓아 판매율이 ${(p.parts.heatPenalty * 100).round()}%p 줄었어요.',
                    style: kSailBody.copyWith(color: SailColors.warn, fontSize: 12.5)),
              ),
            if (p.haggleBonusPct > 0 && p.sold > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('흥정 웃돈 ${p.haggleBonusPct}%가 판매액에 더해져요.', style: kSailBody.copyWith(color: SailColors.good, fontSize: 12.5)),
              ),
          ]),
        ),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: const ValueKey('sail-sell-formula'),
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            iconColor: SailColors.holo,
            collapsedIconColor: SailColors.holo,
            title: const Text('원가·판매율 계산식 보기', style: TextStyle(color: SailColors.holo, fontSize: 13, fontWeight: FontWeight.w800)),
            children: [_formula(p)],
          ),
        ),
      ],
    );
  }

  String _tierHelp(SailPriceTier t) => switch (t) {
        SailPriceTier.dump => '싸게 많이 팔아요. 전부 빨리 팔리고 신뢰도 보너스가 있어요. 마진은 작아요.',
        SailPriceTier.market => '표준 가격이에요. 전부 팔려요.',
        SailPriceTier.premium15 => '마진이 커지는 대신 차별화가 없으면 절반쯤만 팔려요.',
        SailPriceTier.premium30 => '마진은 가장 크지만 차별화가 없으면 거의 안 팔려요.',
      };

  Widget _stat(String label, String value, Color color, {String? key}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.7)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: kSailDim.copyWith(fontSize: 11.5), textAlign: TextAlign.center),
          Text(value, key: key == null ? null : ValueKey(key), style: kSailBody.copyWith(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
        ]),
      );

  Widget _formula(SailSalePreview p) {
    final pct = p.tier.pct;
    final pctText = pct == 0 ? '0%' : (pct > 0 ? '+$pct%' : '$pct%');
    final rp = p.parts;
    final lines = <(String, String)>[
      ('내 총원가(상자당) = 매입 원가 + 운송·인력·보급비 배분',
          '${sailFmt(p.unitPurchase)} + ${sailFmt(p.unitFreight)} = ${sailFmt(p.unitCost)}두캇'),
      ('시장가 (오늘 이 항구에서 한 상자 파는 시세)', '${sailFmt(p.marketUnit)}두캇'),
      ('내 판매가 = 시장가 × (1 $pctText)', '${sailFmt(p.marketUnit)} × ${(100 + pct) / 100} = ${sailFmt(p.listUnit)}두캇'),
      ('단위 마진 = 판매가 − 총원가', '${sailFmt(p.listUnit)} − ${sailFmt(p.unitCost)} = ${sailSigned(p.unitMargin)}두캇'),
      if (p.tier.isPremium && rp.brandBonus != 0)
        ('판매율 = 기본 + 차별화 보너스 ± 브랜드 이미지 − 연속 시도 감점',
            '${(rp.base * 100).round()}% + ${(rp.diffBonus * 100).round()}% ${rp.brandBonus >= 0 ? '+' : '−'} ${(rp.brandBonus.abs() * 100).round()}% − ${(rp.heatPenalty * 100).round()}% = ${(rp.rate * 100).round()}%')
      else if (p.tier.isPremium)
        ('판매율 = 기본 + 차별화 보너스 − 연속 시도 감점',
            '${(rp.base * 100).round()}% + ${(rp.diffBonus * 100).round()}% − ${(rp.heatPenalty * 100).round()}% = ${(rp.rate * 100).round()}%')
      else
        ('판매율', '100% (시장가 이하는 전부 팔려요)'),
      ('팔리는 수량 = 내놓은 수량 × 판매율', '${p.offered} × ${(rp.rate * 100).round()}% ≈ ${p.sold}상자'),
      if (p.diff == SailDiffStrategy.packaging)
        ('차별화 비용 = 포장비 × 내놓은 수량 (포장비 = 시장가의 5%, 최소 2)',
            '${sailFmt(p.packagingFee)} × ${p.offered} = ${sailFmt(p.diffCost)}두캇')
      else
        ('차별화 비용', '0두캇'),
      ('판매액 (한 상자 팔 때마다 시세가 조금씩 내려가요)', '${sailFmt(p.revenue)}두캇'),
      ('팔린 상자 원가 = 총원가 × 팔린 수량', '${sailFmt(p.costOfSold)}두캇'),
      ('순이익 = 판매액 − 팔린 상자 원가 − 차별화 비용',
          '${sailFmt(p.revenue)} − ${sailFmt(p.costOfSold)} − ${sailFmt(p.diffCost)} = ${sailSigned(p.netProfit)}두캇'),
    ];
    final extra = <String>[
      if (p.tier.isPremium && p.diff == SailDiffStrategy.quality)
        '품질 보증: 이 항구 신뢰도 ${p.trust} → ${p.trust >= 70 ? '70 이상 보너스' : (p.trust >= 50 ? '50 이상 보너스' : '신뢰도가 50 미만이라 보너스 없음')}',
      if (p.tier.isPremium && p.diff == SailDiffStrategy.scarcity)
        '희소성·계절 어필: 이 항구 수요품 ${p.isDemand ? '예' : '아니오'} · 계절 수요 급등 ${p.seasonSurge ? '예' : '아니오'}'
            '${!p.isDemand && !p.seasonSurge ? ' → 효과가 미미해요' : ''}',
    ];
    return _box(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final l in lines) ...[
        Text(l.$1, style: kSailDim.copyWith(fontSize: 11.5)),
        Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l.$2, style: kSailBody.copyWith(fontSize: 12.5, fontWeight: FontWeight.w700))),
      ],
      for (final x in extra) Text(x, style: kSailBody.copyWith(color: SailColors.gold, fontSize: 12)),
    ]));
  }

  Widget _resultView(String goodName) {
    final r = result!;
    final p = r.sale;
    return SailDialogFrame(
      keyName: 'sail-sell-result',
      title: '판매 정산 · $goodName',
      icon: Icons.receipt_long_rounded,
      footer: Row(children: [
        Expanded(
          child: SailHoloButton(
            key: const ValueKey('sail-sell-again'),
            dense: true,
            label: '계속 팔기',
            onPressed: lot.qty > 0 ? () => setState(() {
                  result = null;
                  qty = qty.clamp(1, lot.qty).toInt();
                }) : null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SailHoloButton(
            key: const ValueKey('sail-sell-done'),
            dense: true,
            color: SailColors.gold,
            label: '닫기',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ]),
      children: [
        if (!p.ok)
          Text(p.error, style: kSailBody.copyWith(color: SailColors.danger))
        else
          _box(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _kv('가격 전략', '${p.tier.label}${p.tier.isPremium ? ' · ${p.diff.label}' : ''}'),
            _kv('판매한 수량', '${p.sold} / ${p.offered}상자', keyName: 'sail-result-sold', bold: true),
            _kv('안 팔린 재고', p.unsold == 0 ? '없음' : '${p.unsold}상자 (창고에 남았어요)', keyName: 'sail-result-unsold',
                color: p.unsold == 0 ? SailColors.text : SailColors.warn),
            _kv('단위 마진 (판매가 − 총원가)', '${sailFmt(p.listUnit)} − ${sailFmt(p.unitCost)} = ${sailSigned(p.unitMargin)}두캇',
                color: p.unitMargin >= 0 ? SailColors.good : SailColors.danger, keyName: 'sail-result-margin'),
            const Divider(color: SailColors.holoDim, height: 12),
            _kv('판매액', '+${sailFmt(p.revenue)}두캇', color: SailColors.good),
            _kv('팔린 상자 원가', '−${sailFmt(p.costOfSold)}두캇', color: SailColors.danger),
            _kv('차별화 비용', '−${sailFmt(p.diffCost)}두캇', color: SailColors.danger, keyName: 'sail-result-diffcost'),
            const Divider(color: SailColors.holoDim, height: 12),
            Row(children: [
              const Expanded(child: Text('실제 순이익', style: kSailBody)),
              Text('${sailSigned(p.netProfit)}두캇',
                  key: const ValueKey('sail-result-net'),
                  style: kSailTitle.copyWith(color: p.netProfit >= 0 ? SailColors.good : SailColors.danger)),
            ]),
            if (r.trustChange != 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${sailPort(c.portId).name} 신뢰도 ${sailSigned(r.trustChange)}',
                    style: kSailBody.copyWith(color: r.trustChange > 0 ? SailColors.good : SailColors.danger, fontSize: 12.5)),
              ),
            if (r.rivalsHurt.isNotEmpty)
              Text('${r.rivalsHurt.join('·')} 신뢰도 −1 (같은 물건을 다른 항구에도 팔아서요)', style: kSailDim),
          ])),
      ],
    );
  }
}

// ───────────────────────── 경로 세부 정보 팝업 ─────────────────────────

Future<void> showSailRouteDetail(BuildContext context,
        {required SailController c, required SailRouteOption option, required SailEstimate estimate, required bool selected, required VoidCallback onSelect}) =>
    showSailDialog<void>(context,
        builder: (_) => SailRouteDetailDialog(c: c, o: option, est: estimate, selected: selected, onSelect: onSelect));

class SailRouteDetailDialog extends StatelessWidget {
  const SailRouteDetailDialog({super.key, required this.c, required this.o, required this.est, required this.selected, required this.onSelect});
  final SailController c;
  final SailRouteOption o;
  final SailEstimate est;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final r = o.route;
    final raidWord = r.kind == SailRouteKind.sea ? '해적' : '산적';
    final risk = o.riskLevel;
    final regions = <SailRegion>[];
    for (final f in o.forecast) {
      if (!regions.contains(f.region)) regions.add(f.region);
    }
    return SailDialogFrame(
      keyName: 'sail-route-detail',
      title: '경로 세부 정보 · ${r.name}',
      icon: r.kind == SailRouteKind.sea ? Icons.sailing_rounded : Icons.landscape_rounded,
      footer: SailHoloButton(
        key: const ValueKey('sail-route-detail-pick'),
        color: SailColors.gold,
        icon: selected ? Icons.check_circle_rounded : Icons.alt_route_rounded,
        label: selected ? '이 경로로 가는 중이에요 (닫기)' : '이 경로로 정하기',
        onPressed: () {
          if (!selected && o.usable) onSelect();
          Navigator.of(context).maybePop();
        },
      ),
      children: [
        Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SailChip('${r.kind == SailRouteKind.sea ? '해로' : '육로'} · ${switch (r.style) {
            SailRouteStyle.safe => '안전 경로',
            SailRouteStyle.shortcut => '빠르지만 위험',
            SailRouteStyle.normal => '보통 경로',
          }}'),
          SailChip('위험 ${risk.label}', color: sailRiskColor(risk), icon: Icons.warning_amber_rounded),
        ]),
        const SizedBox(height: 6),
        Text(r.note, style: kSailBody),
        _section('시간'),
        _box(Column(children: [
          _kv('순조로울 때', '${o.baseDays.toStringAsFixed(1)}일 (현실 ${sailDuration(o.realMinutes * 60000)})'),
          _kv('보급품 계획', '${o.plannedDays}일'),
        ])),
        if (o.windNote.isNotEmpty) ...[
          _section('바람 방향·몬순'),
          _box(Column(children: [
            _kv('바람 판정', o.windLabel),
            Text(o.windNote, style: kSailBody.copyWith(fontSize: 12.5)),
            _kv('아미나 예보 신뢰도', '${(o.forecastReliability * 100).round()}%'),
          ])),
        ],
        _section('위험 확률'),
        _box(Column(children: [
          _kv('$raidWord 조우 확률', '${(o.raidChance * 100).round()}%', color: o.raidChance >= 0.15 ? SailColors.danger : SailColors.warn),
          _kv('호위병·선체 방어', '${(o.defendChance * 100).round()}%', color: SailColors.good),
          _kv('전투 패배 시 화물 손실 상한', '${(o.lossRate * 100).round()}%', color: SailColors.warn),
          const Text('탐지하면 도주·전투·양도·협상을 골라요. 선원은 모두 안전해요.', style: kSailDim),
          if (r.stormExposure > 1) _kv('폭풍 노출', '×${r.stormExposure}', color: SailColors.danger),
          if (o.governmentNote.isNotEmpty) ...[
            _kv('정부 순찰 강도', '×${o.patrolStrength.toStringAsFixed(2)}'),
            _kv('해적 출몰 배율', '×${o.pirateActivityMul.toStringAsFixed(2)}',
                color: o.pirateActivityMul > 1
                    ? SailColors.danger
                    : SailColors.good),
            Text(o.governmentNote, style: kSailBody.copyWith(fontSize: 12.5)),
          ],
          if (o.customsChance > 0) _kv('관세 검문', '${(o.customsChance * 100).round()}%', color: SailColors.warn),
          if (r.tollPerCrate > 0 && o.customsChance > 0) _kv('통행세', '상자당 ${r.tollPerCrate}두캇', color: SailColors.warn),
        ])),
        _section(o.weatherOn ? '3일 날씨 예보 (정확도 ${(o.accuracy * 100).round()}%)' : '날씨 위험은 항해 Lv 2부터 열려요'),
        _box(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final g in regions)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                SizedBox(width: 74, child: Text(g.label, style: kSailDim, overflow: TextOverflow.ellipsis)),
                for (final f in o.forecast.where((f) => f.region == g))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0x33000000), borderRadius: BorderRadius.circular(6)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(sailWeatherIcon(f.weather), size: 14, color: sailWeatherColor(f.weather)),
                      const SizedBox(width: 3),
                      Text('${f.dayOffset == 0 ? '오늘' : '+${f.dayOffset}일'} ${f.weather.label}', style: kSailDim.copyWith(fontSize: 11.5)),
                    ]),
                  ),
              ]),
            ),
        ])),
        _section('보급·인건비 등 비용 내역 (지금 설정 기준)'),
        _box(Column(children: [
          if (est.ledger.costs.isEmpty) const Text('-', style: kSailDim),
          for (final x in est.ledger.costs)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(x.label, style: kSailBody.copyWith(fontSize: 12.5)),
                    if (x.formula.isNotEmpty) Text(x.formula, style: kSailDim.copyWith(fontSize: 11)),
                  ]),
                ),
                const SizedBox(width: 8),
                Text('${sailFmt(x.amount)}두캇', style: kSailBody.copyWith(color: SailColors.danger, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ]),
            ),
          const Divider(color: SailColors.holoDim, height: 12),
          _kv('비용 합계', '${sailFmt(est.ledger.totalCost)}두캇', bold: true),
        ])),
        if (!o.usable)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(o.reason, style: kSailBody.copyWith(color: SailColors.danger, fontSize: 12.5))),
      ],
    );
  }
}

Color sailRiskColor(SailRiskLevel l) => switch (l) {
      SailRiskLevel.low => SailColors.good,
      SailRiskLevel.mid => SailColors.warn,
      SailRiskLevel.high => SailColors.danger,
    };

// ───────────────────────── 예상 정산서·계산 미션 팝업 ─────────────────────────

class SailEstimateDialog extends StatelessWidget {
  const SailEstimateDialog({
    super.key,
    required this.est,
    required this.quiz,
    required this.quizPick,
    required this.reveal,
    this.trustReward = false,
    this.advisorAssisted = false,
    required this.autoSell,
    required this.plannedCrates,
    required this.prices,
    required this.onPick,
    required this.onSkip,
  });
  final SailEstimate est;
  final List<SailQuizChoice> quiz;
  final int? quizPick;
  final bool reveal;
  final bool trustReward;
  final bool advisorAssisted;
  final bool autoSell;

  bool get solved => reveal || quizPick != null || advisorAssisted;
  final int plannedCrates;
  final List<SailDeparturePrice> prices;
  final ValueChanged<int> onPick;
  final VoidCallback onSkip;

  String _feedback() {
    final l = est.ledger;
    final formula = '총수입 ${sailFmt(l.totalRevenue)} − 총비용 ${sailFmt(l.totalCost)} = ${sailSigned(l.net)}두캇이에요.';
    if (advisorAssisted || quizPick == null) {
      return '호롱이: $formula 풀이를 확인했으니 이 정산서는 보상 없이 진행해요.';
    }
    final selected = quiz[quizPick!];
    if (selected.correct) {
      final reward = trustReward
          ? '시세와 계획이 그대로라면 출항할 때 신뢰도 보너스를 받아요.'
          : '신뢰도가 해금되기 전에는 연습 기록만 남아요.';
      return '호롱이: 정답이에요! $formula $reward';
    }
    return '호롱이: 아쉬워요. ${selected.why} $formula 이번에는 보상 없이 출항해요.';
  }

  String _quoteCaption(SailDeparturePrice price) {
    final amount = price.unitPrice;
    if (amount == null) return '시세 미확인';
    final source = switch (price.source) {
      SailDeparturePriceSource.current => '상관의 현재 시세',
      SailDeparturePriceSource.rumor => price.ageDays == null
          ? '구매한 소문 · 신선도는 Lv2부터'
          : price.ageDays! < 1
              ? '구매한 소문 · 하루 미만'
              : '구매한 소문 · ${price.ageDays!.floor()}일 전',
      SailDeparturePriceSource.unknown => '시세 미확인',
    };
    return '상자당 ${sailFmt(amount)}두캇 ($source)';
  }

  @override
  Widget build(BuildContext context) {
    return SailDialogFrame(
      keyName: 'sail-estimate-dialog',
      title: '예상 정산서 · 계산 미션',
      icon: Icons.receipt_long_rounded,
      children: [
        Text(
          '출발할 때 내는 돈 ${sailFmt(est.prepaid)}두캇 · 계획상 전체 비용 ${sailFmt(est.ledger.totalCost)}두캇',
          key: const ValueKey('sail-departure-costs'),
          style: kSailBody,
        ),
        if (est.freeDeparturesRemaining > 0)
          Text(
            '첫 출항 지원 ${est.freeDeparturesRemaining}회 남음. 고용 수수료와 기본 보급품은 무료예요. 급여·정비비·입항세 등은 도착할 때 정산해요.',
            style: kSailDim,
          ),
        Text(
          sailDepartureChecklist(autoSell: autoSell, crates: plannedCrates, prices: prices),
          key: const ValueKey('sail-estimate-guidance'),
          style: kSailDim,
        ),
        for (final price in prices)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${sailGood(price.goodId).name}: ${_quoteCaption(price)}',
              key: ValueKey('sail-estimate-quote-${price.goodId}'),
              style: kSailDim,
            ),
          ),
        if (est.windNote.isNotEmpty) Text('바람: ${est.windNote}', style: kSailDim),
        if (est.governmentNote.isNotEmpty)
          Text('정부 세율·순찰: ${est.governmentNote}',
              style: kSailDim.copyWith(color: SailColors.warn)),
        if (est.tutorialMinutes != null)
          Text('첫 왕복 튜토리얼: 현실 약 ${est.tutorialMinutes}분으로 압축돼요. 이후 항해는 비동기 시간이에요.',
              style: kSailDim.copyWith(color: SailColors.gold)),
        if (est.netLow != null && (!est.revenueKnown || solved))
          Text('예상 순이익 범위 ${sailSigned(est.netLow!)}~${sailSigned(est.netHigh!)}두캇 (정보 품질 반영)',
              style: kSailDim),
        for (final contrib in est.contributions)
          Text(contrib.displayText, style: kSailDim),
        if (est.revenueKnown)
          const Text('예상액은 상자당 참고 시세 × 수량이에요. 화물 손실·지연·가격 변동이 생기면 실제 정산액은 달라져요.', style: kSailDim),
        const SizedBox(height: 6),
        sailLedgerBox(est.ledger, showTotal: est.revenueKnown && solved),
        if (!est.revenueKnown && autoSell && plannedCrates > 0)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('선술집에서 시세 소문을 살 수 있어요. 확인한 품목의 금액만 위 정산 내역에 포함돼요.', style: kSailDim),
          ),
        if (est.revenueKnown) ...[
          const SizedBox(height: 8),
          Text(
            advisorAssisted
                ? '호롱이: 회계사의 도움을 받은 정산서예요. 계산 미션 보상은 없어요.'
                : trustReward
                    ? '호롱이의 계산 미션: 예상 순이익(수입 − 비용)은 얼마일까요? 맞히면 출항 시 신뢰도 보너스!'
                    : '호롱이의 계산 미션: 예상 순이익(수입 − 비용)은 얼마일까요? 지금은 계산 연습이에요. 신뢰도 해금 후 보너스가 생겨요.',
            style: kSailBody,
          ),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (var i = 0; i < quiz.length; i++)
              SailHoloButton(
                key: ValueKey('sail-quiz-$i'),
                dense: true,
                color: !solved
                    ? SailColors.holo
                    : (quiz[i].correct ? SailColors.good : (quizPick == i ? SailColors.danger : SailColors.textDim)),
                label: '${solved && quiz[i].correct ? '정답 · ' : ''}${sailFmt(quiz[i].value)}두캇',
                onPressed: !solved ? () => onPick(i) : null,
              ),
            if (!solved)
              SailHoloButton(
                key: const ValueKey('sail-quiz-skip'),
                dense: true,
                color: SailColors.textDim,
                label: '건너뛰고 보기',
                onPressed: onSkip,
              ),
          ]),
          if (solved)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SailHorong(size: 40),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _feedback(),
                    key: const ValueKey('sail-quiz-feedback'),
                    style: kSailBody.copyWith(
                      color: quizPick != null && quiz[quizPick!].correct
                          ? SailColors.good
                          : SailColors.warn,
                    ),
                  ),
                ),
              ]),
            ),
        ],
      ],
    );
  }
}
