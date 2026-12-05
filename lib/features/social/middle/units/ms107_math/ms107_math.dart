/// 중사1-07 문화의 의미와 다양성 — 수학학습소 흐름
/// (1차시: 문화의 의미 · 문화의 속성 / 2차시: 문화가 다양한 까닭 · 문화를 바라보는 태도 + 최종정리).
///
/// 원고: ms107_sources.g.dart (batch/content/ms107/*.md 에서 생성). 그림: ms107_figures.dart. 인과 장치: ms107_devices.dart.
/// 문화의 의미와 속성(학습성 · 공유성 · 축적성 · 변동성 · 전체성), 환경에 따른 문화 다양성(자연환경 · 인문 환경),
/// 자문화 중심주의 · 문화 사대주의 · 문화 상대주의와 그 한계(보편 윤리)를 다룬다.
/// 교과서 밖(문화 융합)은 「보충 심화과정」 쪽에 둔다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_branch.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms107_figures.dart';
import 'ms107_quiz.g.dart';
import 'ms107_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms107Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs107Figures();
  registerMidSocUnitBranches(kMs107Branches, ms107Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms107Plan(kMs107Lesson1);
ElemLessonPlan _l2() => ms107Plan(kMs107Lesson2);
ElemLessonPlan _l3() => ms107Plan(kMs107Lesson3);
ElemLessonPlan _l4() => ms107Plan(kMs107Lesson4);
ElemLessonPlan _s1() => ms107Plan(kMs107Solve1);
ElemLessonPlan _s2() => ms107Plan(kMs107Solve2);
ElemLessonPlan _wrap() => ms107Plan(kMs107Wrap);

/// 어려운 문제 ① 사촌의 젓가락질(무슨 일 → 속성의 뜻 → 속성 이름 + 「다른 속성이라면」 다른 방법).
final _tpAttr = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '외국에서 자란 사촌이 처음에는 젓가락질이 서툴렀는데 몇 달 뒤 능숙해졌어요. 이 사례에서 알 수 있는 문화의 속성은 무엇일까요?',
    answer: '학습성',
    explanation: '처음엔 서툴렀다가 사회에서 보고 배워 익숙해졌으니 태어난 뒤 배워서 익히는 학습성이에요.',
    figure: ElemExternalFigure('cu_attr', caption: '문화의 다섯 속성'),
  ),
  guide: ElemTwoPass(
    kind: '문화의 속성 · 일어난 일 → 속성의 뜻 → 속성 이름',
    asked: '사촌의 사례가 문화의 다섯 속성 가운데 어느 것인지 물어요.',
    data: '「처음에는 서툴렀다」와 「몇 달 뒤 능숙해졌다」가 열쇠예요. 시간이 흐른 것에 끌려 변동성이라고 고르지 않게 조심해요.',
    firstMove: '먼저 무슨 일이 일어났는지 찾아요. 다음에 다섯 속성의 뜻과 맞춰 보고, 마지막에 속성 이름을 말해요.',
    figure: ElemExternalFigure('cu_attr', caption: '먼저 속성의 뜻부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 사촌에게 어떤 일이 일어났나요?',
        explain: '먼저 일어난 일을 읽어요. 사촌은 처음에는 젓가락질이 서툴렀는데 몇 달 뒤에는 능숙해졌어요. 못하던 것을 하게 된 거예요.',
        choices: ['서툴다가 배워서 능숙해졌다', '젓가락질을 태어날 때부터 잘했다', '젓가락질이 시대에 따라 바뀌었다'],
        answer: 0,
        ifRight: '맞아요. 처음엔 서툴렀지만 사회에서 보고 배우며 능숙해졌어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 처음에는 서툴렀다고 했어요.',
        board: '일어난 일: 서툴다가 배워서 능숙해짐',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 일은 다섯 속성 가운데 어떤 뜻과 같나요?',
        explain: '다음은 다섯 속성의 뜻과 맞춰 봐요. 태어난 뒤 배워서 익히는 성질의 뜻이 사촌의 일과 같아요. 쌓이거나 바뀌는 이야기는 없어요.',
        choices: ['태어난 뒤 배워서 익히는 성질', '시간이 흐르며 바뀌는 성질', '한 요소가 바뀌면 다른 요소도 바뀌는 성질'],
        answer: 0,
        ifRight: '맞아요. 배워서 익힌다는 점이 사촌의 일과 꼭 맞아요.',
        ifWrong: '사촌은 시간이 지나 문화가 바뀐 게 아니라 자기가 새로 익혔어요. 그 뜻과 같은 것을 찾아요.',
        board: '속성의 뜻: 태어난 뒤 배워서 익힘',
        figure: ElemExternalFigure('cu_attr', caption: '속성의 뜻 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 속성의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 태어난 뒤 배워서 익히는 성질을 학습성이라고 해요. 그래서 답은 학습성이에요.',
        choices: ['학습성', '변동성', '전체성'],
        answer: 0,
        ifRight: '맞아요. 배워서 익히는 성질은 학습성이에요. 그래서 답은 「학습성」이에요.',
        ifWrong: '앞에서 찾은 뜻을 이름으로 바꿔 봐요. 배운다는 뜻의 이름이에요.',
        board: '속성 이름: 학습성',
      ),
    ],
    handoff: '다른 방법으로 거꾸로 생각해 봐도 돼요. 만약 사촌이 태어날 때부터 젓가락질을 잘했다면 학습성이 아니라 타고난 능력이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 우리 음식 말고는 이상해(누구를 높이나 → 누구를 낮추나 → 태도 이름 + 「한계」 다른 방법).
final _tpStance = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '친구가 「우리 음식 말고 다른 나라 음식은 이상해」라고 말해요. 이 태도의 이름과 문제로 알맞은 것은?',
    answer: '자문화 중심주의이고 다른 문화를 무시해 갈등을 낳는다',
    explanation: '우리 문화만 높이고 다른 문화를 낮추는 태도는 자문화 중심주의예요. 다른 문화를 무시하면 갈등이 생겨요.',
    figure: ElemExternalFigure('cu_stance', caption: '세 가지 태도와 보편 윤리'),
  ),
  guide: ElemTwoPass(
    kind: '문화를 바라보는 태도 · 높이는 것 → 낮추는 것 → 태도 이름',
    asked: '친구의 말이 어떤 태도이고 어떤 문제가 있는지 함께 물어요.',
    data: '「우리 음식」과 「이상해」라는 말이 열쇠예요. 우리 것인지 남의 것인지, 높이는지 낮추는지를 구분해요.',
    firstMove: '먼저 친구가 무엇을 높이는지 찾아요. 다음에 무엇을 낮추는지 보고, 마지막에 태도의 이름과 문제를 말해요.',
    figure: ElemExternalFigure('cu_stance', caption: '먼저 세 태도부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 친구는 어떤 문화를 높이고 있나요?',
        explain: '먼저 높이는 것을 찾아요. 친구는 「우리 음식」만 괜찮다고 해요. 그러니 우리 문화를 높이고 있어요.',
        choices: ['우리 문화', '다른 나라 문화', '어느 쪽도 높이지 않는다'],
        answer: 0,
        ifRight: '맞아요. 「우리 음식 말고는」이라는 말에서 우리 문화만 높이는 것이 보여요.',
        ifWrong: '친구의 말에서 「우리」라는 말에 주목해 봐요. 무엇을 기준으로 삼고 있나요?',
        board: '높이는 것: 우리 문화',
      ),
      ElemTwoPassStep(
        ask: '둘째, 친구는 다른 나라 음식을 어떻게 보나요?',
        explain: '다음은 낮추는 것이에요. 친구는 다른 나라 음식을 「이상해」라고 해요. 다른 문화를 낮춰 보고 있어요.',
        choices: ['이상하다며 낮춰 본다', '우리 음식과 똑같이 존중한다', '그 나라의 사정을 먼저 알아본다'],
        answer: 0,
        ifRight: '맞아요. 다른 나라 음식을 「이상해」라고 낮춰 보고 있어요.',
        ifWrong: '친구는 다른 나라 음식에 대해 어떤 말을 했나요? 「이상해」는 높이는 말일까요?',
        board: '낮추는 것: 다른 나라 문화',
        figure: ElemExternalFigure('cu_stance', caption: '두 태도 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 태도의 이름과 문제는 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 우리 문화만 높이고 다른 문화를 낮추는 태도는 자문화 중심주의예요. 다른 문화를 무시하면 갈등이 생기고 고립될 수 있어요.',
        choices: ['자문화 중심주의이고 다른 문화를 무시해 갈등을 낳는다', '문화 사대주의이고 우리 문화의 정체성을 잃는다', '문화 상대주의이고 모든 문화를 이해한다'],
        answer: 0,
        ifRight: '맞아요. 우리 문화만 높이는 자문화 중심주의라서 갈등과 고립의 위험이 있어요. 그래서 답은 「자문화 중심주의이고 다른 문화를 무시해 갈등을 낳는다」예요.',
        ifWrong: '우리 것만 높이는지, 남의 것만 높이는지, 이해하려는지 앞의 두 답으로 이름을 골라 봐요.',
        board: '태도 이름: 자문화 중심주의 → 갈등 · 고립',
      ),
    ],
    handoff: '다른 방법으로 바람직한 태도를 거꾸로 찾아봐도 돼요. 친구가 「그 나라 음식은 환경과 역사 속에서 생긴 거야」라고 이해해 보려 했다면 문화 상대주의였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 문화의 의미 · 속성 → 2차시 문화가 다양한 까닭 · 문화를 바라보는 태도 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:cu_*` 그림이 비지 않게.
final MidSocMathStyle ms107MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs107Figures();
  return MidSocMathStyle(
    prereq: kMs107Prereq == null ? null : () => ms107Plan(kMs107Prereq!),
    unitId: 'ms1-07',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '문화의 의미', sub: '넓은 의미 · 좁은 의미 · 문화인 것', icon: Icons.diversity_3_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '문화의 속성', sub: '학습성 · 공유성 · 축적성 · 변동성 · 전체성', icon: Icons.layers_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '사촌의 젓가락질', sub: '두 번 풀이 → 직접 풀기', icon: Icons.restaurant_rounded, twoPass: _tpAttr),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '문화가 다양한 까닭', sub: '자연환경 · 인문 환경 · 종교', icon: Icons.public_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '문화를 바라보는 태도', sub: '자문화 · 사대주의 · 상대주의 · 보편 윤리', icon: Icons.balance_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '우리 음식 말고는 이상해', sub: '두 번 풀이 → 직접 풀기', icon: Icons.fastfood_rounded, twoPass: _tpStance),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '같은 사람 다른 문화', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs107QuizBank, practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms107Sources = {'lesson1': kMs107Lesson1, 'lesson2': kMs107Lesson2, 'solve1': kMs107Solve1, 'lesson3': kMs107Lesson3, 'lesson4': kMs107Lesson4, 'solve2': kMs107Solve2, 'wrap': kMs107Wrap};
