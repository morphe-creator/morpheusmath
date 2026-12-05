/// 중사2-06 국민 경제와 경제 성장 — 수학학습소 흐름
/// (2차시: 국내 총생산과 그 한계 · 경제 성장과 생활의 변화 / 물가와 인플레이션 · 실업의 의미와 대책 + 최종정리).
///
/// 원고: ms206_sources.g.dart (batch/content/ms206/*.md 에서 생성). 그림: ms206_figures.dart. 인과 장치: ms206_devices.dart.
/// 2022 개정 교육과정의 국내 총생산의 의미와 한계, 경제 성장의 요인과 영향,
/// 물가 상승과 실업의 원인 · 영향 · 대책을 다룬다.
/// 교과서 밖(국민 총소득 · 스태그플레이션 · 경기 순환 국면)은 「보충 심화과정」 쪽에 둔다.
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
import 'ms206_figures.dart';
import 'ms206_quiz.g.dart';
import 'ms206_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms206Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs206Figures();
  registerMidSocUnitBranches(kMs206Branches, ms206Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms206Plan(kMs206Lesson1);
ElemLessonPlan _l2() => ms206Plan(kMs206Lesson2);
ElemLessonPlan _l3() => ms206Plan(kMs206Lesson3);
ElemLessonPlan _l4() => ms206Plan(kMs206Lesson4);
ElemLessonPlan _s1() => ms206Plan(kMs206Solve1);
ElemLessonPlan _s2() => ms206Plan(kMs206Solve2);
ElemLessonPlan _wrap() => ms206Plan(kMs206Wrap);

/// 어려운 문제 ① 국내 총생산 구하기(최종 생산물 → 나라 안 → 합 + 「부가 가치 더하기」 다른 방법).
final _tpGdp = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '올해 농부가 밀 20만 원어치를 길러 제분소에 팔고, 제분소는 밀가루 50만 원어치를 빵집에 팔았어요. 빵집은 빵 80만 원어치를 팔았어요. 우리 기업의 베트남 공장에서는 휴대 전화 100만 원어치를 만들었어요. 우리나라 국내 총생산은?',
    answer: '80만 원',
    explanation:
        '밀과 밀가루는 빵을 만드는 데 쓰인 중간재라 빼요. 베트남에서 만든 휴대 전화는 베트남의 국내 총생산이에요. 그래서 최종 생산물인 빵 80만 원만 들어가요.',
    figure: ElemExternalFigure('ge_steps', caption: '올해 우리나라와 외국에서 생산된 것'),
  ),
  guide: ElemTwoPass(
    kind: '국내 총생산 · 최종 생산물 → 나라 안 → 올해 새로',
    asked: '여러 생산물 가운데 우리나라 국내 총생산에 들어가는 금액을 물어요.',
    data: '「밀가루를 빵집에 팔았다」, 「베트남 공장」이라는 말이 열쇠예요. 숫자를 모두 더하고 싶은 마음을 조심해요.',
    firstMove:
        '먼저 다른 물건을 만드는 데 쓰인 중간재를 빼요. 다음에 나라 밖에서 만든 것을 빼고, 남은 최종 생산물의 값을 더해요.',
    figure: ElemExternalFigure('ge_steps', caption: '먼저 중간재부터 찾아요'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 빵을 만드는 데 쓰인 중간재는 무엇인가요?',
        explain:
            '먼저 중간재를 가려요. 밀은 밀가루를 만드는 데, 밀가루는 빵을 만드는 데 쓰였어요. 그래서 밀과 밀가루는 중간재라 따로 세지 않아요.',
        choices: ['밀과 밀가루', '빵', '휴대 전화'],
        answer: 0,
        ifRight: '맞아요. 밀과 밀가루의 값은 빵값 80만 원 안에 이미 들어 있어요. 따로 더하면 두 번 세게 돼요.',
        ifWrong: '빵집이 빵을 만들려고 사 온 것이 무엇이었는지 문제를 다시 봐요.',
        board: '중간재: 밀 · 밀가루 → 빼요',
      ),
      ElemTwoPassStep(
        ask: '둘째, 베트남 공장에서 만든 휴대 전화는 어떻게 하나요?',
        explain:
            '다음은 휴대 전화예요. 우리 기업이 만들었어도 베트남 공장에서 만들었으니 베트남의 국내 총생산이에요. 우리나라 몫에서 빼요.',
        choices: ['나라 밖에서 만들었으니 뺀다', '우리 기업이 만들었으니 더한다', '절반만 더한다'],
        answer: 0,
        ifRight: '맞아요. 국내 총생산은 「누가」가 아니라 「어디서」가 기준이라, 베트남의 국내 총생산에 들어가요.',
        ifWrong: '국내 총생산의 「국내」는 무엇을 기준으로 했는지 떠올려 봐요.',
        board: '나라 밖: 베트남 휴대 전화 → 빼요',
      ),
      ElemTwoPassStep(
        ask: '셋째, 남은 최종 생산물의 값은 얼마인가요?',
        explain:
            '그러면 남는 것은 올해 우리나라에서 만든 최종 생산물인 빵 80만 원이에요. 그래서 국내 총생산은 80만 원이에요.',
        choices: ['80만 원', '150만 원', '250만 원'],
        answer: 0,
        ifRight: '맞아요. 올해 나라 안에서 새로 만든 최종 생산물은 빵뿐이라 답은 「80만 원」이에요.',
        ifWrong: '중간재와 나라 밖 생산물을 뺐어요. 남은 것은 무엇 하나뿐인가요?',
        board: '최종 생산물: 빵 80만 원',
      ),
    ],
    handoff:
        '다른 방법으로도 확인할 수 있어요. 단계마다 새로 더해진 가치만 더하면 밀 20만, 밀가루 30만, 빵 30만 원이라 합이 80만 원이에요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 실업률 구하기(경제 활동 인구 → 실업자 → 나누기 + 「틀린 분모 100으로 나누기」 견주기).
final _tpUnemp = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '15세 이상 인구 100명인 마을에 취업자 57명, 실업자 3명, 비경제 활동 인구 40명이 있어요. 이 마을의 실업률은?',
    answer: '5퍼센트',
    explanation: '경제 활동 인구는 57 + 3 = 60명이에요. 실업률은 3 ÷ 60 × 100 = 5퍼센트예요.',
    figure: ElemExternalFigure('ge_people', caption: '15세 이상 인구를 나누는 방법'),
  ),
  guide: ElemTwoPass(
    kind: '실업률 · 경제 활동 인구 → 실업자 → 나누기',
    asked: '실업자가 경제 활동 인구 가운데 몇 퍼센트인지 물어요.',
    data: '숫자 세 개(57 · 3 · 40)가 어느 묶음인지가 열쇠예요. 전체 100명으로 나누고 싶은 마음을 조심해요.',
    firstMove: '먼저 경제 활동 인구를 구해요. 다음에 실업자 수를 확인하고, 마지막에 나누어 100을 곱해요.',
    figure: ElemExternalFigure('ge_people', caption: '먼저 가운데 묶음부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 경제 활동 인구는 몇 명인가요?',
        explain:
            '먼저 경제 활동 인구를 구해요. 일하는 취업자 57명과 일자리를 찾는 실업자 3명을 더하면 60명이에요. 비경제 활동 인구 40명은 넣지 않아요.',
        choices: ['60명', '100명', '97명'],
        answer: 0,
        ifRight: '맞아요. 일할 뜻이 있는 취업자 57명과 실업자 3명을 더해 60명이에요.',
        ifWrong: '경제 활동 인구는 취업자와 실업자를 더해요. 비경제 활동 인구 40명은 빼요.',
        board: '경제 활동 인구: 57 + 3 = 60명',
      ),
      ElemTwoPassStep(
        ask: '둘째, 실업률의 분자는 무엇인가요?',
        explain: '다음은 분자예요. 실업률은 경제 활동 인구 가운데 실업자의 비율이라 분자는 실업자 3명이에요.',
        choices: ['실업자 3명', '취업자 57명', '비경제 활동 인구 40명'],
        answer: 0,
        ifRight: '맞아요. 실업률은 실업자가 경제 활동 인구에서 차지하는 비율이라, 분자는 실업자 3명이에요.',
        ifWrong: '실업률은 「실업자」의 비율이에요. 실업자는 몇 명이었나요?',
        board: '분자: 실업자 3명',
      ),
      ElemTwoPassStep(
        ask: '셋째, 3을 60으로 나누고 100을 곱하면?',
        explain: '마지막으로 계산해요. 3 나누기 60은 0.05이고, 100을 곱하면 5예요. 그래서 실업률은 5%예요.',
        choices: ['5퍼센트', '3퍼센트', '20퍼센트'],
        answer: 0,
        ifRight: '맞아요. 3 ÷ 60 = 0.05, 100을 곱하면 5라서 답은 「5퍼센트」예요.',
        ifWrong: '3 ÷ 60은 1 ÷ 20과 같아요. 100을 곱해 봐요.',
        board: '3 ÷ 60 × 100 = 5퍼센트',
      ),
    ],
    handoff:
        '틀린 방법과 견주어 봐요. 15세 이상 인구 100명으로 나누면 3퍼센트가 나와 실업 사정이 실제보다 좋아 보여요. 일할 뜻이 없는 40명까지 분모에 넣었기 때문이에요. 두 값이 왜 다른지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 국내 총생산 · 경제 성장 → 2차시 물가와 인플레이션 · 실업 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:ge_*` 그림이 비지 않게.
final MidSocMathStyle ms206MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs206Figures();
  return MidSocMathStyle(
    prereq: kMs206Prereq == null ? null : () => ms206Plan(kMs206Prereq!),
    unitId: 'ms2-06',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '국내 총생산과 그 한계',
          sub: '가치 더하기 · 1인당 국내 총생산',
          icon: Icons.calculate_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '경제 성장과 우리 생활의 변화',
          sub: '성장 요인 · 시대 넘기기',
          icon: Icons.trending_up_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '국내 총생산 구하기',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.bakery_dining_rounded,
          twoPass: _tpGdp,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '물가와 인플레이션',
          sub: '물가 지수 · 돈 더 풀기 · 물가 안정',
          icon: Icons.sell_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '실업의 의미와 대책',
          sub: '경제 활동 인구 · 실업의 종류',
          icon: Icons.work_outline_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '실업률 구하기',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.groups_rounded,
          twoPass: _tpUnemp,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '생산에서 물가와 일자리까지',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs206QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms206Sources = {
  'lesson1': kMs206Lesson1,
  'lesson2': kMs206Lesson2,
  'solve1': kMs206Solve1,
  'lesson3': kMs206Lesson3,
  'lesson4': kMs206Lesson4,
  'solve2': kMs206Solve2,
  'wrap': kMs206Wrap,
};
