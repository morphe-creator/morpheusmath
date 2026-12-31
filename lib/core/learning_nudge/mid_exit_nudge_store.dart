/// 학습 중도 이탈 뒤 「아랫단원 추천」 팝업의 간헐 표시 규칙.
///
/// - 완료하지 않고 나간 학습 가운데 [minStay] 이상 머문 경우만 「중도 이탈」로 센다
///   (1~2초 만에 잘못 들어갔다 나온 경우는 세지 않는다).
/// - 중도 이탈이 [exitsPerShow]회 쌓일 때마다 한 번 띄울 후보가 된다.
/// - 한 번 띄운 뒤 [cooldown] 동안은 다시 띄우지 않는다.
/// - 하루(기기 날짜 기준)에 최대 [maxPerDay]번만 띄운다.
/// - 「오늘은 안 보기」를 고르면 그날은 다시 띄우지 않는다.
/// 띄우지 못한 이탈 횟수는 남겨 두었다가 조건이 풀린 다음 이탈 때 띄운다.
library;

import 'package:shared_preferences/shared_preferences.dart';

class MidExitNudgePolicy {
  const MidExitNudgePolicy({
    this.minStay = const Duration(seconds: 8),
    this.exitsPerShow = 2,
    this.cooldown = const Duration(minutes: 20),
    this.maxPerDay = 1,
  });

  final Duration minStay;
  final int exitsPerShow;
  final Duration cooldown;
  final int maxPerDay;
}

class MidExitNudgeStore {
  MidExitNudgeStore(
    this._prefs, {
    this.policy = const MidExitNudgePolicy(),
    DateTime Function()? now,
    this.prefix = 'mid_exit_nudge_v1:',
  }) : _now = now ?? DateTime.now;

  final SharedPreferences _prefs;
  final MidExitNudgePolicy policy;
  final DateTime Function() _now;
  final String prefix;

  static Future<MidExitNudgeStore> open({
    MidExitNudgePolicy policy = const MidExitNudgePolicy(),
    DateTime Function()? now,
  }) async =>
      MidExitNudgeStore(await SharedPreferences.getInstance(), policy: policy, now: now);

  String _k(String name) => '$prefix$name';

  static String dayKey(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  int get pendingExits => _prefs.getInt(_k('pending')) ?? 0;

  int shownToday() {
    final today = dayKey(_now());
    if (_prefs.getString(_k('shown_day')) != today) return 0;
    return _prefs.getInt(_k('shown_count')) ?? 0;
  }

  bool get mutedToday => _prefs.getString(_k('muted_day')) == dayKey(_now());

  DateTime? get lastShownAt {
    final ms = _prefs.getInt(_k('last_shown_ms'));
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// 학습 화면을 떠났을 때 부른다. 팝업을 띄워야 하면 true.
  /// 완료했거나 너무 짧게 머문 경우는 세지 않고 false.
  Future<bool> registerExit({required bool completed, required Duration stayed}) async {
    if (completed || stayed < policy.minStay) return false;
    final pending = pendingExits + 1;
    await _prefs.setInt(_k('pending'), pending);
    if (pending < policy.exitsPerShow) return false;
    final now = _now();
    if (mutedToday) return false;
    if (shownToday() >= policy.maxPerDay) return false;
    final last = lastShownAt;
    if (last != null && now.difference(last) < policy.cooldown && !now.isBefore(last)) return false;
    return true;
  }

  /// 팝업을 실제로 띄웠을 때 부른다.
  Future<void> markShown() async {
    final now = _now();
    final today = dayKey(now);
    final count = shownToday() + 1;
    await _prefs.setInt(_k('pending'), 0);
    await _prefs.setString(_k('shown_day'), today);
    await _prefs.setInt(_k('shown_count'), count);
    await _prefs.setInt(_k('last_shown_ms'), now.millisecondsSinceEpoch);
  }

  /// 「오늘은 안 보기」.
  Future<void> muteToday() async {
    await _prefs.setString(_k('muted_day'), dayKey(_now()));
    await _prefs.setInt(_k('pending'), 0);
  }
}
