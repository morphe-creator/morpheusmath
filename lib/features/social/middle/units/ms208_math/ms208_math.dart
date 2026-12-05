/// 중사2-08 일상생활과 법 — 수학학습소 흐름
/// (1차시: 법의 의미와 목적 · 민법 / 2차시: 형법 · 사회법과 재판 + 최종정리).
///
/// 원고: ms208_sources.g.dart (batch/content/ms208/*.md 에서 생성). 그림: ms208_figures.dart. 인과 장치: ms208_devices.dart.
/// 법의 의미와 목적, 민법 · 형법 · 사회법, 재판의 종류와 3심제를 다룬다.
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
import 'ms208_figures.dart';
import 'ms208_quiz.g.dart';
import 'ms208_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms208Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs208Figures();
  registerMidSocUnitBranches(kMs208Branches, ms208Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms208Plan(kMs208Lesson1);
ElemLessonPlan _l2() => ms208Plan(kMs208Lesson2);
ElemLessonPlan _l3() => ms208Plan(kMs208Lesson3);
ElemLessonPlan _l4() => ms208Plan(kMs208Lesson4);
ElemLessonPlan _s1() => ms208Plan(kMs208Solve1);
ElemLessonPlan _s2() => ms208Plan(kMs208Solve2);
ElemLessonPlan _wrap() => ms208Plan(kMs208Wrap);

/// 어려운 문제 ① 보호자 동의 없는 계약(누가 → 동의 → 결과).
final _tpMinor = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '중학생이 보호자의 동의 없이 비싼 휴대폰을 사는 계약을 맺었어요. 이 계약은 원칙적으로 어떻게 될까요?',
    answer: '취소할 수 있다',
    explanation: '법정 대리인의 동의 없이 맺은 미성년자의 계약은 원칙적으로 취소할 수 있어요.',
    figure: ElemExternalFigure('lw_civil', caption: '민법의 세 가지'),
  ),
  guide: ElemTwoPass(
    kind: '계약 · 누가 계약했나 → 동의가 있었나 → 결과',
    asked: '이 계약이 취소되는지 유효한지 법원이 정하는지 물어요.',
    data: '「중학생」과 「동의 없이」가 열쇠예요. 계약이라는 말만 보고 무조건 지켜야 한다고 고르지 않게 조심해요.',
    firstMove: '먼저 누가 계약했는지 찾아요. 다음에 동의가 있었는지 보고, 마지막에 결과를 말해요.',
    figure: ElemExternalFigure('lw_civil', caption: '먼저 민법부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 누가 계약했나요?',
        explain: '먼저 계약한 사람을 읽어요. 미성년자가 계약했어요.',
        choices: ['중학생(미성년자)', '성인', '회사'],
        answer: 0,
        ifRight: '맞아요. 미성년자가 계약했어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 누가 계약했다고 했나요?',
        board: '계약한 사람: 미성년자',
      ),
      ElemTwoPassStep(
        ask: '둘째, 보호자의 동의가 있었나요?',
        explain: '다음은 동의를 봐요. 보호자의 동의 없이 맺었어요.',
        choices: ['동의가 없었다', '동의가 있었다', '법원이 허락했다'],
        answer: 0,
        ifRight: '맞아요. 동의가 없었어요.',
        ifWrong: '문제에서 「보호자의 동의 없이」라고 했어요.',
        board: '동의: 없음',
        figure: ElemExternalFigure('lw_civil', caption: '동의에 따른 결과 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 계약은 어떻게 되나요?',
        explain:
            '마지막으로 결과를 말해요. 법정 대리인의 동의 없이 맺은 미성년자의 계약은 원칙적으로 취소할 수 있어요. 그래서 답은 취소할 수 있다예요.',
        choices: ['취소할 수 있다', '무조건 유효하다', '법원이 대신 정한다'],
        answer: 0,
        ifRight: '맞아요. 동의 없는 미성년자의 계약은 취소할 수 있어요. 그래서 답은 「취소할 수 있다」예요.',
        ifWrong: '앞에서 찾은 계약한 사람과 동의를 결과로 바꿔 봐요.',
        board: '결과: 취소할 수 있다',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 성인이 스스로 맺은 계약이었다면 성립한 계약이라 지켜야 했을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 층간 소음 보상 다툼(다툼 → 범죄 여부 → 재판 이름).
final _tpCourt = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '이웃과 층간 소음 피해 보상 문제로 다투고 있어요. 이 다툼을 가리는 재판은 무엇일까요?',
    answer: '민사 재판',
    explanation: '개인 사이의 재산 다툼은 민사 재판에서 가려요.',
    figure: ElemExternalFigure('lw_court', caption: '재판의 종류'),
  ),
  guide: ElemTwoPass(
    kind: '재판 · 무슨 다툼인가 → 범죄인가 → 재판 이름',
    asked: '이 다툼이 민사 재판인지 형사 재판인지 행정 재판인지 물어요.',
    data: '「이웃」과 「피해 보상」이 열쇠예요. 소음이라는 말에 끌려 형사 재판으로 고르지 않게 조심해요.',
    firstMove: '먼저 무슨 다툼인지 찾아요. 다음에 범죄인지 보고, 마지막에 재판 이름을 말해요.',
    figure: ElemExternalFigure('lw_court', caption: '먼저 재판의 종류부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 무슨 다툼인가요?',
        explain: '먼저 다툼의 내용을 읽어요. 이웃 사이의 피해 보상 문제예요.',
        choices: ['개인 사이의 보상 다툼', '범죄와 형벌 문제', '행정 처분 문제'],
        answer: 0,
        ifRight: '맞아요. 개인 사이의 보상 다툼이에요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 누구와 무엇으로 다투나요?',
        board: '다툼: 개인 사이 보상',
      ),
      ElemTwoPassStep(
        ask: '둘째, 범죄와 형벌을 가리는 일인가요?',
        explain: '다음은 범죄인지 봐요. 보상 문제이고 형벌을 정하는 일은 아니에요.',
        choices: ['범죄가 아니다', '범죄이다', '알 수 없다'],
        answer: 0,
        ifRight: '맞아요. 범죄가 아니라 보상 문제예요.',
        ifWrong: '문제에서 「피해 보상」이라고 했어요.',
        board: '범죄: 아님',
        figure: ElemExternalFigure('lw_court', caption: '다툼에 따른 재판 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 이 재판의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 개인 사이의 재산 다툼은 민사 재판에서 가려요. 그래서 답은 민사 재판이에요.',
        choices: ['민사 재판', '형사 재판', '행정 재판'],
        answer: 0,
        ifRight: '맞아요. 개인 사이의 재산 다툼은 민사 재판이에요. 그래서 답은 「민사 재판」이에요.',
        ifWrong: '앞에서 찾은 다툼과 범죄 여부를 이름으로 바꿔 봐요.',
        board: '재판 이름: 민사 재판',
      ),
    ],
    handoff:
        '다른 방법으로 반대로 생각해 봐도 돼요. 만약 남의 물건을 훔친 사람의 유죄를 가리는 일이었다면 형사 재판이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 법의 의미 · 민법 → 2차시 형법 · 사회법과 재판 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms208MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs208Figures();
  return MidSocMathStyle(
    prereq: kMs208Prereq == null ? null : () => ms208Plan(kMs208Prereq!),
    unitId: 'ms2-08',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '법의 의미와 목적',
          sub: '사회 규범 · 강제력 · 정의 실현',
          icon: Icons.balance_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '민법',
          sub: '계약 · 미성년자 보호 · 불법 행위',
          icon: Icons.handshake_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '보호자 동의 없는 계약',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.phone_android_rounded,
          twoPass: _tpMinor,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '형법',
          sub: '죄형 법정주의 · 형벌 · 형사 미성년자',
          icon: Icons.gavel_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '사회법과 재판',
          sub: '노동법 · 재판의 종류 · 3심제',
          icon: Icons.account_balance_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '층간 소음 보상 다툼',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.apartment_rounded,
          twoPass: _tpCourt,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '법과 우리의 생활',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs208QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms208Sources = {
  'lesson1': kMs208Lesson1,
  'lesson2': kMs208Lesson2,
  'solve1': kMs208Solve1,
  'lesson3': kMs208Lesson3,
  'lesson4': kMs208Lesson4,
  'solve2': kMs208Solve2,
  'wrap': kMs208Wrap,
};
