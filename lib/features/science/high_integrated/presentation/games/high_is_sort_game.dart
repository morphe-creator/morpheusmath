/// 분류 게임: 카드 한 장씩 알맞은 상자 단추를 누른다. 틀리면 카드가 남고 실수 +1.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_flow.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntSciSortGameView extends StatefulWidget {
  const HighIntSciSortGameView({super.key, required this.game, required this.accent, required this.onDone});

  final HighIntSciSortGame game;
  final int accent;
  final ValueChanged<int> onDone;

  @override
  State<HighIntSciSortGameView> createState() => _HighIntSciSortGameViewState();
}

class _HighIntSciSortGameViewState extends State<HighIntSciSortGameView> {
  late final List<HighIntSciSortItem> _deck = highIntSciShuffle(widget.game.items, widget.game.id);
  int _k = 0;
  int _mistakes = 0;
  String? _msg;
  bool _ok = false;
  late final List<List<String>> _placed = [for (final _ in widget.game.bins) <String>[]];

  void _drop(int bin) {
    final item = _deck[_k];
    if (item.bin == bin) {
      setState(() {
        _placed[bin].add(item.text);
        _msg = '좋아요! 「${item.text}」 → ${widget.game.bins[bin]}';
        _ok = true;
        _k++;
      });
      if (_k >= _deck.length) {
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (mounted) widget.onDone(_mistakes);
        });
      }
    } else {
      setState(() {
        _mistakes++;
        _msg = '다시 생각해 봐요. 「${item.text}」은(는) 그 상자가 아니에요.';
        _ok = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _k >= _deck.length;
    return StudyTextPane.right(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    key: const ValueKey('high-is-sort-card'),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: HighIntSciColors.fill(widget.accent), width: 2),
                    ),
                    child: Text(
                      done ? '모두 분류했어요!' : _deck[_k].text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: StudyColors.ink, fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                HighIntSciChip(text: '${_k.clamp(0, _deck.length)} / ${_deck.length}', accent: widget.accent),
              ],
            ),
            if (_msg != null) ...[
              const SizedBox(height: 6),
              Text(_msg!,
                  key: const ValueKey('high-is-sort-msg'),
                  style: TextStyle(color: _ok ? HighIntSciColors.good : HighIntSciColors.bad, fontSize: 15, fontWeight: FontWeight.w800)),
            ],
            const SizedBox(height: 10),
            LayoutBuilder(builder: (context, c) {
              final n = widget.game.bins.length;
              final w = (c.maxWidth - 10 * (n - 1)) / n;
              final asRow = w >= 150;
              final boxes = [
                for (var b = 0; b < n; b++)
                  _BinBox(
                    key: ValueKey('high-is-sort-bin-$b'),
                    label: widget.game.bins[b],
                    items: _placed[b],
                    accent: widget.accent,
                    onTap: done ? null : () => _drop(b),
                  ),
              ];
              if (asRow) {
                return IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var b = 0; b < n; b++) ...[if (b > 0) const SizedBox(width: 10), Expanded(child: boxes[b])],
                  ]),
                );
              }
              return Column(children: [for (var b = 0; b < n; b++) ...[if (b > 0) const SizedBox(height: 8), boxes[b]]]);
            }),
          ],
        ),
      ),
    );
  }
}

class _BinBox extends StatelessWidget {
  const _BinBox({super.key, required this.label, required this.items, required this.accent, this.onTap});

  final String label;
  final List<String> items;
  final int accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label 상자',
      child: Material(
        color: HighIntSciColors.tint(accent),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 84),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HighIntSciColors.soft(accent), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Icon(Icons.inbox_rounded, size: 20, color: StudyColors.ink),
                  const SizedBox(width: 6),
                  Expanded(child: Text(label, style: const TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w900))),
                ]),
                const SizedBox(height: 6),
                Wrap(spacing: 4, runSpacing: 4, children: [
                  for (final t in items)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: Text(t, style: const TextStyle(color: StudyColors.ink, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
