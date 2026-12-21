import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final reportCardArchiveRepositoryProvider =
    Provider<ReportCardArchiveRepository>(
  (ref) => ReportCardArchiveRepository(ref.watch(sharedPreferencesProvider)),
);

/// 매년 3월 1일 진급 시 보관되는 「전년도 통지표」 저장소.
class ReportCardArchiveRepository {
  ReportCardArchiveRepository(this._prefs);

  final SharedPreferences _prefs;

  List<YearlyReportCardSnapshot> loadAll() {
    final raw = _prefs.getString(StorageKeys.learnerReportCardArchive);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final out = <YearlyReportCardSnapshot>[];
      for (final item in decoded) {
        final parsed = YearlyReportCardSnapshot.fromJson(item);
        if (parsed != null) out.add(parsed);
      }
      out.sort((a, b) => b.academicYear.compareTo(a.academicYear));
      return out;
    } catch (_) {
      return const [];
    }
  }

  YearlyReportCardSnapshot? findByYear(int academicYear) {
    for (final s in loadAll()) {
      if (s.academicYear == academicYear) return s;
    }
    return null;
  }

  YearlyReportCardSnapshot? findByGrade(String gradeId) {
    for (final s in loadAll()) {
      if (s.gradeId == gradeId) return s;
    }
    return null;
  }

  Future<void> saveSnapshot(YearlyReportCardSnapshot snapshot) async {
    final list = loadAll().where((s) {
      return !(s.academicYear == snapshot.academicYear &&
          s.gradeId == snapshot.gradeId);
    }).toList();
    list.add(snapshot);
    list.sort((a, b) => b.academicYear.compareTo(a.academicYear));
    await _prefs.setString(
      StorageKeys.learnerReportCardArchive,
      jsonEncode([for (final s in list) s.toJson()]),
    );
  }
}
