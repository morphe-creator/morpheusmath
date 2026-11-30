import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit1.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';

void main() {
  testWidgets('통합사회2 인권 문항에 네 사람의 조건표가 표시된다', (tester) async {
    final question = socialIntegratedUnit1.practiceQuestions.firstWhere(
      (item) => item.id == 'INT2-01-R-007',
    );
    expect(question.hasSourceTable, isTrue);
    expect(question.sourceTable, hasLength(5));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SocialQuestionSourceTable(rows: question.sourceTable),
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('social-question-source-table')),
      findsOneWidget,
    );
    for (final label in ['구분', '국적', '나이', '직업', '재산', '가', '라']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('자영업'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
