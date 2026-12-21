import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_status/data/learning_status_service.dart';
import 'package:morpheusmath/features/learning_status/data/report_card_archive_repository.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

final learnerGradeRepositoryProvider = Provider<LearnerGradeRepository>((ref) {
  return LearnerGradeRepository(ref.watch(sharedPreferencesProvider));
});

/// 3월 1일 자동 진급 시 1회 노출되는 안내 배너 정보.
class GradePromotionNotice {
  const GradePromotionNotice({
    required this.academicYear,
    required this.fromGrade,
    required this.toGrade,
    required this.dismissed,
  });

  final int academicYear;
  final LearnerGradeChoice fromGrade;
  final LearnerGradeChoice toGrade;
  final bool dismissed;

  String get messageKo {
    if (toGrade == LearnerGradeChoice.none) {
      return '새 학년($academicYear학년도)이 되어 졸업을 축하해요 · 필요하면 학년을 바꿀 수 있어요';
    }
    return '새 학년이 되어 ${toGrade.labelKo}로 올렸어요 · 필요하면 학년을 바꿀 수 있어요';
  }

  Map<String, dynamic> toJson() => {
        'academicYear': academicYear,
        'fromGrade': fromGrade.id,
        'toGrade': toGrade.id,
        'dismissed': dismissed,
      };

  static GradePromotionNotice? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final year = (raw['academicYear'] as num?)?.toInt();
    final from = LearnerGradeChoice.tryParse(raw['fromGrade']?.toString());
    final to = LearnerGradeChoice.tryParse(raw['toGrade']?.toString());
    if (year == null || from == null || to == null) return null;
    return GradePromotionNotice(
      academicYear: year,
      fromGrade: from,
      toGrade: to,
      dismissed: raw['dismissed'] == true,
    );
  }
}

/// 현재 학년 조회 및 3월 1일 자동 진급 판정 결과.
class GradeResolutionResult {
  const GradeResolutionResult({
    required this.grade,
    required this.academicYear,
    required this.promoted,
    this.previousGrade,
    this.previousAcademicYear,
    this.pendingNotice,
    this.archivedSnapshot,
  });

  final LearnerGradeChoice? grade;
  final int academicYear;
  final bool promoted;
  final LearnerGradeChoice? previousGrade;
  final int? previousAcademicYear;
  final GradePromotionNotice? pendingNotice;
  final YearlyReportCardSnapshot? archivedSnapshot;
}

class LearnerGradeRepository {
  LearnerGradeRepository(this._prefs);

  final SharedPreferences _prefs;

  /// 기존 호출부와 100% 호환되는 동기 조회.
  LearnerGradeChoice? load() {
    return LearnerGradeChoice.tryParse(
      _prefs.getString(StorageKeys.learnerSchoolGrade),
    );
  }

  int? loadAcademicYear() {
    return _prefs.getInt(StorageKeys.learnerSchoolGradeYear);
  }

  /// 학년 저장 시 현재 대한민국 학년도(3월 1일 기준)를 함께 저장한다.
  Future<void> save(LearnerGradeChoice choice, {DateTime? now}) async {
    final year = KoreanAcademicYear.fromDate(now ?? DateTime.now());
    await _prefs.setString(StorageKeys.learnerSchoolGrade, choice.id);
    await _prefs.setInt(StorageKeys.learnerSchoolGradeYear, year);
  }

  /// 미확인 진급 안내 배너가 있으면 돌려준다.
  GradePromotionNotice? pendingPromotionNotice() {
    final raw = _prefs.getString(StorageKeys.learnerGradePromotionNotice);
    if (raw == null || raw.isEmpty) return null;
    try {
      final notice = GradePromotionNotice.fromJson(jsonDecode(raw));
      if (notice == null || notice.dismissed) return null;
      return notice;
    } catch (_) {
      return null;
    }
  }

  Future<void> dismissPromotionNotice() async {
    final notice = pendingPromotionNotice();
    if (notice == null) return;
    final updated = GradePromotionNotice(
      academicYear: notice.academicYear,
      fromGrade: notice.fromGrade,
      toGrade: notice.toGrade,
      dismissed: true,
    );
    await _prefs.setString(
      StorageKeys.learnerGradePromotionNotice,
      jsonEncode(updated.toJson()),
    );
  }

  /// 현재 날짜([now]) 기준으로 학년을 확정하고, 매년 3월 1일이 지났다면
  /// 전년도 통지표 스냅샷을 먼저 보관한 뒤 자동으로 진급시킨다.
  Future<GradeResolutionResult> resolveCurrentGrade({
    DateTime? now,
    YearlyReportCardSnapshot Function(
      LearnerGradeChoice previousGrade,
      int previousYear,
    )? snapshotBuilder,
  }) async {
    final clock = now ?? DateTime.now();
    final currentYear = KoreanAcademicYear.fromDate(clock);
    final storedGrade = load();
    if (storedGrade == null) {
      return GradeResolutionResult(
        grade: null,
        academicYear: currentYear,
        promoted: false,
      );
    }

    final storedYear = loadAcademicYear();
    if (storedYear == null) {
      await _prefs.setInt(StorageKeys.learnerSchoolGradeYear, currentYear);
      return GradeResolutionResult(
        grade: storedGrade,
        academicYear: currentYear,
        promoted: false,
        pendingNotice: pendingPromotionNotice(),
      );
    }

    final delta = currentYear - storedYear;
    if (delta <= 0 || storedGrade == LearnerGradeChoice.none) {
      return GradeResolutionResult(
        grade: storedGrade,
        academicYear: currentYear,
        promoted: false,
        pendingNotice: pendingPromotionNotice(),
      );
    }

    final archiveRepo = ReportCardArchiveRepository(_prefs);
    YearlyReportCardSnapshot? snapshot = archiveRepo.findByYear(storedYear);
    if (snapshot == null) {
      final builder = snapshotBuilder ??
          (prevGrade, prevYear) => LearningStatusService(_prefs)
              .buildArchiveSnapshot(
                previousGrade: prevGrade,
                previousAcademicYear: prevYear,
                archivedAt: clock,
              );
      snapshot = builder(storedGrade, storedYear);
      await archiveRepo.saveSnapshot(snapshot);
    }

    final nextGrade = KoreanAcademicYear.advanceGrade(storedGrade, delta);
    await _prefs.setString(StorageKeys.learnerSchoolGrade, nextGrade.id);
    await _prefs.setInt(StorageKeys.learnerSchoolGradeYear, currentYear);

    final notice = GradePromotionNotice(
      academicYear: currentYear,
      fromGrade: storedGrade,
      toGrade: nextGrade,
      dismissed: false,
    );
    await _prefs.setString(
      StorageKeys.learnerGradePromotionNotice,
      jsonEncode(notice.toJson()),
    );

    return GradeResolutionResult(
      grade: nextGrade,
      academicYear: currentYear,
      promoted: true,
      previousGrade: storedGrade,
      previousAcademicYear: storedYear,
      pendingNotice: notice,
      archivedSnapshot: snapshot,
    );
  }
}
