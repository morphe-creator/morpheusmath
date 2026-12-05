/// 중등 과학(새 23단원) 진도 저장.
///
/// 키: `mid_sci_v2_u01:done` → int(단원 지도에서 마친 노드 수).
/// 수학 흐름으로 칸이 늘기 전(개념+대화+Step+심화 = steps.length+3)에 완주한 값은 새 칸 수 완주로 옮긴다.
/// 기존 중등 과학(`mid_sci_g1_u01:…`) · 과학학습소 · 공용 템플릿 키와 겹치지 않는다.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../quiz_bank.dart';
import '../template/flow.dart';
import '../template/spec.dart';
import '../units/catalog.dart';

abstract final class MidSciV2Keys {
  static final RegExp pattern = RegExp(r'^mid_sci_v2_u\d{2}:done$');

  static String done(String unitId) => '$unitId:done';

  static bool owns(String key) => pattern.hasMatch(key);
}

class MidSciV2ProgressStore extends ChangeNotifier {
  MidSciV2ProgressStore({SharedPreferences? prefs}) : _prefs = prefs;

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

  static int nodeCountOf(int index) => UnitFlowScreen.nodeCount(allUnits[index]);

  /// 수학 흐름 이전의 칸 수(개념학습 + 개념대화 + Step + 인터랙션·심화).
  static int classicNodeCount(UnitSpec u) => u.steps.length + 3;

  /// 예전 칸을 모두 마쳤으면 새 칸 수도 완주로 본다(보상은 [MidSciV2RewardHook]이 다시 주지 않음).
  static int migrateDone(UnitSpec u, int stored) {
    final n = UnitFlowScreen.nodeCount(u);
    final classic = classicNodeCount(u);
    if (stored == classic && classic < n) return n;
    return stored.clamp(0, n);
  }

  /// 단원 [index](0 ~ 22)의 마친 노드 수.
  Future<int> load(int index) async {
    final p = await _p();
    final key = MidSciV2Keys.done(sciUnitId(index));
    final raw = p?.getInt(key) ?? 0;
    final v = migrateDone(allUnits[index], raw);
    if (p != null && v != raw) await p.setInt(key, v);
    return v;
  }

  Future<Map<int, int>> loadAll() async => {
        for (var i = 0; i < allUnits.length; i++) i: await load(i),
      };

  /// 늘어날 때만 저장한다.
  Future<void> save(int index, int done) async {
    final p = await _p();
    if (p == null) return;
    final key = MidSciV2Keys.done(sciUnitId(index));
    final v = done.clamp(0, nodeCountOf(index));
    if (v > (p.getInt(key) ?? 0)) await p.setInt(key, v);
    notifyListeners();
  }
}

final midSciV2ProgressProvider = Provider<MidSciV2ProgressStore>((ref) => MidSciV2ProgressStore());
