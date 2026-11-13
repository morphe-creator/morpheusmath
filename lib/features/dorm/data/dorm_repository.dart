import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kDormRoommateEunseol = 'eunseol';
const kDormRoommateHeukseol = 'heukseol';

const kDormOwnerNameMaxLen = 12;
const kDormDiaryPinMin = 4;
const kDormDiaryPinMax = 12;
const kDormSelfScoreMax = 10;
const _plannerRollMaxGap = 14;
const kDormWeekdaysKo = ['월', '화', '수', '목', '금', '토', '일'];

DateTime dormDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String dormDayKey(DateTime day) {
  final d = dormDateOnly(day);
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final dd = d.day.toString().padLeft(2, '0');
  return '$y-$m-$dd';
}

DateTime? parseDormDayKey(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final p = raw.split('-');
  if (p.length != 3) return null;
  final y = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  final d = int.tryParse(p[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

String formatDormDateKo(DateTime d) {
  final wd = kDormWeekdaysKo[d.weekday - 1];
  return '${d.year}. ${d.month}. ${d.day}. $wd요일';
}

String dormTitleFor(String name) => '${name.trim()}의 기숙사';

class DormOutfitDef {
  const DormOutfitDef({
    required this.id,
    required this.labelKo,
    required this.requiredLevel,
  });

  final String id;
  final String labelKo;
  final int requiredLevel;
}

/// Outfit stubs. Art may still use default SD until dedicated sprites exist.
const kDormOutfits = <DormOutfitDef>[
  DormOutfitDef(id: 'default', labelKo: '교복', requiredLevel: 1),
  DormOutfitDef(id: 'casual', labelKo: '사복', requiredLevel: 2),
  DormOutfitDef(id: 'night', labelKo: '잠옷', requiredLevel: 3),
];

/// Next-level study-point cost. Level is computed: 1 + (points ~/ 200), cap 3.
const kDormPointsPerLevel = 200;
const kDormLevelCap = 3;

final dormRepositoryProvider = Provider<DormRepository>((ref) {
  return DormRepository(
    ref.watch(sharedPreferencesProvider),
    ref.watch(gamificationRepositoryProvider),
  );
});

class DormDiaryEntry {
  const DormDiaryEntry({required this.day, required this.body});

  final DateTime day;
  final String body;
}

class DormPlannerItem {
  const DormPlannerItem({required this.text, this.done = false});

  final String text;
  final bool done;

  DormPlannerItem copyWith({String? text, bool? done}) {
    return DormPlannerItem(
      text: text ?? this.text,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {'text': text, 'done': done};

  factory DormPlannerItem.fromJson(Map<String, dynamic> json) {
    return DormPlannerItem(
      text: json['text'] as String? ?? '',
      done: json['done'] as bool? ?? false,
    );
  }
}

class DormPlannerDay {
  const DormPlannerDay({
    required this.day,
    this.todayItems = const [],
    this.tomorrowItems = const [],
    this.studiedToday = false,
    this.stuckLeft = false,
    this.tomorrowFirstSet = false,
    this.stuckMemo = '',
    this.selfScore,
    this.rolledIn = false,
  });

  final DateTime day;
  final List<DormPlannerItem> todayItems;
  final List<DormPlannerItem> tomorrowItems;
  final bool studiedToday;
  final bool stuckLeft;
  final bool tomorrowFirstSet;
  final String stuckMemo;

  /// 0~[kDormSelfScoreMax]. null이면 그날 스스로 평가를 아직 안 함.
  final int? selfScore;

  /// 전날 미완료·내일 할 일을 이 날짜로 한 번 넘겼으면 true.
  final bool rolledIn;

  bool get evaluated => selfScore != null;

  DormPlannerDay copyWith({
    DateTime? day,
    List<DormPlannerItem>? todayItems,
    List<DormPlannerItem>? tomorrowItems,
    bool? studiedToday,
    bool? stuckLeft,
    bool? tomorrowFirstSet,
    String? stuckMemo,
    int? selfScore,
    bool clearScore = false,
    bool? rolledIn,
  }) {
    return DormPlannerDay(
      day: day ?? this.day,
      todayItems: todayItems ?? this.todayItems,
      tomorrowItems: tomorrowItems ?? this.tomorrowItems,
      studiedToday: studiedToday ?? this.studiedToday,
      stuckLeft: stuckLeft ?? this.stuckLeft,
      tomorrowFirstSet: tomorrowFirstSet ?? this.tomorrowFirstSet,
      stuckMemo: stuckMemo ?? this.stuckMemo,
      selfScore: clearScore ? null : (selfScore ?? this.selfScore),
      rolledIn: rolledIn ?? this.rolledIn,
    );
  }

  Map<String, dynamic> toJson() => {
        'today': [for (final i in todayItems) i.toJson()],
        'tomorrow': [for (final i in tomorrowItems) i.toJson()],
        'studiedToday': studiedToday,
        'stuckLeft': stuckLeft,
        'tomorrowFirstSet': tomorrowFirstSet,
        'stuckMemo': stuckMemo,
        'selfScore': selfScore,
        'rolledIn': rolledIn,
      };

  factory DormPlannerDay.fromJson(DateTime day, Map<String, dynamic> json) {
    return DormPlannerDay(
      day: dormDateOnly(day),
      todayItems: _itemsFrom(json['today']),
      tomorrowItems: _itemsFrom(json['tomorrow']),
      studiedToday: json['studiedToday'] as bool? ?? false,
      stuckLeft: json['stuckLeft'] as bool? ?? false,
      tomorrowFirstSet: json['tomorrowFirstSet'] as bool? ?? false,
      stuckMemo: json['stuckMemo'] as String? ?? '',
      selfScore: (json['selfScore'] as num?)?.toInt(),
      // 예전 저장분은 이미 그날 기록이므로 다시 넘기지 않음.
      rolledIn: json['rolledIn'] as bool? ?? true,
    );
  }

  static List<DormPlannerItem> _itemsFrom(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map)
          DormPlannerItem.fromJson(Map<String, dynamic>.from(e)),
    ];
  }
}

class DormRepository {
  DormRepository(this._prefs, this._gamification);

  final SharedPreferences _prefs;
  final GamificationRepository _gamification;

  /// Existing XP used as 학습 포인트.
  int get studyPoints => _gamification.totalXP;

  /// Auto-grows from study points. Stored [StorageKeys.dormLevel] is unused
  /// bonus for later; display prefers the computed value.
  int get dormLevel {
    final computed = 1 + (studyPoints ~/ kDormPointsPerLevel);
    return computed.clamp(1, kDormLevelCap);
  }

  /// Points needed to reach the next computed level. 0 if already at cap.
  int get upgradeCostNext {
    if (dormLevel >= kDormLevelCap) return 0;
    final nextThreshold = dormLevel * kDormPointsPerLevel;
    return nextThreshold - studyPoints;
  }

  double get levelProgress {
    if (dormLevel >= kDormLevelCap) return 1;
    return (studyPoints % kDormPointsPerLevel) / kDormPointsPerLevel;
  }

  String? get roommate {
    final raw = _prefs.getString(StorageKeys.dormRoommate);
    if (raw == kDormRoommateEunseol || raw == kDormRoommateHeukseol) {
      return raw;
    }
    return null;
  }

  bool get hasRoommate => roommate != null;

  Future<void> setRoommate(String id) async {
    if (id != kDormRoommateEunseol && id != kDormRoommateHeukseol) return;
    await _prefs.setString(StorageKeys.dormRoommate, id);
  }

  String outfitOf(String roommateId) {
    final key = roommateId == kDormRoommateHeukseol
        ? StorageKeys.dormOutfitHeukseol
        : StorageKeys.dormOutfitEunseol;
    return _prefs.getString(key) ?? 'default';
  }

  Future<void> setOutfit(String roommateId, String outfitId) async {
    final key = roommateId == kDormRoommateHeukseol
        ? StorageKeys.dormOutfitHeukseol
        : StorageKeys.dormOutfitEunseol;
    await _prefs.setString(key, outfitId);
  }

  bool outfitUnlocked(String outfitId) {
    for (final o in kDormOutfits) {
      if (o.id == outfitId) return dormLevel >= o.requiredLevel;
    }
    return false;
  }

  String? get ownerName {
    final raw = _prefs.getString(StorageKeys.dormOwnerName)?.trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  bool get hasOwnerName => ownerName != null;

  String get ownerDormTitle {
    final name = ownerName;
    if (name == null) return '기숙사';
    return dormTitleFor(name);
  }

  Future<bool> setOwnerName(String raw) async {
    final name = raw.trim();
    if (name.isEmpty || name.length > kDormOwnerNameMaxLen) return false;
    await _prefs.setString(StorageKeys.dormOwnerName, name);
    return true;
  }

  DormDiaryEntry? diaryOn(DateTime day) {
    final body = _loadDiaryMap()[dormDayKey(day)];
    if (body == null) return null;
    return DormDiaryEntry(day: dormDateOnly(day), body: body);
  }

  List<DateTime> get diaryDays {
    final days = <DateTime>[];
    for (final key in _loadDiaryMap().keys) {
      final d = parseDormDayKey(key);
      if (d != null) days.add(d);
    }
    days.sort();
    return days;
  }

  Future<void> saveDiary(DateTime day, String body) async {
    final map = _loadDiaryMap();
    final key = dormDayKey(day);
    if (body.trim().isEmpty) {
      map.remove(key);
    } else {
      map[key] = body;
    }
    await _prefs.setString(StorageKeys.dormDiaryJson, jsonEncode(map));
  }

  bool get hasAnyDiaryText {
    for (final body in _loadDiaryMap().values) {
      if (body.trim().isNotEmpty) return true;
    }
    return false;
  }

  bool get hasDiaryPassword {
    final raw = _prefs.getString(StorageKeys.dormDiaryPassword)?.trim();
    return raw != null && raw.isNotEmpty;
  }

  Future<bool> setDiaryPassword(String raw) async {
    final pin = raw.trim();
    if (pin.length < kDormDiaryPinMin || pin.length > kDormDiaryPinMax) {
      return false;
    }
    await _prefs.setString(StorageKeys.dormDiaryPassword, pin);
    return true;
  }

  bool checkDiaryPassword(String raw) {
    final stored = _prefs.getString(StorageKeys.dormDiaryPassword)?.trim();
    if (stored == null || stored.isEmpty) return false;
    return stored == raw.trim();
  }

  /// Loads the planner for [day]. First open of that date pulls in
  /// yesterday's 내일 할 일, plus yesterday's unchecked (or unevaluated) 오늘 할 일.
  DormPlannerDay plannerOn(DateTime day) =>
      _ensureRolled(dormDateOnly(day), 0);

  DormPlannerDay _ensureRolled(DateTime date, int depth) {
    final map = _loadPlannerMap();
    final key = dormDayKey(date);
    final stored = map[key];
    if (stored != null) {
      final existing = DormPlannerDay.fromJson(date, stored);
      if (existing.rolledIn) return existing;
      return _rollAndSave(date, existing, depth);
    }
    return _rollAndSave(date, DormPlannerDay(day: date), depth);
  }

  DormPlannerDay _rollAndSave(DateTime date, DormPlannerDay seed, int depth) {
    if (seed.rolledIn) return seed;
    final yesterday = date.subtract(const Duration(days: 1));
    DormPlannerDay? source;
    if (depth < _plannerRollMaxGap) {
      final yKey = dormDayKey(yesterday);
      final map = _loadPlannerMap();
      if (map.containsKey(yKey) || _hasPlannerOnOrBefore(yesterday)) {
        source = _ensureRolled(yesterday, depth + 1);
      }
    }
    var todayItems = [...seed.todayItems];
    if (source != null) {
      todayItems = _mergeCarried(from: source, into: todayItems);
    }
    final rolled = seed.copyWith(todayItems: todayItems, rolledIn: true);
    final next = _loadPlannerMap();
    next[dormDayKey(date)] = rolled.toJson();
    _prefs.setString(StorageKeys.dormPlannerJson, jsonEncode(next));
    return rolled;
  }

  bool _hasPlannerOnOrBefore(DateTime date) {
    final map = _loadPlannerMap();
    for (var i = 0; i < _plannerRollMaxGap; i++) {
      final d = date.subtract(Duration(days: i));
      if (map.containsKey(dormDayKey(d))) return true;
    }
    return false;
  }

  Future<void> savePlanner(DormPlannerDay day) async {
    final stamped = day.rolledIn ? day : day.copyWith(rolledIn: true);
    final map = _loadPlannerMap();
    map[dormDayKey(stamped.day)] = stamped.toJson();
    await _prefs.setString(StorageKeys.dormPlannerJson, jsonEncode(map));
  }

  List<DateTime> get plannerDays {
    final days = <DateTime>[];
    for (final key in _loadPlannerMap().keys) {
      final d = parseDormDayKey(key);
      if (d != null) days.add(d);
    }
    days.sort();
    return days;
  }

  Map<String, String> _loadDiaryMap() {
    final raw = _prefs.getString(StorageKeys.dormDiaryJson);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return {
      for (final e in decoded.entries) e.key.toString(): e.value.toString(),
    };
  }

  Map<String, Map<String, dynamic>> _loadPlannerMap() {
    final raw = _prefs.getString(StorageKeys.dormPlannerJson);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    final out = <String, Map<String, dynamic>>{};
    for (final e in decoded.entries) {
      final v = e.value;
      if (v is Map) {
        out[e.key.toString()] = Map<String, dynamic>.from(v);
      }
    }
    return out;
  }
}

List<DormPlannerItem> _mergeCarried({
  required DormPlannerDay from,
  required List<DormPlannerItem> into,
}) {
  final seen = <String>{
    for (final i in into)
      if (i.text.trim().isNotEmpty) i.text.trim(),
  };
  final out = [...into];

  void take(DormPlannerItem item) {
    final t = item.text.trim();
    if (t.isEmpty || seen.contains(t)) return;
    seen.add(t);
    out.add(DormPlannerItem(text: t));
  }

  for (final i in from.tomorrowItems) {
    take(i);
  }
  for (final i in from.todayItems) {
    if (i.done) continue;
    take(i);
  }
  return out;
}