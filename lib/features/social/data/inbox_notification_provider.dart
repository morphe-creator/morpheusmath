import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';

/// 로비 메시지 버튼 배지에 쓰는 읽지 않은 알림 개수.
/// 받은 친구·선생님 신청, 받지 않은 선물, 읽지 않은 진도 메일을 합친다.
final inboxNotificationCountProvider = FutureProvider<int>((ref) async {
  final account = ref.watch(googleAccountProvider);
  if (account == null) return 0;
  final claimed =
      (ref
              .watch(sharedPreferencesProvider)
              .getStringList(StorageKeys.claimedGiftMailIds) ??
          const <String>[])
          .toSet();
  return ref
      .watch(friendRepositoryProvider)
      .countUnreadNotifications(locallyClaimed: claimed);
});
