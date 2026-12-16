/// ⑤ 보너스: 「호롱이의 기후별 가옥 짓기」.
///
/// 기후 조건(기온·강수·바람)을 읽고 집 3채 가운데 하나를 골라 지어 준다.
/// - 기후에 맞는 집 → 호롱이가 활짝 웃으며 「시원하고 쾌적해!」류의 한마디 + 까닭 한 줄.
/// - 맞지 않는 집 → 호롱이가 땀을 흘리거나(더움) 덜덜 떨며 울먹이고(추움·눅눅함) 까닭 한 줄을 보여 준 뒤 다시 고른다.
/// - 별: 잘못 지은 횟수로 정한다(0번 3개, 2번 이하 2개, 그 밖 1개).
///
/// 왼쪽은 실제 장면 WebP(기후 배경 + 집 + 호롱이 표정), 아래에 공식 호롱이 아바타 + 한마디.
/// 고양이 귀·은설/흑설·그림 속 글자 없음.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_scene_stage.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_art.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_common.dart';

class MidSocHouseBuildBoard extends StatefulWidget {
  const MidSocHouseBuildBoard({super.key, required this.spec, required this.accent, this.onFinished, this.onExit});

  final MidSocHouseBuildSpec spec;
  final int accent;
  final MidSocFinished? onFinished;
  final VoidCallback? onExit;

  @override
  State<MidSocHouseBuildBoard> createState() => _MidSocHouseBuildBoardState();
}

class _MidSocHouseBuildBoardState extends State<MidSocHouseBuildBoard> {
  var _round = 0;
  int? _chosen;
  var _mistakes = 0;
  var _done = false;

  MidSocHouseRound get _r => widget.spec.rounds[_round];
  MidSocHouseOption? get _o => _chosen == null ? null : _r.options[_chosen!];
  int get _stars => midSocStarsForMistakes(_mistakes);

  /// 왼쪽 장면: 고르기 전엔 빈 집터(호롱이와 짐), 고른 뒤엔 지은 집 + 호롱이 표정, 끝나면 마지막 집.
  String get _sceneSlot {
    final r = _round + 1;
    if (_done) return '${widget.spec.id}-r${widget.spec.rounds.length}-o${widget.spec.rounds.last.fitIndex}';
    return _chosen == null ? '${widget.spec.id}-r$r-scene' : '${widget.spec.id}-r$r-o$_chosen';
  }

  MidSocHorongMood get _mood => _done ? MidSocHorongMood.happy : (_o?.mood ?? MidSocHorongMood.calm);

  void _build(int i) {
    if (_chosen != null) return;
    setState(() {
      _chosen = i;
      if (!_r.options[i].fits) _mistakes++;
    });
  }

  void _rebuild() => setState(() => _chosen = null);

  void _next() {
    if (_round + 1 >= widget.spec.rounds.length) {
      setState(() => _done = true);
      widget.onFinished?.call(_stars);
      return;
    }
    setState(() {
      _round++;
      _chosen = null;
    });
  }

  void _retry() => setState(() {
        _round = 0;
        _chosen = null;
        _mistakes = 0;
        _done = false;
      });

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final o = _o;
    return StudySplit(
      left: StudyScrollPane(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_done) ...[
              MidSocPanel(
                key: const ValueKey('mid-soc-house-condition'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MidSocTag(text: _r.climate, accent: widget.accent, icon: Icons.thermostat_rounded),
                    const SizedBox(height: 6),
                    MidSocBody(_r.condition, size: 16, key: const ValueKey('mid-soc-house-condition-text')),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            // 공용 장면 무대: 장면 그림 + 상단 호롱이 반응 말풍선(그림 아래로 빼지 않음).
            KeyedSubtree(
              key: const ValueKey('mid-soc-horong'),
              child: MidSocSceneStage(
                imageKey: ValueKey('mid-soc-house-scene-$_sceneSlot'),
                overlayKey: const ValueKey('mid-soc-scene-overlay'),
                slotId: _sceneSlot,
                fallback: MidSocialArtView(art: MidSocArt(slotId: _sceneSlot, scene: _r.scene, seed: _round), showStickers: false),
                mood: _mood,
                lineKey: const ValueKey('mid-soc-horong-line'),
                line: _done ? '집을 모두 지었어! 어디서든 쾌적해!' : (o?.line ?? '어떤 집을 지어 줄 거야? 날씨를 잘 읽어 줘!'),
              ),
            ),
          ],
        ),
      ),
      right: StudyTextPane.right(
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MidSocMission(title: spec.title, text: spec.intro, accent: widget.accent),
              const SizedBox(height: 10),
              if (_done)
                MidSocResultPanel(
                  title: '가옥 짓기 완료! 다시 지은 횟수 $_mistakes번',
                  message: spec.wrapUp,
                  stars: _stars,
                  accent: widget.accent,
                  onRetry: _retry,
                  onDone: widget.onExit ?? () => Navigator.of(context).maybePop(),
                )
              else
                ..._options(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _options() {
    final r = _r;
    final chosen = _chosen;
    final o = _o;
    return [
      Text('집터 ${_round + 1} / ${widget.spec.rounds.length} · ${r.climate}',
          key: const ValueKey('mid-soc-house-progress'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: StudyColors.inkSoft)),
      const SizedBox(height: 6),
      for (var i = 0; i < r.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: MidSocButton(
            key: ValueKey('mid-soc-house-opt-$i'),
            label: r.options[i].text,
            leading: '①②③'[i],
            filled: false,
            accent: widget.accent,
            background: chosen == i ? (r.options[i].fits ? MidSocColors.goodBg : MidSocColors.badBg) : null,
            onTap: chosen == null ? () => _build(i) : null,
          ),
        ),
      if (o != null) ...[
        const SizedBox(height: 4),
        MidSocFeedback(
          key: ValueKey(o.fits ? 'mid-soc-house-good' : 'mid-soc-house-bad'),
          tone: o.fits ? MidSocFeedbackTone.good : MidSocFeedbackTone.bad,
          title: o.fits ? '딱 맞는 집이에요!' : '이 기후에는 맞지 않아요',
          text: o.why,
        ),
        const SizedBox(height: 10),
        if (o.fits)
          MidSocButton(
            key: const ValueKey('mid-soc-house-next'),
            label: _round + 1 >= widget.spec.rounds.length ? '가옥 짓기 마치기' : '다음 집터로',
            leading: '▶',
            accent: widget.accent,
            onTap: _next,
          )
        else
          MidSocButton(
            key: const ValueKey('mid-soc-house-rebuild'),
            label: '다른 집으로 다시 지어 볼래요',
            leading: '↺',
            filled: false,
            accent: widget.accent,
            onTap: _rebuild,
          ),
      ],
    ];
  }
}
