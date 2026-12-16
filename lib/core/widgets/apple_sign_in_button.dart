import 'package:flutter/material.dart';

/// Apple 로그인 버튼 (Apple HIG: 검은 배경, 흰 사과 로고 + 「Apple로 로그인」).
///
/// iOS에서만 보여 주도록 호출하는 쪽에서 [GoogleAuthService.isAppleSignInAvailable]로
/// 가린다. 이 파일 자체는 플랫폼 전용 패키지를 쓰지 않아 모든 플랫폼에서 컴파일된다.
class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({
    super.key,
    required this.onPressed,
    this.height = 46,
    this.expand = true,
  });

  final VoidCallback? onPressed;
  final double height;

  /// 가로로 꽉 채울지.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final button = Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: const ValueKey('apple-sign-in-button'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.apple, color: Colors.white, size: height * 0.5),
                const SizedBox(width: 8),
                const Text(
                  'Apple로 로그인',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
