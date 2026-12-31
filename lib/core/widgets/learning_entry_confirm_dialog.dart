import 'package:flutter/material.dart';

/// 별을 쓰는 학습에 들어가기 전 제목과 비용을 확인하는 작은 공통 창.
abstract final class LearningEntryConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required int blueCost,
  }) async {
    if (blueCost <= 0) return true;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        key: const ValueKey('learning-entry-dialog'),
        backgroundColor: const Color(0xFFFFFBF2),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFD8CDBD)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
            child: SingleChildScrollView(child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '학습 진입',
                  style: TextStyle(
                    color: Color(0xFF7A3824),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  key: const ValueKey('learning-entry-title'),
                  style: const TextStyle(
                    color: Color(0xFF2B2118),
                    fontSize: 20,
                    height: 1.3,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  key: const ValueKey('learning-entry-cost'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF7BC7F3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFF0878B8),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(
                        '파랑별 $blueCost개가 소모됩니다.',
                        style: const TextStyle(
                          color: Color(0xFF153A51),
                          fontWeight: FontWeight.w900,
                        ),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 104, minHeight: 48),
                      child: OutlinedButton(
                        key: const ValueKey('learning-entry-cancel'),
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4B3C31),
                          side: const BorderSide(color: Color(0xFF8F8073)),
                        ),
                        child: const Text('취소'),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 104, minHeight: 48),
                      child: FilledButton(
                        key: const ValueKey('learning-entry-confirm'),
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          '진입',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )),
          ),
        ),
      ),
    );
    return confirmed == true;
  }
}
