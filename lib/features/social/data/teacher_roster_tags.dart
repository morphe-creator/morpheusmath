import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 선생님이 학생마다 붙이는 학년·반 표시.
///
/// 학생 이름 별칭([StorageKeys.teacherStudentAliases])처럼 선생님 기기에만
/// 저장한다. 키는 `선생님uid:학생uid`.
class TeacherRosterTags {
  TeacherRosterTags(this._prefs, {required this.teacherUid});

  final SharedPreferences _prefs;
  final String teacherUid;

  Map<String, dynamic> _readAll() {
    final raw = _prefs.getString(StorageKeys.teacherStudentRosterTags);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      // 잘못 저장된 값은 무시하고 빈 표시로 시작한다.
    }
    return {};
  }

  String _key(String studentUid) => '$teacherUid:$studentUid';

  /// 학생 uid → (학년, 반).
  Map<String, ({SchoolGrade? grade, String group})> load() {
    final prefix = '$teacherUid:';
    final out = <String, ({SchoolGrade? grade, String group})>{};
    for (final e in _readAll().entries) {
      if (!e.key.startsWith(prefix)) continue;
      final v = e.value;
      if (v is! Map) continue;
      out[e.key.substring(prefix.length)] = (
        grade: SchoolGrade.tryParse(v['grade']?.toString()),
        group: (v['group'] ?? '').toString().trim(),
      );
    }
    return out;
  }

  Future<void> save(
    String studentUid, {
    required SchoolGrade? grade,
    required String group,
  }) async {
    final all = _readAll();
    final g = group.trim();
    if (grade == null && g.isEmpty) {
      all.remove(_key(studentUid));
    } else {
      all[_key(studentUid)] = {
        'grade': ?grade?.wire,
        if (g.isNotEmpty) 'group': g,
      };
    }
    await _prefs.setString(
      StorageKeys.teacherStudentRosterTags,
      jsonEncode(all),
    );
  }
}
