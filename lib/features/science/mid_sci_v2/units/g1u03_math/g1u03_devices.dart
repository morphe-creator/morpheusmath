/// 중과 (3) 열 — 공통 인과 장치(원인 사슬 · 대비 · 만약) 데이터.
/// 원고에서 `그림: ext:u03_chain:이름` · `ext:u03_contrast:이름` · `ext:u03_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const g1u03Chains = <String, CausalChainSpec>{
  'eq': CausalChainSpec(title: '맞닿은 두 물체의 온도가 같아지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '온도가 다른 두 물체가 닿음', detail: '한쪽 입자는 빠르고, 한쪽은 느려요.'),
    CausalNode(CausalRole.process, '경계에서 입자끼리 부딪침', detail: '빠른 입자가 느린 입자에게 운동을 나눠 줘요.'),
    CausalNode(CausalRole.process, '고온은 느려지고 저온은 빨라짐', detail: '고온 온도 ↓ · 저온 온도 ↑'),
    CausalNode(CausalRole.result, '온도가 같아지면 열 이동이 멈춤', detail: '열평형'),
  ]),
  'conduct': CausalChainSpec(title: '쇠꼬챙이 손잡이까지 뜨거워지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '끝을 불에 댐', detail: '그곳 입자가 먼저 활발해져요.'),
    CausalNode(CausalRole.process, '이웃 입자와 부딪침', detail: '입자는 제자리에서 떨어요.'),
    CausalNode(CausalRole.process, '차례로 옆 입자에 전달', detail: '금속은 특히 빨리 전해요.'),
    CausalNode(CausalRole.result, '손잡이까지 뜨거워짐', detail: '그래서 손잡이는 나무나 플라스틱으로'),
  ]),
  'convect': CausalChainSpec(title: '난로는 아래, 에어컨은 위에 두는 까닭', nodes: [
    CausalNode(CausalRole.cause, '난로 둘레 공기가 데워짐', detail: '입자 사이가 멀어져 부피가 커져요.'),
    CausalNode(CausalRole.process, '가벼워진 공기가 위로', detail: '위의 찬 공기는 아래로 내려와요.'),
    CausalNode(CausalRole.process, '공기가 방 안을 돎', detail: '대류예요.'),
    CausalNode(CausalRole.result, '방 전체가 고르게 따뜻해짐', detail: '에어컨은 반대로 위에서 찬 공기를'),
  ]),
  'breeze': CausalChainSpec(title: '낮에 바다에서 육지로 바람이 부는 까닭', nodes: [
    CausalNode(CausalRole.cause, '같은 햇볕을 받음', detail: '육지와 바다가 같은 열을 받아요.'),
    CausalNode(CausalRole.process, '비열이 작은 육지가 빨리 데워짐', detail: '바다는 천천히 데워져요.'),
    CausalNode(CausalRole.process, '육지 위 공기가 올라감', detail: '빈자리를 바다 공기가 채워요.'),
    CausalNode(CausalRole.result, '바다 → 육지로 해풍', detail: '밤에는 반대로 육풍'),
  ]),
  'expand': CausalChainSpec(title: '가열하면 부피가 커지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '물질을 가열함', detail: '열을 받아요.'),
    CausalNode(CausalRole.process, '입자 운동이 활발해짐', detail: '입자의 크기는 그대로예요.'),
    CausalNode(CausalRole.process, '입자 사이의 거리가 멀어짐', detail: '입자의 수도 그대로예요.'),
    CausalNode(CausalRole.result, '부피가 커짐(열팽창)', detail: '질량은 변하지 않아요.'),
  ]),
  'bimetal': CausalChainSpec(title: '다리미가 저절로 꺼지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '다리미가 뜨거워짐', detail: '바이메탈도 데워져요.'),
    CausalNode(CausalRole.process, '두 금속이 다르게 늘어남', detail: '하나는 많이, 하나는 조금'),
    CausalNode(CausalRole.process, '조금 늘어난 쪽으로 휨', detail: '접점에서 떨어져요.'),
    CausalNode(CausalRole.result, '전기가 끊김', detail: '식으면 다시 붙어 켜져요.'),
  ]),
  'answer': CausalChainSpec(title: '입자 운동에서 열팽창까지', nodes: [
    CausalNode(CausalRole.cause, '입자 운동의 차이(온도 차)', detail: '온도 = 입자 운동의 활발한 정도'),
    CausalNode(CausalRole.process, '열이 고온 → 저온으로 이동', detail: '전도 · 대류 · 복사'),
    CausalNode(CausalRole.process, '물질마다 온도 변화가 다름', detail: '비열'),
    CausalNode(CausalRole.result, '같아지면 열평형 · 데워지면 열팽창', detail: '레일의 틈 · 바이메탈'),
  ]),
};

const g1u03Contrasts = <String, CausalContrastSpec>{
  'sand': CausalContrastSpec(
    situation: '같은 햇볕(같은 열량)을 받은 같은 질량의 물과 모래',
    a: CausalContrastSide(title: '물', rows: [('비열', '커요(1 kcal/(kg·°C))'), ('한낮', '천천히 데워져 시원해요'), ('밤', '천천히 식어요'), ('쓰임', '냉각수 · 찜질팩')]),
    b: CausalContrastSide(title: '모래', rows: [('비열', '작아요(약 0.2 kcal/(kg·°C))'), ('한낮', '빨리 데워져 뜨거워요'), ('밤', '빨리 식어요'), ('비슷한 것', '프라이팬 같은 금속')]),
    punch: '비열이 크면 천천히 데워지고 천천히 식어요.',
  ),
};

String _lv(double d, double max) => d >= max * .66 ? '큼' : (d >= max * .33 ? '보통' : '작음');
String _r(double d) => d == d.roundToDouble() ? d.round().toString() : d.toStringAsFixed(1);

/// 물질 순서: 0 물(1) · 1 식용유(0.5) · 2 모래(0.2).
const kU03Spec = [1.0, 0.5, 0.2];
const kU03SpecName = ['물', '식용유', '모래'];

final g1u03WhatIfs = <String, CausalWhatIfSpec>{
  'spec': CausalWhatIfSpec(
    title: '만약 물질과 질량을 바꾸면? (같은 열량 2 kcal)',
    knobs: const [
      CausalKnob(label: '물질(물 · 식용유 · 모래)', min: 0, max: 2, divisions: 2, initial: 0, unit: ''),
      CausalKnob(label: '질량', min: 1, max: 2, divisions: 1, initial: 1, unit: 'kg'),
    ],
    gauges: [
      CausalGauge(label: '온도 변화', value: (v) => 2 / (kU03Spec[v[0].round()] * v[1]), max: 10, format: (d) => '${_r(d)} °C'),
      CausalGauge(label: '비열', value: (v) => kU03Spec[v[0].round()], max: 1, format: (d) => _lv(d, 1)),
    ],
    caption: (v) =>
        '${kU03SpecName[v[0].round()]} ${_r(v[1])} kg에 2 kcal → 온도 변화 = 2 ÷ (${_r(kU03Spec[v[0].round()])} × ${_r(v[1])}) = ${_r(2 / (kU03Spec[v[0].round()] * v[1]))} °C. 비열과 질량이 클수록 온도 변화가 작아요.',
    note: '열이 빠져나가지 않는다고 할 때예요.',
    goal: (v) => v[0] >= 2 && v[1] <= 1,
  ),
};
