/// 교과서 기초 코스(문형·회화) 공용 문장·대화 Step 템플릿.
///
/// 가나·한자 수학 템플릿([SecondLanguageStepTemplate])의 디자인을 계승한다.
/// - 하단 Step 바: [이전] [Step 1 핵심 단어] [Step 2 상황 대화]
///   [Step 3 핵심 문형 · 실수 교정] [Step 4 문장 조합] [Step 5 확인 퀴즈] [다음]
/// - 기본(오른손잡이): 왼쪽 학습 영역 · 오른쪽 호롱이 순차 설명 (왼손잡이면 좌우 반전).
/// - 폭이 좁은 세로 화면에서는 [학습] / [호롱이 설명] 탭으로 전환한다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/study_learning_layout.dart';

export 'package:morpheusmath/features/second_language/presentation/widgets/study_learning_layout.dart'
    show HorongSpeechBubble;

/// 하단 Step 바에 표시하는 기본 5단계 이름.
const sentenceStepLabels = <String>[
  'Step 1 핵심 단어',
  'Step 2 상황 대화',
  'Step 3 핵심 문형 · 실수 교정',
  'Step 4 문장 조합',
  'Step 5 확인 퀴즈',
];

class SentenceStepTemplate extends StatefulWidget {
  const SentenceStepTemplate({
    super.key,
    required this.stepIndex,
    required this.onStepChanged,
    required this.leftHanded,
    required this.accentColor,
    required this.leftBuilder,
    required this.rightBuilder,
    this.stepLabels = sentenceStepLabels,
    this.completedSteps = const {},
    this.onFinish,
    this.leftBanner,
    this.rightBanner,
  });

  final int stepIndex;
  final ValueChanged<int> onStepChanged;
  final bool leftHanded;
  final Color accentColor;

  /// 왼쪽 학습 영역.
  final WidgetBuilder leftBuilder;

  /// 오른쪽 호롱이 순차 설명 영역.
  final WidgetBuilder rightBuilder;
  final List<String> stepLabels;
  final Set<int> completedSteps;

  /// 마지막 Step에서 [완료]를 눌렀을 때.
  final VoidCallback? onFinish;
  final String? leftBanner;
  final String? rightBanner;

  @override
  State<SentenceStepTemplate> createState() => _SentenceStepTemplateState();
}

class _SentenceStepTemplateState extends State<SentenceStepTemplate> {
  int _portraitTab = 0;

  int get _last => widget.stepLabels.length - 1;
  bool get _isLast => widget.stepIndex >= _last;

  void _go(int next) {
    if (next < 0 || next > _last) return;
    setState(() => _portraitTab = 0);
    widget.onStepChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 680) return _buildPortraitBody();
              return _buildLandscapeBody();
            },
          ),
        ),
        _buildBottomStepBar(),
      ],
    );
  }

  Widget _panel({
    required Key key,
    required String banner,
    required Color bannerColor,
    required Widget child,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paperCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SecondLanguageChrome.line, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: bannerColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              banner,
              style: TextStyle(
                color: bannerColor,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _left(BuildContext context) => _panel(
    key: const ValueKey('sentence-step-study-panel'),
    banner: widget.leftBanner ?? widget.stepLabels[widget.stepIndex],
    bannerColor: widget.accentColor,
    child: widget.leftBuilder(context),
  );

  Widget _right(BuildContext context) => _panel(
    key: const ValueKey('sentence-step-explain-panel'),
    banner: widget.rightBanner ?? '호롱이의 설명',
    bannerColor: SecondLanguageChrome.teacherName,
    child: widget.rightBuilder(context),
  );

  Widget _buildLandscapeBody() {
    final study = _left(context);
    final explain = _right(context);
    final children = widget.leftHanded
        ? <Widget>[
            Expanded(flex: 45, child: explain),
            const SizedBox(width: 12),
            Expanded(flex: 55, child: study),
          ]
        : <Widget>[
            Expanded(flex: 55, child: study),
            const SizedBox(width: 12),
            Expanded(flex: 45, child: explain),
          ];
    return Padding(
      key: ValueKey(
        widget.leftHanded
            ? 'sentence-step-layout-left-handed'
            : 'sentence-step-layout-right-handed',
      ),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _portraitTabButton(String label, int index) {
    final selected = _portraitTab == index;
    return Material(
      color: selected ? widget.accentColor : SecondLanguageChrome.paperDeep,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _portraitTab = index),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : SecondLanguageChrome.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortraitBody() {
    return Padding(
      key: const ValueKey('sentence-step-layout-portrait'),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _portraitTabButton('학습', 0)),
              const SizedBox(width: 8),
              Expanded(child: _portraitTabButton('호롱이 설명', 1)),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _portraitTab == 0 ? _left(context) : _right(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomStepBar() {
    final canPrev = widget.stepIndex > 0;
    final canNext = !_isLast || widget.onFinish != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      color: SecondLanguageChrome.paper,
      child: Row(
        children: [
          OutlinedButton(
            key: const ValueKey('sentence-step-prev'),
            style:
                SecondLanguageChrome.outlinedButtonStyle(
                  foreground: SecondLanguageChrome.seal,
                ).copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
            onPressed: canPrev ? () => _go(widget.stepIndex - 1) : null,
            child: const Text('이전', style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < widget.stepLabels.length; i++) ...[
                    _StepChip(
                      key: ValueKey('sentence-step-chip-$i'),
                      label: widget.stepLabels[i],
                      selected: widget.stepIndex == i,
                      completed: widget.completedSteps.contains(i),
                      onTap: () => _go(i),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const ValueKey('sentence-step-next'),
            style:
                SecondLanguageChrome.filledButtonStyle(
                  background: SecondLanguageChrome.seal,
                ).copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  minimumSize: const WidgetStatePropertyAll(Size(84, 40)),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
            onPressed: !canNext
                ? null
                : _isLast
                ? widget.onFinish
                : () => _go(widget.stepIndex + 1),
            child: Text(_isLast ? '완료' : '다음', style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    super.key,
    required this.label,
    required this.selected,
    required this.completed,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? SecondLanguageChrome.seal
        : completed
        ? SecondLanguageChrome.doneBg
        : SecondLanguageChrome.paperDeep;
    final fg = selected
        ? Colors.white
        : completed
        ? SecondLanguageChrome.doneInk
        : SecondLanguageChrome.ink;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? SecondLanguageChrome.seal
                  : completed
                  ? SecondLanguageChrome.doneInk.withValues(alpha: 0.45)
                  : SecondLanguageChrome.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (completed && !selected) ...[
                Icon(Icons.check_rounded, size: 16, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
