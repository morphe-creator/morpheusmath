import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';

/// 별관 학습소의 두 주요 길.
enum AnnexPathKind { hangul, number }

/// 한 길(한글 길 또는 숫자 길)의 진행 상태.
class AnnexPathState {
  const AnnexPathState({
    required this.cleared,
    required this.openThrough,
    required this.stars,
    required this.boss,
    this.lastStepLevel,
    this.lastStepIndex,
    this.migrated = true,
  });

  final int cleared;
  final int openThrough;
  final Map<int, int> stars;
  final Map<int, bool> boss;
  final int? lastStepLevel;
  final int? lastStepIndex;
  final bool migrated;

  bool isUnlocked(int level) => level >= 1 && level <= openThrough;

  bool isCleared(int level) => level >= 1 && level <= cleared;

  int starsFor(int level) => stars[level] ?? 0;

  int get totalStars => stars.values.fold<int>(0, (a, b) => a + b);

  AnnexPathState copyWith({
    int? cleared,
    int? openThrough,
    Map<int, int>? stars,
    Map<int, bool>? boss,
    int? lastStepLevel,
    int? lastStepIndex,
    bool clearLastStep = false,
    bool? migrated,
  }) {
    return AnnexPathState(
      cleared: cleared ?? this.cleared,
      openThrough: openThrough ?? this.openThrough,
      stars: stars ?? this.stars,
      boss: boss ?? this.boss,
      lastStepLevel: clearLastStep ? null : (lastStepLevel ?? this.lastStepLevel),
      lastStepIndex: clearLastStep ? null : (lastStepIndex ?? this.lastStepIndex),
      migrated: migrated ?? this.migrated,
    );
  }

  Map<String, dynamic> toJson() => {
    'cleared': cleared,
    'openThrough': openThrough,
    'stars': {for (final e in stars.entries) '${e.key}': e.value},
    'boss': {for (final e in boss.entries) '${e.key}': e.value},
    if (lastStepLevel != null && lastStepIndex != null)
      'lastStep': {'level': lastStepLevel, 'step': lastStepIndex},
    'migrated': migrated,
  };

  factory AnnexPathState.fromJson(
    Map<String, dynamic> json, {
    required int maxLevel,
  }) {
    final cleared = ((json['cleared'] as num?)?.toInt() ?? 0).clamp(0, maxLevel);
    final rawOpen = (json['openThrough'] as num?)?.toInt() ?? 1;
    final minOpen = math.min(maxLevel, cleared + 1);
    final openThrough = math.max(minOpen, rawOpen).clamp(1, maxLevel);
    final stars = <int, int>{};
    final rawStars = json['stars'];
    if (rawStars is Map) {
      for (final e in rawStars.entries) {
        final k = int.tryParse('${e.key}');
        final v = (e.value as num?)?.toInt();
        if (k != null && v != null && k >= 1 && k <= maxLevel) {
          stars[k] = v.clamp(0, 3);
        }
      }
    }
    final boss = <int, bool>{};
    final rawBoss = json['boss'];
    if (rawBoss is Map) {
      for (final e in rawBoss.entries) {
        final k = int.tryParse('${e.key}');
        if (k != null && e.value == true) {
          boss[k] = true;
        }
      }
    }
    int? lastLevel;
    int? lastStep;
    final rawLast = json['lastStep'];
    if (rawLast is Map) {
      lastLevel = (rawLast['level'] as num?)?.toInt();
      lastStep = (rawLast['step'] as num?)?.toInt();
    }
    return AnnexPathState(
      cleared: cleared,
      openThrough: openThrough,
      stars: stars,
      boss: boss,
      lastStepLevel: lastLevel,
      lastStepIndex: lastStep,
      migrated: json['migrated'] == true,
    );
  }
}

/// 허브 왼쪽 「오늘의 놀이」가 안내할 대상.
class AnnexTodayPlan {
  const AnnexTodayPlan({
    required this.path,
    required this.level,
    required this.initialStep,
    required this.allCompleted,
  });

  final AnnexPathKind path;
  final int level;
  final int initialStep;
  final bool allCompleted;
}

/// 별관 한글 길(Lv.1~10)과 숫자 길(Lv.1~7)의 진도 저장소.
///
/// 기존 키(hangul_level_progress_v1, hangul_paid_level_unlock_v1,
/// early_math_completed_*)는 지우지 않고 읽기만 해서 새 키로 옮긴다.
class AnnexPathProgress {
  AnnexPathProgress._(
    this._prefs, {
    required this.hangul,
    required this.number,
    required this.lastPlayedPath,
  });

  static const hangulKey = 'annex_hangul_path_v1';
  static const numberKey = 'annex_number_path_v1';
  static const todayKey = 'annex_today_v1';
  static const toddlerLogKey = 'annex_toddler_log_v1';

  static const hangulMaxLevel = 10;
  static const numberMaxLevel = 7;

  final SharedPreferences _prefs;
  AnnexPathState hangul;
  AnnexPathState number;
  AnnexPathKind lastPlayedPath;

  AnnexPathState stateOf(AnnexPathKind path) =>
      path == AnnexPathKind.hangul ? hangul : number;

  static int maxLevelOf(AnnexPathKind path) =>
      path == AnnexPathKind.hangul ? hangulMaxLevel : numberMaxLevel;

  /// 놀이 퀴즈 정답률 80% 이상이면 통과하고 다음 레벨이 열린다.
  static bool passes({required int correct, required int total}) =>
      total > 0 && correct * 100 >= total * 80;

  /// 100% = 별 3개, 90% 이상 = 별 2개, 80% 이상 = 별 1개, 80% 미만 = 0개.
  static int starsFor({required int correct, required int total}) {
    if (total <= 0) return 0;
    if (correct >= total) return 3;
    if (correct * 100 >= total * 90) return 2;
    if (correct * 100 >= total * 80) return 1;
    return 0;
  }

  static Future<AnnexPathProgress> load([SharedPreferences? prefs]) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    var hangulState = _decodeState(store.getString(hangulKey), hangulMaxLevel);
    var numberState = _decodeState(store.getString(numberKey), numberMaxLevel);

    if (hangulState == null) {
      hangulState = await _migrateHangul(store);
      await store.setString(hangulKey, jsonEncode(hangulState.toJson()));
    }
    if (numberState == null) {
      numberState = _migrateNumber(store);
      await store.setString(numberKey, jsonEncode(numberState.toJson()));
    }

    var lastPath = AnnexPathKind.hangul;
    final rawToday = store.getString(todayKey);
    if (rawToday != null && rawToday.isNotEmpty) {
      try {
        final map = jsonDecode(rawToday);
        if (map is Map && map['path'] == 'number') {
          lastPath = AnnexPathKind.number;
        }
      } catch (_) {}
    }

    return AnnexPathProgress._(
      store,
      hangul: hangulState,
      number: numberState,
      lastPlayedPath: lastPath,
    );
  }

  static AnnexPathState? _decodeState(String? raw, int maxLevel) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AnnexPathState.fromJson(
          decoded.cast<String, dynamic>(),
          maxLevel: maxLevel,
        );
      }
    } catch (_) {}
    return null;
  }

  /// 설계안 7절: 기존 hangul_level_progress_v1 + hangul_paid_level_unlock_v1 읽기 전용 이관.
  static Future<AnnexPathState> _migrateHangul(SharedPreferences prefs) async {
    final legacy = await KoreanHangulLevelProgress.load();

    final pCleared = legacy.clearedLevel(KoreanHangulActivity.pronounce);
    final dCleared = legacy.clearedLevel(KoreanHangulActivity.dictation);
    final wCleared = legacy.clearedLevel(KoreanHangulActivity.word);
    final sCleared = legacy.clearedLevel(KoreanHangulActivity.sentenceDictation);
    final spCleared = legacy.clearedLevel(KoreanHangulActivity.speech);

    var cleared = 0;
    var openThrough = 1;

    if (pCleared >= 1) openThrough = math.max(openThrough, 1);
    if (pCleared >= 2) cleared = math.max(cleared, 2);
    if (pCleared >= 4) {
      cleared = math.max(cleared, 3);
      openThrough = math.max(openThrough, 5);
    }
    if (dCleared >= 1) cleared = math.max(cleared, 4);
    if (dCleared >= 2) openThrough = math.max(openThrough, 6);
    if (dCleared >= 10) {
      cleared = math.max(cleared, 6);
      openThrough = math.max(openThrough, 7);
    }
    if (wCleared >= 1) cleared = math.max(cleared, 6);
    if (wCleared >= 2) cleared = math.max(cleared, 7);
    if (sCleared >= 1) openThrough = math.max(openThrough, 9);
    if (sCleared >= 2) cleared = math.max(cleared, 9);
    if (spCleared >= 1) openThrough = math.max(openThrough, 10);

    // 노랑별로 이미 열어 둔 단계는 새 길에서도 열린 상태로 이어 준다.
    final pOpen = legacy.openThrough(KoreanHangulActivity.pronounce);
    final dOpen = legacy.openThrough(KoreanHangulActivity.dictation);
    final wOpen = legacy.openThrough(KoreanHangulActivity.word);
    final sOpen = legacy.openThrough(KoreanHangulActivity.sentenceDictation);
    final spOpen = legacy.openThrough(KoreanHangulActivity.speech);

    if (pOpen >= 2) openThrough = math.max(openThrough, 2);
    if (pOpen >= 4) openThrough = math.max(openThrough, 5);
    if (dOpen >= 2) openThrough = math.max(openThrough, 6);
    if (dOpen >= 10) openThrough = math.max(openThrough, 7);
    if (wOpen >= 2) openThrough = math.max(openThrough, 7);
    if (sOpen >= 2) openThrough = math.max(openThrough, 9);
    if (spOpen >= 2) openThrough = math.max(openThrough, 10);

    openThrough = math.max(openThrough, math.min(hangulMaxLevel, cleared + 1));
    openThrough = openThrough.clamp(1, hangulMaxLevel);

    final stars = <int, int>{
      for (var lv = 1; lv <= cleared; lv++) lv: 1,
    };

    return AnnexPathState(
      cleared: cleared,
      openThrough: openThrough,
      stars: stars,
      boss: const {},
      migrated: true,
    );
  }

  /// 설계안 7절: early-number-01~08 완료 기록으로 숫자 길 연속 통과 이관.
  static AnnexPathState _migrateNumber(SharedPreferences prefs) {
    final keys = prefs.getKeys();
    bool hasUnit(String unitId) {
      final prefix = 'early_math_completed_${unitId}_';
      for (final k in keys) {
        if (k.startsWith(prefix) && prefs.getBool(k) == true) {
          return true;
        }
      }
      return false;
    }

    final levelDone = <int, bool>{
      1: hasUnit('early-number-01'),
      2: hasUnit('early-number-02'),
      3: hasUnit('early-number-03'),
      4: hasUnit('early-number-04'),
      5: false, // Lv.5 가르기와 모으기는 신규
      6: hasUnit('early-number-05') || hasUnit('early-number-06'),
      7: hasUnit('early-number-07') || hasUnit('early-number-08'),
    };

    var cleared = 0;
    for (var lv = 1; lv <= numberMaxLevel; lv++) {
      if (levelDone[lv] == true) {
        cleared = lv;
      } else {
        break;
      }
    }

    final openThrough = math.min(numberMaxLevel, cleared + 1);
    final stars = <int, int>{
      for (var lv = 1; lv <= cleared; lv++) lv: 1,
    };
    return AnnexPathState(
      cleared: cleared,
      openThrough: openThrough,
      stars: stars,
      boss: const {},
      migrated: true,
    );
  }

  /// 설계안 2절: 오늘의 놀이 고르는 규칙.
  AnnexTodayPlan todayPlan() {
    // 1. 하다 멈춘 레벨이 있으면 그 레벨의 멈춘 단계부터.
    if (lastPlayedPath == AnnexPathKind.number &&
        number.lastStepLevel != null &&
        number.lastStepIndex != null) {
      return AnnexTodayPlan(
        path: AnnexPathKind.number,
        level: number.lastStepLevel!.clamp(1, numberMaxLevel),
        initialStep: number.lastStepIndex!.clamp(0, 3),
        allCompleted: false,
      );
    }
    if (hangul.lastStepLevel != null && hangul.lastStepIndex != null) {
      return AnnexTodayPlan(
        path: AnnexPathKind.hangul,
        level: hangul.lastStepLevel!.clamp(1, hangulMaxLevel),
        initialStep: hangul.lastStepIndex!.clamp(0, 3),
        allCompleted: false,
      );
    }
    if (number.lastStepLevel != null && number.lastStepIndex != null) {
      return AnnexTodayPlan(
        path: AnnexPathKind.number,
        level: number.lastStepLevel!.clamp(1, numberMaxLevel),
        initialStep: number.lastStepIndex!.clamp(0, 3),
        allCompleted: false,
      );
    }

    final hangulDone = hangul.cleared >= hangulMaxLevel;
    final numberDone = number.cleared >= numberMaxLevel;

    // 4. 두 길을 모두 끝낸 아이.
    if (hangulDone && numberDone) {
      return const AnnexTodayPlan(
        path: AnnexPathKind.hangul,
        level: hangulMaxLevel,
        initialStep: 0,
        allCompleted: true,
      );
    }

    // 2. 마지막으로 공부한 길의 다음 레벨(그 길이 끝났으면 다른 길).
    if (lastPlayedPath == AnnexPathKind.number && !numberDone) {
      return AnnexTodayPlan(
        path: AnnexPathKind.number,
        level: math.min(numberMaxLevel, number.cleared + 1),
        initialStep: 0,
        allCompleted: false,
      );
    }
    if (!hangulDone) {
      return AnnexTodayPlan(
        path: AnnexPathKind.hangul,
        level: math.min(hangulMaxLevel, hangul.cleared + 1),
        initialStep: 0,
        allCompleted: false,
      );
    }
    return AnnexTodayPlan(
      path: AnnexPathKind.number,
      level: math.min(numberMaxLevel, number.cleared + 1),
      initialStep: 0,
      allCompleted: false,
    );
  }

  /// 레벨 안 중간 단계 저장(이어하기용).
  Future<void> saveResumeStep({
    required AnnexPathKind path,
    required int level,
    required int step,
  }) async {
    final maxLevel = maxLevelOf(path);
    final current = stateOf(path);
    final updated = current.copyWith(
      lastStepLevel: level.clamp(1, maxLevel),
      lastStepIndex: step.clamp(0, 3),
    );
    _setState(path, updated);
    lastPlayedPath = path;
    await _persistPath(path, updated);
    await _persistToday(path, level);
  }

  /// 레벨 결과 저장. 새로 다음 레벨이 열렸으면 true.
  Future<bool> recordLevelResult({
    required AnnexPathKind path,
    required int level,
    required int correct,
    required int total,
  }) async {
    final maxLevel = maxLevelOf(path);
    final current = stateOf(path);
    if (!current.isUnlocked(level)) return false;

    final passed = passes(correct: correct, total: total);
    final earned = starsFor(correct: correct, total: total);
    final nextStars = Map<int, int>.from(current.stars);
    if (earned > (nextStars[level] ?? 0)) {
      nextStars[level] = earned;
    }

    var nextCleared = current.cleared;
    var nextOpen = current.openThrough;
    var newlyUnlocked = false;

    if (passed) {
      if (level > nextCleared) nextCleared = level;
      final candidateOpen = math.min(maxLevel, level + 1);
      if (candidateOpen > nextOpen) {
        nextOpen = candidateOpen;
        newlyUnlocked = true;
      }
    }

    final updated = current.copyWith(
      cleared: nextCleared,
      openThrough: nextOpen,
      stars: nextStars,
      clearLastStep: passed,
    );
    _setState(path, updated);
    lastPlayedPath = path;
    await _persistPath(path, updated);
    await _persistToday(path, nextOpen);
    await _appendGuardianLog(
      path: path,
      level: level,
      correct: correct,
      total: total,
    );
    return newlyUnlocked;
  }

  Future<void> recordBossPlayed({
    required AnnexPathKind path,
    required int bossIndex,
  }) async {
    final current = stateOf(path);
    final nextBoss = Map<int, bool>.from(current.boss)..[bossIndex] = true;
    final updated = current.copyWith(boss: nextBoss);
    _setState(path, updated);
    await _persistPath(path, updated);
  }

  void _setState(AnnexPathKind path, AnnexPathState state) {
    if (path == AnnexPathKind.hangul) {
      hangul = state;
    } else {
      number = state;
    }
  }

  Future<void> _persistPath(AnnexPathKind path, AnnexPathState state) async {
    final key = path == AnnexPathKind.hangul ? hangulKey : numberKey;
    await _prefs.setString(key, jsonEncode(state.toJson()));
  }

  Future<void> _persistToday(AnnexPathKind path, int level) async {
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await _prefs.setString(
      todayKey,
      jsonEncode({
        'date': date,
        'path': path.name,
        'level': level,
      }),
    );
  }

  Future<void> _appendGuardianLog({
    required AnnexPathKind path,
    required int level,
    required int correct,
    required int total,
  }) async {
    try {
      final raw = _prefs.getString(toddlerLogKey);
      final list = raw != null && raw.isNotEmpty
          ? (jsonDecode(raw) as List).cast<Map<String, dynamic>>().toList()
          : <Map<String, dynamic>>[];
      list.add({
        'at': DateTime.now().toIso8601String(),
        'item': '${path.name}-lv$level',
        'category': path == AnnexPathKind.hangul ? '한글 길' : '숫자 길',
        'correct': correct,
        'total': total,
      });
      final trimmed = list.length > 200 ? list.sublist(list.length - 200) : list;
      await _prefs.setString(toddlerLogKey, jsonEncode(trimmed));
    } catch (_) {}
  }
}
