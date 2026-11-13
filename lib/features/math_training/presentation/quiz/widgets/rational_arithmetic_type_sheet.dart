import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/rational_arithmetic_practice.dart';

Future<List<String>?> showRationalArithmeticTypeSheet(BuildContext context) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A3A4A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _RationalArithmeticTypeSheet(),
  );
}

class _RationalArithmeticTypeSheet extends StatefulWidget {
  const _RationalArithmeticTypeSheet();

  @override
  State<_RationalArithmeticTypeSheet> createState() =>
      _RationalArithmeticTypeSheetState();
}

class _RationalArithmeticTypeSheetState
    extends State<_RationalArithmeticTypeSheet> {
  late final Set<String> _selected = {
    for (final type in RationalArithmeticPractice.types) type.id,
  };

  bool get _isFull =>
      _selected.length == RationalArithmeticPractice.types.length;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '유리식 곱셈·나눗셈 연산 범위',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              '유형별 연습은 개념을 익히는 단계입니다. 통합 테스트를 통과해야 다음 학습으로 진입할 수 있습니다.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() {
                    _selected
                      ..clear()
                      ..addAll(
                        RationalArithmeticPractice.types.map((type) => type.id),
                      );
                  }),
                  child: const Text('전체 선택'),
                ),
                TextButton(
                  onPressed: () => setState(_selected.clear),
                  child: const Text('선택 해제'),
                ),
              ],
            ),
            const Divider(color: Colors.white24, height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 2,
                crossAxisSpacing: 8,
                childAspectRatio: 4.8,
              ),
              itemCount: RationalArithmeticPractice.types.length,
              itemBuilder: (context, index) {
                final type = RationalArithmeticPractice.types[index];
                final checked = _selected.contains(type.id);
                return InkWell(
                  key: ValueKey('rational-arithmetic-${type.id}'),
                  onTap: () => setState(() {
                    if (checked) {
                      _selected.remove(type.id);
                    } else {
                      _selected.add(type.id);
                    }
                  }),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      Checkbox(
                        value: checked,
                        onChanged: (value) => setState(() {
                          if (value == true) {
                            _selected.add(type.id);
                          } else {
                            _selected.remove(type.id);
                          }
                        }),
                        activeColor: const Color(0xFF64D8CB),
                        checkColor: const Color(0xFF12333E),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      Expanded(
                        child: Text(
                          type.labelKo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              key: const ValueKey('rational-arithmetic-start'),
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.pop(context, _selected.toList()),
              icon: const Icon(Icons.play_arrow),
              label: Text(_isFull ? '통합 테스트 시작' : '선택한 유형 시작'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF64D8CB),
                foregroundColor: const Color(0xFF12333E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
