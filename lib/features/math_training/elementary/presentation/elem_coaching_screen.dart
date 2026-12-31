/// 고난도 수학 「설명듣기」 — 호롱이 단계별 유추 코칭 인터랙티브 화면.
///
/// 가로 화면 전체를 여백 없이 깔끔하게 채우며, 왼쪽에 대표 문제와 지금까지
/// 학생이 직접 찾아낸 핵심 단서(누적), 오른쪽에 호롱이의 질문 · 선택지 · 맞춤 피드백을 배치한다.
library;

import 'package:flutter/material.dart';

import '../domain/elem_coaching.dart';
import 'elem_widgets.dart';
import 'elem_math_text.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

class ElemCoachingScreen extends StatefulWidget {
  const ElemCoachingScreen({
    super.key,
    required this.title,
    required this.script,
    this.finishLabel = '문제풀기',
  });

  final String title;
  final ElemCoachingScript script;
  final String finishLabel;

  @override
  State<ElemCoachingScreen> createState() => _ElemCoachingScreenState();
}

class _ElemCoachingScreenState extends State<ElemCoachingScreen> {
  int _stepIndex = 0;
  bool _showSummary = false;
  int? _selectedOption;
  final Set<int> _solvedSteps = <int>{};

  ElemCoachingStep get _step => widget.script.steps[_stepIndex];
  bool get _isCurrentSolved => _solvedSteps.contains(_stepIndex);

  void _pickOption(int index) {
    setState(() {
      _selectedOption = index;
      if (index == _step.correctIndex) {
        _solvedSteps.add(_stepIndex);
      }
    });
  }

  void _next() {
    if (_stepIndex + 1 < widget.script.steps.length) {
      setState(() {
        _stepIndex += 1;
        _selectedOption = _solvedSteps.contains(_stepIndex)
            ? widget.script.steps[_stepIndex].correctIndex
            : null;
      });
    } else {
      setState(() {
        _showSummary = true;
      });
    }
  }

  void _prev() {
    if (_showSummary) {
      setState(() {
        _showSummary = false;
        _selectedOption = _step.correctIndex;
      });
      return;
    }
    if (_stepIndex > 0) {
      setState(() {
        _stepIndex -= 1;
        _selectedOption = _solvedSteps.contains(_stepIndex)
            ? widget.script.steps[_stepIndex].correctIndex
            : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.script.steps.length;
    final progressLabel = _showSummary
        ? '핵심 전략 정리'
        : 'Step ${_stepIndex + 1} / $total';

    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: EyChrome.paper,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(progressLabel),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 44, child: _buildLeftProblemPane()),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 56,
                      child: _showSummary
                          ? _buildSummaryPane()
                          : _buildCoachingPane(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(String progressLabel) {
    return Row(
      children: [
        IconButton(
          key: const ValueKey('elem-coaching-back'),
          onPressed: () => Navigator.of(context).pop(false),
          icon: const Icon(Icons.arrow_back_rounded, color: EyChrome.ink),
          tooltip: '목록으로',
        ),
        const SizedBox(width: 4),
        Expanded(
          child: elemMathText(
            widget.title,
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Container(
          key: const ValueKey('elem-coaching-progress'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: EyChrome.seal.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: EyChrome.seal.withValues(alpha: 0.45)),
          ),
          child: Text(
            progressLabel,
            style: const TextStyle(
              color: EyChrome.seal,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftProblemPane() {
    final solvedIndices = _solvedSteps.toList()..sort();
    return EyPaperCard(
      key: const ValueKey('elem-coaching-problem-pane'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: EyChrome.seal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '대표 문제',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: elemMathText(
                  widget.script.problemTitle,
                  style: const TextStyle(
                    color: EyChrome.inkSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          elemMathText(
            widget.script.representativeProblem,
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (solvedIndices.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),
            const Text(
              '내가 찾아낸 풀이 단서',
              style: TextStyle(
                color: EyChrome.seal,
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            for (final idx in solvedIndices) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✓ ',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Expanded(
                      child: elemMathText(
                        widget.script.steps[idx].keyTakeaway,
                        style: const TextStyle(
                          color: EyChrome.ink,
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildCoachingPane() {
    final step = _step;
    final picked = _selectedOption;
    final isCorrectPick = picked != null && picked == step.correctIndex;
    final isWrongPick = picked != null && picked != step.correctIndex;
    final isLastStep = _stepIndex + 1 == widget.script.steps.length;

    return EyPaperCard(
      key: ValueKey('elem-coaching-step-$_stepIndex'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          elemMathText(
            step.title,
            style: const TextStyle(
              color: EyChrome.seal,
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5C88F)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '호롱이',
                        style: TextStyle(
                          color: EyChrome.seal,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      elemMathText(
                        step.horongPrompt,
                        style: const TextStyle(
                          color: EyChrome.ink,
                          fontSize: 15.5,
                          height: 1.48,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < step.options.length; i++)
                  _buildOptionButton(i, step.options[i], step.correctIndex),
                if (picked != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    key: const ValueKey('elem-coaching-feedback'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCorrectPick
                          ? const Color(0xFFEAF7EE)
                          : const Color(0xFFFFF2E6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCorrectPick
                            ? Colors.green.shade600
                            : Colors.deepOrange.shade400,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCorrectPick
                              ? '정확해요! 핵심 단서를 잡았어요'
                              : '잠깐! 이 길에는 함정이 있어요 — 다시 골라 볼까요?',
                          style: TextStyle(
                            color: isCorrectPick
                                ? Colors.green.shade800
                                : Colors.deepOrange.shade800,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        elemMathText(
                          step.options[picked].feedback,
                          style: const TextStyle(
                            color: EyChrome.ink,
                            fontSize: 14.5,
                            height: 1.45,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (isWrongPick) const SizedBox(height: 4),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_stepIndex > 0)
                OutlinedButton(
                  key: const ValueKey('elem-coaching-prev'),
                  style: elemOutlined(),
                  onPressed: _prev,
                  child: const Text('이전 단계'),
                ),
              const Spacer(),
              FilledButton(
                key: const ValueKey('elem-coaching-next'),
                style: elemFilled(),
                onPressed: _isCurrentSolved ? _next : null,
                child: Text(isLastStep ? '핵심 전략 보기' : '다음 단계'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int index, ElemCoachingOption opt, int correctIdx) {
    final isPicked = _selectedOption == index;
    final isRight = isPicked && index == correctIdx;
    final isWrong = isPicked && index != correctIdx;

    Color borderColor = EyChrome.inkSoft.withValues(alpha: 0.35);
    Color bgColor = Colors.white;
    if (isRight) {
      borderColor = Colors.green.shade600;
      bgColor = const Color(0xFFEAF7EE);
    } else if (isWrong) {
      borderColor = Colors.deepOrange.shade400;
      bgColor = const Color(0xFFFFF2E6);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        key: ValueKey('elem-coaching-option-$index'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _pickOption(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: isPicked ? 2 : 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isRight
                      ? Colors.green.shade600
                      : isWrong
                          ? Colors.deepOrange.shade500
                          : EyChrome.seal.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  opt.label,
                  style: TextStyle(
                    color: (isRight || isWrong) ? Colors.white : EyChrome.seal,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: elemMathText(
                  opt.text,
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryPane() {
    return EyPaperCard(
      key: const ValueKey('elem-coaching-summary'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '호롱이의 핵심 전략 한 줄 정리',
            style: TextStyle(
              color: EyChrome.seal,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8EC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5C88F)),
              ),
              child: SingleChildScrollView(
                child: elemMathText(
                  widget.script.finalSummary,
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: 16,
                    height: 1.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton(
                key: const ValueKey('elem-coaching-summary-prev'),
                style: elemOutlined(),
                onPressed: _prev,
                child: const Text('단계 다시 보기'),
              ),
              const Spacer(),
              FilledButton.icon(
                key: const ValueKey('elem-coaching-start-practice'),
                style: elemFilled(),
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.edit_note_rounded),
                label: Text(widget.finishLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
