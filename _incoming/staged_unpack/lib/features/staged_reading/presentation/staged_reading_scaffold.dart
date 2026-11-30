import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 단계별 훈련 공통 바탕. 말풍선 없이 종이 톤만 쓴다.
class StagedReadingScaffold extends StatelessWidget {
  const StagedReadingScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      appBar: AppBar(
        backgroundColor: SocialStudyChrome.paper,
        foregroundColor: SocialStudyChrome.ink,
        elevation: 0,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          onPressed: onBack ??
              () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.nonfictionTraining);
                }
              },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          ...actions,
          const WalletStarAppBarAction(),
        ],
      ),
      body: body,
    );
  }
}

class StagedReadingCard extends StatelessWidget {
  const StagedReadingCard({
    super.key,
    required this.child,
    this.onTap,
    this.highlighted = false,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool highlighted;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted ? SocialStudyChrome.seal : SocialStudyChrome.line,
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

class StagedReadingParagraphs extends StatelessWidget {
  const StagedReadingParagraphs({
    super.key,
    required this.paragraphs,
    this.title,
  });

  final List<String> paragraphs;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final lines = paragraphs.where((line) => line.trim().isNotEmpty).toList();
    if (lines.isEmpty && (title == null || title!.trim().isEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null && title!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title!,
              style: const TextStyle(
                color: SocialStudyChrome.seal,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              line,
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                height: 1.55,
                fontSize: 16,
              ),
            ),
          ),
      ],
    );
  }
}
