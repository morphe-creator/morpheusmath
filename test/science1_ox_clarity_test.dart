import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science1_assessment_txt.dart';
import 'package:morpheusmath/features/science/integration/generated/revised_high_science_bank.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

void main() {
  final banks = parseScience1AssessmentBanks(
    File(science1AssessmentAsset).readAsStringSync(),
  );

  test('통합과학1 TXT OX 266문항의 ID, 해설, 정답 구절을 확인한다', () {
    expect(banks, hasLength(22));
    final all = banks.values.expand((b) => b.ox).toList();
    expect(all, hasLength(266));
    expect(all.map((q) => q.id).toSet(), hasLength(266));
    for (final unit in banks.values) {
      expect(unit.ox.where((q) => q.isTrue).length, greaterThanOrEqualTo(5));
      expect(unit.ox.where((q) => !q.isTrue).length, greaterThanOrEqualTo(5));
    }
    for (final q in all) {
      expect(q.explanation.trim(), isNotEmpty, reason: q.id);
      if (q.isTrue) continue;
      expect(q.correction?.trim(), isNotEmpty, reason: q.id);
      expect(q.clauses[q.falseClause!], isNot(q.correction), reason: q.id);
      expect(q.sentences, hasLength(3), reason: q.id);
      expect(q.falseSentence, q.falseClause, reason: q.id);
      if (q.statementContext != null) {
        expect(q.canChooseSentence, isTrue, reason: q.id);
        expect(q.falseSentence, q.falseClause, reason: q.id);
      }
    }
  });

  for (final (ordinal, contextPart, keyPart) in [
    (9, '1.2 m', '120 cm'),
    (12, '950 nm', '900 nm'),
  ]) {
    final id = 'SCI1-01-OX-$ordinal';
    final q = banks['SCI1-01']!.ox.singleWhere((q) => q.id == id);
    test('$id: 상황, 정답, 공유 은행이 일치한다', () {
      expect(q.statementContext, contains(contextPart));
      expect(q.partChoices, hasLength(3));
      expect(q.falseSentence, 1);
      expect(q.explanation, contains(keyPart));
      final shared = revisedHighScienceUnits['SCI1-01']!.items.singleWhere(
        (item) => item.id == id,
      );
      expect(shared.question, q.promptWithContext.replaceAll('\n', ' '));
      expect(shared.correctIndex, 1);
      expect(shared.why, q.explanation);
    });

    testWidgets('$id: 상황은 번호 없이 표시되고 두 번째 문장만 오답이다', (t) async {
      await t.binding.setSurfaceSize(const Size(1180, 760));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MaterialApp(
          home: AssessmentScreen(
            unit: '시간과 공간의 규모',
            mode: AssessmentMode.ox,
            items: [q],
          ),
        ),
      );
      await t.pumpAndSettle();
      final context = find.byKey(
        const ValueKey('assessment-statement-context'),
      );
      expect(t.widget<Text>(context).data, q.statementContext);
      expect(find.text('1. ${q.statementContext}'), findsNothing);
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key));
        await Scrollable.ensureVisible(t.element(target), alignment: .4);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap('assessment-choice-1');
      await tap('assessment-choice-1');
      expect(find.byKey(const ValueKey('assessment-sentence-3')), findsNothing);
      await tap('assessment-sentence-1');
      await tap('assessment-sentence-1');
      await tap('assessment-tab-explain');
      expect(find.text(q.explanation), findsOneWidget);
      expect(find.text('정답이에요 ✓'), findsOneWidget);
      final next = t.widget<FilledButton>(
        find.byKey(const ValueKey('assessment-next')),
      );
      expect(next.onPressed, isNotNull);
      expect(t.takeException(), isNull);
    });
  }
}
