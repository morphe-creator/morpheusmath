import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_readable_choice.dart';

const _short = '공유한다';
const _three = '같은 교실에서도 유선 스위치와 무선 접속 장치를 함께 사용하면 서로 다른 기기로 자료를 주고받을 수 있다.';
const _long =
    '태블릿을 가지고 복도를 이동할 때 접속이 끊기는 원인을 살피려면 서로 다른 위치에서 같은 내부 서버를 이용해 보아야 한다. 이 과정에서 기존 장치의 유선 연결과 무선 연결을 따로 살펴보고, 단순히 인터넷 속도 하나로 결론을 내리면 안 된다. 그런 다음 같은 시간대에 동일한 앱으로 결과를 다시 확인한다.';

Widget _app(Widget child, double zoom) => MaterialApp(
  theme: ThemeData(
    brightness: zoom > 1 ? Brightness.dark : Brightness.light,
    splashFactory: InkRipple.splashFactory,
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(zoom)),
      child: child,
    ),
  ),
);
void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder key(String id) => find.byKey(ValueKey(id));
const _practice = InformaticsPractice('INF-01', {}, {}, [
  (
    id: 'PX',
    stage: InformaticsPracticeStage.practicalOne,
    sourceId: null,
    prompt: '알맞은 연결 설명을 고르세요.',
    options: [_short, _three, _long, '출력한다', '삭제한다'],
    answer: '3',
    errorClause: null,
    correction: null,
    explanation: '모든 답안을 낸 뒤에만 나타나는 해설',
  ),
]);

void main() {
  testWidgets(
    'Info portrait concept options grow naturally instead of scaling down',
    (tester) async {
      _size(tester, const Size(390, 760));
      const plan = ElemLessonPlan(
        unitId: 'INF-01',
        treeId: '고1-정보-01',
        title: '네트워크',
        steps: [
          ElemConceptStep(
            title: '연결',
            beats: [
              ElemStepBeat(
                prompt: ElemStepPrompt(
                  question: '적절한 것은?',
                  answer: _long,
                  choices: [_short, _three, _long],
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        _app(
          ElemConceptScreen(
            title: '정보',
            screens: plan.toScreens(),
            wrapChoices: true,
          ),
          1,
        ),
      );
      await tester.pumpAndSettle();
      final short = key('elem-step-choice-0');
      final long = key('elem-step-choice-2');
      expect(
        tester.getSize(long).height,
        greaterThan(tester.getSize(short).height + 22),
      );
      final label = tester.widget<Text>(
        find.descendant(of: long, matching: find.text(_long)),
      );
      expect(label.style?.fontSize, 16);
      expect(label.maxLines, 3);
      expect(
        find.descendant(of: long, matching: find.byType(FittedBox)),
        findsNothing,
      );
      final expand = find.byTooltip('보기 전체 읽기').last;
      await tester.ensureVisible(expand);
      await tester.tap(expand);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SelectableText>(find.byType(SelectableText)).data,
        _long,
      );
      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();
      expect(key('elem-step-correct'), findsNothing);
      await tester.ensureVisible(long);
      await tester.pumpAndSettle();
      await tester.tap(long);
      await tester.pumpAndSettle();
      expect(key('elem-step-correct'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Info landscape large-text practice keeps full option readable and explains after confirming',
    (tester) async {
      _size(tester, const Size(760, 390));
      await tester.pumpWidget(
        _app(
          const InformaticsPracticeScreen(
            practice: _practice,
            stage: InformaticsPracticeStage.practicalOne,
          ),
          1.6,
        ),
      );
      await tester.pumpAndSettle();
      // 낮은 가로 화면에서는 문제 → 탭 → 보기를 한 줄로 스크롤하므로 보기가 처음엔 화면 밖에 있다.
      await tester.dragUntilVisible(
        key('assessment-choice-2'),
        key('assessment-scroll'),
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      final short = key('assessment-choice-0');
      final long = key('assessment-choice-2');
      // 긴 보기가 화면보다 커서 짧은 보기는 따로 스크롤해 높이를 잰다.
      await tester.dragUntilVisible(
        short,
        key('assessment-scroll'),
        const Offset(0, 60),
      );
      await tester.pumpAndSettle();
      final shortHeight = tester.getSize(short).height;
      await tester.dragUntilVisible(
        long,
        key('assessment-scroll'),
        const Offset(0, -60),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(long).height,
        greaterThan(shortHeight + 28),
      );
      final label = find.descendant(of: long, matching: find.text(_long));
      expect(label, findsOneWidget);
      expect(
        MediaQuery.textScalerOf(tester.element(label)).scale(16),
        closeTo(25.6, 0.01),
      );
      expect(
        (const Color(0xFFFFFBF4).computeLuminance() + 0.05) /
            (tester.widget<Text>(label).style!.color!.computeLuminance() +
                0.05),
        greaterThanOrEqualTo(4.5),
      );
      expect(tester.widget<Text>(label).maxLines, isNull);
      final submit = key('assessment-next');
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(find.textContaining('정답:'), findsNothing);
      for (var i = 0; i < 2; i++) {
        await tester.ensureVisible(long);
        await tester.pumpAndSettle();
        await tester.tap(long);
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('정답:'), findsOneWidget);
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(key('assessment-result'), findsOneWidget);
      expect(find.text('1 / 1'), findsOneWidget);
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();
      expect(find.textContaining('정답:'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shared renderer defaults keep existing non-Info layout', (
    tester,
  ) async {
    _size(tester, const Size(780, 430));
    const plan = ElemLessonPlan(
      unitId: 'M',
      treeId: 'M',
      title: '수학',
      steps: [
        ElemConceptStep(
          title: '수',
          beats: [
            ElemStepBeat(
              prompt: ElemStepPrompt(
                question: '수는?',
                answer: '1',
                choices: ['1', '2'],
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      _app(ElemConceptScreen(title: '수학', screens: plan.toScreens()), 1),
    );
    await tester.pumpAndSettle();
    final first = key('elem-step-choice-0');
    expect(
      find.descendant(of: first, matching: find.byType(FittedBox)),
      findsOneWidget,
    );
    expect(find.byType(ElemReadableChoice), findsNothing);
  });
}
