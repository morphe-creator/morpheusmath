import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_responsive_button.dart';

/// 문제데이터 생산소 「AI 지문 추출」 + [⭐ 1] 버튼이 폰 폭·큰 글씨에서도 넘치지 않는지.
void main() {
  Future<void> pumpAt(
    WidgetTester tester, {
    required double width,
    required double textScale,
  }) async {
    tester.view.physicalSize = Size(width, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 6.0;
                    final itemWidth = (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        SizedBox(
                          width: itemWidth,
                          child: EnglishResponsiveCompactButton(
                            onPressed: () {},
                            label: '이어\n붙이기',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EnglishResponsiveCompactButton(
                            onPressed: () {},
                            label: 'AI 지문 추출',
                            footer: const EnglishStarCostLabel(
                              cost: StarEconomy.passageAiExtract,
                            ),
                            foregroundColor: Colors.greenAccent,
                            borderColor: Colors.greenAccent,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 360.0]) {
    for (final scale in [1.0, 1.4]) {
      testWidgets('AI 지문 추출 버튼 ${width.toInt()}px · 글자 $scale배 — 넘침 없음', (
        tester,
      ) async {
        await pumpAt(tester, width: width, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(find.text('AI 지문 추출'), findsOneWidget);
        expect(find.text('${StarEconomy.passageAiExtract}'), findsOneWidget);
        final star = tester.widget<Icon>(find.byIcon(Icons.star_rounded));
        expect(star.color, StarKind.yellow.color);
        expect(find.textContaining('노랑별'), findsNothing);
      });
    }
  }
}
