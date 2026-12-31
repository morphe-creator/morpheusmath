import 'package:flutter/material.dart';

/// 별관 국어학습소에서 공통으로 사용하는 어린이용 중앙 팝업.
/// 버튼의 배경색과 글자색을 명시해 대비가 흐려지지 않도록 한다.
class KoreanChildDialog extends StatelessWidget {
  const KoreanChildDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  static const background = Color(0xFFF4FBFF);
  static const titleColor = Color(0xFF12345B);
  static const bodyColor = Color(0xFF294966);
  static const primary = Color(0xFF246FAE);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * .78,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF9ED7F2), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x330D4770), blurRadius: 18, offset: Offset(0, 8)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: titleColor,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle(
                      style: const TextStyle(color: bodyColor, height: 1.45),
                      child: content,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 6,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static ButtonStyle textButtonStyle() => TextButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(0, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      );

  static ButtonStyle outlinedButtonStyle() => OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: const BorderSide(color: primary, width: 1.5),
        minimumSize: const Size(0, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      );

  static ButtonStyle filledButtonStyle() => FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      );
}
