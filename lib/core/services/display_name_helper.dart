import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 표시 이름: custom → Google(prefs/Auth) → email → '학습자'
String resolveDisplayName(
  SharedPreferences prefs, {
  User? user,
}) {
  final custom = prefs.getString(StorageKeys.customDisplayName)?.trim();
  if (custom != null && custom.isNotEmpty) return custom;

  final googlePrefs = prefs.getString(StorageKeys.googleUserDisplayName)?.trim();
  if (googlePrefs != null && googlePrefs.isNotEmpty) return googlePrefs;

  final authName = user?.displayName?.trim();
  if (authName != null && authName.isNotEmpty) return authName;

  final email =
      prefs.getString(StorageKeys.googleUserEmail)?.trim() ?? user?.email?.trim();
  if (email != null && email.isNotEmpty) return email;

  return '학습자';
}

/// 설정 UI용: 2~16자, 공백 트림. 빈 문자열이면 클리어 허용.
String? validateCustomDisplayName(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return null; // clear
  if (t.runes.length < 2) return '표시 이름은 2자 이상이어야 합니다';
  if (t.runes.length > 16) return '표시 이름은 16자 이하여야 합니다';
  return null;
}
