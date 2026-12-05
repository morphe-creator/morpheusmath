/// 중등 사회 진도 저장.
///
/// 모든 키는 `mid_social_v1:` 접두로 시작한다. 기존 진도 키
/// (초등 사회 `elem_social_v1:`, `elem_course_v1:`, 과학 `elem_sci…`, 수학·국어 키, 공용 템플릿 `study_ui_v1:`)와 섞이지 않는다.
///
/// - `mid_social_v1:<단원 id>:concept` → bool(개념 5단계 끝까지 봄)
/// - `mid_social_v1:<단원 id>:set<n>` → int(연습 세트 n 최고 정답 수, 0~8)
/// - `mid_social_v1:<단원 id>:act` → int(단원 끝 인터랙션 최고 별, 1~3)
/// - `mid_social_v1:<단원 id>:bonus` → int(보너스 인터랙션 최고 별, 1~3)
/// - `mid_social_v1:<단원 id>:math<n>` → bool(옛 키: 수학 흐름 n번째 노드. v2 부터는 읽기만 — 1회 이전의 출처)
/// - `mid_social_v1:<단원 id>:node:<노드 id>` → bool(v2: 수학 흐름 노드를 고유 id 로 저장, `MidSocMathNode.id`)
/// - `mid_social_v1:midsoc_progress_v2` → bool(옛 번호 키 → 노드 id 이전을 마쳤는지. 한 번만 돈다)
///
/// 이전(midsoc_progress_v2): 옛 번호 n 은 `kMidSocLegacyNodeIds[단원][n]` 로 새 id 에 옮긴다. 옛 키는 지우지 않는다.
///
/// 수학 흐름 단원(예: 중사2-02)은 노드를 모두 마치면 `:concept` 도 true 가 된다(진도 6칸 그대로).
/// 예전 「개념 5단계」로 이미 `:concept` 를 받은 학생은 그대로 둔다(되돌리지 않음).
library;

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_legacy_nodes.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class MidSocialKeys {
  static const prefix = 'mid_social_v1';

  static String concept(String unitId) => '$prefix:$unitId:concept';
  static String set(String unitId, int n) => '$prefix:$unitId:set$n';
  static String act(String unitId) => '$prefix:$unitId:act';
  static String bonus(String unitId) => '$prefix:$unitId:bonus';
  static String math(String unitId, int n) => '$prefix:$unitId:math$n';
  static String node(String unitId, String nodeId) => '$prefix:$unitId:node:$nodeId';
  static const progressV2 = '$prefix:midsoc_progress_v2';

  static bool owns(String key) => key.startsWith('$prefix:');
}

/// 단원 하나의 진도.
@immutable
class MidSocialUnitProgress {
  const MidSocialUnitProgress({
    this.conceptDone = false,
    this.setBest = const [0, 0, 0, 0],
    this.actStars = 0,
    this.bonusStars = 0,
  });

  final bool conceptDone;
  final List<int> setBest;
  final int actStars;

  /// 보너스 인터랙션 별(필수 진도 6칸에는 넣지 않는다).
  final int bonusStars;

  int get setsCleared => setBest.where((b) => b >= 6).length;

  /// 개념 1 + 세트 4 + 인터랙션 1 = 6칸 중 끝낸 칸.
  int get doneSteps => (conceptDone ? 1 : 0) + setsCleared + (actStars > 0 ? 1 : 0);
  static const totalSteps = 6;
}

class MidSocialProgressStore extends ChangeNotifier {
  MidSocialProgressStore({SharedPreferences? prefs}) : _prefs = prefs;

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

  Future<MidSocialUnitProgress> load(MidSocialUnit unit) async {
    final p = await _p();
    if (p == null) return const MidSocialUnitProgress();
    return MidSocialUnitProgress(
      conceptDone: p.getBool(MidSocialKeys.concept(unit.id)) ?? false,
      setBest: [for (var n = 1; n <= 4; n++) p.getInt(MidSocialKeys.set(unit.id, n)) ?? 0],
      actStars: p.getInt(MidSocialKeys.act(unit.id)) ?? 0,
      bonusStars: p.getInt(MidSocialKeys.bonus(unit.id)) ?? 0,
    );
  }

  /// 옛 번호 키(`:math<n>`)를 노드 id 키로 한 번 옮긴다(midsoc_progress_v2). 이미 했으면 아무것도 안 한다.
  /// 옛 순서표 [kMidSocLegacyNodeIds] 에 없는 번호는 버리지 않고 그대로 둔다(옛 키는 지우지 않음).
  static Future<int> migrateV2(SharedPreferences p) async {
    if (p.getBool(MidSocialKeys.progressV2) ?? false) return 0;
    var moved = 0;
    for (final e in kMidSocLegacyNodeIds.entries) {
      for (var n = 0; n < e.value.length; n++) {
        if (p.getBool(MidSocialKeys.math(e.key, n)) ?? false) {
          await p.setBool(MidSocialKeys.node(e.key, e.value[n]), true);
          moved++;
        }
      }
    }
    await p.setBool(MidSocialKeys.progressV2, true);
    return moved;
  }

  Future<SharedPreferences?> _pm() async {
    final p = await _p();
    if (p != null) await migrateV2(p);
    return p;
  }

  /// 노드 id 마다 끝냄 여부.
  Future<Map<String, bool>> loadNodes(MidSocialUnit unit, Iterable<String> ids) async {
    final p = await _pm();
    return {for (final id in ids) id: p?.getBool(MidSocialKeys.node(unit.id, id)) ?? false};
  }

  /// 노드 [id]를 끝냄으로 저장한다. [required] 를 모두 끝내면 개념 칸(`:concept`)도 끝냄으로 바꾼다.
  Future<void> markNode(MidSocialUnit unit, String id, Iterable<String> required) async {
    final p = await _pm();
    if (p == null) return;
    await p.setBool(MidSocialKeys.node(unit.id, id), true);
    if (required.every((r) => p.getBool(MidSocialKeys.node(unit.id, r)) ?? false)) {
      await p.setBool(MidSocialKeys.concept(unit.id), true);
    }
    notifyListeners();
  }

  Future<void> markConcept(MidSocialUnit unit) async {
    final p = await _p();
    await p?.setBool(MidSocialKeys.concept(unit.id), true);
    notifyListeners();
  }

  /// 더 좋은 점수일 때만 바꾼다.
  Future<void> saveSet(MidSocialUnit unit, int n, int correct) async {
    final p = await _p();
    if (p == null) return;
    final key = MidSocialKeys.set(unit.id, n);
    if (correct > (p.getInt(key) ?? 0)) await p.setInt(key, correct);
    notifyListeners();
  }

  Future<void> saveAct(MidSocialUnit unit, int stars) async {
    final p = await _p();
    if (p == null) return;
    final key = MidSocialKeys.act(unit.id);
    if (stars > (p.getInt(key) ?? 0)) await p.setInt(key, stars);
    notifyListeners();
  }

  Future<void> saveBonus(MidSocialUnit unit, int stars) async {
    final p = await _p();
    if (p == null) return;
    final key = MidSocialKeys.bonus(unit.id);
    if (stars > (p.getInt(key) ?? 0)) await p.setInt(key, stars);
    notifyListeners();
  }
}
