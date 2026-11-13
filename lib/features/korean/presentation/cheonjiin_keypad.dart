import 'package:flutter/material.dart';

import 'package:morpheusmath/features/korean/data/cheonjiin_composer.dart';

/// 천지인 키패드. ㅣㆍㅡ와 자음 여덟 칸, 지우기까지 4행 3열.
class CheonjiinKeypad extends StatelessWidget {
  const CheonjiinKeypad({
    required this.onKey,
    required this.onBackspace,
    this.enabled = true,
    super.key,
  });

  final ValueChanged<CheonjiinKey> onKey;
  final VoidCallback onBackspace;
  final bool enabled;

  static const _cells = [
    _CheonjiinCell(CheonjiinKey.i, 'ㅣ', ''),
    _CheonjiinCell(CheonjiinKey.dot, 'ㆍ', ''),
    _CheonjiinCell(CheonjiinKey.eu, 'ㅡ', ''),
    _CheonjiinCell(CheonjiinKey.g, 'ㄱ', 'ㅋ ㄲ'),
    _CheonjiinCell(CheonjiinKey.n, 'ㄴ', 'ㄹ'),
    _CheonjiinCell(CheonjiinKey.d, 'ㄷ', 'ㅌ ㄸ'),
    _CheonjiinCell(CheonjiinKey.b, 'ㅂ', 'ㅍ ㅃ'),
    _CheonjiinCell(CheonjiinKey.s, 'ㅅ', 'ㅎ ㅆ'),
    _CheonjiinCell(CheonjiinKey.j, 'ㅈ', 'ㅊ ㅉ'),
    _CheonjiinCell(CheonjiinKey.ieung, 'ㅇ', ''),
    _CheonjiinCell(CheonjiinKey.m, 'ㅁ', ''),
    _CheonjiinCell(null, '', ''),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '같은 키를 바로 다시 누르면 획이 바뀌어.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF294966), fontSize: 12),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Column(
            children: [
              for (var row = 0; row < 4; row++)
                Expanded(
                  child: Row(
                    children: [
                      for (var column = 0; column < 3; column++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: _KeyButton(
                              cell: _cells[row * 3 + column],
                              enabled: enabled,
                              onKey: onKey,
                              onBackspace: onBackspace,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CheonjiinCell {
  const _CheonjiinCell(this.key, this.title, this.hint);

  final CheonjiinKey? key;
  final String title;
  final String hint;
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.cell,
    required this.enabled,
    required this.onKey,
    required this.onBackspace,
  });

  final _CheonjiinCell cell;
  final bool enabled;
  final ValueChanged<CheonjiinKey> onKey;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final backspace = cell.key == null;
    return Material(
      color: Colors.white.withValues(alpha: enabled ? 0.96 : 0.5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey(
          backspace
              ? 'korean-vocab-cheonjiin-backspace'
              : 'korean-vocab-cheonjiin-${cell.key!.name}',
        ),
        onTap: !enabled
            ? null
            : () {
                final key = cell.key;
                if (key == null) {
                  onBackspace();
                } else {
                  onKey(key);
                }
              },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (backspace)
              const Icon(Icons.backspace_outlined, color: Color(0xFF12345B))
            else
              Text(
                cell.title,
                style: const TextStyle(
                  color: Color(0xFF12345B),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            if (cell.hint.isNotEmpty)
              Text(
                cell.hint,
                style: const TextStyle(
                  color: Color(0xFF119B87),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
