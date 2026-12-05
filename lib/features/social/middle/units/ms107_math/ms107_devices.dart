/// 중사1-07 문화의 의미와 다양성 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:cu_chain:이름,보일칸수` · `ext:cu_contrast:이름` · `ext:cu_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms107Chains = <String, CausalChainSpec>{
  'culture': CausalChainSpec(title: '문화가 만들어지고 전해지는 길', nodes: [
    CausalNode(CausalRole.cause, '같은 사회에서 살아요', detail: '가족 · 학교 · 이웃과 함께 한 사회를 이루어요.'),
    CausalNode(CausalRole.process, '배우고 함께 지녀요', detail: '태어난 뒤 배우고(학습성), 구성원이 함께 지녀요(공유성).'),
    CausalNode(CausalRole.process, '쌓이고 바뀌며 전해져요', detail: '앞 세대에 새것이 더해지고(축적성), 시간이 흐르며 바뀌어요(변동성).'),
    CausalNode(CausalRole.result, '생활 양식 전체가 이어져요', detail: '한 요소가 바뀌면 다른 요소도 함께 바뀌어요(전체성).'),
  ]),
  'env': CausalChainSpec(title: '환경이 다르면 문화도 달라요', nodes: [
    CausalNode(CausalRole.cause, '자연환경 · 인문 환경이 달라요', detail: '기후와 지형, 그리고 종교 · 역사 · 산업이 지역마다 달라요.'),
    CausalNode(CausalRole.process, '그곳에서 살아갈 방법을 찾아요', detail: '사람들은 주어진 환경 안에서 먹고 입고 살 방법을 만들어요.'),
    CausalNode(CausalRole.process, '의식주 · 종교 · 관습이 달라져요', detail: '털옷과 얇은 옷, 두꺼운 벽과 기둥 위의 집, 먹지 않는 음식이 생겨요.'),
    CausalNode(CausalRole.result, '세계의 문화가 다양해져요', detail: '지역마다 서로 다른 생활 양식이 이어져 내려와요.'),
  ]),
  'ethno': CausalChainSpec(title: '자문화 중심주의의 위험', nodes: [
    CausalNode(CausalRole.cause, '우리 문화만 가장 낫다고 믿어요', detail: '자기 문화를 기준으로 삼아요.'),
    CausalNode(CausalRole.process, '다른 문화를 낮춰 봐요', detail: '낯선 문화를 이상하고 뒤떨어진 것으로 여겨요.'),
    CausalNode(CausalRole.process, '무시 · 차별 · 갈등이 생겨요', detail: '다른 문화를 존중하지 않아 다툼이 생겨요.'),
    CausalNode(CausalRole.result, '고립될 수 있어요', detail: '집단의 결속은 높아도 국제 사회에서 외톨이가 될 수 있어요.'),
  ]),
  'sadae': CausalChainSpec(title: '문화 사대주의의 위험', nodes: [
    CausalNode(CausalRole.cause, '남의 문화가 더 낫다고 믿어요', detail: '다른 나라나 다른 집단의 문화를 우러러봐요.'),
    CausalNode(CausalRole.process, '우리 문화를 낮춰 봐요', detail: '우리 것은 촌스럽고 뒤떨어졌다고 여겨요.'),
    CausalNode(CausalRole.process, '남의 것을 무조건 따라 해요', detail: '새 문화를 받아들이기는 쉬워져요.'),
    CausalNode(CausalRole.result, '주체성과 정체성을 잃어요', detail: '우리 문화의 고유한 가치가 사라질 수 있어요.'),
  ]),
  'relative': CausalChainSpec(title: '문화 상대주의로 이해하는 길', nodes: [
    CausalNode(CausalRole.cause, '낯선 문화를 만나요', detail: '내 생각과 다른 모습이 보여요.'),
    CausalNode(CausalRole.process, '그 사회의 환경과 역사를 알아봐요', detail: '왜 그런 생활 방식이 생겼는지 까닭을 찾아요.'),
    CausalNode(CausalRole.process, '그 사회에서의 뜻을 이해해요', detail: '그 문화가 그곳 사람들에게 갖는 의미를 알게 돼요.'),
    CausalNode(CausalRole.result, '갈등이 줄고 서로 존중해요', detail: '다름을 이상한 것이 아니라 다른 것으로 보게 돼요.'),
  ]),
};

const ms107Contrasts = <String, CausalContrastSpec>{
  'meaning': CausalContrastSpec(
    situation: '「문화」라는 말을 두 가지 뜻으로 쓸 때',
    a: CausalContrastSide(title: '좁은 의미의 문화', rows: [
      ('뜻', '교양 있고 세련된 생활'),
      ('예', '문화생활 · 문화인 · 문화 시설'),
      ('범위', '예술 · 교양 · 취미'),
      ('쓰는 말', '「문화가 높다 · 낮다」'),
    ]),
    b: CausalContrastSide(title: '넓은 의미의 문화', rows: [
      ('뜻', '한 사회 사람들이 함께 지닌 생활 양식 전체'),
      ('예', '식사 예절 · 명절 · 언어 · 종교'),
      ('범위', '의식주 · 언어 · 종교 · 가치관 · 예절'),
      ('쓰는 말', '「문화가 다르다」'),
    ]),
    punch: '사회과학에서 말하는 문화는 대개 넓은 의미예요. 높고 낮음이 없고, 서로 달라요.',
  ),
  'stance': CausalContrastSpec(
    situation: '자기 문화와 다른 문화를 견줄 때',
    a: CausalContrastSide(title: '자문화 중심주의', rows: [
      ('생각', '우리 문화가 가장 우월해요'),
      ('다른 문화는', '낮춰 보고 무시해요'),
      ('좋은 점', '집단의 결속이 단단해져요'),
      ('위험', '갈등 · 국제 사회에서 고립'),
    ]),
    b: CausalContrastSide(title: '문화 사대주의', rows: [
      ('생각', '남의 문화가 더 우월해요'),
      ('우리 문화는', '낮춰 보고 부끄러워해요'),
      ('좋은 점', '새 문화를 받아들이기 쉬워요'),
      ('위험', '주체성 · 정체성을 잃어요'),
    ]),
    punch: '누구를 높이든, 한쪽만 높고 한쪽은 낮다고 보면 둘 다 치우친 태도예요.',
  ),
  'relativism': CausalContrastSpec(
    situation: '낯선 문화를 이해하려 할 때',
    a: CausalContrastSide(title: '문화 상대주의', rows: [
      ('태도', '그 사회의 환경 · 역사 속에서 이해해요'),
      ('판단 기준', '그 문화가 생긴 까닭과 뜻'),
      ('보편 윤리', '함께 고려해요'),
      ('결과', '문화 갈등이 줄어요'),
    ]),
    b: CausalContrastSide(title: '극단적 문화 상대주의', rows: [
      ('태도', '무슨 관습이든 그 문화니까 인정해요'),
      ('판단 기준', '「그 나라 문화」라는 말 하나'),
      ('보편 윤리', '따지지 않아요'),
      ('결과', '인권을 해치는 관습도 막지 못해요'),
    ]),
    punch: '이해하는 것과 무엇이든 인정하는 것은 달라요. 생명 · 존엄 · 자유 · 평등은 기준으로 남아요.',
  ),
};

/// 스마트폰이 퍼진 정도 → 함께 바뀐 생활 영역 수(전체성).
int ms107ChangedAreas(double level) => const [0, 1, 3, 4][level.round().clamp(0, 3)];

const ms107Climates = <String>['추운 지역', '건조한 사막 지역', '덥고 비가 많은 열대 지역'];

/// 기후 → 옷의 두께(3 두꺼움 · 1 얇음).
int ms107Thick(double k) => const [3, 2, 1][k.round().clamp(0, 2)];

final ms107WhatIfs = <String, CausalWhatIfSpec>{
  'phone': CausalWhatIfSpec(
    title: '만약 스마트폰이 널리 퍼지면?',
    knobs: const [
      CausalKnob(label: '스마트폰이 퍼진 정도(0 없음 · 3 모두)', min: 0, max: 3, divisions: 3),
    ],
    gauges: [
      CausalGauge(label: '바뀐 영역', value: (v) => ms107ChangedAreas(v[0]).toDouble(), max: 4, format: (d) => '${d.round()}가지'),
    ],
    caption: (v) {
      final n = ms107ChangedAreas(v[0]);
      return switch (n) {
        0 => '아직 스마트폰이 없어요. 편지와 전화로 소식을 전하고, 가게에 가서 물건을 사요.',
        1 => '연락하는 방식이 먼저 바뀌어요. 문자와 메신저로 소식을 나눠요.',
        3 => '연락뿐 아니라 쇼핑과 공부 방식도 함께 바뀌어요. 한 가지가 바뀌자 다른 것도 따라 바뀌었어요.',
        _ => '연락, 쇼핑, 공부, 여가까지 모두 바뀌었어요. 문화는 요소끼리 이어져 있어서 한 곳이 바뀌면 다른 곳도 바뀌어요(전체성).',
      };
    },
    note: '전체성을 보여 주는 장치예요. 영역 수는 쉬운 예로 센 값이에요.',
    goal: (v) => v[0].round() >= 2,
  ),
  'climate': CausalWhatIfSpec(
    title: '만약 사는 곳의 기후가 다르다면?',
    knobs: const [
      CausalKnob(label: '기후(0 추움 · 1 건조 · 2 덥고 비 많음)', min: 0, max: 2, divisions: 2),
    ],
    gauges: [
      CausalGauge(label: '옷의 두께(경향)', value: (v) => ms107Thick(v[0]).toDouble(), max: 3, format: (d) => const ['', '얇아요', '보통이에요', '두꺼워요'][d.round()]),
    ],
    caption: (v) {
      switch (v[0].round()) {
        case 0:
          return '추운 지역은 털가죽과 두꺼운 옷으로 체온을 지키고, 벽이 두꺼운 집을 지어 열을 붙잡아요.';
        case 1:
          return '건조한 사막은 햇볕과 모래바람을 막는 헐렁한 긴 옷을 입고, 두꺼운 흙벽돌 집으로 낮의 열을 막아요.';
        default:
          return '덥고 비가 많은 열대는 얇고 가벼운 옷을 입고, 습기와 해충을 피해 바닥을 띄운 고상 가옥에서 살아요.';
      }
    },
    note: '경향을 보여 주는 장치예요. 같은 기후라도 지역마다 모습이 조금씩 달라요.',
    goal: (v) => v[0].round() >= 1,
  ),
  'limit': CausalWhatIfSpec(
    title: '만약 낯선 관습이 사람을 해친다면?',
    knobs: const [
      CausalKnob(label: '그 사회에서 오래 이어진 관습이에요', toggle: true, initial: 1),
      CausalKnob(label: '사람의 생명 · 존엄 · 자유 · 평등을 해쳐요', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '이해해 볼 필요', value: (v) => 3, max: 3, format: (d) => '언제나 필요해요'),
      CausalGauge(label: '인정할 수 있는 정도', value: (v) => v[1] >= .5 ? 0 : (v[0] >= .5 ? 3 : 2), max: 3, format: (d) => const ['인정할 수 없어요', '조금', '대체로 인정', '존중해요'][d.round()]),
    ],
    caption: (v) {
      final harm = v[1] >= .5, old = v[0] >= .5;
      if (harm) return '그 사회의 배경을 이해해 볼 수는 있어도, 보편 윤리를 해치는 관습은 인정할 수 없어요. 성찰하고 바꾸어 가야 해요.';
      if (old) return '사람을 해치지 않는 다름이에요. 그 사회의 환경과 역사 속에서 이해하고 존중해요.';
      return '사람을 해치지 않는 다름이에요. 낯설어도 이상한 것이 아니라 다른 것으로 봐요.';
    },
    note: '문화 상대주의에도 한계가 있다는 것을 보여 주는 장치예요.',
    goal: (v) => v[1] >= .5,
  ),
};
