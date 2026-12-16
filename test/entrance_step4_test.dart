import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_daily_missions.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_letter_copy.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_teacher_summary.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';

EntranceSubjectResult _result(
  int score, {
  String? firstMission,
  List<EntranceMathItemScore> items = const [],
  DateTime? at,
}) {
  final verdict = judgeEntranceVerdict(
    onLevelCorrect: score,
    onLevelTotal: 100,
  );
  return EntranceSubjectResult(
    score: score,
    verdict: verdict,
    areas: [
      EntranceAreaResult(
        area: EntranceArea.mathCore,
        correct: score,
        total: 100,
        verdict: verdict,
      ),
    ],
    startStep: const EntranceStartStep(
      grade: LearnerGradeChoice.m2,
      semester: 1,
    ),
    completedAt: at ?? DateTime(2026, 11, 17, 21, 0),
    itemScores: items,
    firstMissionLevelId: firstMission,
  );
}

void main() {
  test('letter mentions the subject score and a weak area', () {
    final result = _result(
      72,
      firstMission: 'U-WEAK',
      items: const [
        EntranceMathItemScore(
          levelId: 'U-WEAK',
          correct: false,
          titleKo: '연립방정식',
          laneTitle: '일차방정식',
        ),
      ],
    );
    final text = entranceHorongLetterBody(
      subject: EntranceSubject.math,
      result: result,
      studentName: '모페',
    );
    expect(text, contains('모페'));
    expect(text, contains('수학'));
    expect(text, contains('72점'));
    expect(text, contains('연립방정식'));
    expect(text, contains('호롱'));
    expect(text, isNot(contains('은설')));
    expect(text, isNot(contains('흑설')));
    expect(text, isNot(contains('클레어')));
  });

  test('first completed diagnosis unlocks story ep.1 only once', () {
    var st = const EntranceExamState();
    expect(st.storyEpisode1Unlocked, isFalse);
    st = st.withCompleted(EntranceSubject.math, _result(80));
    expect(st.storyEpisode1Unlocked, isTrue);
    expect(st.unreadLetters, {EntranceSubject.math});
    st = st.withLetterRead(EntranceSubject.math);
    st = st.withCompleted(EntranceSubject.korean, _result(70));
    expect(st.storyEpisode1Unlocked, isTrue);
    expect(st.unreadLetters, {EntranceSubject.korean});
  });

  test('daily missions exclude undiagnosed subjects and use firstMissionLevelId', () {
    var st = const EntranceExamState().withCompleted(
      EntranceSubject.math,
      _result(
        64,
        firstMission: 'M-WEAK-01',
        items: const [
          EntranceMathItemScore(
            levelId: 'M-WEAK-01',
            correct: false,
            titleKo: '연립방정식 기초',
          ),
        ],
      ),
    );
    final board = entranceDailyMissionBoard(
      state: st,
      band: EntranceBand.middle,
    );
    expect(board.unlocked, hasLength(1));
    expect(board.unlocked.single.subject, EntranceSubject.math);
    expect(board.unlocked.single.firstMissionLevelId, 'M-WEAK-01');
    expect(board.unlocked.single.titleKo, '연립방정식 기초');
    expect(board.pendingDiagnosis, isNot(contains(EntranceSubject.math)));
    expect(board.pendingDiagnosis, contains(EntranceSubject.korean));
    expect(board.pendingDiagnosis, contains(EntranceSubject.english));
    expect(board.pendingDiagnosis, isNot(contains(EntranceSubject.history)));
    // 중등 사회①·②가 연결되어 중등에서는 사회도 「진단 보러 가기」에 든다.
    expect(board.pendingDiagnosis, contains(EntranceSubject.social));
  });

  test('teacher summary is compact, keeps unknown IDs, and survives JSON', () {
    final at = DateTime(2026, 11, 17, 12, 30);
    final st = const EntranceExamState().withCompleted(
      EntranceSubject.english,
      _result(
        88,
        firstMission: 'GONE-UNIT-99',
        at: at,
        items: const [
          EntranceMathItemScore(
            levelId: 'GONE-UNIT-99',
            correct: false,
            titleKo: '사라진 단원',
            laneTitle: '문법',
          ),
        ],
      ),
    );
    final summary = buildEntranceExamTeacherSummary(
      state: st,
      grade: LearnerGradeChoice.m2,
    );
    expect(summary.gradeId, 'm2');
    expect(summary.storyEpisode1Unlocked, isTrue);
    final eng = summary.subjects.firstWhere((s) => s.subjectId == 'english');
    expect(eng.completed, isTrue);
    expect(eng.score, 88);
    expect(eng.weakAreas, contains('사라진 단원'));
    expect(eng.firstMissionLevelId, 'GONE-UNIT-99');
    expect(eng.completedAt, at);
    final math = summary.subjects.firstWhere((s) => s.subjectId == 'math');
    expect(math.completed, isFalse);

    final back = EntranceExamTeacherSummary.fromMap(summary.toMap());
    expect(back, isNotNull);
    expect(back!.subjects.where((s) => s.completed).single.score, 88);
    expect(back.subjects.where((s) => s.completed).single.firstMissionLevelId,
        'GONE-UNIT-99');

    final progress = ProgressSummary(entranceExam: summary);
    final mapped = ProgressSummary.fromMap(progress.toMap());
    expect(mapped.entranceExam?.hasAnyCompleted, isTrue);
    expect(
      mapped.entranceExam?.subjects
          .firstWhere((s) => s.subjectId == 'english')
          .weakAreas,
      ['사라진 단원'],
    );

    // 구버전 요약에는 입학시험 필드가 없어도 읽힌다.
    final legacy = ProgressSummary.fromMap({'totalXp': 3, 'streak': 1});
    expect(legacy.entranceExam, isNull);
  });

  test('progress summary with only entrance results is not empty', () {
    final summary = ProgressSummary(
      entranceExam: buildEntranceExamTeacherSummary(
        state: const EntranceExamState().withCompleted(
          EntranceSubject.math,
          _result(90),
        ),
        grade: LearnerGradeChoice.m2,
      ),
    );
    expect(summary.entranceExam?.hasAnyCompleted, isTrue);
  });
}
