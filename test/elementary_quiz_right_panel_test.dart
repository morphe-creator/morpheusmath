import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_right_chalkboard_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/scratch_pad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  Widget app({Widget? picture, bool hideAnswerInputTabs = false}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(
          width: 700,
          height: 400,
          child: QuizRightChalkboardPanel(
            problemIndex: 0,
            scratchPadKey: GlobalKey<ScratchPadState>(),
            value: '',
            onChanged: (_) {},
            graphChild: picture,
            hideAnswerInputTabs: hideAnswerInputTabs,
            elementaryOperationMode: true,
            graphIsDiagram: true,
          ),
        ),
      ),
    );
  }

  testWidgets('그림이 없으면 초등 풀이 필기판을 바로 표시한다', (tester) async {
    await tester.pumpWidget(app());

    expect(find.byType(ScratchPad).hitTestable(), findsOneWidget);
    expect(find.text('그림'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('그림이 있으면 그림과 필기판 탭을 전환한다', (tester) async {
    await tester.pumpWidget(
      app(
        hideAnswerInputTabs: true,
        picture: const ColoredBox(
          color: Colors.blue,
          child: Center(child: Text('문제 그림')),
        ),
      ),
    );

    expect(find.text('그림'), findsOneWidget);
    expect(find.text('필기판'), findsOneWidget);
    expect(find.text('문제 그림').hitTestable(), findsOneWidget);

    await tester.tap(find.text('필기판'));
    await tester.pumpAndSettle();

    expect(find.byType(ScratchPad).hitTestable(), findsOneWidget);
    expect(find.text('문제 그림').hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
