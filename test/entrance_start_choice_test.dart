import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_start_choice.dart';

void main() {
  testWidgets('첫 시작 선택에서 진단평가 보고 시작하기를 고를 수 있다', (tester) async {
    EntranceStartChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              choice = await showEntranceStartChoiceDialog(context);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('entrance-start-choice-dialog')),
      findsOneWidget,
    );
    expect(find.text('어떻게 시작할까요?'), findsOneWidget);
    expect(find.text('진단평가 보고 시작하기'), findsOneWidget);
    expect(find.text('먼저 둘러보기'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('entrance-start-choice-take-exam')),
    );
    await tester.pumpAndSettle();

    expect(choice, EntranceStartChoice.takeExam);
    expect(
      find.byKey(const ValueKey('entrance-start-choice-dialog')),
      findsNothing,
    );
  });

  testWidgets('첫 시작 선택에서 먼저 둘러보기를 고르면 창이 닫힌다', (tester) async {
    EntranceStartChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              choice = await showEntranceStartChoiceDialog(context);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('entrance-start-choice-browse')));
    await tester.pumpAndSettle();

    expect(choice, EntranceStartChoice.browse);
    expect(
      find.byKey(const ValueKey('entrance-start-choice-dialog')),
      findsNothing,
    );
  });
}
