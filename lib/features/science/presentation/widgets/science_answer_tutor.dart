import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_aid_pane.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';

/// 연습 오른쪽 칸. 기억할 요점·상세한 설명·참고 그림을 탭으로 나눈다.
class ScienceAnswerTutor extends StatelessWidget {
  const ScienceAnswerTutor({
    super.key,
    required this.itemIndex,
    required this.answered,
    required this.correct,
    required this.correctChoice,
    required this.why,
    this.whyPoints,
    this.compactBust = false,
    this.sceneAsset,
    this.graphAsset,
  });

  final int itemIndex;
  final bool answered;
  final bool correct;
  final String correctChoice;
  final String why;
  final String? whyPoints;
  final bool compactBust;
  final String? sceneAsset;
  final String? graphAsset;

  @override
  Widget build(BuildContext context) {
    final pointsText = whyPoints?.trim();
    final hasPoints = pointsText != null && pointsText.isNotEmpty;
    final hasRef = sceneAsset != null || graphAsset != null;

    final header = _AnswerHeader(
      answered: answered,
      correct: correct,
      correctChoice: correctChoice,
    );
    final detailCard = _ExplainCard(
      answered: answered,
      correct: correct,
      header: header,
      label: hasPoints ? '상세한 설명' : '해설',
      body: why,
      accent: Colors.white,
    );

    if (!hasPoints && !hasRef) {
      return detailCard;
    }

    final tabs = <_TutorTab>[
      if (hasPoints)
        _TutorTab(
          icon: Icons.lightbulb_outline,
          label: '기억할 요점',
          child: _ExplainCard(
            answered: answered,
            correct: correct,
            header: header,
            label: '기억할 요점',
            body: pointsText,
            accent: const Color(0xFFFFF59D),
          ),
        ),
      _TutorTab(
        icon: Icons.menu_book_outlined,
        label: hasPoints ? '상세한 설명' : '해설',
        child: detailCard,
      ),
    ];
    if (hasRef) {
      final refLabel = graphAsset != null && sceneAsset == null
          ? scienceRefTabLabel(graphAsset!)
          : (sceneAsset != null && graphAsset == null
              ? scienceRefTabLabel(sceneAsset!)
              : '참고');
      final refIcon = graphAsset != null
          ? scienceRefTabIcon(graphAsset!)
          : scienceRefTabIcon(sceneAsset!);
      tabs.add(
        _TutorTab(
          icon: refIcon,
          label: refLabel,
          child: ScienceAidPane(
            sceneAsset: sceneAsset,
            graphAsset: graphAsset,
          ),
        ),
      );
    }

    return DefaultTabController(
      key: ValueKey('tutor-ref-$itemIndex-${tabs.length}'),
      length: tabs.length,
      initialIndex: 0,
      child: Builder(
        builder: (context) {
          final tab = DefaultTabController.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              practiceModeTabBar(
                context: context,
                controller: tab,
                isScrollable: tabs.length > 1,
                tabs: [
                  for (final t in tabs)
                    practiceModeTab(
                      context,
                      icon: t.icon,
                      label: t.label,
                    ),
                ],
              ),
              SizedBox(height: scaledSpacing(context, 6)),
              Expanded(
                child: TabBarView(
                  controller: tab,
                  children: [for (final t in tabs) t.child],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TutorTab {
  const _TutorTab({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;
}

class _AnswerHeader extends StatelessWidget {
  const _AnswerHeader({
    required this.answered,
    required this.correct,
    required this.correctChoice,
  });

  final bool answered;
  final bool correct;
  final String correctChoice;

  @override
  Widget build(BuildContext context) {
    if (!answered) {
      return Text(
        '정답을 골라 주세요.',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.9),
          fontSize: scaledFont(context, 13),
          height: 1.4,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          correct ? '맞음' : '다시 보기',
          style: TextStyle(
            color: const Color(0xFFFFF59D),
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 13),
          ),
        ),
        SizedBox(height: scaledSpacing(context, 4)),
        Text(
          '정답  $correctChoice',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 13),
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _ExplainCard extends StatelessWidget {
  const _ExplainCard({
    required this.answered,
    required this.correct,
    required this.header,
    required this.label,
    required this.body,
    required this.accent,
  });

  final bool answered;
  final bool correct;
  final Widget header;
  final String label;
  final String body;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final border = !answered
        ? const Color(0xFFFFF59D)
        : (correct ? const Color(0xFF81C784) : const Color(0xFFFFCC80));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border.withValues(alpha: 0.85)),
      ),
      child: Padding(
        padding: EdgeInsets.all(scaledSpacing(context, 8)),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  fontSize: scaledFont(context, 12),
                ),
              ),
              SizedBox(height: scaledSpacing(context, 4)),
              header,
              if (answered) ...[
                SizedBox(height: scaledSpacing(context, 6)),
                Text(
                  body,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: scaledFont(context, 13),
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
