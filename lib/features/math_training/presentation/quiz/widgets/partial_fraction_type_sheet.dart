import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/partial_fraction_practice.dart';

Future<List<String>?> showPartialFractionTypeSheet(BuildContext context) {
  // 유형 선택은 하단 시트가 아니라 팝업으로 연다.
  // 유형이 늘어나도 화면 아래에서 밀려 올라오며 overflow가 발생하지 않도록
  // 팝업 내부만 스크롤하게 한다.
  return showDialog<List<String>>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const _PartialFractionTypeSheet(),
  );
}

class _PartialFractionTypeSheet extends StatefulWidget {
  const _PartialFractionTypeSheet();

  @override
  State<_PartialFractionTypeSheet> createState() =>
      _PartialFractionTypeSheetState();
}

class _PartialFractionTypeSheetState extends State<_PartialFractionTypeSheet> {
  late final Set<String> _selected = {
    for (final type in PartialFractionPractice.types) type.id,
  };

  bool get _isFull =>
      _selected.length == PartialFractionPractice.types.length;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: const Color(0xFF1A3A4A),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: size.height * 0.82,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            const Text(
              '부분분수 연산 범위 선택',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              '전체 테스트로 시작하는 것을 원칙으로 합니다. 일부 유형만 연습하면 전체 테스트에서 A 또는 S 등급을 받은 뒤에야 다음 길이가 열립니다.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() {
                    _selected
                      ..clear()
                      ..addAll(
                        PartialFractionPractice.types.map((type) => type.id),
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
            for (final type in PartialFractionPractice.types)
              CheckboxListTile(
                key: ValueKey('partial-fraction-${type.id}'),
                value: _selected.contains(type.id),
                onChanged: (checked) => setState(() {
                  if (checked == true) {
                    _selected.add(type.id);
                  } else {
                    _selected.remove(type.id);
                  }
                }),
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFF64D8CB),
                checkColor: const Color(0xFF12333E),
                title: Text(
                  type.labelKo,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              key: const ValueKey('partial-fraction-start'),
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.pop(context, _selected.toList()),
              icon: const Icon(Icons.play_arrow),
              label: Text(_isFull ? '전체 테스트 시작' : '선택한 유형 시작'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF64D8CB),
                foregroundColor: const Color(0xFF12333E),
              ),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
