/// 중사1-09 인구 분포 · 인구 이동 · 인구 문제 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:po_chain:이름,보일칸수` · `ext:po_contrast:이름` · `ext:po_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms109Chains = <String, CausalChainSpec>{
  'korea': CausalChainSpec(title: '일자리가 만든 인구 이동', nodes: [
    CausalNode(CausalRole.cause, '산업화로 공장과 회사가 늘어요', detail: '1960년대 이후 도시와 공업 지역에 일자리가 크게 늘었어요.'),
    CausalNode(CausalRole.process, '촌락의 젊은 사람이 도시로 가요', detail: '일자리와 높은 임금을 찾아 이촌향도가 활발해졌어요.'),
    CausalNode(CausalRole.process, '수도권 · 대도시에 인구가 모여요', detail: '수도권 인구 비율이 약 20퍼센트에서 약 50퍼센트로 늘었어요.'),
    CausalNode(CausalRole.result, '촌락은 줄고 고령화돼요', detail: '젊은 사람이 떠난 촌락에는 노인 비율이 높아졌어요.'),
  ]),
  'aging': CausalChainSpec(title: '저출산 · 고령화가 불러오는 문제', nodes: [
    CausalNode(CausalRole.cause, '아이가 적게 태어나요', detail: '출생률이 매우 낮아져 어린 인구가 줄어요.'),
    CausalNode(CausalRole.process, '노인 인구 비율이 높아져요', detail: '오래 사는 사람이 늘어 65세 이상 비율이 올라가요.'),
    CausalNode(CausalRole.process, '일할 사람이 줄고 부양 비용이 늘어요', detail: '일하는 나이의 인구는 줄고 연금과 의료 비용은 늘어요.'),
    CausalNode(CausalRole.result, '경제 성장이 느려질 수 있어요', detail: '그래서 출산 · 양육 지원과 노인 일자리 정책이 필요해요.'),
  ]),
  'refugee': CausalChainSpec(title: '난민이 생기는 과정', nodes: [
    CausalNode(CausalRole.cause, '전쟁이나 박해가 일어나요', detail: '내전, 종교나 정치 때문에 생명이 위험해져요.'),
    CausalNode(CausalRole.process, '고향을 떠나 나라 밖으로 가요', detail: '이웃 나라나 먼 나라로 안전한 곳을 찾아가요.'),
    CausalNode(CausalRole.result, '난민으로 보호받아요', detail: '국제 사회는 난민을 위험한 곳으로 강제로 돌려보내지 않기로 했어요.'),
  ]),
  'support': CausalChainSpec(title: '부양 부담이 커지는 과정', nodes: [
    CausalNode(CausalRole.cause, '노인은 늘고 일할 사람은 줄어요', detail: '고령화와 저출산이 함께 나타나요.'),
    CausalNode(CausalRole.process, '한 사람이 돌볼 노인이 늘어요', detail: '일하는 사람 한 명이 맡는 몫이 커져요.'),
    CausalNode(CausalRole.result, '세금 · 연금 · 의료비 부담이 커져요', detail: '사회 전체의 비용이 늘어 대책이 필요해져요.'),
  ]),
  'dist': CausalChainSpec(title: '사람이 모이는 길', nodes: [
    CausalNode(CausalRole.cause, '자연 조건이 좋아요', detail: '기후가 온화하고 평야와 물이 풍부해요.'),
    CausalNode(CausalRole.process, '농사와 생활이 편해 사람이 모여요', detail: '예로부터 인구가 많이 모였어요.'),
    CausalNode(CausalRole.process, '일자리 · 교통 · 교육이 늘어요', detail: '오늘날에는 인문 · 사회적 요인이 더해져요.'),
    CausalNode(CausalRole.result, '인구가 더 모여 인구 밀도가 높아져요', detail: '같은 면적에 사는 사람이 많아져요.'),
  ]),
};

const ms109Contrasts = <String, CausalContrastSpec>{
  'pushpull': CausalContrastSpec(
    situation: '사람들이 사는 곳을 옮길 때',
    a: CausalContrastSide(title: '배출 요인(밀어내는 힘)', rows: [
      ('어디의 일', '살던 곳'),
      ('예', '일자리 부족 · 낮은 임금'),
      ('또 다른 예', '분쟁 · 자연재해'),
      ('하는 일', '떠나게 밀어내요'),
    ]),
    b: CausalContrastSide(title: '흡인 요인(끌어당기는 힘)', rows: [
      ('어디의 일', '새로 가려는 곳'),
      ('예', '풍부한 일자리 · 높은 임금'),
      ('또 다른 예', '좋은 교육 · 의료 시설'),
      ('하는 일', '오도록 끌어당겨요'),
    ]),
    punch: '살던 곳의 밀어내는 힘과 새로운 곳의 끌어당기는 힘이 함께 일해 사람이 움직여요.',
  ),
  'problems': CausalContrastSpec(
    situation: '나라마다 다른 인구 문제',
    a: CausalContrastSide(title: '개발도상국', rows: [
      ('출생률', '아직 높아요'),
      ('인구', '빠르게 늘어요'),
      ('문제', '식량 · 일자리 · 주택 부족'),
      ('또 다른 문제', '도시 문제 · 성비 불균형'),
    ]),
    b: CausalContrastSide(title: '선진국', rows: [
      ('출생률', '낮아요'),
      ('인구', '느리게 늘거나 줄어요'),
      ('문제', '저출산 · 고령화'),
      ('또 다른 문제', '일할 사람 감소 · 부양 부담'),
    ]),
    punch: '같은 인구 문제라도 나라의 발전 단계에 따라 모습이 달라서 대책도 달라요.',
  ),
};

/// 인구 변천 단계(1~4) → 출생률 · 사망률 · 증가 속도 눈금(0 낮음 ~ 3 높음).
int ms109Birth(double stage) => const [3, 3, 2, 1][(stage.round() - 1).clamp(0, 3)];
int ms109Death(double stage) => const [3, 2, 1, 1][(stage.round() - 1).clamp(0, 3)];
int ms109Growth(double stage) => const [1, 3, 2, 0][(stage.round() - 1).clamp(0, 3)];

final ms109WhatIfs = <String, CausalWhatIfSpec>{
  'phase': CausalWhatIfSpec(
    title: '만약 인구 변천이 한 단계씩 나아가면?',
    knobs: const [
      CausalKnob(label: '변천 단계(1 ~ 4단계)', min: 1, max: 4, divisions: 3, initial: 1),
    ],
    gauges: [
      CausalGauge(label: '출생률', value: (v) => ms109Birth(v[0]).toDouble(), max: 3, format: (d) => const ['', '낮아요', '낮아지는 중', '높아요'][d.round()]),
      CausalGauge(label: '사망률', value: (v) => ms109Death(v[0]).toDouble(), max: 3, format: (d) => const ['', '낮아요', '낮아지는 중', '높아요'][d.round()]),
      CausalGauge(label: '인구 증가 속도', value: (v) => ms109Growth(v[0]).toDouble(), max: 3, format: (d) => const ['거의 없어요', '느려요', '조금 느려져요', '폭발적이에요'][d.round()]),
    ],
    caption: (v) {
      switch (v[0].round()) {
        case 1:
          return '출생률과 사망률이 모두 높아요. 태어나는 사람도 많고 세상을 떠나는 사람도 많아서 인구는 천천히 늘어요.';
        case 2:
          return '의학과 위생이 좋아져 사망률이 빠르게 낮아져요. 출생률은 아직 높아서 인구가 폭발적으로 늘어요.';
        case 3:
          return '출생률도 낮아지기 시작해요. 늘어나는 속도가 점점 느려져요.';
        default:
          return '출생률과 사망률이 모두 낮아요. 인구가 거의 늘지 않고, 저출산과 고령화 문제가 나타나요.';
      }
    },
    note: '모형의 흐름을 보여 주는 장치예요. 실제 나라마다 시기와 속도는 달라요.',
    goal: (v) => v[0].round() >= 2,
  ),
};
