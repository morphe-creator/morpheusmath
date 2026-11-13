import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/passage_ai_retry_policy.dart';

void main() {
  group('PassageAiRetryPolicy', () {
    test('최대 자동 재시도는 5회 (첫 시도 제외)', () {
      expect(PassageAiRetryPolicy.maxAutoRetries, 5);
      for (var i = 0; i < 5; i++) {
        expect(PassageAiRetryPolicy.canRetry(i), isTrue, reason: 'retry #$i');
      }
      expect(PassageAiRetryPolicy.canRetry(5), isFalse);
      expect(PassageAiRetryPolicy.canRetry(6), isFalse);
    });

    test('복구 불가능한 서버 오류는 재시도하지 않음', () {
      final nonRetryable = <Object>[
        StateError('서버 AI: 로그인이 필요합니다.'),
        StateError('서버 AI를 사용하려면 Firebase 로그인이 필요합니다.'),
        StateError('서버 AI 함수를 찾을 수 없습니다. (aiComplete 배포 확인)'),
        StateError('서버 AI 준비 안 됨: OPENAI_API_KEY 미설정'),
        StateError('서버 AI 요청 오류: prompt too long'),
        StateError('서버 AI 오류 (permission-denied): blocked'),
        Exception('[firebase_functions/unauthenticated] UNAUTHENTICATED'),
        Exception('[firebase_functions/not-found] NOT_FOUND'),
        Exception('[firebase_functions/failed-precondition] x'),
        Exception('[firebase_functions/invalid-argument] x'),
        Exception('HTTP 401 Unauthorized'),
        Exception('HTTP 403'),
        Exception('Invalid API key'),
        StateError('API 키가 비어 있습니다.'),
      ];
      for (final e in nonRetryable) {
        expect(PassageAiRetryPolicy.isRetryable(e), isFalse, reason: '$e');
      }
    });

    test('일시적인 오류는 재시도 가능', () {
      final retryable = <Object>[
        StateError('서버 AI 요청이 너무 많습니다. 잠시 후 다시 시도해 주세요.'),
        StateError('서버 AI 응답 시간 초과'),
        Exception('[firebase_functions/unavailable] UNAVAILABLE'),
        Exception('[firebase_functions/internal] INTERNAL'),
        Exception('SocketException: Failed host lookup'),
        const FormatException('Unexpected character'),
      ];
      for (final e in retryable) {
        expect(PassageAiRetryPolicy.isRetryable(e), isTrue, reason: '$e');
      }
    });
  });
}
