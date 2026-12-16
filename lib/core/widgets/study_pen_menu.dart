import 'package:flutter/material.dart';

/// Shared pen palette for paper and transparent study overlays.
enum StudyPen {
  black('검정', Color(0xFF1A2332)),
  red('빨강', Color(0xFFC62828)),
  yellow('노랑', Color(0xFF9C6800)),
  blue('파랑', Color(0xFF1565C0));

  const StudyPen(this.label, this.ink);
  final String label;
  final Color ink;
}

/// One toolbar slot; the palette opens above the page instead of widening it.
class StudyPenMenu extends StatelessWidget {
  const StudyPenMenu({
    super.key,
    required this.value,
    required this.onChanged,
    this.isPenActive = true,
    this.enabled = true,
  });

  final StudyPen value;
  final ValueChanged<StudyPen> onChanged;
  final bool isPenActive;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<StudyPen>(
      tooltip: '펜 색상: ${value.label}',
      enabled: enabled,
      initialValue: value,
      padding: EdgeInsets.zero,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final pen in StudyPen.values)
          CheckedPopupMenuItem(
            key: ValueKey('study-pen-${pen.name}'),
            checked: value == pen && isPenActive,
            value: pen,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: pen.ink, size: 16),
                const SizedBox(width: 8),
                Flexible(child: Text(pen.label)),
              ],
            ),
          ),
      ],
      child: SizedBox(
        width: 42,
        height: 36,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isPenActive && enabled
                ? value.ink.withValues(alpha: 0.10)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.edit_rounded,
            size: 19,
            color: enabled ? value.ink : null,
          ),
        ),
      ),
    );
  }
}
