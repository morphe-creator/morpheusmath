import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class SocialCourseStage {
  const SocialCourseStage(this.key, this.title, this.open, {this.status = ''});
  final Key key;
  final String title;
  final VoidCallback? open;
  final String status;
}

class SocialCourseSection extends StatelessWidget {
  const SocialCourseSection(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
    child: Align(alignment: Alignment.centerLeft, child: ElemPaneLabel(title)),
  );
}

/// Uses the same numbered, connected map nodes as math. On narrower screens
/// the row itself scrolls, so its nodes never compress or truncate.
class SocialCourseTreeRow extends StatelessWidget {
  const SocialCourseTreeRow({
    super.key,
    required this.id,
    required this.title,
    required this.index,
    required this.open,
    this.keyPrefix = 'social-course',
    this.stages = const [],
  });
  final String id;
  final String title;
  final int index;
  final VoidCallback open;
  final String keyPrefix;
  final List<SocialCourseStage> stages;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final hasStages = stages.isNotEmpty;
      final width =
          ElemUnitMapNode.width +
          stages.length * (ElemChainLink.width + ElemSubunitNode.width);
      final row = Row(
        mainAxisAlignment: hasStages && constraints.maxWidth >= width
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: constraints.maxWidth >= width
            ? MainAxisSize.max
            : MainAxisSize.min,
        children: [
          ElemUnitMapNode(
            keyPrefix: keyPrefix,
            id: id,
            title: title,
            index: index,
            stars: null,
            showStars: false,
            onTap: open,
          ),
          for (final (i, stage) in stages.indexed) ...[
            const ElemChainLink(),
            ElemSubunitNode(
              nodeKey: stage.key,
              label: '${i + 1}',
              title: stage.title,
              passed: 0,
              total: 0,
              finalState: ElemFinalState.none,
              available: stage.open != null,
              statusText: stage.open == null ? '준비 중' : stage.status,
              onTap: stage.open ?? () {},
            ),
          ],
        ],
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: constraints.maxWidth >= width
            ? row
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: row,
              ),
      );
    },
  );
}

ThemeData socialCourseTreeTheme(BuildContext context) =>
    Theme.of(context).copyWith(
      scaffoldBackgroundColor: SocialStudyChrome.paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: EyChrome.paper,
        foregroundColor: EyChrome.ink,
        iconTheme: IconThemeData(color: EyChrome.ink),
        actionsIconTheme: IconThemeData(color: EyChrome.ink),
        titleTextStyle: TextStyle(
          color: EyChrome.ink,
          fontSize: ElemText.title,
          fontWeight: FontWeight.w900,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 46,
      ),
    );
