/// 중사1-10 도시화와 도시 문제, 자원의 분포와 갈등 — 수학학습소 흐름
/// (2차시: 도시화와 도시 문제 · 유럽의 도시와 지속 가능한 도시 / 우리나라의 식량 · 에너지 자원 · 지역 개발과 환경 보존 + 최종정리).
///
/// 원고: ms110_sources.g.dart (content/*.md 에서 생성). 그림: ms110_figures.dart. 인과 장치: ms110_devices.dart.
/// 2022 개정 [9사(지리)03-02] 유럽 도시와 지속 가능한 도시, [9사(지리)12-01] 우리나라 식량 · 에너지 자원 소비 · 수입국과 확보 방안,
/// [12-02] 지역 개발과 환경 보존의 글로컬 이슈 · 실천, [12-03] 더 나은 지역을 만드는 노력을 다룬다.
/// 2015 구조(도시 내부 구조 · 도시화 3단계 · 자원의 3특성)는 지우지 않고 「보충 심화과정」 쪽으로 남겼다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms110_figures.dart';
import 'ms110_quiz.g.dart';
import 'ms110_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms110Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs110Figures();
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms110Plan(kMs110Lesson1);
ElemLessonPlan _l2() => ms110Plan(kMs110Lesson2);
ElemLessonPlan _l3() => ms110Plan(kMs110Lesson3);
ElemLessonPlan _l4() => ms110Plan(kMs110Lesson4);
ElemLessonPlan _s1() => ms110Plan(kMs110Solve1);
ElemLessonPlan _s2() => ms110Plan(kMs110Solve2);
ElemLessonPlan _wrap() => ms110Plan(kMs110Wrap);

/// 어려운 문제 ① 산비탈을 덮은 허름한 집들(문제 이름 → 까닭 → 노력 + 선진국형 · 개발도상국형으로 먼저 나누는 다른 방법).
final _tpSlum = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '인구가 빠르게 늘어난 어느 개발도상국 대도시 변두리 산비탈에 상하수도도 없는 허름한 집들이 빽빽이 들어섰어요. 가장 먼저 필요한 노력은?',
    answer: '주민이 살 집과 상하수도 같은 기반 시설을 늘린다',
    explanation: '시설이 갖춰지기 전에 사람이 먼저 몰려 집과 상하수도가 모자라요. 모자란 것을 채우는 노력이 먼저예요.',
    figure: ElemExternalFigure('ur_slum', caption: '대도시 변두리의 산비탈 마을'),
  ),
  guide: ElemTwoPass(
    kind: '도시 문제 상황 판단 · 문제 이름 → 까닭 → 노력',
    asked: '이 도시에 「가장 먼저」 필요한 노력을 물어요.',
    data: '「인구가 빠르게 늘어난 개발도상국 대도시」, 「상하수도도 없는 허름한 집」이라는 말이 중요해요.',
    firstMove: '노력부터 고르지 말고, 먼저 「무슨 문제인지」 이름을 붙여요. 그다음 「왜 생겼는지」, 마지막에 그 까닭을 막는 노력을 골라요.',
    figure: ElemExternalFigure('ur_slum', caption: '무엇이 모자란지 그림에서 찾아봐요'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 그림과 글에서 보이는 문제의 이름은?',
        choices: ['주택 부족과 불량 주거 지역', '옛 도심의 쇠퇴', '인구가 줄어드는 문제'],
        answer: 0,
        ifRight: '맞아요. 살 집이 모자라 허름한 집이 산비탈을 덮고, 상하수도도 없어요. 불량 주거 지역이에요.',
        ifWrong: '빈집이 아니라 집이 「빽빽이」 들어섰어요. 사람은 많은데 무엇이 모자란가요?',
        board: '문제: 주택 부족 · 불량 주거 지역',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 문제가 생긴 까닭은?',
        choices: ['집과 시설이 갖춰지기 전에 인구가 너무 빨리 몰려서', '시설이 너무 오래되어 낡아서', '사람들이 교외로 떠나서'],
        answer: 0,
        ifRight: '맞아요. 짧은 기간에 사람이 몰려 집과 상하수도가 따라가지 못했어요. 과도시화예요.',
        ifWrong: '이 도시는 「인구가 빠르게 늘어난」 곳이에요. 오래되어 생긴 문제일까요, 빨라서 생긴 문제일까요?',
        board: '까닭: 시설보다 사람이 먼저 늘어남',
        figure: ElemExternalFigure('ur_contrast', args: ['dev'], caption: '개발도상국 도시와 선진국 도시'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그럼 가장 먼저 필요한 노력은?',
        choices: ['주민이 살 집과 상하수도 같은 기반 시설을 늘린다', '옛 건물의 특색을 살려 관광지로 꾸민다', '도심에 대형 주차장을 짓는다'],
        answer: 0,
        ifRight: '맞아요. 모자란 집과 시설을 채우는 것이 까닭을 거꾸로 막는 노력이에요.',
        ifWrong: '방금 찾은 까닭을 거꾸로 생각해요. 무엇이 모자랐나요?',
        board: '노력: 집 · 상하수도 늘리기',
      ),
    ],
    handoff: '다른 방법도 있어요. 먼저 이 문제가 「빨리 커진 도시」형인지 「오래된 도시」형인지 나누면, 오래된 도시에 맞는 도시 재생 보기는 바로 지울 수 있어요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 석유가 바다를 건너는 까닭(묻힌 곳 → 쓰는 곳 → 다를 때 생기는 일 + 「고르게 묻혀 있다면?」 거꾸로 생각하는 다른 방법).
final _tpOil = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '석유가 바다를 건너 활발하게 사고팔리고, 석유를 둘러싼 갈등도 자주 일어나는 가장 큰 까닭은 무엇일까요?',
    answer: '석유가 묻힌 곳과 많이 쓰는 곳이 달라서',
    explanation: '석유는 페르시아만 둘레에 몰려 있지만 많이 쓰는 나라는 다른 곳에 있어요. 그래서 사고파는 이동과 확보 경쟁이 생겨요.',
    figure: ElemExternalFigure('ur_oilmap', args: ['1'], caption: '석유가 묻힌 곳과 많이 쓰는 곳'),
  ),
  guide: ElemTwoPass(
    kind: '자원의 이동과 갈등 · 묻힌 곳 → 쓰는 곳 → 다를 때',
    asked: '석유가 「바다를 건너는」 까닭과 「갈등」이 생기는 까닭을 함께 물어요.',
    data: '지도의 「석유가 묻힌 곳」과 「석유를 많이 쓰는 곳」, 두 표시가 중요해요.',
    firstMove: '세 칸으로 따라가요. ① 석유가 어디에 묻혀 있는지, ② 어디서 많이 쓰는지, ③ 두 곳이 다르면 무슨 일이 생기는지예요.',
    figure: ElemExternalFigure('ur_oilmap', args: ['1'], caption: '묻힌 곳부터 찾아요'),
    steps: [
      ElemTwoPassStep(
        ask: '① 석유가 특히 많이 묻혀 있는 곳은?',
        choices: ['서남아시아 페르시아만 둘레', '동아시아 한반도', '북유럽 스칸디나비아반도'],
        answer: 0,
        ifRight: '맞아요. 사우디아라비아, 이란, 이라크 같은 페르시아만 둘레에 석유가 몰려 있어요.',
        ifWrong: '지도에서 석유 방울이 그려진 곳을 찾아봐요.',
        board: '묻힌 곳: 페르시아만 둘레',
      ),
      ElemTwoPassStep(
        ask: '② 석유를 많이 쓰는 곳은 어디일까요?',
        choices: ['동아시아 · 유럽 · 북아메리카처럼 묻힌 곳과 다른 곳', '석유가 묻힌 페르시아만 둘레뿐', '아무도 쓰지 않음'],
        answer: 0,
        ifRight: '맞아요. 공장과 자동차가 많은 나라들은 대부분 석유가 묻힌 곳과 멀리 떨어져 있어요.',
        ifWrong: '지도에서 공장 표시가 있는 곳을 찾아봐요. 석유 방울과 같은 곳인가요?',
        board: '쓰는 곳: 동아시아 · 유럽 · 북아메리카',
        figure: ElemExternalFigure('ur_oilmap', args: ['1'], caption: '쓰는 곳은 멀리 떨어져 있어요'),
      ),
      ElemTwoPassStep(
        ask: '③ 묻힌 곳과 쓰는 곳이 다르면 무슨 일이 생길까요?',
        choices: ['바다를 건너 사고팔고 서로 확보하려 경쟁한다', '석유가 저절로 고르게 퍼진다', '아무 일도 생기지 않는다'],
        answer: 0,
        ifRight: '맞아요. 사고파는 이동이 생기고, 모자란 자원을 먼저 얻으려는 경쟁이 갈등이 되기도 해요.',
        ifWrong: '석유가 없는 나라가 석유를 쓰려면 어떻게 해야 할까요?',
        board: '다르면 → 거래 · 확보 경쟁 · 갈등',
        figure: ElemExternalFigure('ur_oilmap', args: ['2'], caption: '사고팔기와 확보 경쟁'),
      ),
    ],
    handoff: '다른 방법으로 거꾸로 생각해 봐도 돼요. 「만약 석유가 모든 나라에 고르게 묻혀 있다면?」 사 올 일도 다툴 일도 크게 줄겠지요. 고르지 않다는 것 하나가 거래와 갈등을 만든다는 것을 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 도시화와 도시 문제 · 지속 가능한 도시 → 2차시 식량 · 에너지 자원 · 개발과 보존 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:ur_*` 그림이 비지 않게.
final MidSocMathStyle ms110MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs110Figures();
  return MidSocMathStyle(
    unitId: 'ms1-10',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '도시화와 도시 문제', sub: '사람 모이기 · 나라마다 다른 문제', icon: Icons.location_city_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '유럽의 도시와 지속 가능한 도시', sub: '도시 유형 · 출근길 바꾸기', icon: Icons.pedal_bike_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '산비탈을 덮은 허름한 집들', sub: '두 번 풀이 → 직접 풀기', icon: Icons.house_siding_rounded, twoPass: _tpSlum),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '우리나라의 식량 자원과 에너지 자원', sub: '자급 막대 · 유조선 뱃길 · 끊기면?', icon: Icons.local_gas_station_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '지역 개발과 환경 보존, 더 나은 지역', sub: '갯벌 대비 · 도시 재생 · 우리 동네', icon: Icons.nature_people_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '석유가 바다를 건너는 까닭', sub: '두 번 풀이 → 직접 풀기', icon: Icons.sailing_rounded, twoPass: _tpOil),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '도시와 자원, 지속 가능한 우리 지역', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs110QuizBank, practiceAfter: const {}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms110Sources = {'lesson1': kMs110Lesson1, 'lesson2': kMs110Lesson2, 'solve1': kMs110Solve1, 'lesson3': kMs110Lesson3, 'lesson4': kMs110Lesson4, 'solve2': kMs110Solve2, 'wrap': kMs110Wrap};
