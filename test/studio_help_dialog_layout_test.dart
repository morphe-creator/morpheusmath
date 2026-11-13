import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_texts.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/korean_studio_help_texts.dart';

void main() {
  const contents = <String, StudioHelpContent>{
    'en.dataStudio': EnglishStudioHelpTexts.dataStudio,
    'en.problemStudio': EnglishStudioHelpTexts.problemStudio,
    'en.passageProduction': EnglishStudioHelpTexts.passageProduction,
    'en.passageAnalysis': EnglishStudioHelpTexts.passageAnalysis,
    'ko.dataStudio': KoreanStudioHelpTexts.dataStudio,
    'ko.production': KoreanStudioHelpTexts.production,
    'ko.analysis': KoreanStudioHelpTexts.analysis,
  };

  test('영어 학습 순서는 5단계이며 요청된 순서', () {
    final titles = EnglishStudioHelpTexts.learningOrder
        .map((s) => s.title)
        .toList();
    expect(titles, [
      '지문 추출',
      '지문 분석',
      '문제 생성',
      '지문 복합문제 연습',
      '전체 지문을 선택해서 시험처럼 풀기',
    ]);
  });

  for (final size in const [Size(320, 640), Size(360, 690)]) {
    for (final entry in contents.entries) {
      testWidgets(
        '사용법 팝업 overflow 없음: ${entry.key} @ ${size.width.toInt()}px x1.4',
        (tester) async {
          tester.view.physicalSize = size * 3;
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.4)),
                child: child!,
              ),
              home: Scaffold(
                appBar: AppBar(
                  actions: [StudioHelpButton(content: entry.value)],
                ),
              ),
            ),
          );
          await tester.tap(find.byType(StudioHelpButton));
          await tester.pumpAndSettle();

          expect(find.text(entry.value.title), findsOneWidget);
          expect(find.text('확인'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 끝까지 스크롤해도 overflow 없음
          final scrollable = find.byType(Scrollable).last;
          await tester.drag(scrollable, const Offset(0, -3000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('확인'));
          await tester.pumpAndSettle();
          expect(find.text(entry.value.title), findsNothing);
        },
      );
    }
  }

  testWidgets('영어 도움말 버튼은 종류별 내용을 연다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EnglishStudioHelpButton(
            kind: EnglishStudioHelpKind.passageAnalysis,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EnglishStudioHelpButton));
    await tester.pumpAndSettle();
    expect(find.text('지문 분석 (AI) · 사용법'), findsOneWidget);
    expect(
      find.text(EnglishStudioHelpTexts.learningOrderHeading),
      findsOneWidget,
    );
    expect(find.text('지문 분석  · 지금 화면'), findsOneWidget);
  });
}
