import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_keypad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  const sizes = <Size>[
    Size(360, 640),
    Size(360, 740),
    // 작은 폰에서 문제|입력 1:1 분할된 오른쪽 칸에 가까운 크기
    Size(180, 520),
    Size(360, 200),
    // 가로·태블릿
    Size(640, 360),
    Size(1024, 768),
  ];

  Widget confirm() => const AnswerConfirmButton(
        enabled: true,
        compact: true,
        label: '정답 확인',
      );

  Future<void> pumpAt(
    WidgetTester tester, {
    required Size size,
    required Widget child,
  }) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(size);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Scaffold(
          backgroundColor: Colors.black,
          body: SizedBox(
            width: size.width,
            height: size.height,
            child: child,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  group('특수해 버튼이 있는 필기 입력 영역 오버플로 없음', () {
    for (final size in sizes) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()} 필기', (
        tester,
      ) async {
        await pumpAt(
          tester,
          size: size,
          child: HandwritingAnswerSurface(
            problemKey: 0,
            enabled: true,
            onRecognized: (_) {},
            showSpecialSolutionKeys: true,
            specialAnswerValue: '',
            onSpecialSolution: (_) {},
            trailingActions: confirm(),
          ),
        );
        expect(find.text('해 없음'), findsOneWidget);
        expect(find.text('무수히 많음'), findsOneWidget);
        expect(find.text('정답 확인'), findsOneWidget);
      });
    }
  });

  group('특수해 버튼이 있는 키패드 입력 영역 오버플로 없음', () {
    for (final size in sizes) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()} 키패드', (
        tester,
      ) async {
        await pumpAt(
          tester,
          size: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: AnswerKeypad(
                  value: '',
                  onChanged: (_) {},
                  showValueDisplay: false,
                  showSpecialSolutionKeys: true,
                  maxHeight: size.height,
                ),
              ),
              Positioned(right: 0, bottom: 0, child: confirm()),
            ],
          ),
        );
        expect(find.text('해 없음'), findsOneWidget);
        expect(find.text('무수히 많음'), findsOneWidget);
        expect(find.text('정답 확인'), findsOneWidget);
      });
    }
  });
}
