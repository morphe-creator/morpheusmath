import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/correct_answer_circle_overlay.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_answer_tutor.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_popup.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_scroll_widgets.dart';

/// 예측 객관식 — 질문·보기는 왼쪽, 해설은 오른쪽.
class SciencePracticeBook extends StatelessWidget {
  const SciencePracticeBook({
    super.key,
    required this.title,
    required this.items,
    required this.itemIndex,
    required this.selected,
    required this.answered,
    required this.onSelect,
    required this.onNext,
    required this.onPrev,
    this.onBackToList,
    this.onNextUnit,
    this.hasNextUnit = false,
    this.nextUnitLabel = '다음 단원',
    this.onShowResult,
    this.favorite = false,
    this.onToggleFavorite,
    this.revealAnswers = true,
    this.choicesInSecondPane = false,
  });

  final String title;
  final List<SciencePredictItem> items;
  final int itemIndex;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  /// 마지막 문항을 확인한 뒤. 없으면 예전처럼 「처음으로」로 돌아간다.
  final VoidCallback? onBackToList;
  final VoidCallback? onNextUnit;
  final bool hasNextUnit;
  final String nextUnitLabel;

  /// 주어지면 마지막 문항을 확인한 뒤 「결과 보기」 버튼만 보여 준다(결과 화면이 있는 단원).
  final VoidCallback? onShowResult;
  final bool favorite;
  final VoidCallback? onToggleFavorite;
  final bool revealAnswers;
  final bool choicesInSecondPane;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          '이 별의 연습이 아직 없다.',
          style: TextStyle(
            color: Color(0xC0FFFFFF),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final item = items[itemIndex.clamp(0, items.length - 1)];
    final last = itemIndex >= items.length - 1;
    final correctChoice = item.choices[item.correctIndex];

    return ChalkboardFrame(
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.chalkTitle(context),
                ),
              ),
              if (item.hasPopupFigure)
                Padding(
                  padding: EdgeInsets.only(right: scaledSpacing(context, 8)),
                  child: ScienceFigureButton(
                    key: const ValueKey('science-figure-button'),
                    asset: item.popupFigureAsset!,
                    caption: item.popupFigureCaption,
                    foreground: Colors.white,
                  ),
                ),
              Text(
                '${itemIndex + 1}/${items.length}',
                style: AppTypography.chalkLabel(context),
              ),
              if (answered && onToggleFavorite != null)
                IconButton(
                  key: const ValueKey('science-item-favorite'),
                  tooltip: favorite ? '다시 보기에서 제거' : '다시 보기에 추가',
                  visualDensity: VisualDensity.compact,
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    favorite ? Icons.star_rounded : Icons.star_border_rounded,
                    color: favorite ? const Color(0xFFFFD54F) : Colors.white70,
                  ),
                ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final sideBySide = constraints.maxWidth >= 420;
                final question = _QuestionPane(
                  item: item,
                  itemIndex: itemIndex,
                  selected: selected,
                  answered: answered,
                  revealAnswers: revealAnswers,
                  onSelect: onSelect,
                  includeChoices: !choicesInSecondPane,
                );
                final tutor = ScienceAnswerTutor(
                  itemIndex: itemIndex,
                  answered: answered && revealAnswers,
                  correct: selected == item.correctIndex,
                  correctChoice: correctChoice,
                  why: item.why,
                  whyPoints: item.whyPoints,
                  compactBust: !sideBySide,
                  sceneAsset: item.sceneAsset,
                  graphAsset: item.imageAsset,
                  tables: item.tables,
                  materials: item.materials,
                  wrongReasons: scienceWrongReasonsOf(item),
                );
                final picked = selected;
                final reasons = item.wrongReasons;
                final ownReason =
                    picked != null &&
                        picked != item.correctIndex &&
                        reasons != null &&
                        picked < reasons.length
                    ? reasons[picked]
                    : null;
                final answerPane = choicesInSecondPane
                    ? ScienceTopScroll(
                        key: const ValueKey('reviewed-exam-choice-pane'),
                        resetKey: '${item.id}#$itemIndex',
                        builder: (context, controller) => SingleChildScrollView(
                          controller: controller,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '보기',
                                style: AppTypography.chalkLabel(context),
                              ),
                              const SizedBox(height: 8),
                              _ChoiceList(
                                item: item,
                                selected: selected,
                                answered: answered,
                                revealAnswers: revealAnswers,
                                onSelect: onSelect,
                              ),
                              if (answered && revealAnswers) ...[
                                const SizedBox(height: 12),
                                Text(
                                  '정답: $correctChoice',
                                  key: const ValueKey(
                                    'reviewed-practice-answer',
                                  ),
                                  style: AppTypography.chalkLabel(context),
                                ),
                                if (ownReason != null &&
                                    ownReason.trim().isNotEmpty)
                                  Text(
                                    ownReason,
                                    key: const ValueKey(
                                      'reviewed-practice-wrong-reason',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      height: 1.45,
                                    ),
                                  ),
                                Text(
                                  item.why,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : tutor;
                if (sideBySide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: question),
                      SizedBox(width: scaledSpacing(context, 8)),
                      Expanded(flex: 2, child: answerPane),
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(flex: 3, child: question),
                    SizedBox(height: scaledSpacing(context, 6)),
                    Expanded(flex: 2, child: answerPane),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Row(
            children: [
              TextButton(
                onPressed: itemIndex > 0 ? onPrev : null,
                child: const Text('이전'),
              ),
              const Spacer(),
              if (answered && last && onShowResult != null)
                FilledButton(
                  onPressed: onShowResult,
                  child: const Text('결과 보기'),
                )
              else if (answered && last && onBackToList != null)
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: scaledSpacing(context, 8),
                    runSpacing: 4,
                    children: [
                      if (hasNextUnit && onNextUnit != null)
                        FilledButton(
                          onPressed: onNextUnit,
                          child: Text(nextUnitLabel),
                        ),
                      OutlinedButton(
                        onPressed: onBackToList,
                        child: const Text('목록으로'),
                      ),
                    ],
                  ),
                )
              else
                FilledButton(
                  onPressed: answered
                      ? onNext
                      : (selected == null
                            ? null
                            : () {
                                HapticFeedback.lightImpact();
                                onNext();
                              }),
                  child: Text(answered ? (last ? '처음으로' : '다음 문제') : '확인'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuestionPane extends StatelessWidget {
  const _QuestionPane({
    required this.item,
    required this.itemIndex,
    required this.selected,
    required this.answered,
    required this.revealAnswers,
    required this.onSelect,
    required this.includeChoices,
  });

  final bool includeChoices;
  final SciencePredictItem item;
  final int itemIndex;
  final int? selected;
  final bool answered;
  final bool revealAnswers;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final showCircle =
        answered && revealAnswers && selected == item.correctIndex;
    return Stack(
      children: [
        // 다음 문제로 넘어가면 스크롤이 맨 위로 돌아온다(문항 id·문항 번호가 바뀔 때).
        ScienceTopScroll(
          resetKey: '${item.id}#$itemIndex',
          builder: (context, controller) => SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.question,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: scaledFont(context, 15),
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                for (final (tableIndex, table) in item.tables.indexed)
                  ScienceChalkTable(
                    key: ValueKey(
                      tableIndex == 0
                          ? 'science-question-table'
                          : 'science-question-table-$tableIndex',
                    ),
                    table: table,
                  ),
                if (item.imageAsset != null || item.sceneAsset != null) ...[
                  SizedBox(height: scaledSpacing(context, 8)),
                  ScienceRefImage(
                    asset: item.imageAsset ?? item.sceneAsset!,
                    height: 200,
                  ),
                ],
                if (includeChoices) ...[
                  SizedBox(height: scaledSpacing(context, 10)),
                  _ChoiceList(
                    item: item,
                    selected: selected,
                    answered: answered,
                    revealAnswers: revealAnswers,
                    onSelect: onSelect,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (showCircle)
          const Positioned.fill(
            child: IgnorePointer(
              child: CorrectAnswerCircleOverlay(visible: true),
            ),
          ),
      ],
    );
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({
    required this.item,
    required this.selected,
    required this.answered,
    required this.revealAnswers,
    required this.onSelect,
  });

  final SciencePredictItem item;
  final int? selected;
  final bool answered;
  final bool revealAnswers;
  final ValueChanged<int> onSelect;

  bool get _grid {
    if (item.choices.length != 4) return false;
    return item.choices.every((c) => c.length <= 10);
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(int i) => _ChoiceTile(
      index: i,
      text: item.choices[i],
      selected: selected == i,
      answered: answered && revealAnswers,
      correct: i == item.correctIndex,
      onTap: answered ? null : () => onSelect(i),
      compact: _grid,
    );
    if (!_grid) {
      return Column(
        children: [for (var i = 0; i < item.choices.length; i++) tile(i)],
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: tile(0)),
            SizedBox(width: scaledSpacing(context, 8)),
            Expanded(child: tile(1)),
          ],
        ),
        Row(
          children: [
            Expanded(child: tile(2)),
            SizedBox(width: scaledSpacing(context, 8)),
            Expanded(child: tile(3)),
          ],
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.index,
    required this.text,
    required this.selected,
    required this.answered,
    required this.correct,
    required this.onTap,
    this.compact = false,
  });

  final int index;
  final String text;
  final bool selected;
  final bool answered;
  final bool correct;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Color border = Colors.white24;
    Color fill = Colors.white.withValues(alpha: 0.04);
    if (answered && correct) {
      border = const Color(0xFF81C784);
      fill = const Color(0xFF1B5E20).withValues(alpha: 0.45);
    } else if (answered && selected && !correct) {
      border = const Color(0xFFE57373);
      fill = const Color(0xFFB71C1C).withValues(alpha: 0.35);
    } else if (selected) {
      border = const Color(0xFFFFF59D);
      fill = Colors.white.withValues(alpha: 0.12);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 6)),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            alignment: compact ? Alignment.center : Alignment.centerLeft,
            padding: EdgeInsets.symmetric(
              horizontal: scaledSpacing(context, 10),
              vertical: scaledSpacing(context, compact ? 12 : 8),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: Text(
              compact ? text : '${index + 1}. $text',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: scaledFont(context, 14),
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
