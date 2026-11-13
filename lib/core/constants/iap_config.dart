import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';

/// 인앱 결제(IAP) 상품 ID · 테스트 충전 정책.
///
/// Play Console / App Store Connect 에 아래 productId 를 등록해야 실제 결제가 됩니다.
/// (앱 패키지: com.morpheus_academy.app)
///
/// **별 패키지**: 소모성(consumable) 인앱 상품
///
/// **선생님 구독 (기본)**: 구독(subscription) — product id [teacherMonthlyProductId]
///   Play Console 설정 요약:
///   1) Play Console → 앱 → 수익 창출 → 구독 → 만들기
///   2) 제품 ID: teacher_monthly  (변경 불가 — 앱과 동일해야 함)
///   3) 이름 예: 선생님 월간 구독 / 설명: 숙제를 보낼 때 노란별이 빠지지 않음
///   4) 기본 요금제: 매월 자동 갱신, 가격 ₩6,900 (또는 스토어 현지 가격)
///   5) 활성화 후 라이선스 테스터로 결제 검증
///
/// **학생 좌석 +10 애드온**: [teacherSeats10ProductId] (`teacher_seats_10`)
///   예전 상품. 학생 연결 인원은 더 이상 막지 않고, 구매 복원만 유지한다.
///   가격 ₩3,300/월 · 선생님당 1개까지 (기록용)
///   Play Console 설정 요약 (v1):
///   1) 구독으로 제품 ID `teacher_seats_10` 생성
///   2) 기본 요금제: 매월 ₩3,300
///   3) Play 구독은 같은 ID를 동시에 두 개 가질 수 없으므로 팩은 최대 1개.
///      더 많은 좌석이 필요해지면 `teacher_seats_20` 등 단계 SKU를 별도 추가 (v1 미구현)
///   4) 구매 시 팩 1로 저장, 복원에서 미검출이면 0으로 해제 (해지 반영)
abstract final class IapConfig {
  /// Play Console 구독 제품 ID (사용자 등록 필요). 기본 10좌석 포함.
  static const teacherMonthlyProductId = 'teacher_monthly';

  /// 예전 좌석 팩. 학생 연결을 막지 않는다. 상품 ID는 기존 구매 복원용으로 남긴다.
  static const teacherSeats10ProductId = 'teacher_seats_10';

  /// 기본 구독에 포함되는 학생 좌석 수.
  static const teacherBaseSeatCount = 10;

  /// 미구독 선생님이 연결하고 숙제를 보낼 수 있는 학생 수.
  static const teacherFreeSeatCount = 3;

  /// 좌석 팩 1개당 추가 좌석 수.
  static const teacherSeatsPerPack = 10;

  /// 선생님 한 명이 가질 수 있는 좌석 팩 최대 개수 (Play 구독은 동일 ID 1개).
  static const teacherMaxSeatPacks = 1;

  /// 구독 선생님의 최대 좌석 수 (기본 10 + 팩 1개 × 10 = 20).
  static const teacherMaxSeatCount =
      teacherBaseSeatCount + teacherMaxSeatPacks * teacherSeatsPerPack;

  /// 미구독 선생님이 무료로 쓸 수 있는 숙제 보내기 횟수 (계정당, 전송 1번 = 1회).
  static const freeHomeworkSendLimit = 10;

  /// 스토어 미조회 시 UI 폴백 가격 라벨.
  /// MEMORY: teacher fallback price 6900 (Play Console 실가격과 맞출 것).
  static const teacherMonthlyFallbackPriceLabel = '월 6,900원';

  /// 좌석 팩 폴백 라벨.
  static const teacherSeats10FallbackPriceLabel = '+10명 · 월 3,300원';

  /// 스토어 상품 ID = 별 패키지 ∪ 선생님 월간 구독 ∪ 좌석 팩
  static Set<String> get productIds => {
        ...ShopCatalog.starPacks.map((p) => p.id),
        teacherMonthlyProductId,
        teacherSeats10ProductId,
      };

  /// 상품 등록·조회 상태는 구매 가능 여부에만 사용한다.
  /// 미등록 상품이 있어도 교실과 문제 풀이 진입을 막지 않는다.
  static const Set<String> learningGateProductIds = <String>{};

  static bool isTeacherSubscriptionProduct(String productId) =>
      productId == teacherMonthlyProductId;

  static bool isTeacherSeatPackProduct(String productId) =>
      productId == teacherSeats10ProductId;

  /// true면 상점 UI에 「테스트 별 충전」 섹션 표시.
  /// 출시 스토어 빌드에서는 **false** 로 두는 것을 권장.
  ///
  /// 현재: 디버그 빌드이거나 [allowTestStarChargeInRelease] 가 true 이면 **빌드 플래그만** 켠다.
  /// 실제 표시·지급은 관리자 계정에서만 ([ShopService.showTestStarCharge]).
  static const allowTestStarChargeInRelease = false;

  static bool get showTestStarCharge =>
      kDebugMode || allowTestStarChargeInRelease;

  /// 테스트 충전 프리셋 (실제 결제 없음).
  static const testChargeAmounts = <int>[10, 50, 100, 500];

  static bool get isStorePlatform {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }
}
