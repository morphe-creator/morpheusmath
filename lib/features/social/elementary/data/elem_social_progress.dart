/// 초등 사회 진도 저장.
///
/// 모든 키는 `elem_social_v1:` 접두로 시작한다. 기존 진도 키
/// (`elem_course_v1:`, 과학 `elem_sci…`, 수학·국어 키, 공용 템플릿 `study_ui_v1:`)와 섞이지 않는다.
///
/// - `elem_social_v1:<단원 id>:concept` → bool(개념 5단계 끝까지 봄)
/// - `elem_social_v1:<단원 id>:set<n>` → int(연습 세트 n 최고 정답 수, 0~8)
/// - `elem_social_v1:<단원 id>:act` → int(단원 끝 인터랙션 최고 별, 1~3)
library;

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class ElemSocialKeys {
  static const prefix = 'elem_social_v1';

  static String concept(String unitId) => '$prefix:$unitId:concept';
  static String set(String unitId, int n) => '$prefix:$unitId:set$n';
  static String act(String unitId) => '$prefix:$unitId:act';

  static bool owns(String key) => key.startsWith('$prefix:');
}

/// 단원 하나의 진도.
@immutable
class ElemSocialUnitProgress {
  const ElemSocialUnitProgress({this.conceptDone = false, this.setBest = const [0, 0, 0, 0], this.actStars = 0});

  final bool conceptDone;
  final List<int> setBest;
  final int actStars;

  int get setsCleared => setBest.where((b) => b >= 6).length;

  /// 개념 1 + 세트 4 + 인터랙션 1 = 6칸 중 끝낸 칸.
  int get doneSteps => (conceptDone ? 1 : 0) + setsCleared + (actStars > 0 ? 1 : 0);
  static const totalSteps = 6;
}

class ElemSocialProgressStore extends ChangeNotifier {
  ElemSocialProgressStore({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  Future<SharedPreferences?> _p() async {
    if (_prefs != null) return _prefs;
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
    return _prefs;
  }

  Future<ElemSocialUnitProgress> load(ElemSocialUnit unit) async {
    final p = await _p();
    if (p == null) return const ElemSocialUnitProgress();
    return ElemSocialUnitProgress(
      conceptDone: p.getBool(ElemSocialKeys.concept(unit.id)) ?? false,
      setBest: [for (var n = 1; n <= 4; n++) p.getInt(ElemSocialKeys.set(unit.id, n)) ?? 0],
      actStars: p.getInt(ElemSocialKeys.act(unit.id)) ?? 0,
    );
  }

  Future<void> markConcept(ElemSocialUnit unit) async {
    final p = await _p();
    await p?.setBool(ElemSocialKeys.concept(unit.id), true);
    notifyListeners();
  }

  /// 더 좋은 점수일 때만 바꾼다.
  Future<void> saveSet(ElemSocialUnit unit, int n, int correct) async {
    final p = await _p();
    if (p == null) return;
    final key = ElemSocialKeys.set(unit.id, n);
    if (correct > (p.getInt(key) ?? 0)) await p.setInt(key, correct);
    notifyListeners();
  }

  Future<void> saveAct(ElemSocialUnit unit, int stars) async {
    final p = await _p();
    if (p == null) return;
    final key = ElemSocialKeys.act(unit.id);
    if (stars > (p.getInt(key) ?? 0)) await p.setInt(key, stars);
    notifyListeners();
  }
}
