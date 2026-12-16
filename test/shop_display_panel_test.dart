import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:morpheusmath/features/shop/presentation/widgets/shop_display_panel.dart';

List<ShopPackOffer> _offers() {
  return [
    for (final p in ShopCatalog.starPacks)
      ShopPackOffer(pack: p, priceLabel: p.formattedPrice),
  ];
}

const _allPackIds = [
  'stars_75',
  'stars_150',
  'stars_300',
  'stars_600',
  'stars_2200',
  'stars_4000',
  'stars_8500',
];

Finder _packCard(String id) => find.byKey(ValueKey('shop-pack-$id'));

Future<void> _scrollPackIntoView(WidgetTester tester, String id) async {
  final target = _packCard(id);
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      80,
      scrollable: find.descendant(
        of: find.byType(GridView),
        matching: find.byType(Scrollable),
      ),
    );
  } else {
    await tester.ensureVisible(target);
  }
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('별 충전 탭에 일곱 팩과 광고 카드, 가성비·대용량 뱃지가 보인다', (tester) async {
    await _pumpPanel(tester, size: const Size(1280, 1400));
    expect(find.text('별 충전'), findsOneWidget);
    expect(find.text('별 교환'), findsOneWidget);
    expect(find.text('구독'), findsOneWidget);
    for (final amount in [75, 150, 300, 600, 2200, 4000, 8500]) {
      expect(find.text('$amount개'), findsOneWidget);
    }
    expect(find.text('1,500원'), findsOneWidget);
    expect(find.text('10,000원'), findsOneWidget);
    expect(find.text('33,000원'), findsOneWidget);
    expect(find.text('55,000원'), findsOneWidget);
    expect(find.text('110,000원'), findsOneWidget);
    expect(find.text('가성비'), findsOneWidget);
    expect(find.text('대용량'), findsOneWidget);
    expect(find.text('광고 보고 만능 받기'), findsOneWidget);
    expect(find.text('한 편당 만능 2개'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-ad-card')), findsOneWidget);
    expect(find.text('광고 보고 호롱의 구슬 받기'), findsOneWidget);
    expect(find.text('한 편당 1개 · 오늘 3/3 남음'), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-orb-ad-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('팩과 광고 카드를 누르면 콜백이 불린다', (tester) async {
    StarPack? bought;
    var ads = 0;
    var orbAds = 0;
    await _pumpPanel(
      tester,
      onBuyPack: (p) => bought = p,
      onWatchAd: () => ads++,
      onWatchOrbAd: () => orbAds++,
    );
    await tester.tap(find.byKey(const ValueKey('shop-pack-stars_75')));
    await tester.pump();
    expect(bought?.id, 'stars_75');
    await tester.tap(find.byKey(const ValueKey('shop-ad-card')));
    await tester.pump();
    expect(ads, 1);
    await tester.tap(find.byKey(const ValueKey('shop-orb-ad-card')));
    await tester.pump();
    expect(orbAds, 1);
  });

  testWidgets('구슬 광고를 모두 받으면 카드가 비활성화된다', (tester) async {
    var orbAds = 0;
    await _pumpPanel(
      tester,
      onWatchOrbAd: () => orbAds++,
      orbAdSubtitle: '오늘 받을 수 있는 구슬을 모두 받았어요.',
      orbAdEnabled: false,
    );
    expect(find.text('오늘 받을 수 있는 구슬을 모두 받았어요.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shop-orb-ad-card')));
    await tester.pump();
    expect(orbAds, 0);
  });

  testWidgets('넓은 충전 탭은 4열 그리드로 일곱 상품을 정사각형으로 표시한다', (tester) async {
    await _pumpPanel(tester, size: const Size(1280, 1400));
    final cards = [for (final id in _allPackIds) _packCard(id)];
    for (final card in cards) {
      expect(card, findsOneWidget);
      final size = tester.getSize(card);
      expect(size.width, closeTo(size.height, 0.5));
    }

    final firstRowY = tester.getTopLeft(cards[0]).dy;
    for (final card in cards.take(4)) {
      expect(tester.getTopLeft(card).dy, closeTo(firstRowY, 0.5));
    }
    final secondRowY = tester.getTopLeft(cards[4]).dy;
    expect(secondRowY, greaterThan(firstRowY));
    for (final card in cards.skip(4)) {
      expect(tester.getTopLeft(card).dy, closeTo(secondRowY, 0.5));
    }

    final firstStar = find.descendant(
      of: cards.first,
      matching: find.byType(RainbowStarIcon),
    );
    expect(firstStar, findsOneWidget);
    expect(
      tester.getCenter(firstStar).dy,
      closeTo(tester.getCenter(find.text('75개')).dy, 1),
    );
    expect(find.text('만능 별'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('낮은 넓은 화면에서도 일곱 번째 팩까지 스크롤되고 넘치지 않는다', (tester) async {
    await _pumpPanel(tester, size: const Size(1280, 800));
    await _scrollPackIntoView(tester, 'stars_8500');
    expect(_packCard('stars_8500'), findsOneWidget);
    expect(find.text('8500개'), findsOneWidget);
    expect(find.text('110,000원'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('좁은 충전 탭은 두 열의 정사각형 상품으로 줄바꿈한다', (tester) async {
    await _pumpPanel(tester, size: const Size(390, 844));
    final firstCards = [
      for (final id in ['stars_75', 'stars_150', 'stars_300', 'stars_600'])
        _packCard(id),
    ];

    for (final card in firstCards) {
      final size = tester.getSize(card);
      expect(size.width, closeTo(size.height, 0.5));
    }
    expect(
      tester.getTopLeft(firstCards[0]).dy,
      closeTo(tester.getTopLeft(firstCards[1]).dy, 0.5),
    );
    expect(
      tester.getTopLeft(firstCards[2]).dy,
      closeTo(tester.getTopLeft(firstCards[3]).dy, 0.5),
    );
    expect(
      tester.getTopLeft(firstCards[2]).dy,
      greaterThan(tester.getTopLeft(firstCards[0]).dy),
    );

    await _scrollPackIntoView(tester, 'stars_8500');
    for (final id in ['stars_2200', 'stars_4000', 'stars_8500']) {
      await _scrollPackIntoView(tester, id);
      final size = tester.getSize(_packCard(id));
      expect(size.width, closeTo(size.height, 0.5), reason: id);
    }
    expect(
      tester.getTopLeft(_packCard('stars_2200')).dy,
      closeTo(tester.getTopLeft(_packCard('stars_4000')).dy, 0.5),
    );
    expect(
      tester.getTopLeft(_packCard('stars_8500')).dy,
      greaterThan(tester.getTopLeft(_packCard('stars_2200')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('별 교환 탭은 큰 카드·한 행 단위 버튼·미리보기·교환하기를 보여 준다', (tester) async {
    var exchanged = 0;
    await _pumpPanel(tester, onExchange: () => exchanged++);
    await tester.tap(find.byKey(const ValueKey('shop-tab-exchange')));
    await tester.pumpAndSettle();

    expect(find.text('만능으로 바꿔 쓰기'), findsOneWidget);
    expect(find.text('하늘 별'), findsOneWidget);
    expect(find.text('노랑 별'), findsOneWidget);
    expect(find.text('바꿀 만능 개수'), findsOneWidget);
    expect(find.text('미리보기'), findsOneWidget);
    expect(find.text('교환하기'), findsOneWidget);
    expect(find.text('만능 5개로 하늘 15개를 받아요'), findsOneWidget);
    expect(find.text('5  →  0'), findsOneWidget);
    expect(find.text('2  →  17'), findsOneWidget);

    final unitYs = [
      for (final n in StarEconomy.exchangeRedAmounts)
        tester.getCenter(find.byKey(ValueKey('shop-exchange-unit-$n'))).dy,
    ];
    final minusY = tester
        .getCenter(find.byKey(const ValueKey('shop-exchange-minus')))
        .dy;
    final plusY = tester
        .getCenter(find.byKey(const ValueKey('shop-exchange-plus')))
        .dy;
    for (final y in [...unitYs, minusY, plusY]) {
      expect((y - unitYs.first).abs(), lessThan(8));
    }

    await tester.tap(find.byKey(const ValueKey('shop-exchange-submit')));
    await tester.pump();
    expect(exchanged, 1);
  });

  testWidgets('폰에서도 단위·스테퍼 터치 영역은 48 이상이다', (tester) async {
    await _pumpPanel(
      tester,
      size: const Size(800, 360),
      startTab: ShopShelfTab.exchange,
    );
    for (final key in const [
      ValueKey('shop-exchange-unit-1'),
      ValueKey('shop-exchange-unit-5'),
      ValueKey('shop-exchange-unit-10'),
      ValueKey('shop-exchange-unit-100'),
      ValueKey('shop-exchange-minus'),
      ValueKey('shop-exchange-plus'),
    ]) {
      final box = tester.getSize(find.byKey(key));
      expect(box.height, greaterThanOrEqualTo(48), reason: '$key height');
      expect(box.width, greaterThanOrEqualTo(48), reason: '$key width');
    }
  });

  testWidgets('개수를 바꾸면 미리보기가 바뀌고, 부족하면 교환하기가 비활성이다', (tester) async {
    var exchanged = 0;
    await _pumpPanel(tester, onExchange: () => exchanged++);
    await tester.tap(find.byKey(const ValueKey('shop-tab-exchange')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('shop-exchange-unit-100')));
    await tester.pumpAndSettle();
    expect(find.textContaining('만능 별이 95개 더 필요해요'), findsOneWidget);

    final submit = tester.widget<FilledButton>(
      find.byKey(const ValueKey('shop-exchange-submit')),
    );
    expect(submit.onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('shop-exchange-submit')));
    await tester.pump();
    expect(exchanged, 0);
  });

  testWidgets('노랑 별을 고르면 비율과 미리보기가 1:1로 바뀐다', (tester) async {
    await _pumpPanel(tester, startTab: ShopShelfTab.exchange);
    await tester.tap(find.byKey(const ValueKey('shop-exchange-yellow')));
    await tester.pumpAndSettle();
    expect(find.text('만능 5개로 노랑 5개를 받아요'), findsOneWidget);
    expect(find.text('8  →  13'), findsOneWidget);
  });

  testWidgets('구독 탭은 구독 슬롯을 보여 준다', (tester) async {
    await _pumpPanel(tester);
    await tester.tap(find.byKey(const ValueKey('shop-tab-subscription')));
    await tester.pumpAndSettle();
    expect(find.text('선생님 구독 패널'), findsOneWidget);
    expect(find.text('광고 보고 만능 받기'), findsNothing);
    expect(find.text('광고 보고 호롱의 구슬 받기'), findsNothing);
  });
}

Future<void> _pumpPanel(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  ShopShelfTab startTab = ShopShelfTab.charge,
  ValueChanged<StarPack>? onBuyPack,
  VoidCallback? onWatchAd,
  VoidCallback? onWatchOrbAd,
  VoidCallback? onExchange,
  String orbAdSubtitle = '한 편당 1개 · 오늘 3/3 남음',
  bool orbAdEnabled = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  var tab = startTab;
  var target = StarKind.blue;
  var amount = 5;
  const red = 5;
  const blue = 2;
  const yellow = 8;

  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      home: Scaffold(
        backgroundColor: const Color(0xFF120B09),
        body: RepaintBoundary(
          key: const ValueKey('shop-shot'),
          child: ColoredBox(
            color: const Color(0xFF120B09),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: StatefulBuilder(
                  builder: (context, setLocal) {
                    final can = amount > 0 && red >= amount;
                    final panel = ShopDisplayPanel(
                      tab: tab,
                      onTabChanged: (t) => setLocal(() => tab = t),
                      redStars: red,
                      blueStars: blue,
                      yellowStars: yellow,
                      packs: _offers(),
                      onBuyPack: onBuyPack ?? (_) {},
                      onWatchAd: onWatchAd ?? () {},
                      adSubtitle: '한 편당 만능 ${ShopCatalog.adRewardStars}개',
                      onWatchOrbAd: onWatchOrbAd,
                      orbAdSubtitle: orbAdSubtitle,
                      orbAdEnabled: orbAdEnabled,
                      exchangeTarget: target,
                      exchangeAmount: amount,
                      onExchangeTarget: (k) => setLocal(() => target = k),
                      onExchangeAmount: (n) =>
                          setLocal(() => amount = n < 1 ? 1 : n),
                      onExchange: can ? (onExchange ?? () {}) : null,
                      subscription: const Text(
                        '선생님 구독 패널',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                    return panel;
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
