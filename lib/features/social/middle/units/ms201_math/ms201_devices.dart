/// 중사2-01 인권과 헌법 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:hr_chain:이름,보일칸수` · `ext:hr_contrast:이름` · `ext:hr_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms201Chains = <String, CausalChainSpec>{
  'history': CausalChainSpec(title: '인권이 넓어진 까닭', nodes: [
    CausalNode(CausalRole.cause, '시민 혁명', detail: '왕이 마음대로 가두고 세금을 걷는 데 맞서 시민들이 일어났어요.'),
    CausalNode(CausalRole.process, '자유권 · 평등권', detail: '권리 장전 · 미국 독립 선언 · 프랑스 인권 선언으로 국가의 힘에 한계를 그었어요.'),
    CausalNode(CausalRole.process, '산업화 · 빈부 격차', detail: '공장이 늘며 가진 사람과 못 가진 사람의 차이가 커졌어요. 자유만으로는 살기 어려웠어요.'),
    CausalNode(CausalRole.process, '사회권', detail: '1919년 바이마르 헌법이 인간다운 생활을 국가에 요구할 권리를 처음 적었어요.'),
    CausalNode(CausalRole.result, '모든 사람의 인권', detail: '세계 대전 뒤 1948년 세계 인권 선언으로 모든 나라가 함께 지키기로 약속했어요.'),
  ]),
  'constitution': CausalChainSpec(title: '인권을 헌법에 적는 까닭', nodes: [
    CausalNode(CausalRole.cause, '인권은 소중함', detail: '사람이라서 태어날 때부터 가지는 권리예요.'),
    CausalNode(CausalRole.process, '말로만은 약함', detail: '글로 정해 두지 않으면 힘센 쪽이 쉽게 어길 수 있어요.'),
    CausalNode(CausalRole.process, '헌법에 기본권으로', detail: '나라의 최고법에 적어 국가도 반드시 지키게 해요.'),
    CausalNode(CausalRole.result, '어긋난 법률은 효력 잃음', detail: '헌법에 어긋난 법률은 헌법재판소의 위헌 결정으로 효력을 잃어요.'),
  ]),
  'limit': CausalChainSpec(title: '기본권을 제한하는 까닭과 한계', nodes: [
    CausalNode(CausalRole.cause, '권리끼리 부딪침', detail: '내 자유가 다른 사람의 권리나 모두의 안전과 부딪칠 때가 있어요.'),
    CausalNode(CausalRole.process, '조절이 필요함', detail: '아무도 조절하지 않으면 힘센 쪽의 권리만 남아요.'),
    CausalNode(CausalRole.process, '헌법이 정한 조건', detail: '목적 · 법률 · 꼭 필요한 만큼이라는 조건 안에서만 제한해요.'),
    CausalNode(CausalRole.result, '본질은 지킴', detail: '제한하더라도 그 권리의 본질적인 내용은 남겨 두어요.'),
  ]),
  'remedy': CausalChainSpec(title: '침해에서 구제까지', nodes: [
    CausalNode(CausalRole.cause, '기본권 침해', detail: '차별, 부당한 처분, 공권력의 잘못으로 권리가 다쳐요.'),
    CausalNode(CausalRole.process, '누가 침해했나', detail: '개인 · 회사인지, 행정 기관인지, 국가 권력인지 살펴요.'),
    CausalNode(CausalRole.process, '알맞은 기관', detail: '법원 · 헌법재판소 · 국가인권위원회 · 국민권익위원회 가운데 골라요.'),
    CausalNode(CausalRole.result, '권리 회복', detail: '재판 · 심판 · 권고로 다친 권리를 되찾아요.'),
  ]),
  'union': CausalChainSpec(title: '노동 3권이 근로 조건을 바꾸는 길', nodes: [
    CausalNode(CausalRole.cause, '혼자서는 약함', detail: '근로자 한 사람은 회사와 대등하게 말하기 어려워요.'),
    CausalNode(CausalRole.process, '단결권', detail: '노동조합을 만들고 함께 뭉쳐요.'),
    CausalNode(CausalRole.process, '단체 교섭권', detail: '노동조합이 회사와 임금 · 근로 시간을 협상해요.'),
    CausalNode(CausalRole.process, '단체 행동권', detail: '협상이 안 되면 파업 같은 행동으로 뜻을 알려요.'),
    CausalNode(CausalRole.result, '근로 조건 개선', detail: '대등한 협상으로 임금과 일하는 환경이 나아져요.'),
  ]),
  'discrim': CausalChainSpec(title: '차별이 갈등이 되는 길과 푸는 길', nodes: [
    CausalNode(CausalRole.cause, '편견 · 고정 관념', detail: '「저 사람들은 원래 그래」 하는 생각이 쌓여요.'),
    CausalNode(CausalRole.process, '차별', detail: '합리적인 이유 없이 기회를 막거나 다르게 대해요.'),
    CausalNode(CausalRole.process, '갈등', detail: '차별받는 사람의 아픔과 불신이 커져 사회가 나뉘어요.'),
    CausalNode(CausalRole.process, '시민의 자질', detail: '인권 감수성 · 관용 · 연대로 함께 목소리를 내요.'),
    CausalNode(CausalRole.result, '함께 사는 사회', detail: '제도를 고치고 서로 존중하며 차별을 줄여요.'),
  ]),
};

const ms201Contrasts = <String, CausalContrastSpec>{
  'free_social': CausalContrastSpec(
    situation: '같은 「기본권」이라도 국가에 바라는 것이 반대일 때',
    a: CausalContrastSide(title: '자유권', rows: [
      ('국가에 바라는 것', '간섭하지 마'),
      ('국가의 역할', '하지 말아야 할 일을 지킴'),
      ('강조된 때', '시민 혁명(17~18세기)'),
      ('예', '신체 · 언론 · 종교의 자유'),
    ]),
    b: CausalContrastSide(title: '사회권', rows: [
      ('국가에 바라는 것', '사람답게 살게 도와줘'),
      ('국가의 역할', '해야 할 일을 나서서 함'),
      ('강조된 때', '산업화 뒤(20세기, 바이마르 헌법)'),
      ('예', '교육 · 근로 · 환경권'),
    ]),
    punch: '「하지 마」면 자유권, 「해 줘」면 사회권이에요.',
  ),
  'fair': CausalContrastSpec(
    situation: '다르게 대할 때, 차별일까 아닐까',
    a: CausalContrastSide(title: '차별', rows: [
      ('다르게 대하는 까닭', '성별 · 장애 · 출신 같은 합리적이지 않은 이유'),
      ('결과', '같은 기회를 빼앗김'),
      ('예', '여자라서 면접 거부 · 말투로 따돌림'),
    ]),
    b: CausalContrastSide(title: '합리적인 차등', rows: [
      ('다르게 대하는 까닭', '똑같은 기회를 주려는 합리적인 이유'),
      ('결과', '모두가 같은 출발선에 섬'),
      ('예', '저상 버스 · 경사로 · 점자 블록'),
    ]),
    punch: '다르게 대한 「까닭」이 기회를 빼앗는지, 기회를 맞추는지 보면 구별돼요.',
  ),
};

/// 기본권 제한 판정: 목적(공공복리 등) · 국회가 만든 법률 · 제한 정도([degree] 0~100)로 지킨 조건 수(0~4).
/// 정도 60 이하면 「꼭 필요한 만큼」, 90 아래면 「본질은 남음」으로 본다(경향을 보여 주는 장치).
int ms201LimitMet(bool purpose, bool law, double degree) =>
    (purpose ? 1 : 0) + (law ? 1 : 0) + (degree <= 60 ? 1 : 0) + (degree < 90 ? 1 : 0);

/// 근로 계약서([contract]) · 사본 받기([copy]) · 임금 · 시간 적기([written])에 따라 임금 다툼 때 권리를 지키기 쉬운 정도(0~100, 경향).
int ms201ProveEase(bool contract, bool written, bool copy) => contract ? 30 + (written ? 40 : 0) + (copy ? 30 : 0) : 10;

String _level(double d) => d >= 70 ? '쉬움' : (d >= 40 ? '보통' : '어려움');

final ms201WhatIfs = <String, CausalWhatIfSpec>{
  'limit': CausalWhatIfSpec(
    title: '만약 제한하는 방법을 바꾸면?',
    knobs: const [
      CausalKnob(label: '목적: 모두의 건강 · 안전을 위해', toggle: true, initial: 1),
      CausalKnob(label: '방법: 국회가 만든 법률로', toggle: true),
      CausalKnob(label: '얼마나 막나(100 = 모두 금지)', min: 0, max: 100, divisions: 10, initial: 100, unit: ''),
    ],
    gauges: [
      CausalGauge(label: '지킨 조건', value: (v) => ms201LimitMet(v[0] >= .5, v[1] >= .5, v[2]).toDouble(), max: 4, format: (d) => '4개 중 ${d.round()}개'),
    ],
    caption: (v) {
      final purpose = v[0] >= .5, law = v[1] >= .5, deg = v[2].round();
      if (!purpose) return '목적이 모두의 안전 · 이익이 아니면, 다른 조건을 지켜도 제한할 수 없어요.';
      if (!law) return '법률 없이 명령만으로 막으면 방법이 어긋나요. 「법률로」 스위치를 켜 보세요.';
      if (deg >= 90) return '정도 $deg → 사실상 모두 금지예요. 본질까지 건드려 헌법에 어긋나요.';
      if (deg > 60) return '정도 $deg → 꼭 필요한 만큼을 넘었어요. 손잡이를 더 낮춰 보세요.';
      if (deg == 0) return '아무것도 막지 않았어요. 이 정도면 제한이라고 하기 어려워요.';
      return '정도 $deg → 목적 · 법률 · 필요한 만큼 · 본질, 네 조건을 모두 지킨 제한이에요.';
    },
    note: '경향을 보여 주는 장치예요. 실제 판단은 헌법재판소가 사례마다 자세히 따져요.',
    goal: (v) => ms201LimitMet(v[0] >= .5, v[1] >= .5, v[2]) == 4 && v[2] > 0,
  ),
  'contract': CausalWhatIfSpec(
    title: '만약 계약서 없이 일하다 임금을 덜 받으면?',
    knobs: const [
      CausalKnob(label: '근로 계약서를 썼다', toggle: true),
      CausalKnob(label: '임금 · 일하는 시간을 적었다', toggle: true),
      CausalKnob(label: '한 장을 받아 두었다', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '내 권리를 지키기', value: (v) => ms201ProveEase(v[0] >= .5, v[1] >= .5, v[2] >= .5).toDouble(), max: 100, format: _level),
    ],
    caption: (v) {
      final c = v[0] >= .5, w = v[1] >= .5, k = v[2] >= .5;
      if (!c) return '계약서가 없으면 「얼마를 주기로 했는지」 증명하기 어려워요. 말은 서로 기억이 달라요.';
      if (!w) return '계약서는 썼지만 임금과 시간이 비어 있으면 다툴 때 기준이 없어요.';
      if (!k) return '내용은 적었지만 사본이 없으면 회사만 계약서를 가지고 있어요. 한 장을 꼭 받아요.';
      return '계약서 · 임금과 시간 · 사본까지 갖추면, 덜 받은 임금을 고용 노동부에 진정할 때 증거가 돼요.';
    },
    note: '경향을 보여 주는 장치예요. 계약서가 없어도 일한 사실이 있으면 임금을 받을 권리는 있어요.',
    goal: (v) => v.every((x) => x >= .5),
  ),
};
