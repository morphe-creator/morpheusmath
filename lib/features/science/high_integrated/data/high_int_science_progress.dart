/// 고등 통합과학 진도 저장.
///
/// 모든 키는 단원 id(`high_is_c1_u01` … `high_is_c2_u05`)로 시작한다.
/// 기존 `과학학습소`(힘·역학, `science_best_scores` 등)·초등 과학·중등 과학(`mid_sci_*`)·공용 템플릿(`study_ui_v1:`) 키와 섞이지 않는다.
///
/// - `<단원 id>:concept` → bool(대화형 개념 끝까지 봄)
/// - `<단원 id>:set1` · `:set2` → int(연습 세트 최고 정답 수, 0~6)
/// - `<단원 id>:game` → int(단원 중간 인터랙션 최고 별, 1~3)
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class HighIntSciKeys {
  static final RegExp pattern = RegExp(r'^high_is_c[12]_u\d{2}:(concept|set[12]|game)$');

  static String concept(String unitId) => '$unitId:concept';
  static String set(String unitId, int n) => '$unitId:set$n';
  static String game(String unitId) => '$unitId:game';

  static bool owns(String key) => pattern.hasMatch(key);
}

/// 세트 통과 기준(6문항 중).
const int kHighIntSciSetPass = 4;

@immutable
class HighIntSciUnitProgress {
  const HighIntSciUnitProgress({this.conceptDone = false, this.setBest = const [0, 0], this.gameStars = 0});

  final bool conceptDone;
  final List<int> setBest;
  final int gameStars;

  bool setCleared(int i) => setBest[i] >= kHighIntSciSetPass;

  /// 개념 → 연습 1 → 인터랙션 → 연습 2 = 4칸 중 끝낸 칸.
  int get doneSteps => (conceptDone ? 1 : 0) + (setCleared(0) ? 1 : 0) + (gameStars > 0 ? 1 : 0) + (setCleared(1) ? 1 : 0);
  static const totalSteps = 4;

  bool get complete => doneSteps == totalSteps;
}

class HighIntSciProgressStore extends ChangeNotifier {
  HighIntSciProgressStore({SharedPreferences? prefs}) : _prefs = prefs;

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

  Future<HighIntSciUnitProgress> load(HighIntSciUnit unit) async {
    final p = await _p();
    if (p == null) return const HighIntSciUnitProgress();
    return HighIntSciUnitProgress(
      conceptDone: p.getBool(HighIntSciKeys.concept(unit.id)) ?? false,
      setBest: [for (var n = 1; n <= 2; n++) p.getInt(HighIntSciKeys.set(unit.id, n)) ?? 0],
      gameStars: p.getInt(HighIntSciKeys.game(unit.id)) ?? 0,
    );
  }

  Future<void> markConcept(HighIntSciUnit unit) async {
    final p = await _p();
    await p?.setBool(HighIntSciKeys.concept(unit.id), true);
    notifyListeners();
  }

  /// 더 좋은 점수일 때만 바꾼다. [n]은 1 또는 2.
  Future<void> saveSet(HighIntSciUnit unit, int n, int correct) async {
    final p = await _p();
    if (p == null) return;
    final key = HighIntSciKeys.set(unit.id, n);
    if (correct > (p.getInt(key) ?? 0)) await p.setInt(key, correct);
    notifyListeners();
  }

  Future<void> saveGame(HighIntSciUnit unit, int stars) async {
    final p = await _p();
    if (p == null) return;
    final key = HighIntSciKeys.game(unit.id);
    if (stars > (p.getInt(key) ?? 0)) await p.setInt(key, stars);
    notifyListeners();
  }
}

final highIntSciProgressProvider = Provider<HighIntSciProgressStore>((ref) => HighIntSciProgressStore());
