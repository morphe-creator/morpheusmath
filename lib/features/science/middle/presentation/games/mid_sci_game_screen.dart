/// 단원 중간 인터랙션 화면: 게임 종류별 위젯 + 결과(별 · 구슬 보상).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_progress.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_rewards.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';
import 'package:morpheusmath/features/science/middle/presentation/games/mid_sci_lab_game.dart';
import 'package:morpheusmath/features/science/middle/presentation/games/mid_sci_match_game.dart';
import 'package:morpheusmath/features/science/middle/presentation/games/mid_sci_order_game.dart';
import 'package:morpheusmath/features/science/middle/presentation/games/mid_sci_sort_game.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_flow.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_widgets.dart';

class MidSciGameScreen extends ConsumerStatefulWidget {
  const MidSciGameScreen({super.key, required this.unit, this.textScaleModel});

  final MidSciUnit unit;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<MidSciGameScreen> createState() => _MidSciGameScreenState();
}

class _MidSciGameScreenState extends ConsumerState<MidSciGameScreen> {
  StudyTextScaleModel? _own;
  int _attempt = 0;
  int? _stars;
  int _mistakes = 0;
  String? _reward;

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());
  MidSciGame get _game => widget.unit.game;
  int get _accent => widget.unit.accent;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  Future<void> _finish(int mistakes) async {
    final stars = midSciStarsFor(mistakes);
    await ref.read(midSciProgressProvider).saveGame(widget.unit, stars);
    final parts = <String>[];
    try {
      final g = await ref.read(midSciRewardHookProvider).onGameFinished(widget.unit, stars);
      if (g != null) parts.add(g);
    } catch (_) {}
    final u = await midSciCheckUnitReward(ref, widget.unit);
    if (u != null) parts.add('단원 완료 $u');
    if (!mounted) return;
    setState(() {
      _stars = stars;
      _mistakes = mistakes;
      _reward = parts.isEmpty ? null : parts.join(' · ');
    });
  }

  Widget _view() {
    final key = ValueKey('mid-sci-game-$_attempt');
    return switch (_game) {
      final MidSciLabGame g => MidSciLabGameView(key: key, game: g, accent: _accent, onDone: _finish),
      final MidSciSortGame g => MidSciSortGameView(key: key, game: g, accent: _accent, onDone: _finish),
      final MidSciMatchGame g => MidSciMatchGameView(key: key, game: g, accent: _accent, onDone: _finish),
      final MidSciOrderGame g => MidSciOrderGameView(key: key, game: g, accent: _accent, onDone: _finish),
    };
  }

  @override
  Widget build(BuildContext context) {
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(widget.unit.schoolGrade),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              MidSciTopBar(
                title: '${_game.kindLabel} · ${_game.title}',
                badge: widget.unit.code,
                accent: _accent,
                onReplay: () => MidSciSpeaker(ref).speak(_game.intro),
              ),
              if (_stars == null) ...[
                StudyTextPane.left(
                  child: Container(
                    key: const ValueKey('mid-sci-game-intro'),
                    color: MidSciColors.tint(_accent),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: Row(children: [
                      const MidSciHorongAvatar(mood: MidSciMood.think, size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_game.intro,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.35)),
                      ),
                    ]),
                  ),
                ),
                Expanded(child: _view()),
              ] else
                Expanded(
                  child: MidSciResultPanel(
                    accent: _accent,
                    headline: _stars == 3 ? '완벽해요!' : (_stars == 2 ? '잘했어요!' : '끝까지 해냈어요!'),
                    detail: _mistakes == 0 ? '실수 없이 끝냈어요.' : '실수 $_mistakes번 · 별 2개 이상이면 구슬을 받아요.',
                    mood: _stars! >= MidSciRewards.gameMinStars ? MidSciMood.cheer : MidSciMood.oops,
                    stars: _stars,
                    reward: _reward,
                    actions: [
                      MidSciButton(
                        key: const ValueKey('mid-sci-game-retry'),
                        label: '다시 하기',
                        accent: _accent,
                        filled: false,
                        onTap: () => setState(() {
                          _attempt++;
                          _stars = null;
                          _reward = null;
                        }),
                      ),
                      MidSciButton(
                        key: const ValueKey('mid-sci-game-close'),
                        label: '단원 지도로',
                        accent: _accent,
                        onTap: () => Navigator.of(context).maybePop(true),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
