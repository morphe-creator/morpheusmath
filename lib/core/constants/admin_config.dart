import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';

/// 스토어·개발자 Google 계정. UI 표시용이며, 선물 발송 등 실제 잠금은 Firestore 규칙.
abstract final class AdminConfig {
  /// 레거시 단일 키 (첫 관리자). 새 코드는 [googleEmails] / [isAdminEmail] 사용.
  static const googleEmail = 'morpheschool@gmail.com';

  /// 관리자 Google 이메일 목록 (대소문자 무시 비교).
  static const googleEmails = <String>[
    'morpheschool@gmail.com',
  ];

  static bool isAdminEmail(String? email) {
    final v = email?.trim().toLowerCase() ?? '';
    if (v.isEmpty) return false;
    for (final e in googleEmails) {
      if (v == e.toLowerCase()) return true;
    }
    return false;
  }

  /// 로그인 prefs 이메일로 관리자 판정. 미로그인이면 false (유료 잠금).
  static String? emailFromPrefs(SharedPreferences prefs) {
    if (!FamilyAccessPolicy.onlineAllowed) return null;
    final v = prefs.getString(StorageKeys.googleUserEmail)?.trim();
    if (v == null || v.isEmpty) return null;
    return v;
  }

  static bool isAdminFromPrefs(SharedPreferences prefs) =>
      FamilyAccessPolicy.onlineAllowed && isAdminEmail(emailFromPrefs(prefs));
}
