/// 중사2-02 헌법과 국가 기관 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:soc_chain:이름:보일칸수` · `ext:soc_contrast:이름` · `ext:soc_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms202Chains = <String, CausalChainSpec>{
  'demo': CausalChainSpec(title: '민주주의가 넓어진 과정', nodes: [
    CausalNode(CausalRole.cause, '왕이 마음대로 다스림', detail: '세금을 마음대로 걷고 사람을 함부로 가뒀어요.'),
    CausalNode(CausalRole.process, '시민 혁명', detail: '시민들이 들고일어나 왕의 힘을 법 아래에 두었어요.'),
    CausalNode(CausalRole.process, '헌법과 대표 선출', detail: '나라가 커서 대표를 뽑아 맡겼어요(대의 민주주의).'),
    CausalNode(CausalRole.result, '모두가 한 표(보통 선거)', detail: '노동자 · 여성이 요구한 끝에 선거권이 모두에게 넓어졌어요.'),
  ]),
  'split': CausalChainSpec(title: '권력을 나누는 까닭', nodes: [
    CausalNode(CausalRole.cause, '권력이 한곳에 모임', detail: '법을 만드는 쪽이 집행과 재판까지 맡아요.'),
    CausalNode(CausalRole.process, '막을 사람이 없음', detail: '자기에게 유리한 법을 만들고 그 법으로 처벌할 수 있어요.'),
    CausalNode(CausalRole.process, '자유와 권리가 위험', detail: '반대하는 사람이 억울해도 기댈 곳이 없어요.'),
    CausalNode(CausalRole.result, '셋으로 나누고 서로 견제', detail: '입법 · 행정 · 사법을 나눠 서로 막게 했어요(권력 분립).'),
  ]),
  'law': CausalChainSpec(title: '법률안이 법이 되는 길', nodes: [
    CausalNode(CausalRole.cause, '발의 · 제출', detail: '국회의원 10명 이상 또는 정부가 법률안을 내요.'),
    CausalNode(CausalRole.process, '상임 위원회 심사', detail: '분야를 잘 아는 의원들이 먼저 꼼꼼히 따져요.'),
    CausalNode(CausalRole.process, '본회의 의결', detail: '재적 과반수 출석, 출석 과반수 찬성이면 통과해요.'),
    CausalNode(CausalRole.result, '대통령 공포', detail: '정부로 보내 15일 안에 공포하면 법률이 돼요.'),
  ]),
  'veto': CausalChainSpec(title: '거부권과 재의결', nodes: [
    CausalNode(CausalRole.cause, '국회가 법률안 의결', detail: '본회의를 통과해 정부로 보내졌어요.'),
    CausalNode(CausalRole.process, '대통령이 거부', detail: '15일 안에 이유를 붙여 국회로 돌려보내요.'),
    CausalNode(CausalRole.process, '국회가 다시 의결', detail: '재적 과반수 출석, 출석 3분의 2 이상 찬성이 필요해요.'),
    CausalNode(CausalRole.result, '법률로 확정', detail: '대표 다수가 분명히 동의하면 대통령도 따라야 해요.'),
  ]),
  'impeach': CausalChainSpec(title: '탄핵은 두 기관이 나눠서', nodes: [
    CausalNode(CausalRole.cause, '고위 공직자의 위법', detail: '직무 중 헌법이나 법률을 어겼어요.'),
    CausalNode(CausalRole.process, '국회의 탄핵 소추', detail: '국민의 대표가 「판단해 주세요」 하고 요청해요.'),
    CausalNode(CausalRole.process, '헌법재판소의 심판', detail: '고발한 쪽과 다른 기관이 공정하게 판단해요.'),
    CausalNode(CausalRole.result, '파면 여부 결정', detail: '재판관 6명 이상이 찬성하면 파면돼요.'),
  ]),
  'judge': CausalChainSpec(title: '법원을 독립시키는 까닭', nodes: [
    CausalNode(CausalRole.cause, '다른 기관의 간섭 차단', detail: '대통령이나 국회가 판결에 끼어들 수 없어요.'),
    CausalNode(CausalRole.process, '법과 양심으로만 판단', detail: '힘이 아니라 헌법 · 법률 · 양심이 기준이에요.'),
    CausalNode(CausalRole.process, '공정한 재판', detail: '힘센 쪽이 아니라 옳은 쪽이 이겨요.'),
    CausalNode(CausalRole.result, '국민의 권리 보장', detail: '억울한 사람이 법원에 기댈 수 있어요.'),
  ]),
  'citizen': CausalChainSpec(title: '시민이 참여하면', nodes: [
    CausalNode(CausalRole.cause, '선거 · 의견 내기 · 감시', detail: '시민이 관심을 갖고 목소리를 내요.'),
    CausalNode(CausalRole.process, '대표가 국민 뜻을 살핌', detail: '지켜보는 눈이 있으면 함부로 결정하기 어려워요.'),
    CausalNode(CausalRole.process, '잘못된 결정을 바로잡음', detail: '다음 선거와 비판으로 고칠 수 있어요.'),
    CausalNode(CausalRole.result, '민주주의가 살아남', detail: '제도는 시민이 움직일 때 제 역할을 해요.'),
  ]),
};

const ms202Contrasts = <String, CausalContrastSpec>{
  'gov': CausalContrastSpec(
    situation: '국민이 대표를 뽑아 나라를 이끌 때',
    a: CausalContrastSide(title: '대통령제', rows: [
      ('국민이 뽑는 것', '의회와 대통령을 따로'),
      ('정부를 이끄는 사람', '대통령(임기 보장)'),
      ('의회와 정부', '엄격히 나뉘어 서로 견제'),
      ('좋은 점', '정책을 꾸준히 펼 수 있어요'),
      ('걱정되는 점', '의회와 맞서면 일이 막혀요'),
    ], example: '대표적인 나라: 미국'),
    b: CausalContrastSide(title: '의원 내각제', rows: [
      ('국민이 뽑는 것', '의회만'),
      ('정부를 이끄는 사람', '다수당이 꾸린 내각의 총리'),
      ('의회와 정부', '협력 · 불신임 ↔ 의회 해산'),
      ('좋은 점', '협력해서 일이 빨라요'),
      ('걱정되는 점', '다수당이 독주할 수 있어요'),
    ], example: '대표적인 나라: 영국 · 일본'),
    punch: '국민이 정부의 우두머리를 직접 뽑으면 대통령제, 의회를 통해 정하면 의원 내각제예요.',
  ),
  'review': CausalContrastSpec(
    situation: '규범이 헌법이나 법률에 어긋나는지 따질 때',
    a: CausalContrastSide(title: '위헌 법률 심판', rows: [
      ('심사하는 것', '법률'),
      ('그 규범을 만든 곳', '국회'),
      ('최종 판단', '헌법재판소'),
      ('견제 방향', '헌법재판소 → 국회'),
    ]),
    b: CausalContrastSide(title: '명령 · 규칙 심사', rows: [
      ('심사하는 것', '명령 · 규칙 · 처분'),
      ('그 규범을 만든 곳', '정부(행정부)'),
      ('최종 판단', '대법원'),
      ('견제 방향', '법원 → 행정부'),
    ]),
    punch: '「누가 만든 규범인가」를 보면 심사하는 곳이 정해져요.',
  ),
};

int _on(List<double> v) => v.where((x) => x >= .5).length;

final ms202WhatIfs = <String, CausalWhatIfSpec>{
  'power': CausalWhatIfSpec(
    title: '만약 한 기관이 모든 권력을 가지면?',
    knobs: const [
      CausalKnob(label: '법 만들기도 대통령이', toggle: true),
      CausalKnob(label: '재판도 대통령이', toggle: true),
      CausalKnob(label: '감시하는 국회 없애기', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '권력 남용 위험', value: (v) => _on(v).toDouble(), max: 3, format: (d) => const ['낮음', '조금 높음', '높음', '매우 높음'][d.round()]),
      CausalGauge(label: '억울할 때 기댈 곳', value: (v) => (3 - _on(v)).toDouble(), max: 3, format: (d) => '${d.round()}곳'),
    ],
    caption: (v) => switch (_on(v)) {
      0 => '국회 · 정부 · 법원이 나뉘어 서로 살펴요. 한 기관이 잘못해도 다른 기관이 막을 수 있어요.',
      1 => '한 가지 일이 대통령에게 몰렸어요. 그만큼 막아 줄 기관이 줄어들어요.',
      2 => '두 가지 일이 한 사람에게 몰렸어요. 자기에게 유리한 법을 만들고 집행해도 막기 어려워요.',
      _ => '법도, 집행도, 재판도 한 사람이 해요. 반대하는 사람이 억울해도 기댈 곳이 없어요.',
    },
    note: '경향을 보여 주는 그림이에요. 실제로는 헌법이 이런 몰림을 막아요.',
    goal: (v) => _on(v) == 3,
  ),
  'override': CausalWhatIfSpec(
    title: '만약 출석과 찬성 수를 바꾸면?',
    knobs: const [
      CausalKnob(label: '출석 의원', min: 120, max: 300, divisions: 18, initial: 240, unit: '명'),
      CausalKnob(label: '찬성 의원', min: 0, max: 300, divisions: 30, initial: 150, unit: '명'),
    ],
    gauges: [
      CausalGauge(label: '출석 ÷ 재적(과반수 넘어야)', value: (v) => v[0] / 300, max: 1, format: (d) => '${(d * 100).round()}%'),
      CausalGauge(label: '찬성 ÷ 출석(3분의 2 넘어야)', value: (v) => (v[1].clamp(0, v[0]) / v[0]).toDouble(), max: 1, format: (d) => '${(d * 100).round()}%'),
    ],
    caption: (v) {
      final a = v[0].round(), y = v[1].round();
      final need = (a * 2 / 3).ceil();
      if (y > a) return '찬성 $y명이 출석 $a명보다 많을 수는 없어요. 찬성을 줄여 보세요.';
      if (a < 151) return '출석 $a명은 재적 300명의 과반수(151명)에 못 미쳐 아예 의결할 수 없어요.';
      return y >= need ? '찬성 $y명 ≥ 필요 $need명(출석의 3분의 2) → 법률로 확정돼요.' : '찬성 $y명 < 필요 $need명(출석의 3분의 2) → 법률로 확정되지 않아요.';
    },
    note: '재적 의원을 300명으로 놓았어요.',
    goal: (v) => v[0] >= 151 && v[1] <= v[0] && v[1] >= (v[0] * 2 / 3).ceil(),
  ),
};
