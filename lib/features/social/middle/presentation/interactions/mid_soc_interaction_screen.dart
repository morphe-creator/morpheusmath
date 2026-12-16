/// 단원 끝 인터랙션 화면: 공용 [StudyShell] 안에 표준 모듈 4종(+ 보너스 가옥 짓기) 가운데 하나를 끼운다.
///
/// 새 인터랙션(예: 「사회 통합 시뮬레이션룸」의 환율·시장 통합 거래)은 아래 `switch` 두 곳에 한 줄씩 더하면 된다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_choice_sim.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_classify_attack.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_house_sim.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_common.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_map_tap.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_timeline_sort.dart';

String midSocInteractionKindName(MidSocInteractionKind k) => switch (k) {
      MidSocInteractionKind.mapTap => '지도 찍기',
      MidSocInteractionKind.timelineSort => '연표 순서 맞추기',
      MidSocInteractionKind.classifyAttack => '분류 타임어택',
      MidSocInteractionKind.choiceSim => '선택형 체험',
      MidSocInteractionKind.houseBuild => '가옥 짓기',
    };

/// 인터랙션 보드만 만든다(다른 화면·과목에서도 재사용).
Widget midSocInteractionBoard(
  MidSocInteraction spec, {
  required int accent,
  MidSocFinished? onFinished,
  VoidCallback? onExit,
  int? seed,
}) {
  return switch (spec) {
    MidSocMapTapSpec s => MidSocMapTapBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit),
    MidSocTimelineSpec s => MidSocTimelineBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit),
    MidSocClassifySpec s =>
      MidSocClassifyAttackBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit, seed: seed),
    MidSocChoiceSimSpec s => MidSocChoiceSimBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit),
    MidSocHouseBuildSpec s => MidSocHouseBuildBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit),
  };
}

class MidSocialInteractionScreen extends StatelessWidget {
  const MidSocialInteractionScreen({super.key, required this.unit, this.onFinished, this.seed, this.bonus = false});

  final MidSocialUnit unit;
  final MidSocFinished? onFinished;
  final int? seed;

  /// true면 단원의 보너스 인터랙션([MidSocialUnit.bonus])을 연다.
  final bool bonus;

  @override
  Widget build(BuildContext context) {
    final spec = bonus ? (unit.bonus ?? unit.interaction) : unit.interaction;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(unit.grade),
      title: '${unit.code} ${bonus ? '보너스' : '마무리'} · ${midSocInteractionKindName(spec.kind)}',
      subtitle: spec.title,
      accent: Color(unit.accent),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: midSocInteractionBoard(
          spec,
          accent: unit.accent,
          onFinished: onFinished,
          onExit: () => Navigator.of(context).maybePop(),
          seed: seed,
        ),
      ),
    );
  }
}
