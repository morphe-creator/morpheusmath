import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';

/// 문법 문제 이의 제기 — 올바른 보기 + 사유 입력.
class GrammarComplainDialog extends StatefulWidget {
  const GrammarComplainDialog({
    super.key,
    required this.options,
    this.initialClaimedIndex,
  });

  final List<String> options;
  final int? initialClaimedIndex;

  static Future<({String claimedOption, String reason})?> show(
    BuildContext context, {
    required List<String> options,
    int? initialClaimedIndex,
  }) {
    return showDialog<({String claimedOption, String reason})>(
      context: context,
      builder: (_) => GrammarComplainDialog(
        options: options,
        initialClaimedIndex: initialClaimedIndex,
      ),
    );
  }

  @override
  State<GrammarComplainDialog> createState() => _GrammarComplainDialogState();
}

class _GrammarComplainDialogState extends State<GrammarComplainDialog> {
  late int? _claimedIndex = widget.initialClaimedIndex;
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _claimedIndex != null && _reasonController.text.trim().length >= 4;

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    return CosmicDialogShell(
      title: '문법 문제 이의 제기',
      accentColor: Colors.orangeAccent,
      maxWidth: 440,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '정답·해설에 납득하기 어려운 경우, 올바르다고 생각하는 보기와 이유를 적어 주세요. AI가 검토합니다.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 14),
          const Text(
            '올바른 보기 (①~⑤)',
            style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(options.length, (i) {
              final selected = _claimedIndex == i;
              return ChoiceChip(
                label: Text(options[i]),
                selected: selected,
                onSelected: (_) => setState(() => _claimedIndex = i),
                selectedColor: Colors.orangeAccent.withValues(alpha: 0.35),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          const Text(
            '이유',
            style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _reasonController,
            maxLength: 100,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: '예: ③ 밑줄은 관계대명사 that이 맞고, ②가 시제 오류입니다.',
              border: OutlineInputBorder(),
              filled: true,
              counterText: '',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_reasonController.text.runes.length}/100',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: _canSubmit
              ? () {
                  final idx = _claimedIndex!;
                  final opt = idx < options.length ? options[idx] : GrammarQuizUtils.markers[idx];
                  Navigator.pop(
                    context,
                    (claimedOption: opt, reason: _reasonController.text.trim()),
                  );
                }
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            foregroundColor: Colors.black87,
          ),
          child: const Text('AI 검토 요청'),
        ),
      ],
    );
  }
}
