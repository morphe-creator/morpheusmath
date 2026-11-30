import 'package:flutter/material.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_study_theme.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 진단·추천 화면의 학습지 껍데기. 우주 테마는 쓰지 않는다.
class MathDiagnosticPaperScaffold extends StatelessWidget {
  const MathDiagnosticPaperScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.onBack,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? bottom;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: elementaryLightStudyTheme(),
      child: KoreanVocabularyPaper(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: KoreanVocabularyPaper.appBar(
            title,
            trailingAction: actions == null
                ? null
                : Row(mainAxisSize: MainAxisSize.min, children: actions!),
            onBack: onBack,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(child: body),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: bottom!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MathDiagnosticPaperCard extends StatelessWidget {
  const MathDiagnosticPaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SocialStudyChrome.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A2A241C),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: card,
      ),
    );
  }
}
