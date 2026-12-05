/// 중사2-08 일상생활과 법 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:lw_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms208Chains = <String, CausalChainSpec>{
  'force': CausalChainSpec(
    title: '법의 강제력',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '사회 규칙을 어겨요',
        detail: '신호를 어기는 것처럼 규칙을 지키지 않아요.',
      ),
      CausalNode(
        CausalRole.process,
        '국가가 책임을 물어요',
        detail: '범칙금이나 처벌처럼 강제로 책임을 지게 해요.',
      ),
      CausalNode(
        CausalRole.process,
        '사람들이 규칙을 따라요',
        detail: '어기면 책임이 따르니 지키게 돼요.',
      ),
      CausalNode(
        CausalRole.result,
        '사회 질서가 지켜져요',
        detail: '법이 질서를 지키는 최소한의 기준이 돼요.',
      ),
    ],
  ),
  'contract': CausalChainSpec(
    title: '계약이 성립하는 길',
    nodes: [
      CausalNode(CausalRole.cause, '한쪽이 제안해요', detail: '계약을 하자는 청약이에요.'),
      CausalNode(
        CausalRole.process,
        '다른 쪽이 받아들여요',
        detail: '그 제안에 따르겠다는 승낙이에요.',
      ),
      CausalNode(CausalRole.process, '뜻이 일치해요', detail: '청약과 승낙이 맞아요.'),
      CausalNode(
        CausalRole.result,
        '계약이 성립해 서로 지켜야 해요',
        detail: '약속을 지킬 책임이 생겨요.',
      ),
    ],
  ),
  'tort': CausalChainSpec(
    title: '불법 행위와 손해 배상',
    nodes: [
      CausalNode(CausalRole.cause, '고의나 과실이 있어요', detail: '일부러 하거나 부주의로 해요.'),
      CausalNode(
        CausalRole.process,
        '남이 손해를 입어요',
        detail: '이웃집 유리창이 깨지는 것처럼 피해가 생겨요.',
      ),
      CausalNode(CausalRole.result, '손해를 배상해요', detail: '입힌 손해를 물어 줘요.'),
    ],
  ),
  'nullum': CausalChainSpec(
    title: '죄형 법정주의가 필요한 까닭',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '국가가 마음대로 처벌한다면',
        detail: '무엇이 범죄인지 알 수 없어요.',
      ),
      CausalNode(
        CausalRole.process,
        '국민의 자유가 위협받아요',
        detail: '누구나 언제든 처벌받을 수 있어요.',
      ),
      CausalNode(
        CausalRole.result,
        '범죄와 형벌을 미리 법률로 정해요',
        detail: '국민의 자유를 지켜요.',
      ),
    ],
  ),
  'weak': CausalChainSpec(
    title: '사회법이 생긴 까닭',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '힘이 약한 사람이 불리해져요',
        detail: '노동자처럼 약한 사람이 불리한 계약을 맺어요.',
      ),
      CausalNode(CausalRole.process, '국가가 개입해요', detail: '근로 조건과 생활을 보장해요.'),
      CausalNode(
        CausalRole.result,
        '사회법으로 약자를 보호해요',
        detail: '노동법 · 사회 보장법 · 경제법이에요.',
      ),
    ],
  ),
  'trial': CausalChainSpec(
    title: '3심제의 길',
    nodes: [
      CausalNode(CausalRole.cause, '1심 판결이 나와요', detail: '첫 재판의 결과예요.'),
      CausalNode(CausalRole.process, '불복하면 항소해요', detail: '2심 법원에 다시 청구해요.'),
      CausalNode(CausalRole.process, '2심 판결이 나와요', detail: '다시 한 번 판단해요.'),
      CausalNode(
        CausalRole.result,
        '불복하면 상고해 3심을 받아요',
        detail: '세 번까지 재판받을 수 있어요.',
      ),
    ],
  ),
  'minimal': CausalChainSpec(
    title: '법이 최소한의 기준인 까닭',
    nodes: [
      CausalNode(CausalRole.cause, '법은 강제력이 있어요', detail: '어기면 책임을 져요.'),
      CausalNode(CausalRole.process, '꼭 필요한 선만 정해요', detail: '지나친 간섭을 피해요.'),
      CausalNode(CausalRole.result, '나머지는 도덕이 이끌어요', detail: '법은 최소한의 기준이에요.'),
    ],
  ),
  'protect': CausalChainSpec(
    title: '미성년자를 보호하는 길',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '판단력이 부족할 수 있어요',
        detail: '경험이 적어 불리한 계약을 맺기 쉬워요.',
      ),
      CausalNode(
        CausalRole.process,
        '동의 없는 계약은 취소할 수 있어요',
        detail: '법정 대리인의 동의가 없으면 취소 가능해요.',
      ),
      CausalNode(
        CausalRole.result,
        '미성년자가 보호돼요',
        detail: '불리한 계약에서 벗어날 수 있어요.',
      ),
    ],
  ),
  'appeal': CausalChainSpec(
    title: '3심제가 공정한 재판을 지키는 길',
    nodes: [
      CausalNode(CausalRole.cause, '판사도 실수할 수 있어요', detail: '재판이 틀릴 수 있어요.'),
      CausalNode(CausalRole.process, '다른 법원이 다시 살펴요', detail: '2심과 3심에서 판단해요.'),
      CausalNode(CausalRole.result, '공정한 재판이 보장돼요', detail: '잘못을 바로잡을 수 있어요.'),
    ],
  ),
};

const ms208Contrasts = <String, CausalContrastSpec>{};

const ms208WhatIfs = <String, CausalWhatIfSpec>{};
