/// 중사2-05 시장 경제와 가격 결정 — 수학학습소 흐름
/// (1차시: 시장의 의미와 종류 · 수요와 공급의 법칙 / 2차시: 균형 가격 · 수요와 공급의 변동 + 최종정리).
///
/// 원고: ms205_sources.g.dart (batch/content/ms205/*.md 에서 생성). 그림: ms205_figures.dart. 인과 장치: ms205_devices.dart.
/// 시장의 역할, 수요와 공급 법칙, 균형 가격, 수요와 공급의 변동을 다룬다.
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
import 'ms205_figures.dart';
import 'ms205_quiz.g.dart';
import 'ms205_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms205Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs205Figures();
  registerMidSocUnitBranches(kMs205Branches, ms205Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms205Plan(kMs205Lesson1);
ElemLessonPlan _l2() => ms205Plan(kMs205Lesson2);
ElemLessonPlan _l3() => ms205Plan(kMs205Lesson3);
ElemLessonPlan _l4() => ms205Plan(kMs205Lesson4);
ElemLessonPlan _s1() => ms205Plan(kMs205Solve1);
ElemLessonPlan _s2() => ms205Plan(kMs205Solve2);
ElemLessonPlan _wrap() => ms205Plan(kMs205Wrap);

/// 어려운 문제 ① 딸기 값과 농가(바뀐 것 → 양 → 법칙 이름).
final _tpLaw = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '딸기 값이 크게 오르자 농가들이 딸기 하우스를 늘렸어요. 이 현상과 관련된 법칙은 무엇일까요?',
    answer: '공급 법칙',
    explanation: '값이 오르자 팔려는 양이 늘었으니 공급 법칙이에요.',
    figure: ElemExternalFigure('pm_law', caption: '두 법칙과 곡선'),
  ),
  guide: ElemTwoPass(
    kind: '법칙 · 무엇이 바뀌었나 → 사고파는 양은 → 법칙 이름',
    asked: '이 현상이 수요 법칙인지 공급 법칙인지 특화와 분업인지 물어요.',
    data: '「값이 올랐다」와 「농가가 늘렸다」가 열쇠예요. 값이 오른 것만 보고 수요 법칙으로 고르지 않게 조심해요.',
    firstMove: '먼저 무엇이 바뀌었는지 찾아요. 다음에 사고파는 양을 보고, 마지막에 법칙 이름을 말해요.',
    figure: ElemExternalFigure('pm_law', caption: '먼저 두 법칙부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 무엇이 바뀌었나요?',
        explain: '먼저 바뀐 것을 읽어요. 딸기 값이 크게 올랐어요.',
        choices: ['가격이 올랐다', '가격이 내렸다', '소득이 늘었다'],
        answer: 0,
        ifRight: '맞아요. 가격이 올랐어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 딸기 값이 어떻게 되었나요?',
        board: '바뀐 것: 가격 상승',
      ),
      ElemTwoPassStep(
        ask: '둘째, 팔려는 양은 어떻게 되었나요?',
        explain: '다음은 사고파는 양을 봐요. 농가들이 딸기 하우스를 늘렸으니 팔려는 양이 늘었어요.',
        choices: ['늘었다', '줄었다', '그대로다'],
        answer: 0,
        ifRight: '맞아요. 팔려는 양이 늘었어요.',
        ifWrong: '문제에서 「하우스를 늘렸어요」라고 했어요.',
        board: '팔려는 양: 늘어남',
        figure: ElemExternalFigure('pm_law', caption: '가격과 양의 관계 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 법칙의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 값이 오르자 팔려는 양이 늘면 공급 법칙이에요. 그래서 답은 공급 법칙이에요.',
        choices: ['공급 법칙', '수요 법칙', '특화와 분업'],
        answer: 0,
        ifRight: '맞아요. 값이 오르자 공급량이 늘었으니 공급 법칙이에요. 그래서 답은 「공급 법칙」이에요.',
        ifWrong: '앞에서 찾은 바뀐 것과 양을 이름으로 바꿔 봐요.',
        board: '법칙 이름: 공급 법칙',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 값이 올랐는데 사려는 양이 줄었다면 수요 법칙이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 새 기계와 아이스크림 값(바뀐 것 → 수요/공급 → 결과).
final _tpShift = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '새 기계 덕분에 아이스크림 공장의 생산 비용이 줄었어요. 균형 가격과 균형 거래량은 어떻게 될까요?',
    answer: '가격 하락 거래량 증가',
    explanation: '생산 비용이 줄면 공급이 늘어 가격은 내리고 거래량은 늘어요.',
    figure: ElemExternalFigure('pm_shift', caption: '수요 · 공급 변동의 결과'),
  ),
  guide: ElemTwoPass(
    kind: '변동 · 무엇이 바뀌었나 → 수요인가 공급인가 → 가격과 거래량',
    asked: '균형 가격과 균형 거래량이 어떻게 되는지 물어요.',
    data: '「새 기계」와 「생산 비용이 줄었어요」가 열쇠예요. 아이스크림이라는 말에 끌려 수요가 늘었다고 고르지 않게 조심해요.',
    firstMove: '먼저 무엇이 바뀌었는지 찾아요. 다음에 수요인지 공급인지 보고, 마지막에 가격과 거래량을 말해요.',
    figure: ElemExternalFigure('pm_shift', caption: '먼저 변동의 결과부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 무엇이 바뀌었나요?',
        explain: '먼저 바뀐 것을 읽어요. 새 기계 덕분에 생산 비용이 줄었어요.',
        choices: ['생산 비용이 줄었다', '소득이 늘었다', '선호가 늘었다'],
        answer: 0,
        ifRight: '맞아요. 생산 비용이 줄었어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 무엇이 줄었나요?',
        board: '바뀐 것: 생산 비용 감소',
      ),
      ElemTwoPassStep(
        ask: '둘째, 수요가 변했나요 공급이 변했나요?',
        explain: '다음은 만드는 쪽인지 사는 쪽인지 봐요. 생산 비용은 만드는 쪽의 조건이라 공급이 늘어요.',
        choices: ['공급이 늘었다', '수요가 늘었다', '변함없다'],
        answer: 0,
        ifRight: '맞아요. 공급이 늘었어요.',
        ifWrong: '생산 비용은 누구의 조건인지 생각해 봐요.',
        board: '변한 것: 공급 증가',
        figure: ElemExternalFigure('pm_shift', caption: '변동의 결과 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 균형 가격과 거래량은 어떻게 되나요?',
        explain:
            '마지막으로 결과를 말해요. 공급이 늘면 가격은 내리고 거래량은 늘어요. 그래서 답은 가격 하락 거래량 증가예요.',
        choices: ['가격 하락 거래량 증가', '가격 상승 거래량 증가', '가격 상승 거래량 감소'],
        answer: 0,
        ifRight: '맞아요. 공급이 늘면 가격은 내리고 거래량은 늘어요. 그래서 답은 「가격 하락 거래량 증가」예요.',
        ifWrong: '앞에서 찾은 공급 증가를 결과로 바꿔 봐요.',
        board: '결과: 가격 하락 거래량 증가',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 소득이 늘어 수요가 늘었다면 가격 상승 거래량 증가였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 시장 · 수요와 공급 법칙 → 2차시 균형 가격 · 변동 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms205MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs205Figures();
  return MidSocMathStyle(
    prereq: kMs205Prereq == null ? null : () => ms205Plan(kMs205Prereq!),
    unitId: 'ms2-05',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '시장의 의미와 종류',
          sub: '생산물 시장 · 생산 요소 시장 · 특화와 분업',
          icon: Icons.store_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '수요와 공급의 법칙',
          sub: '수요 법칙 · 공급 법칙 · 곡선',
          icon: Icons.show_chart_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '딸기 값과 농가',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.agriculture_rounded,
          twoPass: _tpLaw,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '균형 가격의 결정',
          sub: '초과 수요 · 초과 공급 · 균형',
          icon: Icons.balance_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '수요와 공급의 변동',
          sub: '조건 변화 · 대체재 · 보완재',
          icon: Icons.swap_vert_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '새 기계와 아이스크림 값',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.icecream_rounded,
          twoPass: _tpShift,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '시장과 가격 한눈에',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs205QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms205Sources = {
  'lesson1': kMs205Lesson1,
  'lesson2': kMs205Lesson2,
  'solve1': kMs205Solve1,
  'lesson3': kMs205Lesson3,
  'lesson4': kMs205Lesson4,
  'solve2': kMs205Solve2,
  'wrap': kMs205Wrap,
};
