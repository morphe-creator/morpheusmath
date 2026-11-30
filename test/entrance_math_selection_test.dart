import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

import 'math_diagnostic_test_helpers.dart';

SkillTreeLane _fakeLane(String title, List<String> ids) =>
    SkillTreeLane(title: title, levelIds: ids, color: const Color(0xFF888888));

void main() {
  group('트리 기반 수학 출제', () {
    test('학년·학기 탭은 트리에서 읽고, 단원 ID를 코드에 적지 않는다', () {
      expect(entranceMathTabsFor(grade: LearnerGradeChoice.e4), [
        CurriculumProgressTab.elementary4,
      ]);
      expect(entranceMathTabsFor(grade: LearnerGradeChoice.m2, semester: 1), [
        CurriculumProgressTab.middle2Term1,
      ]);
      expect(entranceMathTabsFor(grade: LearnerGradeChoice.m2, semester: 2), [
        CurriculumProgressTab.middle2Term2,
      ]);
      final both = entranceMathTabsFor(grade: LearnerGradeChoice.m2);
      expect(both, contains(CurriculumProgressTab.middle2Term1));
      expect(both, contains(CurriculumProgressTab.middle2Term2));
      expect(entranceMathTabsFor(grade: LearnerGradeChoice.h1, semester: 1), [
        CurriculumProgressTab.commonMath1,
      ]);
    });

    test('중2 2학기 범위에 가짜 단원을 넣어도 문항은 20개 이하이고 고른 ID가 모두 유효하다', () {
      const fakeId = 'FAKE-ENTR-01';
      final fake = diagLevel(
        id: fakeId,
        category: OperationCategory.probability,
        titleKo: '가상 단원',
        band: GradeBand.middle,
      );

      List<SkillTreeLane> lanesFor(CurriculumProgressTab tab) {
        final real = CurriculumProgressTree.lanesFor(tab);
        if (tab != CurriculumProgressTab.middle2Term2) return real;
        return [
          ...real,
          _fakeLane('가상 단원', const [fakeId]),
        ];
      }

      SkillLevelDefinition? lookup(String id) =>
          id == fakeId ? fake : findSkillLevel(id);

      final units = collectEntranceMathUnits(
        tabs: entranceMathTabsFor(grade: LearnerGradeChoice.m2, semester: 2),
        lanesFor: lanesFor,
        findLevel: lookup,
      );
      expect(units.any((u) => u.levelId == fakeId), isTrue);
      expect(units.length, greaterThan(1));

      final picked = evenSampleEntranceMathUnits(
        units,
        targetCount: 20,
        random: Random(7),
      );
      expect(picked.length, lessThanOrEqualTo(20));
      expect(picked, isNotEmpty);
      final allowed = {for (final u in units) u.levelId};
      expect(picked.every((u) => allowed.contains(u.levelId)), isTrue);

      // 가짜 단원만 있는 레인도 고를 수 있다.
      final onlyFake = collectEntranceMathUnits(
        tabs: const [CurriculumProgressTab.middle2Term2],
        lanesFor: (tab) => [
          _fakeLane('가상 단원', const [fakeId]),
        ],
        findLevel: lookup,
      );
      final forced = evenSampleEntranceMathUnits(
        onlyFake,
        targetCount: 20,
        random: Random(1),
      );
      expect(forced.length, lessThanOrEqualTo(20));
      expect(forced.every((u) => u.levelId == fakeId), isTrue);
      expect(forced, isNotEmpty);
    });

    test('가짜 단원을 많이 더해도 상한 20을 넘지 않는다', () {
      final fakes = [
        for (var i = 0; i < 40; i++)
          diagLevel(
            id: 'FAKE-ENTR-$i',
            category: OperationCategory.probability,
            titleKo: '가상 $i',
          ),
      ];
      final byId = {for (final f in fakes) f.id: f};
      final units = collectEntranceMathUnits(
        tabs: const [CurriculumProgressTab.middle2Term2],
        lanesFor: (tab) => [
          for (var i = 0; i < 8; i++)
            _fakeLane('레인 $i', [
              for (var j = 0; j < 5; j++) 'FAKE-ENTR-${i * 5 + j}',
            ]),
        ],
        findLevel: (id) => byId[id],
      );
      expect(units.length, 40);
      final picked = selectEntranceMathUnits(
        grade: LearnerGradeChoice.m2,
        semester: 2,
        questionCount: 20,
        seed: 42,
        lanesFor: (tab) => [
          for (var i = 0; i < 8; i++)
            _fakeLane('레인 $i', [
              for (var j = 0; j < 5; j++) 'FAKE-ENTR-${i * 5 + j}',
            ]),
        ],
        findLevel: (id) => byId[id],
      );
      expect(picked.length, 20);
      final allowed = byId.keys.toSet();
      expect(picked.every((u) => allowed.contains(u.levelId)), isTrue);
    });

    test('실제 중2 범위도 10~20개로 고른다', () {
      final picked = selectEntranceMathUnits(
        grade: LearnerGradeChoice.m2,
        questionCount: 15,
        seed: 11,
      );
      expect(picked.length, inInclusiveRange(10, 20));
      expect(picked.map((u) => u.levelId).toSet(), isNotEmpty);
    });

    test('문항 수 한도는 10~20', () {
      expect(capEntranceMathQuestionCount(9), 10);
      expect(capEntranceMathQuestionCount(15), 15);
      expect(capEntranceMathQuestionCount(21), 20);
      expect(EntrancePromotion.questionCount, 20);
      expect(EntrancePromotion.minutes, 20);
    });

    test('역함수 단원과 역함수 문항은 입학 진단에서 제외한다', () async {
      final normal = diagLevel(
        id: 'NORMAL',
        category: OperationCategory.functionGeneral,
        titleKo: '함수의 뜻',
      );
      final inverse = diagLevel(
        id: 'INVERSE',
        category: OperationCategory.functionGeneral,
        titleKo: '역함수',
      );
      final units = collectEntranceMathUnits(
        tabs: const [CurriculumProgressTab.middle2Term1],
        lanesFor: (_) => [
          _fakeLane('함수', const ['NORMAL', 'INVERSE']),
        ],
        findLevel: (id) => id == 'NORMAL' ? normal : inverse,
        includeLevel: (_) => true,
      );
      expect(units.map((unit) => unit.levelId), ['NORMAL']);

      final items = await materializeEntranceMathItems(
        units: units,
        generate: (_, _) async => const [
          MathProblem(
            question: '다음 역함수를 구하여라.',
            answer: '1',
            explanation: '역함수 풀이',
          ),
          MathProblem(
            question: 'f(2)의 값을 구하여라.',
            answer: '4',
            explanation: '함숫값을 대입한다.',
          ),
        ],
        random: Random(1),
        targetCount: 1,
      );
      expect(items, hasLength(1));
      expect(items.single.question, isNot(contains('역함수')));
    });

    test('고1 입학 진단에서는 행렬 단원과 문항을 제외한다', () async {
      final matrix = findSkillLevel('H-MAT-03')!;
      expect(isEntranceMathDiagnosticLevelAllowed(matrix), isFalse);

      final items = await materializeEntranceMathItems(
        units: const [
          EntranceMathUnit(
            levelId: 'H-MAT-03',
            titleKo: '행렬의 곱셈',
            laneTitle: '행렬',
            tab: CurriculumProgressTab.commonMath1,
            difficulty: 2,
          ),
        ],
        generate: (_, _) async => const [
          MathProblem(
            question: '두 행렬의 곱을 구하여라.',
            answer: '1',
            explanation: '행렬 곱셈',
          ),
        ],
        random: Random(1),
        targetCount: 1,
      );
      expect(items, isEmpty);
    });

    test('분수 색칠 문항은 진단에서도 오른쪽 조작형 색칠판을 유지한다', () async {
      final items = await materializeEntranceMathItems(
        units: const [
          EntranceMathUnit(
            levelId: 'E-FRACTION-SHADE',
            titleKo: '분수 색칠하기',
            laneTitle: '분수',
            tab: CurriculumProgressTab.elementary4,
            difficulty: 1,
          ),
        ],
        generate: (_, _) async => const [
          MathProblem(
            question: '다음 분수를 색칠로 나타내 보세요.',
            answer: '8/9',
            explanation: '9칸 중 8칸을 색칠합니다.',
            fractionShading: FractionShadingVisual(
              numerator: 8,
              denominator: 9,
              style: 'rectangle',
            ),
          ),
        ],
        random: Random(1),
        targetCount: 1,
      );

      final item = items.single;
      expect(item.fractionShading?.numerator, 8);
      expect(item.fractionShading?.denominator, 9);
      expect(item.toProblem().hasFractionShading, isTrue);
    });

    test('분수 색칠판 정보는 저장 후 복원해도 유지된다', () {
      const original = EntranceMathSessionItem(
        levelId: 'E-FRACTION-SHADE',
        laneTitle: '분수',
        tabName: 'elementary4',
        titleKo: '분수 색칠하기',
        question: '9칸 중 8칸을 색칠하세요.',
        answer: '8/9',
        explanation: '9칸 중 8칸입니다.',
        fractionShading: FractionShadingVisual(
          numerator: 8,
          denominator: 9,
          style: 'bar',
        ),
      );

      final restored = EntranceMathSessionItem.fromJson(original.toJson());
      expect(restored, isNotNull);
      expect(restored!.fractionShading?.numerator, 8);
      expect(restored.fractionShading?.denominator, 9);
      expect(restored.fractionShading?.style, 'bar');
      expect(restored.toProblem().hasFractionShading, isTrue);
    });

    test('저장된 det(A)는 일반 한국어 수학 용어로 복원한다', () {
      final item = EntranceMathSessionItem.fromJson({
        'levelId': 'OLD-MATRIX',
        'question': 'ad-bc의 값은? (det(A))',
        'answer': '-11',
        'explanation': 'det(A)=ad-bc',
      });
      expect(item, isNotNull);
      expect(item!.question, contains('행렬 A의 행렬식'));
      expect(item.question, isNot(contains('det(A)')));
      expect(item.explanation, contains('행렬 A의 행렬식'));
    });
  });

  group('결과 저장·없는 레벨', () {
    test('알 수 없는 레벨 ID가 들어 있는 저장 결과도 안전하게 읽힌다', () {
      const gone = 'GONE-LEVEL-99';
      final result = EntranceSubjectResult(
        score: 70,
        verdict: EntranceVerdict.onLevel,
        areas: const [
          EntranceAreaResult(
            area: EntranceArea.mathCore,
            correct: 10,
            total: 15,
            verdict: EntranceVerdict.onLevel,
          ),
        ],
        startStep: const EntranceStartStep(
          grade: LearnerGradeChoice.m2,
          semester: 1,
        ),
        completedAt: DateTime(2026, 11, 17, 21),
        itemScores: const [
          EntranceMathItemScore(
            levelId: gone,
            correct: false,
            laneTitle: '옛 단원',
            titleKo: '사라진 단원',
          ),
          EntranceMathItemScore(levelId: 'M-PR-01', correct: true),
        ],
        firstMissionLevelId: gone,
      );
      final encoded = jsonEncode(
        const EntranceExamState()
            .withCompleted(EntranceSubject.math, result)
            .toJson(),
      );
      final back = EntranceExamState.fromJson(jsonDecode(encoded));
      final loaded = back.statusOf(EntranceSubject.math).result!;
      expect(loaded.score, 70);
      expect(loaded.firstMissionLevelId, gone);
      expect(loaded.itemScores, hasLength(2));
      expect(loaded.itemScores.first.levelId, gone);
      expect(loaded.itemScores.first.correct, isFalse);
      expect(loaded.weakItemScores.single.levelId, gone);
      expect(findSkillLevel(gone), isNull);
      expect(back.firstMissionLevelIdOf(EntranceSubject.math), gone);
    });

    test('문항 JSON도 없는 레벨 ID를 버리고 읽지 않는다(빈 ID만 제외)', () {
      expect(
        EntranceMathSessionItem.fromJson({
          'levelId': '',
          'question': 'q',
          'answer': '1',
        }),
        isNull,
      );
      final item = EntranceMathSessionItem.fromJson({
        'levelId': 'GONE-LEVEL-99',
        'question': '2+3=?',
        'answer': '5',
        'laneTitle': '옛 단원',
        'titleKo': '사라진 단원',
      });
      expect(item, isNotNull);
      expect(item!.levelId, 'GONE-LEVEL-99');
      expect(item.question, '2+3=?');
    });

    test('수학 채점은 레벨 ID를 그대로 남기고 첫 미션은 약한 단원', () {
      final items = [
        const EntranceMathSessionItem(
          levelId: 'GONE-A',
          laneTitle: '옛',
          tabName: 'middle2Term1',
          titleKo: '사라짐',
          question: '1',
          answer: '1',
          explanation: '',
          correct: false,
        ),
        const EntranceMathSessionItem(
          levelId: 'M-PR-01',
          laneTitle: '확률',
          tabName: 'middle2Term2',
          titleKo: '경우의 수',
          question: '2',
          answer: '2',
          explanation: '',
          correct: true,
        ),
      ];
      final r = scoreEntranceMathPaper(
        items: items,
        stampedGrade: LearnerGradeChoice.m2,
        completedAt: DateTime(2026, 11, 17, 21),
      );
      expect(r.score, 50);
      expect(r.verdict, EntranceVerdict.below);
      expect(r.firstMissionLevelId, 'GONE-A');
      expect(r.itemScores.map((e) => e.levelId), ['GONE-A', 'M-PR-01']);
      expect(r.startStep.grade, LearnerGradeChoice.m1);
    });
  });
}
