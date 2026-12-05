/// 중사2-01 인권과 헌법 — 수학학습소 흐름
/// (2차시: 인권의 의미와 인권 보장의 역사 · 헌법과 기본권 / 기본권 제한과 구제 · 근로자의 권리와 차별 + 최종정리).
///
/// 원고: ms201_sources.g.dart (content/*.md 에서 생성). 그림: ms201_figures.dart. 인과 장치: ms201_devices.dart.
/// 2022 개정 [9사(일사)06-01] 인권 침해 사례 · 기본권의 종류, [06-02] 기본권 제한의 요건과 한계 · 구제,
/// [06-03] 근로자의 권리와 침해 대처, [01-03] 갈등 · 차별 사례와 시민의 자질, [03-02] 민주주의의 발전 과정(인권 보장의 역사)을 다룬다.
/// 민주주의의 이념 · 기본 원리는 중사2-02(헌법과 국가 기관)에서 이미 다루므로 여기서는 겹치지 않게 그 단원으로 잇는다.
/// 교과서 밖(마그나 카르타 · 차티스트 운동 · 적극적 우대 조치)은 「보충 심화과정」 쪽에 둔다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms201_figures.dart';
import 'ms201_quiz.g.dart';
import 'ms201_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms201Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs201Figures();
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms201Plan(kMs201Lesson1);
ElemLessonPlan _l2() => ms201Plan(kMs201Lesson2);
ElemLessonPlan _l3() => ms201Plan(kMs201Lesson3);
ElemLessonPlan _l4() => ms201Plan(kMs201Lesson4);
ElemLessonPlan _s1() => ms201Plan(kMs201Solve1);
ElemLessonPlan _s2() => ms201Plan(kMs201Solve2);
ElemLessonPlan _wrap() => ms201Plan(kMs201Wrap);

/// 어려운 문제 ① 신호등을 놓아 달라는 편지(누가 누구에게 → 무엇을 바라나 → 이름 + 「아닌 것부터 지우기」 다른 방법).
final _tpPetition = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '학교 앞 큰길에 신호등이 없어 위험하다고 느낀 주민들이 구청에 「신호등을 설치해 주세요」라는 문서를 냈어요. 이렇게 국가 기관에 바라는 것을 문서로 요청하는 권리는 어떤 기본권에 속할까요?',
    answer: '청구권',
    explanation: '국가 기관에 바라는 것을 문서로 요청하는 권리는 청원권이에요. 청원권은 다른 권리를 지키는 수단인 청구권에 속해요.',
    figure: ElemExternalFigure('hr_rights5', caption: '국가에 바라는 것으로 나눈 기본권'),
  ),
  guide: ElemTwoPass(
    kind: '기본권 분류 · 누가 누구에게 → 무엇을 바라나 → 이름',
    asked: '주민들이 「쓴 권리」가 다섯 가지 가운데 어디에 속하는지 물어요.',
    data: '「구청에」, 「문서를 냈어요」, 「바라는 것을 요청」이라는 말이 중요해요. 신호등이나 안전이라는 말에 끌리지 않게 조심해요.',
    firstMove: '먼저 「누가 누구에게」 바라는지, 다음에 「무엇을」 하고 있는지 찾아요. 마지막에 다섯 가지 가운데 이름을 골라요.',
    figure: ElemExternalFigure('hr_rights5', caption: '다섯 가지가 국가에 바라는 것'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 누가 누구에게 바라고 있나요?',
        choices: ['주민이 국가 기관인 구청에', '구청이 주민에게', '주민이 다른 주민에게'],
        answer: 0,
        ifRight: '맞아요. 주민이 국가 기관에 무언가를 바라고 있어요. 기본권은 국가에 대해 가지는 권리라는 것과도 맞아요.',
        ifWrong: '문서를 낸 사람과 받은 곳을 다시 봐요. 누가 누구에게 냈나요?',
        board: '누가 누구에게: 주민 → 구청(국가 기관)',
      ),
      ElemTwoPassStep(
        ask: '둘째, 주민들이 지금 「하고 있는 일」은 무엇인가요?',
        choices: ['바라는 것을 문서로 요청하기', '선거에서 투표하기', '국가의 간섭을 막기'],
        answer: 0,
        ifRight: '맞아요. 신호등이라는 내용보다 「문서로 요청한다」는 행동이 이 권리의 정체예요.',
        ifWrong: '주민들이 투표를 했나요? 무엇을 「냈다」고 했는지 봐요.',
        board: '하는 일: 문서로 요청 = 청원',
      ),
      ElemTwoPassStep(
        ask: '셋째, 문서로 요청하는 청원권은 다섯 가지 가운데 어디에 속할까요?',
        choices: ['청구권', '참정권', '사회권'],
        answer: 0,
        ifRight: '맞아요. 청원권은 국가에 요구해 다른 권리를 지키는 수단이라, 「지켜 줘」의 청구권이에요.',
        ifWrong: '청원권은 재판 청구권, 국가 배상 청구권과 한 식구예요. 국가에 「요구하는」 권리들이지요.',
        board: '이름: 청원권 → 청구권',
        figure: ElemExternalFigure('hr_rights5', caption: '「지켜 줘」의 청구권'),
      ),
    ],
    handoff: '다른 방법도 있어요. 아닌 것부터 지워 봐요. 투표하거나 대표가 된 게 아니니 참정권을 지우고, 국가가 생활을 마련해 준 게 아니라 「요청」만 했으니 사회권도 지워요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 공연장 관객을 절반으로(어떤 권리끼리 부딪치나 → 목적 · 법률 → 정도 · 본질 + 「위헌인 쌍둥이 사례와 견주기」 다른 방법).
final _tpLimit = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '감염병이 크게 번지자 국회가 만든 법률에 따라 정부가 두 주 동안 큰 공연장의 관객 수를 절반으로 줄였어요. 이 제한을 헌법에 비추어 판단하면?',
    answer: '헌법이 정한 조건을 지킨 제한이다',
    explanation: '공공복리를 위해 법률로, 기간과 인원을 정해 필요한 만큼만 줄였어요. 공연은 계속 열 수 있으니 본질도 지켰어요.',
    figure: ElemExternalFigure('hr_limit', args: ['4'], caption: '기본권 제한의 네 가지 조건'),
  ),
  guide: ElemTwoPass(
    kind: '기본권 제한 판단 · 부딪치는 권리 → 목적 · 법률 → 정도 · 본질',
    asked: '이 제한이 헌법 제37조 제2항의 조건을 지켰는지 물어요.',
    data: '「국회가 만든 법률에 따라」, 「두 주 동안」, 「절반으로」라는 말이 판단의 열쇠예요.',
    firstMove: '먼저 어떤 권리끼리 부딪치는지 봐요. 그다음 목적과 방법, 마지막에 정도와 본질을 하나씩 대어 봐요.',
    figure: ElemExternalFigure('hr_limit', args: ['1'], caption: '첫 조건부터 하나씩'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 여기서 부딪치는 것은 무엇과 무엇인가요?',
        choices: ['공연을 열고 볼 자유와 많은 사람의 건강', '선거권과 청원권', '근로자와 노동조합'],
        answer: 0,
        ifRight: '맞아요. 공연의 자유도 소중하지만, 많은 사람이 모이면 병이 퍼져 모두의 건강이 위험해져요.',
        ifWrong: '공연장에서 무엇이 걱정인지 떠올려 봐요. 병이 번지고 있었어요.',
        board: '부딪침: 공연의 자유 ↔ 모두의 건강',
      ),
      ElemTwoPassStep(
        ask: '둘째, 목적과 방법은 조건에 맞나요?',
        choices: ['모두의 건강을 위해 국회가 만든 법률로 했으니 맞다', '대통령이 직접 정하지 않아 틀렸다', '목적이 없으니 틀렸다'],
        answer: 0,
        ifRight: '맞아요. 공공복리라는 목적, 국회가 만든 법률이라는 방법을 모두 지켰어요.',
        ifWrong: '기본권 제한은 누가 만든 무엇으로 해야 했나요? 문제의 「국회가 만든 법률에 따라」를 봐요.',
        board: '목적 · 방법: 공공복리 · 법률 → 통과',
        figure: ElemExternalFigure('hr_limit', args: ['2'], caption: '목적과 방법'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 정도와 본질은 어떤가요?',
        choices: ['두 주 동안 절반만 줄여 필요한 만큼이고 공연은 열 수 있다', '공연을 영원히 금지했다', '관객을 한 명도 못 들어오게 했다'],
        answer: 0,
        ifRight: '맞아요. 기간과 인원을 정해 필요한 만큼만 줄였고, 공연 자체는 남겨 본질도 지켰어요. 네 조건을 모두 지켰으니 헌법에 맞는 제한이에요.',
        ifWrong: '문제에는 「두 주 동안」, 「절반으로」라고 했어요. 공연이 아예 사라졌나요?',
        board: '정도 · 본질: 필요한 만큼 · 공연은 남음 → 합헌',
        figure: ElemExternalFigure('hr_limit', args: ['4'], caption: '네 조건을 모두 통과'),
      ),
    ],
    handoff: '다른 방법으로 쌍둥이 사례와 견주어 봐도 돼요. 「법률 없이 대통령 명령으로 1년 동안 모든 공연 금지」였다면 방법도, 정도도, 본질도 무너져요. 두 사례가 어디서 갈리는지 보면 조건이 더 또렷해져요. 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 인권의 의미 · 역사 · 헌법과 기본권 → 2차시 기본권 제한 · 구제 · 근로자의 권리와 차별 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:hr_*` 그림이 비지 않게.
final MidSocMathStyle ms201MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs201Figures();
  return MidSocMathStyle(
    unitId: 'ms2-01',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '인권의 의미와 인권 보장의 역사', sub: '우리 곁의 침해 · 인권 넓히기', icon: Icons.history_edu_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '헌법과 기본권', sub: '최고법 · 기본권 다섯 가지', icon: Icons.menu_book_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '신호등을 놓아 달라는 편지', sub: '두 번 풀이 → 직접 풀기', icon: Icons.mark_email_read_rounded, twoPass: _tpPetition),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '기본권 제한과 인권 침해 구제', sub: '네 조건 · 만약 · 찾아갈 곳', icon: Icons.balance_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '근로자의 권리와 차별 없는 사회', sub: '함께 모이기 · 계약서 · 차등', icon: Icons.groups_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '공연장 관객을 절반으로', sub: '두 번 풀이 → 직접 풀기', icon: Icons.theater_comedy_rounded, twoPass: _tpLimit),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '인권에서 헌법, 나의 실천까지', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs201QuizBank, practiceAfter: const {}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms201Sources = {'lesson1': kMs201Lesson1, 'lesson2': kMs201Lesson2, 'solve1': kMs201Solve1, 'lesson3': kMs201Lesson3, 'lesson4': kMs201Lesson4, 'solve2': kMs201Solve2, 'wrap': kMs201Wrap};
