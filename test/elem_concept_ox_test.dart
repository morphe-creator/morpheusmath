import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_ox_bank.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_grade_result_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_synthetic_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_popup.dart';

import 'elementary_upper_kit.dart';

void main() {
  group('고2-수열-01 개념 OX 은행 품질·샘플링', () {
    test('30문항이 O/X 15:15 균형이고 중복·금지 표기가 없다', () {
      final bank = ElemConceptOxBank.of('고2-수열-01');
      expect(bank.length, 30);
      final oCount = bank.where((item) => item.answer).length;
      final xCount = bank.where((item) => !item.answer).length;
      expect(oCount, 15);
      expect(xCount, 15);
      expect(bank.map((e) => e.statement).toSet().length, bank.length);
      final badSyntax = RegExp(r'A\^c|√(?!\{)');
      for (final item in bank) {
        expect(item.statement.trim(), isNotEmpty);
        expect(item.reason.trim(), isNotEmpty);
        expect(item.misconceptionTag.trim(), isNotEmpty);
        expect(badSyntax.hasMatch(item.statement), isFalse);
        expect(badSyntax.hasMatch(item.reason), isFalse);
      }
    });

    test('buildSet은 10문항 추출 시 O/X 5:5 균형과 중복 없음을 보장한다', () {
      final bank = ElemConceptOxBank.of('고2-수열-01');
      final set10 = ElemConceptOx.buildSet(bank, Random(7), count: 10);
      expect(set10.length, 10);
      expect(set10.map((p) => p.prompt).toSet().length, 10);
      expect(set10.every((p) => p.isOx && p.choices == ElemProblem.oxChoices), isTrue);
      final oCount = set10.where((p) => p.answer == ElemProblem.oxO).length;
      expect(oCount, 5);
    });
  });

  group('등록된 모든 소단원 개념 OX 은행 품질', () {
    final ids = ElemConceptOxBank.registeredTreeIds.toList();

    test('등록된 소단원은 모두 해당 학년 과정 트리에 있고 이번 묶음까지 414개가 등록되었다', () {
      // 학년별 과정: 고1(10) · 고2(11) · 고3(12). 새 학년이 생기면 여기에 더한다.
      final courses = <String, ElemGradeCourse>{
        '중1-': ElemCourses.forGrade(7)!,
        '중2-': ElemCourses.forGrade(8)!,
        '중3-': ElemCourses.forGrade(9)!,
        '초1-': ElemCourses.forGrade(1)!,
        '초2-': ElemCourses.forGrade(2)!,
        '초3-': ElemCourses.forGrade(3)!,
        '초4-': ElemCourses.forGrade(4)!,
        '초5-': ElemCourses.forGrade(5)!,
        '초6-': ElemCourses.forGrade(6)!,
        '고1-': ElemCourses.forGrade(10)!,
        '고2-': ElemCourses.forGrade(11)!,
        '고3-': ElemCourses.forGrade(12)!,
      };
      for (final id in ids) {
        final entry = courses.entries.where((e) => id.startsWith(e.key)).toList();
        expect(entry, isNotEmpty, reason: '$id 의 학년 과정이 검사 목록에 없어요.');
        expect(
          entry.first.value.treeById(id),
          isNotNull,
          reason: '$id 트리가 해당 학년 과정에 없어요.',
        );
      }
      expect(ids.length, 414, reason: '등록된 소단원 수가 이번 묶음 기준과 달라요.');
      const expected = [
        '고2-수열-01',
        '고2-수열-02',
        '고2-수열-03',
        '고2-수열-04',
        '고2-수열-05',
        '고2-극한-01',
        '고2-극한-02',
        '고2-극한-03',
        '고2-극한-04',
        '고2-극한-05',
        '고2-미분-01',
        '고2-미분-02',
        '고2-미분-03',
        '고2-미분-04',
        '고2-미분-05',
        '고2-적분-01',
        '고2-적분-02',
        '고2-적분-03',
        '고2-적분-04',
        '고2-적분-05',
        '고2-절댓값-01',
        '고2-절댓값-02',
        '고2-절댓값-03',
        '고2-지수로-01',
        '고2-지수로-02',
        '고2-지수로-03',
        '고2-지수로-06',
        '고2-지수로-07',
        '고2-지수로-08',
        '고2-지수로-09',
        '고2-지수로-10',
        '고2-지수로-05',
        '고2-삼각-01',
        '고2-삼각-02',
        '고2-삼각-06',
        '고2-삼각-07',
        '고2-삼각-08',
        '고2-삼각-09',
        '고2-삼각-10',
        '고2-삼각-04',
        '고2-삼각-05',
        '고2-적분-06',
        '고3-경우-01',
        '고3-경우-02',
        '고3-경우-03',
        '고3-경우-04',
        '고3-경우-05',
        '고3-확률-01',
        '고3-확률-02',
        '고3-확률-03',
        '고3-확률-04',
        '고3-확률-05',
        '고3-통계-01',
        '고3-통계-02',
        '고3-통계-03',
        '고3-통계-04',
        '고3-통계-05',
        '고3-수열극한-01',
        '고3-수열극한-02',
        '고3-수열극한-03',
        '고3-수열극한-04',
        '고3-미분법-01',
        '고3-미분법-02',
        '고3-미분법-03',
        '고3-미분법-04',
        '고3-미분법-05',
        '고3-적분법-01',
        '고3-적분법-02',
        '고3-적분법-03',
        '고3-적분법-04',
        '고3-이차곡선-01',
        '고3-이차곡선-02',
        '고3-이차곡선-03',
        '고3-이차곡선-04',
        '고3-벡터-01',
        '고3-벡터-02',
        '고3-벡터-03',
        '고3-벡터-04',
        '고3-공간-01',
        '고3-공간-02',
        '고3-공간-03',
        '고3-공간-04',
        '고3-공간-05',
        '고3-AI기초-01',
        '고3-AI기초-02',
        '고3-AI자료-01',
        '고3-AI자료-02',
        '고3-AI자료-03',
        '고3-AI예측-01',
        '고3-AI예측-02',
        '고3-AI예측-03',
        '고3-AI최적-01',
        '고3-AI최적-02',
        '고3-AI최적-03',
        '고1-다항식-01',
        '고1-다항식-02',
        '고1-다항식-03',
        '고1-다항식-04',
        '고1-다항식-05',
        '고1-방정식-01',
        '고1-방정식-02',
        '고1-방정식-03',
        '고1-방정식-04',
        '고1-방정식-05',
        '고1-방정식-06',
        '고1-경우-01',
        '고1-경우-02',
        '고1-경우-03',
        '고1-행렬-01',
        '고1-행렬-02',
        '고1-나머지정리-01',
        '고1-직선-01',
        '고1-직선-02',
        '고1-직선-03',
        '고1-직선-04',
        '고1-직선-05',
        '고1-원-01',
        '고1-원-02',
        '고1-원-03',
        '고1-원-04',
        '고1-원-05',
        '고1-이동-01',
        '고1-이동-02',
        '고1-이동-03',
        '고1-이동-04',
        '고1-이동-05',
        '고1-집합-01',
        '고1-집합-02',
        '고1-집합-03',
        '고1-집합-04',
        '고1-명제-01',
        '고1-명제-02',
        '고1-명제-03',
        '고1-명제-04',
        '고1-명제-05',
        '고1-함수-01',
        '고1-함수-02',
        '고1-함수-03',
        '고1-함수-07',
        '고1-함수-08',
        '고1-함수-09',
        '고1-함수-10',
        '고1-함수-11',
        '고1-함수-12',
        '고1-함수-13',
        '고1-함수-14',
        '고1-함수-15',
        '고1-절댓값-01',
        '고1-절댓값-02',
        '고1-절댓값-03',
        '중1-소인-01',
        '중1-소인-02',
        '중1-소인-03',
        '중1-정유-01',
        '중1-정유-02',
        '중1-정유-03',
        '중1-정유-04',
        '중1-문식-01',
        '중1-문식-02',
        '중1-문식-03',
        '중1-일방-01',
        '중1-일방-02',
        '중1-일방-03',
        '중1-좌표-01',
        '중1-좌표-02',
        '중1-좌표-03',
        '중1-도형-01',
        '중1-도형-02',
        '중1-도형-03',
        '중1-작도-01',
        '중1-작도-02',
        '중1-작도-03',
        '중1-평면-01',
        '중1-평면-02',
        '중1-평면-03',
        '중1-평면-04',
        '중1-통계-04',
        '중1-통계-01',
        '중1-통계-02',
        '중1-통계-03',
        '중2-순환-01',
        '중2-순환-02',
        '중2-순환-03',
        '중2-식-01',
        '중2-식-02',
        '중2-식-03',
        '중2-부등식-01',
        '중2-부등식-02',
        '중2-부등식-03',
        '중2-연립-01',
        '중2-연립-02',
        '중2-연립-03',
        '중2-일차함수-01',
        '중2-일차함수-02',
        '중2-일차함수-03',
        '중2-함수방정식-01',
        '중2-함수방정식-02',
        '중2-함수방정식-03',
        '중2-삼각형-01',
        '중2-삼각형-02',
        '중2-삼각형-03',
        '중2-삼각형-04',
        '중2-사각형-01',
        '중2-사각형-02',
        '중2-사각형-03',
        '중2-사각형-04',
        '중2-닮음-01',
        '중2-닮음-02',
        '중2-닮음-03',
        '중2-닮음-04',
        '중2-피타고라스-01',
        '중2-피타고라스-02',
        '중2-피타고라스-03',
        '중2-피타고라스-04',
        '중2-확률-01',
        '중2-확률-02',
        '중2-확률-03',
        '중2-확률-04',
        '중3-제곱근-01',
        '중3-제곱근-02',
        '중3-제곱근-03',
        '중3-제곱근-04',
        '중3-근호계산-01',
        '중3-근호계산-02',
        '중3-근호계산-03',
        '중3-근호계산-04',
        '중3-인수분해-01',
        '중3-인수분해-02',
        '중3-인수분해-03',
        '중3-인수분해-04',
        '중3-이차방정식-01',
        '중3-이차방정식-02',
        '중3-이차방정식-03',
        '중3-이차방정식-04',
        '중3-이차함수-01',
        '중3-이차함수-02',
        '중3-이차함수-03',
        '중3-이차함수-04',
        '중3-이차관계-01',
        '중3-이차관계-02',
        '중3-이차관계-03',
        '중3-이차관계-04',
        '중3-삼각비-01',
        '중3-삼각비-02',
        '중3-삼각비-03',
        '중3-삼각비-04',
        '중3-원의성질-01',
        '중3-원의성질-02',
        '중3-원의성질-03',
        '중3-원의성질-04',
        '중3-통계-01',
        '중3-통계-02',
        '중3-통계-03',
        '중3-통계-04',
        '초1-수9-01',
        '초1-수9-02',
        '초1-수9-03',
        '초1-모양-01',
        '초1-모양-02',
        '초1-덧뺄-01',
        '초1-덧뺄-02',
        '초1-덧뺄-03',
        '초1-비교-01',
        '초1-비교-02',
        '초1-수50-01',
        '초1-수50-02',
        '초1-수50-03',
        '초1-수100-01',
        '초1-수100-02',
        '초1-수100-03',
        '초1-덧뺄-04',
        '초1-덧뺄-05',
        '초1-모양시각-01',
        '초1-모양시각-02',
        '초1-덧뺄-06',
        '초1-규칙-01',
        '초1-규칙-02',
        '초1-덧뺄-07',
        '초1-덧뺄-08',
        '초2-세자리-01',
        '초2-세자리-02',
        '초2-세자리-03',
        '초2-도형-01',
        '초2-도형-02',
        '초2-덧뺄-01',
        '초2-덧뺄-02',
        '초2-덧뺄-03',
        '초2-덧뺄-04',
        '초2-길이1-01',
        '초2-길이1-02',
        '초2-분류-01',
        '초2-분류-02',
        '초2-곱셈-01',
        '초2-곱셈-02',
        '초2-곱셈-03',
        '초2-네자리-01',
        '초2-네자리-02',
        '초2-네자리-03',
        '초2-구구-01',
        '초2-구구-02',
        '초2-구구-03',
        '초2-구구-04',
        '초2-구구-05',
        '초2-길이2-01',
        '초2-길이2-02',
        '초2-길이2-03',
        '초2-시각-01',
        '초2-시각-02',
        '초2-시각-03',
        '초2-시각-04',
        '초2-표그래프-01',
        '초2-표그래프-02',
        '초2-규칙-02',
        '초2-규칙-03',
        '초3-덧뺄-01',
        '초3-덧뺄-02',
        '초3-덧뺄-03',
        '초3-평면-01',
        '초3-평면-02',
        '초3-평면-03',
        '초3-나눗-01',
        '초3-나눗-02',
        '초3-나눗-03',
        '초3-곱셈1-01',
        '초3-곱셈1-02',
        '초3-길이시간-01',
        '초3-길이시간-02',
        '초3-길이시간-03',
        '초3-분소-01',
        '초3-분소-02',
        '초3-분소-03',
        '초3-곱셈2-01',
        '초3-곱셈2-02',
        '초3-나눗2-01',
        '초3-나눗2-02',
        '초3-나눗2-03',
        '초3-원-01',
        '초3-원-02',
        '초3-분수-01',
        '초3-분수-02',
        '초3-분수-03',
        '초3-들이무게-01',
        '초3-들이무게-02',
        '초3-그림그래프-01',
        '초4-큰수-01',
        '초4-큰수-02',
        '초4-큰수-03',
        '초4-각도-01',
        '초4-각도-02',
        '초4-곱나-01',
        '초4-곱나-02',
        '초4-이동-01',
        '초4-이동-02',
        '초4-막대-01',
        '초4-규칙-01',
        '초4-규칙-02',
        '초4-규칙-03',
        '초4-분수덧뺄-01',
        '초4-분수덧뺄-02',
        '초4-삼각형-01',
        '초4-삼각형-02',
        '초4-소수덧뺄-01',
        '초4-소수덧뺄-02',
        '초4-사각형-01',
        '초4-사각형-02',
        '초4-꺾은선-01',
        '초4-다각형-01',
        '초5-혼합-01',
        '초5-혼합-02',
        '초5-약배-01',
        '초5-약배-02',
        '초5-대응-01',
        '초5-약통-01',
        '초5-약통-02',
        '초5-분덧-01',
        '초5-분덧-02',
        '초5-넓이-01',
        '초5-넓이-02',
        '초5-넓이-03',
        '초5-어림-01',
        '초5-어림-02',
        '초5-분곱-01',
        '초5-분곱-02',
        '초5-합동-01',
        '초5-합동-02',
        '초5-소곱-01',
        '초5-소곱-02',
        '초5-직육-01',
        '초5-직육-02',
        '초5-평균-01',
        '초5-평균-02',
        '초6-분나1-01',
        '초6-분나1-02',
        '초6-각기둥-01',
        '초6-각기둥-02',
        '초6-소나1-01',
        '초6-소나1-02',
        '초6-비율-01',
        '초6-비율-02',
        '초6-그래프-01',
        '초6-부피-01',
        '초6-부피-02',
        '초6-분나2-01',
        '초6-분나2-02',
        '초6-공간-01',
        '초6-공간-02',
        '초6-소나2-01',
        '초6-소나2-02',
        '초6-비례-01',
        '초6-비례-02',
        '초6-원-01',
        '초6-원-02',
        '초6-원기둥-01',
        '초6-원기둥-02',
      ];
      for (final id in expected) {
        expect(ElemConceptOxBank.exists(id), isTrue, reason: '$id 개념 OX 은행이 등록되지 않았어요.');
      }
    });

    test('모든 은행은 30문항 이하이고 O/X 균형, 중복 없음, 금지 표기 없음을 만족한다', () {
      final badSyntax = RegExp(r'A\^c|√(?!\{)');
      final allStatements = <String>{};
      for (final id in ids) {
        final bank = ElemConceptOxBank.of(id);
        expect(bank.length, lessThanOrEqualTo(30), reason: '$id 문항 수가 30을 넘어요.');
        expect(bank.length, greaterThanOrEqualTo(24), reason: '$id 문항 수가 고등 권장 범위보다 적어요.');
        final oCount = bank.where((item) => item.answer).length;
        final xCount = bank.length - oCount;
        expect((oCount - xCount).abs(), lessThanOrEqualTo(1), reason: '$id O/X 균형이 맞지 않아요 (O $oCount · X $xCount).');
        expect(bank.map((e) => e.statement).toSet().length, bank.length, reason: '$id 안에 중복 진술이 있어요.');
        for (final item in bank) {
          expect(item.statement.trim(), isNotEmpty, reason: id);
          expect(item.reason.trim(), isNotEmpty, reason: '$id: ${item.statement}');
          expect(item.misconceptionTag.trim(), isNotEmpty, reason: '$id: ${item.statement}');
          expect(badSyntax.hasMatch(item.statement), isFalse, reason: '$id: ${item.statement}');
          expect(badSyntax.hasMatch(item.reason), isFalse, reason: '$id: ${item.reason}');
          expect(allStatements.add(item.statement), isTrue, reason: '$id 진술이 다른 소단원과 겹쳐요: ${item.statement}');
        }
      }
    });

    test('모든 은행은 O와 X 진술의 평균 길이 차이가 10자 이내이다', () {
      for (final id in ids) {
        final bank = ElemConceptOxBank.of(id);
        final o = bank.where((item) => item.answer).map((e) => e.statement.length).toList();
        final x = bank.where((item) => !item.answer).map((e) => e.statement.length).toList();
        final avgO = o.reduce((a, b) => a + b) / o.length;
        final avgX = x.reduce((a, b) => a + b) / x.length;
        expect((avgO - avgX).abs(), lessThanOrEqualTo(10), reason: '$id 문장 길이 편중 (O ${avgO.toStringAsFixed(1)} · X ${avgX.toStringAsFixed(1)}).');
      }
    });

    test('모든 은행에서 10문항을 뽑아도 O/X가 고르게 나오고 중복이 없다', () {
      for (final id in ids) {
        final bank = ElemConceptOxBank.of(id);
        final set10 = ElemConceptOx.buildSet(bank, Random(11), count: 10);
        expect(set10.length, 10, reason: id);
        expect(set10.map((p) => p.prompt).toSet().length, 10, reason: id);
        expect(set10.where((p) => p.answer == ElemProblem.oxO).length, 5, reason: id);
      }
    });
  });

  testWidgets('소단원 팝업은 개념정리 → 개념 OX 퀴즈 → 문제 유형 순으로 표시된다', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final course = ElemCourses.forGrade(11)!;
    final unit = course.units.firstWhere((u) => u.id == 'h2-seq');
    final tree = unit.trees.firstWhere((t) => t.id == '고2-수열-01');
    ElemSubunitChoice? picked;

    await tester.pumpWidget(
      elemTestApp(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              picked = await showElemSubunitPopup(
                context: context,
                unit: unit,
                tree: tree,
                store: store,
                unitDone: false,
              );
            },
            child: const Text('열기'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    final conceptFinder = find.byKey(const ValueKey('elem-open-concept-고2-수열-01'));
    final oxFinder = find.byKey(const ValueKey('elem-ox-quiz-고2-수열-01'));
    final firstStageFinder = find.byKey(ValueKey('elem-stage-${tree.stages.first.id}'));

    expect(conceptFinder, findsOneWidget);
    expect(oxFinder, findsOneWidget);
    expect(firstStageFinder, findsOneWidget);
    expect(tester.getTopLeft(conceptFinder).dy, lessThan(tester.getTopLeft(oxFinder).dy));
    expect(tester.getTopLeft(oxFinder).dy, lessThan(tester.getTopLeft(firstStageFinder).dy));

    await tester.tap(oxFinder);
    await tester.pumpAndSettle();
    expect(picked?.step, ElemSubunitStep.oxQuiz);
  });

  testWidgets('개념 OX 퀴즈 완료 시 <treeId>/ox만 저장하고 <treeId>/check는 건드리지 않는다', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final tree = ElemCourses.forGrade(11)!.treeById('고2-수열-01')!;
    final bank = ElemConceptOxBank.of('고2-수열-01');
    final two = bank.take(2).toList();

    await tester.pumpWidget(
      elemTestApp(
        ElemPracticeScreen(
          tree: ElemConceptOx.treeFor(tree, two),
          stageIndex: 0,
          store: store,
          enableSound: false,
          skipTypeGuidance: true,
          questionCount: two.length,
          problemSet: (_) => [for (final item in two) item.toProblem()],
          contentGrade: 11,
        ),
      ),
    );

    expect(find.byKey(const ValueKey('elem-ox-row')), findsOneWidget);
    for (final item in two) {
      final key = item.answer ? 'elem-ox-o' : 'elem-ox-x';
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
      final nextBtn = find.byKey(const ValueKey('elem-next'));
      if (nextBtn.evaluate().isNotEmpty) {
        await tester.tap(nextBtn);
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 2));
    }
    await tester.pumpAndSettle();

    expect(store.passed('고2-수열-01/ox'), isTrue);
    expect(store.attempted('고2-수열-01/check'), isFalse);
    expect(tester.takeException(), isNull);
  });


  for (var grade = 1; grade <= 12; grade++) {
    final label = grade <= 6 ? '초$grade' : grade <= 9 ? '중${grade - 6}' : '고${grade - 9}';
    testWidgets('$label 개념 OX: 정오답/해설 및 수동 진행, 결과 복습', (tester) async {
      await setLandscape(tester);
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      final id = ElemConceptOxBank.registeredTreeIds.firstWhere(
        (id) => id.startsWith('$label-'),
      );
      final tree = ElemCourses.forGrade(grade)!.treeById(id)!;
      final bank = ElemConceptOxBank.of(id);
      final o = bank.where((item) => item.answer).take(2).toList();
      final x = bank.where((item) => !item.answer).take(2).toList();
      final items = [o[0], x[0], o[1], x[1]];
      const selected = ['elem-ox-o', 'elem-ox-x', 'elem-ox-x', 'elem-ox-unsure'];

      await tester.pumpWidget(
        elemTestApp(
          ElemPracticeScreen(
            tree: ElemConceptOx.treeFor(tree, bank),
            stageIndex: 0,
            store: store,
            enableSound: false,
            skipTypeGuidance: true,
            questionCount: items.length,
            problemSet: (_) => [for (final item in items) item.toProblem()],
            contentGrade: grade,
          ),
        ),
      );
      await tester.pump();
      final next = find.byKey(const ValueKey('elem-next'));
      for (var i = 0; i < items.length; i++) {
        final question = find.byKey(ValueKey(grade <= 6 ? 'elem-question-$i' : 'elem-problem-pad-$i'));
        final feedback = find.byKey(ValueKey(
          i == 3 ? 'elem-feedback-unsure' : 'elem-feedback',
        ));
        expect(question, findsOneWidget);
        expect(feedback, findsNothing);
        expect(next, findsNothing);
        final answerButton = find.byKey(ValueKey(selected[i]));
        await tester.ensureVisible(answerButton);
        await tester.tap(answerButton);
        await tester.pump();
        expect(feedback, findsOneWidget);
        expect(
          tester.widget<ElemExplanationText>(
            find.descendant(of: feedback, matching: find.byType(ElemExplanationText)),
          ).text,
          items[i].reason,
        );
        expect(next, findsOneWidget);
        // Correct answers must not auto-advance before the student reads the explanation.
        await tester.pump(const Duration(seconds: 2));
        expect(question, findsOneWidget);
        expect(feedback, findsOneWidget);
        await tester.tap(next);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      final result = tester.widget<ElemGradeResultView>(find.byType(ElemGradeResultView));
      expect(result.correct, 2);
      expect(result.total, 4);
      expect(store.attempted('$id/ox'), isTrue);
      expect(store.attempted('$id/check'), isFalse);
      // The answer history remains available when immediate feedback is enabled.
      final review = find.byKey(const ValueKey('elem-advanced-review'));
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(AlertDialog), matching: find.text('문항별 정답과 풀이')), findsOneWidget);
      expect(find.text('1번 · 정답'), findsOneWidget);
      await tester.tap(find.text('1번 · 정답'));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(AlertDialog), matching: find.text('내 답: O', findRichText: true)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }


  testWidgets('응용·고난도 유형 완료 뒤 plan.ox가 있으면 끝 OX가 자동으로 이어진다', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final ladder = ElemAdvancedRegistry.forUnit('h2-limit')!;
    final step = ladder.steps.first;
    final plans = ElemAdvancedStudyCatalog.plans('h2-limit', step)!;
    expect(plans[1].ox.length, 3);

    final base = ElemCourses.forGrade(11)!.treeById(ladder.treeId)!;
    final customStep = ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '응용 테스트',
      summary: '응용 끝 OX 테스트',
      typeTitles: const ['예시 유형'],
      seconds: 60,
      gen: (_, _) => const ElemAdvancedItem(
        ElemProblem(
          prompt: '1 + 1의 값은?',
          answer: '2',
          choices: ['2', '3'],
          explanation: '2예요.',
        ),
      ),
    );
    final customPlan = ElemAdvancedTypePlan(
      const [0],
      const [],
      ox: plans[1].ox.take(2).toList(),
    );

    await tester.pumpWidget(
      elemTestApp(
        ElemAdvancedStudyScreen(
          base: base,
          step: customStep,
          plans: [customPlan],
          store: store,
          enableSound: false,
          practiceCount: 1,
          levelLabel: '응용',
          contentGrade: 11,
        ),
      ),
    );

    // 바로 문제풀기 진입
    await tester.tap(find.text('문제풀기').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-choice-0')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // 결과 화면에서 목록으로 누르면 끝 OX가 자동으로 열림
    await tester.tap(find.byKey(const ValueKey('elem-result-list')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('elem-ox-row')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
