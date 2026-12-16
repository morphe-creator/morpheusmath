/// 단원 끝 인터랙션 화면: 공용 [StudyShell] 안에 4종 표준 모듈 가운데 하나를 끼운다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_choice_sim.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_classify_attack.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_common.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_map_tap.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_timeline_sort.dart';

String elemSocInteractionKindName(ElemSocInteractionKind k) => switch (k) {
      ElemSocInteractionKind.mapTap => '지도 찍기',
      ElemSocInteractionKind.timelineSort => '연표 순서 맞추기',
      ElemSocInteractionKind.classifyAttack => '분류 타임어택',
      ElemSocInteractionKind.choiceSim => '선택형 체험',
    };

/// 인터랙션 보드만 만든다(다른 화면·과목에서도 재사용).
Widget elemSocInteractionBoard(
  ElemSocInteraction spec, {
  required int accent,
  ElemSocFinished? onFinished,
  VoidCallback? onExit,
  int? seed,
  ElemSocSpeak? onSpeak,
}) {
  return switch (spec) {
    ElemSocMapTapSpec s =>
      ElemSocMapTapBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit, onSpeak: onSpeak),
    ElemSocTimelineSpec s =>
      ElemSocTimelineBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit, onSpeak: onSpeak),
    ElemSocClassifySpec s =>
      ElemSocClassifyAttackBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit, seed: seed, onSpeak: onSpeak),
    ElemSocChoiceSimSpec s =>
      ElemSocChoiceSimBoard(spec: s, accent: accent, onFinished: onFinished, onExit: onExit, onSpeak: onSpeak),
  };
}

class ElemSocialInteractionScreen extends ConsumerStatefulWidget {
  const ElemSocialInteractionScreen({super.key, required this.unit, this.onFinished, this.seed});

  final ElemSocialUnit unit;
  final ElemSocFinished? onFinished;
  final int? seed;

  @override
  ConsumerState<ElemSocialInteractionScreen> createState() => _ElemSocialInteractionScreenState();
}

class _ElemSocialInteractionScreenState extends ConsumerState<ElemSocialInteractionScreen> with ElemSocSpeech {
  String _replay = '';
  var _replayNarrator = false;

  @override
  void dispose() {
    disposeSpeech();
    super.dispose();
  }

  void _onSpeak(String text, {bool force = false, bool narrator = false}) {
    _replay = text;
    _replayNarrator = narrator;
    unawaited(say(text, force: force, voice: narrator ? ElemSocVoice.narrator : ElemSocVoice.guide));
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    final unit = widget.unit;
    final spec = unit.interaction;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(unit.grade),
      title: '${unit.number}단원 마무리 · ${elemSocInteractionKindName(spec.kind)}',
      subtitle: spec.title,
      accent: Color(unit.accent),
      onReplay: _replay.isEmpty
          ? () => unawaited(say(spec.intro, force: true))
          : () => unawaited(say(_replay, force: true, voice: _replayNarrator ? ElemSocVoice.narrator : ElemSocVoice.guide)),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: elemSocInteractionBoard(
          spec,
          accent: unit.accent,
          onFinished: widget.onFinished,
          onExit: () {
            stopSpeech();
            Navigator.of(context).maybePop();
          },
          seed: widget.seed,
          onSpeak: _onSpeak,
        ),
      ),
    );
  }
}
