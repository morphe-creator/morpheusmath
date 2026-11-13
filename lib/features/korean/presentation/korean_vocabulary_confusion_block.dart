import 'package:flutter/material.dart';

/// 개념 카드와 채점 뒤에 붙는 혼동 설명.
class KoreanVocabularyConfusionBlock extends StatelessWidget {
  const KoreanVocabularyConfusionBlock({
    required this.note,
    required this.titleColor,
    required this.bodyColor,
    super.key,
  });

  final String? note;
  final Color titleColor;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    final text = note?.trim() ?? '';
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '헷갈리기 쉬운 점',
            style: TextStyle(color: titleColor, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(text, style: TextStyle(color: bodyColor, height: 1.45)),
        ],
      ),
    );
  }
}
