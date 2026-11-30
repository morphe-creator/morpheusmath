import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_check.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/domain/duel_rating.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

enum DuelRoomStatus { waiting, playing, settling, finished, cancelled }

enum DuelMemberStatus {
  invited,
  joined,
  ready,
  playing,
  submitted,
  declined,
  kicked,
  absent,
  left,
}

enum DuelInviteKind { hostDirect, guestAskHost }

enum DuelInviteStatus {
  pending,
  hostConsent,
  accepted,
  declined,
  expired,
  roomFull,
  cancelled,
}

enum DuelRecordKind { win, loss, draw }

/// 대결 문항 유형. 문서에 `type`이 없으면 예전 방과 같이 객관식이다.
enum DuelQuestionType { choice, build }

class DuelQuestion {
  const DuelQuestion({
    required this.id,
    required this.prompt,
    required this.sentence,
    required this.options,
    required this.correctIndex,
    this.type = DuelQuestionType.choice,
    this.gloss = '',
    this.cards = const [],
    this.accepted = const [],
    this.imageAsset = '',
    this.sceneAsset = '',
    this.geometry = const {},
    this.function = const {},
  });

  final String id;
  final DuelQuestionType type;
  final String prompt;
  final String sentence;
  final List<String> options;
  final int correctIndex;

  /// 한글 뜻(영문법 작문·해석).
  final String gloss;

  /// 작문 카드. 방을 만들 때 한 번 섞어 저장하므로 모든 참가자가 같은 순서를 본다.
  final List<String> cards;

  /// 작문 정답 문장들(공백으로 이은 문자열). Firestore는 중첩 배열을 못 담는다.
  final List<String> accepted;

  /// 과학 연습과 같은 그래프·도표 경로.
  final String imageAsset;

  /// 과학 연습과 같은 장면 삽화 경로.
  final String sceneAsset;

  String get figureAsset =>
      imageAsset.isNotEmpty ? imageAsset : sceneAsset;

  /// 수학 도형(GeometryDiagramExtras를 맵으로 저장).
  final Map<String, dynamic> geometry;

  bool get hasGeometry => geometry['kind'] != null;

  /// 수학 함수 그래프 extras.
  final Map<String, dynamic> function;

  bool get hasFunctionGraph => function['kind'] != null;

  bool get isBuild => type == DuelQuestionType.build;

  /// 결과·오답 표시용 정답 문자열.
  String get answerLabel {
    if (isBuild) return accepted.isEmpty ? '' : accepted.first;
    if (correctIndex < 0 || correctIndex >= options.length) return '';
    return options[correctIndex];
  }

  /// 카드로 만든 문장이 정답 중 하나와 같은지(대소문자·끝 문장부호 무시).
  bool acceptsBuilt(List<String> built) =>
      DuelAnswerCheck.acceptsWords(built, accepted);

  DuelQuestion copyWith({
    List<String>? options,
    int? correctIndex,
    List<String>? cards,
  }) {
    return DuelQuestion(
      id: id,
      type: type,
      prompt: prompt,
      sentence: sentence,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      gloss: gloss,
      cards: cards ?? this.cards,
      accepted: accepted,
      imageAsset: imageAsset,
      sceneAsset: sceneAsset,
      geometry: geometry,
      function: function,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.name,
    'prompt': prompt,
    'sentence': sentence,
    'options': options,
    'correctIndex': correctIndex,
    if (gloss.isNotEmpty) 'gloss': gloss,
    if (isBuild) 'cards': cards,
    // 객관식도 필기 대결용 다른 정답(동의어)이 있으면 남긴다.
    if (isBuild || accepted.isNotEmpty) 'accepted': accepted,
    if (imageAsset.isNotEmpty) 'imageAsset': imageAsset,
    if (sceneAsset.isNotEmpty) 'sceneAsset': sceneAsset,
    if (geometry.isNotEmpty) 'geometry': geometry,
    if (function.isNotEmpty) 'function': function,
  };

  factory DuelQuestion.fromMap(Map<String, dynamic> map) {
    List<String> strings(dynamic raw) {
      if (raw is! List) return const [];
      return [for (final e in raw) e.toString()];
    }

    return DuelQuestion(
      id: (map['id'] ?? '').toString(),
      type: map['type']?.toString() == DuelQuestionType.build.name
          ? DuelQuestionType.build
          : DuelQuestionType.choice,
      prompt: (map['prompt'] ?? '').toString(),
      sentence: (map['sentence'] ?? '').toString(),
      options: strings(map['options']),
      correctIndex: (map['correctIndex'] as num?)?.toInt() ?? 0,
      gloss: (map['gloss'] ?? '').toString(),
      cards: strings(map['cards']),
      accepted: strings(map['accepted']),
      imageAsset: (map['imageAsset'] ?? '').toString(),
      sceneAsset: (map['sceneAsset'] ?? '').toString(),
      geometry: map['geometry'] is Map
          ? Map<String, dynamic>.from(map['geometry'] as Map)
          : const {},
      function: map['function'] is Map
          ? Map<String, dynamic>.from(map['function'] as Map)
          : const {},
    );
  }
}

class DuelMember {
  const DuelMember({
    required this.uid,
    required this.displayName,
    this.photoUrl,
    this.characterId,
    this.backgroundId,
    this.frameId,
    required this.status,
    this.joinedAt,
    this.invitedAt,
    this.readyAt,
    this.submittedAt,
    this.correctCount = 0,
    this.elapsedMs = 0,
    this.ticketPaid = false,
    this.recordWritten = false,
    this.retired = false,
    this.starRefunded = false,
    this.stats,
  });

  final String uid;
  final String displayName;
  final String? photoUrl;
  final String? characterId;
  final String? backgroundId;
  final String? frameId;
  final DuelMemberStatus status;
  final DateTime? joinedAt;
  final DateTime? invitedAt;
  final DateTime? readyAt;
  final DateTime? submittedAt;
  final int correctCount;
  final int elapsedMs;
  final bool ticketPaid;
  final bool recordWritten;

  /// 제한 시간 안에 끝내지 못해 강제로 마감된 사람. 꼴찌로 친다.
  final bool retired;

  /// 1등이라 준비 때 낸 노랑 별을 돌려받았는지.
  final bool starRefunded;

  /// 입장할 때 복사해 둔 급수·전적. 상대 프로필에서 보여 준다.
  final DuelStats? stats;

  int get rating => stats?.rating ?? DuelRating.initial;

  String get gradeLabel => DuelRating.gradeLabel(rating);

  bool get isInRoom =>
      status == DuelMemberStatus.joined ||
      status == DuelMemberStatus.ready ||
      status == DuelMemberStatus.playing ||
      status == DuelMemberStatus.submitted;

  bool get occupiesSlot => isInRoom || status == DuelMemberStatus.invited;

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'displayName': displayName,
    if (photoUrl != null) 'photoUrl': photoUrl,
    if (characterId != null) 'characterId': characterId,
    if (backgroundId != null) 'backgroundId': backgroundId,
    if (frameId != null) 'frameId': frameId,
    'status': status.name,
    if (joinedAt != null) 'joinedAt': joinedAt!.toIso8601String(),
    if (invitedAt != null) 'invitedAt': invitedAt!.toIso8601String(),
    if (readyAt != null) 'readyAt': readyAt!.toIso8601String(),
    if (submittedAt != null) 'submittedAt': submittedAt!.toIso8601String(),
    'correctCount': correctCount,
    'elapsedMs': elapsedMs,
    'ticketPaid': ticketPaid,
    'recordWritten': recordWritten,
    if (retired) 'retired': true,
    if (starRefunded) 'starRefunded': true,
    if (stats != null) 'stats': stats!.toMap(),
  };

  factory DuelMember.fromMap(Map<String, dynamic> map) {
    DateTime? parse(dynamic v) {
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    final st = DuelMemberStatus.values.firstWhere(
      (e) => e.name == map['status']?.toString(),
      orElse: () => DuelMemberStatus.joined,
    );
    return DuelMember(
      uid: (map['uid'] ?? '').toString(),
      displayName: (map['displayName'] ?? '플레이어').toString(),
      photoUrl: map['photoUrl']?.toString(),
      characterId: map['characterId']?.toString(),
      backgroundId: map['backgroundId']?.toString(),
      frameId: map['frameId']?.toString(),
      status: st,
      joinedAt: parse(map['joinedAt']),
      invitedAt: parse(map['invitedAt']),
      readyAt: parse(map['readyAt']),
      submittedAt: parse(map['submittedAt']),
      correctCount: (map['correctCount'] as num?)?.toInt() ?? 0,
      elapsedMs: (map['elapsedMs'] as num?)?.toInt() ?? 0,
      ticketPaid: map['ticketPaid'] == true,
      recordWritten: map['recordWritten'] == true,
      retired: map['retired'] == true,
      starRefunded: map['starRefunded'] == true,
      stats: map['stats'] is Map ? DuelStats.fromMap(map['stats']) : null,
    );
  }

  DuelMember copyWith({
    DuelMemberStatus? status,
    DateTime? readyAt,
    DateTime? submittedAt,
    int? correctCount,
    int? elapsedMs,
    bool? ticketPaid,
    bool? recordWritten,
    String? characterId,
    String? backgroundId,
    String? frameId,
    bool? retired,
    DuelStats? stats,
  }) {
    return DuelMember(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl,
      characterId: characterId ?? this.characterId,
      backgroundId: backgroundId ?? this.backgroundId,
      frameId: frameId ?? this.frameId,
      status: status ?? this.status,
      joinedAt: joinedAt,
      invitedAt: invitedAt,
      readyAt: readyAt ?? this.readyAt,
      submittedAt: submittedAt ?? this.submittedAt,
      correctCount: correctCount ?? this.correctCount,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      ticketPaid: ticketPaid ?? this.ticketPaid,
      recordWritten: recordWritten ?? this.recordWritten,
      retired: retired ?? this.retired,
      starRefunded: starRefunded,
      stats: stats ?? this.stats,
    );
  }
}

class DuelRoom {
  const DuelRoom({
    required this.id,
    required this.hostUid,
    required this.status,
    required this.subject,
    required this.stageIds,
    required this.stageTitles,
    required this.questions,
    required this.settingsLocked,
    required this.members,
    required this.maxPlayers,
    this.questionCount = StarEconomy.duelDefaultQuestionCount,
    this.timeLimitMinutes = 5,
    this.settleSeconds = DuelSettleLimit.defaultSeconds,
    this.createdAt,
    this.firstSubmittedAt,
    this.winnerUids = const [],
    this.resultKind,
    this.matchKind = DuelMatchKind.friend,
    this.visibility = DuelRoomVisibility.invite,
    this.band,
    this.startMode = DuelStartMode.auto,
    this.listTitle,
    this.answerMode = DuelAnswerMode.choice,
  });

  final String id;
  final String hostUid;
  final DuelRoomStatus status;
  final HomeworkSubject subject;
  final List<String> stageIds;
  final List<String> stageTitles;
  final List<DuelQuestion> questions;
  final bool settingsLocked;
  final Map<String, DuelMember> members;
  final int maxPlayers;
  final int questionCount;
  final int timeLimitMinutes;

  /// 1등(첫 제출)부터 판이 끝날 때까지의 시간(초).
  final int settleSeconds;
  final DateTime? createdAt;
  final DateTime? firstSubmittedAt;
  final List<String> winnerUids;
  final DuelRecordKind? resultKind;
  final DuelMatchKind matchKind;
  final DuelRoomVisibility visibility;
  final DuelOnlineBand? band;
  final DuelStartMode startMode;
  final String? listTitle;

  /// 답하기 방식(객관식·필기 입력). 방장이 만들 때 정하고 모두 같이 쓴다.
  final DuelAnswerMode answerMode;

  /// 온라인 방 제목은 생성 설정과 같아야 한다. 친구 방은 제목이 없다.
  bool get onlineTitleMatchesSettings {
    if (matchKind != DuelMatchKind.online) return listTitle == null;
    final band = this.band;
    if (band == null || listTitle == null) return false;
    return listTitle ==
        DuelOnlineSettings(
          band: band,
          questionCount: questionCount,
          timeLimitMinutes: timeLimitMinutes,
          maxPlayers: maxPlayers,
          startMode: startMode,
        ).title;
  }

  int get occupiedSlots => members.values.where((m) => m.occupiesSlot).length;

  bool get isFull => occupiedSlots >= maxPlayers;

  /// null이면 [uid]가 이 온라인 대기 방에 들어갈 수 있다.
  /// 이미 들어와 있어도 null이다.
  String? blockOnlineJoin(String uid) {
    if (matchKind != DuelMatchKind.online ||
        visibility != DuelRoomVisibility.listed) {
      return '온라인 대기 방이 아닙니다.';
    }
    if (status == DuelRoomStatus.cancelled) return '방이 닫혔습니다.';
    if (status != DuelRoomStatus.waiting) return '이미 시작된 방입니다.';
    final existing = members[uid];
    if (existing != null && existing.isInRoom) return null;
    if (existing != null && existing.status == DuelMemberStatus.kicked) {
      return '이 방에는 다시 들어갈 수 없습니다.';
    }
    if (isFull) return '방이 가득 찼습니다.';
    return null;
  }

  /// 온라인 대기 방이 유지 시간을 넘겼는지.
  /// 방장만 있으면 5분, 두 명 이상이면 15분이다.
  bool isWaitingExpired([DateTime? now]) {
    if (matchKind != DuelMatchKind.online || status != DuelRoomStatus.waiting) {
      return false;
    }
    final created = createdAt;
    if (created == null) return false;
    final clock = now ?? DateTime.now();
    final ttl = inRoom.length < 2
        ? DuelOnlineTiming.hostOnlyTtl
        : DuelOnlineTiming.waitingTtl;
    return !clock.isBefore(created.add(ttl));
  }

  /// 채널 목록에 보일 방. 시작한 방과 유지 시간이 지난 방은 빠진다.
  /// 가득 찬 방은 안에 있는 사람만 본다.
  bool visibleInOnlineList(String? uid, {DateTime? now}) {
    if (status != DuelRoomStatus.waiting) return false;
    if (isWaitingExpired(now)) return false;
    if (!isFull) return true;
    final me = uid == null ? null : members[uid];
    return me != null && me.isInRoom;
  }

  DuelRoom withQuestions(List<DuelQuestion> next) {
    return DuelRoom(
      id: id,
      hostUid: hostUid,
      status: status,
      subject: subject,
      stageIds: stageIds,
      stageTitles: stageTitles,
      questions: next,
      settingsLocked: settingsLocked,
      members: members,
      maxPlayers: maxPlayers,
      questionCount: questionCount,
      timeLimitMinutes: timeLimitMinutes,
      settleSeconds: settleSeconds,
      createdAt: createdAt,
      firstSubmittedAt: firstSubmittedAt,
      winnerUids: winnerUids,
      resultKind: resultKind,
      matchKind: matchKind,
      visibility: visibility,
      band: band,
      startMode: startMode,
      listTitle: listTitle,
      answerMode: answerMode,
    );
  }

  List<DuelMember> get inRoom =>
      members.values.where((m) => m.isInRoom).toList();

  bool get allInRoomReady {
    final live = inRoom;
    return live.length >= 2 &&
        live.every(
          (m) =>
              m.status == DuelMemberStatus.ready ||
              m.status == DuelMemberStatus.playing ||
              m.status == DuelMemberStatus.submitted,
        );
  }

  bool get allSubmitted {
    final live = inRoom;
    return live.isNotEmpty &&
        live.every((m) => m.status == DuelMemberStatus.submitted);
  }

  Duration get settleGrace => Duration(seconds: settleSeconds);

  /// 첫 제출 시각부터 [settleSeconds]. 그 안에 제출하지 못한 사람은 기권(0점)으로 판이 끝난다.
  DateTime? get forceEndAt {
    final t = firstSubmittedAt;
    if (t == null) return null;
    return t.add(settleGrace);
  }

  bool forceEndDue([DateTime? now]) {
    final end = forceEndAt;
    if (end == null) return false;
    return !(now ?? DateTime.now()).isBefore(end);
  }

  /// 첫 제출 후 강제 종료까지 남은 초. [forceEndAt]이 없으면 [fallbackStart]부터 센다.
  int waitSecondsLeft({DateTime? now, DateTime? fallbackStart}) {
    final n = now ?? DateTime.now();
    final end = forceEndAt ?? fallbackStart?.add(settleGrace);
    if (end == null) return settleGrace.inSeconds;
    final s = end.difference(n).inSeconds;
    return s < 0 ? 0 : s;
  }

  factory DuelRoom.fromDoc(String id, Map<String, dynamic> map) {
    final members = <String, DuelMember>{};
    final rawM = map['members'];
    if (rawM is Map) {
      rawM.forEach((k, v) {
        if (v is Map) {
          members[k.toString()] = DuelMember.fromMap(
            Map<String, dynamic>.from(v),
          );
        }
      });
    }
    final qs = <DuelQuestion>[];
    final rawQ = map['questions'];
    if (rawQ is List) {
      for (final e in rawQ) {
        if (e is Map) {
          qs.add(DuelQuestion.fromMap(Map<String, dynamic>.from(e)));
        }
      }
    }
    DateTime? created;
    final c = map['createdAt'];
    if (c is String) created = DateTime.tryParse(c);
    DateTime? firstSubmit;
    final fs = map['firstSubmittedAt'];
    if (fs is String) firstSubmit = DateTime.tryParse(fs);
    final winners = <String>[];
    final rawW = map['winnerUids'];
    if (rawW is List) {
      for (final e in rawW) {
        winners.add(e.toString());
      }
    }
    DuelRecordKind? kind;
    final rk = map['resultKind']?.toString();
    if (rk == 'win') kind = DuelRecordKind.win;
    if (rk == 'draw') kind = DuelRecordKind.draw;
    if (rk == 'loss') kind = DuelRecordKind.loss;
    final matchRaw = map['matchKind']?.toString();
    final matchKind = DuelMatchKind.values.firstWhere(
      (e) => e.name == matchRaw,
      orElse: () => DuelMatchKind.friend,
    );
    final visibilityRaw = map['visibility']?.toString();
    final visibility = DuelRoomVisibility.values.firstWhere(
      (e) => e.name == visibilityRaw,
      orElse: () => matchKind == DuelMatchKind.online
          ? DuelRoomVisibility.listed
          : DuelRoomVisibility.invite,
    );
    return DuelRoom(
      id: id,
      hostUid: (map['hostUid'] ?? '').toString(),
      status: DuelRoomStatus.values.firstWhere(
        (e) => e.name == map['status']?.toString(),
        orElse: () => DuelRoomStatus.waiting,
      ),
      subject: HomeworkSubjectX.fromWire(map['subject']?.toString()),
      stageIds: [
        for (final e in (map['stageIds'] as List? ?? const [])) e.toString(),
      ],
      stageTitles: [
        for (final e in (map['stageTitles'] as List? ?? const [])) e.toString(),
      ],
      questions: qs,
      settingsLocked: map['settingsLocked'] == true,
      members: members,
      maxPlayers:
          (map['maxPlayers'] as num?)?.toInt() ?? StarEconomy.duelMaxPlayers,
      questionCount:
          (map['questionCount'] as num?)?.toInt() ??
          StarEconomy.duelDefaultQuestionCount,
      timeLimitMinutes: (map['timeLimitMinutes'] as num?)?.toInt() ?? 5,
      settleSeconds: DuelSettleLimit.normalize(
        (map['settleSeconds'] as num?)?.toInt(),
      ),
      createdAt: created,
      firstSubmittedAt: firstSubmit,
      winnerUids: winners,
      resultKind: kind,
      matchKind: matchKind,
      visibility: visibility,
      band: DuelOnlineBand.fromWire(map['band']?.toString()),
      startMode: DuelStartMode.fromWire(map['startMode']?.toString()),
      listTitle: map['listTitle']?.toString(),
      answerMode: DuelAnswerMode.effective(
        HomeworkSubjectX.fromWire(map['subject']?.toString()),
        DuelAnswerMode.fromWire(map['answerMode']?.toString()),
      ),
    );
  }
}

class DuelInvite {
  const DuelInvite({
    required this.id,
    required this.roomId,
    required this.fromUid,
    required this.fromName,
    required this.toUid,
    required this.kind,
    required this.status,
    this.targetUid,
    this.targetName,
    this.createdAt,
  });

  final String id;
  final String roomId;
  final String fromUid;
  final String fromName;
  final String toUid;
  final DuelInviteKind kind;
  final DuelInviteStatus status;
  final String? targetUid;
  final String? targetName;
  final DateTime? createdAt;

  factory DuelInvite.fromDoc(String id, Map<String, dynamic> map) {
    DateTime? created;
    final c = map['createdAt'];
    if (c is String) created = DateTime.tryParse(c);
    return DuelInvite(
      id: id,
      roomId: (map['roomId'] ?? '').toString(),
      fromUid: (map['fromUid'] ?? '').toString(),
      fromName: (map['fromName'] ?? '').toString(),
      toUid: (map['toUid'] ?? '').toString(),
      kind: map['kind'] == 'guestAskHost'
          ? DuelInviteKind.guestAskHost
          : DuelInviteKind.hostDirect,
      status: DuelInviteStatus.values.firstWhere(
        (e) => e.name == map['status']?.toString(),
        orElse: () => DuelInviteStatus.pending,
      ),
      targetUid: map['targetUid']?.toString(),
      targetName: map['targetName']?.toString(),
      createdAt: created,
    );
  }
}

class DuelRecord {
  const DuelRecord({this.wins = 0, this.losses = 0, this.draws = 0});

  final int wins;
  final int losses;
  final int draws;

  factory DuelRecord.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const DuelRecord();
    return DuelRecord(
      wins: (map['wins'] as num?)?.toInt() ?? 0,
      losses: (map['losses'] as num?)?.toInt() ?? 0,
      draws: (map['draws'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'wins': wins,
    'losses': losses,
    'draws': draws,
  };
}

/// 점수 우선, 같으면 빠른 사람. 둘 다 같으면 무승부.
class DuelOutcome {
  const DuelOutcome({required this.winnerUids, required this.kind});

  final List<String> winnerUids;
  final DuelRecordKind kind;

  static DuelOutcome fromMembers(Iterable<DuelMember> live) {
    final submitted = live
        .where((m) => m.status == DuelMemberStatus.submitted)
        .toList();
    if (submitted.isEmpty) {
      return const DuelOutcome(winnerUids: [], kind: DuelRecordKind.draw);
    }
    submitted.sort((a, b) {
      final byScore = b.correctCount.compareTo(a.correctCount);
      if (byScore != 0) return byScore;
      return a.elapsedMs.compareTo(b.elapsedMs);
    });
    final best = submitted.first;
    final tied = submitted
        .where(
          (m) =>
              m.correctCount == best.correctCount &&
              m.elapsedMs == best.elapsedMs,
        )
        .map((m) => m.uid)
        .toList();
    if (tied.length > 1) {
      return DuelOutcome(winnerUids: tied, kind: DuelRecordKind.draw);
    }
    return DuelOutcome(winnerUids: [best.uid], kind: DuelRecordKind.win);
  }
}
