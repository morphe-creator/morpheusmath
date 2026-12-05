/// 예상 먼저 질문: 설명보다 먼저 학생이 고른다.
///
/// 틀린 보기는 잠기고 그 보기에 맞는 호롱이 반응이 나온다. 맞히면 [onSolved]가 불리고
/// 그때부터 설명으로 넘어갈 수 있다(넘어가는 일은 부르는 쪽이 정한다).
library;

import 'package:flutter/material.dart';

import 'causal_specs.dart';
import 'causal_style.dart';

/// 보기 단추 묶음(상태는 밖에서 관리). 재생기와 단독 카드가 같이 쓴다.
class CausalPredictChoices extends StatelessWidget {
  const CausalPredictChoices({
    super.key,
    required this.spec,
    required this.wrong,
    required this.solved,
    required this.onPick,
    this.accent = const Color(0xFFE0703A),
  });

  final CausalPredictSpec spec;
  final Set<int> wrong;
  final bool solved;
  final ValueChanged<int> onPick;
  final Color accent;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < spec.choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _ChoiceButton(
                key: ValueKey('causal-choice-$i'),
                mark: '①②③④⑤'[i],
                label: spec.choices[i],
                state: solved && i == spec.answer
                    ? _Ch.right
                    : (wrong.contains(i) ? _Ch.wrong : (solved ? _Ch.muted : _Ch.open)),
                accent: accent,
                onTap: (solved || wrong.contains(i)) ? null : () => onPick(i),
              ),
            ),
        ],
      );
}

enum _Ch { open, wrong, right, muted }

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({super.key, required this.mark, required this.label, required this.state, required this.accent, this.onTap});

  final String mark;
  final String label;
  final _Ch state;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, ink) = switch (state) {
      _Ch.open => (Colors.white, accent, CausalColors.ink),
      _Ch.wrong => (CausalColors.wrongBg, const Color(0xFFE3A496), CausalColors.inkSoft),
      _Ch.right => (CausalColors.tint(CausalColors.result, .2), CausalColors.result, CausalColors.ink),
      _Ch.muted => (Colors.white, CausalColors.line, CausalColors.inkSoft),
    };
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: 2)),
          child: Row(children: [
            Text(state == _Ch.right ? '✓' : (state == _Ch.wrong ? '✕' : mark),
                style: causalText(16, weight: FontWeight.w900, color: state == _Ch.wrong ? const Color(0xFFC0553F) : border)),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: causalText(15, weight: FontWeight.w800, color: ink))),
          ]),
        ),
      ),
    );
  }
}

/// 단독으로 쓰는 예상 먼저 카드(질문 + 보기 + 반응 한 줄). 재생기 밖 화면에서 쓴다.
class CausalPredictCard extends StatefulWidget {
  const CausalPredictCard({super.key, required this.spec, this.onSolved, this.accent = const Color(0xFFE0703A)});

  final CausalPredictSpec spec;
  final VoidCallback? onSolved;
  final Color accent;

  @override
  State<CausalPredictCard> createState() => _CausalPredictCardState();
}

class _CausalPredictCardState extends State<CausalPredictCard> {
  final Set<int> _wrong = {};
  bool _solved = false;
  int? _last;

  @override
  Widget build(BuildContext context) {
    final s = widget.spec;
    final reaction = _solved ? s.right : (_last != null ? s.reactions[_last!] : null);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Text(s.ask, key: const ValueKey('causal-predict-ask'), style: causalText(16, weight: FontWeight.w900)),
      const SizedBox(height: 8),
      CausalPredictChoices(
        spec: s,
        wrong: _wrong,
        solved: _solved,
        accent: widget.accent,
        onPick: (i) => setState(() {
          _last = i;
          if (i == s.answer) {
            _solved = true;
            widget.onSolved?.call();
          } else {
            _wrong.add(i);
          }
        }),
      ),
      if (reaction != null && reaction.isNotEmpty)
        Text(reaction, key: const ValueKey('causal-predict-reaction'), style: causalText(14.5)),
    ]);
  }
}
