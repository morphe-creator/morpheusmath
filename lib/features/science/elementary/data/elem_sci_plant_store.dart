/// 「매일 화분 키우기」 저장소. `elem_sci_plant_v1:` 프리픽스 키만 읽고 써요.
/// 기존 과학·수학 진도 키는 절대 건드리지 않아요.
library;

import 'dart:convert';

import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ElemSciPlantStore {
  ElemSciPlantStore(this.prefs);

  static const prefix = 'elem_sci_plant_v1:';
  static const keyActive = '${prefix}active';
  static const keyArchive = '${prefix}archive';
  static const keyBadges = '${prefix}badges';

  /// 보관함에 남기는 화분 수(오래된 것부터 지워요).
  static const archiveLimit = 8;

  final SharedPreferences prefs;

  static Future<ElemSciPlantStore> open() async => ElemSciPlantStore(await SharedPreferences.getInstance());

  PlantPot? loadActive() => _decodePot(prefs.getString(keyActive));

  Future<void> saveActive(PlantPot? pot) async {
    if (pot == null) {
      await prefs.remove(keyActive);
    } else {
      await prefs.setString(keyActive, jsonEncode(pot.toJson()));
    }
  }

  List<PlantPot> loadArchive() {
    final raw = prefs.getString(keyArchive);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return [
        for (final m in list)
          if (m is Map) PlantPot.fromJson(m.cast<String, Object?>()),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> saveArchive(List<PlantPot> pots) async {
    final keep = pots.length > archiveLimit ? pots.sublist(pots.length - archiveLimit) : pots;
    await prefs.setString(keyArchive, jsonEncode([for (final p in keep) p.toJson()]));
  }

  Set<String> loadBadges() => {...?prefs.getStringList(keyBadges)};

  Future<void> saveBadges(Set<String> badges) async {
    final list = badges.toList()..sort();
    await prefs.setStringList(keyBadges, list);
  }

  /// 이 미션 키만 지워요(다른 진도 키는 그대로).
  Future<void> clearAll() async {
    for (final k in prefs.getKeys().where((k) => k.startsWith(prefix)).toList()) {
      await prefs.remove(k);
    }
  }

  static PlantPot? _decodePot(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return null;
      final pot = PlantPot.fromJson(m.cast<String, Object?>());
      if (pot.startDate.isEmpty) return null;
      return pot;
    } catch (_) {
      return null; // 깨진 기록은 조용히 새로 시작해요.
    }
  }
}
