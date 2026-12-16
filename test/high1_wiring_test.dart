// 고1(grade 10) 새 학습소가 앱의 공용 연결 지점에서 끊기지 않는지(2026-12-02 점검).
//
// 단원 수 · 문항 수는 따로 검증하므로(high1_*_lab_test) 여기서는 「연결」만 본다.
// - 코스 조회 · 학교급 · 라벨
// - 숙제/오답노트 이름표 찾기(ElemHomework.locate/treeOf) · 선행 단원표 · 보상 학년 판정
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';

void main() {
  final course = ElemCourses.forGrade(10)!;

  test('고1은 코스 · 학교급 · 라벨이 고등으로 연결된다', () {
    expect(course.grade, 10);
    expect(ElemCourses.highGrades, contains(10));
    expect(ElemLabBand.of(10), ElemLabBand.high);
    expect(elemGradeLabel(10), '고1');
    expect(elemCourseTitle(10), '고1 수학');
    expect(course.unitsForTerm(2), isNotEmpty);
    expect(course.unitsForTerm(1).map((unit) => unit.id), contains('h1-remainder'));
  });

  test('고1 모든 소단원이 오답노트 · 숙제 찾기 · 선행표 · 보상 학년에서 고1로 읽힌다', () {
    var trees = 0;
    for (final unit in course.units) {
      expect(ElemPrereqMap.unitById(unit.id)?.grade, 10, reason: unit.id);
      for (final tree in unit.allTrees) {
        trees++;
        final at = ElemHomework.locate(tree.id);
        expect(at, isNotNull, reason: tree.id);
        expect(at!.grade, 10, reason: tree.id);
        expect(ElemPrereqMap.unitOfTree(tree.id)?.unit.grade, 10, reason: tree.id);
        expect(GradeRewardPolicy.contentGradeOfId(tree.id), 10, reason: tree.id);
        for (final stage in tree.stages) {
          expect(ElemHomework.treeOf(ElemHomework.stageIdOf(tree.id))?.id, isNotNull);
          expect(GradeRewardPolicy.contentGradeOfId(stage.id), 10, reason: stage.id);
        }
      }
    }
    expect(trees, greaterThan(0));
  });

  test('보상 판정: 고1 콘텐츠는 고1 이하 학생에게 보상 가능, 고2 학생에겐 복습 전용', () {
    expect(isEligibleForGradeReward(10, 10), isTrue);
    expect(isEligibleForGradeReward(10, 9), isTrue);
    expect(isEligibleForGradeReward(10, 11), isFalse);
  });

  test('고1 · 고2 · 고3 과정이 모두 열려 있다', () {
    expect(ElemCourses.forGrade(10), isNotNull);
    expect(ElemCourses.forGrade(11), isNotNull);
    expect(ElemCourses.highGrades, [10, 11, 12]);
    expect(ElemCourses.forGrade(12), isNotNull);
  });

  testWidgets('고1은 비관리자(일반 계정)에서도 중고등 학습소에서 바로 열린다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(920, 414);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = ElemProgressStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MidLabEntryScreen(enableSound: false, store: store),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final h1 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-1')));
    expect(h1.ready, isTrue);
    expect(h1.onPressed, isNotNull);
    expect(h1.badge, isNot(anyOf('준비중', '개발자 오픈')));
    expect(find.text('개발자 오픈'), findsNothing);

    final h2 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-2')));
    final h3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-3')));
    // 고2는 「함수의 극한과 연속」부터 열려 있고, 고3(확률과 통계)도 열려 있다.
    expect(h2.ready, isTrue);
    expect(h2.onPressed, isNotNull);
    expect(h2.badge, isNot(anyOf('준비중', '개발자 오픈')));
    expect(h3.ready, isTrue);
    expect(h3.badge, isNot('준비중'));

    await tester.tap(find.byKey(const ValueKey('high-lab-grade-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCourseScreen), findsOneWidget);
    expect(find.textContaining('고1 수학'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
