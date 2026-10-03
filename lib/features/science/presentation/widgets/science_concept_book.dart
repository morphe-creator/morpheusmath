import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_answer_tutor.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';

/// DualPane 개념 기본서 — 이야기 장 뒤에 핵심 기억·암기 퀴즈.
class ScienceConceptBook extends StatefulWidget {
  const ScienceConceptBook({
    super.key,
    required this.pages,
    required this.pageIndex,
    required this.onPageChanged,
    this.header,
    this.onFinished,
    this.onBackToList,
    this.onNextUnit,
    this.hasNextUnit = false,
    this.nextUnitLabel = '다음 단원',
    this.memory,
    this.onQuizResult,
    this.pointsLabel = '요점',
    this.storyLabel = '이야기',
    this.random,
  });

  final List<ScienceDualPage> pages;
  final int pageIndex;
  final ValueChanged<int> onPageChanged;
  final String? header;
  final VoidCallback? onFinished;
  final VoidCallback? onBackToList;
  final VoidCallback? onNextUnit;
  final bool hasNextUnit;
  final String nextUnitLabel;
  final ScienceMemoryPack? memory;
  final ValueChanged<bool>? onQuizResult;
  final String pointsLabel;
  final String storyLabel;

  /// 암기 퀴즈 보기 섞기용. 테스트에서 시드를 넣을 수 있다.
  final Random? random;

  @override
  State<ScienceConceptBook> createState() => _ScienceConceptBookState();
}

class _ScienceConceptBookState extends State<ScienceConceptBook> {
  late final PageController _controller;
  int? _quizSelected;
  var _quizAnswered = false;

  /// 암기 퀴즈 보기를 한 번만 섞어 둔 사본. 쪽을 오가도 순서가 바뀌지 않는다.
  final Map<int, SciencePredictItem> _shuffledQuizzes = {};
  late final Random _random = widget.random ?? Random();

  SciencePredictItem _shuffledQuizAt(int qi) {
    return _shuffledQuizzes.putIfAbsent(
      qi,
      () => widget.memory!.quizzes[qi].shuffledChoices(_random),
    );
  }

  int get _storyCount => widget.pages.length;

  int get _extraCount {
    final memory = widget.memory;
    if (memory == null || memory.isEmpty && memory.quizzes.isEmpty) return 0;
    return 1 + memory.quizzes.length;
  }

  int get _totalCount => _storyCount + _extraCount;

  bool get _onMemory {
    final i = widget.pageIndex;
    return _extraCount > 0 && i == _storyCount;
  }

  bool get _onQuiz {
    final i = widget.pageIndex;
    return _extraCount > 1 && i > _storyCount;
  }

  SciencePredictItem? get _quizItem {
    if (!_onQuiz) return null;
    final quizzes = widget.memory?.quizzes ?? const <SciencePredictItem>[];
    final qi = widget.pageIndex - _storyCount - 1;
    if (qi < 0 || qi >= quizzes.length) return null;
    return _shuffledQuizAt(qi);
  }

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.pageIndex);
  }

  @override
  void didUpdateWidget(covariant ScienceConceptBook oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.memory, widget.memory)) {
      _shuffledQuizzes.clear();
    }
    if (oldWidget.pageIndex != widget.pageIndex &&
        _controller.hasClients &&
        _controller.page?.round() != widget.pageIndex) {
      _controller.animateToPage(
        widget.pageIndex,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i == widget.pageIndex) return;
    setState(() {
      _quizSelected = null;
      _quizAnswered = false;
    });
    widget.onPageChanged(i);
  }

  void _finish() {
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _next() {
    final last = widget.pageIndex >= _totalCount - 1;
    if (_onQuiz && !_quizAnswered) {
      final item = _quizItem;
      if (item == null) return;
      // 보기를 고르기 전에는 확인을 눌러도 기록하지 않는다.
      if (_quizSelected == null) return;
      setState(() => _quizAnswered = true);
      widget.onQuizResult?.call(_quizSelected == item.correctIndex);
      return;
    }
    if (last) {
      _finish();
      return;
    }
    _go(widget.pageIndex + 1);
  }

  String get _headerLabel {
    if (_onMemory) return '핵심 기억';
    if (_onQuiz) {
      final n = widget.pageIndex - _storyCount;
      final total = widget.memory?.quizzes.length ?? 0;
      return '암기 퀴즈 $n/$total';
    }
    return widget.header ?? '';
  }

  VoidCallback? get _completeAction =>
      widget.onFinished ?? widget.onBackToList;

  bool get _showFinishActions {
    final last = widget.pageIndex >= _totalCount - 1;
    if (!last) return false;
    if (_onQuiz && !_quizAnswered) return false;
    return _completeAction != null;
  }

  Widget _oneLinerOf(List<ScienceDualPage> pages, int index) {
    if (index < 0 || index >= _storyCount) return const SizedBox.shrink();
    final line = splitScienceStory(pages[index].story).oneLiner;
    if (line == null || line.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 6)),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '한 줄 정리  ',
              style: TextStyle(
                color: const Color(0xFFFFF59D).withValues(alpha: 0.95),
                fontWeight: FontWeight.w800,
                fontSize: scaledFont(context, 11),
                height: 1.3,
              ),
            ),
            TextSpan(
              text: line,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.94),
                fontWeight: FontWeight.w600,
                fontSize: scaledFont(context, 12),
                height: 1.3,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  bool get _quizNeedsSelection =>
      _onQuiz && !_quizAnswered && _quizSelected == null;

  String get _nextLabel {
    final last = widget.pageIndex >= _totalCount - 1;
    if (_onQuiz && !_quizAnswered) return '확인';
    if (last) return '학습완료';
    return '다음';
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.pages;
    if (pages.isEmpty) {
      return const Center(
        child: Text(
          '이 별의 기본서가 아직 없다.',
          style: TextStyle(
            color: Color(0xC0FFFFFF),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    final safeIndex = widget.pageIndex.clamp(0, _totalCount - 1);

    return ChalkboardFrame(
      padding: EdgeInsets.all(scaledSpacing(context, compact ? 8 : 12)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _headerLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.chalkTitle(context).copyWith(
                    color: const Color(0xFFFFF59D),
                    fontSize: scaledFont(context, 14),
                  ),
                ),
              ),
              Text(
                '${safeIndex + 1}/$_totalCount',
                style: AppTypography.chalkLabel(context),
              ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Expanded(
            child: PageView.builder(
              itemCount: _totalCount,
              controller: _controller,
              onPageChanged: _go,
              itemBuilder: (context, i) {
                if (i < _storyCount) {
                  return ScienceDualPaneView(page: pages[i], pointsLabel: widget.pointsLabel, storyLabel: widget.storyLabel);
                }
                if (i == _storyCount) {
                  return _MemoryView(pack: widget.memory!);
                }
                final quiz = _shuffledQuizAt(i - _storyCount - 1);
                return _MemoryQuizView(
                  item: quiz,
                  selected: _quizSelected,
                  answered: _quizAnswered,
                  onSelect: (choice) {
                    if (_quizAnswered) return;
                    setState(() => _quizSelected = choice);
                  },
                );
              },
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextButton(
                onPressed: safeIndex > 0 ? () => _go(safeIndex - 1) : null,
                child: const Text('이전'),
              ),
              Expanded(
                child: _oneLinerOf(pages, safeIndex),
              ),
              if (_showFinishActions)
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: scaledSpacing(context, 8),
                    runSpacing: 4,
                    children: [
                      if (widget.hasNextUnit && widget.onNextUnit != null)
                        FilledButton(
                          onPressed: widget.onNextUnit,
                          child: Text(widget.nextUnitLabel),
                        ),
                      if (widget.hasNextUnit && widget.onNextUnit != null)
                        OutlinedButton(
                          onPressed: _completeAction,
                          child: const Text('학습완료'),
                        )
                      else
                        FilledButton(
                          onPressed: _completeAction,
                          child: const Text('학습완료'),
                        ),
                    ],
                  ),
                )
              else
                TextButton(
                  onPressed: _quizNeedsSelection ? null : _next,
                  child: Text(_nextLabel),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemoryView extends StatelessWidget {
  const _MemoryView({required this.pack});

  final ScienceMemoryPack pack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '핵심 기억',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 16),
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final side = constraints.maxWidth >= 520;
              final formulas = ScienceChalkBlock(
                label: '공식 · 정의',
                body: pack.formulas.isEmpty ? '—' : pack.formulas.join('\n'),
                accent: const Color(0xFF80DEEA),
              );
              final examples = ScienceChalkBlock(
                label: '예시',
                body: pack.examples.isEmpty ? '—' : pack.examples.join('\n'),
                accent: const Color(0xFFFFCC80),
              );
              final must = ScienceChalkBlock(
                label: '반드시 남을 말',
                body: pack.mustRemember.isEmpty
                    ? '—'
                    : pack.mustRemember.map((e) => '· $e').join('\n'),
                accent: const Color(0xFFFFF59D),
              );
              if (side) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: formulas),
                    SizedBox(width: scaledSpacing(context, 8)),
                    Expanded(child: examples),
                    SizedBox(width: scaledSpacing(context, 8)),
                    Expanded(child: must),
                  ],
                );
              }
              return SingleChildScrollView(
                child: Column(
                  children: [
                    formulas,
                    SizedBox(height: scaledSpacing(context, 8)),
                    examples,
                    SizedBox(height: scaledSpacing(context, 8)),
                    must,
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MemoryQuizView extends StatelessWidget {
  const _MemoryQuizView({
    required this.item,
    required this.selected,
    required this.answered,
    required this.onSelect,
  });

  final SciencePredictItem item;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final question = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.question,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: scaledFont(context, 15),
            height: 1.35,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 10)),
        Expanded(
          child: ListView(
            children: [
              for (var i = 0; i < item.choices.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: scaledSpacing(context, 6)),
                  child: _QuizChoice(
                    index: i,
                    label: item.choices[i],
                    selected: selected == i,
                    answered: answered,
                    correct: i == item.correctIndex,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    final tutor = ScienceAnswerTutor(
      itemIndex: item.id.hashCode,
      answered: answered,
      correct: selected == item.correctIndex,
      correctChoice: item.choices[item.correctIndex],
      why: item.why,
      whyPoints: item.whyPoints,
      sceneAsset: item.sceneAsset,
      graphAsset: item.imageAsset,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= 420;
        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: question),
              SizedBox(width: scaledSpacing(context, 8)),
              Expanded(flex: 2, child: tutor),
            ],
          );
        }
        return Column(
          children: [
            Expanded(flex: 3, child: question),
            SizedBox(height: scaledSpacing(context, 6)),
            Expanded(flex: 2, child: tutor),
          ],
        );
      },
    );
  }
}

class _QuizChoice extends StatelessWidget {
  const _QuizChoice({
    required this.index,
    required this.label,
    required this.selected,
    required this.answered,
    required this.correct,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool selected;
  final bool answered;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border = Colors.white24;
    Color fill = Colors.black.withValues(alpha: 0.18);
    if (answered && correct) {
      border = const Color(0xFF81C784);
      fill = const Color(0x332E7D32);
    } else if (answered && selected && !correct) {
      border = const Color(0xFFE57373);
      fill = const Color(0x33C62828);
    } else if (selected) {
      border = const Color(0xFFFFF59D);
    }
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: answered ? null : onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.all(scaledSpacing(context, 8)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Text(
            '${index + 1}. $label',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.94),
              fontSize: scaledFont(context, 14),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}


