import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/presentation/history_stage_result.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpResult(
    WidgetTester tester, {
    required Size size,
    required String grade,
    required int stars,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistoryStageResult(
            title: '연습 · 개항',
            correct: 4,
            total: 6,
            grade: grade,
            stars: stars,
            hasNextUnit: true,
            nextUnitLabel: '다음 개념',
            onNextUnit: () {},
            onBackToList: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('짧은 화면에서도 버튼은 결과창 오른쪽 안에 있다', (tester) async {
    await pumpResult(
      tester,
      size: const Size(400, 280),
      grade: 'B',
      stars: 1,
    );

    expect(find.text('문제 수'), findsOneWidget);
    expect(find.text('정답'), findsOneWidget);
    expect(find.text('오답'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    final frame = tester.getRect(find.byType(ChalkboardFrame));
    final next = tester.getRect(find.text('다음 개념'));
    final list = tester.getRect(find.text('목록으로'));
    final grade = tester.getRect(find.byKey(const ValueKey('history-result-grade-B')));

    expect(next.right, lessThanOrEqualTo(frame.right));
    expect(next.bottom, lessThanOrEqualTo(frame.bottom));
    expect(list.right, lessThanOrEqualTo(frame.right));
    expect(list.bottom, lessThanOrEqualTo(frame.bottom));
    expect(next.left, greaterThanOrEqualTo(frame.left));
    expect(next.center.dx, greaterThan(frame.center.dx));
    expect(next.center.dx, greaterThan(grade.center.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('받은 등급만 커지고 나머지는 작게 남는다', (tester) async {
    await pumpResult(
      tester,
      size: const Size(800, 420),
      grade: 'A',
      stars: 2,
    );

    final earned = tester
        .widget<Text>(find.byKey(const ValueKey('history-result-grade-A')))
        .style!
        .fontSize;
    final quiet = tester
        .widget<Text>(find.byKey(const ValueKey('history-result-grade-C')))
        .style!
        .fontSize;
    expect(earned, greaterThan(quiet!));
    expect(find.text('별 2개'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('태블릿에서도 등급이 창에 맞게 커지고 버튼은 오른쪽 아래에 남는다', (tester) async {
    await pumpResult(
      tester,
      size: const Size(400, 280),
      grade: 'B',
      stars: 1,
    );
    final phoneFrame = tester.getRect(find.byType(ChalkboardFrame));
    final phoneGrades = tester.getRect(
      find.byKey(const ValueKey('history-result-grades')),
    );

    Future<void> expectFilled(Size size) async {
      await pumpResult(tester, size: size, grade: 'B', stars: 1);
      final frame = tester.getRect(find.byType(ChalkboardFrame));
      final grades = tester.getRect(
        find.byKey(const ValueKey('history-result-grades')),
      );
      final next = tester.getRect(find.text('다음 개념'));
      final list = tester.getRect(find.text('목록으로'));
      final phoneRatio = phoneGrades.width / phoneFrame.width;
      final ratio = grades.width / frame.width;

      expect(ratio, greaterThan(0.22));
      expect((ratio - phoneRatio).abs(), lessThan(0.12));
      expect(grades.height, greaterThan(phoneGrades.height * 1.6));
      expect(grades.center.dx, lessThan(frame.center.dx));
      expect(next.right, lessThanOrEqualTo(frame.right));
      expect(next.bottom, lessThanOrEqualTo(frame.bottom));
      expect(list.right, lessThanOrEqualTo(frame.right));
      expect(list.bottom, lessThanOrEqualTo(frame.bottom));
      expect(next.left, greaterThanOrEqualTo(frame.left));
      expect(next.center.dx, greaterThan(frame.center.dx));
      expect(next.center.dx, greaterThan(grades.center.dx));
      expect(frame.bottom - next.bottom, lessThan(frame.height * 0.22));
      expect(tester.takeException(), isNull);
    }

    await expectFilled(const Size(1280, 800));
    await expectFilled(const Size(1024, 768));
  });
}
