/// 중사2-06 국민 경제와 경제 성장 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:ge_chain:이름,보일칸수` · `ext:ge_contrast:이름` · `ext:ge_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms206Chains = <String, CausalChainSpec>{
  'growth': CausalChainSpec(
    title: '경제가 성장하는 길',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '노동 · 자본이 늘어남',
        detail: '일할 사람과 기계 · 공장 같은 생산 시설이 늘어요.',
      ),
      CausalNode(
        CausalRole.process,
        '기술 혁신 · 기업가 정신',
        detail: '더 잘 만드는 기술과 새 일에 도전하는 정신이 생산성을 높여요.',
      ),
      CausalNode(
        CausalRole.process,
        '생산 능력이 커짐',
        detail: '같은 시간에 더 많이, 더 좋은 것을 만들어요.',
      ),
      CausalNode(
        CausalRole.result,
        '실질 국내 총생산 증가',
        detail: '경제가 성장해 소득과 생활 수준이 높아져요.',
      ),
    ],
  ),
  'inflation': CausalChainSpec(
    title: '물가가 오르는 길',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '돈 · 수요가 늘거나 비용이 오름',
        detail: '시중에 돈이 많이 풀리거나, 석유 같은 원자재 값과 임금이 올라요.',
      ),
      CausalNode(
        CausalRole.process,
        '사려는 사람이 많아짐',
        detail: '물건은 그대로인데 사려는 돈이 늘거나, 만드는 비용이 늘어요.',
      ),
      CausalNode(
        CausalRole.process,
        '여러 상품 값이 함께 오름',
        detail: '물가 지수가 기준 100보다 커져요.',
      ),
      CausalNode(
        CausalRole.result,
        '돈의 가치가 떨어짐',
        detail: '같은 돈으로 살 수 있는 양이 줄어 월급이 정해진 사람과 예금한 사람이 불리해요.',
      ),
    ],
  ),
  'life': CausalChainSpec(
    title: '내 생활에서 보는 물가와 일자리',
    nodes: [
      CausalNode(CausalRole.cause, '물가가 오름', detail: '같은 용돈으로 살 수 있는 간식이 줄어요.'),
      CausalNode(
        CausalRole.process,
        '용돈 기입장 쓰기',
        detail: '어디에 얼마를 쓰는지 적으면 꼭 필요한 것이 보여요.',
      ),
      CausalNode(
        CausalRole.process,
        '꼭 필요한 것부터 사기',
        detail: '미리 많이 사 두지 않으면 수요가 줄어 물가 안정에도 보탬이 돼요.',
      ),
      CausalNode(
        CausalRole.result,
        '경제 뉴스의 숫자 읽기',
        detail: '물가 지수와 실업률이 우리 집 생활과 어떻게 이어지는지 따져 봐요.',
      ),
    ],
  ),
};

const ms206Contrasts = <String, CausalContrastSpec>{
  'gdp': CausalContrastSpec(
    situation: '국내 총생산으로 무엇을 알 수 있을까',
    a: CausalContrastSide(
      title: '알려 주는 것',
      rows: [
        ('규모', '한 나라의 생산 규모'),
        ('생활 수준', '1인당 국내 총생산으로 평균을 견줌'),
        ('성장', '해마다 늘었는지 줄었는지'),
      ],
    ),
    b: CausalContrastSide(
      title: '놓치는 것',
      rows: [
        ('분배', '소득이 고르게 나뉘었는지'),
        ('거래 밖', '가사 노동 · 봉사 활동'),
        ('삶의 질', '환경 오염 · 여가'),
      ],
    ),
    punch: '얼마나 만들었는지는 알려 주지만, 어떻게 나뉘고 어떻게 사는지는 다른 지표와 함께 봐요.',
  ),
  'then_now': CausalContrastSpec(
    situation: '경제 성장 전과 후의 우리 생활',
    a: CausalContrastSide(
      title: '1960년대',
      rows: [
        ('1인당 국내 총생산', '100달러 안팎'),
        ('대표 수출품', '섬유 · 가발 · 신발'),
        ('생활', '전기 · 수도가 없는 마을이 많음'),
        ('과제', '가난 · 일자리 부족'),
      ],
    ),
    b: CausalContrastSide(
      title: '오늘날',
      rows: [
        ('1인당 국내 총생산', '3만 달러 넘음'),
        ('대표 수출품', '반도체 · 자동차 · 배'),
        ('생활', '교육 · 의료가 좋아지고 수명이 길어짐'),
        ('과제', '환경 오염 · 빈부 격차'),
      ],
    ),
    punch: '성장으로 생활은 크게 나아졌지만, 열매를 고르게 나누고 환경을 지키는 일이 남았어요.',
  ),
  'infl': CausalContrastSpec(
    situation: '물가가 계속 오를 때와 계속 내릴 때',
    a: CausalContrastSide(
      title: '인플레이션',
      rows: [
        ('물가', '계속 오름'),
        ('돈의 가치', '떨어짐'),
        ('불리한 쪽', '월급이 정해진 사람 · 예금한 사람'),
        ('상대적으로 유리', '땅 · 건물 같은 실물 자산을 가진 사람'),
      ],
    ),
    b: CausalContrastSide(
      title: '디플레이션',
      rows: [
        ('물가', '계속 내림'),
        ('돈의 가치', '오름'),
        ('걱정', '소비를 미뤄 생산과 일자리가 줄어듦'),
        ('결과', '경기가 나빠질 수 있음'),
      ],
    ),
    punch: '물가는 너무 오르지도, 계속 내리지도 않고 안정되는 것이 좋아요.',
  ),
  'unemp': CausalContrastSpec(
    situation: '둘 다 일자리를 잃었는데 까닭이 다를 때',
    a: CausalContrastSide(
      title: '경기적 실업',
      rows: [
        ('까닭', '경기가 나빠져 기업이 생산을 줄임'),
        ('예', '불황으로 공장이 사람을 덜 뽑음'),
        ('대책', '공공 투자로 일자리 만들기'),
      ],
    ),
    b: CausalContrastSide(
      title: '구조적 실업',
      rows: [
        ('까닭', '기술 · 산업 구조가 바뀜'),
        ('예', '자동 기계로 일자리가 사라짐'),
        ('대책', '직업 훈련 · 일자리 정보'),
      ],
    ),
    punch: '까닭이 다르면 대책도 달라요. 경기는 일자리를 만들고, 구조는 새 기술을 익혀요.',
  ),
};

/// 물가 상승률(어림, %): 시중 돈이 늘어나는 정도([money] 0~10) · 정부 지출([spend] 0~10).
int ms206Inflation(double money, double spend) =>
    (money * .6 + spend * .3).round().clamp(0, 9);

/// 실업률(어림, %): 경기([econ] 0 불황 ~ 4 호황) · 직업 훈련([training]).
int ms206Unemp(double econ, bool training) =>
    (9 - econ * 1.5 - (training ? 2 : 0)).round().clamp(2, 10);

String _infl(double d) => d >= 6 ? '빠르게 오름' : (d >= 4 ? '조금 빠름' : '안정');

const _econNames = ['불황', '후퇴', '보통', '회복', '호황'];

final ms206WhatIfs = <String, CausalWhatIfSpec>{
  'infl': CausalWhatIfSpec(
    title: '만약 돈의 양과 정부 지출을 줄이면?',
    knobs: const [
      CausalKnob(
        label: '시중에 돈이 늘어나는 정도',
        min: 0,
        max: 10,
        divisions: 10,
        initial: 8,
      ),
      CausalKnob(label: '정부 지출', min: 0, max: 10, divisions: 10, initial: 8),
    ],
    gauges: [
      CausalGauge(
        label: '물가 상승률(어림)',
        value: (v) => ms206Inflation(v[0], v[1]).toDouble(),
        max: 9,
        format: (d) => '약 ${d.round()}% · ${_infl(d)}',
      ),
    ],
    caption: (v) {
      final r = ms206Inflation(v[0], v[1]);
      if (r >= 6) return '돈과 지출이 많아 사려는 돈이 넘쳐요. 물가가 약 $r%씩 빠르게 올라요.';
      if (r <= 3) return '이자율을 올려 돈을 줄이고 지출을 아끼니 물가 상승이 약 $r%로 누그러졌어요.';
      return '조금 나아졌어요(약 $r%). 돈의 양을 더 줄여 보세요. 중앙은행이 이자율을 올리면 돈이 줄어요.';
    },
    note: '경향을 보여 주는 장치예요. 숫자는 어림한 값이고, 실제 물가는 원자재 값 같은 다른 까닭에도 달라져요.',
    goal: (v) => ms206Inflation(v[0], v[1]) <= 3,
  ),
  'unemp': CausalWhatIfSpec(
    title: '만약 경기가 좋아지고 직업 훈련을 하면?',
    knobs: const [
      CausalKnob(
        label: '경기(0 불황 · 4 호황)',
        min: 0,
        max: 4,
        divisions: 4,
        initial: 1,
      ),
      CausalKnob(label: '직업 훈련 · 일자리 정보 제공', toggle: true),
    ],
    gauges: [
      CausalGauge(
        label: '실업률(어림)',
        value: (v) => ms206Unemp(v[0], v[1] >= .5).toDouble(),
        max: 10,
        format: (d) => '약 ${d.round()}%',
      ),
    ],
    caption: (v) {
      final e = v[0].round().clamp(0, 4),
          tr = v[1] >= .5,
          r = ms206Unemp(v[0], tr);
      if (r <= 4)
        return '${_econNames[e]}${tr ? ' + 직업 훈련' : ''} → 기업이 사람을 더 뽑고 실업률이 약 $r%로 낮아졌어요.';
      if (!tr && e >= 2) return '경기가 나아져 실업률이 약 $r%예요. 바뀐 산업에 맞는 직업 훈련도 켜 보세요.';
      return '경기가 ${_econNames[e]} 단계라 기업이 생산을 줄여 실업률이 약 $r%로 높아요. 경기를 올려 보세요.';
    },
    note: '경향을 보여 주는 장치예요. 숫자는 어림한 값이에요.',
    goal: (v) => ms206Unemp(v[0], v[1] >= .5) <= 4,
  ),
};
