import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/prep_adverb_contrast.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_study_font_scale.dart';

/// 문제 화면의 짧은 품사·문맥 단서.
class PrepAdverbQuestionHint extends StatelessWidget {
  const PrepAdverbQuestionHint({
    super.key,
    required this.lemma,
    this.pos,
    this.clozeSentence,
    this.fontSize = 12,
  });

  final String lemma;
  final String? pos;
  final String? clozeSentence;
  final double fontSize;

  static String? textFor({
    required String lemma,
    String? pos,
    String? clozeSentence,
  }) => PrepAdverbContrastGuide.questionHint(
    lemma: lemma,
    pos: pos,
    clozeSentence: clozeSentence,
  );

  @override
  Widget build(BuildContext context) {
    final text = textFor(lemma: lemma, pos: pos, clozeSentence: clozeSentence);
    if (text == null || text.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: WordLibraryPalette.moon.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: WordLibraryPalette.moon.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: WordNotebook.active(context)
              ? PaperTokens.socialAccent
              : WordLibraryPalette.moonLight,
          fontSize: fontSize,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 학습 카드·해설에 쓰는 전치사 vs 부사 비교 상자.
class PrepAdverbContrastCard extends StatelessWidget {
  const PrepAdverbContrastCard({
    super.key,
    required this.lemma,
    this.pos,
    this.clozeSentence,
    this.metrics,
    this.compact = false,
    this.showTitle = true,
  });

  final String lemma;
  final String? pos;
  final String? clozeSentence;
  final WordStudyMetrics? metrics;
  final bool compact;
  final bool showTitle;

  static String? textFor({
    required String lemma,
    String? pos,
    String? clozeSentence,
    required bool forQuiz,
  }) {
    if (forQuiz) {
      return PrepAdverbContrastGuide.explanation(
        lemma: lemma,
        pos: pos,
        clozeSentence: clozeSentence,
      );
    }
    return PrepAdverbContrastGuide.studyNote(lemma: lemma, pos: pos);
  }

  @override
  Widget build(BuildContext context) {
    final text = compact
        ? PrepAdverbContrastGuide.explanation(
            lemma: lemma,
            pos: pos,
            clozeSentence: clozeSentence,
          )
        : PrepAdverbContrastGuide.studyNote(lemma: lemma, pos: pos);
    if (text == null || text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final fs = metrics?.fs(compact ? 11.5 : 12) ?? (compact ? 11.5 : 12);
    final pad = metrics?.sp(8) ?? 8.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: WordLibraryPalette.violet.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: WordLibraryPalette.violetLight.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle)
            Padding(
              padding: EdgeInsets.only(bottom: metrics?.sp(4) ?? 4),
              child: Text(
                PrepAdverbContrastGuide.titleKo,
                style: TextStyle(
                  color: WordNotebook.active(context)
                      ? PaperTokens.socialAccent
                      : WordLibraryPalette.violetLight,
                  fontWeight: FontWeight.w800,
                  fontSize: metrics?.fs(12) ?? 12,
                ),
              ),
            ),
          Text(
            text,
            style: TextStyle(
              color: WordNotebook.active(context)
                  ? PaperTokens.ink
                  : Colors.white.withValues(alpha: 0.9),
              fontSize: fs,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
