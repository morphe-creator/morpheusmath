/// Patch 5 역할 콘텐츠 잠금/준비 카드.
///
/// 정보 패널 안에 텍스트 카드로만 보여 줘요. 확대 초상화 대화나
/// 말풍선과 함께 띄우지 않아 월드 캐릭터·말풍선 중복을 피해요.
/// 공개 매칭 버튼은 만들지 않아요(서버 안전 준비 전에는 닫혀 있어요).
library;

import 'package:flutter/material.dart';

import '../domain/sail_engine.dart';
import 'sail_controller.dart';
import 'sail_theme.dart';

class SailRoleGateCard extends StatelessWidget {
  const SailRoleGateCard({super.key, required this.c});

  final SailController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final gate = e.roleGate;
    final base = e.state.roleBase;
    return Container(
      key: const ValueKey('sail-role-gate-card'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SailColors.glassDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SailColors.holoDim),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                gate.isOpen
                    ? Icons.flag_circle_outlined
                    : Icons.lock_outline_rounded,
                size: 18,
                color: gate.isOpen ? SailColors.good : SailColors.warn,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('역할 콘텐츠 · 거점 준비', style: kSailBody),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(gate.label, style: kSailBody),
          Text(gate.detail, style: kSailDim),
          const SizedBox(height: 4),
          const Text(
            '역할은 상인·호위대장·검문관·정보상·협상가·거점 운영자예요. '
            '다른 사람의 것을 빼앗는 역할은 없고, 정보·호위·검문·협상·신뢰를 '
            '배우는 역할극으로 준비해요.',
            style: kSailDim,
          ),
          if (base.started) ...[
            const SizedBox(height: 6),
            Text(
              '${base.role.label} 거점 · 자금 ${base.funds}두캇 · '
              '식량 ${base.food}(${base.foodDays}일분) · 목재 ${base.timber} · '
              '선원 ${base.crew}/${base.crewCapacity}명 · 사기 ${base.morale} · '
              '신뢰 ${base.trust} · 배 제작 ${base.shipTimberInvested}/'
              '$kSailRoleBaseShipTimberNeeded',
              style: kSailBody,
            ),
          ],
          const SizedBox(height: 4),
          const Text(
            '다른 학습자와의 공개 매칭은 서버 검증과 안전 준비가 끝날 때까지 열리지 않아요.',
            style: kSailDim,
          ),
        ],
      ),
    );
  }
}
