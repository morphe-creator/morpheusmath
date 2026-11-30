import 'dart:async';

/// 로비 로그인·연결 안내 칩 상태.
enum LobbyAuthNotice { hidden, guest, offline }

/// 세션 복원이 끝나기 전에는 로그인 경고를 띄우지 않는다.
/// 복원 뒤에만 게스트/오프라인을 판정한다.
LobbyAuthNotice resolveLobbyAuthNotice({
  required bool authRestoreFinished,
  required bool signedIn,
  bool? online,
}) {
  if (!authRestoreFinished) return LobbyAuthNotice.hidden;
  if (!signedIn) return LobbyAuthNotice.guest;
  if (online == null) return LobbyAuthNotice.hidden;
  return online ? LobbyAuthNotice.hidden : LobbyAuthNotice.offline;
}

/// Firebase [currentUser]가 아직 없으면, 로컬 세션 복원의 첫 이벤트를 기다린다.
/// 이미 값이 있으면 바로 반환하고, [timeout] 안에는 첫 스트림 값을 사용한다.
Future<T?> waitForPersistedAuthState<T>({
  required T? current,
  required Stream<T?> authStateChanges,
  Duration timeout = const Duration(seconds: 5),
}) async {
  if (current != null) return current;
  try {
    return await authStateChanges.first.timeout(timeout);
  } on TimeoutException {
    return current;
  } on StateError {
    // 스트림이 이벤트 없이 닫히면 first가 바로 실패한다.
    return current;
  }
}
