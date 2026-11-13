import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_control_bar.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  testWidgets('인식과 지우기는 정답 입력 바로 왼쪽에 배치된다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 180));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: AnswerInkControlBar(
                recognizing: false,
                hasInk: true,
                enabled: true,
                onRecognize: () {},
                onClear: () {},
                packWithTrailing: true,
                trailing: const SizedBox(
                  key: Key('answer-input'),
                  width: 82,
                  height: 36,
                  child: Center(child: Text('정답 입력')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final recognize = tester.getRect(
      find.ancestor(
        of: find.byIcon(Icons.text_fields),
        matching: find.byType(OutlinedButton),
      ),
    );
    final clear = tester.getRect(
      find.ancestor(
        of: find.byIcon(Icons.delete_outline),
        matching: find.byType(OutlinedButton),
      ),
    );
    final answerInput = tester.getRect(find.byKey(const Key('answer-input')));

    expect(recognize.right, lessThan(clear.left));
    expect(clear.right, lessThan(answerInput.left));
    expect(answerInput.left - clear.right, lessThan(16));
    expect(tester.takeException(), isNull);
  });
}
