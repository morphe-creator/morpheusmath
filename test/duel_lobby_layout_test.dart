import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_layout.dart';

void main() {
  test('4명까지는 한 줄이고 5명째부터 다음 줄이다', () {
    expect(duelLobbySlotColumns(1), 1);
    expect(duelLobbySlotColumns(2), 2);
    expect(duelLobbySlotColumns(4), 4);
    expect(duelLobbySlotColumns(5), 4);
    expect(duelLobbySlotColumns(8), 4);
  });
}
