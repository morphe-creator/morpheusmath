import 'dart:async';
import 'dart:convert';

/// 진도 서버 저장 실패(사용자에게 그대로 보여 줄 수 있는 메시지 포함).
class ProgressSaveException implements Exception {
  ProgressSaveException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class ProgressOfflineException extends ProgressSaveException {
  ProgressOfflineException([Object? cause])
    : super(
        '서버에 연결하지 못해 진도를 저장하지 못했어요. '
        '인터넷 연결을 확인한 뒤 다시 눌러 주세요.',
        cause: cause,
      );
}

class ProgressTooLargeException extends ProgressSaveException {
  ProgressTooLargeException(this.subject, this.bytes)
    : super(
        '$subject 진도가 너무 커서(${(bytes / 1024).round()}KB, '
        '한도 ${PrivateProgressUploader.maxDocBytes ~/ 1024}KB) 저장하지 못했어요.',
      );

  final String subject;
  final int bytes;
}

class ProgressOwnerConflictException extends ProgressSaveException {
  ProgressOwnerConflictException()
    : super('이 기기에 다른 계정의 진도가 있어요. 먼저 어떤 진도를 쓸지 선택해 주세요.');
}

typedef ProgressDocWriter =
    Future<void> Function(String subject, Map<String, dynamic> data);

/// 과목별 privateProgress 문서를 크기 검사 후 순서대로 저장한다.
/// 하나라도 한도를 넘으면 아무것도 쓰지 않는다. 쓰기 오류는 그대로 전달한다.
class PrivateProgressUploader {
  const PrivateProgressUploader({
    this.writeTimeout = const Duration(seconds: 15),
  });

  /// 문서 1MB 한도 대비 여유를 둔 상한.
  static const int maxDocBytes = 900 * 1024;

  /// firestore.rules 의 허용 과목과 같아야 한다.
  static const List<String> subjects = <String>[
    'math',
    'word',
    'grammar',
    'science',
    'school',
    'koreanVocab',
    'nonfiction',
  ];

  final Duration writeTimeout;

  static int sizeOf(Map<String, dynamic> doc) =>
      utf8.encode(jsonEncode(doc)).length;

  /// 과목 → 저장한 바이트 수.
  Future<Map<String, int>> upload({
    required Map<String, Map<String, dynamic>> docs,
    required ProgressDocWriter write,
  }) async {
    final sizes = <String, int>{};
    for (final e in docs.entries) {
      // updatedAt 등 추가 필드 여유분 64바이트.
      final size = sizeOf(e.value) + 64;
      sizes[e.key] = size;
      if (size > maxDocBytes) throw ProgressTooLargeException(e.key, size);
    }
    for (final e in docs.entries) {
      try {
        await write(e.key, e.value).timeout(writeTimeout);
      } on TimeoutException catch (err) {
        throw ProgressOfflineException(err);
      } on ProgressSaveException {
        rethrow;
      } catch (err) {
        throw ProgressSaveException(
          '${e.key} 진도를 서버에 저장하지 못했어요. 잠시 후 다시 시도해 주세요.',
          cause: err,
        );
      }
    }
    return sizes;
  }
}

/// 서버 연결을 먼저 확인한 뒤 [action]을 실행한다.
/// 연결이 안 되면 아무것도 쓰지 않고 [ProgressOfflineException]을 던진다.
/// [overall] 안에 끝나지 않아도 같은 예외로 끝내, 화면이 '저장 중'에 갇히지 않게 한다.
Future<T> runProgressSaveGuarded<T>({
  required Future<bool> Function() isReachable,
  required Future<T> Function() action,
  Duration overall = const Duration(seconds: 40),
}) async {
  try {
    return await (() async {
      if (!await isReachable()) throw ProgressOfflineException();
      return await action();
    })().timeout(overall);
  } on TimeoutException catch (e) {
    throw ProgressOfflineException(e);
  }
}
