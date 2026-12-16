/// 선생님 → 학생 숙제(과제) 모델.
enum HomeworkSubject {
  math,
  word,
  grammar,
  science,
  korean,
  koreanVocab,
  history,
  social,
  nonfiction,
}

extension HomeworkSubjectX on HomeworkSubject {
  String get wire => name;

  String get labelKo => switch (this) {
    HomeworkSubject.math => '수학',
    HomeworkSubject.word => '영단어',
    HomeworkSubject.grammar => '영문법',
    HomeworkSubject.science => '과학',
    HomeworkSubject.korean => '국어 문법',
    HomeworkSubject.koreanVocab => '국어 어휘',
    HomeworkSubject.history => '역사',
    HomeworkSubject.social => '통합사회2',
    HomeworkSubject.nonfiction => '비문학',
  };

  static HomeworkSubject fromWire(String? raw) {
    return switch (raw) {
      'word' => HomeworkSubject.word,
      'grammar' => HomeworkSubject.grammar,
      'science' => HomeworkSubject.science,
      'korean' => HomeworkSubject.korean,
      'koreanVocab' => HomeworkSubject.koreanVocab,
      'history' => HomeworkSubject.history,
      'social' => HomeworkSubject.social,
      'nonfiction' => HomeworkSubject.nonfiction,
      _ => HomeworkSubject.math,
    };
  }
}

enum HomeworkStatus { assigned, completed, missing, cancelled }

extension HomeworkStatusX on HomeworkStatus {
  String get wire => name;

  String get labelKo => switch (this) {
    HomeworkStatus.assigned => '진행 중',
    HomeworkStatus.completed => '완료',
    HomeworkStatus.missing => '미제출',
    HomeworkStatus.cancelled => '취소됨',
  };

  static HomeworkStatus fromWire(String? raw) {
    return switch (raw) {
      'completed' => HomeworkStatus.completed,
      'missing' => HomeworkStatus.missing,
      'cancelled' => HomeworkStatus.cancelled,
      _ => HomeworkStatus.assigned,
    };
  }
}

class HomeworkAssignment {
  const HomeworkAssignment({
    required this.id,
    required this.teacherUid,
    required this.studentUid,
    required this.subject,
    required this.stageId,
    required this.titleKo,
    required this.status,
    this.minScore,
    this.minAppVersion,
    this.assignedAt,
    this.completedAt,
    this.completedScore,
    this.deadlineAt,
  });

  final String id;
  final String teacherUid;
  final String studentUid;
  final HomeworkSubject subject;
  final String stageId;
  bool get isCustom => stageId.isEmpty;
  final String titleKo;
  final HomeworkStatus status;
  final int? minScore;
  /// 새 학습소 숙제(elem:)를 열 수 있는 최소 앱 버전. 없으면 제한 없음.
  final String? minAppVersion;
  final DateTime? assignedAt;
  final DateTime? completedAt;
  final int? completedScore;
  final DateTime? deadlineAt;

  factory HomeworkAssignment.fromDoc(String id, Map<String, dynamic> map) {
    DateTime? parseAt(dynamic v) {
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    return HomeworkAssignment(
      id: id,
      teacherUid: (map['teacherUid'] ?? '').toString(),
      studentUid: (map['studentUid'] ?? '').toString(),
      subject: HomeworkSubjectX.fromWire(map['subject']?.toString()),
      stageId: (map['stageId'] ?? '').toString(),
      titleKo: (map['titleKo'] ?? '').toString(),
      status: HomeworkStatusX.fromWire(map['status']?.toString()),
      minScore: (map['minScore'] as num?)?.toInt(),
      minAppVersion: () {
        final raw = (map['minAppVersion'] ?? '').toString().trim();
        return raw.isEmpty ? null : raw;
      }(),
      assignedAt: parseAt(map['assignedAt']),
      completedAt: parseAt(map['completedAt']),
      completedScore: (map['completedScore'] as num?)?.toInt(),
      deadlineAt: parseAt(map['deadlineAt']),
    );
  }
}

/// 한 번의 보내기는 학생×단원마다 문서가 생긴다.
/// 가장 최근 시각부터 이 간격 안의 기록을 같은 숙제로 묶는다.
const recentHomeworkBatchGap = Duration(minutes: 3);

/// 과목별 마지막 숙제의 단원 이름. 같은 단원을 여러 학생에게 낸 경우는 한 번만.
List<String> latestHomeworkTitlesForSubject(
  Iterable<HomeworkAssignment> items,
  HomeworkSubject subject, {
  Duration gap = recentHomeworkBatchGap,
}) {
  final dated = [
    for (final item in items)
      if (item.subject == subject && item.assignedAt != null) item,
  ]..sort((a, b) => b.assignedAt!.compareTo(a.assignedAt!));
  if (dated.isEmpty) return const [];

  final newest = dated.first.assignedAt!;
  final batch =
      dated.where((item) => newest.difference(item.assignedAt!) <= gap).toList()
        ..sort((a, b) => a.assignedAt!.compareTo(b.assignedAt!));

  final seen = <String>{};
  final titles = <String>[];
  for (final item in batch) {
    final title = item.titleKo.trim();
    if (title.isEmpty) continue;
    final stageKey = item.stageId.trim();
    final key = stageKey.isEmpty ? title : stageKey;
    if (seen.add(key)) titles.add(title);
  }
  return titles;
}

/// 3단계 단원 설정 안내 아래 문장.
String recentHomeworkCaption(List<String> titles) {
  if (titles.isEmpty) return '최근 숙제 : 아직 없습니다.';
  return '최근 숙제 : ${titles.join(', ')}입니다.';
}
