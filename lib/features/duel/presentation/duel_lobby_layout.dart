import 'dart:math';

/// 대기실 프로필 열 수.
///
/// 4명까지는 한 줄(2인은 왼쪽·오른쪽)이고, 5명째부터 다음 줄에 둔다.
/// 화면이 좁아도 열을 줄이지 않고 칸만 작아진다.
int duelLobbySlotColumns(int slotCount) {
  if (slotCount <= 1) return 1;
  return min(4, slotCount);
}
