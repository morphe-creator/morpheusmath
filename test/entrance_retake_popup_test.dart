import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_select_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  testWidgets('고3은 범위 선택과 확인 뒤에만 지불하고 그 시험지를 저장한다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: LearnerGradeChoice.h3.id,
      StorageKeys.blueStars: 5,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: EntranceSubjectSelectScreen()),
      ),
    );
    final math = find.text(EntranceSubject.math.labelKo);
    final probability = find.byKey(
      const ValueKey('entrance-math-subject-probability'),
    );
    final confirm = find.text('파란별 5개로 시작');
    await tester.tap(math);
    await tester.pumpAndSettle();
    expect(probability, findsOneWidget);
    expect(confirm, findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 5);
    await tester.tap(probability);
    await tester.pumpAndSettle();
    expect(find.text('확률과 통계 진단평가'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(prefs.getInt(StorageKeys.blueStars), 5);
    expect(
      container
          .read(entranceExamControllerProvider)
          .statusOf(EntranceSubject.math)
          .kind,
      EntranceStatusKind.notStarted,
    );
    await tester.tap(math);
    await tester.pumpAndSettle();
    await tester.tap(probability);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(find.byKey(const ValueKey('entrance-newlab-quiz')), findsOneWidget);

    final restarted = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(restarted.dispose);
    final progress = restarted
        .read(entranceExamControllerProvider)
        .statusOf(EntranceSubject.math)
        .progress!;
    expect(progress.sessionItems.length, greaterThanOrEqualTo(10));
    expect(progress.nextIndex, 0);
    for (final raw in progress.sessionItems) {
      final item = EntranceMathSessionItem.fromJson(raw)!;
      expect(entranceNewLabProblemOf(item), isNotNull);
      expect(
        entranceHighMathSubjectOfLevel(item.levelId),
        ElemHighSubject.probability,
      );
    }
  });

  testWidgets(
    'dark-theme retake picker and confirmation remain readable and cancel safely',
    (tester) async {
      tester.view.physicalSize = const Size(760, 380);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.learnerSchoolGrade: LearnerGradeChoice.m2.id,
        StorageKeys.blueStars: 4,
        StorageKeys.entranceExamRetakeUsedV1: '["korean"]',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final exam = container.read(entranceExamControllerProvider.notifier);
      await exam.complete(
        EntranceSubject.math,
        EntranceSubjectResult(
          score: 70,
          verdict: EntranceVerdict.onLevel,
          areas: const [],
          startStep: const EntranceStartStep(grade: LearnerGradeChoice.m2),
          completedAt: DateTime(2026, 12, 18),
        ),
      );
      await exam.complete(
        EntranceSubject.korean,
        EntranceSubjectResult(
          score: 70,
          verdict: EntranceVerdict.onLevel,
          areas: const [],
          startStep: const EntranceStartStep(grade: LearnerGradeChoice.m2),
          completedAt: DateTime(2026, 12, 18),
        ),
      );
      await exam.saveProgress(EntranceSubject.english, nextIndex: 1);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData.dark(useMaterial3: true),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push(EntranceSubjectSelectScreen.route()),
                  child: const Text('열기'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      expect(find.text('나중에'), findsNothing);
      final entry = find.byKey(const ValueKey('entrance-retake-entry'));
      expect(entry, findsOneWidget);
      expect(
        tester.getCenter(entry).dy,
        closeTo(tester.getCenter(find.byType(BackButton)).dy, 4),
      );
      await tester.tap(entry);
      await tester.pumpAndSettle();
      final dialog = find.byKey(const ValueKey('entrance-retake-notebook'));
      final panel = tester.widget<AlertDialog>(dialog);
      final paper = panel.backgroundColor!;
      expect(_contrast(panel.titleTextStyle!.color!, paper), greaterThan(4.5));
      expect(
        _contrast(panel.contentTextStyle!.color!, paper),
        greaterThan(4.5),
      );

      final tile = find.descendant(
        of: dialog,
        matching: find.widgetWithText(ListTile, EntranceSubject.math.labelKo),
      );
      final usedTile = find.descendant(
        of: dialog,
        matching: find.widgetWithText(ListTile, '다시 보기 사용함'),
      );
      expect(tester.widget<ListTile>(usedTile).onTap, isNull);
      expect(find.text('진단 중 · 초기화 가능'), findsOneWidget);
      final label = tester.widget<ListTile>(tile).title! as Text;
      expect(_contrast(label.style!.color!, Colors.white), greaterThan(4.5));

      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(FilledButton, '초기화');
      final style = tester.widget<FilledButton>(confirm).style!;
      expect(
        _contrast(
          style.foregroundColor!.resolve({})!,
          style.backgroundColor!.resolve({})!,
        ),
        greaterThan(4.5),
      );
      expect(find.textContaining('이 과목의 답안 또는 결과만 지워요.'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(entranceExamControllerProvider)
            .statusOf(EntranceSubject.math)
            .isCompleted,
        isTrue,
      );
      expect(
        tester.getCenter(entry).dx,
        greaterThan(tester.getCenter(find.byType(BackButton)).dx),
      );
      await tester.tap(entry);
      await tester.pumpAndSettle();
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      final afterReset = container.read(entranceExamControllerProvider);
      expect(
        afterReset.statusOf(EntranceSubject.math).kind,
        EntranceStatusKind.notStarted,
      );
      expect(afterReset.statusOf(EntranceSubject.korean).isCompleted, isTrue);
      expect(afterReset.resumeIndexOf(EntranceSubject.english), 1);
      expect(prefs.getInt(StorageKeys.blueStars), 4);
      await tester.tap(find.text(EntranceSubject.math.labelKo));
      await tester.pumpAndSettle();
      expect(find.text('파란별 5개를 써서 진단평가를 진행할까요?'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(prefs.getInt(StorageKeys.blueStars), 4);
      await tester.tap(find.text(EntranceSubject.math.labelKo));
      await tester.pumpAndSettle();
      await tester.tap(find.text('파란별 5개로 시작'));
      await tester.pumpAndSettle();
      expect(find.text('진단평가에는 파란별 5개가 필요해요.'), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 4);
      expect(
        container
            .read(entranceExamControllerProvider)
            .statusOf(EntranceSubject.math)
            .kind,
        EntranceStatusKind.notStarted,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
