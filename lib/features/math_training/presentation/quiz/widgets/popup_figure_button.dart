import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 문제·개념 화면에서 큰 표·그림을 팝업으로 보여 주는 버튼.
///
/// 자산 이미지([figureRef]) 또는 Flutter 위젯([figureBuilder])을 연다.
/// 초등 개념·연산 그림은 이미지 파일 대신 [figureBuilder] 로 직접 그린다.
class PopupFigureButton extends StatelessWidget {
  const PopupFigureButton({
    super.key,
    this.figureRef = '',
    this.figureBuilder,
    this.caption = '',
    this.label = '도형 보기',
    this.style,
  }) : assert(figureRef != '' || figureBuilder != null);

  /// `asset:assets/…` 또는 `assets/…`.
  final String figureRef;

  /// 있으면 자산 이미지 대신 이 위젯을 크게 보여 준다.
  final WidgetBuilder? figureBuilder;
  final String caption;
  final String label;

  /// 버튼 모양(없으면 기존 파란 테두리 버튼).
  final ButtonStyle? style;

  static String assetPathOf(String ref) {
    var path = ref.trim();
    if (path.startsWith('popup:')) path = path.substring('popup:'.length);
    if (path.startsWith('asset:')) path = path.substring('asset:'.length);
    return path.trim();
  }

  static void show(
    BuildContext context, {
    String figureRef = '',
    WidgetBuilder? figureBuilder,
    String caption = '',
  }) {
    final path = assetPathOf(figureRef);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final h = MediaQuery.sizeOf(context).height;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              scaledSpacing(context, 16),
              scaledSpacing(context, 12),
              scaledSpacing(context, 16),
              scaledSpacing(context, 16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 12)),
                if (figureBuilder != null)
                  SizedBox(height: h * 0.7, child: figureBuilder(context))
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: h * 0.7),
                    child: Image.asset(
                      path,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('그림을 불러오지 못했어요.'),
                      ),
                    ),
                  ),
                if (caption.trim().isNotEmpty) ...[
                  SizedBox(height: scaledSpacing(context, 8)),
                  Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: scaledFont(context, 14),
                      color: const Color(0xFF444444),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        onPressed: () => show(
          context,
          figureRef: figureRef,
          figureBuilder: figureBuilder,
          caption: caption,
        ),
        icon: const Icon(Icons.grid_on_outlined, size: 18),
        label: Text(label),
        style: style ?? OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF276B9D),
          side: const BorderSide(color: Color(0xFF276B9D)),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}
