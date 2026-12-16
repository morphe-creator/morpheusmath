/// ④ 짧은 선택형 체험 (재사용 표준 모듈).
///
/// 3~4라운드 상황극: 용돈 예산 짜기(필요 vs 욕구), 우리 동네 주민 투표, 가족 역할 나누기 등.
/// - 고르면 바로 친근한 안내(피드백)를 보여 준다. 「다시 생각해 볼」 선택이면 다시 고를 수 있다.
/// - 정답이 없는 의견(투표)은 [ElemSocSimOption.good]이 null이며 모두 존중한다.
/// - 계기판(남은 용돈·참여 점수)이 선택에 따라 바뀐다. 용돈이 모자라는 선택은 누를 수 없다.
/// - 별: 처음 고른 답이 바람직했던 라운드 수로 정한다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_common.dart';

class ElemSocChoiceSimBoard extends StatefulWidget {
  const ElemSocChoiceSimBoard({super.key, required this.spec, required this.accent, this.onFinished, this.onExit, this.onSpeak});

  final ElemSocChoiceSimSpec spec;
  final int accent;
  final ElemSocFinished? onFinished;
  final VoidCallback? onExit;
  final ElemSocSpeak? onSpeak;

  @override
  State<ElemSocChoiceSimBoard> createState() => _ElemSocChoiceSimBoardState();
}

class _ElemSocChoiceSimBoardState extends State<ElemSocChoiceSimBoard> {

  void _say(String text, {bool narrator = false}) =>
      widget.onSpeak?.call(text, narrator: narrator);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say('${widget.spec.intro} ${_r.situation}');
    });
  }

  var _round = 0;
  int? _chosen;
  late int _meter = widget.spec.meterStart;
  var _firstGood = 0;
  var _firstTry = true;
  var _done = false;

  ElemSocSimRound get _r => widget.spec.rounds[_round];
  bool get _budget => widget.spec.meterStart > 0;

  int get _stars {
    final n = widget.spec.rounds.length;
    if (_firstGood >= n) return 3;
    if (_firstGood * 2 >= n) return 2;
    return 1;
  }

  bool _affordable(ElemSocSimOption o) => !_budget || o.delta >= 0 || _meter + o.delta >= 0;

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
    final title = switch (o.good) {
      true => '좋은 선택이에요!',
      false => '한 번 더 생각해 볼까요?',
      null => '소중한 의견이에요!',
    };
    _say('$title ${o.feedback}', narrator: true);
  }

  void _rethink() {
    final o = _r.options[_chosen!];
    setState(() {
      _meter -= o.delta;
      if (!_budget && _meter < 0) _meter = 0;
      _chosen = null;
    });
    _say(_r.situation);
  }

  void _next() {
    if (_round + 1 >= widget.spec.rounds.length) {
      setState(() => _done = true);
      widget.onFinished?.call(_stars);
      _say('체험을 모두 마쳤어요! ${widget.spec.wrapUp}', narrator: true);
      return;
    }
    setState(() {
      _round++;
      _chosen = null;
      _firstTry = true;
    });
    _say(_r.situation);
  }

  void _retry() {
    setState(() {
      _round = 0;
      _chosen = null;
      _meter = widget.spec.meterStart;
      _firstGood = 0;
      _firstTry = true;
      _done = false;
    });
    _say('${widget.spec.intro} ${_r.situation}');
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return StudySplit(
      left: ElemSocActBackdrop(
        slotId: spec.slotId,
        accent: widget.accent,
        child: StudyTextPane.left(
          child: StudyScrollPane(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (spec.meterLabel != null)
                  ElemSocPanel(
                    key: const ValueKey('elem-soc-sim-meter'),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      '${spec.meterLabel} ${elemSocComma(_meter)}${spec.meterUnit}',
                      key: const ValueKey('elem-soc-sim-meter-text'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: StudyColors.ink),
                    ),
                  ),
                const SizedBox(height: 10),
                ElemSocPanel(
                  key: const ValueKey('elem-soc-sim-scene'),
                  child: Column(
                    children: [
                      Text(_done ? '🎉' : _r.emoji, style: const TextStyle(fontSize: 52)),
                      const SizedBox(height: 6),
                      ElemSocBody(_done ? '체험을 모두 마쳤어요!' : _r.situation,
                          bold: true, key: const ValueKey('elem-soc-sim-situation')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      right: StudyTextPane.right(
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElemSocMission(title: spec.title, text: spec.intro, accent: widget.accent),
              const SizedBox(height: 10),
              if (_done)
                ElemSocResultPanel(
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
          key: const ValueKey('elem-soc-sim-progress'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: StudyColors.inkSoft)),
      const SizedBox(height: 6),
      for (var i = 0; i < r.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ElemSocButton(
            key: ValueKey('elem-soc-sim-opt-$i'),
            label: _affordable(r.options[i]) || chosen != null ? r.options[i].text : '${r.options[i].text} · 용돈이 모자라요',
            leading: '${i + 1}',
            filled: false,
            accent: widget.accent,
            background: chosen == i ? ElemSocColors.tint(widget.accent) : null,
            onTap: chosen == null && _affordable(r.options[i]) ? () => _choose(i) : null,
          ),
        ),
      if (o != null) ...[
        const SizedBox(height: 4),
        ElemSocFeedback(
          key: ValueKey(o.good == false ? 'elem-soc-sim-rethink' : 'elem-soc-sim-good'),
          tone: o.good == false ? ElemSocFeedbackTone.hint : ElemSocFeedbackTone.good,
          title: switch (o.good) {
            true => '좋은 선택이에요!',
            false => '한 번 더 생각해 볼까요?',
            null => '소중한 의견이에요!',
          },
          text: o.feedback,
        ),
        const SizedBox(height: 10),
        if (o.good == false) ...[
          ElemSocButton(
            key: const ValueKey('elem-soc-sim-retry-round'),
            label: '다시 골라 볼래요',
            leading: '↺',
            filled: false,
            accent: widget.accent,
            onTap: _rethink,
          ),
          const SizedBox(height: 8),
        ],
        ElemSocButton(
          key: const ValueKey('elem-soc-sim-next'),
          label: _round + 1 >= widget.spec.rounds.length ? '체험 마치기' : '다음 상황',
          leading: '▶',
          accent: widget.accent,
          onTap: _next,
        ),
      ],
    ];
  }
}
