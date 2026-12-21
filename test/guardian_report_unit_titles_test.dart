import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_report_service.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_unit_titles.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 22, 9);
  GuardianChildProfile child({required bool local}) => GuardianChildProfile(
    id: local ? 'local-primary' : 'remote-student',
    name: '테스트 학생',
    grade: LearnerGradeChoice.m2,
    isLocalDevice: local,
    createdAt: now,
  );

  test('기존 로컬 기록과 코드로 저장된 학습 제목에 공식 단원명을 표시한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SchoolRecordRepository(
      prefs,
    ).save(subject: 'history', stageId: 'HST2-511', score: 61);
    await StudyTelemetryStore(prefs).recordQuestionAttempt(
      subject: StatusSubject.social,
      gradeId: 'm2',
      unitId: 'HST2-511-01-P',
      unitTitle: 'HST2-511-01-P',
      axisId: 'concept',
      correct: true,
      elapsedSeconds: 10,
      at: now,
    );
    final report = await GuardianReportService(
      prefs,
    ).loadReportForChild(child(local: true), now: now);
    final recent = {
      for (final r in report.recentActivities) r.unitId: r.titleKo,
    };
    final details = {
      for (final r in report.insights.units) r.unitId: r.titleKo,
    };
    expect(recent['HST2-511'], '제도와 붕당');
    expect(details['HST2-511'], '제도와 붕당');
    expect(recent['HST2-511-01-P'], '통치 기구의 변화');
    expect(details['HST2-511-01-P'], '통치 기구의 변화');
    expect(
      SchoolRecordRepository(prefs).exportAll()['history'],
      contains('HST2-511'),
    );
  });

  test('원격 자녀 최근 학습과 추천에서는 같은 단원명을 사용한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final report = GuardianReportService(prefs).buildRemoteReportFromProgress(
      child(local: false),
      ProgressSummary(
        history: SubjectProgress(
          recentLevels: [
            RecentLevelEntry(levelId: 'HST2-511', score: 72, at: now),
            RecentLevelEntry(levelId: 'HST2-999', score: 81, at: now),
          ],
        ),
      ),
      clock: now,
    );
    final recent = {
      for (final r in report.recentActivities) r.unitId: r.titleKo,
    };
    final details = {
      for (final r in report.insights.units) r.unitId: r.titleKo,
    };
    expect(recent['HST2-511'], '제도와 붕당');
    expect(details['HST2-511'], '제도와 붕당');
    expect(recent['HST2-999'], '사회 단원');
    expect(details['HST2-999'], '사회 단원');
  });

  test('정상 한글 제목은 유지하고 오래된 숙련도 키도 해석한다', () {
    expect(
      GuardianUnitTitles.resolve(
        StatusSubject.math,
        'M2-INEQ',
        savedTitle: '일차부등식',
      ),
      '일차부등식',
    );
    expect(
      GuardianUnitTitles.resolve(
        StatusSubject.social,
        'history|HST2-511|concept',
      ),
      '제도와 붕당',
    );
    expect(
      GuardianUnitTitles.resolve(StatusSubject.social, 'HST2-511-02'),
      '조세 제도의 개편',
    );
  });
}
