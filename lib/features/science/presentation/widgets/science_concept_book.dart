import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_answer_tutor.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_scroll_widgets.dart';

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
    this.onQuizAnswered,
    this.checkResolver,
    this.onCheckResult,
    this.onCheckAnswered,
    this.onShortCheckReviewed,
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

  /// 암기 퀴즈에서 고른 보기와 문항(섞인 보기 포함)을 함께 넘긴다.
  final void Function(SciencePredictItem item, int selected, bool correct)? onQuizAnswered;

  /// 쪽의 [ScienceDualPage.checkIds]를 문항으로 바꿔 준다. null이면 개념 문제 단계가 없다.
  /// 이 문제는 점수·별·진도에 반영하지 않는다([onQuizResult]와 별개).
  final SciencePredictItem? Function(String id)? checkResolver;

  /// 개념 문제를 확인할 때 맞았는지 알려 준다(효과음용). 기록은 하지 않는다.
  final ValueChanged<bool>? onCheckResult;

  /// 개념 문제를 확인할 때 문항 id와 맞았는지를 알려 준다(결과 저장용).
  final void Function(String id, bool correct)? onCheckAnswered;

  /// true면 「다시 볼래요」, false면 「맞았어요」를 누른 것이다.
  final void Function(ScienceShortCheck check, bool review)?
  onShortCheckReviewed;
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

  /// 쪽마다 이야기 칸에 아래로 더 읽을 내용이 남았는지(true)·없는지(false).
  /// 없는 쪽은 아직 재지 않은 것이다. 「내용이 더 있으니 …」 안내에 쓴다.
  final Map<int, bool> _moreBelow = {};

  bool _hintVisible(int pageIdx) =>
      !_checking &&
      !_shortChecking &&
      pageIdx < _storyCount &&
      (_moreBelow[pageIdx] ?? false);

  void _setMoreBelow(int pageIdx, bool more) {
    if (_moreBelow[pageIdx] == more || !mounted) return;
    setState(() => _moreBelow[pageIdx] = more);
  }

  // ---- 개념 문제(쪽마다 이어지는 1~2문항) 상태 ----
  final Map<String, SciencePredictItem> _shuffledChecks = {};
  final Set<int> _checkDone = {};
  var _checking = false;
  var _checkStep = 0;
  int? _checkSelected;
  var _checkAnswered = false;

  // ---- 짧은 점검(직접 입력 없이 정답 보기 후 스스로 채점) ----
  final Set<int> _shortCheckDone = {};
  var _shortChecking = false;
  var _shortCheckStep = 0;
  var _shortAnswerVisible = false;

  List<ScienceShortCheck> _shortChecksOf(int pageIdx) {
    if (pageIdx < 0 || pageIdx >= _storyCount) return const [];
    return widget.pages[pageIdx].shortChecks;
  }

  bool _pendingShortChecks(int pageIdx) =>
      !_shortCheckDone.contains(pageIdx) && _shortChecksOf(pageIdx).isNotEmpty;

  void _resetShortCheckState() {
    _shortChecking = false;
    _shortCheckStep = 0;
    _shortAnswerVisible = false;
  }

  void _startShortChecks() {
    setState(() {
      _resetCheckState();
      _resetShortCheckState();
      _shortChecking = true;
    });
  }

  void _reviewShortCheck(bool review) {
    final checks = _shortChecksOf(widget.pageIndex);
    if (checks.isEmpty || !_shortAnswerVisible) return;
    final check = checks[_shortCheckStep.clamp(0, checks.length - 1)];
    widget.onShortCheckReviewed?.call(check, review);
    if (_shortCheckStep < checks.length - 1) {
      setState(() {
        _shortCheckStep += 1;
        _shortAnswerVisible = false;
      });
      return;
    }
    final page = widget.pageIndex;
    setState(() {
      _shortCheckDone.add(page);
      _resetShortCheckState();
    });
    _advanceFromStory();
  }

  SciencePredictItem? _checkItem(String id) {
    final cached = _shuffledChecks[id];
    if (cached != null) return cached;
    final raw = widget.checkResolver?.call(id);
    if (raw == null) return null;
    return _shuffledChecks[id] = raw.shuffledChoices(_random);
  }

  List<SciencePredictItem> _checksOf(int pageIdx) {
    if (widget.checkResolver == null) return const [];
    if (pageIdx < 0 || pageIdx >= _storyCount) return const [];
    return [for (final id in widget.pages[pageIdx].checkIds) ?_checkItem(id)];
  }

  bool _pendingChecks(int pageIdx) =>
      !_checkDone.contains(pageIdx) && _checksOf(pageIdx).isNotEmpty;

  void _resetCheckState() {
    _checking = false;
    _checkStep = 0;
    _checkSelected = null;
    _checkAnswered = false;
  }

  void _startChecks() {
    setState(() {
      _resetCheckState();
      _checking = true;
    });
  }

  /// 문제 없이 이야기 쪽으로 되돌아간다(아직 풀지 않은 것으로 둔다).
  void _backToStory() => setState(() {
    _resetCheckState();
    _resetShortCheckState();
  });

  /// 개념 문제를 모두 확인(채점)했으면 이 쪽은 끝난 것으로 보고 다음 쪽으로 간다.
  /// 정답이든 오답이든 확인만 하면 진행할 수 있다.
  void _finishChecks() {
    final i = widget.pageIndex;
    setState(() {
      _checkDone.add(i);
      _resetCheckState();
    });
    _advanceFromStory();
  }

  void _checkNext() {
    final items = _checksOf(widget.pageIndex);
    if (items.isEmpty) {
      _finishChecks();
      return;
    }
    final item = items[_checkStep.clamp(0, items.length - 1)];
    if (!_checkAnswered) {
      if (_checkSelected == null) {
        _showMustSolve();
        return;
      }
      setState(() => _checkAnswered = true);
      final correct = _checkSelected == item.correctIndex;
      widget.onCheckResult?.call(correct);
      widget.onCheckAnswered?.call(item.id, correct);
      return;
    }
    if (_checkStep < items.length - 1) {
      setState(() {
        _checkStep += 1;
        _checkSelected = null;
        _checkAnswered = false;
      });
      return;
    }
    _finishChecks();
  }

  static const mustSolveMessage = '문제를 풀어야 다음으로 진행이 가능해요.';

  var _mustSolveOpen = false;

  /// 개념 문제를 확인하지 않은 채 다음 개념으로 가려 할 때 띄우는 안내 팝업.
  Future<void> _showMustSolve() async {
    if (_mustSolveOpen || !mounted) return;
    _mustSolveOpen = true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '잠깐!',
        accentColor: const Color(0xFFFFF59D),
        maxWidth: 360,
        actions: [
          FilledButton(
            style: CosmicDialogShell.primaryButtonStyle(
              const Color(0xFFFFF59D),
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('알겠어요'),
          ),
        ],
        child: const Text(
          mustSolveMessage,
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
        ),
      ),
    );
    _mustSolveOpen = false;
  }

  /// [to] 쪽으로 가는 길에 아직 풀지 않은 개념 문제가 있으면 true.
  bool _blockedForward(int to) {
    final from = widget.pageIndex;
    if (to <= from) return false;
    for (var j = from; j < to && j < _storyCount; j++) {
      if (_pendingChecks(j) || _pendingShortChecks(j)) return true;
    }
    return false;
  }

  void _advanceFromStory() {
    final last = widget.pageIndex >= _totalCount - 1;
    if (last) {
      _finish();
      return;
    }
    _go(widget.pageIndex + 1);
  }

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
    if (!identical(oldWidget.pages, widget.pages) &&
        (_checking ||
            _shortChecking ||
            _checkDone.isNotEmpty ||
            _shortCheckDone.isNotEmpty ||
            _shuffledChecks.isNotEmpty)) {
      _shuffledChecks.clear();
      _checkDone.clear();
      _shortCheckDone.clear();
      _resetCheckState();
      _resetShortCheckState();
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
    if (_blockedForward(i)) {
      // 옆으로 넘기거나 쪽을 건너뛰어도 문제를 풀지 않으면 못 간다.
      if (_controller.hasClients &&
          _controller.page?.round() != widget.pageIndex) {
        _controller.animateToPage(
          widget.pageIndex,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      _showMustSolve();
      return;
    }
    setState(() {
      _quizSelected = null;
      _quizAnswered = false;
      _resetCheckState();
      _resetShortCheckState();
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
    if (_shortChecking) {
      if (!_shortAnswerVisible) {
        setState(() => _shortAnswerVisible = true);
      }
      return;
    }
    if (_checking) {
      _checkNext();
      return;
    }
    if (_pendingShortChecks(widget.pageIndex)) {
      _startShortChecks();
      return;
    }
    if (_pendingChecks(widget.pageIndex)) {
      _startChecks();
      return;
    }
    final last = widget.pageIndex >= _totalCount - 1;
    if (_onQuiz && !_quizAnswered) {
      final item = _quizItem;
      if (item == null) return;
      // 보기를 고르기 전에는 확인을 눌러도 기록하지 않는다.
      if (_quizSelected == null) return;
      setState(() => _quizAnswered = true);
      final quizCorrect = _quizSelected == item.correctIndex;
      widget.onQuizResult?.call(quizCorrect);
      widget.onQuizAnswered?.call(item, _quizSelected!, quizCorrect);
      return;
    }
    if (last) {
      _finish();
      return;
    }
    _go(widget.pageIndex + 1);
  }

  String get _headerLabel {
    if (_shortChecking) {
      final n = _shortChecksOf(widget.pageIndex).length;
      return '짧은 점검 ${_shortCheckStep + 1}/$n';
    }
    if (_checking) {
      final n = _checksOf(widget.pageIndex).length;
      return '개념 문제 ${_checkStep + 1}/$n';
    }
    if (_onMemory) return '핵심 기억';
    if (_onQuiz) {
      final n = widget.pageIndex - _storyCount;
      final total = widget.memory?.quizzes.length ?? 0;
      return '암기 퀴즈 $n/$total';
    }
    return widget.header ?? '';
  }

  VoidCallback? get _completeAction => widget.onFinished ?? widget.onBackToList;

  bool get _showFinishActions {
    final last = widget.pageIndex >= _totalCount - 1;
    if (!last) return false;
    if (_checking ||
        _shortChecking ||
        _pendingChecks(widget.pageIndex) ||
        _pendingShortChecks(widget.pageIndex)) {
      return false;
    }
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
    if (_shortChecking) {
      return _shortAnswerVisible ? '스스로 채점해 주세요' : '정답 보기';
    }
    if (_checking) {
      if (!_checkAnswered) return '확인';
      final n = _checksOf(widget.pageIndex).length;
      if (_checkStep < n - 1) return '다음 문제';
      return last ? '학습완료' : '다음';
    }
    if (_pendingShortChecks(widget.pageIndex)) return '짧은 점검';
    if (_pendingChecks(widget.pageIndex)) return '문제 풀기';
    if (_onQuiz && !_quizAnswered) return '확인';
    if (last) return '학습완료';
    return '다음';
  }

  Widget _checkBody() {
    final items = _checksOf(widget.pageIndex);
    if (items.isEmpty) return const SizedBox.shrink();
    final item = items[_checkStep.clamp(0, items.length - 1)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '방금 읽은 이야기와 이어진 문제야. 틀려도 괜찮으니 해설을 읽고 넘어가자.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFFFFF59D).withValues(alpha: 0.9),
            fontWeight: FontWeight.w700,
            fontSize: scaledFont(context, 12),
          ),
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        Expanded(
          child: _MemoryQuizView(
            key: ValueKey('check-${item.id}'),
            item: item,
            selected: _checkSelected,
            answered: _checkAnswered,
            onSelect: (choice) {
              if (_checkAnswered) return;
              setState(() => _checkSelected = choice);
            },
          ),
        ),
      ],
    );
  }

  Widget _shortCheckBody() {
    final checks = _shortChecksOf(widget.pageIndex);
    if (checks.isEmpty) return const SizedBox.shrink();
    final check = checks[_shortCheckStep.clamp(0, checks.length - 1)];
    return SingleChildScrollView(
      key: ValueKey('short-check-${check.id}'),
      padding: EdgeInsets.all(scaledSpacing(context, 8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '머릿속으로 답한 뒤 정답을 확인해 보자.',
            style: TextStyle(
              color: const Color(0xFFFFF59D).withValues(alpha: 0.9),
              fontWeight: FontWeight.w700,
              fontSize: scaledFont(context, 12),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 12)),
          Text(
            check.question,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 18),
              height: 1.5,
            ),
          ),
          if (_shortAnswerVisible) ...[
            SizedBox(height: scaledSpacing(context, 18)),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF0D473F).withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF80CBC4)),
              ),
              child: Padding(
                padding: EdgeInsets.all(scaledSpacing(context, 12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '정답',
                      style: TextStyle(
                        color: const Color(0xFF80CBC4),
                        fontWeight: FontWeight.w900,
                        fontSize: scaledFont(context, 12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      check.answer,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: scaledFont(context, 16),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '해설',
                      style: TextStyle(
                        color: const Color(0xFFFFF59D),
                        fontWeight: FontWeight.w900,
                        fontSize: scaledFont(context, 12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      check.explanation,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: scaledFont(context, 14),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: scaledSpacing(context, 14)),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: scaledSpacing(context, 8),
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const ValueKey('short-check-correct'),
                  onPressed: () => _reviewShortCheck(false),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('맞았어요'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('short-check-review'),
                  onPressed: () => _reviewShortCheck(true),
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('다시 볼래요'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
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
            child: IndexedStack(
              sizing: StackFit.expand,
              index: _checking || _shortChecking ? 1 : 0,
              children: [
                PageView.builder(
                  itemCount: _totalCount,
                  controller: _controller,
                  onPageChanged: _go,
                  itemBuilder: (context, i) {
                    if (i < _storyCount) {
                      return ScienceDualPaneView(
                        page: pages[i],
                        pointsLabel: widget.pointsLabel,
                        storyLabel: widget.storyLabel,
                        onStoryMoreBelow: (more) => _setMoreBelow(i, more),
                      );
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
                if (_checking)
                  _checkBody()
                else if (_shortChecking)
                  _shortCheckBody()
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextButton(
                onPressed: _checking || _shortChecking
                    ? _backToStory
                    : (safeIndex > 0 ? () => _go(safeIndex - 1) : null),
                child: const Text('이전'),
              ),
              Expanded(
                child: _checking || _shortChecking
                    ? const SizedBox.shrink()
                    : (_hintVisible(safeIndex)
                          ? const ScienceMoreBelowHint(
                              key: ValueKey('science-more-below-hint'),
                            )
                          : _oneLinerOf(pages, safeIndex)),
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
                  onPressed:
                      _quizNeedsSelection ||
                          (_shortChecking && _shortAnswerVisible)
                      ? null
                      : _next,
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
    super.key,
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
    // 문제 글·표·보기를 한 스크롤에 둔다. 다음 문제로 넘어가면 맨 위로 돌아온다.
    final question = ScienceTopScroll(
      resetKey: item.id,
      builder: (context, controller) => SingleChildScrollView(
        controller: controller,
        child: Column(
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
            for (final (tableIndex, table) in item.tables.indexed)
              ScienceChalkTable(
                key: ValueKey(tableIndex == 0 ? 'science-question-table' : 'science-question-table-$tableIndex'),
                table: table,
              ),
            SizedBox(height: scaledSpacing(context, 10)),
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
      tables: item.tables,
      wrongReasons: scienceWrongReasonsOf(item),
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
