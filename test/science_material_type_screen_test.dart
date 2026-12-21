import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_material_type_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'high_int_science_test_utils.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_worksheet.dart';

void main() {
  for (final id in scienceMaterialTypeUnits) {
    testWidgets('$id 실제 자료: 안내 → OX → 새 자료 분석', (t) async {
      t.view.physicalSize = const Size(360, 620);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final lesson = (await t.runAsync(
        () => loadMaterialTypeLesson(rootBundle, id),
      ))!;

      final isWeb = id == 'SCI2-11';
      expect(lesson.types.length, isWeb ? 5 : 2);
      expect(lesson.types.first.guide, hasLength(isWeb ? 3 : 3));
      expect(
        lesson.types.first.ox.where((q) => q.answer),
        hasLength(isWeb ? 2 : 3),
      );
      expect(
        lesson.types.every(
          (group) => lesson.finalSource.title != group.source.title,
        ),
        !isWeb,
      );
      expect(lesson.types.first.source.trend, !isWeb);
      expect(lesson.types.first.source.foodWeb, isWeb);
      await t.pumpWidget(
        MaterialApp(home: ScienceMaterialTypeScreen(lesson: lesson)),
      );
      Future<void> tap(String label) async {
        final target = find.text(label);
        expect(target, findsOneWidget);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      for (final (type, group) in lesson.types.indexed) {
        expect(
          find.textContaining('유형 분석 ${type + 1} / ${lesson.types.length}'),
          findsOneWidget,
        );
        expect(find.text('호롱이와 자료 읽기'), findsOneWidget);
        await tap('자료 OX 시작');
        expect(
          find.textContaining(
            '유형 분석 ${type + 1} / ${lesson.types.length} · OX',
          ),
          findsOneWidget,
        );
        expect(find.text('최종 시험 문제'), findsNothing);
        for (var i = 0; i < group.ox.length; i++) {
          expect(find.text(group.source.title), findsOneWidget);
          await tap(group.ox[i].answer ? 'O · 맞다' : 'X · 아니다');
          expect(find.text('호롱이의 근거 설명'), findsOneWidget);
          expect(find.textContaining(group.ox[i].reason), findsOneWidget);
          await tap(
            i + 1 < group.ox.length
                ? '다음 OX'
                : type + 1 < lesson.types.length
                ? '다음 유형 분석'
                : '마지막 자료 분석',
          );
        }
      }
      expect(find.text(lesson.finalSource.title), findsOneWidget);
      await tap('${lesson.correct + 1}. ${lesson.options[lesson.correct]}');
      expect(find.textContaining(lesson.explanation), findsOneWidget);
      final count = lesson.types.fold<int>(
        0,
        (n, group) => n + group.ox.length,
      );
      expect(find.text('자료 OX $count / $count'), findsOneWidget);
      if (isWeb) {
        await tap('다음 보기 묶음');
        expect(find.text('보기 묶음 2 / 6'), findsOneWidget);
        expect(lesson.rounds.length, 6);
        final visited = lesson.rounds
            .expand((r) => r.types)
            .expand((g) => g.ox)
            .map((q) => q.text)
            .toSet();
        expect(visited, hasLength(120));
        expect(visited, contains('이 생태계에는 분해자가 존재하지 않는다.'));
        expect(visited, contains('(나)에서 뱀은 항상 2차 소비자이다.'));
        expect(visited, contains('(나)에서 풀은 뱀의 간접 먹이이다.'));
        expect(find.text(lesson.types.first.source.title), findsOneWidget);
        return;
      }
      await tap('자료부터 다시 보기');
      expect(find.text(lesson.types.first.source.title), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('통합과학2 교실에서 실전문제 오른쪽의 자료 유형을 연다', (t) async {
    final env = await HighIntSciTestEnv.create({
      StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      HighIntSciKeys.concept(integratedSciencePassUnitOf('SCI2-11')!): true,
    });
    addTearDown(() => resetView(t));
    await t.runAsync(() async {
      await env.pump(
        t,
        const ScienceTxtClassroom(grade: 2, fixedGrade: true),
        size: const Size(1200, 760),
      );
      for (
        var i = 0;
        i < 50 &&
            find.byKey(const ValueKey('science-txt-list-2')).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await t.pump();
      }
    });
    await t.pumpAndSettle();
    final stage = find.byKey(
      const ValueKey('science2-map-SCI2-11-material-types'),
    );
    final practice = find.byKey(
      const ValueKey('science2-map-SCI2-11-practice2'),
    );
    for (var i = 0; i < 18 && stage.evaluate().isEmpty; i++) {
      await t.dragFrom(const Offset(110, 520), const Offset(0, -200));
      await t.pumpAndSettle();
    }
    expect(stage, findsOneWidget);
    final node = find.ancestor(
      of: stage,
      matching: find.byType(ElemSubunitNode),
    );
    expect(
      t.widget<ElemSubunitNode>(node).circleAccent,
      const Color(0xffad2938),
    );
    expect(t.widget<ElemSubunitNode>(node).statusText, '개발 검수 중');
    expect(t.getCenter(stage).dx, greaterThan(t.getCenter(practice).dx));
    await t.ensureVisible(stage);
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(stage);
      for (
        var i = 0;
        i < 50 && find.byType(ScienceMaterialTypeScreen).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await t.pump();
      }
    });
    await t.pumpAndSettle();

    expect(find.byType(ScienceMaterialTypeScreen), findsOneWidget);
    final start = find.text('자료 OX 시작');
    await t.ensureVisible(start);
    await t.tap(start);
    await t.pumpAndSettle();
    final q = find.text('자료 OX 1 / 4');
    final hint = find.text('근거 해석은 O 또는 X를 고른 뒤에 열려요.');
    expect(t.getCenter(q).dx, lessThan(t.getCenter(hint).dx));
    await t.tap(find.text('O · 맞다'));
    await t.pumpAndSettle();
    final next = find.text('다음 OX');
    expect(t.getCenter(q).dx, lessThan(t.getCenter(next).dx));

    expect(t.takeException(), isNull);
  });

  testWidgets('일반 학생에게는 승인 전 자료 노드가 없다', (t) async {
    final env = await HighIntSciTestEnv.create();
    addTearDown(() => resetView(t));
    await t.runAsync(() async {
      await env.pump(
        t,
        const ScienceTxtClassroom(grade: 2, fixedGrade: true),
        size: const Size(1200, 760),
      );
      for (
        var i = 0;
        i < 50 &&
            find.byKey(const ValueKey('science-txt-list-2')).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await t.pump();
      }
    });
    await t.pumpAndSettle();
    final stage = find.byKey(
      const ValueKey('science2-map-SCI2-11-material-types'),
    );
    final practice = find.byKey(
      const ValueKey('science2-map-SCI2-11-practice2'),
    );
    for (var i = 0; i < 18 && practice.evaluate().isEmpty; i++) {
      await t.dragFrom(const Offset(110, 520), const Offset(0, -200));
      await t.pumpAndSettle();
    }
    expect(practice, findsOneWidget);
    expect(stage, findsNothing);
    expect(find.text('개발 검수 중'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
