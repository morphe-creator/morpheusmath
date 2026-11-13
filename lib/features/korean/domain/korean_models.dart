/// 국어 지문 학습 모델 (비문학·소설·시)
enum KoreanPassageKind {
  nonfiction,
  fiction,
  poetry;

  String get storageValue => name;

  static KoreanPassageKind fromStorage(String? raw) {
    switch (raw) {
      case 'fiction':
        return KoreanPassageKind.fiction;
      case 'poetry':
        return KoreanPassageKind.poetry;
      default:
        return KoreanPassageKind.nonfiction;
    }
  }

  String get labelKo {
    switch (this) {
      case KoreanPassageKind.nonfiction:
        return '비문학';
      case KoreanPassageKind.fiction:
        return '소설';
      case KoreanPassageKind.poetry:
        return '시';
    }
  }
}

class KoreanPassage {
  const KoreanPassage({
    required this.id,
    required this.title,
    required this.text,
    required this.passageKind,
    this.level = 'user',
    this.aiProblemBanks,
  });

  final String id;
  final String title;
  final String text;
  final KoreanPassageKind passageKind;
  final String level;
  final Map<String, dynamic>? aiProblemBanks;

  List<String> get segments =>
      KoreanSentenceUtils.split(text, passageKind);

  KoreanPassage copyWith({
    String? id,
    String? title,
    String? text,
    KoreanPassageKind? passageKind,
    String? level,
    Map<String, dynamic>? aiProblemBanks,
  }) {
    return KoreanPassage(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      passageKind: passageKind ?? this.passageKind,
      level: level ?? this.level,
      aiProblemBanks: aiProblemBanks ?? this.aiProblemBanks,
    );
  }
}

/// 문장/시행 분리 (passageKind별)
abstract final class KoreanSentenceUtils {
  /// 비문학 본문에서 문단 사이 빈 줄을 없애고, 문단은 한 줄 바꿈으로만 잇습니다.
  static String joinParagraphs(String raw) {
    final text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    return text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n');
  }

  static List<String> split(String text, KoreanPassageKind kind) {
    switch (kind) {
      case KoreanPassageKind.poetry:
        return text
            .split('\n')
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList();
      case KoreanPassageKind.fiction:
      case KoreanPassageKind.nonfiction:
        final normalized = text
            .replaceAll(RegExp(r'\r\n?'), '\n')
            .replaceAll(RegExp(r'\n+'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (normalized.isEmpty) return [];
        final parts = normalized.split(
          RegExp(
            r'(?<=[.!?…]|다\.|요\.|니다\.|한다\.|였다\.|습니다\.|겠다\.|죠\.)\s+',
          ),
        );
        return parts
            .map((s) => s.trim())
            .where((s) => s.length > 2)
            .toList();
    }
  }
}