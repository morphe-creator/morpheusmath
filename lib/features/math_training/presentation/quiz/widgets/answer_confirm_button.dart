import 'package:flutter/material.dart';

/// 통일된 파란색 정답 확인 버튼
/// 키패드, 필기, 시각적 문제(분수 색칠 등)에서 공통으로 사용
class AnswerConfirmButton extends StatelessWidget {
  const AnswerConfirmButton({
    super.key,
    this.onPressed,
    this.enabled = true,
    this.label = '정답 확인',
    this.compact = false,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF4FC3F7),
        foregroundColor: Colors.black87,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 20,
          vertical: compact ? 8 : 10,
        ),
        minimumSize: Size(0, compact ? 36 : 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: compact ? 13 : 15,
        ),
      ),
    );
  }
}
