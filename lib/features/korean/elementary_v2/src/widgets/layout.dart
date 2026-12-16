/// 초1~2 놀이형 그림책 국어 시범 — 폰/태블릿 공용 브레이크포인트.
///
/// 태블릿 판정: 짧은 변 ≥ 600dp (Material compact/medium 경계).
/// 폰 가로(예: 844×390, 800×480, 960×540)는 한 화면에 압축하고,
/// 태블릿(예: 1280×800, 1024×768, 1194×834)은 그림 영역을 키우고
/// 선택지·말풍선·블록을 옆/아래에 넉넉히 두며 터치 타깃과 글자를 키운다.
/// 다만 높이가 짧은 태블릿·큰 글자 배율에서는 핵심 버튼·카드가 잘리지 않게 세로를 조인다.
library;

import 'package:flutter/material.dart';

class ElemKoBreak {
  const ElemKoBreak(this.size, {this.textScaler = TextScaler.noScaling});

  /// 짧은 변이 이 값 이상이면 태블릿.
  static const double tabletShortestSide = 600;

  final Size size;
  final TextScaler textScaler;

  static ElemKoBreak of(BuildContext context) => ElemKoBreak(
        MediaQuery.sizeOf(context),
        textScaler: MediaQuery.textScalerOf(context),
      );

  static ElemKoBreak fromConstraints(BoxConstraints c, {TextScaler textScaler = TextScaler.noScaling}) {
    final w = c.maxWidth;
    final h = c.maxHeight.isFinite ? c.maxHeight : w;
    return ElemKoBreak(Size(w, h), textScaler: textScaler);
  }

  double get textScale => textScaler.scale(10) / 10;

  /// 짧은 변 ≥ 600dp.
  bool get isTablet => size.shortestSide >= tabletShortestSide;
  bool get isPhone => !isTablet;
  bool get isLandscape => size.width > size.height;

  /// 폰 가로 — 선택지·문장 카드를 스크롤 없이 한 화면에 넣기 위해 가장 촘촘하게.
  bool get isPhoneLandscape => isPhone && isLandscape;

  /// 높이가 짧거나 글자가 큰 태블릿 — 그림은 크게 유지하되 세로 여백을 줄인다.
  bool get isTightTablet => isTablet && (size.height <= 840 || textScale >= 1.25);

  bool get isTight => isPhoneLandscape || isTightTablet;

  /// 그림 | 패널을 가로로 나란히 둘지.
  /// 폰은 기존처럼 충분히 넓은 가로에서만, 태블릿은 가로가 세로보다 조금 넓을 때부터.
  bool get splitSideBySide {
    if (isTablet) {
      return size.width >= 800 && size.width >= size.height * 1.05;
    }
    return size.width >= 700 && size.width > size.height * 1.15;
  }

  /// 폰 기준 글자 크기. 태블릿은 키우고, 폰 가로·짧은 화면은 줄이며,
  /// 텍스트 배율이 크면 핵심 요소가 뷰포트 안에 남도록 한 번 더 보정한다.
  double type(double phone) {
    double s;
    if (isPhoneLandscape) {
      s = phone * 0.78;
    } else if (isTablet) {
      s = phone * (isTightTablet ? 1.08 : 1.15);
    } else {
      s = phone;
    }
    if (textScale >= 1.25 && (isPhone || isTightTablet)) {
      s *= 1.1 / textScale;
    }
    return s;
  }

  double get spaceSm => isPhoneLandscape ? 4 : (isTightTablet ? 8 : (isTablet ? 12 : 8));
  double get spaceMd => isPhoneLandscape ? 4 : (isTightTablet ? 8 : (isTablet ? 14 : 10));
  double get spaceLg => isPhoneLandscape ? 6 : (isTightTablet ? 10 : (isTablet ? 16 : 12));

  double get buttonH => isPhoneLandscape ? 48 : (isPhonePortrait ? 52 : (isTightTablet ? 64 : (isTablet ? 76 : 64)));
  double get choiceH => isPhoneLandscape ? 46 : (isTightTablet ? 64 : (isTablet ? 80 : 68));
  double get choiceW => isPhoneLandscape ? 0 : (isTablet ? 160 : 150);
  double get blockH => isPhoneLandscape ? 40 : (isPhonePortrait ? 40 : (isTightTablet ? 56 : (isTablet ? 66 : 54)));
  bool get isPhonePortrait => isPhone && !isLandscape;

  double get slotMinH => isPhoneLandscape ? 48 : (isPhonePortrait ? 50 : (isTightTablet ? 62 : (isTablet ? 72 : 60)));
  double get slotMinW => isPhoneLandscape ? 72 : (isPhonePortrait ? 70 : (isTightTablet ? 104 : (isTablet ? 120 : 96)));
  double get ttsMin => isPhone ? 44 : (isTablet ? 72 : 56);
  double get icon => isPhoneLandscape ? 24 : (isTablet ? 36 : 30);
  double get avatar => isPhoneLandscape ? 34 : (isPhonePortrait ? 40 : (isTablet ? 64 : 52));
  double get headerTitle => isPhoneLandscape ? 15 : (isTablet ? 23 : 17);
  double get headerTitleWide => isPhoneLandscape ? 16 : (isTablet ? 24 : 21);
  double get headerPadV => isPhoneLandscape ? 4 : 8;
  double get labelColW => isPhoneLandscape ? 52 : (isTablet ? 92 : 74);

  EdgeInsets get cardPad => isPhoneLandscape
      ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
      : (isPhonePortrait
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
          : (isTightTablet ? const EdgeInsets.fromLTRB(12, 10, 12, 10) : const EdgeInsets.all(14)));

  EdgeInsets get artInset => isPhoneLandscape
      ? const EdgeInsets.fromLTRB(10, 2, 6, 8)
      : (isTablet ? const EdgeInsets.fromLTRB(12, 4, 8, 8) : const EdgeInsets.fromLTRB(16, 4, 8, 12));
  EdgeInsets get panelInset => isPhoneLandscape
      ? const EdgeInsets.fromLTRB(4, 2, 8, 6)
      : (isTightTablet ? const EdgeInsets.fromLTRB(8, 4, 12, 8) : const EdgeInsets.fromLTRB(12, 6, 16, 12));
  EdgeInsets get stackInset => isPhoneLandscape
      ? const EdgeInsets.fromLTRB(10, 2, 10, 8)
      : (isTablet ? const EdgeInsets.fromLTRB(24, 8, 24, 28) : const EdgeInsets.fromLTRB(14, 4, 14, 20));

  /// 태블릿에서는 그림 칸을 더 넓히되, 짧은 화면에서는 패널에 조금 더 자리를 준다.
  int artFlexFor(int requested) {
    if (isPhoneLandscape) return requested;
    if (isTightTablet) return requested + 2;
    return isTablet ? requested + 3 : requested;
  }

  int panelFlexFor(int requested) {
    if (isTightTablet || isPhoneLandscape) return requested;
    return isTablet ? (requested - 1).clamp(8, 20) : requested;
  }

  /// 그림+조립판이 같이 있을 때 그림이 차지하는 높이 비율.
  double get artWithFooterFraction => isPhoneLandscape ? 0.50 : (isTablet ? 0.78 : 0.6);

  /// 본문 행간. 폰 가로에서는 줄을 붙여 높이를 줄인다.
  double get bodyHeight => isPhoneLandscape ? 1.25 : 1.4;
  double get sentenceHeight => isPhoneLandscape ? 1.35 : 1.7;
}
