import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';
import 'package:morpheusmath/features/social/domain/social_ox_bank.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

void main() {
  test('행복 OX는 O/X 5개씩이며 없는-20문항 세트를 열지 않는다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bank = SocialOxBank.parse(
      await rootBundle.loadString(socialOxAssetsByUnit['INT1-02']!),
    );
    expect(bank.unit, 'INT1-02');
    expect(bank.questions.where((q) => q.isTrue), hasLength(5));
    expect(bank.questions.where((q) => !q.isTrue), hasLength(5));
    expect(bank.supports(10), isTrue);
    expect(bank.supports(20), isFalse);
  });
  test('한반도 연표와 인구 구조 WebP가 실제 개념 자료로 연결된다', () async {
    for (final id in ['INT2-13', 'INT2-15']) {
      final plan = socialConceptPlan(id)!;
      final descriptors = plan.steps
          .expand((step) => step.beats)
          .map((beat) => beat.figure)
          .whereType<ElemExternalFigure>();
      final graph = descriptors.singleWhere(
        (f) => f.args.first.endsWith('${id}_F01.webp'),
      );
      expect(graph.caption, isNotEmpty);
      final bytes = await rootBundle.load(graph.args.first);
      expect(String.fromCharCodes(bytes.buffer.asUint8List(8, 4)), 'WEBP');
    }
  });
  for (final size in [const Size(1440, 880), const Size(390, 800)]) {
    testWidgets('검수된 실전이 자료와 보기를 분리한다: $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final q = (await tester.runAsync(
        () => SocialReviewedExamBank.load(
          'INT1-02',
          NewSocialAssessmentKind.csatStyle,
        ),
      ))!.first;
      const path = 'assets/social/int1/INT1-02_R2-01.webp';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SciencePracticeBook(
              title: '새 자료형',
              items: [q],
              itemIndex: 0,
              selected: null,
              answered: false,
              onSelect: (_) {},
              onNext: () {},
              onPrev: () {},
              revealAnswers: false,
              choicesInSecondPane: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final question = find.text(q.question);
      final choices = find.byKey(const ValueKey('reviewed-exam-choice-pane'));
      expect(question, findsOneWidget);
      expect(choices, findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == path,
        ),
        findsOneWidget,
      );
      if (size.width > 420) {
        expect(
          tester.getCenter(question).dx,
          lessThan(tester.getCenter(choices).dx),
        );
      } else {
        expect(
          tester.getCenter(question).dy,
          lessThan(tester.getCenter(choices).dy),
        );
      }
      expect(find.text(q.why), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
