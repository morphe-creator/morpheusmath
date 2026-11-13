/// 지문 분석 백그라운드 자동 재시도 정책.
///
/// - 첫 시도 1회 + 자동 재시도 최대 [maxAutoRetries]회 (= 최대 6회 호출).
/// - 다시 시도해도 해결되지 않는 서버 오류(로그인 필요, 함수 없음, 준비 안 됨,
///   권한 거부, 잘못된 요청 등)는 재시도하지 않습니다.
class PassageAiRetryPolicy {
  PassageAiRetryPolicy._();

  /// 문장/정리요약 1건당 자동 재시도 최대 횟수 (첫 시도 제외).
  static const int maxAutoRetries = 5;

  /// 자동 재시도 사이 대기 시간.
  static const Duration retryDelay = Duration(seconds: 10);

  /// 재시도해도 결과가 바뀌지 않는 오류 신호 (소문자 비교).
  static const List<String> _nonRetryableNeedles = [
    // 기존 규칙: 키/인증 문제
    '401',
    '403',
    'api key',
    'unauthorized',
    '키가 비어',
    'api 키가 없습니다',
    // unauthenticated
    'unauthenticated',
    '로그인이 필요',
    // not-found
    'not-found',
    'not_found',
    '함수를 찾을 수 없',
    // failed-precondition
    'failed-precondition',
    'failed_precondition',
    '준비 안 됨',
    // permission-denied
    'permission-denied',
    'permission_denied',
    'permission denied',
    // invalid-argument
    'invalid-argument',
    'invalid_argument',
    '요청 오류',
  ];

  /// [error]를 자동 재시도해도 되는지.
  static bool isRetryable(Object error) {
    final err = error.toString().toLowerCase();
    for (final needle in _nonRetryableNeedles) {
      if (err.contains(needle)) return false;
    }
    return true;
  }

  /// 지금까지 [retriesSoFar]번 재시도했을 때 한 번 더 재시도할 수 있는지.
  static bool canRetry(int retriesSoFar) => retriesSoFar < maxAutoRetries;
}
