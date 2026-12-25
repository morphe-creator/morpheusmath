import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 현대사회와 윤리(MSE-01~17)가 사회학습소 선택과목 교실에 정식 연결되어
// 다른 열린 선택과목과 같은 로더로 읽히는지 확인한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const course = socialModernSocietyEthicsCourse;
  final ids = List.generate(17, (i) => 'MSE-${(i + 1).toString().padLeft(2, '0')}');

  test('현대사회와 윤리는 준비 중이 아니라 열린 사회 선택과목이다', () async {
    expect(isSocialElectiveAvailable(course), isTrue);
    final chapters = await loadSocialElectiveCatalog(rootBundle, course);
    expect(chapters.map((c) => c.id), ids);
    expect(chapters.every((c) => c.title.trim().isNotEmpty), isTrue);
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('- assets/social/electives_2022/'),
    );
  });

  test('MSE 17단원 원고·문제·정리그림이 교실 로더로 읽히고 실전은 객관식만 낸다', () async {
    final chapters = await loadSocialElectiveCatalog(rootBundle, course);
    final shuffledAnswerCounts = List<int>.filled(5, 0);

    for (final chapter in chapters) {
      final unit = await loadSocialElectiveUnit(rootBundle, course, chapter.id);
      expect(unit.plan.unitId, chapter.id);
      expect(unit.plan.steps, isNotEmpty, reason: chapter.id);

      // 정리그림은 원고가 가리키는 MSE-xx_F99.webp이고 실제로 들어 있어야 한다.
      final recap = unit.recap;
      expect(recap, isNotNull, reason: '${chapter.id} 마지막 정리 없음');
      expect(
        recap!.imagePath,
        '$socialElectiveAssets${chapter.id}_F99.webp',
        reason: chapter.id,
      );
      final image = await rootBundle.load(recap.imagePath);
      expect(image.lengthInBytes, greaterThan(1000), reason: chapter.id);

      expect(unit.bank.statementPool(PracticeStage.ox).length, 24, reason: '${chapter.id} ox bank');
      expect(unit.bank.statementPool(PracticeStage.evidence).length, 24, reason: '${chapter.id} ev bank');
      expect(unit.bank.pool(PracticeStage.practicalOne).length, 10, reason: '${chapter.id} 실전1');
      expect(unit.bank.pool(PracticeStage.practicalTwo).length, 11, reason: '${chapter.id} 실전2');

      for (final s in unit.bank.statements.values) {
        if (!s.truth) {
          expect(s.errorPhrase, isNotNull, reason: '${chapter.id} ${s.id}');
          expect(s.correction, isNot(s.errorPhrase), reason: '${chapter.id} ${s.id}');
          final idx = s.text.indexOf(s.errorPhrase!);
          expect(idx, greaterThanOrEqualTo(0), reason: '${chapter.id} ${s.id}');
          expect(s.text.indexOf(s.errorPhrase!, idx + 1), -1, reason: '${chapter.id} ${s.id}');
        }
      }

      for (final stage in PracticeStage.values) {
        for (var round = 0; round < 20; round++) {
          final items = unit.items(stage, round: round);
          expect(items, isNotEmpty, reason: '${chapter.id} ${stage.name} round $round');
          expect(items.map((e) => e.id).toSet().length, items.length, reason: '${chapter.id} ${stage.name} 중복');
          if (stage == PracticeStage.ox || stage == PracticeStage.evidence) {
            final groups = items.map((e) => unit.bank.pairGroupOf(e.id.split('-').last)).toSet();
            expect(groups.length, items.length, reason: '${chapter.id} ${stage.name} round $round 짝 동시 출제');
          }
          if (stage == PracticeStage.ox) {
            expect(items, hasLength(10), reason: chapter.id);
            expect(items.where((e) => e.isTrue), hasLength(5), reason: '${chapter.id} ox 5:5');
          }
          if (stage == PracticeStage.evidence) {
            expect(items.every((e) => e.material != null), isTrue, reason: '${chapter.id} 자료해석 자료');
          }
          if (stage == PracticeStage.practicalOne || stage == PracticeStage.practicalTwo) {
            expect(
              items.every((i) => !i.wholeStatementOx && i.correctOption != null && i.options.length == 5),
              isTrue,
              reason: '${chapter.id} ${stage.name} 실전에 OX가 섞이면 안 돼요',
            );
            final byId = {for (final q in unit.bank.pool(stage)) '${unit.bank.unitId}-${q.id}': q};
            for (final item in items) {
              final orig = byId[item.id]!;
              expect(item.options[item.correctOption!], orig.options[orig.answerIndex!],
                  reason: '${item.id} round=$round 정답 보기 불일치');
              shuffledAnswerCounts[item.correctOption!]++;
            }
          }
        }
      }
    }

    final total = shuffledAnswerCounts.reduce((a, b) => a + b);
    // ignore: avoid_print
    print('MSE shuffled answer dist (20 rounds): $shuffledAnswerCounts (total=$total)');
    for (var i = 0; i < 5; i++) {
      final ratio = shuffledAnswerCounts[i] / total;
      expect(ratio, inInclusiveRange(0.15, 0.25), reason: 'slot ${i + 1} ratio=$ratio');
    }
  });

  testWidgets('사회학습소 입구의 현대사회와 윤리 카드가 17단원 교실을 연다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: SubjectLabEntryScreen(kind: SubjectLabKind.social),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('subject-lab-social-현대사회와 윤리'));
    await tester.scrollUntilVisible(
      card,
      220,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('subject-lab-scroll-social')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: card, matching: find.text('준비 중')),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.text('17단원 학습')),
      findsOneWidget,
    );
    await tester.tap(card);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.pumpAndSettle();
    final classroom = tester.widget<SocialElectiveClassroom>(
      find.byType(SocialElectiveClassroom),
    );
    expect(classroom.course, course);
    expect(find.text('단원 목록을 읽지 못했어요.'), findsNothing);
    expect(find.byKey(const ValueKey('social-elective-unit-MSE-01')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-elective-unit-MSE-17')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('social-elective-unit-MSE-17')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
