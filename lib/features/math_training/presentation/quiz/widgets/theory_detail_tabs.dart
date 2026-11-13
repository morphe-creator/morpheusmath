import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_scroll_more_hint.dart';

/// 개념정리 오른쪽 칸.
///
/// 설명 문장과 그래프가 함께 있으면 탭으로 나눠 겹치지 않게 한다.
/// - 둘 다 있으면: [설명] [그래프] (기본 = 설명)
/// - 그래프만: 탭 없이 그래프
/// - 설명만: 탭 없이 본문
class TheoryDetailPane extends StatefulWidget {
  const TheoryDetailPane({
    super.key,
    required this.prose,
    this.graph,
    this.example,
    required this.titleColor,
    required this.bodyColor,
    this.title = '설명 · 이해하기',
  });

  final String prose;
  final Widget? graph;
  final String? example;
  final Color titleColor;
  final Color bodyColor;
  final String title;

  @override
  State<TheoryDetailPane> createState() => _TheoryDetailPaneState();
}

class _TheoryDetailPaneState extends State<TheoryDetailPane> {
  int _tab = 0; // 0 = 설명, 1 = 그래프

  @override
  Widget build(BuildContext context) {
    final extracted = TheoryDiagramMarker.extract(widget.prose);
    final prose = extracted.prose;
    final hasProse = TheoryDiagramMarker.isSubstantialProse(prose);
    final hasGraph = widget.graph != null;
    final hasExample = widget.example?.trim().isNotEmpty == true;
    final exampleLabel = hasExample &&
            widget.example!.trimLeft().startsWith('【풀이】')
        ? '풀이'
        : '예시';

    if (hasGraph && !hasProse) {
      return _framed(context, child: widget.graph!);
    }
    if ((!hasGraph && !hasExample) || !hasProse) {
      return _framed(
        context,
        child: _proseColumn(context, prose.isEmpty ? widget.prose : prose),
      );
    }

    return _framed(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              scaledSpacing(context, 8),
              scaledSpacing(context, 6),
              scaledSpacing(context, 8),
              0,
            ),
            child: Row(
              children: [
                _tabChip(context, 0, '설명'),
                if (hasExample) ...[
                  SizedBox(width: scaledSpacing(context, 6)),
                  _tabChip(context, 1, exampleLabel),
                ],
                if (hasGraph) ...[
                  SizedBox(width: scaledSpacing(context, 6)),
                  _tabChip(context, hasExample ? 2 : 1, '그래프'),
                ],
              ],
            ),
          ),
          Expanded(
            child: _tab == 0
                ? _proseColumn(context, prose, showTitle: false)
                : hasExample && _tab == 1
                ? _proseColumn(context, widget.example!, showTitle: false)
                : widget.graph!,
          ),
        ],
      ),
    );
  }

  Widget _tabChip(BuildContext context, int index, String label) {
    final selected = _tab == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: scaledSpacing(context, 10),
            vertical: scaledSpacing(context, 5),
          ),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? widget.titleColor : Colors.white24,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? widget.titleColor : Colors.white70,
              fontSize: scaledFont(context, 13.5),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _framed(BuildContext context, {required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fill = constraints.hasBoundedHeight &&
            constraints.maxHeight < double.infinity;
        return Container(
          width: fill ? constraints.maxWidth : null,
          height: fill ? constraints.maxHeight : null,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: child,
        );
      },
    );
  }

  Widget _proseColumn(BuildContext context, String body, {bool showTitle = true}) {
    final titleStyle = TextStyle(
      color: widget.titleColor,
      fontSize: scaledFont(context, 16),
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
    );
    final bodyStyle = TextStyle(
      color: widget.bodyColor,
      fontSize: scaledFont(context, 16.5),
      height: 1.5,
      fontWeight: FontWeight.w600,
    );
    return TheoryScrollMoreHint(
      padding: EdgeInsets.all(scaledSpacing(context, 8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle) ...[
            Text(widget.title, style: titleStyle),
            SizedBox(height: scaledSpacing(context, 6)),
          ],
          ...body.split('\n').map((line) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: BoxAwareMathText(
                text: line.isEmpty ? ' ' : line,
                style: bodyStyle,
              ),
            );
          }),
        ],
      ),
    );
  }
}
