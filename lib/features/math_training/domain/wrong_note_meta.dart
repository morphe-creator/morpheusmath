/// AI 오답노트 — 난이도·오답원인·날짜 필터.
enum WrongNoteDifficulty {
  low,
  mid,
  high;

  String get labelKo => switch (this) {
        WrongNoteDifficulty.low => '하',
        WrongNoteDifficulty.mid => '중',
        WrongNoteDifficulty.high => '상',
      };

  static WrongNoteDifficulty? tryParse(String? raw) {
    final t = (raw ?? '').trim();
    return switch (t) {
      '하' || 'low' || 'easy' => WrongNoteDifficulty.low,
      '중' || 'mid' || 'medium' => WrongNoteDifficulty.mid,
      '상' || 'high' || 'hard' => WrongNoteDifficulty.high,
      _ => null,
    };
  }
}

enum WrongNoteCause {
  calculation,
  formula,
  concept,
  reading,
  sign,
  other;

  String get labelKo => switch (this) {
        WrongNoteCause.calculation => '연산실수',
        WrongNoteCause.formula => '공식미흡',
        WrongNoteCause.concept => '개념부족',
        WrongNoteCause.reading => '조건오독',
        WrongNoteCause.sign => '부호실수',
        WrongNoteCause.other => '기타',
      };

  static WrongNoteCause? tryParse(String? raw) {
    final t = (raw ?? '').trim();
    return switch (t) {
      '연산실수' || '계산실수' || 'calculation' => WrongNoteCause.calculation,
      '공식미흡' || 'formula' => WrongNoteCause.formula,
      '개념부족' || 'concept' => WrongNoteCause.concept,
      '조건오독' || 'reading' => WrongNoteCause.reading,
      '부호실수' || 'sign' => WrongNoteCause.sign,
      '기타' || 'other' => WrongNoteCause.other,
      _ => null,
    };
  }
}

enum WrongNoteDateBucket {
  all,
  today,
  week,
  month;

  String get labelKo => switch (this) {
        WrongNoteDateBucket.all => '전체',
        WrongNoteDateBucket.today => '오늘',
        WrongNoteDateBucket.week => '이번 주',
        WrongNoteDateBucket.month => '이번 달',
      };

  bool contains(DateTime at, DateTime now) {
    final a = DateTime(at.year, at.month, at.day);
    final n = DateTime(now.year, now.month, now.day);
    return switch (this) {
      WrongNoteDateBucket.all => true,
      WrongNoteDateBucket.today => a == n,
      WrongNoteDateBucket.week => !a.isBefore(n.subtract(const Duration(days: 6))),
      WrongNoteDateBucket.month => a.year == n.year && a.month == n.month,
    };
  }
}

class WrongNoteListFilter {
  const WrongNoteListFilter({
    this.difficulties = const {},
    this.causes = const {},
    this.dateBucket = WrongNoteDateBucket.all,
  });

  final Set<WrongNoteDifficulty> difficulties;
  final Set<WrongNoteCause> causes;
  final WrongNoteDateBucket dateBucket;

  bool get isActive =>
      difficulties.isNotEmpty ||
      causes.isNotEmpty ||
      dateBucket != WrongNoteDateBucket.all;

  bool matches({
    required WrongNoteDifficulty? difficulty,
    required WrongNoteCause? cause,
    required DateTime createdAt,
    required DateTime now,
  }) {
    if (difficulties.isNotEmpty &&
        (difficulty == null || !difficulties.contains(difficulty))) {
      return false;
    }
    if (causes.isNotEmpty && (cause == null || !causes.contains(cause))) {
      return false;
    }
    return dateBucket.contains(createdAt, now);
  }

  WrongNoteListFilter copyWith({
    Set<WrongNoteDifficulty>? difficulties,
    Set<WrongNoteCause>? causes,
    WrongNoteDateBucket? dateBucket,
  }) =>
      WrongNoteListFilter(
        difficulties: difficulties ?? this.difficulties,
        causes: causes ?? this.causes,
        dateBucket: dateBucket ?? this.dateBucket,
      );
}

class WrongNoteAiResult {
  const WrongNoteAiResult({
    required this.title,
    required this.summary,
    required this.detail,
    this.suggestedDifficulty,
    this.suggestedCause,
    this.finalAnswer,
  });

  final String title;
  final String summary;
  final String detail;
  final WrongNoteDifficulty? suggestedDifficulty;
  final WrongNoteCause? suggestedCause;

  /// 검증 비교용 짧은 정답. 저장소에는 넣지 않는다.
  final String? finalAnswer;
}

/// 사진 기반 AI 오답노트 (연산학습 오답풀과 별개).
class AiPhotoWrongNote {
  const AiPhotoWrongNote({
    required this.id,
    required this.createdAt,
    this.imagePath,
    this.title,
    this.difficulty,
    this.cause,
    this.summary,
    this.detail,
  });

  final String id;
  final DateTime createdAt;
  final String? imagePath;
  final String? title;
  final WrongNoteDifficulty? difficulty;
  final WrongNoteCause? cause;
  final String? summary;
  final String? detail;

  bool get hasImage => imagePath != null && imagePath!.trim().isNotEmpty;
  bool get isAnalyzed =>
      (title != null && title!.trim().isNotEmpty) ||
      (summary != null && summary!.trim().isNotEmpty);

  String get heading {
    final t = title?.trim() ?? '';
    if (t.isNotEmpty) return t;
    return '새 오답노트';
  }

  AiPhotoWrongNote copyWith({
    String? imagePath,
    String? title,
    WrongNoteDifficulty? difficulty,
    WrongNoteCause? cause,
    String? summary,
    String? detail,
    bool clearImage = false,
    bool clearDifficulty = false,
    bool clearCause = false,
  }) =>
      AiPhotoWrongNote(
        id: id,
        createdAt: createdAt,
        imagePath: clearImage ? null : (imagePath ?? this.imagePath),
        title: title ?? this.title,
        difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
        cause: clearCause ? null : (cause ?? this.cause),
        summary: summary ?? this.summary,
        detail: detail ?? this.detail,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        if (imagePath != null) 'imagePath': imagePath,
        if (title != null) 'title': title,
        if (difficulty != null) 'difficulty': difficulty!.labelKo,
        if (cause != null) 'cause': cause!.labelKo,
        if (summary != null) 'summary': summary,
        if (detail != null) 'detail': detail,
      };

  static AiPhotoWrongNote? fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    if (id == null || id.isEmpty) return null;
    final created =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    return AiPhotoWrongNote(
      id: id,
      createdAt: created,
      imagePath: json['imagePath'] as String?,
      title: json['title'] as String?,
      difficulty: WrongNoteDifficulty.tryParse(json['difficulty'] as String?),
      cause: WrongNoteCause.tryParse(json['cause'] as String?),
      summary: json['summary'] as String?,
      detail: json['detail'] as String?,
    );
  }

  static AiPhotoWrongNote blank() => AiPhotoWrongNote(
        id: 'awn_${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
      );
}
