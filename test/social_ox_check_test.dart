import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_ox_bank.dart';
import 'package:morpheusmath/features/social/presentation/social_ox_check_screen.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SocialOxBank bank;
  setUp(
    () =>
        bank = SocialOxBank.parse(File(socialOxPilotAsset).readAsStringSync()),
  );

  test('검토용 인권 TXT는 O 25, X 25이며 모든 세션에서 중복 없이 절반씩 출제한다', () {
    expect(bank.unit, 'INT2-01');
    expect(bank.questions, hasLength(50));
    expect(bank.questions.every((q) => q.clauses.length == 3), isTrue);
    final targets = bank.questions
        .where((q) => !q.isTrue)
        .map((q) => q.falseClauseIndex)
        .toSet();
    expect(targets, {0, 1, 2});
    for (final size in socialOxSessionSizes) {
      final q = bank.sample(size, random: Random(4));
      expect(q.map((v) => v.id).toSet(), hasLength(size));
      expect(q.where((v) => v.isTrue), hasLength(size ~/ 2));
      expect(q.where((v) => !v.isTrue), hasLength(size ~/ 2));
    }
    final x = bank.questions.firstWhere((q) => !q.isTrue);
    expect(x.correctedSentence, isNot(x.sentence));
    expect(x.grade(saysTrue: false), isFalse);
    expect(x.grade(saysTrue: false, clauseIndex: x.falseClauseIndex), isTrue);
    expect(
      bank.questions
          .firstWhere((q) => q.isTrue)
          .grade(saysTrue: false, clauseIndex: 0),
      isFalse,
    );
  });

  test('구절 누락, 틀린 범위, 중복 문장, O의 고침 표시 오류를 막는다', () {
    const header = '@단원 INT2-01\n';
    for (final row in [
      '01 | X | 앞 / 뒤 | 3 | 정정 | 설명 | 출처',
      '01 | X | 구절 없이 | 1 | 정정 | 설명 | 출처',
      '01 | O | 앞 / 뒤 | 2 | 정정 | 설명 | 출처',
      '01 | X | 앞 / 뒤 | 2 | 뒤 | 설명 | 출처',
      '01 | O | 앞 / 뒤 | - | - | 설명 | 출처\n02 | O | 앞 / 뒤 | - | - | 설명 | 출처',
    ]) {
      expect(
        () => SocialOxBank.parse(header + row),
        throwsFormatException,
        reason: row,
      );
    }
  });

  for (final width in [380.0, 900.0]) {
    testWidgets('통합사회 OX 공용 화면, 구절 선택과 오답저장 ($width)', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = Size(width, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: SocialOxCheckScreen(onBack: () {}, bank: bank),
        ),
      );
      await tester.pumpAndSettle();
      Finder key(String id) => find.byKey(ValueKey(id));
      Future<void> tap(String id) async {
        final target = key(id);
        if (target.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            target,
            110,
            scrollable: find
                .descendant(
                  of: key('assessment-scroll'),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
        }
        await Scrollable.ensureVisible(tester.element(target), alignment: .5);
        await tester.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      for (final size in socialOxSessionSizes) {
        expect(
          tester.widget<OutlinedButton>(key('social-ox-size-$size')).onPressed,
          isNotNull,
        );
      }
      await tap('social-ox-size-10');
      final screen = tester.widget<AssessmentScreen>(
        find.byType(AssessmentScreen),
      );
      expect(screen.items, hasLength(10));
      expect(screen.mode, AssessmentMode.ox);
      final q = screen.items.first;
      expect(q.partChoices, hasLength(3));
      expect(find.text(q.explanation), findsNothing);
      await tap('assessment-choice-1');
      await tap('assessment-choice-1');
      expect(find.text(q.explanation), findsNothing);
      final wrong = q.isTrue ? 0 : (q.falsePart! + 1) % q.partChoices.length;
      await tap('assessment-phrase-$wrong');
      await tap('assessment-phrase-$wrong');
      await tap('assessment-tab-explain');
      expect(find.text(q.explanation), findsOneWidget);
      final store = await StudyWrongNoteStore.open();
      final missed = store.pending('social_integrated_reviewed_2').single;
      expect(missed['id'], q.id);
      expect(missed['answer'], q.isTrue ? 0 : q.falsePart! + 1);
      await tap('assessment-next');
      expect(find.text('2 / 10'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
