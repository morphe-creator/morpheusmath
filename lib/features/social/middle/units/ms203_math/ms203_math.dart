/// 중사2-03 정치 과정과 시민 참여 — 수학학습소 흐름
/// (1차시: 정치 과정 · 정치 주체 / 2차시: 선거의 4대 원칙과 공정 선거 · 지방 자치와 주민 참여 + 최종정리).
///
/// 원고: ms203_sources.g.dart (batch/content/ms203/*.md 에서 생성). 그림: ms203_figures.dart. 인과 장치: ms203_devices.dart.
/// 정치 과정(투입 · 정책 결정 · 산출 · 환류), 정당 · 이익 집단 · 시민 단체 · 언론, 선거의 4대 원칙과 공정 선거 제도, 지방 자치와 주민 참여를 다룬다.
/// 교과서 밖은 「심화과정」 쪽에 둔다.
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
import 'ms203_figures.dart';
import 'ms203_quiz.g.dart';
import 'ms203_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms203Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs203Figures();
  registerMidSocUnitBranches(kMs203Branches, ms203Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms203Plan(kMs203Lesson1);
ElemLessonPlan _l2() => ms203Plan(kMs203Lesson2);
ElemLessonPlan _l3() => ms203Plan(kMs203Lesson3);
ElemLessonPlan _l4() => ms203Plan(kMs203Lesson4);
ElemLessonPlan _s1() => ms203Plan(kMs203Solve1);
ElemLessonPlan _s2() => ms203Plan(kMs203Solve2);
ElemLessonPlan _wrap() => ms203Plan(kMs203Wrap);

/// 어려운 문제 ① 쌀값을 요구하는 농민 모임(무엇을 위해 → 후보를 내나 → 단체 이름 + 「반대 단체」 다른 방법).
final _tpActor = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '농민들이 모여 쌀값을 안정시켜 달라고 정부에 요구해요. 이 모임은 선거에 후보를 내지 않고 농민의 이익을 위해 활동해요. 이 모임은 무엇일까요?',
    answer: '이익 집단',
    explanation: '자기 집단의 특수한 이익을 위해 정책에 영향을 주려는 단체는 이익 집단이에요.',
    figure: ElemExternalFigure('pp_actors', caption: '정치에 참여하는 네 주체'),
  ),
  guide: ElemTwoPass(
    kind: '정치 주체 · 무엇을 위해 활동하나 → 후보를 내나 → 단체 이름',
    asked: '이 모임이 정당인지 이익 집단인지 시민 단체인지 물어요.',
    data: '「농민의 이익」과 「후보를 내지 않아요」가 열쇠예요. 정부에 요구한다는 말에 끌려 정당이라고 고르지 않게 조심해요.',
    firstMove: '먼저 무엇을 위해 활동하는지 찾아요. 다음에 선거에 후보를 내는지 보고, 마지막에 단체 이름을 말해요.',
    figure: ElemExternalFigure('pp_actors', caption: '먼저 정치에 참여하는 네 주체부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 이 모임은 무엇을 위해 활동하나요?',
        explain: '먼저 목적을 읽어요. 농민들이 쌀값을 안정시켜 달라고 정부에 요구해요. 농민이라는 한 집단의 이익을 위한 활동이에요.',
        choices: ['농민 집단의 이익을 위해', '모든 국민의 공공 이익을 위해', '정권을 잡기 위해'],
        answer: 0,
        ifRight: '맞아요. 농민이라는 집단의 이익을 위해 활동해요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 누구의 이익을 위한 요구인가요?',
        board: '목적: 농민 집단의 이익',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 모임은 선거에 후보를 내나요?',
        explain: '다음은 후보를 내는지 봐요. 문제에서 선거에 후보를 내지 않는다고 했어요. 정권을 잡으려는 모임이 아니에요.',
        choices: ['후보를 내지 않는다', '후보를 내서 정권을 잡으려 한다', '정부 기관이다'],
        answer: 0,
        ifRight: '맞아요. 후보를 내지 않아요.',
        ifWrong: '문제에서 「후보를 내지 않고」라고 했어요.',
        board: '후보: 내지 않음',
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 모임의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 집단의 이익을 위해 활동하고 후보를 내지 않는 모임은 이익 집단이에요. 그래서 답은 이익 집단이에요.',
        choices: ['이익 집단', '정당', '시민 단체'],
        answer: 0,
        ifRight: '맞아요. 집단의 이익을 위한 모임은 이익 집단이에요. 그래서 답은 「이익 집단」이에요.',
        ifWrong: '앞에서 찾은 목적과 후보 여부를 이름으로 바꿔 봐요.',
        board: '단체 이름: 이익 집단',
      ),
    ],
    handoff: '다른 방법으로 반대로 생각해 봐도 돼요. 만약 정권을 잡으려고 후보를 냈다면 정당이었을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 대리 투표 금지(어떤 일 → 무엇을 지키나 → 원칙 이름 + 「다른 원칙」 다른 방법).
final _tpRules = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '투표할 때 가족이 대신 투표소에 가서 표를 찍어 주는 것을 금지해요. 이 금지가 지키려는 선거 원칙은 무엇일까요?',
    answer: '직접 선거',
    explanation: '선거인이 자신이 직접 투표해야 한다는 원칙이 직접 선거예요.',
    figure: ElemExternalFigure('pp_four', caption: '선거의 4대 원칙'),
  ),
  guide: ElemTwoPass(
    kind: '선거 원칙 · 어떤 일이 있나 → 무엇을 지키려나 → 원칙 이름',
    asked: '이 금지가 보통 선거인지 평등 선거인지 직접 선거인지 비밀 선거인지 물어요.',
    data: '「가족이 대신」과 「금지」가 열쇠예요. 투표를 둘러싼 말에 끌려 비밀 선거라고 고르지 않게 조심해요.',
    firstMove: '먼저 어떤 일이 있는지 찾아요. 다음에 무엇을 지키려는지 보고, 마지막에 원칙 이름을 말해요.',
    figure: ElemExternalFigure('pp_four', caption: '먼저 선거의 4대 원칙부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 어떤 일을 금지하나요?',
        explain: '먼저 어떤 일인지 읽어요. 가족이 대신 투표소에 가서 표를 찍어 주는 일, 즉 대리 투표를 금지해요.',
        choices: ['대신 투표해 주는 일', '재산이 많은 사람이 표를 더 받는 일', '투표소에 입장하는 일'],
        answer: 0,
        ifRight: '맞아요. 대리 투표를 금지해요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 누가 누구 대신 표를 찍나요?',
        board: '일: 대리 투표 금지',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 금지로 무엇을 지키려 하나요?',
        explain: '다음은 지키려는 것을 봐요. 투표는 선거인 자신이 직접 해야 한다는 뜻을 지켜요.',
        choices: ['선거인이 자신이 직접 투표하는 것', '누구에게나 같은 가치의 표를 주는 것', '누구를 뽑았는지 숨기는 것'],
        answer: 0,
        ifRight: '맞아요. 자신이 직접 투표하게 지켜요.',
        ifWrong: '대신 투표를 막으면 누가 투표하게 되는지 생각해 봐요.',
        board: '지키는 것: 자신이 직접 투표',
        figure: ElemExternalFigure('pp_four', caption: '무엇을 지키는지 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 원칙의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 선거인이 자신이 직접 투표하게 하는 원칙은 직접 선거예요. 그래서 답은 직접 선거예요.',
        choices: ['직접 선거', '비밀 선거', '평등 선거'],
        answer: 0,
        ifRight: '맞아요. 자신이 직접 투표하는 원칙은 직접 선거예요. 그래서 답은 「직접 선거」예요.',
        ifWrong: '앞에서 찾은 지키려는 것을 이름으로 바꿔 봐요.',
        board: '원칙 이름: 직접 선거',
      ),
    ],
    handoff: '다른 방법으로 반대로 생각해 봐도 돼요. 만약 누구를 뽑았는지 알 수 없게 하려는 금지였다면 비밀 선거였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 정치 과정 · 정치 주체 → 2차시 선거와 공정 선거 · 지방 자치와 주민 참여 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms203MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs203Figures();
  return MidSocMathStyle(
    prereq: kMs203Prereq == null ? null : () => ms203Plan(kMs203Prereq!),
    unitId: 'ms2-03',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '정치 과정', sub: '투입 · 정책 결정 · 산출 · 환류', icon: Icons.sync_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '정당 · 이익 집단 · 시민 단체 · 언론', sub: '목적 · 후보를 내는지 · 역할', icon: Icons.groups_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '쌀값을 요구하는 농민 모임', sub: '두 번 풀이 → 직접 풀기', icon: Icons.agriculture_rounded, twoPass: _tpActor),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '선거의 4대 원칙과 공정 선거', sub: '보통 · 평등 · 직접 · 비밀 · 선거 제도', icon: Icons.how_to_vote_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '지방 자치와 주민 참여', sub: '단체장 · 지방 의회 · 주민 참여 제도', icon: Icons.location_city_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '대리 투표를 금지하는 원칙', sub: '두 번 풀이 → 직접 풀기', icon: Icons.fact_check_rounded, twoPass: _tpRules),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '정치에 참여하는 시민', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs203QuizBank, practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms203Sources = {'lesson1': kMs203Lesson1, 'lesson2': kMs203Lesson2, 'solve1': kMs203Solve1, 'lesson3': kMs203Lesson3, 'lesson4': kMs203Lesson4, 'solve2': kMs203Solve2, 'wrap': kMs203Wrap};
