/// ④ 짧은 선택형 체험 (재사용 표준 모듈).
///
/// 3~4라운드 상황극: 재해 대응, 글로컬 지역 브랜드, 지속 가능한 도시 정책 등.
/// - 고르면 바로 친근한 안내(피드백)를 보여 준다. 「다시 생각해 볼」 선택이면 다시 고를 수 있다.
/// - 정답이 없는 의견(투표)은 [MidSocSimOption.good]이 null이며 모두 존중한다.
/// - 계기판(점수, 또는 시작값이 있으면 남은 예산)이 선택에 따라 바뀐다. 예산이 모자라는 선택은 누를 수 없다.
/// - 별: 처음 고른 답이 바람직했던 라운드 수로 정한다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_scene_stage.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_common.dart';

class MidSocChoiceSimBoard extends StatefulWidget {
  const MidSocChoiceSimBoard({super.key, required this.spec, required this.accent, this.onFinished, this.onExit});

  final MidSocChoiceSimSpec spec;
  final int accent;
  final MidSocFinished? onFinished;
  final VoidCallback? onExit;

  @override
  State<MidSocChoiceSimBoard> createState() => _MidSocChoiceSimBoardState();
}

class _MidSocChoiceSimBoardState extends State<MidSocChoiceSimBoard> {
  var _round = 0;
  int? _chosen;
  late int _meter = widget.spec.meterStart;
  var _firstGood = 0;
  var _firstTry = true;
  var _done = false;

  MidSocSimRound get _r => widget.spec.rounds[_round];
  bool get _budget => widget.spec.meterStart > 0;

  /// 왼쪽 장면 그림 슬롯(라운드마다 한 장, 끝나면 마지막 장면).
  String get _sceneSlot => '${widget.spec.id}-r${_done ? widget.spec.rounds.length : _round + 1}';

  MidSocSimOption? get _o => _chosen == null ? null : _r.options[_chosen!];

  MidSocHorongMood get _horongMood {
    if (_done) return MidSocHorongMood.happy;
    final o = _o;
    if (o == null || o.good == null) return MidSocHorongMood.calm;
    return o.good! ? MidSocHorongMood.happy : MidSocHorongMood.sad;
  }

  String get _horongLine {
    if (_done) return '끝까지 함께 고민해 줘서 고마워!';
    final o = _o;
    if (o == null) return '이 장면을 잘 보고, 너라면 어떻게 할지 골라 줘!';
    return switch (o.good) {
      true => '좋아! 오른쪽 설명으로 까닭도 확인해 봐.',
      false => '음, 조금 아쉬워. 다른 방법도 떠올려 볼까?',
      null => '네 생각을 들려줘서 고마워!',
    };
  }

  int get _stars {
    final n = widget.spec.rounds.length;
    if (_firstGood >= n) return 3;
    if (_firstGood * 2 >= n) return 2;
    return 1;
  }

  bool _affordable(MidSocSimOption o) => !_budget || o.delta >= 0 || _meter + o.delta >= 0;

  void _choose(int i) {
    if (_chosen != null) return;
    final o = _r.options[i];
    if (!_affordable(o)) return;
    setState(() {
      _chosen = i;
      _meter += o.delta;
      if (!_budget && _meter < 0) _meter = 0;
      if (_firstTry && o.good != false) _firstGood++;
      _firstTry = false;
    });
  }

  void _rethink() {
    final o = _r.options[_chosen!];
    setState(() {
      _meter -= o.delta;
      if (!_budget && _meter < 0) _meter = 0;
      _chosen = null;
    });
  }

  void _next() {
    if (_round + 1 >= widget.spec.rounds.length) {
      setState(() => _done = true);
      widget.onFinished?.call(_stars);
      return;
    }
    setState(() {
      _round++;
      _chosen = null;
      _firstTry = true;
    });
  }

  void _retry() => setState(() {
        _round = 0;
        _chosen = null;
        _meter = widget.spec.meterStart;
        _firstGood = 0;
        _firstTry = true;
        _done = false;
      });

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return StudySplit(
      left: StudyScrollPane(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (spec.meterLabel != null) ...[
              MidSocPanel(
                key: const ValueKey('mid-soc-sim-meter'),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  '${spec.meterLabel} ${midSocComma(_meter)}${spec.meterUnit}',
                  key: const ValueKey('mid-soc-sim-meter-text'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: StudyColors.ink),
                ),
              ),
              const SizedBox(height: 10),
            ],
            // 공용 장면 무대: 상황 그림 + 상단 호롱이 말풍선(반응 대사는 그림 위에).
            KeyedSubtree(
              key: const ValueKey('mid-soc-sim-scene'),
              child: MidSocSceneStage(
                imageKey: ValueKey('mid-soc-sim-img-$_sceneSlot'),
                overlayKey: const ValueKey('mid-soc-sim-horong'),
                slotId: _sceneSlot,
                caption: _done ? '체험 완료' : '상황 ${_round + 1}',
                accent: widget.accent,
                fallback: DecoratedBox(
                  decoration: BoxDecoration(
                    color: MidSocColors.tint(widget.accent),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                mood: _horongMood,
                showBadge: false,
                lineKey: const ValueKey('mid-soc-sim-horong-line'),
                line: _horongLine,
              ),
            ),
            const SizedBox(height: 10),
            MidSocPanel(
              child: MidSocBody(_done ? '체험을 모두 마쳤어요!' : _r.situation,
                  bold: true, size: 18, key: const ValueKey('mid-soc-sim-situation')),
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
                  title: '체험 완료! 바람직한 선택 $_firstGood / ${spec.rounds.length}',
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
    final o = chosen == null ? null : r.options[chosen];
    return [
      Text('상황 ${_round + 1} / ${widget.spec.rounds.length}',
          key: const ValueKey('mid-soc-sim-progress'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: StudyColors.inkSoft)),
      const SizedBox(height: 6),
      for (var i = 0; i < r.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: MidSocButton(
            key: ValueKey('mid-soc-sim-opt-$i'),
            label: _affordable(r.options[i]) || chosen != null ? r.options[i].text : '${r.options[i].text} · 예산이 모자라요',
            leading: '①②③④⑤'[i],
            filled: false,
            accent: widget.accent,
            background: chosen == i ? MidSocColors.tint(widget.accent) : null,
            onTap: chosen == null && _affordable(r.options[i]) ? () => _choose(i) : null,
          ),
        ),
      if (o != null) ...[
        const SizedBox(height: 4),
        MidSocFeedback(
          key: ValueKey(o.good == false ? 'mid-soc-sim-rethink' : 'mid-soc-sim-good'),
          tone: o.good == false ? MidSocFeedbackTone.hint : MidSocFeedbackTone.good,
          title: switch (o.good) {
            true => '좋은 선택이에요!',
            false => '한 번 더 생각해 볼까요?',
            null => '소중한 의견이에요!',
          },
          text: o.feedback,
        ),
        const SizedBox(height: 10),
        if (o.good == false) ...[
          MidSocButton(
            key: const ValueKey('mid-soc-sim-retry-round'),
            label: '다시 골라 볼래요',
            leading: '↺',
            filled: false,
            accent: widget.accent,
            onTap: _rethink,
          ),
          const SizedBox(height: 8),
        ],
        MidSocButton(
          key: const ValueKey('mid-soc-sim-next'),
          label: _round + 1 >= widget.spec.rounds.length ? '체험 마치기' : '다음 상황',
          leading: '▶',
          accent: widget.accent,
          onTap: _next,
        ),
      ],
    ];
  }
}
