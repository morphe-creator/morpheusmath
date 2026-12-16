/// ② 연표 순서 맞추기 (재사용 표준 모듈 — 초5·초6 한국사·근현대사에서도 그대로 쓴다).
///
/// 카드 3~4장을 오래된 것부터 차례대로 눌러 연표 칸에 놓는다.
/// - 놓은 카드를 다시 누르면 빠진다. 다 놓으면 「확인」.
/// - 틀리면 제자리에 놓인 카드 수와 도움말을 알려 주고, 고쳐 놓게 한다(감점 없음, 별에만 반영).
/// - 맞히면 카드마다 때(예: 1796년)가 나타난다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_common.dart';

/// 놓은 순서가 바른지와 제자리 개수.
({bool ok, int inPlace}) elemSocTimelineCheck(ElemSocTimelineRound round, List<String> placed) {
  var inPlace = 0;
  for (var i = 0; i < round.cards.length && i < placed.length; i++) {
    if (round.cards[i].id == placed[i]) inPlace++;
  }
  return (ok: inPlace == round.cards.length && placed.length == round.cards.length, inPlace: inPlace);
}

class ElemSocTimelineBoard extends StatefulWidget {
  const ElemSocTimelineBoard({super.key, required this.spec, required this.accent, this.onFinished, this.onExit, this.onSpeak});

  final ElemSocTimelineSpec spec;
  final int accent;
  final ElemSocFinished? onFinished;
  final VoidCallback? onExit;
  final ElemSocSpeak? onSpeak;

  @override
  State<ElemSocTimelineBoard> createState() => _ElemSocTimelineBoardState();
}

class _ElemSocTimelineBoardState extends State<ElemSocTimelineBoard> {

  void _say(String text, {bool narrator = false}) =>
      widget.onSpeak?.call(text, narrator: narrator);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say('${widget.spec.intro} ${_r.prompt}');
    });
  }

  var _round = 0;
  final _placed = <String>[];
  var _mistakes = 0;

  /// null = 아직 확인 전, false = 틀림, true = 맞음.
  bool? _checked;
  var _inPlace = 0;
  var _done = false;

  ElemSocTimelineRound get _r => widget.spec.rounds[_round];

  ElemSocTimelineCard _card(String id) => _r.cards.firstWhere((c) => c.id == id);

  void _place(String id) {
    if (_checked == true || _placed.contains(id)) return;
    setState(() {
      _placed.add(id);
      _checked = null;
    });
  }

  void _remove(String id) {
    if (_checked == true) return;
    setState(() {
      _placed.remove(id);
      _checked = null;
    });
  }

  void _check() {
    final res = elemSocTimelineCheck(_r, _placed);
    setState(() {
      _checked = res.ok;
      _inPlace = res.inPlace;
      if (!res.ok) _mistakes++;
    });
    if (res.ok) {
      _say(_r.feedback, narrator: true);
    } else {
      _say('${_r.cards.length}장 가운데 $_inPlace장이 제자리에 있어요. ${_r.hint}', narrator: true);
    }
  }

  void _next() {
    if (_round + 1 >= widget.spec.rounds.length) {
      setState(() => _done = true);
      widget.onFinished?.call(elemSocStarsForMistakes(_mistakes));
      _say('연표 완성! 모든 순서를 맞혔어요. ${widget.spec.wrapUp}', narrator: true);
      return;
    }
    setState(() {
      _round++;
      _placed.clear();
      _checked = null;
    });
    _say(_r.prompt);
  }

  void _retry() {
    setState(() {
      _round = 0;
      _placed.clear();
      _mistakes = 0;
      _checked = null;
      _done = false;
    });
    _say('${widget.spec.intro} ${_r.prompt}');
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return StudySplit(
      left: ElemSocActBackdrop(
        slotId: spec.slotId,
        accent: widget.accent,
        child: StudyTextPane.left(child: StudyScrollPane(child: _strip())),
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
                  title: '연표 완성! 모든 순서를 맞혔어요',
                  message: spec.wrapUp,
                  stars: elemSocStarsForMistakes(_mistakes),
                  accent: widget.accent,
                  onRetry: _retry,
                  onDone: widget.onExit ?? () => Navigator.of(context).maybePop(),
                )
              else
                ..._controls(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _controls() {
    final r = _r;
    final pool = [for (final id in r.shuffled) if (!_placed.contains(id)) _card(id)];
    return [
      Text('연표 ${_round + 1} / ${widget.spec.rounds.length}',
          key: const ValueKey('elem-soc-tl-progress'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: StudyColors.inkSoft)),
      const SizedBox(height: 6),
      ElemSocPanel(child: ElemSocBody(r.prompt, bold: true, size: 19, key: const ValueKey('elem-soc-tl-prompt'))),
      const SizedBox(height: 10),
      for (final c in pool)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ElemSocButton(
            key: ValueKey('elem-soc-tl-card-${c.id}'),
            label: c.text,
            leading: c.emoji,
            filled: false,
            accent: widget.accent,
            onTap: () => _place(c.id),
          ),
        ),
      if (_checked == false)
        ElemSocFeedback(
          key: const ValueKey('elem-soc-tl-hint'),
          tone: ElemSocFeedbackTone.hint,
          title: '${r.cards.length}장 가운데 $_inPlace장이 제자리에 있어요',
          text: r.hint,
        ),
      if (_checked == true)
        ElemSocFeedback(key: const ValueKey('elem-soc-tl-good'), tone: ElemSocFeedbackTone.good, text: r.feedback),
      const SizedBox(height: 10),
      if (_checked == true)
        ElemSocButton(
          key: const ValueKey('elem-soc-tl-next'),
          label: _round + 1 >= widget.spec.rounds.length ? '연표 마치기' : '다음 연표',
          leading: '▶',
          accent: widget.accent,
          onTap: _next,
        )
      else
        Row(
          children: [
            Expanded(
              child: ElemSocButton(
                key: const ValueKey('elem-soc-tl-reset'),
                label: '다시 놓기',
                leading: '↺',
                filled: false,
                accent: widget.accent,
                onTap: _placed.isEmpty ? null : () => setState(() {
                      _placed.clear();
                      _checked = null;
                    }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElemSocButton(
                key: const ValueKey('elem-soc-tl-check'),
                label: '확인',
                leading: '✓',
                accent: widget.accent,
                onTap: _placed.length == r.cards.length && _checked == null ? _check : null,
              ),
            ),
          ],
        ),
    ];
  }

  Widget _strip() {
    final r = _r;
    final solved = _checked == true;
    return Column(
      key: const ValueKey('elem-soc-tl-strip'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ElemSocBody('오래된 일 ▼', bold: true, size: 15),
        const SizedBox(height: 6),
        for (var i = 0; i < r.cards.length; i++) ...[
          _slot(i, i < _placed.length ? _card(_placed[i]) : null, solved),
          const SizedBox(height: 6),
        ],
        const ElemSocBody('▼ 최근 일', bold: true, size: 15),
      ],
    );
  }

  Widget _slot(int i, ElemSocTimelineCard? c, bool solved) {
    final good = solved || (_checked == false && c != null && _r.cards[i].id == c.id);
    final bg = c == null ? Colors.white.withValues(alpha: 0.85) : (good ? ElemSocColors.goodBg : Colors.white);
    final ink = good ? ElemSocColors.goodInk : StudyColors.ink;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey('elem-soc-tl-slot-$i'),
        borderRadius: BorderRadius.circular(14),
        onTap: c == null ? null : () => _remove(c.id),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c == null ? StudyColors.inkSoft : (good ? ElemSocColors.goodInk : StudyColors.line), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: ElemSocColors.fill(widget.accent), shape: BoxShape.circle),
                child: Text('${i + 1}', style: TextStyle(color: ElemSocColors.onFill(widget.accent), fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: c == null
                    ? const Text('여기에 놓아요', style: TextStyle(fontSize: 15, color: StudyColors.inkSoft, fontWeight: FontWeight.w700))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${c.emoji} ${c.text}', style: TextStyle(fontSize: 16, color: ink, fontWeight: FontWeight.w800)),
                          if (solved)
                            Text(c.when,
                                key: ValueKey('elem-soc-tl-when-${c.id}'),
                                style: const TextStyle(fontSize: 14, color: ElemSocColors.goodInk, fontWeight: FontWeight.w900)),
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
