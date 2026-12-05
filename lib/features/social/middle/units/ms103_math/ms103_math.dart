/// 중사1-03 온대·냉대·한대·고산 기후와 주민 생활 — 수학학습소 흐름
/// (2차시: 지중해성 · 서안 해양성 / 유럽의 자연환경 · 통합과 분리 · 지속 가능한 도시 / 냉대 · 한대 · 극지방 / 고산 기후 + 최종정리).
///
/// 원고: ms103_sources.g.dart (batch/content/ms103/*.md 에서 생성). 그림: ms103_figures.dart. 인과 장치: ms103_devices.dart.
/// 2022 개정 [9사(지리)01-01] 위치와 자연 · 인문환경으로 지역 특성 추론, [03-01] 유럽의 자연환경 지도,
/// [03-02] 지속 가능한 도시, [03-03] 유럽의 통합과 분리, [06-03] 극지방의 중요성과 개발 이해관계를 다룬다.
/// 대륙 서안의 다른 지중해성 기후 · 유럽 연합의 변화(솅겐) · 남극 조약 · 고산병은 「심화과정」으로 둔다(지우지 않음).
/// 긴 보충 설명 자리는 원고에 `갈림: BRANCH …` 로 표시했다(branch_*.md · 앞 단원 확인 prereq.md 는 같은 폴더, 연결은 공용 갈림 위젯이 들어온 뒤).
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
import 'ms103_figures.dart';
import 'ms103_quiz.g.dart';
import 'ms103_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms103Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs103Figures();
  registerMidSocUnitBranches(kMs103Branches, ms103Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms103Plan(kMs103Lesson1);
ElemLessonPlan _l2() => ms103Plan(kMs103Lesson2);
ElemLessonPlan _l3() => ms103Plan(kMs103Lesson3);
ElemLessonPlan _l4() => ms103Plan(kMs103Lesson4);
ElemLessonPlan _s1() => ms103Plan(kMs103Solve1);
ElemLessonPlan _s2() => ms103Plan(kMs103Solve2);
ElemLessonPlan _wrap() => ms103Plan(kMs103Wrap);

/// 어려운 문제 ① 두 온대 그래프에서 농업 찾기(여름 비 → 기후 이름 → 농업 + 「농업 쪽에서 거꾸로 확인」 다른 방법).
final _tpTwo = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '가 도시는 여름 석 달 동안 비가 거의 없고 겨울에 비가 몰려 와요. 나 도시는 열두 달 비가 고르게 조금씩 와요. 두 도시 모두 온대예요. 올리브와 포도를 기르는 수목 농업이 발달한 도시는?',
    answer: '가 도시',
    explanation: '가 도시는 여름이 메마른 지중해성 기후예요. 여름 가뭄을 견디는 올리브와 포도를 기르는 수목 농업이 발달해요.',
    figure: ElemExternalFigure('tm_two', caption: '가 도시와 나 도시의 기후 그래프'),
  ),
  guide: ElemTwoPass(
    kind: '온대 그래프 견주기 · 여름 비 → 기후 이름 → 농업',
    asked: '두 온대 도시 가운데 올리브와 포도를 기르는 도시를 물어요.',
    data: '두 도시 모두 온대라 기온 기준으로는 가를 수 없어요. 그래프의 노란 칸, 곧 여름 막대가 열쇠예요.',
    firstMove: '먼저 여름 석 달의 막대를 견주어요. 다음에 여름이 메마른 쪽의 기후 이름을 붙이고, 마지막에 그 기후의 농업을 떠올려요.',
    figure: ElemExternalFigure('tm_two', caption: '먼저 노란 칸의 여름 막대부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 여름 석 달에 막대가 거의 없는 도시는 어디인가요?',
        explain: '먼저 막대를 봐요. 가 도시는 여름 석 달 막대가 거의 없고 겨울 막대가 길어요. 나 도시는 열두 달 막대가 고르게 짧아요. 여름이 메마른 도시는 가 도시예요.',
        choices: ['가 도시', '나 도시', '둘 다'],
        answer: 0,
        ifRight: '맞아요. 가 도시는 여름 막대가 아주 낮고 겨울 막대가 높아요.',
        ifWrong: '노란 여름 칸 안의 막대 높이를 두 그래프에서 견주어 봐요.',
        board: '여름 비: 가 도시 거의 없음 · 나 도시 고름',
      ),
      ElemTwoPassStep(
        ask: '둘째, 여름이 메마르고 겨울에 비가 오는 온대는 어떤 기후인가요?',
        explain: '다음은 기후 이름이에요. 온대이면서 여름이 덥고 메마르고 겨울에 비가 오는 기후는 지중해성 기후예요. 그래서 가 도시는 지중해성 기후예요.',
        choices: ['지중해성 기후', '서안 해양성 기후', '냉대 기후'],
        answer: 0,
        ifRight: '맞아요. 여름에 메마른 고기압이 덮는 지중해성 기후예요.',
        ifWrong: '비가 고르게 오면 서안 해양성이에요. 여름만 메마르면 무엇일까요?',
        board: '가 도시 = 지중해성 기후',
      ),
      ElemTwoPassStep(
        ask: '셋째, 지중해성 기후에서 여름 가뭄을 견디는 올리브 · 포도를 기르는 도시는?',
        explain: '마지막으로 생활을 이어요. 지중해성 기후에서는 여름 가뭄을 잘 견디는 올리브와 포도를 길러요. 그래서 수목 농업이 발달한 도시는 가 도시예요.',
        choices: ['가 도시', '나 도시', '두 도시 모두'],
        answer: 0,
        ifRight: '맞아요. 지중해성 기후의 수목 농업이라 답은 「가 도시」예요.',
        ifWrong: '올리브와 포도는 여름 가뭄을 견디는 작물이에요. 여름이 메마른 도시를 골라요.',
        board: '지중해성 → 수목 농업 → 가 도시',
      ),
    ],
    handoff: '다른 방법도 있어요. 농업 쪽에서 거꾸로 확인해 봐요. 나 도시처럼 비가 고르면 풀이 잘 자라 낙농업 · 혼합 농업이 알맞으니 올리브 도시는 나머지 가 도시예요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 높이로 고산 도시의 기온 구하기(높이 차이 → 100m가 몇 번 → 내려간 기온 → 빼기 + 「1,000m마다 6도」 다른 방법).
final _tpAlt = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '적도 바닷가 마을은 해발 0m이고 기온이 27도예요. 같은 위도의 해발 2,500m 고산 도시의 기온은 대략 몇 도일까요? 100m마다 0.6도씩 내려간다고 해요.',
    answer: '12도',
    explanation: '2,500 ÷ 100 = 25번이고, 25 × 0.6 = 15도가 내려가요. 그래서 27 − 15 = 12도예요.',
    figure: ElemExternalFigure('tm_mount', caption: '적도 바닷가와 고산 도시'),
  ),
  guide: ElemTwoPass(
    kind: '고도와 기온 · 높이 차이 → 100m가 몇 번 → 내려간 기온 → 빼기',
    asked: '바닷가 기온과 높이를 주고, 고산 도시의 기온을 물어요.',
    data: '「100m마다 0.6도」라는 규칙이 문제에 주어졌어요. 같은 위도라서 위도는 생각하지 않아도 돼요.',
    firstMove: '먼저 높이 차이를 구해요. 다음에 100m가 몇 번인지 세어 0.6을 곱하고, 마지막에 바닷가 기온에서 빼요.',
    figure: ElemExternalFigure('tm_mount', caption: '먼저 높이 차이부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 2,500m는 100m가 몇 번인가요?',
        explain: '먼저 높이를 100m 단위로 바꿔요. 2,500m를 100m로 나누면 25예요. 100m를 25번 올라간 셈이에요.',
        choices: ['25번', '250번', '2.5번'],
        answer: 0,
        ifRight: '맞아요. 2,500 ÷ 100 = 25번이에요.',
        ifWrong: '2,500을 100으로 나누어 봐요.',
        board: '높이: 2,500 ÷ 100 = 25번',
      ),
      ElemTwoPassStep(
        ask: '둘째, 25번 동안 기온은 몇 도 내려가나요?',
        explain: '다음은 내려가는 기온이에요. 100m마다 0.6도씩 내려가니 25번이면 25 곱하기 0.6, 곧 15도가 내려가요.',
        choices: ['15도', '25도', '0.6도'],
        answer: 0,
        ifRight: '맞아요. 25 × 0.6 = 15도예요.',
        ifWrong: '한 번에 0.6도씩, 25번이에요. 25 × 0.6을 계산해 봐요.',
        board: '내려간 기온: 25 × 0.6 = 15도',
      ),
      ElemTwoPassStep(
        ask: '셋째, 바닷가 27도에서 15도가 내려가면?',
        explain: '마지막으로 바닷가 기온에서 빼요. 27도에서 15도를 빼면 12도예요. 그래서 고산 도시는 대략 12도로 봄처럼 선선해요.',
        choices: ['12도', '42도', '15도'],
        answer: 0,
        ifRight: '맞아요. 27 − 15 = 12도라서 답은 「12도」예요. 봄처럼 선선해요.',
        ifWrong: '올라가면 기온이 내려가요. 27에서 15를 빼 봐요.',
        board: '기온: 27 − 15 = 12도',
      ),
    ],
    handoff: '다른 방법도 있어요. 1,000m마다 6도로 묶어 세어 봐요. 2,500m는 1,000m가 2.5번이니 6 × 2.5 = 15도가 내려가 12도예요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 두 온대 · 유럽의 땅과 통합 → 2차시 냉대 · 한대 · 극지방 · 고산 기후 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:tm_*` 그림이 비지 않게.
final MidSocMathStyle ms103MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs103Figures();
  return MidSocMathStyle(
    prereq: kMs103Prereq == null ? null : () => ms103Plan(kMs103Prereq!),
    unitId: 'ms1-03',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '지중해성 기후와 서안 해양성 기후', sub: '계절 바꾸기 · 바다 가까우면 연교차 작음', icon: Icons.waves_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '유럽의 자연환경과 도시, 통합과 분리', sub: '알프스 · 북유럽 평야 · 유럽 연합 · 브렉시트', icon: Icons.map_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '두 온대 그래프에서 농업 찾기', sub: '두 번 풀이 → 직접 풀기', icon: Icons.stacked_bar_chart_rounded, twoPass: _tpTwo),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '냉대와 한대, 극지방의 오늘', sub: '타이가 · 집 짓기 · 툰드라 · 북극 항로', icon: Icons.ac_unit_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '높이가 만드는 기후, 고산 기후', sub: '100m마다 0.6도 · 판초 · 라마', icon: Icons.landscape_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '높이로 고산 도시의 기온 구하기', sub: '두 번 풀이 → 직접 풀기', icon: Icons.terrain_rounded, twoPass: _tpAlt),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '바다와 위도와 높이가 만든 기후', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs103QuizBank, practiceAfter: const {'개념 ①': 'l1', '개념 ③': 'l3'}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms103Sources = {'lesson1': kMs103Lesson1, 'lesson2': kMs103Lesson2, 'solve1': kMs103Solve1, 'lesson3': kMs103Lesson3, 'lesson4': kMs103Lesson4, 'solve2': kMs103Solve2, 'wrap': kMs103Wrap};
