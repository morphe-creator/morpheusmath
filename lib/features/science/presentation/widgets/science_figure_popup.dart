import 'package:flutter/material.dart';

/// 문항 그림 팝업의 색. 흰 종이 위 짙은 글자(AA 이상).
abstract final class ScienceFigurePopupColors {
  ScienceFigurePopupColors._();

  static const paper = Color(0xFFFFFDF7);
  static const ink = Color(0xFF1F2430);
  static const action = Color(0xFF2B3A55);
  static const onAction = Colors.white;
}

/// 문항 그림 팝업. 본문에는 그림을 그리지 않고 [도형 보기]로만 연다.
/// 팝업은 화면 안(가로 80%, 세로 92%)으로 제한하고 그림은 비율을 지켜 줄인다.
Future<void> showScienceFigurePopup(
  BuildContext context, {
  required String asset,
  String caption = '',
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      return Dialog(
        key: const ValueKey('science-figure-dialog'),
        backgroundColor: ScienceFigurePopupColors.paper,
        insetPadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: size.width * 0.8,
            maxHeight: size.height * 0.92,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: ColoredBox(
                    color: Colors.white,
                    child: Image.asset(
                      asset,
                      key: const ValueKey('science-figure-image'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          '그림을 불러오지 못했어요.',
                          style: TextStyle(color: ScienceFigurePopupColors.ink),
                        ),
                      ),
                    ),
                  ),
                ),
                if (caption.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    caption,
                    key: const ValueKey('science-figure-caption'),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ScienceFigurePopupColors.ink,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    key: const ValueKey('science-figure-close'),
                    style: FilledButton.styleFrom(
                      backgroundColor: ScienceFigurePopupColors.action,
                      foregroundColor: ScienceFigurePopupColors.onAction,
                    ),
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text(
                      '닫기',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// [도형 보기] 버튼. 글자·테두리는 놓이는 면의 on 색([foreground])을 쓴다.
class ScienceFigureButton extends StatelessWidget {
  const ScienceFigureButton({
    super.key,
    required this.asset,
    required this.foreground,
    this.caption = '',
    this.border,
  });

  final String asset;
  final String caption;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        side: BorderSide(color: border ?? foreground),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      onPressed: () =>
          showScienceFigurePopup(context, asset: asset, caption: caption),
      icon: const Icon(Icons.grid_on_outlined, size: 18),
      label: const Text(
        '도형 보기',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}
