/// Google OAuth 클라이언트 ID (Cloud Console).
///
/// Firebase Auth 연동 시 [GoogleSignIn.serverClientId]는 **웹 클라이언트 ID**를
/// 쓰는 것이 정석입니다. (Android client_type 1 이 아님)
abstract final class GoogleOAuthConfig {
  /// Cloud Console OAuth 웹 클라이언트 ID (Morpheus Web)
  static const serverClientId =
      '440900790104-dpruq3tnkm8o0lteouf8gqnda4vul5m0.apps.googleusercontent.com';

  static const projectNumber = '440900790104';
  static const projectId = 'morphetrainning';

  /// 진단 화면에 보여 주는 참고 지문. 런타임이 기기 SHA를 읽지는 않는다.
  static const debugSha1 =
      'DE:1B:DB:DE:38:B8:75:9A:A4:DC:0C:4F:AF:AB:4C:D2:78:22:58:6F';
  static const uploadSha1 =
      '7A:A9:64:88:F3:E5:54:1C:A0:C4:4C:E5:28:9D:7F:67:77:FA:00:65';
  static const playAppSigningSha1 =
      '84:50:98:9D:AB:9F:77:68:9D:B8:C6:65:98:D1:45:5E:4F:50:55:C9';
}