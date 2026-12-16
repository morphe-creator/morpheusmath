/// 고등 사회학습소(v2) 진도 저장.
///
/// 키: `high_soc_v2:<배지>:done` → int(단원 지도에서 마친 노드 수).
/// 기존 고등 통합사회 · 중등 사회 · 과학 v2 키와 겹치지 않는다.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';

abstract final class HighSocV2Keys {
  static final RegExp pattern = RegExp(r'^high_soc_v2:[^:]+:done$');

  static String done(UnitSpec u) => '${highSocV2UnitId(u)}:done';

  static bool owns(String key) => pattern.hasMatch(key);
}

/// 단원 지도 노드 수: 개념 → Step 1 · 2 → [게임] → [실전] → 심화 (UnitTreeMapScreen과 같은 순서)
int highSocV2NodeCount(UnitSpec u) => u.steps.length + 2 + (u.mock.isNotEmpty ? 1 : 0) + (u.game != null ? 1 : 0);

class HighSocV2ProgressStore extends ChangeNotifier {
  HighSocV2ProgressStore({SharedPreferences? prefs}) : _prefs = prefs;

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
    final v = p?.getInt(HighSocV2Keys.done(u)) ?? 0;
    return v.clamp(0, highSocV2NodeCount(u));
  }

  /// 배지 → 마친 노드 수
  Future<Map<String, int>> loadAll(Iterable<UnitSpec> units) async => {
        for (final u in units) u.badge: await load(u),
      };

  /// 늘어날 때만 저장한다.
  Future<void> save(UnitSpec u, int done) async {
    final p = await _p();
    if (p == null) return;
    final key = HighSocV2Keys.done(u);
    final v = done.clamp(0, highSocV2NodeCount(u));
    if (v > (p.getInt(key) ?? 0)) await p.setInt(key, v);
    notifyListeners();
  }
}

final highSocV2ProgressProvider = Provider<HighSocV2ProgressStore>((ref) => HighSocV2ProgressStore());
