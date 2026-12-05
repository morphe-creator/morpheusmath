/// 중사2-09 사회화와 사회 집단, 사회 계층과 이동 — 수학학습소 흐름
/// (1차시: 사회화 · 지위와 역할 / 2차시: 사회 집단 · 사회 계층과 이동 + 최종정리).
///
/// 원고: ms209_sources.g.dart (batch/content/ms209/*.md 에서 생성). 그림: ms209_figures.dart. 인과 장치: ms209_devices.dart.
/// 사회화, 지위와 역할, 사회 집단, 사회 계층과 사회 이동을 다룬다.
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
import 'ms209_figures.dart';
import 'ms209_quiz.g.dart';
import 'ms209_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms209Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs209Figures();
  registerMidSocUnitBranches(kMs209Branches, ms209Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms209Plan(kMs209Lesson1);
ElemLessonPlan _l2() => ms209Plan(kMs209Lesson2);
ElemLessonPlan _l3() => ms209Plan(kMs209Lesson3);
ElemLessonPlan _l4() => ms209Plan(kMs209Lesson4);
ElemLessonPlan _s1() => ms209Plan(kMs209Solve1);
ElemLessonPlan _s2() => ms209Plan(kMs209Solve2);
ElemLessonPlan _wrap() => ms209Plan(kMs209Wrap);

/// 어려운 문제 ① 학생회장과 병간호(지위 → 역할 → 이름).
final _tpConflict = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '한 학생은 학생회장이면서 아픈 가족을 돌봐야 해서 학생회 회의와 병간호가 겹쳐 고민해요. 이 상황은 무엇일까요?',
    answer: '역할 갈등',
    explanation: '두 지위의 역할이 동시에 부딪치면 역할 갈등이에요.',
    figure: ElemExternalFigure('sg_status', caption: '지위와 역할'),
  ),
  guide: ElemTwoPass(
    kind: '역할 · 몇 가지 지위인가 → 역할이 부딪치나 → 이름',
    asked: '이 상황이 귀속 지위인지 재사회화인지 역할 갈등인지 물어요.',
    data: '「회의와 병간호가 겹쳐」가 열쇠예요. 학생회장이라는 말만 보고 성취 지위로 고르지 않게 조심해요.',
    firstMove: '먼저 몇 가지 지위인지 찾아요. 다음에 역할이 부딪치는지 보고, 마지막에 이름을 말해요.',
    figure: ElemExternalFigure('sg_status', caption: '먼저 지위와 역할부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 이 학생은 몇 가지 지위를 가졌나요?',
        explain: '먼저 지위를 읽어요. 반 회장이면서 가족을 돌보는 사람, 두 가지예요.',
        choices: ['지위가 둘이다', '지위가 하나다', '지위가 없다'],
        answer: 0,
        ifRight: '맞아요. 지위가 둘이에요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 어떤 자리가 나오나요?',
        board: '지위: 둘',
      ),
      ElemTwoPassStep(
        ask: '둘째, 두 역할이 부딪치나요?',
        explain: '다음은 역할을 봐요. 반 회의와 병간호가 같은 때에 겹쳐요.',
        choices: ['동시에 부딪친다', '서로 아무 상관없다', '하나만 요구된다'],
        answer: 0,
        ifRight: '맞아요. 동시에 부딪쳐요.',
        ifWrong: '문제에서 「겹쳐 고민해요」라고 했어요.',
        board: '역할: 부딪침',
        figure: ElemExternalFigure('sg_status', caption: '지위와 역할 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 상황의 이름은 무엇인가요?',
        explain:
            '마지막으로 이름을 붙여요. 두 지위의 역할이 동시에 부딪치는 상황은 역할 갈등이에요. 그래서 답은 역할 갈등이에요.',
        choices: ['역할 갈등', '귀속 지위', '재사회화'],
        answer: 0,
        ifRight: '맞아요. 역할이 부딪치면 역할 갈등이에요. 그래서 답은 「역할 갈등」이에요.',
        ifWrong: '앞에서 찾은 지위와 부딪침을 이름으로 바꿔 봐요.',
        board: '이름: 역할 갈등',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 역할이 서로 부딪치지 않고 하나씩 차례로 할 수 있었다면 역할 갈등이 아니었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 은행원의 직업 바꾸기(수준 → 변화 → 이동 이름).
final _tpMove = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '한 은행원이 비슷한 수준의 월급을 받는 공무원으로 직업을 바꾸었어요. 이 사회 이동은 무엇일까요?',
    answer: '수평 이동',
    explanation: '비슷한 수준에서 옮겼으니 수평 이동이에요.',
    figure: ElemExternalFigure('sg_move', caption: '사회 이동의 종류'),
  ),
  guide: ElemTwoPass(
    kind: '이동 · 수준이 달라졌나 → 누구의 변화인가 → 이동 이름',
    asked: '이 이동이 수직 이동인지 수평 이동인지 세대 간 이동인지 물어요.',
    data: '「비슷한 수준」이 열쇠예요. 직업을 바꾼다는 말만 보고 수직 이동으로 고르지 않게 조심해요.',
    firstMove: '먼저 수준이 달라졌는지 찾아요. 다음에 누구의 변화인지 보고, 마지막에 이동 이름을 말해요.',
    figure: ElemExternalFigure('sg_move', caption: '먼저 이동의 종류부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 계층의 수준이 달라졌나요?',
        explain: '먼저 수준을 읽어요. 비슷한 수준의 월급을 받는 직업으로 옮겼어요.',
        choices: ['비슷한 수준이다', '훨씬 높아졌다', '훨씬 낮아졌다'],
        answer: 0,
        ifRight: '맞아요. 비슷한 수준이에요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 월급 수준이 어떻게 되었나요?',
        board: '수준: 비슷함',
      ),
      ElemTwoPassStep(
        ask: '둘째, 누구의 변화인가요?',
        explain: '다음은 누구의 변화인지 봐요. 한 은행원 한 사람 안에서 일어난 변화예요.',
        choices: ['한 사람의 변화', '부모와 자녀 사이', '두 나라 사이'],
        answer: 0,
        ifRight: '맞아요. 한 사람의 변화예요.',
        ifWrong: '문제에서 「한 은행원이」라고 했어요.',
        board: '변화: 한 사람',
        figure: ElemExternalFigure('sg_move', caption: '이동의 종류 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 이동의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 같은 수준에서 옮기는 이동은 수평 이동이에요. 그래서 답은 수평 이동이에요.',
        choices: ['수평 이동', '수직 이동', '세대 간 이동'],
        answer: 0,
        ifRight: '맞아요. 같은 수준에서 옮기면 수평 이동이에요. 그래서 답은 「수평 이동」이에요.',
        ifWrong: '앞에서 찾은 수준과 변화를 이름으로 바꿔 봐요.',
        board: '이동 이름: 수평 이동',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 월급 수준이 훨씬 높아졌다면 수직 이동이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 사회화 · 지위와 역할 → 2차시 사회 집단 · 계층과 이동 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms209MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs209Figures();
  return MidSocMathStyle(
    prereq: kMs209Prereq == null ? null : () => ms209Plan(kMs209Prereq!),
    unitId: 'ms2-09',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '사회화와 사회화 기관',
          sub: '재사회화 · 1차 · 2차 사회화 기관',
          icon: Icons.school_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '지위와 역할',
          sub: '귀속 · 성취 지위 · 역할 갈등',
          icon: Icons.badge_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '학생회장과 병간호',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.event_busy_rounded,
          twoPass: _tpConflict,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '사회 집단',
          sub: '1차 · 2차 집단 · 준거 집단',
          icon: Icons.groups_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '사회 계층과 사회 이동',
          sub: '수직 · 수평 · 세대 간 이동',
          icon: Icons.stairs_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '은행원의 직업 바꾸기',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.swap_horiz_rounded,
          twoPass: _tpMove,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '사회화와 사회 한눈에',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs209QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms209Sources = {
  'lesson1': kMs209Lesson1,
  'lesson2': kMs209Lesson2,
  'solve1': kMs209Solve1,
  'lesson3': kMs209Lesson3,
  'lesson4': kMs209Lesson4,
  'solve2': kMs209Solve2,
  'wrap': kMs209Wrap,
};
