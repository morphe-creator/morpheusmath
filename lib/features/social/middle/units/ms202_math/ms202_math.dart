/// 중사2-02 헌법과 국가 기관 — 수학학습소 흐름(2차시: 민주주의와 국회 / 정부와 법원 + 최종정리).
///
/// 원고: ms202_sources.g.dart (content/*.md 에서 생성). 그림: ms202_figures.dart. 인과 장치: ms202_devices.dart.
/// 2022 개정 [9사(일사)07-01~03] 정부 형태 · 입법 과정 · 법원 · 헌법재판소, [9사(일사)03-01~03] 민주주의와 시민을 함께 다룬다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms202_figures.dart';
import 'ms202_quiz.g.dart';
import 'ms202_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms202Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs202Figures();
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms202Plan(kMs202Lesson1);
ElemLessonPlan _l2() => ms202Plan(kMs202Lesson2);
ElemLessonPlan _l3() => ms202Plan(kMs202Lesson3);
ElemLessonPlan _l4() => ms202Plan(kMs202Lesson4);
ElemLessonPlan _s1() => ms202Plan(kMs202Solve1);
ElemLessonPlan _s2() => ms202Plan(kMs202Solve2);
ElemLessonPlan _wrap() => ms202Plan(kMs202Wrap);

/// 어려운 문제 ① 거부된 법률안의 재의결(두 조건 차례로 + 반대표로 보는 다른 방법).
final _tpOverride = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '대통령이 거부해 돌아온 법률안을 국회가 다시 표결했어요. 재적 의원 300명 가운데 210명이 출석해 135명이 찬성했어요. 이 법률안은 법률로 확정될까요?',
    answer: '확정되지 않아요',
    explanation: '출석 210명의 3분의 2인 140명 이상이 찬성해야 하는데 135명이라 모자라요.',
    figure: ElemExternalFigure('soc_vote', args: ['300', '210', '135'], caption: '재적 300명 · 출석 210명 · 찬성 135명'),
  ),
  guide: ElemTwoPass(
    kind: '거부권 뒤 재의결 · 두 조건 확인',
    asked: '대통령이 돌려보낸 법률안이 국회의 재의결로 법률이 되는지를 물어요.',
    data: '재적 300명, 출석 210명, 찬성 135명. 그리고 「처음 의결」이 아니라 「재의결」이라는 점이 가장 중요해요.',
    firstMove: '재의결은 조건이 두 개예요. ① 출석이 재적의 과반수인지, ② 찬성이 출석의 3분의 2 이상인지 차례로 확인해요.',
    figure: ElemExternalFigure('soc_chain', args: ['veto', '3'], caption: '거부권과 재의결'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째 조건이에요. 재적 300명의 과반수는 몇 명 이상일까요?',
        choices: ['150명', '151명', '200명'],
        answer: 1,
        ifRight: '맞아요. 절반인 150명을 「넘어야」 하니 151명 이상이에요. 출석 210명은 첫째 조건을 넘었어요.',
        ifWrong: '과반수는 「절반을 넘는 수」예요. 300의 절반 150명보다 많아야 해요.',
        board: '출석 210명 ≥ 151명 → 통과',
        figure: ElemExternalFigure('soc_vote', args: ['300', '210', '135'], caption: '출석 막대가 과반수 선을 넘었나요?'),
      ),
      ElemTwoPassStep(
        ask: '둘째 조건이에요. 재의결에 필요한 찬성 기준은?',
        choices: ['출석의 과반수', '출석의 3분의 2 이상', '재적의 3분의 2 이상'],
        answer: 1,
        ifRight: '맞아요. 대통령이 한 번 막은 법률안이라 처음보다 엄격하게 출석의 3분의 2 이상이 필요해요.',
        ifWrong: '처음 의결은 과반수지만, 재의결은 더 엄격해요. 기준이 「출석」인지 「재적」인지도 함께 봐요.',
        board: '찬성 ≥ 출석의 3분의 2',
      ),
      ElemTwoPassStep(
        ask: '출석 210명의 3분의 2는 몇 명일까요?',
        choices: ['105명', '140명', '200명'],
        answer: 1,
        ifRight: '맞아요. 210 ÷ 3 × 2 = 140명이에요.',
        ifWrong: '210을 3으로 나눈 뒤 2를 곱해요.',
        board: '210 ÷ 3 × 2 = 140명',
        figure: ElemExternalFigure('soc_vote', args: ['300', '210', '135'], caption: '찬성 막대와 3분의 2 선을 비교해요'),
      ),
    ],
    handoff: '다른 방법도 있어요. 반대 쪽에서 보면 출석의 3분의 1(70명)보다 많이 반대하면 막혀요. 210 − 135 = 75명이 찬성하지 않았으니 결과를 짐작할 수 있죠? 마지막 판단은 직접 해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 견제 사례(누가 → 누구를 → 방법 이름).
final _tpChecks = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '「국회가 대통령이 지명한 국무총리 후보자의 임명 동의안을 부결했다.」 누가 누구를 어떤 방법으로 견제한 것일까요?',
    answer: '국회가 행정부를 · 국무총리 임명 동의',
    explanation: '국무총리 임명에는 국회 동의가 필요해서, 국회가 행정부를 견제할 수 있어요.',
    figure: ElemExternalFigure('soc_powers', args: ['checks'], caption: '국가 기관 사이의 견제'),
  ),
  guide: ElemTwoPass(
    kind: '견제 사례 · 누가 누구를 어떤 방법으로',
    asked: '뉴스 한 줄을 읽고, 어느 기관이 어느 기관을 어떤 방법으로 견제했는지 물어요.',
    data: '「부결했다」를 한 쪽(국회)과 「지명한」 쪽(대통령), 그리고 「임명 동의안」이라는 방법 이름이 중요해요.',
    firstMove: '문장에서 동사를 먼저 찾아요. 막은 쪽이 「누가」, 막힌 쪽이 「누구를」이에요. 그다음 방법 이름을 붙여요.',
    figure: ElemExternalFigure('soc_powers', args: ['checks'], caption: '견제 화살표를 따라가요'),
    steps: [
      ElemTwoPassStep(
        ask: '이 사례에서 「누가」 견제했나요?',
        choices: ['국회', '대통령', '법원'],
        answer: 0,
        ifRight: '맞아요. 임명 동의안을 부결한 쪽이 국회예요.',
        ifWrong: '동의안을 부결한 쪽을 찾아요. 「부결」은 표결해서 통과시키지 않았다는 뜻이에요.',
        board: '누가: 국회',
      ),
      ElemTwoPassStep(
        ask: '그럼 「누구를」 견제했나요?',
        choices: ['법원', '대통령(행정부)', '헌법재판소'],
        answer: 1,
        ifRight: '맞아요. 국무총리 후보자를 지명한 대통령, 곧 행정부를 견제했어요.',
        ifWrong: '국무총리 후보자를 지명한 쪽이 누구였는지 다시 읽어 봐요.',
        board: '누구를: 대통령(행정부)',
      ),
      ElemTwoPassStep(
        ask: '왜 국회의 동의가 필요하게 해 두었을까요?',
        choices: ['대통령 혼자 국무총리를 정하면 권력이 쏠려서', '국회가 행정부를 이끌려고', '법원이 바빠서'],
        answer: 0,
        ifRight: '맞아요. 행정부의 2인자를 대통령 혼자 정하지 못하게 해서 국민 대표가 한 번 살피게 했어요.',
        ifWrong: '권력 분립을 떠올려요. 한쪽이 혼자 정하면 어떤 일이 생길까요?',
        board: '까닭: 한쪽에 권력이 쏠리지 않게',
      ),
    ],
    handoff: '다른 방법으로 보면, 방법 이름(임명 동의)부터 떠올려 「이 권한은 누구의 것?」 하고 거꾸로 찾아도 돼요. 이제 직접 풀어 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 민주주의 · 국회 → 2차시 정부 · 법원 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:soc_*` 그림이 비지 않게.
final MidSocMathStyle ms202MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs202Figures();
  return MidSocMathStyle(
    unitId: 'ms2-02',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '민주주의와 권력 분립', sub: '교실 · 아테네 · 만약 스위치', icon: Icons.account_balance_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '국회와 법률이 만들어지는 과정', sub: '법률안 보내기 · 재의결 막대', icon: Icons.gavel_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '거부된 법률안의 재의결', sub: '두 번 풀이 → 직접 풀기', icon: Icons.how_to_vote_rounded, twoPass: _tpOverride),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '대통령과 행정부, 정부 형태', sub: '대통령제 · 의원 내각제 대비', icon: Icons.flag_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '법원과 헌법재판소', sub: '3심제 · 다섯 가지 심판', icon: Icons.balance_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '누가 누구를 견제할까', sub: '두 번 풀이 → 직접 풀기', icon: Icons.compare_arrows_rounded, twoPass: _tpChecks),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '국가 기관을 한 줄로 잇기', sub: '연관관계 · 시민의 역할', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs202QuizBank, practiceAfter: const {}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms202Sources = {'lesson1': kMs202Lesson1, 'lesson2': kMs202Lesson2, 'solve1': kMs202Solve1, 'lesson3': kMs202Lesson3, 'lesson4': kMs202Lesson4, 'solve2': kMs202Solve2, 'wrap': kMs202Wrap};
