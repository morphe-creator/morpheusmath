import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_generators/quadratic.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_layout.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_models.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_chrome.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_math_text.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/widgets/function_curve_painter.dart';

class GraphPracticeScreen extends StatefulWidget {
  const GraphPracticeScreen.quadratic({super.key})
    : kind = GraphLabKind.quadratic;

  final GraphLabKind kind;

  @override
  State<GraphPracticeScreen> createState() => _GraphPracticeScreenState();
}

class _GraphPracticeScreenState extends State<GraphPracticeScreen> {
  late List<GraphPracticeItem> _items;
  var _index = 0;
  int? _selectedIndex;
  var _revealed = false;
  var _correct = 0;
  var _completed = false;

  GraphPracticeItem get _item => _items[_index];

  @override
  void initState() {
    super.initState();
    _items = _createItems();
  }

  List<GraphPracticeItem> _createItems() {
    if (widget.kind == GraphLabKind.quadratic) {
      return QuadraticGraphPracticeGenerator.generate(
        setIndex: DateTime.now().day,
        count: 10,
      );
    }
    return const [];
  }

  void _select(int index) {
    if (_revealed || _completed) return;
    setState(() => _selectedIndex = index);
  }

  void _confirm() {
    if (_selectedIndex == null || _revealed) return;
    setState(() {
      _revealed = true;
      if (_selectedIndex == _item.answerIndex) _correct++;
    });
  }

  void _next() {
    if (!_revealed) return;
    if (_index >= _items.length - 1) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index++;
      _selectedIndex = null;
      _revealed = false;
    });
  }

  void _restart() {
    setState(() {
      _items = _createItems();
      _index = 0;
      _selectedIndex = null;
      _revealed = false;
      _correct = 0;
      _completed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF040610),
      body: StarryBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              final plan = graphPracticeLayout(size);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: plan.outerPadding),
                child: Column(
                  children: [
                    _PracticeTopBar(
                      title: '${widget.kind.titleKo} · 연습문제',
                      current: _completed ? _items.length : _index + 1,
                      total: _items.length,
                      onBack: () {
                        if (context.canPop()) context.pop();
                      },
                    ),
                    SizedBox(height: plan.progressRailHeight),
                    Expanded(
                      child: _completed
                          ? _CompletionPanel(
                              correct: _correct,
                              total: _items.length,
                              onRestart: _restart,
                              onBack: () {
                                if (context.canPop()) context.pop();
                              },
                            )
                          : _buildResponsiveBody(plan),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveBody(GraphPracticeLayout plan) {
    final landscape = plan.size.width > plan.size.height * 1.15;
    if (!landscape) {
      return _PortraitPractice(
        item: _item,
        selectedIndex: _selectedIndex,
        revealed: _revealed,
        onSelect: _select,
        onConfirm: _confirm,
        onNext: _next,
        correct: _correct,
      );
    }

    final rightWidth = (plan.choiceSize * 2 + plan.choiceGap).clamp(
      240.0,
      plan.size.width * 0.52,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _QuestionPanel(
            item: _item,
            revealed: _revealed,
            selectedIndex: _selectedIndex,
            onConfirm: _confirm,
            onNext: _next,
          ),
        ),
        SizedBox(width: plan.panelGap),
        SizedBox(
          width: rightWidth,
          child: _ChoiceGrid(
            item: _item,
            selectedIndex: _selectedIndex,
            revealed: _revealed,
            onSelect: _select,
          ),
        ),
      ],
    );
  }
}

class _PracticeTopBar extends StatelessWidget {
  const _PracticeTopBar({
    required this.title,
    required this.current,
    required this.total,
    required this.onBack,
  });

  final String title;
  final int current;
  final int total;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : current / total;
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          IconButton(
            tooltip: '뒤로',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: GraphLabChrome.ink,
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: GraphLabChrome.ink,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(
            width: 180,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$current / $total',
                  style: const TextStyle(
                    color: GraphLabChrome.inkDim,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: progress.clamp(0, 1),
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation(
                      GraphLabChrome.curve,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionPanel extends StatelessWidget {
  const _QuestionPanel({
    required this.item,
    required this.revealed,
    required this.selectedIndex,
    required this.onConfirm,
    required this.onNext,
  });

  final GraphPracticeItem item;
  final bool revealed;
  final int? selectedIndex;
  final VoidCallback onConfirm;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final live = revealed ? item.after : item.before;
    return Container(
      decoration: GraphLabChrome.panel(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GraphLabMathText(
            expression: item.prompt,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GraphLabChrome.ink,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          _LegendRow(revealed: revealed, item: item),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: GraphLabChrome.plotFrame(),
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: FunctionCurvePainter(
                  kind: item.kind,
                  params: live,
                  ghost: revealed ? item.before : null,
                  ghostOpacity: revealed ? 1 : 0,
                  showGuide: false,
                  revealAfter: true,
                  referenceParams: graphPracticeReference(
                    item.kind,
                    item.type,
                    item.before,
                    isMovement: _isMovement(item),
                  ),
                  showTickLabels: true,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 96,
            child: revealed
                ? _ExplanationArea(
                    explanation: item.explanation,
                    onNext: onNext,
                  )
                : Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '그래프의 모양과 꼭짓점이 어떻게 달라지는지 살펴보세요.',
                          style: TextStyle(
                            color: GraphLabChrome.inkDim,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 130,
                        child: GraphLabAccentButton(
                          label: '확인',
                          onPressed: selectedIndex == null ? null : onConfirm,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({
    required this.item,
    required this.selectedIndex,
    required this.revealed,
    required this.onSelect,
  });

  final GraphPracticeItem item;
  final int? selectedIndex;
  final bool revealed;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: item.choices.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final choice = item.choices[index];
        final selected = selectedIndex == index;
        final correct = index == item.answerIndex;
        final borderColor = revealed
            ? correct
                  ? const Color(0xFF66BB6A)
                  : selected
                  ? const Color(0xFFEF5350)
                  : Colors.white.withValues(alpha: 0.18)
            : selected
            ? const Color(0xFFFFF176)
            : Colors.white.withValues(alpha: 0.18);
        return InkWell(
          onTap: revealed ? null : () => onSelect(index),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: selected ? 0.12 : 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: selected ? 2.5 : 1.2,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 10,
                  top: 10,
                  child: _ChoiceBadge(index: index, color: borderColor),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 42, 14, 12),
                    child: choice.isGraph
                        ? CustomPaint(
                            painter: FunctionCurvePainter(
                              kind: item.kind,
                              params: choice.params!,
                              showGuide: false,
                              compact: true,
                              showTickLabels: false,
                              showMarks: false,
                              referenceParams: graphPracticeReference(
                                item.kind,
                                item.type,
                                item.before,
                                isMovement: _isMovement(item),
                              ),
                            ),
                            child: const SizedBox.expand(),
                          )
                        : Center(
                            child: GraphLabMathText(
                              expression: choice.text!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: GraphLabChrome.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                          ),
                  ),
                ),
                if (revealed && (correct || selected))
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Icon(
                      correct ? Icons.check_circle : Icons.cancel,
                      color: correct
                          ? const Color(0xFF66BB6A)
                          : const Color(0xFFEF5350),
                    ),
                  ),
                if (revealed && choice.isGraph)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: GraphLabMathText(
                      expression: choice.params!.equation(item.kind),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GraphLabChrome.inkDim,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChoiceBadge extends StatelessWidget {
  const _ChoiceBadge({required this.index, required this.color});

  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Text(
        '${index + 1}',
        style: TextStyle(color: color, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.revealed, required this.item});

  final bool revealed;
  final GraphPracticeItem item;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        _Legend(
          label: revealed ? '실선: 바꾼 뒤' : '실선: 지금',
          color: GraphLabChrome.curve,
        ),
        if (revealed)
          const _Legend(label: '긴 점선: 바꾸기 전', color: GraphLabChrome.ghost),
        _Legend(
          label: _isMovement(item) ? '짧은 점선: 바꾸기 전' : '짧은 점선: a = 1 기준',
          color: Colors.white,
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(color: color.withValues(alpha: 0.78), fontSize: 12),
    );
  }
}

class _ExplanationArea extends StatelessWidget {
  const _ExplanationArea({required this.explanation, required this.onNext});

  final String explanation;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GraphLabMathText(
            expression: explanation,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GraphLabChrome.ink,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 130,
          child: GraphLabAccentButton(label: '다음', onPressed: onNext),
        ),
      ],
    );
  }
}

class _PortraitPractice extends StatelessWidget {
  const _PortraitPractice({
    required this.item,
    required this.selectedIndex,
    required this.revealed,
    required this.onSelect,
    required this.onConfirm,
    required this.onNext,
    required this.correct,
  });

  final GraphPracticeItem item;
  final int? selectedIndex;
  final bool revealed;
  final ValueChanged<int> onSelect;
  final VoidCallback onConfirm;
  final VoidCallback onNext;
  final int correct;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Icon(
            Icons.screen_rotation_alt_rounded,
            color: GraphLabChrome.curve,
            size: 42,
          ),
          const SizedBox(height: 12),
          const Text(
            '태블릿 가로 화면에서 연습해 주세요.',
            style: TextStyle(
              color: GraphLabChrome.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '가로로 돌리면 그래프와 보기를 한눈에 볼 수 있습니다.',
            style: TextStyle(color: GraphLabChrome.inkDim),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 520,
            child: _QuestionPanel(
              item: item,
              revealed: revealed,
              selectedIndex: selectedIndex,
              onConfirm: onConfirm,
              onNext: onNext,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 360,
            child: _ChoiceGrid(
              item: item,
              selectedIndex: selectedIndex,
              revealed: revealed,
              onSelect: onSelect,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionPanel extends StatelessWidget {
  const _CompletionPanel({
    required this.correct,
    required this.total,
    required this.onRestart,
    required this.onBack,
  });

  final int correct;
  final int total;
  final VoidCallback onRestart;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(28),
        decoration: GraphLabChrome.panel(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFFFF176),
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              '연습 세트 완료',
              style: TextStyle(
                color: GraphLabChrome.ink,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$total문제 중 $correct문제를 맞혔어요.',
              style: const TextStyle(
                color: GraphLabChrome.inkDim,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GraphLabOutlinedButton(
                    label: '연구소로',
                    onPressed: onBack,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GraphLabAccentButton(
                    label: '다시 풀기',
                    onPressed: onRestart,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

bool _isMovement(GraphPracticeItem item) {
  return (item.after.p - item.before.p).abs() > 1e-9 ||
      (item.after.q - item.before.q).abs() > 1e-9;
}
