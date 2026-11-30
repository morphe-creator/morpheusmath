import 'package:flutter/material.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_glyph_view.dart';

const _ink = Color(0xFF2F2A21);
const _card = Color(0xFFFFF9EC);
const _line = Color(0xFFD4BE91);
const _seal = Color(0xFF9A531D);
const _shadow = Color(0x3D4A2C12);

/// 다른 것 찾기는 지문 칸이 곧 보기이므로, 보기에 한 칸씩 나눠 그린다.
List<IqVisualSpec?>? iqDisplayChoiceVisuals(IqItem item) {
  if (item.choiceVisuals != null &&
      item.choiceVisuals!.length == item.choices.length) {
    return item.choiceVisuals;
  }
  if (item.typeId == 'odd_one' &&
      item.visual != null &&
      item.visual!.cells.length == item.choices.length) {
    return [
      for (final cell in item.visual!.cells)
        IqVisualSpec(kind: 'row', cells: [cell], columns: 1),
    ];
  }
  return null;
}

/// 다른 것 찾기는 왼쪽 지문에 네 칸을 다시 그리지 않는다.
bool iqShowsStemVisual(IqItem item) =>
    item.visual != null && item.typeId != 'odd_one';

class IqQuestionView extends StatelessWidget {
  const IqQuestionView({
    super.key,
    required this.item,
    required this.onPick,
  });

  final IqItem item;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final sideBySide =
            box.maxWidth >= 700 || box.maxWidth > box.maxHeight;
        final question = _QuestionPane(item: item);
        final choices = _ChoicesGrid(item: item, onPick: onPick);
        if (sideBySide) {
          return Row(
            key: const ValueKey('iq-question-view'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: question),
              const SizedBox(width: 14),
              Expanded(flex: 4, child: choices),
            ],
          );
        }
        return Column(
          key: const ValueKey('iq-question-view'),
          children: [
            Expanded(flex: 5, child: question),
            const SizedBox(height: 10),
            Expanded(flex: 5, child: choices),
          ],
        );
      },
    );
  }
}

class _QuestionPane extends StatelessWidget {
  const _QuestionPane({required this.item});

  final IqItem item;

  @override
  Widget build(BuildContext context) {
    final showVisual = iqShowsStemVisual(item);
    return Container(
      key: const ValueKey('iq-question-pane'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(color: _shadow, blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.stem,
            key: const ValueKey('iq-question-stem'),
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          if (showVisual) ...[
            const SizedBox(height: 10),
            Expanded(
              child: _FittedBoard(
                key: const ValueKey('iq-question-visual'),
                spec: item.visual!,
                cell: 72,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChoicesGrid extends StatelessWidget {
  const _ChoicesGrid({required this.item, required this.onPick});

  final IqItem item;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final visuals = iqDisplayChoiceVisuals(item);
    Widget cell(int i) => _ChoiceCard(
          index: i,
          label: item.choices[i],
          visual: (visuals != null && i < visuals.length) ? visuals[i] : null,
          usesSlotLabels: item.usesSlotLabels,
          onPick: onPick,
        );
    return Column(
      key: const ValueKey('iq-choices-grid'),
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cell(0)),
              const SizedBox(width: 10),
              Expanded(child: cell(1)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cell(2)),
              const SizedBox(width: 10),
              Expanded(child: cell(3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.index,
    required this.label,
    required this.visual,
    required this.usesSlotLabels,
    required this.onPick,
  });

  final int index;
  final String label;
  final IqVisualSpec? visual;
  final bool usesSlotLabels;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _card,
      elevation: 2,
      shadowColor: _shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        key: ValueKey('iq-choice-$index'),
        borderRadius: BorderRadius.circular(14),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return const Color(0x339A531D);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)) {
            return const Color(0x1A9A531D);
          }
          return null;
        }),
        onTap: () => onPick(index),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _circle(index),
                style: const TextStyle(
                  color: _seal,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: visual != null
                    ? _FittedBoard(
                        key: ValueKey('iq-choice-visual-$index'),
                        spec: visual!,
                        cell: 56,
                      )
                    : Center(
                        child: Text(
                          usesSlotLabels ? '' : label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            height: 1.2,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _circle(int index) {
    const marks = ['①', '②', '③', '④'];
    if (index >= 0 && index < marks.length) return marks[index];
    return '${index + 1}';
  }
}

class _FittedBoard extends StatelessWidget {
  const _FittedBoard({
    super.key,
    required this.spec,
    required this.cell,
  });

  final IqVisualSpec spec;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) {
          return const SizedBox.shrink();
        }
        return SizedBox(
          width: w,
          height: h,
          child: FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.center,
            child: IqVisualBoard(spec: spec, size: cell),
          ),
        );
      },
    );
  }
}
