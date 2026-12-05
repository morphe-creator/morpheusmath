/// 중사1-01 내가 사는 세계 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:wd_chain:이름,보일칸수` · `ext:wd_contrast:이름` · `ext:wd_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms101Chains = <String, CausalChainSpec>{
  'lat': CausalChainSpec(
    title: '위도가 생활까지 정하는 길',
    nodes: [
      CausalNode(CausalRole.cause, '위도', detail: '적도에서 얼마나 떨어져 있는지예요.'),
      CausalNode(
        CausalRole.process,
        '햇빛을 받는 각도',
        detail: '낮은 위도는 거의 수직으로, 높은 위도는 비스듬히 받아요.',
      ),
      CausalNode(
        CausalRole.process,
        '땅이 받는 에너지 · 기온',
        detail: '비스듬한 빛은 넓게 퍼져 같은 넓이에 닿는 에너지가 적어요.',
      ),
      CausalNode(
        CausalRole.result,
        '기후와 생활',
        detail: '일 년 내내 더운 곳, 사계절이 뚜렷한 곳, 겨울이 긴 곳으로 나뉘어 생활 모습이 달라요.',
      ),
    ],
  ),
  'dokdo': CausalChainSpec(
    title: '독도가 소중한 까닭',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '가장 동쪽 끝 영토',
        detail: '경상북도 울릉군에 속한 화산섬이에요.',
      ),
      CausalNode(
        CausalRole.process,
        '영해와 바다의 범위',
        detail: '독도를 기준으로 영해와 우리 바다의 범위가 넓어져요.',
      ),
      CausalNode(
        CausalRole.process,
        '풍부한 바다',
        detail: '찬 바닷물과 따뜻한 바닷물이 만나 물고기가 많고, 바다 밑에 자원이 있어요.',
      ),
      CausalNode(
        CausalRole.result,
        '지키고 알리기',
        detail: '날씨 관측과 바닷길 지키기에도 중요해 우리가 알고 지켜야 해요.',
      ),
    ],
  ),
  'local': CausalChainSpec(
    title: '우리 지역 문제를 지도로 풀기',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '문제 고르기',
        detail: '위험한 길, 부족한 쉼터처럼 우리 동네의 문제를 정해요.',
      ),
      CausalNode(
        CausalRole.process,
        '지리 정보 모으기',
        detail: '직접 걸어 보고, 지도 앱과 위성 사진으로 정보를 모아요.',
      ),
      CausalNode(
        CausalRole.process,
        '지도로 나타내기',
        detail: '문제가 있는 곳을 지도에 표시하고 겹쳐 보며 까닭을 찾아요.',
      ),
      CausalNode(
        CausalRole.result,
        '해결 방법 제안',
        detail: '어디를 어떻게 바꾸면 좋을지 친구들과 함께 제안해요.',
      ),
    ],
  ),
};

const ms101Contrasts = <String, CausalContrastSpec>{
  'season': CausalContrastSpec(
    situation: '12월, 같은 날인데 계절이 다를 때',
    a: CausalContrastSide(
      title: '북반구(서울)',
      rows: [('햇빛', '비스듬히 · 낮이 짧음'), ('기울기', '태양 반대쪽으로 기움'), ('계절', '겨울')],
    ),
    b: CausalContrastSide(
      title: '남반구(시드니)',
      rows: [('햇빛', '똑바로 · 낮이 긺'), ('기울기', '태양 쪽으로 기움'), ('계절', '여름')],
    ),
    punch: '자전축이 기울어 있어서 같은 날에도 두 반구가 햇빛을 받는 각도가 반대예요.',
  ),
  'pos': CausalContrastSpec(
    situation: '대륙과 바다 사이 반도라는 위치',
    a: CausalContrastSide(
      title: '기회',
      rows: [
        ('나아갈 길', '대륙과 바다로 모두'),
        ('경제', '동북아시아 교역 · 물류의 길목(지경학)'),
        ('예', '부산항 · 인천 공항'),
      ],
    ),
    b: CausalContrastSide(
      title: '숙제',
      rows: [
        ('주변', '대륙 세력과 해양 세력이 만남(지정학)'),
        ('역사', '다툼의 무대가 되기도 함'),
        ('오늘', '평화와 협력을 이끌 외교가 중요'),
      ],
    ),
    punch: '같은 위치도 어떻게 쓰느냐에 따라 기회가 되기도, 숙제가 되기도 해요.',
  ),
  'net': CausalContrastSpec(
    situation: '교통과 통신이 발달하기 전과 후',
    a: CausalContrastSide(
      title: '옛날',
      rows: [
        ('먼 나라 가기', '배로 몇 달'),
        ('소식 전하기', '편지로 몇 주'),
        ('물건', '가까운 곳에서 난 것 위주'),
      ],
    ),
    b: CausalContrastSide(
      title: '오늘날',
      rows: [
        ('먼 나라 가기', '비행기로 하루'),
        ('소식 전하기', '인터넷으로 바로'),
        ('물건', '세계 곳곳의 물건이 며칠 만에'),
      ],
    ),
    punch: '연결이 늘수록 지역끼리 주고받는 것이 많아져, 서로 기대어 살게 돼요.',
  ),
};

/// 후보지 9칸(인구가 많음 · 큰길에서 가까움 · 홍수 위험 낮음). 문제 ②의 지도와는 다른 연습용 동네.
const _cells = <(bool, bool, bool)>[
  (true, true, true),
  (true, false, true),
  (false, true, true),
  (true, true, false),
  (false, false, true),
  (true, false, false),
  (false, true, false),
  (false, false, false),
  (true, true, false),
];

/// 켠 조건(인구 [pop] · 큰길 [road] · 홍수 안전 [safe])을 모두 만족하는 후보지 수.
int ms101Candidates(bool pop, bool road, bool safe) => _cells
    .where((c) => (!pop || c.$1) && (!road || c.$2) && (!safe || c.$3))
    .length;

final ms101WhatIfs = <String, CausalWhatIfSpec>{
  'gis': CausalWhatIfSpec(
    title: '만약 지도를 한 장씩 더 겹치면?',
    knobs: const [
      CausalKnob(label: '인구가 많은 곳 지도', toggle: true),
      CausalKnob(label: '큰길에서 가까운 곳 지도', toggle: true),
      CausalKnob(label: '홍수 위험이 낮은 곳 지도', toggle: true),
    ],
    gauges: [
      CausalGauge(
        label: '남은 후보지',
        value: (v) =>
            ms101Candidates(v[0] >= .5, v[1] >= .5, v[2] >= .5).toDouble(),
        max: 9,
        format: (d) => '${d.round()}곳',
      ),
    ],
    caption: (v) {
      final on = v.where((x) => x >= .5).length,
          n = ms101Candidates(v[0] >= .5, v[1] >= .5, v[2] >= .5);
      if (on == 0) return '아직 아무 조건도 겹치지 않았어요. 9곳 모두 후보예요. 스위치를 하나 켜 보세요.';
      if (on == 3) return '세 지도를 모두 겹쳤더니 $n곳만 남았어요. 모든 조건을 함께 만족하는 곳이에요.';
      return '지도 $on장을 겹쳐 $n곳이 남았어요. 조건을 더할수록 후보지가 줄어요.';
    },
    note: '연습용 동네예요. 실제 지리 정보 시스템은 컴퓨터로 훨씬 많은 지도를 겹쳐요.',
    goal: (v) => v.every((x) => x >= .5),
  ),
};
