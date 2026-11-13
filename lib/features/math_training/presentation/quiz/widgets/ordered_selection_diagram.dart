import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

enum OrderedSelectionVisual { people, colors, cards, numbers, generic }

class OrderedSelectionDiagramData {
  const OrderedSelectionDiagramData({
    required this.title,
    required this.candidates,
    required this.slots,
    required this.visual,
  });

  final String title;
  final List<String> candidates;
  final List<String> slots;
  final OrderedSelectionVisual visual;

  int get firstChoices => candidates.length;
  int get remainingChoices => candidates.length - 1;
}

class OrderedSelectionDiagram extends StatelessWidget {
  const OrderedSelectionDiagram({super.key, required this.data});

  final OrderedSelectionDiagramData data;

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFFFFD54F);
    return Container(
      margin: EdgeInsets.only(top: scaledSpacing(context, 10)),
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF2B2347).withValues(alpha: 0.86),
            const Color(0xFF143149).withValues(alpha: 0.84),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.title,
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 12.5).clamp(11.0, 14.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          Wrap(
            spacing: scaledSpacing(context, 6),
            runSpacing: scaledSpacing(context, 6),
            children: [
              for (var i = 0; i < data.candidates.length; i++)
                _CandidateChip(
                  label: data.candidates[i],
                  index: i,
                  visual: data.visual,
                ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          Row(
            children: [
              Expanded(
                child: _SelectionSlot(
                  label: data.slots.first,
                  helper: '${data.firstChoices}가지',
                  highlighted: true,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: scaledSpacing(context, 6),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white.withValues(alpha: 0.65),
                  size: scaled(context, 20),
                ),
              ),
              Expanded(
                child: _SelectionSlot(
                  label: data.slots.length > 1 ? data.slots[1] : '두 번째',
                  helper: '남은 ${data.remainingChoices}가지',
                  highlighted: false,
                ),
              ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Text(
            '먼저 뽑은 것은 다시 쓸 수 없으므로 두 번째 선택지는 하나 줄어듭니다.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: scaled(context, 11).clamp(10.0, 12.0),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateChip extends StatelessWidget {
  const _CandidateChip({
    required this.label,
    required this.index,
    required this.visual,
  });

  final String label;
  final int index;
  final OrderedSelectionVisual visual;

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFE57373),
      const Color(0xFF64B5F6),
      const Color(0xFFFFD54F),
      const Color(0xFF81C784),
      const Color(0xFFBA68C8),
      const Color(0xFFFFB74D),
    ];
    final isColor = visual == OrderedSelectionVisual.colors;
    final isCard =
        visual == OrderedSelectionVisual.cards ||
        visual == OrderedSelectionVisual.numbers;
    final size = scaled(context, 34).clamp(28.0, 40.0).toDouble();
    final fill = isColor
        ? colors[index % colors.length]
        : isCard
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF546E7A).withValues(alpha: 0.88);
    final textColor = isColor || !isCard
        ? Colors.white
        : const Color(0xFF263238);

    return Container(
      width: isCard ? size * 0.82 : size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: isCard ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: isCard ? BorderRadius.circular(8) : null,
        border: Border.all(color: Colors.white.withValues(alpha: 0.34)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child:
          visual == OrderedSelectionVisual.people ||
              visual == OrderedSelectionVisual.generic
          ? Icon(
              Icons.person_rounded,
              color: textColor,
              size: scaled(context, 19),
            )
          : Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                fontSize: scaled(context, 12).clamp(10.5, 13.5),
              ),
            ),
    );
  }
}

class _SelectionSlot extends StatelessWidget {
  const _SelectionSlot({
    required this.label,
    required this.helper,
    required this.highlighted,
  });

  final String label;
  final String helper;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted
        ? const Color(0xFFFFD54F)
        : const Color(0xFF80DEEA);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 8),
        vertical: scaledSpacing(context, 8),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.48)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: scaled(context, 12).clamp(10.5, 13.5),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 3)),
          Text(
            helper,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: scaled(context, 11).clamp(10.0, 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
