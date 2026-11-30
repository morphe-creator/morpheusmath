import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';

/// 우편함·연결 배지를 나눈 알림 개수.
final inboxNotificationCountsProvider = FutureProvider<InboxNotificationCounts>(
  (ref) async {
    final account = ref.watch(googleAccountProvider);
    if (account == null) return const InboxNotificationCounts();
    final claimed =
        (ref
                    .watch(sharedPreferencesProvider)
                    .getStringList(StorageKeys.claimedGiftMailIds) ??
                const <String>[])
            .toSet();
    final repo = ref.watch(friendRepositoryProvider);
    final incoming = await repo.incomingRequests();
    final mails = await repo.listInbox();
    final gifts = await repo.listGiftInbox();
    final homework = await ref
        .watch(assignmentRepositoryProvider)
        .listMyHomework();
    return InboxNotificationCounts(
      incomingRequests: incoming.length,
      unclaimedGifts: gifts
          .where(
            (g) =>
                InboxNotifications.isUnclaimedGift(g, locallyClaimed: claimed),
          )
          .length,
      unreadMails: mails.where((m) => !m.read).length,
      assignedHomework: homework
          .where((h) => h.status == HomeworkStatus.assigned)
          .length,
    );
  },
);

/// 예전 합계(신청+선물+읽지 않은 메일). 숙제는 넣지 않아 기존 동작을 유지한다.
final inboxNotificationCountProvider = FutureProvider<int>((ref) async {
  final c = await ref.watch(inboxNotificationCountsProvider.future);
  return InboxNotifications.total(
    incomingRequests: c.incomingRequests,
    unclaimedGifts: c.unclaimedGifts,
    unreadMails: c.unreadMails,
  );
});

/// 내가 선생님인 학생이 한 명이라도 있으면 true. [FriendLink.isMyStudent] 재사용.
final isTeacherAccountProvider = FutureProvider<bool>((ref) async {
  final account = ref.watch(googleAccountProvider);
  if (account == null) return false;
  final students = await ref.watch(friendRepositoryProvider).listMyStudents();
  return students.isNotEmpty;
});
