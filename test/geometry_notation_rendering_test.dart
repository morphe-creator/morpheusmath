import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_notation_tokens.dart';
import 'package:morpheusmath/features/math_training/services/docx_omml.dart';

void main() {
  testWidgets('선분·반직선·직선 토큰을 표준 기호 위젯으로 렌더링한다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BoxAwareMathText(
            text: 'SEG{AB}  RAY{CD}  LINE{EF}',
            style: TextStyle(fontSize: 24, color: Colors.black),
          ),
        ),
      ),
    );

    final notations = tester
        .widgetList<GeometryNotation>(find.byType(GeometryNotation))
        .toList();
    expect(notations, hasLength(3));
    expect(notations.map((e) => e.kind), [
      GeometryNotationKind.segment,
      GeometryNotationKind.ray,
      GeometryNotationKind.line,
    ]);
    expect(notations.map((e) => e.label), ['AB', 'CD', 'EF']);
  });

  test('M-GEO-02 개념과 문제에 세 표준 기호가 모두 들어간다', () {
    final theory = MiddleGeometryTheoryPages.pagesFor('M-GEO-02').join('\n');
    expect(theory, contains('SEG{AB}'));
    expect(theory, contains('RAY{AB}'));
    expect(theory, contains('LINE{AB}'));

    final questions = MiddleGeometryProblemGenerator()
        .generate('M-GEO-02', 48)
        .map((p) => '${p.question}\n${p.explanation}')
        .join('\n');
    expect(questions, contains('SEG{'));
    expect(questions, contains('RAY{'));
    expect(questions, contains('LINE{'));
  });

  test('내분 비 AP:PB 와 선분 AB를 표준 기호 토큰으로 바꾼다', () {
    final n = GeometryNotationTokens.normalize;
    expect(n('AP:PB = 1:2'), contains('SEG{AP}'));
    expect(n('AP:PB = 1:2'), contains('SEG{PB}'));
    expect(n('선분 AB의 길이'), contains('SEG{AB}'));
    expect(n('반직선 AB'), contains('RAY{AB}'));
    expect(n('직선 AB'), contains('LINE{AB}'));
    expect(n('AM = MB = AB/2'), contains('SEG{AM}'));
    expect(n('AM = MB = AB/2'), contains('SEG{MB}'));
    expect(n('AM = MB = AB/2'), contains('SEG{AB}'));
    expect(n('m:n'), equals('m:n'));
    expect(n('SEG{AB} = SEG{BA}'), equals('SEG{AB} = SEG{BA}'));
  });

  testWidgets('AP:PB 를 선분 기호 위젯으로 그린다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BoxAwareMathText(
            text: 'AP:PB = m:n',
            style: TextStyle(fontSize: 24, color: Colors.black),
          ),
        ),
      ),
    );
    final notations = tester
        .widgetList<GeometryNotation>(find.byType(GeometryNotation))
        .toList();
    expect(notations.map((e) => e.label), ['AP', 'PB']);
    expect(
      notations.every((e) => e.kind == GeometryNotationKind.segment),
      isTrue,
    );
  });

  test('Word 내보내기에서 선분은 위쪽 바로 들어간다', () {
    final xml = DocxOmml.paragraph('AP:PB = 1:2');
    expect(xml.contains('<m:bar>'), isTrue);
    expect(xml.contains('<m:t xml:space="preserve">AP</m:t>'), isTrue);
    expect(xml.contains('<m:t xml:space="preserve">PB</m:t>'), isTrue);
  });
}
