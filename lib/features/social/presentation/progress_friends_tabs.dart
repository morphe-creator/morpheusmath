import 'package:morpheusmath/core/router/app_router.dart';

/// `/progress-friends?tab=` 값. 로비 도크와 화면 탭을 같은 이름으로 맞춘다.
abstract final class ProgressFriendsTabs {
  static const connect = 'connect';
  static const inbox = 'inbox';
  static const roster = 'roster';
  static const students = 'students';
  static const achievements = 'achievements';

  static const all = <String>[connect, inbox, roster, students, achievements];

  /// 모르는 값이면 null.
  static int? indexOf(String? tab) {
    if (tab == null || tab.isEmpty) return null;
    final i = all.indexOf(tab);
    return i < 0 ? null : i;
  }

  static String path(String tab) => '${AppRoutes.progressFriends}?tab=$tab';
}
