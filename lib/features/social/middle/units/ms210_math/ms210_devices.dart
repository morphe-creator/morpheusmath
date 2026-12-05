/// 중사2-10 현대 사회의 변동과 국제 사회 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:gl_chain:이름,보일칸수` · `ext:gl_contrast:이름` · `ext:gl_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms210Chains = <String, CausalChainSpec>{
  'gap': CausalChainSpec(title: '정보 격차가 생기고 줄어드는 길', nodes: [
    CausalNode(CausalRole.cause, '정보를 다루는 능력이 달라요', detail: '나이, 소득, 교육 기회에 따라 정보 기기를 쓰는 솜씨가 달라요.'),
    CausalNode(CausalRole.process, '잘 쓰는 사람과 못 쓰는 사람이 갈려요', detail: '무인 주문기, 온라인 예약 앞에서 어려움을 겪는 사람이 생겨요.'),
    CausalNode(CausalRole.process, '혜택과 기회에서 멀어져요', detail: '정보 소외 계층은 편리한 서비스와 좋은 정보를 덜 누려요.'),
    CausalNode(CausalRole.result, '교육과 지원으로 격차를 줄여요', detail: '노인과 저소득층에게 정보 기기 교육과 지원을 해요.'),
  ]),
  'welfare': CausalChainSpec(title: '사회 보장 제도가 필요한 까닭', nodes: [
    CausalNode(CausalRole.cause, '저출산 · 고령화가 이어져요', detail: '아이는 적게 태어나고 오래 사는 사람은 늘어요.'),
    CausalNode(CausalRole.process, '일할 인구는 줄고 노인은 늘어요', detail: '세금과 보험료를 내는 인구가 줄어요.'),
    CausalNode(CausalRole.process, '노인 부양 부담이 커져요', detail: '연금과 의료, 돌봄이 더 많이 필요해져요.'),
    CausalNode(CausalRole.result, '사회 보장 제도로 생활을 지켜요', detail: '사회 보험, 공공 부조, 사회 서비스로 인간다운 생활을 보장해요.'),
  ]),
  'share': CausalChainSpec(title: '위험을 나누는 길', nodes: [
    CausalNode(CausalRole.cause, '병이나 실직은 누구에게나 닥쳐요', detail: '한 사람이 혼자 감당하기에는 부담이 커요.'),
    CausalNode(CausalRole.process, '많은 사람이 보험료를 나누어 내요', detail: '국민, 기업, 국가가 함께 부담해요.'),
    CausalNode(CausalRole.result, '위험이 닥친 사람이 혜택을 받아요', detail: '병원비 지원, 연금, 실업 급여처럼 도움을 받아요.'),
  ]),
  'nogov': CausalChainSpec(title: '세계 정부가 없는 국제 사회', nodes: [
    CausalNode(CausalRole.cause, '세계 정부가 없어요', detail: '나라들을 강제로 다스리는 기관이 없어요.'),
    CausalNode(CausalRole.process, '나라마다 자국 이익을 앞세워요', detail: '각 나라는 자기 나라에 이로운 쪽을 먼저 생각해요.'),
    CausalNode(CausalRole.process, '힘의 논리와 갈등이 생겨요', detail: '이익이 부딪히면 힘이 센 나라의 뜻이 통하기도 해요.'),
    CausalNode(CausalRole.result, '협력의 필요가 커져요', detail: '환경 · 감염병처럼 혼자 풀 수 없는 문제가 늘어나요.'),
  ]),
  'solve': CausalChainSpec(title: '갈등을 평화적으로 푸는 길', nodes: [
    CausalNode(CausalRole.cause, '국제 갈등이 생겨요', detail: '영토, 자원, 종교, 민족, 역사 인식의 차이로 일어나요.'),
    CausalNode(CausalRole.process, '외교적 협상을 해요', detail: '나라끼리 대화로 합의를 찾아요.'),
    CausalNode(CausalRole.process, '국제기구의 중재와 국제법 재판을 받아요', detail: '제3자의 도움이나 국제 사법 재판소의 재판을 활용해요.'),
    CausalNode(CausalRole.result, '평화적으로 해결해요', detail: '힘으로 풀 때의 큰 피해를 막고 국제 여론의 지지도 얻어요.'),
  ]),
  'dokdo': CausalChainSpec(title: '독도가 우리 땅인 근거', nodes: [
    CausalNode(CausalRole.cause, '역사 기록에 우리 땅으로 나와요', detail: '오래된 우리 기록에 독도가 우리 영토로 나와요.'),
    CausalNode(CausalRole.process, '지리적으로 우리 쪽에 가까워요', detail: '울릉도에서 맑은 날 보일 만큼 가까워요.'),
    CausalNode(CausalRole.result, '국제법적으로 고유 영토예요', detail: '우리나라가 경비대를 두고 실제로 다스리는 실효적 지배도 하고 있어요.'),
  ]),
};

const ms210Contrasts = <String, CausalContrastSpec>{
  'domestic': CausalContrastSpec(
    situation: '국내 사회와 국제 사회를 견줄 때',
    a: CausalContrastSide(title: '국내 사회', rows: [
      ('다스리는 기관', '정부가 있어요'),
      ('규칙', '법으로 강제할 수 있어요'),
      ('갈등이 생기면', '법원이 판단해요'),
      ('핵심', '질서를 강제로 지켜요'),
    ]),
    b: CausalContrastSide(title: '국제 사회', rows: [
      ('다스리는 기관', '세계 정부가 없어요'),
      ('규칙', '국제법과 약속에 따라요'),
      ('갈등이 생기면', '협상 · 중재 · 재판을 써요'),
      ('핵심', '자국 이익과 협력이 함께 있어요'),
    ]),
    punch: '강제로 다스리는 기관이 없어서 나라들의 약속과 협력이 더 중요해요.',
  ),
};

/// 문제의 범위(0 한 나라 · 1 이웃 나라 · 2 지구 전체)와 협력 여부 → 해결 가능성 눈금(0 ~ 3).
int ms210Solvable(double range, bool coop) => coop ? 3 : const [3, 1, 0][range.round().clamp(0, 2)];

final ms210WhatIfs = <String, CausalWhatIfSpec>{
  'coop': CausalWhatIfSpec(
    title: '만약 문제가 국경을 넘는다면?',
    knobs: const [
      CausalKnob(label: '문제의 범위(한 나라 → 지구)', min: 0, max: 2, divisions: 2),
      CausalKnob(label: '여러 나라가 협력해요', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '문제를 해결할 가능성', value: (v) => ms210Solvable(v[0], v[1] >= .5).toDouble(), max: 3, format: (d) => const ['거의 없어요', '낮아요', '보통이에요', '높아요'][d.round()]),
    ],
    caption: (v) {
      final range = v[0].round(), coop = v[1] >= .5;
      if (range == 0) return '한 나라 안의 문제라면 그 나라의 정부가 법과 정책으로 풀 수 있어요.';
      if (coop) return '여러 나라가 힘을 모으니 국경을 넘는 문제도 풀 수 있어요. 파리 협정이나 백신 나눔이 그 예예요.';
      return range == 1 ? '이웃 나라까지 퍼진 문제는 한 나라의 힘만으로 풀기 어려워요.' : '지구 전체에 퍼진 환경 · 감염병 문제는 한 나라의 힘만으로는 풀 수 없어요. 협력이 꼭 필요해요.';
    },
    note: '국경을 넘는 문제에는 협력이 필요하다는 것을 보여 주는 장치예요.',
    goal: (v) => v[0].round() >= 1 && v[1] >= .5,
  ),
};
