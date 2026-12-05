/// 중사2-07 국제 거래와 환율 — 수학학습소 흐름
/// (1차시: 비교 우위 · 환율과 외환 시장 / 2차시: 환율 변동의 영향 · 자유 무역과 무역 장벽 + 최종정리).
///
/// 원고: ms207_sources.g.dart (batch/content/ms207/*.md 에서 생성). 그림: ms207_figures.dart. 인과 장치: ms207_devices.dart.
/// 국제 거래의 까닭, 비교 우위와 특화, 환율의 결정과 변동, 자유 무역과 무역 장벽을 다룬다.
/// 교과서 밖은 「심화과정」 쪽에 둔다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart'
    show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_branch.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms207_figures.dart';
import 'ms207_quiz.g.dart';
import 'ms207_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms207Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs207Figures();
  registerMidSocUnitBranches(kMs207Branches, ms207Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms207Plan(kMs207Lesson1);
ElemLessonPlan _l2() => ms207Plan(kMs207Lesson2);
ElemLessonPlan _l3() => ms207Plan(kMs207Lesson3);
ElemLessonPlan _l4() => ms207Plan(kMs207Lesson4);
ElemLessonPlan _s1() => ms207Plan(kMs207Solve1);
ElemLessonPlan _s2() => ms207Plan(kMs207Solve2);
ElemLessonPlan _wrap() => ms207Plan(kMs207Wrap);

/// 어려운 문제 ① 해외여행과 환율(쪽 → 늘어난 것 → 환율 변화).
final _tpRate = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '해외여행을 떠나는 사람이 크게 늘어 달러를 사려는 사람이 많아졌어요. 이때 환율은 어떻게 될까요?',
    answer: '환율 상승',
    explanation: '사려는 양이 늘었으니 외화 값이 올라 환율 상승이에요.',
    figure: ElemExternalFigure('fx_rate', caption: '환율과 외화 수요 공급'),
  ),
  guide: ElemTwoPass(
    kind: '환율 · 사려나 팔려나 → 늘어난 것 → 환율 변화',
    asked: '이 변화에서 환율이 오르는지 내리는지 물어요.',
    data: '「달러를 사려는 사람」이 열쇠예요. 여행이라는 말만 보고 달러를 파는 쪽으로 고르지 않게 조심해요.',
    firstMove: '먼저 사려는지 팔려는지 찾아요. 다음에 늘어난 것을 보고, 마지막에 환율 변화를 말해요.',
    figure: ElemExternalFigure('fx_rate', caption: '먼저 사려나 팔려나부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 달러를 사려는 쪽인가요 팔려는 쪽인가요?',
        explain: '먼저 사려는지 팔려는지 읽어요. 해외여행을 가려면 달러를 사야 해요.',
        choices: ['사려는 쪽이다', '팔려는 쪽이다', '관계가 없다'],
        answer: 0,
        ifRight: '맞아요. 사려는 쪽이에요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 여행을 가려면 달러를 사야 하나요 팔아야 하나요?',
        board: '쪽: 사려는 쪽',
      ),
      ElemTwoPassStep(
        ask: '둘째, 늘어난 것은 무엇인가요?',
        explain: '다음은 늘어난 것을 봐요. 달러를 사려는 사람이 많아졌으니 외화 수요가 늘어요.',
        choices: ['외화 수요가 늘었다', '외화 공급이 늘었다', '변한 것이 없다'],
        answer: 0,
        ifRight: '맞아요. 외화 수요가 늘었어요.',
        ifWrong: '문제에서 「사려는 사람이 많아졌어요」라고 했어요.',
        board: '늘어난 것: 외화 수요',
        figure: ElemExternalFigure('fx_rate', caption: '외화 수요 공급 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 환율은 어떻게 되나요?',
        explain: '마지막으로 환율 변화를 말해요. 외화 수요가 늘면 외화 값이 올라요. 그래서 답은 환율 상승이에요.',
        choices: ['환율 상승', '환율 하락', '변화 없음'],
        answer: 0,
        ifRight: '맞아요. 외화 값이 올라 환율이 상승해요. 그래서 답은 「환율 상승」이에요.',
        ifWrong: '앞에서 찾은 늘어난 것을 환율 변화로 바꿔 봐요.',
        board: '환율 변화: 상승',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 달러를 팔려는 사람이 늘었다면 외화 값이 내려 환율 하락이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 환율이 내린 날(방향 → 받나 내나 → 유리한 쪽).
final _tpEffect = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '환율이 1달러에 1,000원에서 800원으로 내렸어요. 달러로 수출 대금을 받는 회사는 유리할까요 불리할까요?',
    answer: '불리',
    explanation: '같은 달러를 바꿔도 받는 원화가 줄어서 불리해요.',
    figure: ElemExternalFigure('fx_effect', caption: '환율 변동의 영향'),
  ),
  guide: ElemTwoPass(
    kind: '유리 · 환율 방향 → 받나 내나 → 유리한 쪽',
    asked: '이 회사가 유리한지 불리한지 물어요.',
    data: '「환율이 내렸어요」가 열쇠예요. 수출이라는 말만 보고 늘 유리하다고 고르지 않게 조심해요.',
    firstMove: '먼저 환율 방향을 찾아요. 다음에 달러를 받는지 내는지 보고, 마지막에 유리한 쪽을 말해요.',
    figure: ElemExternalFigure('fx_effect', caption: '먼저 환율 방향부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 환율은 어느 쪽으로 움직였나요?',
        explain: '먼저 환율의 방향을 읽어요. 1달러에 1,000원에서 800원이 되었으니 내렸어요.',
        choices: ['환율이 내렸다', '환율이 올랐다', '변하지 않았다'],
        answer: 0,
        ifRight: '맞아요. 환율이 내렸어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 1,000원이 800원이 되었어요.',
        board: '방향: 하락',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 회사는 달러를 받나요 내나요?',
        explain: '다음은 이 회사가 달러를 받는지 내는지 봐요. 수출 대금을 달러로 받아요.',
        choices: ['달러를 받는다', '달러를 낸다', '달러와 관계없다'],
        answer: 0,
        ifRight: '맞아요. 달러를 받아요.',
        ifWrong: '문제에서 「수출 대금을 받는」이라고 했어요.',
        board: '쪽: 달러를 받음',
        figure: ElemExternalFigure('fx_effect', caption: '환율 변동의 영향 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 유리한가요 불리한가요?',
        explain: '마지막으로 유리한 쪽을 말해요. 환율이 내리면 받은 달러를 바꿔도 원화가 줄어요. 그래서 답은 불리예요.',
        choices: ['불리', '유리', '변화 없음'],
        answer: 0,
        ifRight: '맞아요. 받는 원화가 줄어 불리해요. 그래서 답은 「불리」예요.',
        ifWrong: '앞에서 찾은 방향과 받는 쪽을 합쳐 봐요.',
        board: '유리한 쪽: 불리',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 환율이 올랐다면 같은 달러를 바꿔 원화를 더 받으니 유리했을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 비교 우위 · 환율 → 2차시 환율의 영향 · 무역 장벽 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms207MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs207Figures();
  return MidSocMathStyle(
    prereq: kMs207Prereq == null ? null : () => ms207Plan(kMs207Prereq!),
    unitId: 'ms2-07',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '국제 거래와 비교 우위',
          sub: '특화 · 기회비용 · 교환의 이익',
          icon: Icons.sailing_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '환율과 외환 시장',
          sub: '외화 수요 · 외화 공급',
          icon: Icons.currency_exchange_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '해외여행과 환율',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.flight_takeoff_rounded,
          twoPass: _tpRate,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '환율 변동의 영향',
          sub: '수출 · 수입 · 외화 빚',
          icon: Icons.swap_vert_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '자유 무역과 무역 장벽',
          sub: '관세 · FTA · WTO',
          icon: Icons.local_shipping_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '환율이 내린 날',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.trending_down_rounded,
          twoPass: _tpEffect,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '국제 거래와 환율 한눈에',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs207QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms207Sources = {
  'lesson1': kMs207Lesson1,
  'lesson2': kMs207Lesson2,
  'solve1': kMs207Solve1,
  'lesson3': kMs207Lesson3,
  'lesson4': kMs207Lesson4,
  'solve2': kMs207Solve2,
  'wrap': kMs207Wrap,
};
