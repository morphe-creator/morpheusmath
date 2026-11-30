import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

EntranceSubjectResult _result(
  int score, {
  String? firstMission,
  String title = '연립방정식',
  List<String> extraWeak = const [],
}) {
  final verdict = judgeEntranceVerdict(onLevelCorrect: score, onLevelTotal: 100);
  final items = <EntranceMathItemScore>[
    if (firstMission != null)
      EntranceMathItemScore(
        levelId: firstMission,
        correct: false,
        titleKo: title,
      ),
    for (final id in extraWeak)
      EntranceMathItemScore(levelId: id, correct: false, titleKo: id),
  ];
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
    completedAt: DateTime(2026, 11, 17, 21),
    itemScores: items,
    firstMissionLevelId: firstMission,
  );
}

HorongMissionPools get _pools => const HorongMissionPools(
      math: [
        HorongMissionUnit(levelId: 'M-ADD-01', titleKo: '덧셈'),
        HorongMissionUnit(levelId: 'M-EQ-01', titleKo: '일차방정식'),
        HorongMissionUnit(levelId: 'M-SYS-01', titleKo: '연립방정식'),
        HorongMissionUnit(levelId: 'M-FN-01', titleKo: '일차함수'),
      ],
      vocab: [
        HorongMissionUnit(
          levelId: 'KV-01',
          titleKo: '어휘1',
          subject: EntranceSubject.korean,
        ),
        HorongMissionUnit(
          levelId: 'KV-02',
          titleKo: '어휘2',
          subject: EntranceSubject.korean,
        ),
      ],
      nonfiction: [
        HorongMissionUnit(
          levelId: 'NF-01',
          titleKo: '환경 지문',
          subject: EntranceSubject.korean,
        ),
        HorongMissionUnit(
          levelId: 'NF-02',
          titleKo: '역사 지문',
          subject: EntranceSubject.korean,
        ),
      ],
    );

void main() {
  test('같은 날·같은 풀이면 미션 단원이 같고, 날이 바뀌면 달라질 수 있다', () {
    final state = const EntranceExamState().withCompleted(
      EntranceSubject.math,
      _result(64, firstMission: 'M-SYS-01'),
    );
    final a = generateHorongDailyMissionBox(
      state: state,
      day: DateTime(2026, 11, 17),
      pools: _pools,
    );
    final b = generateHorongDailyMissionBox(
      state: state,
      day: DateTime(2026, 11, 17, 23, 59),
      pools: _pools,
    );
    expect(a.slots.map((s) => s.levelId).toList(),
        b.slots.map((s) => s.levelId).toList());
    expect(a.slotOf(HorongMissionKind.arithmetic), isNotNull);
    expect(a.slotOf(HorongMissionKind.recommended)?.levelId, 'M-SYS-01');

    final otherDays = <String>{};
    for (final day in [
      DateTime(2026, 11, 18),
      DateTime(2026, 11, 19),
      DateTime(2026, 11, 20),
      DateTime(2026, 12, 1),
      DateTime(2027, 1, 1),
    ]) {
      final box = generateHorongDailyMissionBox(
        state: state,
        day: day,
        pools: _pools,
      );
      otherDays.add(box.slotOf(HorongMissionKind.arithmetic)!.levelId);
    }
    // 풀이 여러 개면 날짜 시드에 따라 연산 단원이 달라질 여지가 있다.
    expect(otherDays, isNotEmpty);
  });

  test('진단 전 과목은 미션함에서 빼고, 진단이 없으면 입학 시험을 안내한다', () {
    final empty = generateHorongDailyMissionBox(
      state: const EntranceExamState(),
      day: DateTime(2026, 11, 17),
      pools: _pools,
    );
    expect(empty.needsEntranceExam, isTrue);
    expect(empty.slots, isEmpty);

    final mathOnly = generateHorongDailyMissionBox(
      state: const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(70, firstMission: 'M-EQ-01'),
      ),
      day: DateTime(2026, 11, 17),
      pools: _pools,
    );
    expect(mathOnly.needsEntranceExam, isFalse);
    expect(mathOnly.slotOf(HorongMissionKind.arithmetic), isNotNull);
    expect(mathOnly.slotOf(HorongMissionKind.vocab), isNull);
    expect(mathOnly.slotOf(HorongMissionKind.nonfiction), isNull);
    expect(mathOnly.slotOf(HorongMissionKind.recommended)?.levelId, 'M-EQ-01');
    expect(mathOnly.totalCount, 2);

    final both = generateHorongDailyMissionBox(
      state: const EntranceExamState()
          .withCompleted(
            EntranceSubject.math,
            _result(70, firstMission: 'M-FN-01'),
          )
          .withCompleted(
            EntranceSubject.korean,
            _result(55, firstMission: 'NF-01', title: '환경 지문'),
          ),
      day: DateTime(2026, 11, 17),
      pools: _pools,
    );
    expect(both.slotOf(HorongMissionKind.arithmetic), isNotNull);
    expect(both.slotOf(HorongMissionKind.vocab), isNotNull);
    expect(both.slotOf(HorongMissionKind.nonfiction), isNotNull);
    expect(both.totalCount, 4);
    // 점수가 더 낮은 국어 약한 단원을 추천한다.
    expect(both.slotOf(HorongMissionKind.recommended)?.levelId, 'NF-01');
  });

  test('통지표의 없는 ID는 건너뛰고, 있는 단원만 고른다', () {
    final box = generateHorongDailyMissionBox(
      state: const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(40, firstMission: 'GONE-UNIT-99', title: '사라진 단원'),
      ),
      day: DateTime(2026, 11, 17),
      pools: _pools,
      knownIds: _pools.knownIds,
    );
    final rec = box.slotOf(HorongMissionKind.recommended);
    expect(rec, isNotNull);
    expect(rec!.levelId, isNot('GONE-UNIT-99'));
    expect(_pools.knownIds.contains(rec.levelId), isTrue);

    final saved = HorongDailyMissionBox.fromMap(
      {
        'date': '2026-11-17',
        'slots': [
          {
            'kind': 'arithmetic',
            'levelId': 'GONE-UNIT-99',
            'titleKo': '사라진 단원',
            'done': false,
          },
        ],
        'orbCount': 3,
      },
      isKnown: _pools.knownIds.contains,
    );
    expect(saved.slots.single.known, isFalse);
    expect(saved.slots.single.levelId, 'GONE-UNIT-99');
    expect(saved.orbCount, 3);
  });

  test('기억의 구슬은 하루 미션을 모두 끝내야 1개만 달리고, 같은 날 다시 주지 않는다', () {
    var box = generateHorongDailyMissionBox(
      state: const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(80, firstMission: 'M-SYS-01'),
      ),
      day: DateTime(2026, 11, 17),
      pools: _pools,
    );
    expect(box.totalCount, 2);
    expect(box.orbCount, 0);
    box = box.markDone(HorongMissionKind.arithmetic.id);
    expect(box.orbCount, 0);
    expect(box.todayOrbLabel, '구슬 1/2');
    box = box.markDone(HorongMissionKind.arithmetic.id);
    expect(box.orbCount, 0);
    box = box.markDone(HorongMissionKind.recommended.id);
    expect(box.allComplete, isTrue);
    expect(box.orbCount, 1);
    expect(box.orbAwardedToday, isTrue);
    box = box.markDone(HorongMissionKind.recommended.id);
    expect(box.orbCount, 1);

    final nextDay = generateHorongDailyMissionBox(
      state: const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(80, firstMission: 'M-SYS-01'),
      ),
      day: DateTime(2026, 11, 18),
      pools: _pools,
      orbCount: box.orbCount,
      orbAwardedOn: box.orbAwardedOn,
    );
    expect(nextDay.orbCount, 1);
    expect(nextDay.orbAwardedToday, isFalse);
    final awarded = nextDay
        .markDone(HorongMissionKind.arithmetic.id)
        .markDone(HorongMissionKind.recommended.id);
    expect(awarded.orbCount, 2);
  });

  test('점수 기록이 오늘이면 해당 칸만 완료로 맞춘다', () {
    final generated = generateHorongDailyMissionBox(
      state: const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(80, firstMission: 'M-SYS-01'),
      ),
      day: DateTime(2026, 11, 17, 8),
      pools: _pools,
    );
    final arithmeticId =
        generated.slotOf(HorongMissionKind.arithmetic)!.levelId;
    final reconciled = reconcileHorongDailyMissions(
      box: generated,
      day: DateTime(2026, 11, 17, 18),
      playedAtOf: (id) =>
          id == arithmeticId ? DateTime(2026, 11, 17, 10) : null,
    );
    expect(reconciled.slotOf(HorongMissionKind.arithmetic)!.done, isTrue);
    expect(reconciled.slotOf(HorongMissionKind.recommended)!.done, isFalse);
    expect(reconciled.orbCount, 0);
  });
}
