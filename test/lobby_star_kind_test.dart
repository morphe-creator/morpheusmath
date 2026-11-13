import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';

void main() {
  test('로비 굴림 0은 노랑 별, 1부터 10은 하늘 별', () {
    expect(StarEconomy.lobbyRollSpan, 11);
    expect(StarEconomy.lobbyBlueWeight, 10);
    expect(StarEconomy.lobbyYellowWeight, 1);
    expect(StarEconomy.dailyLoginBlueReward, 3);
    expect(StarEconomy.vocabReanalysisYellowCost, 1);
    expect(StarEconomy.lobbyStarKind(0), StarKind.yellow);
    expect(StarEconomy.lobbyStarKind(-1), StarKind.yellow);
    for (var roll = 1; roll < StarEconomy.lobbyRollSpan; roll++) {
      expect(StarEconomy.lobbyStarKind(roll), StarKind.blue);
    }
  });
}
