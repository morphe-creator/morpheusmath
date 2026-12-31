import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_teacher_summary.dart';
/// 과목별 진도 요약 (수학 · 영단어 · 영문법).
class SubjectProgress {
  const SubjectProgress({
    this.levelsCompleted = 0,
    this.bestAvgScore = 0,
    this.recentLevels = const [],
  });

  final int levelsCompleted;

  /// 최근 기록 평균 점수 (0~100 근처).
  final int bestAvgScore;
  final List<RecentLevelEntry> recentLevels;

  Map<String, dynamic> toMap() => {
    'levelsCompleted': levelsCompleted,
    'bestAvgScore': bestAvgScore,
    'recentLevels': recentLevels.map((e) => e.toMap()).toList(),
  };

  factory SubjectProgress.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SubjectProgress();
    final recent = <RecentLevelEntry>[];
    final raw = map['recentLevels'];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          recent.add(RecentLevelEntry.fromMap(Map<String, dynamic>.from(e)));
        }
      }
    }
    return SubjectProgress(
      levelsCompleted: (map['levelsCompleted'] as num?)?.toInt() ?? 0,
      bestAvgScore: (map['bestAvgScore'] as num?)?.toInt() ?? 0,
      recentLevels: recent,
    );
  }
}

/// 클라우드에 올리는 공개용 진도 요약 (친구·선생님 확인용).
class ProgressSummary {
  const ProgressSummary({
    this.totalXp = 0,
    this.streak = 0,
    this.mathLevelsCompleted = 0,
    this.redStars = 0,
    this.blueStars = 0,
    this.yellowStars = 0,
    this.recentLevels = const [],
    this.math = const SubjectProgress(),
    this.word = const SubjectProgress(),
    this.grammar = const SubjectProgress(),
    this.science = const SubjectProgress(),
    this.korean = const SubjectProgress(),
    this.koreanVocab = const SubjectProgress(),
    this.history = const SubjectProgress(),
    this.social = const SubjectProgress(),
    this.entranceExam,
    this.memoryOrbCount = 0,
    this.updatedAt,
  });

  final int totalXp;
  final int streak;
  final int mathLevelsCompleted;
  final int redStars;
  final int blueStars;
  final int yellowStars;

  /// 하위 호환: 수학 최근 레벨 (math.recentLevels 와 동기).
  final List<RecentLevelEntry> recentLevels;
  final SubjectProgress math;
  final SubjectProgress word;
  final SubjectProgress grammar;
  final SubjectProgress science;
  final SubjectProgress korean;
  final SubjectProgress koreanVocab;
  final SubjectProgress history;

  /// 통합사회1·2 단원 기록.
  final SubjectProgress social;

  /// 입학시험 과목별 요약. 없으면 구버전 기록.
  final EntranceExamTeacherSummary? entranceExam;

  /// 매일 미션을 모두 끝내 모은 기억의 구슬 개수.
  final int memoryOrbCount;
  Map<String, SubjectProgress> get subjects => {
    '수학': math,
    '영단어': word,
    '영문법': grammar,
    '과학': science,
    '국어 문법': korean,
    '국어 어휘': koreanVocab,
    '역사': history,
    '사회': social,
  };
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
    'totalXp': totalXp,
    'streak': streak,
    'mathLevelsCompleted': mathLevelsCompleted,
    'redStars': redStars,
    'blueStars': blueStars,
    'yellowStars': yellowStars,
    'recentLevels': recentLevels.map((e) => e.toMap()).toList(),
    'math': math.toMap(),
    'word': word.toMap(),
    'grammar': grammar.toMap(),
    'science': science.toMap(),
    'korean': korean.toMap(),
    'koreanVocab': koreanVocab.toMap(),
    'history': history.toMap(),
    'social': social.toMap(),
    if (entranceExam != null) 'entranceExam': entranceExam!.toMap(),
    if (memoryOrbCount > 0) 'memoryOrbCount': memoryOrbCount,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory ProgressSummary.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const ProgressSummary();
    final recent = <RecentLevelEntry>[];
    final raw = map['recentLevels'];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          recent.add(RecentLevelEntry.fromMap(Map<String, dynamic>.from(e)));
        }
      }
    }
    DateTime? updated;
    final u = map['updatedAt'];
    if (u is String) {
      updated = DateTime.tryParse(u);
    }
    final math = SubjectProgress.fromMap(
      map['math'] is Map ? Map<String, dynamic>.from(map['math'] as Map) : null,
    );
    final word = SubjectProgress.fromMap(
      map['word'] is Map ? Map<String, dynamic>.from(map['word'] as Map) : null,
    );
    final grammar = SubjectProgress.fromMap(
      map['grammar'] is Map
          ? Map<String, dynamic>.from(map['grammar'] as Map)
          : null,
    );
    // 구버전: math 필드 없으면 recentLevels 로 수학 채움
    final mathFilled = map['math'] is Map
        ? math
        : SubjectProgress(
            levelsCompleted:
                (map['mathLevelsCompleted'] as num?)?.toInt() ?? recent.length,
            bestAvgScore: recent.isEmpty
                ? 0
                : (recent
                              .where((e) => e.score != null)
                              .map((e) => e.score!)
                              .fold<int>(0, (a, b) => a + b) /
                          (recent.where((e) => e.score != null).isEmpty
                              ? 1
                              : recent.where((e) => e.score != null).length))
                      .round(),
            recentLevels: recent,
          );

    return ProgressSummary(
      totalXp: (map['totalXp'] as num?)?.toInt() ?? 0,
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      mathLevelsCompleted:
          (map['mathLevelsCompleted'] as num?)?.toInt() ??
          mathFilled.levelsCompleted,
      redStars: (map['redStars'] as num?)?.toInt() ?? 0,
      blueStars: (map['blueStars'] as num?)?.toInt() ?? 0,
      yellowStars: (map['yellowStars'] as num?)?.toInt() ?? 0,
      recentLevels: recent.isNotEmpty ? recent : mathFilled.recentLevels,
      math: mathFilled,
      word: word,
      grammar: grammar,
      science: SubjectProgress.fromMap(
        map['science'] is Map
            ? Map<String, dynamic>.from(map['science'])
            : null,
      ),
      korean: SubjectProgress.fromMap(
        map['korean'] is Map ? Map<String, dynamic>.from(map['korean']) : null,
      ),
      koreanVocab: SubjectProgress.fromMap(
        map['koreanVocab'] is Map
            ? Map<String, dynamic>.from(map['koreanVocab'])
            : null,
      ),
      history: SubjectProgress.fromMap(
        map['history'] is Map
            ? Map<String, dynamic>.from(map['history'])
            : null,
      ),
      social: SubjectProgress.fromMap(
        map['social'] is Map ? Map<String, dynamic>.from(map['social']) : null,
      ),
      entranceExam: EntranceExamTeacherSummary.fromMap(map['entranceExam']),
      memoryOrbCount: (map['memoryOrbCount'] as num?)?.toInt() ?? 0,
      updatedAt: updated,
    );
  }
}

class RecentLevelEntry {
  const RecentLevelEntry({
    required this.levelId,
    this.grade,
    this.score,
    this.at,
  });

  final String levelId;
  final String? grade;
  final int? score;
  final DateTime? at;

  Map<String, dynamic> toMap() => {
    'levelId': levelId,
    if (grade != null) 'grade': grade,
    if (score != null) 'score': score,
    if (at != null) 'at': at!.toIso8601String(),
  };

  factory RecentLevelEntry.fromMap(Map<String, dynamic> map) {
    DateTime? at;
    final raw = map['at'];
    if (raw is String) at = DateTime.tryParse(raw);
    return RecentLevelEntry(
      levelId: (map['levelId'] ?? '').toString(),
      grade: map['grade']?.toString(),
      score: (map['score'] as num?)?.toInt(),
      at: at,
    );
  }
}

class CloudUserProfile {
  const CloudUserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.inviteCode,
    required this.progress,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;

  /// 전용 아이디코드 (친구 추가용).
  final String inviteCode;
  final ProgressSummary progress;

  factory CloudUserProfile.fromMap(String uid, Map<String, dynamic> map) {
    // 친구·선생님·보호자 화면에는 닉네임만 보인다. 예전 문서에 남아 있는
    // 이메일·구글 이름·사진 주소는 읽어도 쓰지 않는다.
    return CloudUserProfile(
      uid: uid,
      email: '',
      displayName: publicNameFromProfile(map),
      photoUrl: null,
      inviteCode: (map['inviteCode'] ?? '').toString(),
      progress: ProgressSummary.fromMap(
        map['progress'] is Map
            ? Map<String, dynamic>.from(map['progress'] as Map)
            : null,
      ),
    );
  }
}

enum FriendRequestStatus { pending, accepted, rejected }

/// 친구 추가 시 관계 유형.
/// - [friend]: 일반 친구 (서로 진도 열람)
/// - [iAmTeacher]: 요청자가 선생님, 상대가 학생
/// - [iAmStudent]: 요청자가 학생, 상대가 선생님
enum RelationOffer { friend, iAmTeacher, iAmStudent }

extension RelationOfferX on RelationOffer {
  String get wire => switch (this) {
    RelationOffer.friend => 'friend',
    RelationOffer.iAmTeacher => 'i_am_teacher',
    RelationOffer.iAmStudent => 'i_am_student',
  };

  String get labelKo => switch (this) {
    RelationOffer.friend => '친구',
    RelationOffer.iAmTeacher => '내가 선생님 (상대 = 학생)',
    RelationOffer.iAmStudent => '내가 학생 (상대 = 선생님)',
  };

  static RelationOffer fromWire(String? raw) {
    return switch (raw) {
      'i_am_teacher' => RelationOffer.iAmTeacher,
      'i_am_student' => RelationOffer.iAmStudent,
      _ => RelationOffer.friend,
    };
  }
}

enum FriendshipRelation { friend, teacherStudent }

class FriendRequest {
  const FriendRequest({
    required this.id,
    required this.fromUid,
    required this.toUid,
    required this.fromName,
    required this.status,
    this.relationOffer = RelationOffer.friend,
    this.isRelationChange = false,
    this.baseRelation = const {},
    this.createdAt,
  });

  final String id;
  final String fromUid;
  final String toUid;
  final String fromName;
  final FriendRequestStatus status;
  final RelationOffer relationOffer;
  final bool isRelationChange;
  final Map<String, dynamic> baseRelation;
  final DateTime? createdAt;

  Map<String, dynamic> acceptedFriendship(String recipientUid) {
    if (recipientUid != toUid ||
        fromUid.isEmpty ||
        fromUid == toUid ||
        status != FriendRequestStatus.pending) {
      throw StateError('수락할 수 없는 신청입니다.');
    }
    final pair = [fromUid, toUid]..sort();
    final teacher = switch (relationOffer) {
      RelationOffer.friend => null,
      RelationOffer.iAmTeacher => fromUid,
      RelationOffer.iAmStudent => toUid,
    };
    return {
      'uids': pair,
      'requestId': id,
      'status': 'accepted',
      'relation': teacher == null ? 'friend' : 'teacher_student',
      // friend도 키를 명시해 null/누락 vs '' 불일치를 없앤다.
      'teacherUid': teacher ?? '',
      'studentUid': teacher == null
          ? ''
          : (teacher == fromUid ? toUid : fromUid),
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory FriendRequest.fromDoc(String id, Map<String, dynamic> map) {
    final st = (map['status'] ?? 'pending').toString();
    final status = switch (st) {
      'accepted' => FriendRequestStatus.accepted,
      'rejected' => FriendRequestStatus.rejected,
      _ => FriendRequestStatus.pending,
    };
    DateTime? created;
    final c = map['createdAt'];
    if (c is String) created = DateTime.tryParse(c);
    return FriendRequest(
      id: id,
      fromUid: (map['fromUid'] ?? '').toString(),
      toUid: (map['toUid'] ?? '').toString(),
      fromName: (map['fromName'] ?? '').toString(),
      status: status,
      relationOffer: RelationOfferX.fromWire(map['relationOffer']?.toString()),
      isRelationChange: map['kind'] == 'relation_change',
      baseRelation: map['baseRelation'] is Map
          ? Map<String, dynamic>.from(map['baseRelation'])
          : const {},
      createdAt: created,
    );
  }
}

class FriendLink {
  const FriendLink({
    required this.uid,
    required this.displayName,
    this.email = '',
    this.photoUrl,
    required this.progress,
    this.relation = FriendshipRelation.friend,
    this.teacherUid,
    this.studentUid,
    this.inviteCode = '',
  });

  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final ProgressSummary progress;
  final FriendshipRelation relation;
  final String? teacherUid;
  final String? studentUid;
  final String inviteCode;

  FriendLink copyWith({String? displayName}) {
    return FriendLink(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      photoUrl: photoUrl,
      progress: progress,
      relation: relation,
      teacherUid: teacherUid,
      studentUid: studentUid,
      inviteCode: inviteCode,
    );
  }

  /// 내가 이 상대의 선생님인지.
  bool isMyStudent(String myUid) =>
      relation == FriendshipRelation.teacherStudent && teacherUid == myUid;

  /// 내가 이 상대의 학생인지.
  bool isMyTeacher(String myUid) =>
      relation == FriendshipRelation.teacherStudent && studentUid == myUid;

  String relationLabelFor(String myUid) {
    if (relation == FriendshipRelation.friend) return '친구';
    if (isMyStudent(myUid)) return '학생';
    if (isMyTeacher(myUid)) return '선생님';
    return '연결됨';
  }
}

/// 진도 상황 메일 (선택 상대에게 보내는 스냅샷).
class ProgressMail {
  const ProgressMail({
    required this.id,
    required this.fromUid,
    required this.toUid,
    required this.fromName,
    required this.subject,
    required this.progress,
    this.read = false,
    this.createdAt,
    this.kind,
    this.completedScore,
  });

  final String id;
  final String fromUid;
  final String toUid;
  final String fromName;
  final String subject;
  final ProgressSummary progress;
  final bool read;
  final DateTime? createdAt;

  /// progress | assignmentComplete
  final String? kind;
  final int? completedScore;

  bool get isAssignmentComplete => kind == 'assignmentComplete';

  ProgressMail copyWith({bool? read}) {
    return ProgressMail(
      id: id,
      fromUid: fromUid,
      toUid: toUid,
      fromName: fromName,
      subject: subject,
      progress: progress,
      read: read ?? this.read,
      createdAt: createdAt,
      kind: kind,
      completedScore: completedScore,
    );
  }

  factory ProgressMail.fromDoc(String id, Map<String, dynamic> map) {
    DateTime? created;
    final c = map['createdAt'];
    if (c is String) created = DateTime.tryParse(c);
    return ProgressMail(
      id: id,
      fromUid: (map['fromUid'] ?? '').toString(),
      toUid: (map['toUid'] ?? '').toString(),
      fromName: (map['fromName'] ?? '').toString(),
      subject: (map['subject'] ?? '진도 상황').toString(),
      progress: ProgressSummary.fromMap(
        map['progress'] is Map
            ? Map<String, dynamic>.from(map['progress'] as Map)
            : null,
      ),
      read: map['read'] == true,
      createdAt: created,
      kind: map['kind']?.toString(),
      completedScore: (map['completedScore'] as num?)?.toInt(),
    );
  }
}

/// 개발자(관리자)가 보내는 만능 별 선물 우편.
class GiftMail {
  const GiftMail({
    required this.id,
    required this.fromUid,
    required this.toUid,
    required this.fromName,
    required this.subject,
    required this.redStars,
    this.claimed = false,
    this.createdAt,
  });

  final String id;
  final String fromUid;
  final String toUid;
  final String fromName;
  final String subject;
  final int redStars;
  final bool claimed;
  final DateTime? createdAt;

  factory GiftMail.fromDoc(String id, Map<String, dynamic> map) {
    DateTime? created;
    final c = map['createdAt'];
    if (c is String) created = DateTime.tryParse(c);
    return GiftMail(
      id: id,
      fromUid: (map['fromUid'] ?? '').toString(),
      toUid: (map['toUid'] ?? '').toString(),
      fromName: (map['fromName'] ?? '').toString(),
      subject: (map['subject'] ?? '선물').toString(),
      redStars: (map['redStars'] as num?)?.toInt() ?? 0,
      claimed: map['claimed'] == true,
      createdAt: created,
    );
  }
}
