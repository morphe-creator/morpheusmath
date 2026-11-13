import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/presentation/widgets/practical_exam_count_dialog.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  testWidgets('실전 시험 문제 수 다이얼로그가 표시되고 시작 시 값을 반환', (tester) async {
    int? result;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showPracticalExamCountDialog(
                      context: context,
                      passageCount: 1,
                      maxPossible: 3,
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('3'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    await tester.pumpAndSettle();

    expect(result, 3);
  });
}