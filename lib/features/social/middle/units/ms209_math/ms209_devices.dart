/// 중사2-09 사회화와 사회 집단, 사회 계층과 이동 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:sg_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms209Chains = <String, CausalChainSpec>{
  'learn': CausalChainSpec(
    title: '사회화의 길',
    nodes: [
      CausalNode(CausalRole.cause, '사회의 규범을 몰라요', detail: '태어날 때는 아직 몰라요.'),
      CausalNode(
        CausalRole.process,
        '언어와 규범과 가치를 배워요',
        detail: '가족과 학교에서 배워요.',
      ),
      CausalNode(CausalRole.result, '사회 구성원이 돼요', detail: '사회의 한 사람이 돼요.'),
    ],
  ),
  'conflict': CausalChainSpec(
    title: '역할 갈등이 생기는 길',
    nodes: [
      CausalNode(CausalRole.cause, '여러 지위를 가져요', detail: '회사원이면서 부모예요.'),
      CausalNode(CausalRole.process, '역할이 동시에 요구돼요', detail: '야근과 학예회가 겹쳐요.'),
      CausalNode(CausalRole.result, '역할 갈등이 생겨요', detail: '어느 쪽을 할지 고민해요.'),
    ],
  ),
  'rank': CausalChainSpec(
    title: '사회 계층이 생기는 길',
    nodes: [
      CausalNode(CausalRole.cause, '희소가치가 한정돼요', detail: '소득 · 권력 · 위신이에요.'),
      CausalNode(
        CausalRole.process,
        '고르게 나뉘지 않아요',
        detail: '많이 가진 사람과 적게 가진 사람이 생겨요.',
      ),
      CausalNode(CausalRole.result, '서열이 생겨요', detail: '사회 계층이에요.'),
    ],
  ),
  'open': CausalChainSpec(
    title: '개방적 구조의 힘',
    nodes: [
      CausalNode(CausalRole.cause, '노력과 능력이 인정돼요', detail: '출신보다 노력을 봐요.'),
      CausalNode(CausalRole.process, '계층 이동이 가능해요', detail: '교육 기회가 사다리가 돼요.'),
      CausalNode(CausalRole.process, '많은 사람이 도전해요', detail: '더 나은 자리를 꿈꿔요.'),
      CausalNode(CausalRole.result, '사회가 활력을 얻어요', detail: '발전하는 사회가 돼요.'),
    ],
  ),
  'relearn': CausalChainSpec(
    title: '다시 배우게 되는 길',
    nodes: [
      CausalNode(CausalRole.cause, '환경이 크게 바뀌어요', detail: '이민이나 은퇴예요.'),
      CausalNode(
        CausalRole.process,
        '전의 방식으로는 어려워요',
        detail: '새 규범과 기술이 필요해요.',
      ),
      CausalNode(CausalRole.result, '재사회화가 일어나요', detail: '다시 배우며 적응해요.'),
    ],
  ),
  'reward': CausalChainSpec(
    title: '보상과 제재가 하는 일',
    nodes: [
      CausalNode(CausalRole.cause, '역할을 잘하면 보상이 와요', detail: '칭찬이나 승진이에요.'),
      CausalNode(CausalRole.process, '못하면 제재가 따라요', detail: '비난이나 주의예요.'),
      CausalNode(CausalRole.result, '역할 수행이 이끌려요', detail: '사회 질서가 지켜져요.'),
    ],
  ),
  'refer': CausalChainSpec(
    title: '준거 집단이 되는 길',
    nodes: [
      CausalNode(CausalRole.cause, '닮고 싶은 집단이 있어요', detail: '프로 선수 집단이에요.'),
      CausalNode(CausalRole.process, '그 집단을 기준으로 삼아요', detail: '훈련 방식을 따라 해요.'),
      CausalNode(CausalRole.result, '내 행동과 판단이 달라져요', detail: '준거 집단이에요.'),
    ],
  ),
  'edu': CausalChainSpec(
    title: '교육 기회가 불평등을 줄이는 길',
    nodes: [
      CausalNode(CausalRole.cause, '교육 기회를 넓혀요', detail: '장학금과 지원이에요.'),
      CausalNode(CausalRole.process, '지식과 기술을 얻어요', detail: '일자리 선택이 넓어져요.'),
      CausalNode(CausalRole.result, '계층 이동이 쉬워져요', detail: '불평등이 줄어요.'),
    ],
  ),
};

const ms209Contrasts = <String, CausalContrastSpec>{};

const ms209WhatIfs = <String, CausalWhatIfSpec>{};
