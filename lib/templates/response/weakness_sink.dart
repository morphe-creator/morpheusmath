/// 약점 기록(과목 공통). 템플릿은 기록 방법을 모르고 [WeaknessSink.record] 만 부른다.
///
/// - 오답(wrong)과 「몰라요」(dontKnow)는 따로 센다: 모르는 것과 잘못 아는 것은 처방이 다르다.
/// - 기본은 메모리 기록([MemoryWeaknessSink]). 앱에서 오래 남길 때는 [PrefsWeaknessSink].
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum WeaknessKind { wrong, dontKnow }

class WeaknessRecord {
  const WeaknessRecord({required this.itemId, required this.kind, this.typeId, this.tag});

  final String itemId;

  /// 문제 유형(다음 유형 제안 · 약점 묶음 단위). 없으면 null.
  final String? typeId;

  /// 오개념 태그(보기별 · 흔한 오답값별). 없으면 null.
  final String? tag;
  final WeaknessKind kind;

  /// 묶어 세는 열쇠: 유형|태그|종류.
  String get key => '${typeId ?? '-'}|${tag ?? '-'}|${kind.name}';
}

abstract interface class WeaknessSink {
  void record(WeaknessRecord r);
}

/// 메모리 기록(테스트 · 한 번의 학습 동안).
class MemoryWeaknessSink implements WeaknessSink {
  final List<WeaknessRecord> records = [];

  @override
  void record(WeaknessRecord r) => records.add(r);

  int count({String? typeId, String? tag, WeaknessKind? kind}) => records
      .where((r) =>
          (typeId == null || r.typeId == typeId) && (tag == null || r.tag == tag) && (kind == null || r.kind == kind))
      .length;
}

/// SharedPreferences 한 키에 「유형|태그|종류 → 횟수」만 남긴다(진도 · 별 · 보상 키는 건드리지 않는다).
class PrefsWeaknessSink implements WeaknessSink {
  PrefsWeaknessSink(this._prefs, {this.storageKey = 'templates_weakness_v1'});

  final SharedPreferences _prefs;
  final String storageKey;

  Map<String, int> counts() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  @override
  void record(WeaknessRecord r) {
    final c = counts();
    c[r.key] = (c[r.key] ?? 0) + 1;
    _prefs.setString(storageKey, jsonEncode(c));
  }
}
