/// 중과 (8) 물질의 특성 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:sci_chain:이름:보일칸수` · `ext:sci_contrast:이름` · `ext:sci_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

import 'g2u08_figures.dart' show kSolA;

const g2u08Chains = <String, CausalChainSpec>{
  'float': CausalChainSpec(title: '식용유가 물 위에 뜨는 까닭', nodes: [
    CausalNode(CausalRole.cause, '같은 부피로 비교', detail: '두 액체를 같은 부피만큼 떠서 질량을 재요.'),
    CausalNode(CausalRole.process, '식용유가 더 가벼움', detail: '10 mL가 물은 10 g, 식용유는 약 9 g이에요.'),
    CausalNode(CausalRole.process, '밀도가 더 작음', detail: '1 mL당 질량이 작다는 뜻이에요.'),
    CausalNode(CausalRole.result, '위로 떠요', detail: '밀도가 작은 물질이 위, 큰 물질이 아래에 자리 잡아요.'),
  ]),
  'egg': CausalChainSpec(title: '소금물에서 달걀이 뜨는 까닭', nodes: [
    CausalNode(CausalRole.cause, '소금을 더 녹임', detail: '부피는 거의 그대로인데 녹은 소금만큼 질량이 늘어요.'),
    CausalNode(CausalRole.process, '같은 부피가 더 무거움', detail: '1 mL당 질량, 곧 밀도가 커져요.'),
    CausalNode(CausalRole.process, '달걀보다 밀도가 커짐', detail: '달걀 밀도는 맹물보다 조금 커요.'),
    CausalNode(CausalRole.result, '달걀이 떠올라요', detail: '혼합물은 섞인 비율에 따라 밀도가 달라져요.'),
  ]),
  'boil': CausalChainSpec(title: '끓는 동안 온도가 그대로인 까닭', nodes: [
    CausalNode(CausalRole.cause, '계속 열을 가함', detail: '불은 끄지 않았어요.'),
    CausalNode(CausalRole.process, '열이 상태 변화에 쓰임', detail: '액체 입자가 기체로 떨어져 나가는 데 열을 써요.'),
    CausalNode(CausalRole.process, '온도가 오르지 않음', detail: '다 끓을 때까지 평평한 구간이 생겨요.'),
    CausalNode(CausalRole.result, '끓는점이 일정', detail: '순물질은 양 · 불 세기와 관계없이 같은 온도에서 끓어요.'),
  ]),
  'mixboil': CausalChainSpec(title: '소금물이 끓는 동안 온도가 오르는 까닭', nodes: [
    CausalNode(CausalRole.cause, '물만 끓어 나감', detail: '소금은 끓어 나가지 않고 남아요.'),
    CausalNode(CausalRole.process, '남은 소금물이 진해짐', detail: '물에 대한 소금의 비율이 커져요.'),
    CausalNode(CausalRole.process, '끓는 온도가 높아짐', detail: '진할수록 더 높은 온도에서 끓어요.'),
    CausalNode(CausalRole.result, '온도가 조금씩 올라요', detail: '혼합물은 끓는점이 일정하지 않아요.'),
  ]),
  'crystal': CausalChainSpec(title: '식히면 결정이 나오는 까닭', nodes: [
    CausalNode(CausalRole.cause, '뜨거울 때 많이 녹임', detail: '60 °C 물 100 g에 A 80 g이 녹아 있어요.'),
    CausalNode(CausalRole.process, '식으면 용해도가 작아짐', detail: '20 °C에서는 30 g까지만 녹을 수 있어요.'),
    CausalNode(CausalRole.process, '녹을 자리를 넘침', detail: '80 − 30 = 50 g이 더 이상 녹아 있을 수 없어요.'),
    CausalNode(CausalRole.result, '50 g이 결정으로 나와요', detail: '이것을 석출이라고 해요.'),
  ]),
  'distill': CausalChainSpec(title: '증류로 에탄올을 먼저 얻는 까닭', nodes: [
    CausalNode(CausalRole.cause, '물 + 에탄올을 가열', detail: '두 액체의 끓는점은 물 100 °C, 에탄올 78 °C예요.'),
    CausalNode(CausalRole.process, '에탄올이 먼저 기체로', detail: '끓는점이 낮은 쪽이 먼저 끓어 나가요.'),
    CausalNode(CausalRole.process, '냉각관에서 다시 액체로', detail: '찬물이 둘러싼 관을 지나며 식어요.'),
    CausalNode(CausalRole.result, '에탄올이 모여요', detail: '끓는점 차이로 액체 혼합물을 나눴어요.'),
  ]),
  'chroma': CausalChainSpec(title: '크로마토그래피로 색소가 나뉘는 까닭', nodes: [
    CausalNode(CausalRole.cause, '물이 종이를 타고 오름', detail: '종이 끝을 물에 담가 두어요.'),
    CausalNode(CausalRole.process, '색소가 물을 따라감', detail: '잉크 점의 색소가 물에 녹아 함께 올라가요.'),
    CausalNode(CausalRole.process, '따라가는 빠르기가 다름', detail: '색소마다 물에 녹는 정도와 종이에 붙는 정도가 달라요.'),
    CausalNode(CausalRole.result, '높이가 달라져 나뉘어요', detail: '점이 여러 개면 혼합물, 하나면 순물질일 수 있어요.'),
  ]),
};

const g2u08Contrasts = <String, CausalContrastSpec>{
  'amount': CausalContrastSpec(
    situation: '물 10 mL와 물 100 mL를 비교하면',
    a: CausalContrastSide(title: '양에 따라 변하는 값', rows: [('예', '질량 · 부피 · 온도'), ('10 mL → 100 mL', '10배로 변해요'), ('물질 구별', '할 수 없어요')], example: '무거운 것이 꼭 다른 물질은 아니에요.'),
    b: CausalContrastSide(title: '물질의 특성', rows: [('예', '밀도 · 끓는점 · 녹는점 · 용해도'), ('10 mL → 100 mL', '그대로예요'), ('물질 구별', '할 수 있어요')], example: '물은 양이 달라도 100 °C에서 끓어요.'),
    punch: '양을 바꿔도 그대로인 값만 물질을 구별하는 데 써요.',
  ),
  'pure_mix': CausalContrastSpec(
    situation: '물(증류수)과 소금물을 가열하면',
    a: CausalContrastSide(title: '순물질', rows: [('성분', '한 가지 물질'), ('끓는 동안', '온도 일정 (물 100 °C)'), ('밀도', '늘 같은 값'), ('예', '증류수 · 금 · 산소 · 에탄올')]),
    b: CausalContrastSide(title: '혼합물', rows: [('성분', '두 가지 이상 섞임'), ('끓는 동안', '온도가 조금씩 오름'), ('밀도', '섞인 비율에 따라 다름'), ('예', '소금물 · 공기 · 우유 · 바닷물')]),
    punch: '특성 값이 일정하면 순물질, 비율 따라 달라지면 혼합물이에요.',
  ),
};

String _f1(double v) => v.toStringAsFixed(1);

final g2u08WhatIfs = <String, CausalWhatIfSpec>{
  'density': CausalWhatIfSpec(
    title: '만약 질량과 부피를 바꾸면?',
    knobs: const [
      CausalKnob(label: '질량', min: 10, max: 80, divisions: 7, initial: 40, unit: 'g'),
      CausalKnob(label: '부피', min: 10, max: 80, divisions: 7, initial: 40, unit: 'mL'),
    ],
    gauges: [
      CausalGauge(label: '밀도(g/mL)', value: (v) => (v[0] / v[1]).clamp(0, 4).toDouble(), max: 4, format: (d) => _f1(d)),
    ],
    caption: (v) {
      final d = v[0] / v[1];
      final where = d < 1 ? '물(1.0)보다 작아 물에 떠요' : (d > 1 ? '물(1.0)보다 커서 가라앉아요' : '물과 같아 물속에 머물러요');
      return '밀도 = ${v[0].round()} ÷ ${v[1].round()} = ${_f1(d)} g/mL → $where.';
    },
    note: '질량과 부피를 같은 배수로 바꾸면 밀도는 그대로예요.',
    goal: (v) => v[0] / v[1] < 1,
  ),
  'solubility': CausalWhatIfSpec(
    title: '만약 물의 온도를 바꾸면?',
    knobs: const [CausalKnob(label: '물의 온도', min: 0, max: 80, divisions: 4, initial: 20, unit: '°C')],
    gauges: [
      CausalGauge(label: '물 100 g에 녹는 A의 최대 양(g)', value: (v) => (kSolA[v[0].round()] ?? 0).toDouble(), max: 130, format: (g) => '${g.round()} g'),
    ],
    caption: (v) => '${v[0].round()} °C 물 100 g에는 A가 최대 ${kSolA[v[0].round()]} g 녹아요. 온도가 높을수록 더 많이 녹아요.',
    note: '물질 A의 값(교과서 그래프와 같은 모양의 예)이에요.',
    goal: (v) => v[0] >= 80,
  ),
};
