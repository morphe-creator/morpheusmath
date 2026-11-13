import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';

void main() {
  testWidgets('원격 WebP 캐시가 없으면 설명과 그림 받기 버튼을 보여 준다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ScienceFigureViewer(
            figure: ScienceFigure(
              asset: '',
              remotePath: 'science/middle1/infographics/FG-INQ-01.webp',
              placeholder: '탐구 순서 그림',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('탐구 순서 그림'), findsOneWidget);
    expect(find.text('그림 받기'), findsOneWidget);
  });
}
