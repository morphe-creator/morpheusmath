import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sequence_formula_hint.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 왼쪽 문제 영역 위 풀이요령 팝업 — 바깥 터치 시 닫힘
class SolutionHintPopup extends StatelessWidget {
  const SolutionHintPopup({
    super.key,
    required this.text,
    required this.onDismiss,
    this.diagram,
  });

  final String text;
  final VoidCallback onDismiss;
  final Widget? diagram;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stages = parseHorongHint(text);
    return Material(
      color: Colors.black.withValues(alpha: 0.52),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onDismiss,
        child: SafeArea(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                scaledSpacing(context, 12),
                scaledSpacing(context, 8),
                scaledSpacing(context, 36),
                scaledSpacing(context, 8),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: scaled(context, 320).clamp(220.0, 400.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (stages == null)
                      SequenceFormulaHint(text: text)
                    else
                      _HorongGuidePanel(stages: stages, onDismiss: onDismiss),
                    ?diagram,
                    SizedBox(height: scaledSpacing(context, 8)),
                    Text(
                      l10n.solutionHintTapToClose,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: scaledFont(context, 10),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HorongGuidePanel extends StatefulWidget {
  const _HorongGuidePanel({required this.stages, required this.onDismiss});
  final List<String> stages;
  final VoidCallback onDismiss;
  @override
  State<_HorongGuidePanel> createState() => _HorongGuidePanelState();
}

class _HorongGuidePanelState extends State<_HorongGuidePanel> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    const titles = ['먼저 생각해 봐요', '기존 풀이와 무엇이 다를까요?', '한 단계씩 풀어봐요', '풀이 확인'];
    const next = ['궁금해요', '첫 단계 보기', '풀이 끝까지 보기'];
    return Card(
      color: const Color(0xFF173044),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '호롱이 · ${titles[_index]}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.stages[_index],
              key: ValueKey('horong-guide-step-$_index'),
              style: const TextStyle(color: Colors.white, height: 1.45),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (_index > 0)
                  TextButton(
                    onPressed: () => setState(() => _index--),
                    child: const Text(
                      '이전 설명',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                TextButton(
                  onPressed: widget.onDismiss,
                  child: const Text(
                    '직접 풀기',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                if (_index < next.length)
                  FilledButton(
                    onPressed: () => setState(() => _index++),
                    child: Text(next[_index]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
