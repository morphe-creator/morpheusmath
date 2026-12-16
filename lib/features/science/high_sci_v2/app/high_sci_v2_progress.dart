/// 고등 선택과학 v2 진도 저장.
///
/// 키: `high_sci_v2:<배지>:done` → int(단원 지도에서 마친 노드 수).
/// 기존 과학학습소(P-EY-*) · 통합과학 · 중등 과학 v2 · 고등 사회 v2 키와 겹치지 않는다.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../template/spec.dart';
import 'high_sci_v2_subjects.dart';

abstract final class HighSciV2Keys {
  static final RegExp pattern = RegExp(r'^high_sci_v2:[^:]+:done$');

  static String done(UnitSpec u) => '${highSciV2UnitId(u)}:done';

  static bool owns(String key) => pattern.hasMatch(key);
}

/// 단원 지도 노드 종류
enum HighSciV2NodeKind { concept, step, lab, mock, deep }

/// 단원 지도 노드 하나 (종류 + Step 위치)
typedef HighSciV2Node = ({HighSciV2NodeKind kind, int step});

/// 단원 지도 노드 순서: 개념 → Step 1 → [실험실] → Step 2… → [실전] → 심화 (UnitTreeMapScreen과 같은 순서)
List<HighSciV2Node> highSciV2Nodes(UnitSpec u) => [
      (kind: HighSciV2NodeKind.concept, step: -1),
      for (var i = 0; i < u.steps.length; i++) ...[
        (kind: HighSciV2NodeKind.step, step: i),
        if (u.lab != null && i == 0) (kind: HighSciV2NodeKind.lab, step: -1),
      ],
      if (u.mock.isNotEmpty) (kind: HighSciV2NodeKind.mock, step: -1),
      (kind: HighSciV2NodeKind.deep, step: -1),
    ];

int highSciV2NodeCount(UnitSpec u) => u.steps.length + 2 + (u.mock.isNotEmpty ? 1 : 0) + (u.lab != null ? 1 : 0);

class HighSciV2ProgressStore extends ChangeNotifier {
  HighSciV2ProgressStore({SharedPreferences? prefs}) : _prefs = prefs;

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

  Future<int> load(UnitSpec u) async {
    final p = await _p();
    final v = p?.getInt(HighSciV2Keys.done(u)) ?? 0;
    return v.clamp(0, highSciV2NodeCount(u));
  }

  /// 배지 → 마친 노드 수
  Future<Map<String, int>> loadAll(Iterable<UnitSpec> units) async => {
        for (final u in units) u.badge: await load(u),
      };

  /// 늘어날 때만 저장한다.
  Future<void> save(UnitSpec u, int done) async {
    final p = await _p();
    if (p == null) return;
    final key = HighSciV2Keys.done(u);
    final v = done.clamp(0, highSciV2NodeCount(u));
    if (v > (p.getInt(key) ?? 0)) await p.setInt(key, v);
    notifyListeners();
  }
}

final highSciV2ProgressProvider = Provider<HighSciV2ProgressStore>((ref) => HighSciV2ProgressStore());
