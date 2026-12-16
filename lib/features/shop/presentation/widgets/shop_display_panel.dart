import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:morpheusmath/features/shop/presentation/shop_sizing.dart';

/// 매점 상단 가로 탭.
enum ShopShelfTab { charge, exchange, subscription }

/// 만능 별 팩 + 스토어 표시 가격.
class ShopPackOffer {
  const ShopPackOffer({required this.pack, required this.priceLabel});

  final StarPack pack;
  final String priceLabel;
}

/// 나무 진열 패널: 보유 칩 + 탭 + 충전/교환/구독 내용.
class ShopDisplayPanel extends StatelessWidget {
  const ShopDisplayPanel({
    super.key,
    required this.tab,
    required this.onTabChanged,
    required this.redStars,
    required this.blueStars,
    required this.yellowStars,
    required this.packs,
    required this.onBuyPack,
    required this.onWatchAd,
    required this.adSubtitle,
    required this.onWatchOrbAd,
    required this.orbAdSubtitle,
    this.orbAdEnabled = true,
    required this.exchangeTarget,
    required this.exchangeAmount,
    required this.onExchangeTarget,
    required this.onExchangeAmount,
    required this.onExchange,
    required this.subscription,
    this.testCharge,
    this.footer,
  });

  final ShopShelfTab tab;
  final ValueChanged<ShopShelfTab> onTabChanged;
  final int redStars;
  final int blueStars;
  final int yellowStars;
  final List<ShopPackOffer> packs;
  final ValueChanged<StarPack> onBuyPack;
  final VoidCallback onWatchAd;
  final String adSubtitle;
  final VoidCallback? onWatchOrbAd;
  final String orbAdSubtitle;
  final bool orbAdEnabled;
  final StarKind exchangeTarget;
  final int exchangeAmount;
  final ValueChanged<StarKind> onExchangeTarget;
  final ValueChanged<int> onExchangeAmount;
  final VoidCallback? onExchange;
  final Widget subscription;
  final Widget? testCharge;
  final Widget? footer;

  static const wood = Color(0xFF1B100C);
  static const gold = Color(0xFFE8BE78);
  static const ivory = Color(0xFFFFF6E8);
  static const cream = Color(0xFFFFE5B3);
  static const muted = Color(0xFFC9B396);
  static const navyBtn = Color(0xFF1B3358);
  static const sky = Color(0xFF4EB8E0);
  static const mint = Color(0xFF2A9D8F);

  @override
  Widget build(BuildContext context) {
    final s = ShopSizing.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s.cardRadius),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF2302018), Color(0xF01C120E)],
        ),
        border: Border.all(color: gold.withValues(alpha: 0.45)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.panelGap, 10, s.panelGap, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '매점',
                  style: TextStyle(
                    color: cream,
                    fontSize: s.title,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                _WalletPills(
                  red: redStars,
                  blue: blueStars,
                  yellow: yellowStars,
                  caption: s.caption,
                ),
              ],
            ),
            SizedBox(height: s.panelGap * 0.7),
            _ShopPillTabs(
              tab: tab,
              onTabChanged: onTabChanged,
              height: s.tabHeight,
            ),
            SizedBox(height: s.panelGap),
            Expanded(child: _buildBody(context, s)),
            ?footer,
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ShopSizing s) {
    return switch (tab) {
      ShopShelfTab.charge => _ChargeTab(
        packs: packs,
        onBuyPack: onBuyPack,
        onWatchAd: onWatchAd,
        adSubtitle: adSubtitle,
        onWatchOrbAd: onWatchOrbAd,
        orbAdSubtitle: orbAdSubtitle,
        orbAdEnabled: orbAdEnabled,
        testCharge: testCharge,
        sizing: s,
      ),
      ShopShelfTab.exchange => _ExchangeTab(
        redStars: redStars,
        blueStars: blueStars,
        yellowStars: yellowStars,
        target: exchangeTarget,
        amount: exchangeAmount,
        onTarget: onExchangeTarget,
        onAmount: onExchangeAmount,
        onExchange: onExchange,
        sizing: s,
      ),
      ShopShelfTab.subscription => _SubscriptionTab(child: subscription),
    };
  }
}

class _ShopPillTabs extends StatelessWidget {
  const _ShopPillTabs({
    required this.tab,
    required this.onTabChanged,
    required this.height,
  });

  final ShopShelfTab tab;
  final ValueChanged<ShopShelfTab> onTabChanged;
  final double height;

  static const _items = <(ShopShelfTab, String, String)>[
    (ShopShelfTab.charge, '별 충전', 'shop-tab-charge'),
    (ShopShelfTab.exchange, '별 교환', 'shop-tab-exchange'),
    (ShopShelfTab.subscription, '구독', 'shop-tab-subscription'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF2A1C14),
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(
            color: ShopDisplayPanel.gold.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: [
            for (final (value, label, key) in _items)
              Expanded(
                child: _PillTab(
                  key: ValueKey(key),
                  label: label,
                  selected: tab == value,
                  height: height,
                  onTap: () => onTabChanged(value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PillTab extends StatelessWidget {
  const _PillTab({
    super.key,
    required this.label,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return Material(
      color: selected ? ShopDisplayPanel.gold : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(
                  Icons.star_rounded,
                  size: height * 0.42,
                  color: ShopDisplayPanel.navyBtn,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? ShopDisplayPanel.navyBtn
                        : ShopDisplayPanel.cream,
                    fontWeight: FontWeight.w800,
                    fontSize: height * 0.34,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletPills extends StatelessWidget {
  const _WalletPills({
    required this.red,
    required this.blue,
    required this.yellow,
    required this.caption,
  });

  final int red;
  final int blue;
  final int yellow;
  final double caption;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pill(
            RainbowStarIcon(size: caption + 2),
            '만능 $red',
            StarKind.red.color,
          ),
          const SizedBox(width: 6),
          _pill(
            Icon(
              Icons.star_rounded,
              size: caption + 3,
              color: StarKind.blue.color,
            ),
            '하늘 $blue',
            StarKind.blue.color,
          ),
          const SizedBox(width: 6),
          _pill(
            Icon(
              Icons.star_rounded,
              size: caption + 3,
              color: StarKind.yellow.color,
            ),
            '노랑 $yellow',
            StarKind.yellow.color,
          ),
        ],
      ),
    );
  }

  Widget _pill(Widget leading, String text, Color border) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xE64A3218),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border.withValues(alpha: 0.75)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: ShopDisplayPanel.cream,
              fontSize: caption,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChargeTab extends StatelessWidget {
  const _ChargeTab({
    required this.packs,
    required this.onBuyPack,
    required this.onWatchAd,
    required this.adSubtitle,
    required this.onWatchOrbAd,
    required this.orbAdSubtitle,
    required this.orbAdEnabled,
    required this.testCharge,
    required this.sizing,
  });

  final List<ShopPackOffer> packs;
  final ValueChanged<StarPack> onBuyPack;
  final VoidCallback onWatchAd;
  final String adSubtitle;
  final VoidCallback? onWatchOrbAd;
  final String orbAdSubtitle;
  final bool orbAdEnabled;
  final Widget? testCharge;
  final ShopSizing sizing;

  @override
  Widget build(BuildContext context) {
    final gap = sizing.panelGap;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final innerGap = gap;
              final fourColumnsFit = box.maxWidth >= 420;
              final columnCount = fourColumnsFit ? 4 : 2;
              final cardSide =
                  (box.maxWidth - innerGap * (columnCount - 1)) / columnCount;
              final rowCount = (packs.length / columnCount).ceil();
              final contentHeight =
                  cardSide * rowCount +
                  innerGap * (rowCount - 1).clamp(0, packs.length);
              return GridView.builder(
                physics: contentHeight > box.maxHeight + 0.5
                    ? const AlwaysScrollableScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                itemCount: packs.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columnCount,
                  crossAxisSpacing: innerGap,
                  mainAxisSpacing: innerGap,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, i) {
                  final offer = packs[i];
                  return _PackCard(
                    offer: offer,
                    sizing: sizing,
                    onTap: () => onBuyPack(offer.pack),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: gap * 0.7),
        Row(
          children: [
            Expanded(
              child: _AdCard(
                cardKey: const ValueKey('shop-ad-card'),
                height: sizing.adCardH,
                title: '광고 보고 만능 받기',
                subtitle: adSubtitle,
                sizing: sizing,
                onTap: onWatchAd,
              ),
            ),
            SizedBox(width: gap * 0.7),
            Expanded(
              child: _AdCard(
                cardKey: const ValueKey('shop-orb-ad-card'),
                height: sizing.adCardH,
                title: '광고 보고 호롱의 구슬 받기',
                subtitle: orbAdSubtitle,
                sizing: sizing,
                onTap: orbAdEnabled ? onWatchOrbAd : null,
                icon: Icons.auto_awesome,
                startColor: const Color(0xF54A3518),
                endColor: const Color(0xF82A1C0C),
                borderColor: const Color(0xB0E8BE78),
                iconColor: const Color(0xFFE8BE78),
                titleColor: const Color(0xFFF6EED4),
                subtitleColor: const Color(0xFFE7C98A),
              ),
            ),
          ],
        ),
        if (testCharge != null) ...[SizedBox(height: gap * 0.6), testCharge!],
      ],
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.offer,
    required this.sizing,
    required this.onTap,
  });

  final ShopPackOffer offer;
  final ShopSizing sizing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pack = offer.pack;
    final best = pack.badge != null && pack.badge!.isNotEmpty;
    final radius = sizing.cardRadius;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('shop-pack-${pack.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFA483022), Color(0xF2281810)],
            ),
            border: Border.all(
              color: ShopDisplayPanel.gold.withValues(
                alpha: best ? 0.85 : 0.35,
              ),
              width: best ? 1.8 : 1,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  9,
                  best ? 26 : 10,
                  9,
                  sizing.panelGap * 0.55,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RainbowStarIcon(size: sizing.starIcon),
                              const SizedBox(width: 6),
                              Text(
                                '${pack.starAmount}개',
                                style: TextStyle(
                                  color: ShopDisplayPanel.ivory,
                                  fontSize: sizing.cardHero,
                                  fontWeight: FontWeight.w900,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: ShopDisplayPanel.gold,
                        borderRadius: BorderRadius.circular(sizing.btnRadius),
                      ),
                      child: Text(
                        offer.priceLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ShopDisplayPanel.navyBtn,
                          fontSize: sizing.body,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (best)
                Positioned(
                  top: 0,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE11D48),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      switch (pack.badge) {
                        'BEST' => '가성비',
                        'MAX' => '대용량',
                        _ => pack.badge!,
                      },
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: sizing.caption,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdCard extends StatelessWidget {
  const _AdCard({
    required this.cardKey,
    required this.height,
    required this.title,
    required this.subtitle,
    required this.sizing,
    required this.onTap,
    this.icon = Icons.ondemand_video_rounded,
    this.startColor = const Color(0xF512564E),
    this.endColor = const Color(0xF80C3A36),
    this.borderColor = const Color(0xB078E6C8),
    this.iconColor = const Color(0xFF9EF0D6),
    this.titleColor = const Color(0xFFF0FFFA),
    this.subtitleColor = const Color(0xFFBEE8D8),
  });

  final Key cardKey;
  final double height;
  final String title;
  final String subtitle;
  final ShopSizing sizing;
  final VoidCallback? onTap;
  final IconData icon;
  final Color startColor;
  final Color endColor;
  final Color borderColor;
  final Color iconColor;
  final Color titleColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    final radius = sizing.cardRadius;
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: cardKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [startColor, endColor],
              ),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: iconColor,
                    size: sizing.starIcon * 0.72,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: sizing.body,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: sizing.caption,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExchangeTab extends StatelessWidget {
  const _ExchangeTab({
    required this.redStars,
    required this.blueStars,
    required this.yellowStars,
    required this.target,
    required this.amount,
    required this.onTarget,
    required this.onAmount,
    required this.onExchange,
    required this.sizing,
  });

  final int redStars;
  final int blueStars;
  final int yellowStars;
  final StarKind target;
  final int amount;
  final ValueChanged<StarKind> onTarget;
  final ValueChanged<int> onAmount;
  final VoidCallback? onExchange;
  final ShopSizing sizing;

  @override
  Widget build(BuildContext context) {
    final s = sizing;
    final can = onExchange != null;
    final got = StarEconomy.redExchangeYield(target, amount);
    final afterRed = redStars - amount;
    final owned = target == StarKind.blue ? blueStars : yellowStars;
    final afterOwned = owned + got;
    final gap = s.panelGap;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '만능으로 바꿔 쓰기',
          style: TextStyle(
            color: ShopDisplayPanel.gold,
            fontSize: s.title,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: gap),
        SizedBox(
          height: s.targetCardH,
          child: Row(
            children: [
              Expanded(
                child: _TargetCard(
                  kind: StarKind.blue,
                  selected: target == StarKind.blue,
                  sizing: s,
                  onTap: () => onTarget(StarKind.blue),
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: _TargetCard(
                  kind: StarKind.yellow,
                  selected: target == StarKind.yellow,
                  sizing: s,
                  onTap: () => onTarget(StarKind.yellow),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: gap),
        _AmountBar(amount: amount, sizing: s, onAmount: onAmount),
        SizedBox(height: gap),
        Expanded(
          child: _PreviewBox(
            target: target,
            redStars: redStars,
            afterRed: afterRed,
            owned: owned,
            afterOwned: afterOwned,
            amount: amount,
            got: got,
            short: afterRed < 0,
            sizing: s,
          ),
        ),
        SizedBox(height: gap),
        SizedBox(
          height: s.ctaHeight,
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('shop-exchange-submit'),
            onPressed: can ? onExchange : null,
            style: FilledButton.styleFrom(
              backgroundColor: ShopDisplayPanel.sky,
              disabledBackgroundColor: ShopDisplayPanel.sky.withValues(
                alpha: 0.35,
              ),
              foregroundColor: const Color(0xFF0C202A),
              disabledForegroundColor: const Color(0x880C202A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(s.btnRadius),
              ),
              textStyle: TextStyle(
                fontSize: s.ctaLabel,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('교환하기'),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        // 제목·카드·개수 줄·미리보기 최소·CTA·간격이 한 화면에 들어가면 스크롤하지 않는다.
        final minPreview = s.previewH;
        final needed =
            s.title +
            8 +
            s.targetCardH +
            s.amountRowH +
            minPreview +
            s.ctaHeight +
            gap * 4 +
            8;
        if (box.maxHeight + 0.5 >= needed) {
          return body;
        }
        return SingleChildScrollView(
          child: SizedBox(height: needed, child: body),
        );
      },
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({
    required this.kind,
    required this.selected,
    required this.sizing,
    required this.onTap,
  });

  final StarKind kind;
  final bool selected;
  final ShopSizing sizing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rate = kind == StarKind.blue
        ? StarEconomy.redToBlueRate
        : StarEconomy.redToYellowRate;
    final color = kind.color;
    final radius = sizing.cardRadius;
    final keyName = kind == StarKind.blue
        ? 'shop-exchange-blue'
        : 'shop-exchange-yellow';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey(keyName),
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: selected
                  ? [
                      Color.lerp(const Color(0xFF483022), color, 0.18)!,
                      Color.lerp(const Color(0xFF281810), color, 0.12)!,
                    ]
                  : const [Color(0xE63A281C), Color(0xE2241810)],
            ),
            border: Border.all(
              color: selected
                  ? color
                  : ShopDisplayPanel.gold.withValues(alpha: 0.28),
              width: selected ? 2.4 : 1,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
                child: Column(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: sizing.starIcon,
                      color: color,
                    ),
                    const Spacer(),
                    Text(
                      kind.labelKo,
                      style: TextStyle(
                        color: ShopDisplayPanel.ivory,
                        fontSize: sizing.cardName,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '1  →  $rate',
                      style: TextStyle(
                        color: color,
                        fontSize: sizing.cardHero,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      '만능 1개당 ${kind.shortKo} $rate개',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? ShopDisplayPanel.cream
                            : ShopDisplayPanel.muted,
                        fontSize: sizing.caption,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '선택됨',
                      style: TextStyle(
                        color: const Color(0xFF0C202A),
                        fontSize: sizing.caption * 0.9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountBar extends StatelessWidget {
  const _AmountBar({
    required this.amount,
    required this.sizing,
    required this.onAmount,
  });

  final int amount;
  final ShopSizing sizing;
  final ValueChanged<int> onAmount;

  @override
  Widget build(BuildContext context) {
    final s = sizing;
    final h = s.amountRowH;
    final btn = s.unitSize;
    return Container(
      height: h,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xE33A261A),
        borderRadius: BorderRadius.circular(s.cardRadius),
        border: Border.all(
          color: ShopDisplayPanel.gold.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          Text(
            '바꿀 만능 개수',
            style: TextStyle(
              color: ShopDisplayPanel.cream,
              fontSize: s.body,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final n in StarEconomy.exchangeRedAmounts) ...[
                    _UnitChip(
                      key: ValueKey('shop-exchange-unit-$n'),
                      label: '$n',
                      selected: amount == n,
                      size: btn,
                      radius: s.btnRadius,
                      fontSize: s.unitLabel,
                      onTap: () => onAmount(n),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const SizedBox(width: 6),
                  _UnitChip(
                    key: const ValueKey('shop-exchange-minus'),
                    label: '−',
                    selected: false,
                    size: btn,
                    radius: s.btnRadius,
                    fontSize: s.cardName,
                    onTap: () => onAmount(amount > 1 ? amount - 1 : 1),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    key: const ValueKey('shop-exchange-amount'),
                    width: s.stepperValueW,
                    height: btn,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF18100A),
                      borderRadius: BorderRadius.circular(s.btnRadius),
                      border: Border.all(
                        color: ShopDisplayPanel.gold.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Text(
                      '$amount',
                      style: TextStyle(
                        color: ShopDisplayPanel.ivory,
                        fontSize: s.cardName,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _UnitChip(
                    key: const ValueKey('shop-exchange-plus'),
                    label: '+',
                    selected: false,
                    size: btn,
                    radius: s.btnRadius,
                    fontSize: s.cardName,
                    onTap: () => onAmount(amount + 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip({
    super.key,
    required this.label,
    required this.selected,
    required this.size,
    required this.radius,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double size;
  final double radius;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ShopDisplayPanel.gold : const Color(0xFF483022),
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          constraints: BoxConstraints(minWidth: size, minHeight: size),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: selected
                ? null
                : Border.all(
                    color: ShopDisplayPanel.gold.withValues(alpha: 0.45),
                  ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? ShopDisplayPanel.navyBtn
                  : ShopDisplayPanel.ivory,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewBox extends StatelessWidget {
  const _PreviewBox({
    required this.target,
    required this.redStars,
    required this.afterRed,
    required this.owned,
    required this.afterOwned,
    required this.amount,
    required this.got,
    required this.short,
    required this.sizing,
  });

  final StarKind target;
  final int redStars;
  final int afterRed;
  final int owned;
  final int afterOwned;
  final int amount;
  final int got;
  final bool short;
  final ShopSizing sizing;

  @override
  Widget build(BuildContext context) {
    final s = sizing;
    final afterRedLabel = afterRed < 0 ? '부족' : '$afterRed';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(const Color(0xFF483022), ShopDisplayPanel.sky, 0.10)!,
            Color.lerp(const Color(0xFF281810), ShopDisplayPanel.sky, 0.08)!,
          ],
        ),
        border: Border.all(
          color: ShopDisplayPanel.sky.withValues(alpha: 0.7),
          width: 1.6,
        ),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '미리보기',
              style: TextStyle(
                color: ShopDisplayPanel.muted,
                fontSize: s.caption,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _PreviewSide(
                    leading: RainbowStarIcon(size: s.starIcon * 0.7),
                    caption: '만능',
                    value: '$redStars  →  $afterRedLabel',
                    color: ShopDisplayPanel.ivory,
                    sizing: s,
                  ),
                ),
                Text(
                  '→',
                  style: TextStyle(
                    color: ShopDisplayPanel.gold,
                    fontSize: s.previewNum,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Expanded(
                  child: _PreviewSide(
                    leading: Icon(
                      Icons.star_rounded,
                      size: s.starIcon * 0.7,
                      color: target.color,
                    ),
                    caption: target.shortKo,
                    value: '$owned  →  $afterOwned',
                    color: target.color,
                    sizing: s,
                  ),
                ),
              ],
            ),
          ),
          Text(
            short
                ? '만능 별이 ${amount - redStars}개 더 필요해요'
                : '만능 $amount개로 ${target.shortKo} $got개를 받아요',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: short ? const Color(0xFFFFB4A8) : ShopDisplayPanel.cream,
              fontSize: s.body,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewSide extends StatelessWidget {
  const _PreviewSide({
    required this.leading,
    required this.caption,
    required this.value,
    required this.color,
    required this.sizing,
  });

  final Widget leading;
  final String caption;
  final String value;
  final Color color;
  final ShopSizing sizing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        leading,
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                caption,
                style: TextStyle(
                  color: ShopDisplayPanel.muted,
                  fontSize: sizing.body,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: sizing.previewNum,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubscriptionTab extends StatelessWidget {
  const _SubscriptionTab({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xE3483022), Color(0xE2281810)],
        ),
        border: Border.all(
          color: ShopDisplayPanel.mint.withValues(alpha: 0.55),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: child,
      ),
    );
  }
}

/// 관리자 테스트 충전. 버튼은 가로 한 행.
class ShopTestChargeRow extends StatelessWidget {
  const ShopTestChargeRow({
    super.key,
    required this.amounts,
    required this.onGrant,
  });

  final List<int> amounts;
  final ValueChanged<int> onGrant;

  @override
  Widget build(BuildContext context) {
    final s = ShopSizing.of(context);
    return Row(
      children: [
        Text(
          '테스트',
          style: TextStyle(
            color: ShopDisplayPanel.muted,
            fontSize: s.caption,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final n in amounts) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: OutlinedButton(
                      key: ValueKey('shop-test-grant-$n'),
                      onPressed: () => onGrant(n),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orangeAccent,
                        side: const BorderSide(color: Colors.orangeAccent),
                        minimumSize: const Size(48, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text('+$n'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
