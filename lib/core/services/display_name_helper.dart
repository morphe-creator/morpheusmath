import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 닉네임이 없을 때 보여 주는 이름.
const String fallbackDisplayName = '학습자';

/// 표시 이름: 직접 정한 닉네임 → '학습자'.
/// 구글 이름·이메일은 다른 사람에게 보일 수 있으므로 대신 쓰지 않는다.
/// [user]는 예전 호출과의 호환을 위해 남겨 두며 이름 결정에는 쓰지 않는다.
String resolveDisplayName(
  SharedPreferences prefs, {
  User? user,
}) {
  final custom = prefs.getString(StorageKeys.customDisplayName)?.trim();
  if (custom != null && custom.isNotEmpty) return custom;
  return fallbackDisplayName;
}

/// 다른 사람의 users 문서에서 보여 줄 이름. 공개 닉네임만 쓰고,
/// 예전 문서의 displayName(구글 이름·이메일일 수 있음)이나 email은 쓰지 않는다.
String publicNameFromProfile(Map<String, dynamic> map) {
  final nick = (map['nickname'] ?? '').toString().trim();
  if (nick.isNotEmpty && nick != 'null') return nick;
  return fallbackDisplayName;
}

/// 설정 UI용: 2~16자, 공백 트림. 빈 문자열이면 클리어 허용.
String? validateCustomDisplayName(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return null; // clear
  if (t.runes.length < 2) return '표시 이름은 2자 이상이어야 합니다';
  if (t.runes.length > 16) return '표시 이름은 16자 이하여야 합니다';
  return null;
}
