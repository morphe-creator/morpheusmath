/// 중사2-04 경제생활과 합리적 선택 — 수학학습소 흐름
/// (1차시: 경제 활동과 경제 주체 · 희소성과 선택 / 2차시: 기회비용과 합리적 선택 · 경제 체제와 자산 관리 + 최종정리).
///
/// 원고: ms204_sources.g.dart (batch/content/ms204/*.md 에서 생성). 그림: ms204_figures.dart. 인과 장치: ms204_devices.dart.
/// 경제 활동 · 경제 주체, 희소성과 선택, 기회비용과 합리적 선택, 경제 체제와 자산 관리를 다룬다.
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
import 'ms204_figures.dart';
import 'ms204_quiz.g.dart';
import 'ms204_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms204Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs204Figures();
  registerMidSocUnitBranches(kMs204Branches, ms204Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms204Plan(kMs204Lesson1);
ElemLessonPlan _l2() => ms204Plan(kMs204Lesson2);
ElemLessonPlan _l3() => ms204Plan(kMs204Lesson3);
ElemLessonPlan _l4() => ms204Plan(kMs204Lesson4);
ElemLessonPlan _s1() => ms204Plan(kMs204Solve1);
ElemLessonPlan _s2() => ms204Plan(kMs204Solve2);
ElemLessonPlan _wrap() => ms204Plan(kMs204Wrap);

/// 어려운 문제 ① 사막을 건너는 여행자의 물(욕구 → 자원 → 이름).
final _tpScarce = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '사막을 건너는 여행자에게 생수 한 병은 평소보다 훨씬 귀해요. 여행자가 원하는 물의 양에 비해 구할 수 있는 물이 부족하기 때문이에요. 이렇게 욕구에 비해 자원이 부족한 현상은 무엇일까요?',
    answer: '희소성',
    explanation: '욕구에 비해 자원이 부족한 현상은 희소성이에요.',
    figure: ElemExternalFigure('ec_scarce', caption: '희소성과 선택'),
  ),
  guide: ElemTwoPass(
    kind: '희소성 · 욕구는 얼마나 되나 → 자원은 충분한가 → 이름',
    asked: '이 현상이 희소성인지 자유재인지 기회비용인지 물어요.',
    data: '「원하는 물의 양」과 「구할 수 있는 물이 부족」이 열쇠예요. 물이 귀하다는 말만 보고 자유재라고 고르지 않게 조심해요.',
    firstMove: '먼저 욕구가 얼마나 되는지 찾아요. 다음에 자원이 충분한지 보고, 마지막에 이름을 말해요.',
    figure: ElemExternalFigure('ec_scarce', caption: '먼저 희소성과 선택부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 여행자의 욕구는 어떤가요?',
        explain: '먼저 욕구를 읽어요. 사막을 건너는 여행자는 물을 간절히 원해요.',
        choices: ['물을 간절히 원한다', '물이 필요 없다', '물이 남아돈다'],
        answer: 0,
        ifRight: '맞아요. 물을 간절히 원해요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 여행자에게 물은 어떤가요?',
        board: '욕구: 물을 간절히 원함',
      ),
      ElemTwoPassStep(
        ask: '둘째, 구할 수 있는 물은 충분한가요?',
        explain: '다음은 자원을 봐요. 원하는 물의 양에 비해 구할 수 있는 물이 부족하다고 했어요.',
        choices: ['부족하다', '충분하다', '대가 없이 넘쳐난다'],
        answer: 0,
        ifRight: '맞아요. 물이 부족해요.',
        ifWrong: '문제에서 「구할 수 있는 물이 부족」이라고 했어요.',
        board: '자원: 부족함',
        figure: ElemExternalFigure('ec_scarce', caption: '욕구와 자원 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 현상의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 욕구에 비해 자원이 부족한 현상은 희소성이에요. 그래서 답은 희소성이에요.',
        choices: ['희소성', '자유재', '기회비용'],
        answer: 0,
        ifRight: '맞아요. 욕구에 비해 자원이 부족한 현상은 희소성이에요. 그래서 답은 「희소성」이에요.',
        ifWrong: '앞에서 찾은 욕구와 자원을 이름으로 바꿔 봐요.',
        board: '이름: 희소성',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 물이 넘쳐나서 대가 없이 얻을 수 있었다면 자유재였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 은퇴 뒤의 자산 고르기(무엇을 중시 → 성질 → 자산).
final _tpAsset = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '소득이 줄어드는 은퇴 뒤의 할머니가 원금을 잃지 않는 것을 가장 중요하게 여겨요. 예금과 주식 중 어느 자산이 알맞을까요?',
    answer: '예금',
    explanation: '원금을 잃지 않을 정도인 안전성이 높은 자산은 예금이에요.',
    figure: ElemExternalFigure('ec_asset', caption: '자산을 고르는 세 가지 성질'),
  ),
  guide: ElemTwoPass(
    kind: '자산 관리 · 무엇을 가장 중시하나 → 그 성질이 높은 자산은 → 자산 이름',
    asked: '이 할머니에게 예금이 알맞은지 주식이 알맞은지 물어요.',
    data: '「원금을 잃지 않는 것」이 열쇠예요. 이익이 크다는 말에 끌려 주식이라고 고르지 않게 조심해요.',
    firstMove: '먼저 무엇을 가장 중시하는지 찾아요. 다음에 그 성질이 높은 자산을 보고, 마지막에 자산 이름을 말해요.',
    figure: ElemExternalFigure('ec_asset', caption: '먼저 자산을 고르는 세 가지 성질부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 할머니가 가장 중시하는 것은 무엇인가요?',
        explain: '먼저 중시하는 것을 읽어요. 할머니는 원금을 잃지 않는 것을 가장 중요하게 여겨요.',
        choices: ['원금을 잃지 않는 것', '이익을 가장 크게 내는 것', '쉽게 현금으로 바꾸는 것'],
        answer: 0,
        ifRight: '맞아요. 원금을 잃지 않는 것이에요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 가장 중요하게 여기는 것이 무엇인가요?',
        board: '중시: 원금을 잃지 않음',
      ),
      ElemTwoPassStep(
        ask: '둘째, 그 성질을 무엇이라고 하나요?',
        explain: '다음은 성질의 이름을 봐요. 원금을 잃지 않을 정도를 안전성이라고 해요.',
        choices: ['안전성', '수익성', '유동성'],
        answer: 0,
        ifRight: '맞아요. 안전성이에요.',
        ifWrong: '원금을 잃지 않을 정도를 나타내는 말을 떠올려 봐요.',
        board: '성질: 안전성',
        figure: ElemExternalFigure('ec_asset', caption: '세 성질 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 안전성이 높은 자산은 무엇인가요?',
        explain:
            '마지막으로 자산을 골라요. 예금은 안전성이 높지만 수익성은 낮아요. 주식은 수익성이 높을 수 있지만 원금을 잃을 위험이 커요. 그래서 답은 예금이에요.',
        choices: ['예금', '주식', '빚내서 투자'],
        answer: 0,
        ifRight: '맞아요. 안전성이 높은 자산은 예금이에요. 그래서 답은 「예금」이에요.',
        ifWrong: '앞에서 찾은 안전성이 높은 자산을 골라 봐요.',
        board: '자산: 예금',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 위험을 감수하고 이익을 가장 크게 내려 했다면 수익성이 높을 수 있는 주식이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route =
    '1차시 경제 활동과 경제 주체 · 희소성과 선택 → 2차시 기회비용과 합리적 선택 · 경제 체제와 자산 관리 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms204MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs204Figures();
  return MidSocMathStyle(
    prereq: kMs204Prereq == null ? null : () => ms204Plan(kMs204Prereq!),
    unitId: 'ms2-04',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '경제 활동과 경제 주체',
          sub: '생산 · 분배 · 소비 · 가계 · 기업 · 정부',
          icon: Icons.storefront_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '희소성과 선택',
          sub: '희소성 · 경제재 · 자유재',
          icon: Icons.scale_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '사막을 건너는 여행자의 물',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.water_drop_rounded,
          twoPass: _tpScarce,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '기회비용과 합리적 선택',
          sub: '편익 · 기회비용 · 매몰 비용',
          icon: Icons.balance_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '경제 체제와 자산 관리',
          sub: '시장 · 계획 · 혼합 경제 · 안전성 · 수익성 · 유동성',
          icon: Icons.account_balance_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '은퇴 뒤의 자산 고르기',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.savings_rounded,
          twoPass: _tpAsset,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '합리적으로 선택하는 경제 주체',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs204QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms204Sources = {
  'lesson1': kMs204Lesson1,
  'lesson2': kMs204Lesson2,
  'solve1': kMs204Solve1,
  'lesson3': kMs204Lesson3,
  'lesson4': kMs204Lesson4,
  'solve2': kMs204Solve2,
  'wrap': kMs204Wrap,
};
