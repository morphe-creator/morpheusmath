import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 유의어·반의어 — 단어 목록용 컴팩트 표시 (Wrap, 오버플로우 방지)
class WordSynAntCompact extends StatelessWidget {
  const WordSynAntCompact({
    super.key,
    required this.synonyms,
    required this.antonyms,
    this.fontSize = 10,
    this.spacing = 4,
    this.runSpacing = 2,
  });

  final List<SynAntEntry> synonyms;
  final List<SynAntEntry> antonyms;
  final double fontSize;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    if (synonyms.isEmpty && antonyms.isEmpty) {
      return const SizedBox.shrink();
    }

    final labelStyle = TextStyle(
      color: WordLibraryPalette.moonLight,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
    );
    final textStyle = TextStyle(
      color: Colors.white54,
      fontSize: fontSize,
      height: 1.3,
    );

    String format(List<SynAntEntry> items) =>
        items.map((e) => '${e.en}(${e.ko})').join(' · ');

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: [
        if (synonyms.isNotEmpty)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '유 ', style: labelStyle),
                TextSpan(text: format(synonyms), style: textStyle),
              ],
            ),
          ),
        if (antonyms.isNotEmpty)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '반 ', style: labelStyle),
                TextSpan(text: format(antonyms), style: textStyle),
              ],
            ),
          ),
      ],
    );
  }
}