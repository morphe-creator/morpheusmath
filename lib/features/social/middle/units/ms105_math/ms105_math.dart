/// 중사1-05 우리나라의 자연환경과 지역 특성 — 수학학습소 흐름
/// (2차시: 동고서저 지형과 산지 · 하천 · 동해안과 서 · 남해안 / 계절풍과 기후 · 화산 · 석회암 지형과 지역 생활 + 최종정리).
///
/// 원고: ms105_sources.g.dart (batch/content/ms105/*.md 에서 생성). 그림: ms105_figures.dart. 인과 장치: ms105_devices.dart.
/// 2022 개정 [9사(지리)08-01] 산지 · 하천 · 해안 지형과 경관, [08-02] 계절별 · 지역별 기후와 기후 변화에 대한 지역별 대응,
/// [10-03] 제주도의 지역 변화와 다양한 가치를 다룬다.
/// 교과서 밖(삼각주 생기는 조건 · 높새바람)은 「보충 심화과정」 쪽에 둔다.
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
import 'ms105_figures.dart';
import 'ms105_quiz.g.dart';
import 'ms105_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms105Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs105Figures();
  registerMidSocUnitBranches(kMs105Branches, ms105Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms105Plan(kMs105Lesson1);
ElemLessonPlan _l2() => ms105Plan(kMs105Lesson2);
ElemLessonPlan _l3() => ms105Plan(kMs105Lesson3);
ElemLessonPlan _l4() => ms105Plan(kMs105Lesson4);
ElemLessonPlan _s1() => ms105Plan(kMs105Solve1);
ElemLessonPlan _s2() => ms105Plan(kMs105Solve2);
ElemLessonPlan _wrap() => ms105Plan(kMs105Wrap);

/// 어려운 문제 ① 짧은 강과 긴 강(높은 곳 → 기울기 → 하천 + 「만약 산줄기가 서쪽이라면」 다른 방법).
final _tpRiver = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '동해로 흐르는 하천은 짧고 물살이 빠른데, 서해로 흐르는 한강은 길고 완만해요. 이렇게 다른 까닭으로 가장 알맞은 것은?',
    answer: '높은 산지가 동해 가까이 치우쳐 있어서',
    explanation: '태백산맥이 동해 가까이 있어 동쪽 비탈은 짧고 가팔라요. 서쪽은 넓은 땅을 지나 천천히 낮아져 하천이 길고 완만해요.',
    figure: ElemExternalFigure('kr_profile', caption: '동쪽과 서쪽 비탈'),
  ),
  guide: ElemTwoPass(
    kind: '지형의 까닭 · 높은 곳 → 기울기 → 하천',
    asked: '두 하천의 길이와 물살이 왜 다른지, 그 까닭을 물어요.',
    data: '「동해로」, 「서해로」, 「짧고 빠름」, 「길고 완만」이라는 말이 중요해요. 비의 양이나 바닷물 온도에 끌리지 않게 조심해요.',
    firstMove: '먼저 높은 산줄기가 어디 있는지 찾아요. 다음에 땅이 어느 쪽으로 기울었는지, 마지막에 하천이 어떻게 되는지 봐요.',
    figure: ElemExternalFigure('kr_chain', args: ['tilt', '1'], caption: '높은 곳부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 가장 높은 산줄기는 어디에 있나요?',
        explain: '먼저 가장 높은 산줄기를 찾아요. 태백산맥은 동해안 가까이 남북으로 뻗어 있어서 국토의 동쪽이 가장 높아요.',
        choices: ['동해안 가까이', '서해안 가까이', '국토 한가운데'],
        answer: 0,
        ifRight: '맞아요. 태백산맥이 동해안 가까이 남북으로 길게 뻗어 있어요.',
        ifWrong: '서울에서 강릉 가는 기차를 떠올려 봐요. 어느 쪽으로 갈수록 산이 높았나요?',
        board: '높은 곳: 동해안 가까이(태백산맥)',
      ),
      ElemTwoPassStep(
        ask: '둘째, 산꼭대기에서 두 바다까지의 거리는 어떤가요?',
        explain: '다음은 산꼭대기에서 두 바다까지의 거리예요. 동해는 산줄기 바로 옆이라 가깝고, 서해는 넓은 땅을 건너야 해서 멀어요.',
        choices: ['동해까지는 짧고 서해까지는 길다', '동해까지는 길고 서해까지는 짧다', '두 바다까지 똑같다'],
        answer: 0,
        ifRight: '맞아요. 산줄기가 동해 바로 가까이 있으니 동쪽 비탈은 짧고 가파르고, 서쪽은 길고 완만해요.',
        ifWrong: '산줄기가 동해 「가까이」 있다고 했어요. 가까운 바다까지는 거리가 어떨까요?',
        board: '기울기: 동쪽 짧고 가파름 · 서쪽 길고 완만',
        figure: ElemExternalFigure('kr_chain', args: ['tilt', '2'], caption: '땅이 서쪽으로 기울어요'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그래서 두 하천은 어떻게 되나요?',
        explain: '그래서 동해로 가는 하천은 짧고 가파르게 빨리 흐르고, 서해로 가는 한강은 길고 완만하게 흘러요. 기울기와 거리가 하천의 모습을 정했어요.',
        choices: ['동해 쪽은 짧고 급하고 서해 쪽은 길고 완만하다', '두 하천의 모습이 같다', '서해 쪽 하천이 더 짧다'],
        answer: 0,
        ifRight: '맞아요. 비탈의 길이와 기울기가 하천의 길이와 물살을 정해요. 그래서 까닭은 「높은 산지가 동해 가까이 치우쳐 있어서」예요.',
        ifWrong: '물은 비탈을 따라 흘러요. 짧고 가파른 비탈을 흐르는 하천은 어떨까요?',
        board: '결과: 동해 쪽 짧고 급함 · 서해 쪽 길고 완만',
        figure: ElemExternalFigure('kr_chain', args: ['tilt', '3'], caption: '기울기가 하천을 정해요'),
      ),
    ],
    handoff: '다른 방법으로 거꾸로 생각해 봐도 돼요. 만약 높은 산줄기가 서해 가까이 있었다면 서쪽 하천이 짧고 급해지고, 큰 하천은 동해로 흘렀을 거예요. 두 방법이 같은 까닭을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 중강진과 서귀포의 연교차(계산 → 다른 계절 → 까닭 + 「여름 · 겨울 차이를 따로 견주기」 다른 방법).
final _tpRange = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '중강진(북쪽 내륙)은 1월 영하 18℃, 8월 22℃이고, 서귀포(남쪽 바닷가)는 1월 6℃, 8월 26℃예요(어림한 값). 기온의 연교차가 더 큰 곳은 어디이고, 그 까닭은 무엇일까요?',
    answer: '중강진 북쪽 내륙이라 겨울이 매우 추워서',
    explanation: '중강진의 연교차는 40℃, 서귀포는 20℃예요. 여름 기온은 4℃ 차이지만 겨울은 24℃ 차이라서, 북쪽 내륙의 추운 겨울이 연교차를 키웠어요.',
    figure: ElemExternalFigure('kr_temps', caption: '두 곳의 기온(어림한 값)'),
  ),
  guide: ElemTwoPass(
    kind: '기온의 연교차 · 계산 → 다른 계절 → 까닭',
    asked: '두 곳 가운데 연교차가 큰 곳과 그 까닭을 함께 물어요.',
    data: '1월과 8월 기온 네 개, 그리고 「북쪽 내륙」, 「남쪽 바닷가」라는 말이 열쇠예요.',
    firstMove: '먼저 두 곳의 연교차를 계산해요. 그다음 여름과 겨울 가운데 어느 계절이 크게 다른지 보고, 마지막에 까닭을 골라요.',
    figure: ElemExternalFigure('kr_temps', caption: '먼저 두 곳의 연교차부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 두 곳의 연교차는 각각 얼마인가요?',
        explain: '먼저 두 곳의 연교차를 구해요. 중강진은 22에서 영하 18을 빼면 40도, 서귀포는 26에서 6을 빼면 20도예요. 중강진이 두 배쯤 커요.',
        choices: ['중강진 40℃ · 서귀포 20℃', '중강진 4℃ · 서귀포 32℃', '두 곳 모두 20℃'],
        answer: 0,
        ifRight: '맞아요. 중강진은 22 − (−18) = 40, 서귀포는 26 − 6 = 20이에요.',
        ifWrong: '연교차는 가장 더운 달에서 가장 추운 달을 빼요. 영하 18을 빼면 18을 더한 것과 같아요.',
        board: '연교차: 중강진 40℃ · 서귀포 20℃',
      ),
      ElemTwoPassStep(
        ask: '둘째, 두 곳이 크게 다른 계절은 언제인가요?',
        explain: '다음은 차이가 큰 계절이에요. 여름 기온은 22도와 26도로 비슷하지만 겨울은 영하 18도와 6도로 크게 달라요. 차이는 겨울에서 생겨요.',
        choices: ['겨울(1월) 24℃ 차이', '여름(8월) 24℃ 차이', '두 계절 모두 똑같이 다르다'],
        answer: 0,
        ifRight: '맞아요. 여름은 26과 22로 4℃ 차이지만, 겨울은 6과 영하 18로 24℃나 차이 나요.',
        ifWrong: '8월 기온 둘(22 · 26)과 1월 기온 둘(−18 · 6)을 따로 견주어 봐요.',
        board: '다른 계절: 겨울 24℃ 차이(여름은 4℃)',
      ),
      ElemTwoPassStep(
        ask: '셋째, 중강진의 겨울이 그렇게 추운 까닭은?',
        explain: '마지막으로 까닭이에요. 중강진은 북쪽에 있고 바다에서 먼 내륙이라 겨울이 매우 추워요. 그래서 연교차가 아주 커요.',
        choices: ['북쪽이고 바다에서 먼 내륙이라서', '남쪽 바닷가라서', '태풍이 자주 와서'],
        answer: 0,
        ifRight: '맞아요. 북쪽일수록, 바다에서 멀수록 겨울이 추워 연교차가 커져요. 그래서 답은 「중강진, 북쪽 내륙이라 겨울이 매우 추워서」예요.',
        ifWrong: '중강진의 이름 옆 괄호를 다시 봐요. 「북쪽 내륙」이라고 했어요.',
        board: '까닭: 북쪽 + 내륙 → 겨울이 매우 추움',
      ),
    ],
    handoff: '다른 방법도 있어요. 계산 없이 여름끼리, 겨울끼리만 견주어 봐요. 여름은 비슷하고 겨울만 크게 다르면, 연교차는 겨울이 추운 쪽이 커요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 산지 · 하천 · 해안 → 2차시 계절풍과 기후 · 지역의 생활과 변화 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:kr_*` 그림이 비지 않게.
final MidSocMathStyle ms105MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs105Figures();
  return MidSocMathStyle(
    prereq: kMs105Prereq == null ? null : () => ms105Plan(kMs105Prereq!),
    unitId: 'ms1-05',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '동고서저 지형과 산지 · 하천', sub: '비 내리기 · 하천과 평야', icon: Icons.terrain_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '동해안과 서 · 남해안', sub: '석호 · 갯벌 · 다도해 · 경관', icon: Icons.waves_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '짧은 강과 긴 강', sub: '두 번 풀이 → 직접 풀기', icon: Icons.water_rounded, twoPass: _tpRiver),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '계절풍과 우리나라의 기후', sub: '바람 바꾸기 · 장마 · 연교차', icon: Icons.air_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '화산 · 석회암 지형과 지역의 변화', sub: '제주 · 대관령 · 기후 변화', icon: Icons.landscape_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '중강진과 서귀포의 연교차', sub: '두 번 풀이 → 직접 풀기', icon: Icons.thermostat_rounded, twoPass: _tpRange),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '땅의 기울기에서 지역의 생활까지', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs105QuizBank, practiceAfter: const {}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms105Sources = {'lesson1': kMs105Lesson1, 'lesson2': kMs105Lesson2, 'solve1': kMs105Solve1, 'lesson3': kMs105Lesson3, 'lesson4': kMs105Lesson4, 'solve2': kMs105Solve2, 'wrap': kMs105Wrap};
