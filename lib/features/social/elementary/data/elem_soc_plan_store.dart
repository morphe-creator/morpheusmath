/// 「우리 고장 배치하기」 최고 등급 저장.
///
/// 키: `elem_social_v1:<단원 id>:plan` → 'S' | 'A' | 'B' | 'C' (더 좋은 등급일 때만 바꾼다).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

String elemSocPlanKey(String unitId) => '${ElemSocialKeys.prefix}:$unitId:plan';

/// 등급 순위(클수록 좋음). 모르는 값은 0.
int elemSocPlanRank(String? letter) => switch (letter) { 'S' => 4, 'A' => 3, 'B' => 2, 'C' => 1, _ => 0 };

class ElemSocPlanStore {
  ElemSocPlanStore({SharedPreferences? prefs}) : _prefs = prefs;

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

  Future<String?> best(String unitId) async => (await _p())?.getString(elemSocPlanKey(unitId));

  /// 더 좋은 등급이면 저장하고 true.
  Future<bool> save(String unitId, String letter) async {
    final p = await _p();
    if (p == null) return false;
    final key = elemSocPlanKey(unitId);
    if (elemSocPlanRank(letter) <= elemSocPlanRank(p.getString(key))) return false;
    await p.setString(key, letter);
    return true;
  }
}

final elemSocPlanStoreProvider = Provider<ElemSocPlanStore>((ref) => ElemSocPlanStore());
