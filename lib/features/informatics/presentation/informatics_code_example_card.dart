import 'package:flutter/material.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_code_examples.dart';

/// Shows one runnable Python example. The run result starts hidden so the
/// learner predicts it first, then reveals and compares.
class InformaticsCodeExampleCard extends StatefulWidget {
  const InformaticsCodeExampleCard({super.key, required this.example});

  final InformaticsCodeExample example;

  @override
  State<InformaticsCodeExampleCard> createState() =>
      _InformaticsCodeExampleCardState();
}

class _InformaticsCodeExampleCardState
    extends State<InformaticsCodeExampleCard> {
  static const _navy = Color(0xFF1E2A44);
  static const _ink = Color(0xFF1C2433);
  static const _mono = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['Consolas', 'Courier New'],
    fontSize: 15,
    height: 1.45,
    color: Color(0xFFEFF3FA),
  );

  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.example;
    final ask = e.question.isEmpty
        ? '실행하기 전에 출력될 결과를 먼저 예상해 보세요.'
        : '${e.question} 실행하기 전에 결과를 먼저 예상해 보세요.';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9DEE8)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '실행 예제 · ${e.title}',
              style: const TextStyle(
                color: _navy,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('informatics-code-source'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(e.code, style: _mono),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              ask,
              key: const ValueKey('informatics-code-question'),
              style: const TextStyle(
                color: _ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            if (!_shown)
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  key: const ValueKey('informatics-code-reveal'),
                  style: FilledButton.styleFrom(backgroundColor: _navy),
                  onPressed: () => setState(() => _shown = true),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('실행 결과 보기'),
                ),
              )
            else ...[
              const Text(
                '실행 결과',
                style: TextStyle(
                  color: _navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                key: const ValueKey('informatics-code-output'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFC9D1DE)),
                ),
                child: SelectableText(
                  e.output,
                  style: _mono.copyWith(color: _ink),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                e.note,
                key: const ValueKey('informatics-code-note'),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('informatics-code-hide'),
                  onPressed: () => setState(() => _shown = false),
                  child: const Text('결과 가리고 다시 예상하기'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
