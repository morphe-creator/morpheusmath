import 'package:morpheusmath/core/constants/star_economy.dart';

/// 친구 초대 방과 채널에 공개되는 온라인 방.
enum DuelMatchKind { friend, online }

/// 대기 목록에 올릴지. 친구 방은 초대된 사람만 본다.
enum DuelRoomVisibility { invite, listed }

/// 온라인 채널. 채널이 곧 출제 범위다.
enum DuelOnlineBand {
  foundation,
  standard,
  advanced;

  String get labelKo => switch (this) {
    DuelOnlineBand.foundation => '초등기초',
    DuelOnlineBand.standard => '초등기본',
    DuelOnlineBand.advanced => '초등심화',
  };

  /// 대기 목록 조회 키. 시작하거나 문항이 방 문서에 있으면 비운다.
  String get waitingListKey => 'online:$name:waiting';

  static DuelOnlineBand? fromWire(String? raw) {
    for (final band in DuelOnlineBand.values) {
      if (band.name == raw) return band;
    }
    return null;
  }
}

/// 2명 이상이고 방 안 전원이 준비된 뒤에만 시작한다.
enum DuelStartMode {
  auto,
  host;

  String get labelKo => switch (this) {
    DuelStartMode.auto => '자동',
    DuelStartMode.host => '방장',
  };

  static DuelStartMode fromWire(String? raw) {
    for (final mode in DuelStartMode.values) {
      if (mode.name == raw) return mode;
    }
    return DuelStartMode.auto;
  }
}

/// 온라인 방을 만들 때 고르는 값. 방 제목은 이 값으로만 만든다.
class DuelOnlineSettings {
  const DuelOnlineSettings({
    required this.band,
    required this.questionCount,
    required this.timeLimitMinutes,
    required this.maxPlayers,
    required this.startMode,
    this.settleSeconds = DuelSettleLimit.defaultSeconds,
  });

  final DuelOnlineBand band;
  final int questionCount;
  final int timeLimitMinutes;
  final int maxPlayers;
  final DuelStartMode startMode;

  /// 1등이 끝낸 뒤 판을 닫기까지의 시간(초). 방 제목에는 넣지 않는다.
  final int settleSeconds;

  static const defaultQuestionCount = StarEconomy.duelDefaultQuestionCount;
  static const defaultTimeLimitMinutes = 5;
  static const defaultMaxPlayers = StarEconomy.duelMaxPlayers;
  static const questionCountOptions = <int>[10, 15, 20, 30, 40, 50];

  bool get isValid =>
      questionCountOptions.contains(questionCount) &&
      timeLimitMinutes >= 2 &&
      timeLimitMinutes <= 10 &&
      maxPlayers >= 2 &&
      maxPlayers <= StarEconomy.duelMaxPlayers &&
      DuelSettleLimit.options.contains(settleSeconds);

  /// `초등기초 · 20문제 · 5분 · 8인 · 자동`
  String get title =>
      '${band.labelKo} · $questionCount문제 · $timeLimitMinutes분 · $maxPlayers인 · ${startMode.labelKo}';
}

/// 대결설정 제한시간: 1등(첫 제출)부터 판이 끝날 때까지. 30초 단위, 최대 3분.
abstract final class DuelSettleLimit {
  static const List<int> options = [30, 60, 90, 120, 150, 180];
  static const int defaultSeconds = 120;

  /// 저장된 값이 없거나 범위를 벗어나면 가장 가까운 선택지로 맞춘다.
  static int normalize(int? raw) {
    if (raw == null) return defaultSeconds;
    if (raw <= options.first) return options.first;
    if (raw >= options.last) return options.last;
    return ((raw / 30).round() * 30).clamp(options.first, options.last);
  }

  /// 30 → 30초, 60 → 1분, 90 → 1분 30초
  static String label(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m == 0) return '$s초';
    if (s == 0) return '$m분';
    return '$m분 $s초';
  }
}

/// 온라인 대기 방이 살아있는 시간, 그리고 한 명이 제출한 뒤 판을 닫는 시간.
abstract final class DuelOnlineTiming {
  /// 두 명 이상이 대기 중일 때 방을 유지하는 시간.
  static const waitingTtl = Duration(minutes: 15);

  /// 방장만 남아 있을 때 방을 유지하는 시간.
  static const hostOnlyTtl = Duration(minutes: 5);

  /// 누군가 제출한 뒤, 아직 못 푼 사람이 있어도 판을 끝내는 기본 시간.
  /// 방마다 [DuelSettleLimit]로 30초~3분을 고른다.
  static const settleGrace = Duration(seconds: DuelSettleLimit.defaultSeconds);
}

/// 만든 뒤 바꾸면 방 제목과 어긋나는 필드.
abstract final class DuelRoomLocks {
  static const titleInputs = [
    'band',
    'questionCount',
    'timeLimitMinutes',
    'maxPlayers',
    'startMode',
    'listTitle',
  ];

  static const friend = [
    'hostUid',
    'subject',
    'stageIds',
    'stageTitles',
    'questions',
    'settingsLocked',
    'maxPlayers',
    'questionCount',
    'timeLimitMinutes',
    'settleSeconds',
    'createdAt',
  ];

  static const online = [
    ...friend,
    'matchKind',
    'visibility',
    'band',
    'startMode',
    'listTitle',
  ];

  static bool titleInputsChanged(
    Map<String, Object?> before,
    Map<String, Object?> after,
  ) {
    for (final key in titleInputs) {
      if (before[key] != after[key]) return true;
    }
    return false;
  }
}
