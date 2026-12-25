/// 블록게임 「대전모드」(PvP) 규칙. 화면·서버와 분리된 순수 로직이다.
///
/// - 1:1 대결이 기본. 경기 설정: 일반전(내 능력치 강화 반영) / 친선전(양쪽 표준 스펙) / 호롱이와 대결.
/// - 제한시간 3분(180초) / 5분(300초), 색상 3색 / 4색.
/// - 뿌요뿌요 방식: 콤보(연속기)가 이어지는 동안 공격 게이지가 쌓이고, **콤보가 끊기는 순간**
///   쌓인 양만큼 함정 타일(벽돌·금속)을 상대에게 보낸다. 받은 함정은 먼저 예고 바에 쌓이고,
///   받은 쪽이 콤보를 끝내면 먼저 상쇄하고 남은 양만 되돌려 보낸다. 상쇄하지 못한 함정은
///   다음 「깨지 못한 배치」가 끝날 때 보드에 실제로 떨어진다.
/// - 타일을 놓을 곳이 없으면 즉시 KO 패배, 시간이 끝나면 점수가 높은 쪽 승리(같으면 무승부).
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

/// 경기 종류.
enum PvpMatchMode {
  /// 일반전: 각자 블록게임 능력치 강화가 그대로 반영된다(호롱의 구슬 1개).
  ranked('ranked', '일반전'),

  /// 친선전: 양쪽 모두 같은 표준 스펙(무료).
  friendly('friendly', '친선전'),

  /// 혼자 도전: 「호롱이와 대결」 Lv.1~10(표준 스펙, 무료). id는 예전 기록과 맞추려고 그대로 둔다.
  practiceAi('practice_ai', '호롱이와 대결');

  const PvpMatchMode(this.id, this.label);
  final String id;
  final String label;

  static PvpMatchMode fromId(Object? id) =>
      values.firstWhere((m) => m.id == id, orElse: () => PvpMatchMode.friendly);
}

/// 제한시간.
enum PvpTimeLimit {
  min3(180, '3분'),
  min5(300, '5분');

  const PvpTimeLimit(this.seconds, this.label);
  final int seconds;
  final String label;

  Duration get duration => Duration(seconds: seconds);

  static PvpTimeLimit fromSeconds(Object? s) =>
      values.firstWhere((t) => t.seconds == s, orElse: () => PvpTimeLimit.min3);
}

/// 새 타일에 나오는 색 가짓수.
enum PvpColorCount {
  three(3, '3색'),
  four(4, '4색');

  const PvpColorCount(this.count, this.label);
  final int count;
  final String label;

  static PvpColorCount fromCount(Object? c) =>
      values.firstWhere((v) => v.count == c, orElse: () => PvpColorCount.three);
}

enum PvpBattleRule {
  combo('combo', '콤보전'),
  skills('skills', '스킬전');

  const PvpBattleRule(this.id, this.label);
  final String id;
  final String label;
  static PvpBattleRule fromId(Object? id) => id == skills.id ? skills : combo;
}

/// 방 하나의 경기 설정(서버 방 문서에도 그대로 저장된다).
class PvpMatchSettings {
  const PvpMatchSettings({
    this.mode = PvpMatchMode.friendly,
    this.rule = PvpBattleRule.combo,
    this.timeLimit = PvpTimeLimit.min3,
    this.colors = PvpColorCount.three,
  });

  final PvpMatchMode mode;
  final PvpBattleRule rule;
  final PvpTimeLimit timeLimit;
  final PvpColorCount colors;

  PvpMatchSettings copyWith({
    PvpMatchMode? mode,
    PvpBattleRule? rule,
    PvpTimeLimit? timeLimit,
    PvpColorCount? colors,
  }) => PvpMatchSettings(
    mode: mode ?? this.mode,
    rule: rule ?? this.rule,
    timeLimit: timeLimit ?? this.timeLimit,
    colors: colors ?? this.colors,
  );

  Map<String, Object?> toMap() => {
    'mode': mode.id,
    if (rule != PvpBattleRule.combo) 'rule': rule.id,
    'seconds': timeLimit.seconds,
    'colors': colors.count,
  };

  static PvpMatchSettings fromMap(Object? raw) {
    if (raw is! Map) return const PvpMatchSettings();
    return PvpMatchSettings(
      mode: PvpMatchMode.fromId(raw['mode']),
      rule: PvpBattleRule.fromId(raw['rule']),
      timeLimit: PvpTimeLimit.fromSeconds(raw['seconds']),
      colors: PvpColorCount.fromCount(raw['colors']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PvpMatchSettings &&
      other.mode == mode &&
      other.rule == rule &&
      other.timeLimit == timeLimit &&
      other.colors == colors;

  @override
  int get hashCode => Object.hash(mode, rule, timeLimit, colors);
}

abstract final class PvpRules {
  static const int boardSize = LoungeBlockRules.boardSize;
  static const int handSize = LoungeBlockRules.handSize;

  /// 시작 전 카운트다운(초).
  static const int countdownSeconds = 3;

  /// 한 번에 보낼 수 있는 함정 타일 최대 개수.
  static const int maxSend = 12;

  /// Total attack cap, including upgrades and clear-size bonuses.
  static const int maxTotalSend = maxSend + 2;

  /// Each pair of actually removed cells beyond the usual four earns one
  /// cracked-steel trap. A crack without removal does not count.
  static int crackedTrapsForClear(int cleared) =>
      math.max(0, (cleared - LoungeBlockRules.minGroup) ~/ 2);

  static int attackWithClearBonus(int base, int bonus) =>
      math.min(maxTotalSend, base + bonus);

  /// 한 번의 투하에서 보드에 떨어지는 기본 최대 개수(나머지는 예고 바에 남는다).
  static const int baseDropCap = 6;

  /// 콤보 수 → 함정 타일 수(1콤보는 공격 없음).
  /// 2→1, 3→2, 4→4, 5→6, 6→8, 7→10, 8 이상→12.
  static int trapsForCombo(int combo) {
    if (combo < 2) return 0;
    const table = [1, 2, 4, 6, 8, 10, 12];
    return table[math.min(combo - 2, table.length - 1)];
  }

  /// 함정 타일 [count]개의 실제 목록. 세 번째마다 금속(내구도 2), 나머지는 벽돌(내구도 1).
  static List<int> trapTiles(int count) => [
    for (var i = 0; i < count; i++)
      (i % 3 == 2) ? LoungeBlockCell.steel : LoungeBlockCell.stone,
  ];

  /// 친선전·AI 연습의 표준 스펙(모든 능력치 Lv 2).
  static const int friendlyStandardLevel = 2;
  static const double friendlyLanternChance = 0.06;

  /// 친선전·호롱이와 대결은 동일한 세 스킬과 동일한 레벨을 사용한다.
  static const standardSkills = [
    LoungeEquippedSkill(LoungeSkillKind.red, friendlyStandardLevel),
    LoungeEquippedSkill(LoungeSkillKind.blue, friendlyStandardLevel),
    LoungeEquippedSkill(LoungeSkillKind.green, friendlyStandardLevel),
  ];
}

/// 한 선수의 대전용 능력치.
class PvpPlayerStats {
  const PvpPlayerStats({
    this.attackRate = 1,
    this.skillChargeRate = 1,
    this.comboSkillChargeBoost = 1,
    this.scoreComboBoost = 1,
    this.lanternChance = LoungeBlockRules.baseLanternChance,
    this.shuffles = 1,
    this.dropCap = PvpRules.baseDropCap,
    this.label = '기본',
  });

  /// 공격(함정 수)에 곱하는 배율. 점수 배율 강화 1단계마다 +6%.
  final double attackRate;
  final double skillChargeRate;
  final double comboSkillChargeBoost;

  /// 콤보 점수 배율(블록게임 점수 배율 강화와 같다).
  final double scoreComboBoost;

  /// 등불 블록 확률.
  final double lanternChance;

  /// 손패 바꾸기 횟수.
  final int shuffles;

  /// 한 번의 투하에서 떨어지는 최대 함정 수(장애물 저항 2단계마다 1 줄어든다, 최소 3).
  final int dropCap;

  final String label;

  /// 블록게임 능력치 강화 단계를 대전 능력치로 바꾼다.
  factory PvpPlayerStats.fromLevels(
    LoungeBlockUpgradeLevels l, {
    String label = '내 강화',
    double? lanternChance,
  }) {
    return PvpPlayerStats(
      attackRate: 1 + 0.06 * l.of(LoungeBlockUpgrade.comboBoost),
      skillChargeRate: 1 + 0.15 * l.of(LoungeBlockUpgrade.gaugeCharge),
      comboSkillChargeBoost: 1 + 0.20 * l.of(LoungeBlockUpgrade.comboGauge),
      scoreComboBoost: 1 + 0.25 * l.of(LoungeBlockUpgrade.comboBoost),
      lanternChance:
          lanternChance ??
          LoungeBlockRules.lanternChanceForLevel(l.of(LoungeBlockUpgrade.lantern)),
      shuffles: 1 + l.of(LoungeBlockUpgrade.helper),
      dropCap: math.max(
        3,
        PvpRules.baseDropCap - l.of(LoungeBlockUpgrade.stoneDelay) ~/ 2,
      ),
      label: label,
    );
  }

  /// 친선전·AI 연습 표준 스펙.
  static final PvpPlayerStats friendlyStandard = PvpPlayerStats.fromLevels(
    LoungeBlockUpgradeLevels({
      for (final u in LoungeBlockUpgrade.values)
        u: PvpRules.friendlyStandardLevel,
    }),
    label: '표준 스펙',
    lanternChance: PvpRules.friendlyLanternChance,
  );

  /// 경기 종류에 맞는 스펙. 일반전만 내 강화를 쓰고, 나머지는 양쪽 같은 표준 스펙.
  static PvpPlayerStats resolve(
    PvpMatchMode mode,
    LoungeBlockUpgradeLevels mine,
  ) => mode == PvpMatchMode.ranked
      ? PvpPlayerStats.fromLevels(mine)
      : friendlyStandard;

  /// [combo]로 끝난 연속기의 공격량(함정 수).
  int attackFor(int combo) {
    final base = PvpRules.trapsForCombo(combo);
    if (base == 0) return 0;
    return math.min(PvpRules.maxTotalSend, (base * attackRate).round());
  }

  Map<String, Object?> toMap() => {
    'attackRate': attackRate,
    'skillChargeRate': skillChargeRate,
    'comboSkillChargeBoost': comboSkillChargeBoost,
    'scoreComboBoost': scoreComboBoost,
    'lanternChance': lanternChance,
    'shuffles': shuffles,
    'dropCap': dropCap,
    'label': label,
  };

  static PvpPlayerStats fromMap(Object? raw) {
    if (raw is! Map) return const PvpPlayerStats();
    double d(Object? v, double f) => v is num ? v.toDouble() : f;
    int i(Object? v, int f) => v is num ? v.toInt() : f;
    return PvpPlayerStats(
      attackRate: d(raw['attackRate'], 1),
      skillChargeRate: d(raw['skillChargeRate'], 1),
      comboSkillChargeBoost: d(raw['comboSkillChargeBoost'], 1),
      scoreComboBoost: d(raw['scoreComboBoost'], 1),
      lanternChance: d(
        raw['lanternChance'],
        LoungeBlockRules.baseLanternChance,
      ),
      shuffles: i(raw['shuffles'], 1),
      dropCap: i(raw['dropCap'], PvpRules.baseDropCap),
      label: raw['label'] is String ? raw['label'] as String : '기본',
    );
  }
}

/// 경기 결과(내 쪽에서 본).
enum PvpOutcome { win, lose, draw }

/// 승패 판정 이유.
enum PvpEndReason { ko, timeUp }

/// 승패 판정. KO가 먼저, 아니면(시간 종료) 점수. 둘 다 KO면 점수로 가른다.
PvpOutcome pvpJudge({
  required int myScore,
  required int oppScore,
  required bool myKo,
  required bool oppKo,
}) {
  if (myKo != oppKo) return myKo ? PvpOutcome.lose : PvpOutcome.win;
  if (myScore == oppScore) return PvpOutcome.draw;
  return myScore > oppScore ? PvpOutcome.win : PvpOutcome.lose;
}

/// 남은 시간 표시(3:00 / 0:07).
String pvpClock(Duration remaining) {
  final s = remaining.isNegative ? 0 : (remaining.inMilliseconds / 1000).ceil();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
