import 'package:morpheusmath/core/router/app_router.dart';

/// /progress-friends?tab= 값. 로비 도크와 화면 탭을 같은 이름으로 맞춘다.
abstract final class ProgressFriendsTabs {
  static const status = 'status';
  static const connect = 'connect';
  static const inbox = 'inbox';
  static const roster = 'roster';
  static const students = 'students';
  static const achievements = 'achievements';

  static const all = <String>[
    status,
    connect,
    inbox,
    roster,
    students,
    achievements,
  ];

  static const studentTabs = <String>[
    status,
    connect,
    inbox,
    roster,
    achievements,
  ];

  /// 개발자·선생님 등록 계정에만 「학생관리」 탭을 노출한다.
  static List<String> visibleTabs({required bool canManageStudents}) =>
      canManageStudents ? all : studentTabs;

  /// 모르는 값이면 null.
  static int? indexOf(String? tab, {bool canManageStudents = true}) {
    if (tab == null || tab.isEmpty) return null;
    final list = visibleTabs(canManageStudents: canManageStudents);
    final i = list.indexOf(tab);
    return i < 0 ? null : i;
  }

  static String path(String tab) => '${AppRoutes.progressFriends}?tab=$tab';
}
