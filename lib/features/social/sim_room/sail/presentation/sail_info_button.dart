/// 「ⓘ」 정보 버튼: 한 화면에는 핵심 정보만 두고, 세부 설명·공식·팁은 눌러서 팝업으로 봐요(12-03 확정 원칙).
library;

import 'package:flutter/material.dart';

import 'sail_theme.dart';

/// 작은 ⓘ 버튼. 누르면 [title]과 [lines]를 담은 팝업을 띄워요.
class SailInfoButton extends StatelessWidget {
  const SailInfoButton({super.key, required this.title, required this.lines, this.size = 18});
  final String title;
  final List<String> lines;
  final double size;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: '$title 설명',
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        onPressed: () => showSailInfo(context, title, lines),
        icon: Icon(Icons.info_outline_rounded, size: size, color: SailColors.holo),
      );
}

Future<void> showSailInfo(BuildContext context, String title, List<String> lines) => showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('sail-info-dialog'),
        backgroundColor: SailColors.glassDeep,
        title: Row(children: [
          const Icon(Icons.info_outline_rounded, color: SailColors.holo, size: 20),
          const SizedBox(width: 6),
          Expanded(child: Text(title, style: kSailTitle.copyWith(fontSize: 17))),
        ]),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $l', style: kSailBody),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('sail-info-close'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('알겠어요'),
          ),
        ],
      ),
    );
