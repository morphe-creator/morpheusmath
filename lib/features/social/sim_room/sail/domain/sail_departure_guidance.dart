/// Departure guidance reports observable prices, not a simulated future price.
import 'sail_engine.dart';
import 'sail_models.dart';

enum SailDeparturePriceSource { current, rumor, unknown }

typedef SailDeparturePrice = ({
  String goodId,
  int? unitPrice,
  SailDeparturePriceSource source,
  double? ageDays,
});

List<SailDeparturePrice> sailDeparturePrices(
  SailEngine engine,
  SailPlan plan,
  int nowMs,
) => [
  if (plan.autoSell)
    for (final line in plan.cargo.entries)
      if (line.value > 0)
        _observedPrice(engine.quote(plan.dest, line.key, nowMs)),
];

SailDeparturePrice _observedPrice(SailQuote quote) => (
  goodId: quote.goodId,
  unitPrice: quote.sell,
  source: quote.sell == null
      ? SailDeparturePriceSource.unknown
      : quote.known
      ? SailDeparturePriceSource.current
      : SailDeparturePriceSource.rumor,
  ageDays: quote.infoAgeDays,
);

String sailDepartureChecklist({
  required bool autoSell,
  required int crates,
  required List<SailDeparturePrice> prices,
}) {
  if (crates <= 0) return '화물을 넣으면 목적지 시세를 확인할 수 있어요.';
  if (!autoSell) return '창고로 보낼 화물이에요. 지금 계획에는 판매 수입이 없어요.';
  if (prices.any((p) => p.source == SailDeparturePriceSource.unknown)) {
    return '목적지 시세가 없는 품목이 있어요. 순이익을 계산할 수 없어요.';
  }
  if (prices.any((p) => p.source == SailDeparturePriceSource.rumor)) {
    return '구매한 시세 소문을 포함한 참고값이에요. 도착할 때의 가격은 달라질 수 있어요.';
  }
  return '목적지의 현재 시세를 기준으로 계산해요. 도착할 때의 가격은 달라질 수 있어요.';
}
