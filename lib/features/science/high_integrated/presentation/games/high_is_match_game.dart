/// 짝 맞추기 게임: 왼쪽 카드 → 오른쪽 카드를 차례로 눌러 짝을 잇는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_flow.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntSciMatchGameView extends StatefulWidget {
  const HighIntSciMatchGameView({super.key, required this.game, required this.accent, required this.onDone});

  final HighIntSciMatchGame game;
  final int accent;
  final ValueChanged<int> onDone;

  @override
  State<HighIntSciMatchGameView> createState() => _HighIntSciMatchGameViewState();
}

class _HighIntSciMatchGameViewState extends State<HighIntSciMatchGameView> {
  late final List<String> _rights = highIntSciShuffle([for (final p in widget.game.pairs) p.$2], widget.game.id);
  final Set<int> _done = {};
  int? _left;
  int _mistakes = 0;
  String? _msg;
  bool _ok = false;

  void _tapRight(int r) {
    final l = _left;
    if (l == null) {
      setState(() {
        _msg = '왼쪽 카드를 먼저 골라요.';
        _ok = false;
      });
      return;
    }
    if (widget.game.pairs[l].$2 == _rights[r]) {
      setState(() {
        _done.add(l);
        _left = null;
        _msg = '짝을 찾았어요!';
        _ok = true;
      });
      if (_done.length == widget.game.pairs.length) {
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (mounted) widget.onDone(_mistakes);
        });
      }
    } else {
      setState(() {
        _mistakes++;
        _msg = '그 짝이 아니에요. 다시 골라 봐요.';
        _ok = false;
      });
    }
  }

  bool _rightDone(int r) => _done.any((l) => widget.game.pairs[l].$2 == _rights[r]);

  @override
  Widget build(BuildContext context) {
    final pairs = widget.game.pairs;
    return StudyTextPane.right(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _msg ?? '왼쪽 카드를 고르고, 짝이 되는 오른쪽 카드를 눌러요.',
              key: const ValueKey('high-is-match-msg'),
              style: TextStyle(
                color: _msg == null ? StudyColors.inkSoft : (_ok ? HighIntSciColors.good : HighIntSciColors.bad),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(children: [
                    for (var l = 0; l < pairs.length; l++) ...[
                      if (l > 0) const SizedBox(height: 6),
                      _Card(
                        key: ValueKey('high-is-match-left-$l'),
                        text: pairs[l].$1,
                        accent: widget.accent,
                        selected: _left == l,
                        done: _done.contains(l),
                        onTap: _done.contains(l) ? null : () => setState(() => _left = l),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(children: [
                    for (var r = 0; r < _rights.length; r++) ...[
                      if (r > 0) const SizedBox(height: 6),
                      _Card(
                        key: ValueKey('high-is-match-right-$r'),
                        text: _rights[r],
                        accent: widget.accent,
                        selected: false,
                        done: _rightDone(r),
                        onTap: _rightDone(r) ? null : () => _tapRight(r),
                      ),
                    ],
                  ]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.text, required this.accent, required this.selected, required this.done, this.onTap});

  final String text;
  final int accent;
  final bool selected;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = done ? HighIntSciColors.goodTint : (selected ? HighIntSciColors.tint(accent) : Colors.white);
    final border = done ? HighIntSciColors.good : (selected ? HighIntSciColors.fill(accent) : HighIntSciColors.soft(accent));
    return Semantics(
      button: true,
      selected: selected,
      label: text,
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: selected ? 2.4 : 1.5)),
            child: Row(children: [
              if (done) ...[const Icon(Icons.check_rounded, size: 18, color: HighIntSciColors.good), const SizedBox(width: 4)],
              Expanded(child: Text(text, style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w800, height: 1.3))),
            ]),
          ),
        ),
      ),
    );
  }
}
