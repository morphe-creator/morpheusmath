/// 중과 (14) 전기와 자기 — 공통 인과 장치(원인 사슬 · 대비 · 만약) 데이터.
/// 원고에서 `그림: ext:u14_chain:이름` · `ext:u14_contrast:이름` · `ext:u14_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const g2u14Chains = <String, CausalChainSpec>{
  'rub': CausalChainSpec(title: '문지르면 두 물체가 서로 다른 전하를 띠는 까닭', nodes: [
    CausalNode(CausalRole.cause, '두 물체를 문지름', detail: '풍선과 머리카락이 맞닿아 비벼져요.'),
    CausalNode(CausalRole.process, '전자가 한쪽으로 이동', detail: '원자핵은 그대로, 전자만 옮겨 가요.'),
    CausalNode(CausalRole.process, '전자를 얻은 쪽 (−) · 잃은 쪽 (+)', detail: '얻은 수 = 잃은 수예요.'),
    CausalNode(CausalRole.result, '서로 끌어당김', detail: '다른 전하끼리는 인력이 작용해요.'),
  ]),
  'induction': CausalChainSpec(title: '대전체를 가까이 하면 금속박이 벌어지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '(−)대전체를 가까이', detail: '금속판에 닿지 않아도 돼요.'),
    CausalNode(CausalRole.process, '금속 속 전자가 밀려남', detail: '같은 전하끼리 척력이 작용해요.'),
    CausalNode(CausalRole.process, '두 금속박이 모두 (−)', detail: '전자가 아래로 몰려요.'),
    CausalNode(CausalRole.result, '금속박이 벌어짐', detail: '같은 전하끼리 밀어내요.'),
  ]),
  'ohm': CausalChainSpec(title: '전압을 높이면 전류가 커지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '전압을 높임', detail: '전지를 더 이어요.'),
    CausalNode(CausalRole.process, '전하를 미는 능력이 커짐', detail: '높이 차가 커진 물과 같아요.'),
    CausalNode(CausalRole.process, '저항은 그대로', detail: '같은 니크롬선이에요.'),
    CausalNode(CausalRole.result, '전류가 전압에 비례해 커짐', detail: '전압 2배 → 전류 2배'),
  ]),
  'home': CausalChainSpec(title: '집 안 배선을 병렬로 하는 까닭', nodes: [
    CausalNode(CausalRole.cause, '기구마다 갈래로 이음', detail: '병렬연결이에요.'),
    CausalNode(CausalRole.process, '모든 기구에 같은 전압', detail: '모두 220 V를 받아요.'),
    CausalNode(CausalRole.process, '한 갈래가 끊겨도 다른 갈래는 흐름', detail: '하나를 꺼도 나머지는 켜져요.'),
    CausalNode(CausalRole.result, '기구를 따로 켜고 끔', detail: '대신 많이 켜면 전체 전류가 커져요.'),
  ]),
  'wire': CausalChainSpec(title: '전류가 흐르면 나침반이 움직이는 까닭', nodes: [
    CausalNode(CausalRole.cause, '도선에 전류가 흐름', detail: '스위치를 닫아요.'),
    CausalNode(CausalRole.process, '도선 둘레에 원 모양 자기장', detail: '오른손으로 감아쥐는 방향이에요.'),
    CausalNode(CausalRole.result, '나침반 바늘이 원을 따라 놓임', detail: '전류 방향을 바꾸면 반대로 돌아요.'),
  ]),
  'motor': CausalChainSpec(title: '전동기가 계속 도는 까닭', nodes: [
    CausalNode(CausalRole.cause, '자석 사이 코일에 전류', detail: '코일의 두 변에 반대 방향으로 흘러요.'),
    CausalNode(CausalRole.process, '두 변이 반대 방향으로 힘을 받음', detail: '한쪽은 위로, 한쪽은 아래로'),
    CausalNode(CausalRole.process, '반 바퀴마다 전류 방향이 바뀜', detail: '정류자가 바꿔 줘요.'),
    CausalNode(CausalRole.result, '같은 방향으로 계속 회전', detail: '선풍기 · 세탁기 · 전기 자동차'),
  ]),
  'answer': CausalChainSpec(title: '전하의 이동에서 전동기까지', nodes: [
    CausalNode(CausalRole.cause, '전자가 이동함', detail: '쌓이면 정전기, 흐르면 전류예요.'),
    CausalNode(CausalRole.process, '전압이 전류를 흐르게 함', detail: '저항이 크기를 정해요.'),
    CausalNode(CausalRole.process, '전류가 에너지를 나르고 자기장을 만듦', detail: '빛 · 열 · 소리 · 운동 · 전자석'),
    CausalNode(CausalRole.result, '자기장 속 전류가 힘을 받아 회전', detail: '전동기'),
  ]),
};

const g2u14Contrasts = <String, CausalContrastSpec>{
  'connect': CausalContrastSpec(
    situation: '같은 전구 두 개를 이을 때',
    a: CausalContrastSide(title: '직렬연결', rows: [('길', '한 줄(외길)'), ('전류', '어디나 같음'), ('전압', '나뉘어 걸림'), ('하나를 빼면', '모두 꺼짐')]),
    b: CausalContrastSide(title: '병렬연결', rows: [('길', '여러 갈래'), ('전류', '갈래마다 나뉨'), ('전압', '모두 같음'), ('하나를 빼면', '나머지는 켜짐')]),
    punch: '직렬은 전류가 같고, 병렬은 전압이 같아요.',
  ),
  'magnetism': CausalContrastSpec(
    situation: '전류와 자기장이 만날 때',
    a: CausalContrastSide(title: '전류가 만드는 자기장', rows: [('무엇이', '전류가 자기장을 만듦'), ('자석이 필요?', '없어도 됨'), ('쓰임', '전자석 기중기 · 초인종')]),
    b: CausalContrastSide(title: '자기장 속 전류가 받는 힘', rows: [('무엇이', '자석의 자기장 속 전류가 힘을 받음'), ('자석이 필요?', '있어야 함'), ('쓰임', '전동기 · 스피커')]),
    punch: '전자석은 자기장을 「만들고」, 전동기는 자기장 속에서 「힘을 받아요」.',
  ),
};

String _lv(double d, double m) => d >= m * .6 ? '셈' : (d >= m * .25 ? '보통' : '약함');

String _r(double v) => v.round().toString();

final g2u14WhatIfs = <String, CausalWhatIfSpec>{
  'force': CausalWhatIfSpec(
    title: '만약 전하의 양과 거리를 바꾸면?',
    knobs: const [
      CausalKnob(label: '전하의 양', min: 1, max: 3, divisions: 2, initial: 1, unit: '배'),
      CausalKnob(label: '거리', min: 1, max: 3, divisions: 2, initial: 2, unit: '칸'),
    ],
    gauges: [CausalGauge(label: '전기력의 세기', value: (v) => (v[0] * v[0] / (v[1] * v[1])).clamp(0, 9).toDouble(), max: 9, format: (d) => _lv(d, 9))],
    caption: (v) => v[1] <= 1
        ? '아주 가까워서 전기력이 세요. 전하가 많을수록 더 세요.'
        : (v[1] >= 3 ? '멀리 떨어져 전기력이 약해요.' : '전하의 양이 많을수록, 거리가 가까울수록 전기력이 커져요.'),
    note: '세기의 경향을 보여 주는 그림이에요.',
    goal: (v) => v[1] <= 1,
  ),
  'wire': CausalWhatIfSpec(
    title: '만약 니크롬선의 길이와 굵기를 바꾸면?',
    knobs: const [
      CausalKnob(label: '길이', min: 1, max: 3, divisions: 2, initial: 1, unit: '배'),
      CausalKnob(label: '굵기(단면적)', min: 1, max: 3, divisions: 2, initial: 1, unit: '배'),
    ],
    gauges: [
      CausalGauge(label: '저항', value: (v) => v[0] / v[1], max: 3, format: (d) => _lv(d, 3)),
      CausalGauge(label: '같은 전압에서 전류', value: (v) => v[1] / v[0], max: 3, format: (d) => _lv(d, 3)),
    ],
    caption: (v) => '길이 ${_r(v[0])}배 · 굵기 ${_r(v[1])}배 → 길수록 저항이 커지고, 굵을수록 저항이 작아져 전류가 잘 흘러요.',
    note: '같은 물질 · 같은 온도에서의 경향이에요.',
    goal: (v) => v[0] >= 3,
  ),
  'power': CausalWhatIfSpec(
    title: '만약 소비 전력과 사용 시간을 바꾸면?',
    knobs: const [
      CausalKnob(label: '소비 전력', min: 10, max: 200, divisions: 19, initial: 40, unit: 'W'),
      CausalKnob(label: '사용 시간', min: 1, max: 5, divisions: 4, initial: 3, unit: '시간'),
    ],
    gauges: [CausalGauge(label: '전력량', value: (v) => v[0] * v[1], max: 1000, format: (d) => '${d.round()} Wh')],
    caption: (v) => '${_r(v[0])} W × ${_r(v[1])}시간 = ${_r(v[0] * v[1])} Wh예요. 시간이 두 배면 전력량도 두 배예요.',
    goal: (v) => v[1] >= 5,
  ),
  'magnet': CausalWhatIfSpec(
    title: '만약 전류의 세기와 감은 수를 바꾸면?',
    knobs: const [
      CausalKnob(label: '전류의 세기', min: 1, max: 3, divisions: 2, initial: 1, unit: '배'),
      CausalKnob(label: '감은 수', min: 50, max: 150, divisions: 2, initial: 50, unit: '번'),
    ],
    gauges: [CausalGauge(label: '전자석의 세기', value: (v) => v[0] * v[1] / 50, max: 9, format: (d) => _lv(d, 9))],
    caption: (v) => '전류 ${_r(v[0])}배 · ${_r(v[1])}번 감음 → 전류가 셀수록, 많이 감을수록 전자석이 세져요.',
    note: '세기의 경향을 보여 주는 그림이에요.',
    goal: (v) => v[0] >= 3 && v[1] >= 150,
  ),
};
