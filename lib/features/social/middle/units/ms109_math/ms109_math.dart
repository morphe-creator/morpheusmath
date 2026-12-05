/// 중사1-09 인구 분포 · 인구 이동 · 인구 문제 — 수학학습소 흐름
/// (1차시: 세계의 인구 분포 · 우리나라의 인구 분포 / 2차시: 인구 이동 · 인구 변천과 인구 문제 + 최종정리).
///
/// 원고: ms109_sources.g.dart (batch/content/ms109/*.md 에서 생성). 그림: ms109_figures.dart. 인과 장치: ms109_devices.dart.
/// 인구 분포의 요인(자연적 · 인문 사회적), 인구 밀도, 우리나라 인구 분포 변화, 인구 이동의 요인(배출 · 흡인)과 이촌향도 · 국제 이동,
/// 인구 변천 모형 · 인구 피라미드, 개발도상국과 선진국의 인구 문제(저출산 · 고령화)를 다룬다.
/// 교과서 밖은 「보충 심화과정」 쪽에 둔다.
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
import 'ms109_figures.dart';
import 'ms109_quiz.g.dart';
import 'ms109_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms109Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs109Figures();
  registerMidSocUnitBranches(kMs109Branches, ms109Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms109Plan(kMs109Lesson1);
ElemLessonPlan _l2() => ms109Plan(kMs109Lesson2);
ElemLessonPlan _l3() => ms109Plan(kMs109Lesson3);
ElemLessonPlan _l4() => ms109Plan(kMs109Lesson4);
ElemLessonPlan _s1() => ms109Plan(kMs109Solve1);
ElemLessonPlan _s2() => ms109Plan(kMs109Solve2);
ElemLessonPlan _wrap() => ms109Plan(kMs109Wrap);

/// 어려운 문제 ① 새 공업 단지가 들어선 도시(일어난 일 → 자연인가 사람이 만든 것인가 → 요인 이름 + 「다른 요인이라면」 다른 방법).
final _tpFactor = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '바닷가의 한 도시에 큰 공업 단지와 새 항구가 생겨 일자리가 늘고 인구가 빠르게 늘었어요. 이 사례에서 인구가 모인 요인은 무엇일까요?',
    answer: '인문 사회적 요인',
    explanation: '공업 단지와 항구는 사람이 만든 조건이고, 이것이 일자리를 늘려 사람을 모아요. 그래서 인문 사회적 요인이에요.',
    figure: ElemExternalFigure('po_dist', caption: '인구가 많은 곳과 적은 곳'),
  ),
  guide: ElemTwoPass(
    kind: '인구 분포의 요인 · 일어난 일 → 자연인가 사람이 만든 것인가 → 요인 이름',
    asked: '이 도시에 인구가 모인 까닭이 자연적 요인인지 인문 사회적 요인인지 물어요.',
    data: '「공업 단지」와 「새 항구」가 열쇠예요. 바닷가라는 말에 끌려 자연적 요인이라고 고르지 않게 조심해요.',
    firstMove: '먼저 무슨 일이 일어났는지 찾아요. 다음에 그것이 자연 조건인지 사람이 만든 것인지 가르고, 마지막에 요인 이름을 말해요.',
    figure: ElemExternalFigure('po_dist', caption: '먼저 인구가 모이는 곳부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 이 도시에 어떤 일이 일어났나요?',
        explain: '먼저 일어난 일을 읽어요. 큰 공업 단지와 새 항구가 생겼고, 그래서 일자리가 늘고 인구가 늘었어요.',
        choices: ['공업 단지와 항구가 생겨 일자리가 늘었다', '큰 가뭄이 들어 농사를 지을 수 없었다', '기후가 갑자기 추워졌다'],
        answer: 0,
        ifRight: '맞아요. 공업 단지와 항구가 생겨 일자리가 늘었어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 어떤 시설이 생겼다고 했나요?',
        board: '일어난 일: 공업 단지와 항구가 생겨 일자리가 늘어남',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 일은 자연 조건인가요, 사람이 만든 것인가요?',
        explain: '다음은 가르기예요. 공업 단지와 항구는 사람이 지은 시설이에요. 원래 있던 기후나 지형이 아니에요.',
        choices: ['사람이 만든 것', '원래 있던 자연 조건', '둘 다 아니다'],
        answer: 0,
        ifRight: '맞아요. 공업 단지와 항구는 사람이 만든 시설이에요.',
        ifWrong: '공업 단지와 항구를 누가 만들었는지 생각해 봐요. 원래 있던 걸까요?',
        board: '가르기: 사람이 만든 것',
        figure: ElemExternalFigure('po_dist', caption: '자연과 사람이 만든 것 가르기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 요인의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 사람이 만든 일자리와 교통 조건은 인문 사회적 요인이에요. 그래서 답은 인문 사회적 요인이에요.',
        choices: ['인문 사회적 요인', '자연적 요인', '요인이 아니다'],
        answer: 0,
        ifRight: '맞아요. 사람이 만든 조건은 인문 사회적 요인이에요. 그래서 답은 「인문 사회적 요인」이에요.',
        ifWrong: '앞에서 가른 것을 이름으로 바꿔 봐요. 사람이 만든 조건의 이름이에요.',
        board: '요인 이름: 인문 사회적 요인',
      ),
    ],
    handoff: '다른 방법으로 거꾸로 생각해 봐도 돼요. 만약 이 도시에 공업 단지가 없고 따뜻한 기후와 넓은 평야만 있었다면 자연적 요인이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 내전을 피해 떠난 가족(일어난 일 → 떠나는 곳인가 가는 곳인가 → 요인 이름 + 「반대 요인」 다른 방법).
final _tpMove = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '한 나라에서 내전이 오래 이어져 많은 가족이 이웃 나라로 떠났어요. 이 사례에서 사람들이 고향을 떠난 요인은 무엇일까요?',
    answer: '배출 요인',
    explanation: '내전은 살던 곳의 어려움이라 사람을 떠나게 밀어내요. 그래서 배출 요인이에요.',
    figure: ElemExternalFigure('po_force', caption: '배출 요인과 흡인 요인'),
  ),
  guide: ElemTwoPass(
    kind: '인구 이동의 요인 · 일어난 일 → 떠나는 곳인가 가는 곳인가 → 요인 이름',
    asked: '고향을 떠난 까닭이 배출 요인인지 흡인 요인인지 물어요.',
    data: '「내전」과 「떠났어요」가 열쇠예요. 이웃 나라로 갔다는 말에 끌려 흡인 요인이라고 고르지 않게 조심해요.',
    firstMove: '먼저 무슨 일이 일어났는지 찾아요. 다음에 그 일이 떠나는 곳의 일인지 가는 곳의 일인지 가르고, 마지막에 요인 이름을 말해요.',
    figure: ElemExternalFigure('po_force', caption: '먼저 두 요인부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 이 가족에게 어떤 일이 일어났나요?',
        explain: '먼저 일어난 일을 읽어요. 내전이 오래 이어졌고, 가족들은 고향을 떠났어요.',
        choices: ['고향에 내전이 오래 이어졌다', '이웃 나라에 일자리가 많아졌다', '고향에 새 학교가 생겼다'],
        answer: 0,
        ifRight: '맞아요. 고향에서 내전이 이어졌어요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 어디에서 어떤 일이 이어졌나요?',
        board: '일어난 일: 고향에 내전이 이어짐',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 일은 떠나는 곳의 일인가요, 가는 곳의 일인가요?',
        explain: '다음은 가르기예요. 내전은 고향에서 일어난 일이에요. 살던 곳의 어려움이에요.',
        choices: ['떠나는 곳(살던 곳)의 일', '가는 곳(새로운 곳)의 일', '어느 곳도 아니다'],
        answer: 0,
        ifRight: '맞아요. 내전은 살던 곳의 어려움이에요.',
        ifWrong: '내전이 일어난 곳이 어디인지 다시 봐요. 가려는 곳일까요?',
        board: '가르기: 떠나는 곳의 어려움',
        figure: ElemExternalFigure('po_force', caption: '떠나는 곳과 가는 곳 가르기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 요인의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 살던 곳에서 사람을 떠나게 밀어내는 요인은 배출 요인이에요. 그래서 답은 배출 요인이에요.',
        choices: ['배출 요인', '흡인 요인', '요인이 아니다'],
        answer: 0,
        ifRight: '맞아요. 살던 곳의 어려움은 배출 요인이에요. 그래서 답은 「배출 요인」이에요.',
        ifWrong: '앞에서 가른 것을 이름으로 바꿔 봐요. 밀어내는 요인의 이름이에요.',
        board: '요인 이름: 배출 요인',
      ),
    ],
    handoff: '다른 방법으로 반대로 생각해 봐도 돼요. 만약 이웃 나라에 일자리가 많고 높은 임금을 준다는 소식이었다면 흡인 요인이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 세계와 우리나라의 인구 분포 → 2차시 인구 이동 · 인구 변천과 인구 문제 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:po_*` 그림이 비지 않게.
final MidSocMathStyle ms109MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs109Figures();
  return MidSocMathStyle(
    prereq: kMs109Prereq == null ? null : () => ms109Plan(kMs109Prereq!),
    unitId: 'ms1-09',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '세계의 인구 분포', sub: '자연적 요인 · 인문 사회적 요인 · 인구 밀도', icon: Icons.public_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '우리나라의 인구 분포', sub: '산업화 · 수도권 · 촌락의 고령화', icon: Icons.location_city_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '새 공업 단지가 생긴 도시', sub: '두 번 풀이 → 직접 풀기', icon: Icons.factory_rounded, twoPass: _tpFactor),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '인구 이동', sub: '배출 요인 · 흡인 요인 · 이촌향도 · 국제 이동', icon: Icons.directions_walk_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '인구 변천과 인구 문제', sub: '인구 변천 · 인구 피라미드 · 저출산 · 고령화', icon: Icons.stacked_bar_chart_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '내전을 피해 떠난 가족', sub: '두 번 풀이 → 직접 풀기', icon: Icons.luggage_rounded, twoPass: _tpMove),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '사람이 모이고 움직이는 까닭', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs109QuizBank, practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms109Sources = {'lesson1': kMs109Lesson1, 'lesson2': kMs109Lesson2, 'solve1': kMs109Solve1, 'lesson3': kMs109Lesson3, 'lesson4': kMs109Lesson4, 'solve2': kMs109Solve2, 'wrap': kMs109Wrap};
