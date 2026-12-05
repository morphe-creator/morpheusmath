/// 중사1-04 산지 · 하천 · 해안 · 카르스트 · 화산 지형과 인간 — 수학학습소 흐름
/// (1차시: 산지 지형 · 하천 지형 / 2차시: 해안 지형 · 카르스트와 화산 지형 + 최종정리).
///
/// 원고: ms104_sources.g.dart (batch/content/ms104/*.md 에서 생성). 그림: ms104_figures.dart. 인과 장치: ms104_devices.dart.
/// 산지 · 하천 · 해안 · 카르스트 · 화산 지형이 만들어지는 과정과 주민 생활을 다룬다.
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
import 'ms104_figures.dart';
import 'ms104_quiz.g.dart';
import 'ms104_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms104Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs104Figures();
  registerMidSocUnitBranches(kMs104Branches, ms104Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms104Plan(kMs104Lesson1);
ElemLessonPlan _l2() => ms104Plan(kMs104Lesson2);
ElemLessonPlan _l3() => ms104Plan(kMs104Lesson3);
ElemLessonPlan _l4() => ms104Plan(kMs104Lesson4);
ElemLessonPlan _s1() => ms104Plan(kMs104Solve1);
ElemLessonPlan _s2() => ms104Plan(kMs104Solve2);
ElemLessonPlan _wrap() => ms104Plan(kMs104Wrap);

/// 어려운 문제 ① 낮고 완만한 우랄산맥(시기 → 깎인 시간 → 이름).
final _tpFold = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '우랄산맥은 아주 오래전에 만들어진 뒤 오랜 세월 비바람에 깎여 낮고 완만해요. 이런 산지를 무엇이라고 할까요?',
    answer: '고기 습곡 산지',
    explanation: '오래전에 만들어져 오래 깎여 낮고 완만한 산지는 고기 습곡 산지예요.',
    figure: ElemExternalFigure('lf_fold', caption: '신기 습곡 산지와 고기 습곡 산지'),
  ),
  guide: ElemTwoPass(
    kind: '산지 · 언제 만들어졌나 → 깎인 시간은 → 산지 이름',
    asked: '이 산지가 신기 습곡 산지인지 고기 습곡 산지인지 카르스트 지형인지 물어요.',
    data: '「아주 오래전」과 「낮고 완만」이 열쇠예요. 산이라는 말만 보고 높고 험한 산지로 고르지 않게 조심해요.',
    firstMove: '먼저 언제 만들어졌는지 찾아요. 다음에 깎인 시간을 보고, 마지막에 산지 이름을 말해요.',
    figure: ElemExternalFigure('lf_fold', caption: '먼저 두 산지부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 우랄산맥은 언제 만들어졌나요?',
        explain: '먼저 시기를 읽어요. 우랄산맥은 아주 오래전에 만들어졌어요.',
        choices: ['아주 오래전', '비교적 최근', '지금도 만들어지는 중'],
        answer: 0,
        ifRight: '맞아요. 아주 오래전에 만들어졌어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 언제 만들어졌다고 했나요?',
        board: '시기: 아주 오래전',
      ),
      ElemTwoPassStep(
        ask: '둘째, 그동안 비바람에 깎인 시간은 어땠나요?',
        explain: '다음은 깎인 시간을 봐요. 오랜 세월 비바람에 깎였어요.',
        choices: ['오래 깎였다', '짧게 깎였다', '전혀 깎이지 않았다'],
        answer: 0,
        ifRight: '맞아요. 오래 깎였어요.',
        ifWrong: '문제에서 「오랜 세월 비바람에 깎여」라고 했어요.',
        board: '깎인 시간: 오래',
        figure: ElemExternalFigure('lf_fold', caption: '깎인 시간 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 산지의 이름은 무엇인가요?',
        explain:
            '마지막으로 이름을 붙여요. 오래전에 만들어져 오래 깎여 낮고 완만한 산지는 고기 습곡 산지예요. 그래서 답은 고기 습곡 산지예요.',
        choices: ['고기 습곡 산지', '신기 습곡 산지', '카르스트 지형'],
        answer: 0,
        ifRight: '맞아요. 오래 깎여 낮고 완만한 산지는 고기 습곡 산지예요. 그래서 답은 「고기 습곡 산지」예요.',
        ifWrong: '앞에서 찾은 시기와 깎인 시간을 이름으로 바꿔 봐요.',
        board: '산지 이름: 고기 습곡 산지',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 비교적 최근에 만들어져 깎인 시간이 짧았다면 높고 험한 신기 습곡 산지였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 동굴과 움푹 꺼진 땅(암석 → 일어난 일 → 이름).
final _tpKarst = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '석회암이 이산화 탄소가 녹은 빗물과 지하수에 녹아 땅속에 동굴이 생기고 지표가 움푹 꺼졌어요. 이런 지형을 무엇이라고 할까요?',
    answer: '카르스트 지형',
    explanation: '석회암이 녹아 동굴과 돌리네가 생기는 지형은 카르스트 지형이에요.',
    figure: ElemExternalFigure('lf_karst', caption: '카르스트 지형'),
  ),
  guide: ElemTwoPass(
    kind: '카르스트 · 어떤 암석인가 → 무엇이 일어났나 → 지형 이름',
    asked: '이 지형이 카르스트 지형인지 삼각주인지 칼데라인지 물어요.',
    data: '「석회암」과 「녹아」가 열쇠예요. 동굴이라는 말에 끌려 해식 동굴로 고르지 않게 조심해요.',
    firstMove: '먼저 어떤 암석인지 찾아요. 다음에 무엇이 일어났는지 보고, 마지막에 지형 이름을 말해요.',
    figure: ElemExternalFigure('lf_karst', caption: '먼저 카르스트 지형부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 어떤 암석이 나오나요?',
        explain: '먼저 암석을 읽어요. 문제에 석회암이 나와요.',
        choices: ['석회암', '화강암', '화산재'],
        answer: 0,
        ifRight: '맞아요. 석회암이에요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 어떤 암석이라고 했나요?',
        board: '암석: 석회암',
      ),
      ElemTwoPassStep(
        ask: '둘째, 그 암석에 무슨 일이 일어났나요?',
        explain: '다음은 일어난 일을 봐요. 빗물과 지하수에 녹아 땅속에 동굴이 생기고 지표가 꺼졌어요.',
        choices: ['빗물과 지하수에 녹았다', '파도에 깎였다', '용암에 덮였다'],
        answer: 0,
        ifRight: '맞아요. 물에 녹았어요.',
        ifWrong: '문제에서 「빗물과 지하수에 녹아」라고 했어요.',
        board: '일: 물에 녹음',
        figure: ElemExternalFigure('lf_karst', caption: '녹아서 생기는 지형 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 지형의 이름은 무엇인가요?',
        explain:
            '마지막으로 이름을 붙여요. 석회암이 녹아 동굴과 돌리네가 생기는 지형은 카르스트 지형이에요. 그래서 답은 카르스트 지형이에요.',
        choices: ['카르스트 지형', '삼각주', '칼데라'],
        answer: 0,
        ifRight: '맞아요. 석회암이 녹아 생긴 지형은 카르스트 지형이에요. 그래서 답은 「카르스트 지형」이에요.',
        ifWrong: '앞에서 찾은 암석과 일어난 일을 이름으로 바꿔 봐요.',
        board: '지형 이름: 카르스트 지형',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 화산 분화구가 무너져 큰 웅덩이가 생겼다면 칼데라였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 산지 지형 · 하천 지형 → 2차시 해안 지형 · 카르스트와 화산 지형 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms104MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs104Figures();
  return MidSocMathStyle(
    prereq: kMs104Prereq == null ? null : () => ms104Plan(kMs104Prereq!),
    unitId: 'ms1-04',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '산지 지형과 생활',
          sub: '신기 · 고기 습곡 산지 · 이목',
          icon: Icons.landscape_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '하천 지형과 생활',
          sub: 'V자곡 · 범람원 · 삼각주',
          icon: Icons.waves_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '낮고 완만한 우랄산맥',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.terrain_rounded,
          twoPass: _tpFold,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '해안 지형과 생활',
          sub: '해식애 · 사빈 · 갯벌 · 피오르',
          icon: Icons.beach_access_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '카르스트와 화산 지형',
          sub: '석회 동굴 · 돌리네 · 칼데라 · 지열',
          icon: Icons.volcano_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '동굴과 움푹 꺼진 땅',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.explore_rounded,
          twoPass: _tpKarst,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '지형과 사람의 삶',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs104QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms104Sources = {
  'lesson1': kMs104Lesson1,
  'lesson2': kMs104Lesson2,
  'solve1': kMs104Solve1,
  'lesson3': kMs104Lesson3,
  'lesson4': kMs104Lesson4,
  'solve2': kMs104Solve2,
  'wrap': kMs104Wrap,
};
