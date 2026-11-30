import 'package:morpheusmath/features/social/domain/social_models.dart';

/// 우편함 알림 개수와 삭제 가능 여부를 계산한다.
class InboxNotifications {
  const InboxNotifications._();

  /// 읽지 않은 진도 메일 + 받지 않은 선물 + 받은 친구·선생님 신청.
  static int total({
    required int incomingRequests,
    required int unclaimedGifts,
    required int unreadMails,
  }) {
    final n = incomingRequests + unclaimedGifts + unreadMails;
    return n < 0 ? 0 : n;
  }

  /// 0이면 배지를 숨긴다. 99를 넘으면 99+로 표시한다.
  static String? badgeLabel(int count) {
    if (count <= 0) return null;
    if (count > 99) return '99+';
    return '$count';
  }

  /// 우편함 탭의 새 항목: 받지 않은 선물, 읽지 않은 진도 메일, 진행 중 숙제.
  static int inboxTabCount({
    required int unclaimedGifts,
    required int unreadMails,
    int assignedHomework = 0,
  }) {
    final n = unclaimedGifts + unreadMails + assignedHomework;
    return n < 0 ? 0 : n;
  }

  /// 연결 탭의 새 항목: 받은 친구·선생님 신청.
  static int connectCount({required int incomingRequests}) {
    return incomingRequests < 0 ? 0 : incomingRequests;
  }

  static bool isUnclaimedGift(
    GiftMail gift, {
    Set<String> locallyClaimed = const {},
  }) {
    return !gift.claimed && !locallyClaimed.contains(gift.id);
  }

  /// 받지 않은 선물(만능 별)은 지우지 않는다.
  static bool canDeleteGift(
    GiftMail gift, {
    Set<String> locallyClaimed = const {},
  }) {
    return !isUnclaimedGift(gift, locallyClaimed: locallyClaimed);
  }

  /// '읽은 우편 모두 삭제' 대상: 읽은 진도 메일만.
  static bool canBulkDeleteProgressMail(ProgressMail mail) => mail.read;

  /// '읽은 우편 모두 삭제' 대상: 이미 받은 선물만.
  static bool canBulkDeleteGift(
    GiftMail gift, {
    Set<String> locallyClaimed = const {},
  }) {
    return canDeleteGift(gift, locallyClaimed: locallyClaimed);
  }
}

/// 로비 소셜 배지용으로 합계를 우편함·연결로 나눈 값.
class InboxNotificationCounts {
  const InboxNotificationCounts({
    this.incomingRequests = 0,
    this.unclaimedGifts = 0,
    this.unreadMails = 0,
    this.assignedHomework = 0,
  });

  final int incomingRequests;
  final int unclaimedGifts;
  final int unreadMails;
  final int assignedHomework;

  int get connect =>
      InboxNotifications.connectCount(incomingRequests: incomingRequests);

  int get inbox => InboxNotifications.inboxTabCount(
    unclaimedGifts: unclaimedGifts,
    unreadMails: unreadMails,
    assignedHomework: assignedHomework,
  );

  int get social => connect + inbox;
}

/// 우편함 일괄삭제 계획. 받지 않은 보상이 있는 선물은 제외하고 개수만 센다.
class InboxBulkPlan {
  const InboxBulkPlan({
    this.mailIds = const [],
    this.giftIds = const [],
    this.skippedUnclaimed = 0,
  });

  /// 지울 진도 메일 id.
  final List<String> mailIds;

  /// 지울 선물 id(이미 받은 것만).
  final List<String> giftIds;

  /// 받지 않은 보상이 있어 남겨 둔 우편 수.
  final int skippedUnclaimed;

  int get deletableCount => mailIds.length + giftIds.length;
  bool get isEmpty => deletableCount == 0;

  /// 사용자가 고른 우편. 목록에 없는 id는 무시한다.
  factory InboxBulkPlan.selected({
    required Set<String> selectedMailIds,
    required Set<String> selectedGiftIds,
    required List<ProgressMail> mails,
    required List<GiftMail> gifts,
    Set<String> locallyClaimed = const {},
  }) {
    final giftIds = <String>[];
    var skipped = 0;
    for (final g in gifts) {
      if (!selectedGiftIds.contains(g.id)) continue;
      if (InboxNotifications.canBulkDeleteGift(
        g,
        locallyClaimed: locallyClaimed,
      )) {
        giftIds.add(g.id);
      } else {
        skipped++;
      }
    }
    return InboxBulkPlan(
      mailIds: [
        for (final m in mails)
          if (selectedMailIds.contains(m.id)) m.id,
      ],
      giftIds: giftIds,
      skippedUnclaimed: skipped,
    );
  }

  /// '읽은 우편 모두 삭제': 읽은 진도 메일 + 이미 받은 선물.
  factory InboxBulkPlan.readOnly({
    required List<ProgressMail> mails,
    required List<GiftMail> gifts,
    Set<String> locallyClaimed = const {},
  }) {
    final giftIds = <String>[];
    var skipped = 0;
    for (final g in gifts) {
      if (InboxNotifications.canBulkDeleteGift(
        g,
        locallyClaimed: locallyClaimed,
      )) {
        giftIds.add(g.id);
      } else {
        skipped++;
      }
    }
    return InboxBulkPlan(
      mailIds: [
        for (final m in mails)
          if (InboxNotifications.canBulkDeleteProgressMail(m)) m.id,
      ],
      giftIds: giftIds,
      skippedUnclaimed: skipped,
    );
  }
}

/// 일괄삭제 결과.
class InboxBulkDeleteResult {
  const InboxBulkDeleteResult({
    this.deletedMailIds = const [],
    this.deletedGiftIds = const [],
    this.skippedUnclaimed = 0,
  });

  final List<String> deletedMailIds;
  final List<String> deletedGiftIds;
  final int skippedUnclaimed;

  int get deleted => deletedMailIds.length + deletedGiftIds.length;
}
