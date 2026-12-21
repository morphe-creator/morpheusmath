import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/constants/google_oauth_config.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';

/// Play 비공개 테스트에서 구글 로그인 실패 원인을 사람이 읽게 나눈 진단.
class GoogleSignInDiagnosis {
  const GoogleSignInDiagnosis({
    required this.verdict,
    required this.nextChecks,
    required this.apiCode,
    required this.platformCode,
    required this.raw,
    required this.details,
  });

  final String verdict;
  final List<String> nextChecks;
  final String? apiCode;
  final String? platformCode;
  final String raw;
  final String? details;

  static GoogleSignInDiagnosis fromError(Object error, [StackTrace? stack]) {
    String? platformCode;
    String? details;
    var raw = error.toString();
    if (error is PlatformException) {
      platformCode = error.code;
      details = error.details?.toString();
      raw =
          'PlatformException(${error.code}, ${error.message}, ${error.details}, ${error.stacktrace})';
    }
    final apiCode = RegExp(r'ApiException:\s*(\d+)').firstMatch(raw)?.group(1);
    final mapped = _map(apiCode: apiCode, platformCode: platformCode, raw: raw);
    return GoogleSignInDiagnosis(
      verdict: mapped.$1,
      nextChecks: mapped.$2,
      apiCode: apiCode,
      platformCode: platformCode,
      raw: raw,
      details: details,
    );
  }

  static GoogleSignInDiagnosis fromCodes({
    String? errorCode,
    String? errorMessage,
    bool canceled = false,
    bool success = false,
  }) {
    if (success) {
      return const GoogleSignInDiagnosis(
        verdict: '구글 로그인이 성공했습니다.',
        nextChecks: [],
        apiCode: null,
        platformCode: null,
        raw: 'success',
        details: null,
      );
    }
    if (canceled) {
      return const GoogleSignInDiagnosis(
        verdict: '사용자가 로그인 창을 닫았습니다. OAuth 설정 오류가 아닙니다.',
        nextChecks: ['다시 시도해 같은 Google 계정으로 완료해 보세요.'],
        apiCode: null,
        platformCode: null,
        raw: 'canceled',
        details: null,
      );
    }
    final raw = errorMessage ?? errorCode ?? '';
    final apiCode = RegExp(r'ApiException:\s*(\d+)').firstMatch(raw)?.group(1) ??
        (errorCode != null && errorCode.startsWith('ApiException:')
            ? errorCode.replaceFirst('ApiException: ', '').trim()
            : null);
    final mapped = _map(
      apiCode: apiCode,
      platformCode: errorCode,
      raw: raw,
    );
    return GoogleSignInDiagnosis(
      verdict: mapped.$1,
      nextChecks: mapped.$2,
      apiCode: apiCode,
      platformCode: errorCode,
      raw: raw,
      details: null,
    );
  }

  /// SHA-1은 이미 맞다고 본 전제. 코드 10의 다음 원인을 순위로 적는다.
  static (String, List<String>) _map({
    required String? apiCode,
    required String? platformCode,
    required String raw,
  }) {
    if (platformCode == 'CLIENT_INIT' || raw.contains('클라이언트를 시작')) {
      return (
        'Google 로그인 클라이언트 생성 단계에서 막혔습니다. Play 서비스가 없거나 너무 오래됐을 수 있습니다.',
        [
          '기기에 Google Play 서비스가 설치·업데이트되어 있는지 확인',
          '비행기 모드를 끄고 다시 시도',
        ],
      );
    }
    if (platformCode == 'FIREBASE_AUTH' || raw.contains('Firebase')) {
      return (
        'Google 계정 창은 통과했지만 Firebase Auth에 idToken을 넘기지 못했습니다.',
        [
          '웹 클라이언트 ID(serverClientId)가 Firebase 프로젝트 morphetrainning 것인지 확인',
          'Authentication → Google 사용 설정이 켜져 있는지 확인',
          'OAuth 동의 화면의 테스트 사용자에 지금 로그인한 이메일이 있는지 확인',
        ],
      );
    }
    switch (apiCode) {
      case '10':
        return (
          'ApiException 10 (DEVELOPER_ERROR)입니다. SHA-1이 Firebase에 이미 맞다면, '
          'Google이 “이 앱+이 계정+이 클라이언트” 조합을 거부한 것입니다. '
          '메시지 뒤의 null, null 은 상세를 안 내려준 것일 뿐 원인 없음이 아닙니다.',
          [
            '1순위: Cloud Console → OAuth 동의 화면이 “테스트”이면, 지금 로그인한 Google 이메일을 테스트 사용자에 추가했는가. USB는 소유자 계정이라 되고 Play 테스터만 실패하는 전형.',
            '2순위: Cloud Console → API 키(Android 제한)에 Play 앱 서명 SHA-1(84:50:98:9D:…)이 있는가. 디버그 SHA만 있으면 USB만 성공한다.',
            '3순위: 앱이 쓰는 웹 클라이언트 ID가 Android 클라이언트 ID가 아닌지. 지금 앱 값은 440900790104-dpruq3… (type 3 웹)이어야 한다.',
            '4순위: Play에서 설치한 앱인지. AAB를 직접 풀면 업로드 키, Play 설치면 앱 서명 키를 Google이 본다.',
            '5순위: 초대를 받은 그 Google 계정으로 Play 스토어와 앱 로그인을 했는가.',
            'SHA-1 대소문자·콜론은 원인이 아니다.',
          ],
        );
      case '7':
        return (
          'ApiException 7 (NETWORK_ERROR). 네트워크 또는 Play 서비스 연결 실패입니다.',
          ['Wi-Fi/데이터를 확인하고 Play 서비스를 업데이트한 뒤 다시 시도'],
        );
      case '8':
        return (
          'ApiException 8 (INTERNAL_ERROR). Play 서비스 내부 오류입니다.',
          ['앱·Play 서비스를 강제 종료 후 재시도', '기기 재시작'],
        );
      case '16':
        return (
          'ApiException 16 (API_NOT_CONNECTED). Google 로그인 API가 이 기기에 연결되지 않았습니다.',
          ['Play 서비스 업데이트', '기기 시간에 구글 계정이 로그인되어 있는지 확인'],
        );
      case '12500':
        return (
          'ApiException 12500. 계정 선택/동의 구성이 잘못되었습니다.',
          ['웹 클라이언트 ID와 Firebase 프로젝트가 같은지 확인', '다른 Google 계정으로 재시도'],
        );
      case '12501':
        return (
          'ApiException 12501. 사용자가 로그인을 취소했습니다.',
          ['취소가 아니라면 다시 눌러 계정 선택까지 완료'],
        );
      case '4':
        return (
          'ApiException 4 (SIGN_IN_REQUIRED). 저장된 세션이 없어 대화형 로그인이 필요합니다.',
          ['「지금 로그인 시험」으로 계정 창을 띄워 보세요.'],
        );
    }
    if (raw.contains('sign_in_failed') || platformCode == 'sign_in_failed') {
      return (
        'sign_in_failed. 숫자 코드가 비어 있으면 Play 서비스가 상세를 숨긴 DEVELOPER_ERROR에 가깝습니다.',
        [
          'OAuth 테스트 사용자',
          'API 키 Android 제한 SHA',
          'Play 설치본인지',
        ],
      );
    }
    if (raw.isEmpty || raw == 'null') {
      return (
        '오류 본문이 null입니다. 네이티브가 예외 객체만 던지고 메시지를 안 채운 경우입니다.',
        ['아래 원문을 복사해 두고, 동의 화면 테스트 사용자부터 확인'],
      );
    }
    return (
      '분류되지 않은 구글 로그인 실패입니다.',
      ['아래 원문 전체를 복사해 원인을 좁히세요.'],
    );
  }

  String buildReport({
    required String stage,
    String? errorCode,
    String? versionLabel,
  }) {
    final buf = StringBuffer()
      ..writeln('[모패스쿨 구글 로그인 진단]')
      ..writeln('시각: ${DateTime.now().toIso8601String()}')
      ..writeln('버전: ${versionLabel ?? AppLaunchConfig.versionLabel}')
      ..writeln('빌드: ${kReleaseMode ? "RELEASE(스토어)" : "DEBUG(USB)"}')
      ..writeln('패키지: ${AppLaunchConfig.packageId}')
      ..writeln('프로젝트 ID: ${GoogleOAuthConfig.projectId}')
      ..writeln('프로젝트 번호: ${GoogleOAuthConfig.projectNumber}')
      ..writeln('웹 클라이언트: ${GoogleOAuthConfig.serverClientId}')
      ..writeln('Firebase: ${FirebaseBootstrap.isReady ? "준비됨" : "미준비 ${FirebaseBootstrap.lastError ?? ""}"}')
      ..writeln('단계: $stage')
      ..writeln('오류 코드: ${errorCode ?? platformCode ?? "-"}')
      ..writeln('ApiException: ${apiCode ?? "-"}')
      ..writeln('판정: $verdict');
    for (var i = 0; i < nextChecks.length; i++) {
      buf.writeln('확인 ${i + 1}: ${nextChecks[i]}');
    }
    buf
      ..writeln('원문: $raw')
      ..writeln('details: ${details ?? "null"}')
      ..writeln('참고 SHA-1 디버그: ${GoogleOAuthConfig.debugSha1}')
      ..writeln('참고 SHA-1 업로드: ${GoogleOAuthConfig.uploadSha1}')
      ..writeln('참고 SHA-1 Play앱서명: ${GoogleOAuthConfig.playAppSigningSha1}');
    return buf.toString();
  }
}
