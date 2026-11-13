import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/presentation/korean_data_production_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('비문학 지문 데이터는 영어와 같은 하단 버튼이고 AI 축출은 입력칸 위 오른쪽이다', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: KoreanDataProductionScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('지문 저장'), findsOneWidget);
    expect(find.text('OCR\n지문찍기'), findsOneWidget);
    expect(find.text('이어\n붙이기'), findsOneWidget);
    expect(find.text('AI\n지문축출'), findsOneWidget);
    expect(find.text('사진 OCR'), findsNothing);
    expect(find.text('카메라 OCR'), findsNothing);
    expect(find.text('사진 여러 장 AI 추출'), findsNothing);

    final saveDy = tester.getCenter(find.text('지문 저장')).dy;
    final ocrDy = tester.getCenter(find.text('OCR\n지문찍기')).dy;
    final appendDy = tester.getCenter(find.text('이어\n붙이기')).dy;
    final aiDy = tester.getCenter(find.text('AI\n지문축출')).dy;
    final contentField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText?.contains('비문학 지문') == true,
    );
    expect(contentField, findsOneWidget);
    final fieldTop = tester.getTopLeft(contentField).dy;
    final fieldRight = tester.getTopRight(contentField).dx;
    final aiRight = tester.getTopRight(find.text('AI\n지문축출')).dx;

    expect(saveDy, closeTo(ocrDy, 24));
    expect(ocrDy, closeTo(appendDy, 24));
    expect(aiDy, lessThan(saveDy));
    expect(aiDy, lessThan(fieldTop + 8));
    expect(aiRight, greaterThan(fieldRight - 140));

    await tester.tap(find.text('AI\n지문축출'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('카메라 촬영'), findsWidgets);
    expect(find.text('갤러리 선택'), findsOneWidget);
    expect(find.text('사진 여러 장'), findsOneWidget);
  });
}
