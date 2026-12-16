/// 단원 미니게임 화면(개념 탐색 → 미니게임 → 연습).
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_a.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_b.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_g2.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_g3.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_g4.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_g5.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_boards_g6.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_time_attack.dart';

/// 게임 종류에 맞는 보드.
Widget elemSciBoardFor(ElemSciGameKind kind, ElemSciGameController c) => switch (kind) {
  ElemSciGameKind.senses => ElemSciSensesBoard(c: c),
  ElemSciGameKind.wardrobe => ElemSciWardrobeBoard(c: c),
  ElemSciGameKind.living => ElemSciLivingBoard(c: c),
  ElemSciGameKind.sinkFloat => ElemSciTankBoard(c: c),
  ElemSciGameKind.shadow => ElemSciShadowBoard(c: c),
  ElemSciGameKind.daySky => ElemSciSkyBoard(c: c),
  ElemSciGameKind.magnet => ElemSciMagnetBoard(c: c),
  ElemSciGameKind.pushPull => ElemSciPushPullBoard(c: c),
  ElemSciGameKind.waterForms => ElemSciWaterBoard(c: c),
  ElemSciGameKind.plantCare => ElemSciPlantBoard(c: c),
  ElemSciGameKind.habitat => ElemSciHabitatBoard(c: c),
  ElemSciGameKind.lifeCycle => ElemSciGrowBoard(c: c),
  ElemSciGameKind.springScale => ElemSciSpringBoard(c: c),
  ElemSciGameKind.animalAdapt => ElemSciAdaptBoard(c: c),
  ElemSciGameKind.plantPlace => ElemSciPlantPlaceBoard(c: c),
  ElemSciGameKind.lifeOrder => ElemSciLifeOrderBoard(c: c),
  ElemSciGameKind.matterState => ElemSciMatterBoard(c: c),
  ElemSciGameKind.soundPitch => ElemSciPitchBoard(c: c),
  ElemSciGameKind.magnetPole => ElemSciMagnetPoleBoard(c: c),
  ElemSciGameKind.waterState => ElemSciWaterStateBoard(c: c),
  ElemSciGameKind.landChange => ElemSciLandChangeBoard(c: c),
  ElemSciGameKind.microbe => ElemSciMicrobeBoard(c: c),
  ElemSciGameKind.moonPhase => ElemSciMoonPhaseBoard(c: c),
  ElemSciGameKind.foodChain => ElemSciFoodChainBoard(c: c),
  ElemSciGameKind.heatMove => ElemSciHeatMoveBoard(c: c),
  ElemSciGameKind.planetOrder => ElemSciPlanetOrderBoard(c: c),
  ElemSciGameKind.solutionPart => ElemSciSolutionPartBoard(c: c),
  ElemSciGameKind.condensation => ElemSciCondensationBoard(c: c),
  ElemSciGameKind.speedRace => ElemSciSpeedRaceBoard(c: c),
  ElemSciGameKind.acidBase => ElemSciAcidBaseBoard(c: c),
  ElemSciGameKind.moonCycle => ElemSciMoonCycleBoard(c: c),
  ElemSciGameKind.gasType => ElemSciGasTypeBoard(c: c),
  ElemSciGameKind.plantOrgan => ElemSciPlantOrganBoard(c: c),
  ElemSciGameKind.lightPath => ElemSciLightPathBoard(c: c),
  ElemSciGameKind.circuitType => ElemSciCircuitTypeBoard(c: c),
  ElemSciGameKind.fireOut => ElemSciFireOutBoard(c: c),
};

/// 게임 종류별 시간 도전 규칙(제한시간·S/A/B 기준). 그림자 놀이는 자체 보드에서 따로 정한다.
ElemSciTimeSpec? elemSciTimeSpecFor(ElemSciGameKind kind) => switch (kind) {
  ElemSciGameKind.senses => kElemSciSensesSpec,
  ElemSciGameKind.wardrobe => kElemSciWardrobeSpec,
  ElemSciGameKind.living => kElemSciLivingSpec,
  ElemSciGameKind.sinkFloat => kElemSciTankSpec,
  ElemSciGameKind.shadow => null,
  ElemSciGameKind.daySky => kElemSciSkySpec,
  ElemSciGameKind.magnet => kElemSciMagnetSpec,
  ElemSciGameKind.pushPull => kElemSciPushPullSpec,
  ElemSciGameKind.waterForms => kElemSciWaterSpec,
  ElemSciGameKind.plantCare => kElemSciPlantSpec,
  ElemSciGameKind.habitat => kElemSciHabitatSpec,
  ElemSciGameKind.lifeCycle => kElemSciGrowSpec,
  ElemSciGameKind.springScale => kElemSciSpringSpec,
  ElemSciGameKind.animalAdapt => kElemSciAdaptSpec,
  ElemSciGameKind.plantPlace => kElemSciPlantPlaceSpec,
  ElemSciGameKind.lifeOrder => kElemSciLifeOrderSpec,
  ElemSciGameKind.matterState => kElemSciMatterSpec,
  ElemSciGameKind.soundPitch => kElemSciPitchSpec,
  ElemSciGameKind.magnetPole => kElemSciMagnetPoleSpec,
  ElemSciGameKind.waterState => kElemSciWaterStateSpec,
  ElemSciGameKind.landChange => kElemSciLandChangeSpec,
  ElemSciGameKind.microbe => kElemSciMicrobeSpec,
  ElemSciGameKind.moonPhase => kElemSciMoonPhaseSpec,
  ElemSciGameKind.foodChain => kElemSciFoodChainSpec,
  ElemSciGameKind.heatMove => kElemSciHeatMoveSpec,
  ElemSciGameKind.planetOrder => kElemSciPlanetOrderSpec,
  ElemSciGameKind.solutionPart => kElemSciSolutionPartSpec,
  ElemSciGameKind.condensation => kElemSciCondensationSpec,
  ElemSciGameKind.speedRace => kElemSciSpeedRaceSpec,
  ElemSciGameKind.acidBase => kElemSciAcidBaseSpec,
  ElemSciGameKind.moonCycle => kElemSciMoonCycleSpec,
  ElemSciGameKind.gasType => kElemSciGasTypeSpec,
  ElemSciGameKind.plantOrgan => kElemSciPlantOrganSpec,
  ElemSciGameKind.lightPath => kElemSciLightPathSpec,
  ElemSciGameKind.circuitType => kElemSciCircuitTypeSpec,
  ElemSciGameKind.fireOut => kElemSciFireOutSpec,
};

class ElemScienceMiniGameScreen extends StatelessWidget {
  const ElemScienceMiniGameScreen({
    super.key,
    required this.unit,
    this.random,
    this.onFinished,
    this.onGoPractice,
  });

  final ElemScienceUnit unit;
  final Random? random;
  final ValueChanged<int>? onFinished;
  final VoidCallback? onGoPractice;

  @override
  Widget build(BuildContext context) {
    return ElemSciGameShell(
      unit: unit,
      random: random,
      onFinished: onFinished,
      onGoPractice: onGoPractice,
      board: (context, c) => elemSciBoardFor(unit.game.kind, c),
    );
  }
}
