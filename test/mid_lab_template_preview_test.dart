import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scratch_pad.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_template_preview_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'elementary_upper_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('문제 틀 4종과 개념 틀 4종이 레지스트리에 등록되어 있다', () {
    for (final key in [
      ElemPageTypes.choice,
      ElemPageTypes.choiceFigure,
      ElemPageTypes.input,
      ElemPageTypes.inputFigure,
      ElemPageTypes.intro,
      ElemPageTypes.dialogue,
      ElemPageTypes.infographic,
      ElemPageTypes.compare,
    ]) {
      expect(ElemPageRegistry.keys, contains(key), reason: key);
    }
    expect(ElemPageTypes.ofProblem(isChoice: true, hasFigure: false), ElemPageTypes.choice);
    expect(ElemPageTypes.ofProblem(isChoice: true, hasFigure: true), ElemPageTypes.choiceFigure);
    expect(ElemPageTypes.ofProblem(isChoice: false, hasFigure: false), ElemPageTypes.input);
    expect(ElemPageTypes.ofProblem(isChoice: false, hasFigure: true), ElemPageTypes.inputFigure);
  });

  testWidgets('일반 계정에는 문제 틀 미리보기 입구가 없다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(const MidLabEntryScreen(enableSound: false)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mid-lab-template-preview-entry')), findsNothing);
    expect(find.text('문제 틀 미리보기'), findsNothing);
  });

  testWidgets('개발자 계정에서만 문제 틀 미리보기가 열리고 연습장이 동작한다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.googleUserEmail: 'morpheschool@gmail.com',
    });
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(const MidLabEntryScreen(enableSound: false)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mid-lab-template-preview-entry')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mid-lab-template-preview-entry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mid-lab-template-preview')), findsOneWidget);
    expect(find.text('객관식'), findsOneWidget);
    expect(find.text('그림 객관식'), findsOneWidget);
    expect(find.text('주관식'), findsOneWidget);
    expect(find.text('그림 주관식'), findsOneWidget);
    expect(find.text('인트로'), findsOneWidget);
    expect(find.text('대화'), findsOneWidget);
    expect(find.text('인포그래픽'), findsOneWidget);
    expect(find.text('비교'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mid-lab-preview-input')));
    await tester.pumpAndSettle();
    expect(find.text('연습장'), findsWidgets);
    expect(find.byType(ElemScratchPad), findsOneWidget);
    expect(find.text('2x + 5 = 11의 해는?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-key-3')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
    await tester.pumpAndSettle();
    expect(find.textContaining('맞았어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('미리보기 목록에서 개념 인트로 틀이 열린다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(const MidLabTemplatePreviewScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mid-lab-preview-intro')));
    await tester.pumpAndSettle();
    expect(find.textContaining('사칙계산의 순서'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}