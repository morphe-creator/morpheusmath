/// 단원 중간 인터랙션 화면: 게임 종류별 위젯 + 결과(별 · 구슬 보상).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_rewards.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/games/high_is_lab_game.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/games/high_is_match_game.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/games/high_is_order_game.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/games/high_is_sort_game.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_flow.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntSciGameScreen extends ConsumerStatefulWidget {
  const HighIntSciGameScreen({super.key, required this.unit, this.textScaleModel});

  final HighIntSciUnit unit;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<HighIntSciGameScreen> createState() => _HighIntSciGameScreenState();
}

class _HighIntSciGameScreenState extends ConsumerState<HighIntSciGameScreen> {
  StudyTextScaleModel? _own;
  int _attempt = 0;
  int? _stars;
  int _mistakes = 0;
  String? _reward;

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());
  HighIntSciGame get _game => widget.unit.game;
  int get _accent => widget.unit.accent;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  Future<void> _finish(int mistakes) async {
    final stars = highIntSciStarsFor(mistakes);
    await ref.read(highIntSciProgressProvider).saveGame(widget.unit, stars);
    final parts = <String>[];
    try {
      final g = await ref.read(highIntSciRewardHookProvider).onGameFinished(widget.unit, stars);
      if (g != null) parts.add(g);
    } catch (_) {}
    final u = await highIntSciCheckUnitReward(ref, widget.unit);
    if (u != null) parts.add('단원 완료 $u');
    if (!mounted) return;
    setState(() {
      _stars = stars;
      _mistakes = mistakes;
      _reward = parts.isEmpty ? null : parts.join(' · ');
    });
  }

  Widget _view() {
    final key = ValueKey('high-is-game-$_attempt');
    return switch (_game) {
      final HighIntSciLabGame g => HighIntSciLabGameView(key: key, game: g, accent: _accent, onDone: _finish),
      final HighIntSciSortGame g => HighIntSciSortGameView(key: key, game: g, accent: _accent, onDone: _finish),
      final HighIntSciMatchGame g => HighIntSciMatchGameView(key: key, game: g, accent: _accent, onDone: _finish),
      final HighIntSciOrderGame g => HighIntSciOrderGameView(key: key, game: g, accent: _accent, onDone: _finish),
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
              HighIntSciTopBar(
                title: '${_game.kindLabel} · ${_game.title}',
                badge: widget.unit.code,
                accent: _accent,
                onReplay: () => HighIntSciSpeaker(ref).speak(_game.intro),
              ),
              if (_stars == null) ...[
                StudyTextPane.left(
                  child: Container(
                    key: const ValueKey('high-is-game-intro'),
                    color: HighIntSciColors.tint(_accent),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: Row(children: [
                      const HighIntSciHorongAvatar(mood: HighIntSciMood.think, size: 34),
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
                  child: HighIntSciResultPanel(
                    accent: _accent,
                    headline: _stars == 3 ? '완벽해요!' : (_stars == 2 ? '잘했어요!' : '끝까지 해냈어요!'),
                    detail: _mistakes == 0 ? '실수 없이 끝냈어요.' : '실수 $_mistakes번 · 별 2개 이상이면 구슬을 받아요.',
                    mood: _stars! >= HighIntSciRewards.gameMinStars ? HighIntSciMood.cheer : HighIntSciMood.oops,
                    stars: _stars,
                    reward: _reward,
                    actions: [
                      HighIntSciButton(
                        key: const ValueKey('high-is-game-retry'),
                        label: '다시 하기',
                        accent: _accent,
                        filled: false,
                        onTap: () => setState(() {
                          _attempt++;
                          _stars = null;
                          _reward = null;
                        }),
                      ),
                      HighIntSciButton(
                        key: const ValueKey('high-is-game-close'),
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
