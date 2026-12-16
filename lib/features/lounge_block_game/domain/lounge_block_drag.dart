/// 손패 드래그 위치 → 보드 칸 계산(화면과 분리된 순수 함수, 단위 테스트용).
///
/// 손가락에 가리지 않게 손패를 살짝 위로 들어 보여 주는데, 예전에는 들어 올리는 높이가
/// 1.2칸이라 1칸 타일을 맨 아래줄(row 7)에 놓으려면 손가락이 보드 밖으로 나가야 했다
/// (보드 밖이면 드롭이 안 받아진다). 높이 1짜리는 0.5칸만 들고, 보드 아래/오른쪽
/// 가장자리 근처에서는 마지막 줄로 붙도록 보정한다.
library;

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';

/// 손패를 손가락 위로 들어 올리는 높이(칸 단위).
double loungeDragLiftCells(int pieceHeight) => pieceHeight <= 1 ? 0.5 : 1.0;

/// 아래 가장자리 보정 폭(칸). 마지막 줄 바로 위 이만큼까지 오면 마지막 줄로 붙인다.
const double loungeDragBottomSnap = 0.25;

/// [topLeftInCells]: 드래그 중인 손패 왼쪽 위 모서리의 보드 기준 위치(칸 단위,
/// 즉 로컬 픽셀 / 칸 크기). 놓을 앵커 칸을 돌려준다.
///
/// - 보통은 가장 가까운 칸으로 반올림한다.
/// - 아래쪽: 마지막으로 놓을 수 있는 행(`boardSize - pieceHeight`)보다
///   [loungeDragBottomSnap]만큼 덜 내려와도, 1.5칸 넘게 지나쳐도 그 행으로 붙인다.
/// - 위·왼쪽·오른쪽: 1.5칸 이내로 넘치면 가장자리 행/열로 붙인다.
LoungeBlockPos loungeDragAnchor({
  required double topLeftXCells,
  required double topLeftYCells,
  required int pieceWidth,
  required int pieceHeight,
  int boardSize = LoungeBlockRules.boardSize,
}) {
  int axis(double raw, int span, {required bool bottomAssist}) {
    final maxA = boardSize - span;
    if (maxA < 0) return raw.round();
    final lowEdge = maxA - 0.5 - (bottomAssist ? loungeDragBottomSnap : 0);
    if (raw >= lowEdge && raw <= maxA + 1.5) return maxA;
    if (raw < -0.5 && raw >= -1.5) return 0;
    return raw.round();
  }

  return LoungeBlockPos(
    axis(topLeftXCells, pieceWidth, bottomAssist: false),
    axis(topLeftYCells, pieceHeight, bottomAssist: true),
  );
}
