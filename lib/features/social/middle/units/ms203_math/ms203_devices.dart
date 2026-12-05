/// 중사2-03 정치 과정과 시민 참여 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:pp_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms203Chains = <String, CausalChainSpec>{
  'loop': CausalChainSpec(title: '요구가 정책이 되고 다시 돌아오는 길', nodes: [
    CausalNode(CausalRole.cause, '시민이 요구해요', detail: '시민, 정당, 이익 집단, 언론이 요구와 의견을 전해요(투입).'),
    CausalNode(CausalRole.process, '국회와 정부가 결정해요', detail: '정책 결정 기구가 요구를 검토해 법률과 정책을 정해요.'),
    CausalNode(CausalRole.process, '정책이 실행돼요', detail: '결정된 정책이 만들어져 실행돼요(산출).'),
    CausalNode(CausalRole.result, '반응이 다시 돌아와요', detail: '정책의 반응이 새로운 요구가 되어 들어가요(환류).'),
  ]),
  'voice': CausalChainSpec(title: '다양한 목소리가 정책에 닿는 길', nodes: [
    CausalNode(CausalRole.cause, '여러 주체가 목소리를 내요', detail: '정당, 이익 집단, 시민 단체가 각자의 요구를 전해요.'),
    CausalNode(CausalRole.process, '언론이 정보를 전하고 여론을 모아요', detail: '소식이 널리 알려지고 여론이 만들어져요.'),
    CausalNode(CausalRole.process, '정책 결정 기구가 살펴봐요', detail: '국회와 정부가 여러 요구와 여론을 검토해요.'),
    CausalNode(CausalRole.result, '다양한 의견이 정책에 반영돼요', detail: '한쪽에 치우치지 않는 정책이 만들어져요.'),
  ]),
  'local': CausalChainSpec(title: '지방 자치가 풀뿌리 민주주의가 되는 길', nodes: [
    CausalNode(CausalRole.cause, '주민이 대표를 뽑아요', detail: '단체장과 지방 의원을 주민이 선거로 뽑아요.'),
    CausalNode(CausalRole.process, '주민이 제안하고 참여해요', detail: '주민 투표, 조례 청구, 주민 참여 예산으로 참여해요.'),
    CausalNode(CausalRole.process, '지역 일에 주민의 뜻이 반영돼요', detail: '지역의 사정을 아는 주민의 의견이 정책에 들어가요.'),
    CausalNode(CausalRole.result, '생활 속에서 민주주의를 익혀요', detail: '이래서 지방 자치를 풀뿌리 민주주의라고 해요.'),
  ]),
  'nofb': CausalChainSpec(title: '환류가 정책을 고치는 길', nodes: [
    CausalNode(CausalRole.cause, '정책이 실행돼요', detail: '새 신호등처럼 정책이 현장에서 쓰여요.'),
    CausalNode(CausalRole.process, '시민의 반응이 돌아와요', detail: '불편한 점이나 좋은 점이 의견으로 모여요(환류).'),
    CausalNode(CausalRole.result, '정책을 고쳐 나가요', detail: '반응이 새로운 요구가 되어 더 나은 정책이 돼요.'),
  ]),
  'excess': CausalChainSpec(title: '집단의 이익과 공공의 이익', nodes: [
    CausalNode(CausalRole.cause, '한 집단의 이익만 내세워요', detail: '자기 집단의 요구만 지나치게 앞세우면 문제가 돼요.'),
    CausalNode(CausalRole.process, '다른 사람의 이익이 가려져요', detail: '공공의 이익이나 다른 집단의 요구가 밀려날 수 있어요.'),
    CausalNode(CausalRole.result, '여러 목소리를 듣고 균형을 맞춰요', detail: '시민 단체와 언론이 살피며 공공의 이익과 균형을 이뤄요.'),
  ]),
  'gerry': CausalChainSpec(title: '선거구 법정주의가 필요한 까닭', nodes: [
    CausalNode(CausalRole.cause, '선거구를 마음대로 그릴 수 있다면', detail: '이기고 싶은 쪽이 자기편이 많은 곳만 모아 나눌 수 있어요.'),
    CausalNode(CausalRole.process, '국민의 뜻이 왜곡돼요', detail: '표를 같은 만큼 얻어도 결과가 달라질 수 있어요.'),
    CausalNode(CausalRole.result, '국회가 법률로 선거구를 정해요', detail: '특정 후보에게 유리한 선거구 조작을 막아요.'),
  ]),
};

const ms203Contrasts = <String, CausalContrastSpec>{};

const ms203WhatIfs = <String, CausalWhatIfSpec>{};
