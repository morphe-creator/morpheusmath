import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

class QuestionComplaintDialog extends StatefulWidget {
  const QuestionComplaintDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const QuestionComplaintDialog(),
    );
  }

  @override
  State<QuestionComplaintDialog> createState() =>
      _QuestionComplaintDialogState();
}

class _QuestionComplaintDialogState extends State<QuestionComplaintDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _controller.text.trim().isNotEmpty;
    return CosmicDialogShell(
      title: '문제 이의제기',
      accentColor: Colors.orangeAccent,
      maxWidth: 440,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '정답이나 해설이 잘못되었다고 생각하는 이유를 100자 이내로 적어 주세요.\nAI가 지문과 문제를 다시 확인합니다.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLength: 100,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: '예: ②도 지문의 두 번째 문장과 일치하므로 복수 정답처럼 보입니다.',
              border: OutlineInputBorder(),
              filled: true,
              counterText: '',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_controller.text.runes.length}/100',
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
        FilledButton.icon(
          onPressed: canSubmit
              ? () => Navigator.pop(context, _controller.text.trim())
              : null,
          icon: const Icon(Icons.search, size: 17),
          label: const Text('AI 판정 요청'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            foregroundColor: Colors.black87,
          ),
        ),
      ],
    );
  }
}
