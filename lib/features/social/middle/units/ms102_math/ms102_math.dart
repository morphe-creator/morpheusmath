/// 중사1-02 열대·건조 기후와 주민 생활 — 수학학습소 흐름
/// (2차시: 기후 구분과 기후 그래프 · 열대 우림 · 사바나 · 열대 몬순 / 사막과 스텝 · 아프리카의 기후 분포 · 열대림 파괴와 사막화 · 위치로 기후 추론 + 최종정리).
///
/// 원고: ms102_sources.g.dart (batch/content/ms102/*.md 에서 생성). 그림: ms102_figures.dart. 인과 장치: ms102_devices.dart.
/// 2022 개정 [9사(지리)01-01] 위치와 자연 · 인문환경으로 지역 특성 추론, [02-01] 아시아의 자연환경(열대 몬순),
/// [04-01] 아프리카의 자연환경(기후 띠 분포)을 다룬다.
/// 쾨펜 기후 구분 · 플랜테이션의 역사 · 사막이 남북 30° 부근에 생기는 까닭 · 열대림을 지키는 방법은 「심화과정」으로 둔다(지우지 않음).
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
import 'ms102_figures.dart';
import 'ms102_quiz.g.dart';
import 'ms102_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms102Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs102Figures();
  registerMidSocUnitBranches(kMs102Branches, ms102Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms102Plan(kMs102Lesson1);
ElemLessonPlan _l2() => ms102Plan(kMs102Lesson2);
ElemLessonPlan _l3() => ms102Plan(kMs102Lesson3);
ElemLessonPlan _l4() => ms102Plan(kMs102Lesson4);
ElemLessonPlan _s1() => ms102Plan(kMs102Solve1);
ElemLessonPlan _s2() => ms102Plan(kMs102Solve2);
ElemLessonPlan _wrap() => ms102Plan(kMs102Wrap);

/// 어려운 문제 ① 두 그래프 견주어 기후 고르기(꺾은선 18도 → 막대가 긴 달 수 → 기후 이름 + 「막대부터 보고 꺾은선으로 확인」 다른 방법).
final _tpGraph = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '가 도시는 가장 추운 달이 25도이고 열두 달 모두 비가 많아요. 나 도시는 가장 추운 달이 22도이고 5월부터 10월까지만 비가 많고 나머지 달은 거의 오지 않아요. 나 도시의 기후는?',
    answer: '사바나 기후',
    explanation: '나 도시는 가장 추운 달이 22도로 18도 이상이라 열대예요. 비가 반년만 오고 반년은 거의 없으니 우기와 건기가 나뉘는 사바나 기후예요.',
    figure: ElemExternalFigure('tr_two', caption: '가 도시와 나 도시의 기후 그래프'),
  ),
  guide: ElemTwoPass(
    kind: '기후 그래프 견주기 · 꺾은선 18도 → 막대가 긴 달 수 → 기후 이름',
    asked: '두 도시 가운데 나 도시의 기후 이름을 물어요.',
    data: '두 도시 모두 가장 추운 달이 18도를 넘어요. 그래서 차이는 기온이 아니라 막대, 곧 비가 오는 달 수에 있어요.',
    firstMove: '먼저 꺾은선의 가장 낮은 점으로 열대인지 가려요. 다음에 막대가 긴 달을 세고, 마지막에 기후 이름을 붙여요.',
    figure: ElemExternalFigure('tr_two', caption: '먼저 꺾은선의 가장 낮은 점부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 나 도시의 가장 추운 달 22도는 열대 기준 18도와 견주면 어떤가요?',
        explain: '먼저 꺾은선의 가장 낮은 점을 봐요. 나 도시의 가장 추운 달은 22도로 열대 기준 18도보다 높아요. 그래서 나 도시는 일 년 내내 더운 열대예요.',
        choices: ['18도 이상이라 열대', '18도보다 낮아 열대가 아님', '알 수 없음'],
        answer: 0,
        ifRight: '맞아요. 가장 추운 달도 18도 이상이니 일 년 내내 더운 열대예요.',
        ifWrong: '그림의 점선이 18도예요. 나 도시 꺾은선의 가장 낮은 점이 점선보다 위인지 봐요.',
        board: '꺾은선: 가장 추운 달 22도 ≥ 18도 → 열대',
      ),
      ElemTwoPassStep(
        ask: '둘째, 나 도시에서 막대가 긴 달은 몇 달쯤인가요?',
        explain: '다음은 막대예요. 나 도시는 5월부터 10월까지만 막대가 길고 나머지 달은 거의 없어요. 반년은 비가 많고 반년은 메마르니 우기와 건기가 나뉘어요.',
        choices: ['5월부터 10월까지 반년쯤', '열두 달 모두', '한 달도 없음'],
        answer: 0,
        ifRight: '맞아요. 반년은 비가 많고 반년은 거의 없어요. 우기와 건기가 나뉘어요.',
        ifWrong: '나 도시 그래프에서 막대가 높은 곳과 거의 없는 곳을 나누어 세어 봐요.',
        board: '막대: 5~10월만 김 → 우기 · 건기',
      ),
      ElemTwoPassStep(
        ask: '셋째, 열대이면서 우기와 건기가 나뉘는 기후는?',
        explain: '마지막으로 두 가지를 합쳐요. 열대이면서 우기와 건기가 나뉘는 기후는 사바나 기후예요. 그래서 답은 사바나 기후예요.',
        choices: ['사바나 기후', '열대 우림 기후', '사막 기후'],
        answer: 0,
        ifRight: '맞아요. 열대 + 우기와 건기 = 사바나라서 답은 「사바나 기후」예요.',
        ifWrong: '열두 달 모두 비가 많으면 열대 우림, 거의 없으면 사막이에요. 반년만 오면 무엇일까요?',
        board: '열대 + 우기 · 건기 → 사바나 기후',
      ),
    ],
    handoff: '다른 방법도 있어요. 막대부터 봐도 돼요. 막대가 반년만 길면 우기와 건기가 있는 곳이고, 꺾은선이 늘 18도 위라 열대이니 사바나예요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 아프리카 지도에서 생활로 위치 찾기(생활 → 기후 → 비구름 띠가 머무는 기간 → 위치 + 「안 맞는 곳 지우기」 다른 방법).
final _tpMap = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '아프리카 지도에 가는 적도 위, 나는 북위 10도 부근, 다는 북위 25도 부근에 있어요. 우기마다 풀이 무성해지는 초원에서 사파리 관광이 이루어지는 곳은?',
    answer: '나 지역',
    explanation: '우기마다 풀이 무성한 초원은 사바나예요. 사바나는 비구름 띠가 반년만 머무는 곳이라 적도와 사막 사이, 곧 나 지역이에요.',
    figure: ElemExternalFigure('tr_map', caption: '아프리카의 가 · 나 · 다 지역'),
  ),
  guide: ElemTwoPass(
    kind: '위치 추론 · 생활 → 기후 → 비구름 띠 → 위치',
    asked: '생활 모습을 주고, 그 생활이 나타나는 곳을 지도에서 물어요.',
    data: '「우기마다」라는 말이 열쇠예요. 비가 오는 계절과 안 오는 계절이 나뉜다는 뜻이에요. 지도에는 기후 색이 없으니 위도로 따져야 해요.',
    firstMove: '먼저 생활에서 기후 이름을 찾아요. 다음에 그 기후에서 비구름 띠가 얼마나 머무는지 떠올리고, 마지막에 적도에서 떨어진 정도로 지점을 골라요.',
    figure: ElemExternalFigure('tr_map', caption: '먼저 생활에서 기후부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 우기마다 풀이 무성해지는 초원은 어떤 기후인가요?',
        explain: '먼저 생활에서 기후를 찾아요. 우기마다 풀이 무성해지는 초원과 사파리 관광은 우기와 건기가 나뉘는 사바나의 모습이에요.',
        choices: ['사바나', '열대 우림', '사막'],
        answer: 0,
        ifRight: '맞아요. 우기와 건기가 나뉘고 키 큰 풀이 자라는 곳은 사바나예요.',
        ifWrong: '빽빽한 숲은 열대 우림, 비가 거의 없는 곳은 사막이에요. 「우기마다」 초원이 되는 곳은요?',
        board: '생활: 우기마다 초원 · 사파리 → 사바나',
      ),
      ElemTwoPassStep(
        ask: '둘째, 사바나에는 비구름 띠가 얼마나 머무나요?',
        explain: '다음은 사바나에 비구름 띠가 머무는 기간이에요. 비구름 띠는 해를 따라 오가는데, 사바나에는 반년쯤만 머물러서 그때가 우기가 돼요.',
        choices: ['반년쯤', '일 년 내내', '거의 오지 않음'],
        answer: 0,
        ifRight: '맞아요. 띠가 머무는 반년은 우기, 떠난 반년은 건기예요.',
        ifWrong: '일 년 내내 머물면 열대 우림, 거의 안 오면 사막이에요.',
        board: '비구름 띠: 반년만 머묾',
      ),
      ElemTwoPassStep(
        ask: '셋째, 비구름 띠가 반년만 머무는 곳은 가 · 나 · 다 가운데 어디인가요?',
        explain: '마지막으로 지도에서 그런 곳을 골라요. 적도 위 가는 띠가 늘 머물고, 북위 25도 다는 거의 오지 않아요. 그 사이 북위 10도 부근인 나 지역이 답이에요.',
        choices: ['나 지역', '가 지역', '다 지역'],
        answer: 0,
        ifRight: '맞아요. 적도(가)와 사막(다) 사이의 북위 10도 부근이라 답은 「나 지역」이에요.',
        ifWrong: '적도 바로 위는 띠가 늘 머물고, 북위 25도는 거의 오지 않아요. 그 사이를 찾아요.',
        board: '적도와 사막 사이 → 나 지역',
      ),
    ],
    handoff: '다른 방법도 있어요. 안 맞는 곳부터 지워 봐요. 가는 비가 늘 오는 열대 우림이라 건기가 없고, 다는 비가 거의 없는 사막이라 우기가 없어요. 둘을 지우면 나만 남아요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 기후 그래프 · 열대 우림과 사바나와 열대 몬순 → 2차시 사막과 스텝 · 열대림과 사막화 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:tr_*` 그림이 비지 않게.
final MidSocMathStyle ms102MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs102Figures();
  return MidSocMathStyle(
    prereq: kMs102Prereq == null ? null : () => ms102Plan(kMs102Prereq!),
    unitId: 'ms1-02',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '기후 구분과 기후 그래프 읽기', sub: '그래프 그리기 · 기온은 위도, 비는 바다와 바람', icon: Icons.bar_chart_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '열대 우림 · 사바나 · 열대 몬순', sub: '스콜 · 고상 가옥 · 계절 바꾸기', icon: Icons.forest_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '두 그래프 견주어 기후 고르기', sub: '두 번 풀이 → 직접 풀기', icon: Icons.stacked_bar_chart_rounded, twoPass: _tpGraph),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '사막과 스텝, 아프리카의 기후 띠', sub: '일교차 · 흙벽돌 집 · 유목 · 오아시스', icon: Icons.wb_sunny_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '열대림과 사막화, 위치로 기후 추론', sub: '이산화 탄소 · 사헬 · 녹색 장벽', icon: Icons.eco_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '아프리카 지도에서 생활로 위치 찾기', sub: '두 번 풀이 → 직접 풀기', icon: Icons.travel_explore_rounded, twoPass: _tpMap),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '위도에서 비와 생활까지', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs102QuizBank, practiceAfter: const {'개념 ②': 'l2', '개념 ③': 'l3'}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms102Sources = {'lesson1': kMs102Lesson1, 'lesson2': kMs102Lesson2, 'solve1': kMs102Solve1, 'lesson3': kMs102Lesson3, 'lesson4': kMs102Lesson4, 'solve2': kMs102Solve2, 'wrap': kMs102Wrap};
