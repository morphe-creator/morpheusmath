import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_aid_pane.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_scroll_widgets.dart';

/// 틀린 보기 하나와 그 보기가 틀린 이유.
class ScienceWrongReason {
  const ScienceWrongReason(this.choice, this.reason);

  final String choice;
  final String reason;
}

/// [item]의 틀린 보기(보이는 순서대로)와 이유. 이유가 없는 문항이면 빈 목록.
List<ScienceWrongReason> scienceWrongReasonsOf(SciencePredictItem item) {
  final reasons = item.wrongReasons;
  if (reasons == null) return const [];
  return [
    for (var i = 0; i < item.choices.length; i++)
      if (i != item.correctIndex &&
          i < reasons.length &&
          (reasons[i] ?? '').trim().isNotEmpty)
        ScienceWrongReason(item.choices[i], reasons[i]!.trim()),
  ];
}

/// 자료 탭 이름. 표가 하나면 「자료1」, 여럿이면 「자료1」「자료2」….
String scienceDataTabLabel(int index) => '자료${index + 1}';

/// 문제에 딸린 자료 탭 이름. 자료가 하나면 「자료」, 둘 이상이면 「자료1」「자료2」….
String scienceMaterialTabLabel(int index, int total) =>
    total <= 1 ? '자료' : '자료${index + 1}';

/// 연습 오른쪽 칸. 기억할 요점·상세한 설명·자료(표)·참고 그림을 탭으로 나눈다.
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
    this.tables = const [],
    this.materials = const [],
    this.wrongReasons = const [],
  });

  /// 문제를 푸는 데 필요한 자료. 풀기 전에도 「자료」 탭이 열려 있고, 정답을 확인하면
  /// 해설 탭이 먼저 열린다(자료 탭은 그대로 옆에 남는다).
  final List<ScienceMaterial> materials;

  /// 문제에 딸린 표. 정답을 확인한 뒤 「자료1」 탭으로 다시 볼 수 있다.
  final List<ScienceTheoryTable> tables;

  /// 틀린 보기마다의 「틀린 이유」. 있으면 정답 설명 아래에 번호를 붙여 늘어놓는다.
  final List<ScienceWrongReason> wrongReasons;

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
    final hasData = answered && tables.isNotEmpty;
    final shownMaterials = [
      for (final m in materials)
        if (!m.isEmpty) m,
    ];
    final hasMaterials = shownMaterials.isNotEmpty;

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
      resetKey: 'detail-$itemIndex-$answered',
      wrongReasons: wrongReasons,
    );

    if (!hasPoints && !hasRef && !hasData && !hasMaterials) {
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
            resetKey: 'points-$itemIndex-$answered',
          ),
        ),
      _TutorTab(
        icon: Icons.menu_book_outlined,
        label: hasPoints ? '상세한 설명' : '해설',
        child: detailCard,
      ),
    ];
    if (hasData) {
      for (var i = 0; i < tables.length; i++) {
        tabs.add(
          _TutorTab(
            icon: Icons.table_chart_outlined,
            label: scienceDataTabLabel(i),
            child: _DataCard(
              key: ValueKey('science-data-card-$i'),
              table: tables[i],
              resetKey: 'data-$itemIndex-$i',
            ),
          ),
        );
      }
    }
    var firstMaterialTab = -1;
    for (var i = 0; i < shownMaterials.length; i++) {
      if (firstMaterialTab < 0) firstMaterialTab = tabs.length;
      tabs.add(
        _TutorTab(
          icon: shownMaterials[i].table != null
              ? Icons.table_chart_outlined
              : Icons.article_outlined,
          label: scienceMaterialTabLabel(i, shownMaterials.length),
          child: _MaterialCard(
            key: ValueKey('science-material-card-$i'),
            material: shownMaterials[i],
            resetKey: 'material-$itemIndex-$i',
          ),
        ),
      );
    }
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
      key: ValueKey('tutor-ref-$itemIndex-${tabs.length}-$answered'),
      length: tabs.length,
      // 풀기 전에는 풀이에 필요한 자료가 먼저, 정답을 확인한 뒤에는 해설이 먼저.
      initialIndex: !answered && firstMaterialTab >= 0 ? firstMaterialTab : 0,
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
    this.resetKey,
    this.wrongReasons = const [],
  });

  final bool answered;
  final bool correct;
  final Widget header;
  final String label;
  final String body;
  final Color accent;
  final Object? resetKey;
  final List<ScienceWrongReason> wrongReasons;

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
        child: ScienceTopScroll(
          resetKey: resetKey,
          builder: (context, controller) => SingleChildScrollView(
            controller: controller,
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
                  if (wrongReasons.isNotEmpty)
                    _WrongReasonList(reasons: wrongReasons),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 틀린 보기마다 「1. 보기 … 틀린 이유 …」를 번호로 늘어놓는다.
class _WrongReasonList extends StatelessWidget {
  const _WrongReasonList({required this.reasons});

  final List<ScienceWrongReason> reasons;

  @override
  Widget build(BuildContext context) {
    final gold = const Color(0xFFFFF59D);
    return Padding(
      key: const ValueKey('science-wrong-reasons'),
      padding: EdgeInsets.only(top: scaledSpacing(context, 10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '틀린 보기가 틀린 이유',
            style: TextStyle(
              color: gold,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 12),
            ),
          ),
          for (var i = 0; i < reasons.length; i++)
            Padding(
              key: ValueKey('science-wrong-reason-${i + 1}'),
              padding: EdgeInsets.only(top: scaledSpacing(context, 6)),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${i + 1}. ',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(
                      text: '\u300c${reasons[i].choice}\u300d',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: '가 틀린 이유  ',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: reasons[i].reason,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                      ),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: scaledFont(context, 12.5),
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 문제를 푸는 데 필요한 자료(글 + 표)를 해설 칸에서 보여 주는 「자료」 탭.
class _MaterialCard extends StatelessWidget {
  const _MaterialCard({
    super.key,
    required this.material,
    required this.resetKey,
  });

  final ScienceMaterial material;
  final Object? resetKey;

  @override
  Widget build(BuildContext context) {
    final text = material.text.trim();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF80CBC4).withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: EdgeInsets.all(scaledSpacing(context, 8)),
        child: ScienceTopScroll(
          resetKey: resetKey,
          builder: (context, controller) => SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (text.isNotEmpty)
                  Text(
                    text,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.96),
                      fontSize: scaledFont(context, 13),
                      height: 1.5,
                    ),
                  ),
                if (material.table != null)
                  ScienceChalkTable(table: material.table!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 문제의 표를 해설 칸에서 다시 보여 주는 「자료」 탭.
class _DataCard extends StatelessWidget {
  const _DataCard({super.key, required this.table, required this.resetKey});

  final ScienceTheoryTable table;
  final Object? resetKey;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: EdgeInsets.all(scaledSpacing(context, 8)),
        child: ScienceTopScroll(
          resetKey: resetKey,
          builder: (context, controller) => SingleChildScrollView(
            controller: controller,
            child: ScienceChalkTable(table: table),
          ),
        ),
      ),
    );
  }
}
