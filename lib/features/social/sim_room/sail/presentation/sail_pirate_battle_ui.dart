/// Patch 4B 해적 조우 전투 화면(에픽세븐식 고정 배치).
///
/// 왼쪽 아군 4명, 오른쪽 해적을 고정 배치하고 행동 순서와 스킬
/// 버튼 3개(기본공격·기본스킬·현재 등급 최고 스킬)로 진행해요.
/// 확대 초상화와 말풍선은 함께 보여 주지 않아요(작은 초상화만).
/// 사기가 0이면 후퇴하고, 선원은 모두 안전하다고 명시해요.
library;

import 'package:flutter/material.dart';

import '../domain/sail_engine.dart';
import '../domain/sail_lodging.dart';
import '../domain/sail_models.dart';
import 'sail_controller.dart';
import 'sail_theme.dart';

class SailPirateBattleSheet extends StatefulWidget {
  const SailPirateBattleSheet({super.key, required this.c, required this.voyage});
  final SailController c;
  final SailVoyage voyage;

  @override
  State<SailPirateBattleSheet> createState() => _SailPirateBattleSheetState();
}

class _SailPirateBattleSheetState extends State<SailPirateBattleSheet> {
  String? _targetId;

  SailController get c => widget.c;
  SailPirateEncounter get e => widget.voyage.encounter!;

  @override
  Widget build(BuildContext context) {
    final enc = e;
    return Positioned.fill(
      key: const ValueKey('sail-encounter'),
      child: ColoredBox(
        color: const Color(0xB3000814),
        child: Center(
          child: LayoutBuilder(builder: (context, box) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 920,
                maxHeight: box.maxHeight - 16,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: SailGlass(
                  glow: SailColors.danger,
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _header(enc),
                        const SizedBox(height: 8),
                        _infoChips(enc),
                        const SizedBox(height: 10),
                        if (enc.phase == SailEncounterPhase.detected) ...[
                          _partyPicker(enc),
                          const SizedBox(height: 10),
                          _autoModePicker(),
                          const SizedBox(height: 10),
                          _choices(enc),
                        ] else ...[
                          _battleField(enc),
                          const SizedBox(height: 8),
                          _turnOrder(enc),
                          const SizedBox(height: 8),
                          _skillBar(enc),
                          const SizedBox(height: 8),
                          _battleActions(enc),
                        ],
                        const SizedBox(height: 10),
                        _log(enc),
                        const SizedBox(height: 6),
                        const Text(
                          '선원은 모두 안전해요. 결과는 화물·사기·피로도·지연으로만 정해져요.',
                          style: kSailDim,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _header(SailPirateEncounter enc) {
    return Row(children: [
      const Icon(Icons.flag_rounded, color: SailColors.danger, size: 26),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          enc.phase == SailEncounterPhase.detected
              ? '${enc.who}선 탐지 · ${enc.pirateName}'
              : '${enc.pirateName}과 마주 섰어요',
          style: kSailTitle,
        ),
      ),
      SailChip('강함 ${enc.tier.label}', color: SailColors.danger),
      const SizedBox(width: 6),
      SailChip('현상금 ${sailFmt(enc.bountyPreview)}두캇', color: SailColors.gold),
    ]);
  }

  Widget _infoChips(SailPirateEncounter enc) {
    final fatigue = enc.allies.isEmpty
        ? 0
        : enc.allies.map((u) => u.fatigue).reduce((a, b) => a + b) /
            enc.allies.length;
    return Wrap(spacing: 6, runSpacing: 4, children: [
      SailChip('화물 가치 ${sailFmt(enc.cargoValue)}두캇 · ${enc.cargoCrates}상자'),
      SailChip('아군 평균 피로도 ${fatigue.round()}',
          color: fatigue >= 50 ? SailColors.warn : SailColors.good),
      SailChip('도주 성공률 ${(enc.fleeChance * 100).round()}%'),
      if (enc.isBigPirate)
        SailChip(
            '협상 제시 ${sailFmt(enc.negotiateOffer)}두캇 · 성공률 ${(enc.negotiateChance * 100).round()}%',
            color: SailColors.warn),
      if (enc.signalSent)
        SailChip('정부군 도착까지 ${enc.governmentEtaActions}행동',
            color: SailColors.good, icon: Icons.shield_outlined),
      if (enc.cargoRisk > 0)
        SailChip('화물 손실 위험 ${(enc.cargoRisk * 100).round()}%',
            color: SailColors.danger),
    ]);
  }

  Widget _partyPicker(SailPirateEncounter enc) {
    final hired = [
      for (final id in kSailBattleCompanionIds)
        if (c.engine.companionHired(id)) id,
    ];
    final selected = <String>{
      for (final u in enc.allies)
        if (u.hired && u.companionId != null) u.companionId!,
    };
    if (hired.isEmpty) {
      return const Text(
        '고용한 동료가 없어 일반 선원 4명이 맡아요. 동료를 고용하면 등급 스킬이 열려요.',
        style: kSailDim,
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('투입 동료 4명 고르기(동료 6명 중)', style: kSailBody),
      const SizedBox(height: 4),
      Wrap(spacing: 6, runSpacing: 4, children: [
        for (final id in hired)
          GestureDetector(
            key: ValueKey('sail-party-$id'),
            onTap: () {
              final next = {...selected};
              if (next.contains(id)) {
                next.remove(id);
              } else if (next.length < 4) {
                next.add(id);
              }
              c.setBattleParty(next.toList());
            },
            child: SailChip(
              '${sailCompanionName(id)} · ${sailBattleGradeForSCount(c.engine.studyS[id] ?? 0).label}등급${selected.contains(id) ? ' · 투입' : ''}',
              color: selected.contains(id) ? SailColors.good : SailColors.textDim,
              icon: selected.contains(id) ? Icons.check_rounded : null,
            ),
          ),
      ]),
      if (selected.length < 4)
        const Text('빈자리는 일반 선원이 맡아요.', style: kSailDim),
    ]);
  }

  Widget _autoModePicker() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('자동전투 태도', style: kSailBody),
      const SizedBox(height: 4),
      Wrap(spacing: 6, runSpacing: 4, children: [
        for (final mode in SailAutoBattleMode.values)
          GestureDetector(
            key: ValueKey('sail-auto-mode-${mode.name}'),
            onTap: () => c.setAutoBattleMode(mode),
            child: SailChip(
              mode.label,
              color: c.state.autoBattleMode == mode
                  ? SailColors.holo
                  : SailColors.textDim,
            ),
          ),
      ]),
      Text(c.state.autoBattleMode.description, style: kSailDim),
    ]);
  }

  Widget _choices(SailPirateEncounter enc) {
    String detail(SailEncounterChoice choice) => switch (choice) {
          SailEncounterChoice.flee =>
            '성공률 ${(enc.fleeChance * 100).round()}% · 실패하면 ${enc.who}이 먼저 기세를 잡아요',
          SailEncounterChoice.fight => '화물을 지키고 현상금을 노려요',
          SailEncounterChoice.surrenderCargo =>
            '기본 15% · 이네스 협상 성공 시 10% 또는 5%',
          SailEncounterChoice.negotiateMoney =>
            '${sailFmt(enc.negotiateOffer)}두캇 제시 · 성공률 ${(enc.negotiateChance * 100).round()}% · 실패하면 전투',
          SailEncounterChoice.signal =>
            '순찰선 도착까지 ${enc.governmentEtaActions}행동 버텨요',
        };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('어떻게 할까요?', style: kSailBody),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final choice in enc.choices)
          SizedBox(
            width: 270,
            child: SailHoloButton(
              key: ValueKey('sail-encounter-choice-${choice.name}'),
              label: '${choice.label}\n${detail(choice)}',
              color: choice == SailEncounterChoice.fight
                  ? SailColors.danger
                  : SailColors.holo,
              onPressed: () => c.chooseEncounter(choice),
            ),
          ),
        SizedBox(
          width: 270,
          child: SailHoloButton(
            key: const ValueKey('sail-auto-battle'),
            label: '자동전투로 맡기기\n${c.state.autoBattleMode.label} 태도',
            color: SailColors.gold,
            icon: Icons.smart_toy_outlined,
            onPressed: c.runAutoBattle,
          ),
        ),
      ]),
    ]);
  }

  Widget _battleField(SailPirateEncounter enc) {
    final current = enc.currentUnit;
    Widget side(List<SailBattleUnit> units, bool ally) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ally ? '왼쪽 · 우리 선단' : '오른쪽 · ${enc.pirateName}',
              style: kSailDim),
          const SizedBox(height: 4),
          for (final u in units) ...[
            _unitCard(u, current?.id == u.id),
            const SizedBox(height: 6),
          ],
        ],
      );
    }

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: side(enc.allies, true)),
      const SizedBox(width: 12),
      Expanded(child: side(enc.pirates, false)),
    ]);
  }

  Widget _unitCard(SailBattleUnit u, bool isCurrent) {
    final color = u.isAlly ? SailColors.holo : SailColors.danger;
    return GestureDetector(
      key: ValueKey('sail-unit-${u.id}'),
      onTap: u.alive ? () => setState(() => _targetId = u.id) : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isCurrent
              ? color.withValues(alpha: 0.22)
              : const Color(0x1143E0FF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isCurrent ? color : SailColors.holoDim,
              width: isCurrent ? 2 : 1),
        ),
        child: Row(children: [
          if (u.isAlly && u.hired && u.companionId != null)
            Image.asset(
              sailCompanionPortrait(u.companionId!, u.grade.label),
              width: 34,
              height: 44,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(Icons.person_outline,
                  color: SailColors.holo, size: 30),
            )
          else
            Icon(u.isAlly ? Icons.person_outline : Icons.flag_outlined,
                color: color, size: 30),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${u.name}${u.isAlly && u.hired ? ' · ${u.grade.label}등급' : ''} · ${u.frontRow ? '전열' : '후열'}${isCurrent ? ' · 행동 중' : ''}',
                    style: kSailBody.copyWith(
                        fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: u.moraleRatio,
                      minHeight: 8,
                      backgroundColor: const Color(0x33000000),
                      valueColor: AlwaysStoppedAnimation(
                          u.moraleRatio < 0.3 ? SailColors.danger : color),
                    ),
                  ),
                  Text(
                    u.alive
                        ? '사기 ${u.morale.round()}/${u.maxMorale.round()}${u.shield > 0 ? ' · 방어막 ${u.shield.round()}' : ''}${u.isAlly ? ' · 피로도 ${u.fatigue.round()}' : ''}'
                        : '사기가 떨어져 뒤로 물러났어요',
                    style: kSailDim,
                  ),
                ]),
          ),
        ]),
      ),
    );
  }

  Widget _turnOrder(SailPirateEncounter enc) {
    final names = enc.turnOrderNames;
    if (names.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 6, runSpacing: 4, children: [
      const SailChip('행동 순서', color: SailColors.gold),
      for (var i = 0; i < names.length; i++)
        SailChip(names[i],
            color: i == 0 ? SailColors.good : SailColors.textDim),
    ]);
  }

  Widget _skillBar(SailPirateEncounter enc) {
    final actor = enc.currentUnit;
    if (actor == null || !actor.isAlly) {
      return const Text('해적 행동을 기다리는 중이에요.', style: kSailDim);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${actor.name}의 차례예요. 스킬을 골라요. (대상을 누르면 그쪽을 노려요)',
          style: kSailBody),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final skill in actor.skillButtons)
          SizedBox(
            width: 270,
            child: SailHoloButton(
              key: ValueKey('sail-battle-skill-${skill.id}'),
              label: _skillLabel(actor, skill),
              color: skill.tier == SailSkillTier.basicAttack
                  ? SailColors.holo
                  : SailColors.gold,
              onPressed: actor.canUse(skill)
                  ? () => c.battleSkill(skill.id, targetId: _targetId)
                  : null,
            ),
          ),
      ]),
    ]);
  }

  String _skillLabel(SailBattleUnit actor, SailBattleSkill skill) {
    final unlocked =
        sailBattleSkillUnlocked(skill, actor.grade, hired: actor.hired);
    if (!unlocked) {
      return '${skill.name} · ${skill.tier.label}에서 열려요\n${skill.description}';
    }
    final cd = actor.cooldownOf(skill.id);
    final used = skill.oncePerBattle && actor.usedOnce.contains(skill.id);
    final state = used
        ? '전투당 1회 사용 완료'
        : cd > 0
            ? '쿨타임 $cd행동'
            : skill.oncePerBattle
                ? '전투당 1회'
                : skill.cooldown > 0
                    ? '쿨타임 ${skill.cooldown}행동'
                    : '매 행동 가능';
    return '${skill.name} · ${skill.tier.label} · $state\n${skill.description}';
  }

  Widget _battleActions(SailPirateEncounter enc) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      SailHoloButton(
        key: const ValueKey('sail-battle-flee'),
        label: '도주 시도',
        dense: true,
        onPressed: c.battleFlee,
      ),
      if (enc.tier != SailPirateTier.weak)
        SailHoloButton(
          key: const ValueKey('sail-battle-surrender'),
          label: '화물 양도',
          dense: true,
          onPressed: c.battleSurrender,
        ),
      if (!enc.signalSent && (enc.isBigPirate || enc.level >= 4))
        SailHoloButton(
          key: const ValueKey('sail-battle-signal'),
          label: '정부군 신호',
          dense: true,
          icon: Icons.shield_outlined,
          onPressed: c.battleSignal,
        ),
      SailHoloButton(
        key: const ValueKey('sail-auto-battle'),
        label: '자동전투로 맡기기',
        dense: true,
        color: SailColors.gold,
        icon: Icons.smart_toy_outlined,
        onPressed: c.runAutoBattle,
      ),
    ]);
  }

  Widget _log(SailPirateEncounter enc) {
    final lines = enc.log.length <= 5
        ? enc.log
        : enc.log.sublist(enc.log.length - 5);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('전투 기록', style: kSailDim),
      for (final line in lines) Text('• $line', style: kSailBody),
    ]);
  }
}
