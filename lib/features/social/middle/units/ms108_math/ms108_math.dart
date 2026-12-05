/// 중사1-08 세계화와 지역화, 문화 변동 — 수학학습소 흐름
/// (1차시: 세계화 · 지역화와 지역 브랜드 / 2차시: 세계 지역화와 변동 요인 · 접촉 양상 + 최종정리).
///
/// 원고: ms108_sources.g.dart (batch/content/ms108/*.md 에서 생성). 그림: ms108_figures.dart. 인과 장치: ms108_devices.dart.
/// 세계화와 지역화, 세계 지역화, 문화 변동의 요인과 접촉 양상을 다룬다.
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
import 'ms108_figures.dart';
import 'ms108_quiz.g.dart';
import 'ms108_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms108Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs108Figures();
  registerMidSocUnitBranches(kMs108Branches, ms108Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms108Plan(kMs108Lesson1);
ElemLessonPlan _l2() => ms108Plan(kMs108Lesson2);
ElemLessonPlan _l3() => ms108Plan(kMs108Lesson3);
ElemLessonPlan _l4() => ms108Plan(kMs108Lesson4);
ElemLessonPlan _s1() => ms108Plan(kMs108Solve1);
ElemLessonPlan _s2() => ms108Plan(kMs108Solve2);
ElemLessonPlan _wrap() => ms108Plan(kMs108Wrap);

/// 어려운 문제 ① 인삼의 지역 이름 표시(표시 → 품질 → 제도 이름).
final _tpGi = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '한 지역의 인삼은 품질이 그 지역의 토양과 전통에서 비롯되었음을 인정받아 포장에 지역 이름을 표시해요. 이 제도는 무엇일까요?',
    answer: '지리적 표시제',
    explanation: '품질이 지역의 자연환경과 전통에서 비롯되었음을 인정하는 제도는 지리적 표시제예요.',
    figure: ElemExternalFigure('gc_local', caption: '지역화의 방법'),
  ),
  guide: ElemTwoPass(
    kind: '지역화 · 무엇을 표시하나 → 품질은 어디서 비롯됐나 → 제도 이름',
    asked: '이 제도가 지역 브랜드인지 장소 마케팅인지 지리적 표시제인지 물어요.',
    data: '「품질」과 「지역 이름을 표시」가 열쇠예요. 지역이라는 말만 보고 지역 브랜드로 고르지 않게 조심해요.',
    firstMove: '먼저 무엇을 표시하는지 찾아요. 다음에 품질이 어디서 비롯됐는지 보고, 마지막에 제도 이름을 말해요.',
    figure: ElemExternalFigure('gc_local', caption: '먼저 지역화의 방법부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 포장에 무엇을 표시하나요?',
        explain: '먼저 표시하는 것을 읽어요. 포장에 지역 이름을 표시해요.',
        choices: ['지역 이름', '가격', '유통 기한'],
        answer: 0,
        ifRight: '맞아요. 지역 이름을 표시해요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 포장에 무엇을 표시한다고 했나요?',
        board: '표시: 지역 이름',
      ),
      ElemTwoPassStep(
        ask: '둘째, 품질은 어디서 비롯되었나요?',
        explain: '다음은 품질을 봐요. 그 지역의 토양과 전통에서 비롯되었음을 인정받았어요.',
        choices: ['지역의 토양과 전통', '다른 나라의 기술', '공장의 기계'],
        answer: 0,
        ifRight: '맞아요. 지역의 토양과 전통이에요.',
        ifWrong: '문제에서 「토양과 전통에서 비롯되었음」이라고 했어요.',
        board: '품질: 지역에서 비롯',
        figure: ElemExternalFigure('gc_local', caption: '지역화의 방법 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 제도의 이름은 무엇인가요?',
        explain:
            '마지막으로 이름을 붙여요. 품질이 지역의 자연환경과 전통에서 비롯되었음을 인정해 지역 이름을 표시하는 제도는 지리적 표시제예요. 그래서 답은 지리적 표시제예요.',
        choices: ['지리적 표시제', '지역 브랜드', '장소 마케팅'],
        answer: 0,
        ifRight: '맞아요. 품질의 지역 연결을 인정하는 제도는 지리적 표시제예요. 그래서 답은 「지리적 표시제」예요.',
        ifWrong: '앞에서 찾은 표시와 품질을 제도 이름으로 바꿔 봐요.',
        board: '제도 이름: 지리적 표시제',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 특산물의 이름과 이미지를 상표처럼 만들어 알리는 일이었다면 지역 브랜드였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 불고기 피자와 문화(두 문화 → 새 문화 → 양상 이름).
final _tpContact = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '이탈리아 피자에 우리나라의 불고기를 올린 불고기 피자가 새로 만들어졌어요. 이 문화 접촉의 양상은 무엇일까요?',
    answer: '문화 융합',
    explanation: '두 문화가 섞여 새로운 음식이 생겼으니 문화 융합이에요.',
    figure: ElemExternalFigure('gc_contact', caption: '문화가 만나면'),
  ),
  guide: ElemTwoPass(
    kind: '양상 · 두 문화가 어떻게 되었나 → 새 문화가 생겼나 → 양상 이름',
    asked: '이 양상이 문화 동화인지 문화 병존인지 문화 융합인지 물어요.',
    data: '「올린」과 「새로 만들어졌어요」가 열쇠예요. 두 나라 음식이 나란히 있다고 보고 문화 병존으로 고르지 않게 조심해요.',
    firstMove: '먼저 두 문화가 어떻게 되었는지 찾아요. 다음에 새 문화가 생겼는지 보고, 마지막에 양상 이름을 말해요.',
    figure: ElemExternalFigure('gc_contact', caption: '먼저 세 양상부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 두 문화가 어떻게 되었나요?',
        explain: '먼저 두 문화의 모습을 읽어요. 이탈리아 피자에 우리나라 불고기를 올려 서로 섞였어요.',
        choices: ['서로 섞였다', '한쪽이 사라졌다', '따로 떨어져 있다'],
        answer: 0,
        ifRight: '맞아요. 서로 섞였어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 두 음식이 어떻게 되었나요?',
        board: '두 문화: 서로 섞임',
      ),
      ElemTwoPassStep(
        ask: '둘째, 새로운 것이 생겼나요?',
        explain: '다음은 새로운 것이 생겼는지 봐요. 불고기 피자라는 새로운 음식이 만들어졌어요.',
        choices: ['새로운 음식이 생겼다', '아무것도 안 생겼다', '한쪽 음식만 남았다'],
        answer: 0,
        ifRight: '맞아요. 새로운 음식이 생겼어요.',
        ifWrong: '문제에서 「새로 만들어졌어요」라고 했어요.',
        board: '새 문화: 생김',
        figure: ElemExternalFigure('gc_contact', caption: '세 양상 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 양상의 이름은 무엇인가요?',
        explain:
            '마지막으로 이름을 붙여요. 두 문화가 섞여 새로운 문화가 생기는 양상은 문화 융합이에요. 그래서 답은 문화 융합이에요.',
        choices: ['문화 융합', '문화 동화', '문화 병존'],
        answer: 0,
        ifRight: '맞아요. 섞여 새로운 것이 생기면 문화 융합이에요. 그래서 답은 「문화 융합」이에요.',
        ifWrong: '앞에서 찾은 섞임과 새로운 것을 이름으로 바꿔 봐요.',
        board: '양상 이름: 문화 융합',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 두 음식이 섞이지 않고 각자 따로 나란히 있었다면 문화 병존이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 세계화 · 지역화 → 2차시 변동 요인 · 접촉 양상 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms108MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs108Figures();
  return MidSocMathStyle(
    prereq: kMs108Prereq == null ? null : () => ms108Plan(kMs108Prereq!),
    unitId: 'ms1-08',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '세계화',
          sub: '배경 · 영향 · 다국적 기업',
          icon: Icons.public_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '지역화와 지역 브랜드',
          sub: '지리적 표시제 · 장소 마케팅',
          icon: Icons.place_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '인삼의 지역 이름 표시',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.verified_rounded,
          twoPass: _tpGi,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '세계 지역화와 변동 요인',
          sub: '글로컬라이제이션 · 발명 · 전파',
          icon: Icons.translate_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '문화 접촉의 양상',
          sub: '동화 · 병존 · 융합',
          icon: Icons.diversity_3_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '불고기 피자와 문화',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.local_pizza_rounded,
          twoPass: _tpContact,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '세계화와 문화 한눈에',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs108QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms108Sources = {
  'lesson1': kMs108Lesson1,
  'lesson2': kMs108Lesson2,
  'solve1': kMs108Solve1,
  'lesson3': kMs108Lesson3,
  'lesson4': kMs108Lesson4,
  'solve2': kMs108Solve2,
  'wrap': kMs108Wrap,
};
