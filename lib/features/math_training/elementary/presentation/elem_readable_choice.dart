import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Readable text-only option for opt-in lessons. Expanding text never selects it.
class ElemReadableChoice extends StatelessWidget {
  const ElemReadableChoice({
    super.key,
    required this.text,
    required this.style,
    required this.horizontalSpace,
    required this.buildOption,
  });

  final String text;
  final TextStyle style;
  final double horizontalSpace;
  final Widget Function(Widget label) buildOption;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final direction = Directionality.of(context);
        final scaler = MediaQuery.textScalerOf(context);
        final locale = Localizations.maybeLocaleOf(context);
        final resolvedStyle = DefaultTextStyle.of(
          context,
        ).style.merge(style).copyWith(inherit: false);
        final painter =
            TextPainter(
              text: TextSpan(text: text, style: resolvedStyle),
              textDirection: direction,
              textScaler: scaler,
              locale: locale,
              maxLines: 3,
              ellipsis: '…',
            )..layout(
              maxWidth: math.max(0, constraints.maxWidth - horizontalSpace),
            );
        final clipped = painter.didExceedMaxLines;
        painter.dispose();
        final option = buildOption(
          Text(
            text,
            style: resolvedStyle,
            locale: locale,
            textScaler: scaler,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
          ),
        );
        if (!clipped) return option;
        return Row(
          children: [
            Expanded(child: option),
            IconButton(
              tooltip: '보기 전체 읽기',
              color: style.color,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  scrollable: true,
                  title: const Text('보기 전체 읽기'),
                  content: SelectableText(
                    text,
                    textScaler: scaler,
                    style: resolvedStyle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('닫기'),
                    ),
                  ],
                ),
              ),
              icon: const Icon(Icons.unfold_more_rounded),
            ),
          ],
        );
      },
    );
  }
}
