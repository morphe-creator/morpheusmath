/// 순서 맞추기 게임: 섞인 카드 중 다음 순서를 차례로 눌러 줄을 세운다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_flow.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntSciOrderGameView extends StatefulWidget {
  const HighIntSciOrderGameView({super.key, required this.game, required this.accent, required this.onDone});

  final HighIntSciOrderGame game;
  final int accent;
  final ValueChanged<int> onDone;

  @override
  State<HighIntSciOrderGameView> createState() => _HighIntSciOrderGameViewState();
}

class _HighIntSciOrderGameViewState extends State<HighIntSciOrderGameView> {
  late final List<String> _pool = highIntSciShuffle(widget.game.items, widget.game.id);
  final List<String> _line = [];
  int _mistakes = 0;
  String? _msg;
  bool _ok = false;

  void _tap(String s) {
    final want = widget.game.items[_line.length];
    if (s == want) {
      setState(() {
        _line.add(s);
        _msg = _line.length == widget.game.items.length ? '완성! 순서를 모두 맞췄어요.' : '좋아요! 다음은?';
        _ok = true;
      });
      if (_line.length == widget.game.items.length) {
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (mounted) widget.onDone(_mistakes);
        });
      }
    } else {
      setState(() {
        _mistakes++;
        _msg = widget.game.hint.isEmpty ? '그 카드는 아직이에요.' : '그 카드는 아직이에요. 힌트: ${widget.game.hint}';
        _ok = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.game.items;
    return StudyTextPane.right(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: const ValueKey('high-is-order-line'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HighIntSciColors.soft(widget.accent), width: 1.5),
              ),
              child: Wrap(
                spacing: 4,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const Icon(Icons.arrow_forward_rounded, size: 18, color: StudyColors.inkSoft),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: i < _line.length ? HighIntSciColors.goodTint : const Color(0xFFF4F1EA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(i < _line.length ? _line[i] : '${i + 1}',
                          style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _msg ?? '첫 번째부터 차례로 카드를 눌러요.',
              key: const ValueKey('high-is-order-msg'),
              style: TextStyle(
                color: _msg == null ? StudyColors.inkSoft : (_ok ? HighIntSciColors.good : HighIntSciColors.bad),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var k = 0; k < _pool.length; k++)
                  if (!_line.contains(_pool[k]))
                    HighIntSciButton(
                      key: ValueKey('high-is-order-card-$k'),
                      label: _pool[k],
                      accent: widget.accent,
                      filled: false,
                      fontSize: 15,
                      shrink: true,
                      onTap: () => _tap(_pool[k]),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
