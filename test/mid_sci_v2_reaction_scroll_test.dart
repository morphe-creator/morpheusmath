// 정답을 고른 뒤 호롱이 반응이 오른쪽 대화 칸 아래로 붙으면 자동으로 그 칸이 보이게 내린다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import 'mid_sci_v2_test_helpers.dart';

ElemLessonPlan _plan() => ElemLessonPlan(
      unitId: 'msci-g2u08',
      treeId: '중2-물질특성-1',
      title: '순물질과 혼합물',
      steps: [
        ElemConceptStep(
          title: '혼합물을 구분하기',
          beats: [
            ElemStepBeat(
              speech: '물처럼 한 가지 물질로만 이루어진 것을 순물질이라고 해요. '
                  '설탕물처럼 두 가지 이상이 섞인 것은 혼합물이에요. '
                  '공기는 질소와 산소 등이 고르게 섞인 균일 혼합물이고, '
                  '흙탕물은 고르지 않게 섞인 불균일 혼합물이에요. '
                  '순물질은 밀도 · 끓는점이 일정하고, 혼합물은 섞인 비율에 따라 값이 달라져요.',
              prompt: ElemStepPrompt(
                question: '다음 중 혼합물은?',
                answer: '공기',
                choices: const ['증류수', '산소', '공기'],
                reactions: const {
                  '공기': '맞아요! 질소와 산소 등이 고르게 섞인 균일 혼합물이에요. '
                      '증류수와 산소는 한 가지 물질이라 순물질이에요. '
                      '이렇게 섞인 비율을 보면 밀도나 끓는점도 함께 달라질 수 있어요.',
                },
              ),
            ),
          ],
        ),
      ],
    );

ScrollableState _talkScroll(WidgetTester t) => t.state<ScrollableState>(
      find.descendant(of: find.byKey(const ValueKey('elem-talk-scroll')), matching: find.byType(Scrollable)),
    );

void main() {
  setUpAll(loadMidSciV2Fonts);
  setUp(() => ElemPageMotion.enabled = false);
  tearDown(() => ElemPageMotion.enabled = true);

  testWidgets('정답 뒤 호롱이 반응이 붙으면 대화 칸이 아래로 내려 그 대사가 보인다', (tester) async {
    const size = Size(800, 360);
    await pumpMidSciV2(
      tester,
      ElemStepConceptView(title: '물질의 특성 · 혼합물을 구분하기', plan: _plan(), finishLabel: '단원 지도로', onFinish: () {}),
      size,
      1.0,
    );
    await tester.pump();

    final choice = find.byKey(const ValueKey('elem-step-choice-2'));
    expect(choice, findsOneWidget);
    expect(_talkScroll(tester).position.pixels, 0);

    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pump(); // setState + 예약된 다음 프레임 스크롤
    await tester.pump();

    final reaction = find.byKey(const ValueKey('elem-reaction-0-0-공기'));
    expect(reaction, findsOneWidget);

    final pos = _talkScroll(tester).position;
    expect(pos.pixels, greaterThan(0));
    expect(pos.pixels, closeTo(pos.maxScrollExtent, 2), reason: '새 대사 끝까지 내려야 해요. pixels=${pos.pixels} max=${pos.maxScrollExtent}');

    final talk = tester.getRect(find.byKey(const ValueKey('elem-talk-scroll')));
    final shown = tester.getRect(reaction);
    final visible = shown.intersect(talk);
    expect(
      visible.height,
      greaterThan(20),
      reason: '호롱이 반응이 대화 칸 안에 보여야 해요. talk=$talk reaction=$shown visible=$visible',
    );
    // 맨 아래까지 내렸으므로 반응의 아랫부분이 대화 칸 안에 있다.
    expect(shown.bottom, lessThanOrEqualTo(talk.bottom + 2), reason: 'talk=$talk reaction=$shown');

    tester.view.resetPhysicalSize();
  });
}
