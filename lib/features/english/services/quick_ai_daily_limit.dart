import 'package:shared_preferences/shared_preferences.dart';

/// 빠른 분석소(영어 · 비문학 공용) 하루 실패 횟수 제한.
///
/// 실패한 실행은 별을 돌려주지만 서버 AI 비용은 들기 때문에, 한국 시간(KST) 하루에
/// [maxFailuresPerDay]번 실패하면 그날은 더 못 쓴다. 자정(KST)에 0으로 돌아온다.
///
/// 저장: 서버에 따로 있는 하루 횟수 저장소는 없어서, 광고 보상 횟수(`ad_reward_date` /
/// `ad_reward_count`)처럼 기기의 [SharedPreferences]에 「날짜 + 횟수」를 둔다.
/// 로그인한 계정([uid])마다 키를 따로 쓴다.
class QuickAiDailyLimit {
  QuickAiDailyLimit(this._prefs, {this.uid, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const maxFailuresPerDay = 7;
  static const blockedMessage = '오늘은 사용이 제한돼요. 죄송합니다!';

  final SharedPreferences _prefs;
  final String? uid;
  final DateTime Function() _clock;

  /// 한국 시간 날짜 키 `yyyy-MM-dd`.
  static String kstDayKey(DateTime now) {
    final k = now.toUtc().add(const Duration(hours: 9));
    String p(int n) => n.toString().padLeft(2, '0');
    return '${k.year}-${p(k.month)}-${p(k.day)}';
  }

  String get _suffix => (uid == null || uid!.isEmpty) ? 'local' : uid!;
  String get _dateKey => 'quick_ai_fail_date_$_suffix';
  String get _countKey => 'quick_ai_fail_count_$_suffix';

  int failuresToday() {
    if (_prefs.getString(_dateKey) != kstDayKey(_clock())) return 0;
    return _prefs.getInt(_countKey) ?? 0;
  }

  bool get isBlocked => failuresToday() >= maxFailuresPerDay;

  /// 실패 한 번을 센다. 돌려주는 값은 오늘 실패 횟수.
  Future<int> recordFailure() async {
    final today = kstDayKey(_clock());
    final next = (_prefs.getString(_dateKey) == today ? (_prefs.getInt(_countKey) ?? 0) : 0) + 1;
    await _prefs.setString(_dateKey, today);
    await _prefs.setInt(_countKey, next);
    return next;
  }
}
