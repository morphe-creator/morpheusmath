import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 국어 어휘학습소 객관식 보기의 번호. 문제 번호는 일반 숫자를 사용하고,
/// 보기만 학교 문제지처럼 원문자 번호로 표시한다.
String koreanVocabularyChoiceMarker(int zeroBasedIndex) {
  const markers = <String>['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨', '⑩'];
  final index = zeroBasedIndex.clamp(0, markers.length - 1).toInt();
  return markers[index];
}

/// 어휘 훈련소 선택창과 같은 줄 노트 배경.
class KoreanVocabularyPaper extends StatelessWidget {
  const KoreanVocabularyPaper({required this.child, super.key});

  final Widget child;

  static AppBar appBar(
    String title, {
    Color backgroundColor = Colors.transparent,
    Color foregroundColor = SocialStudyChrome.ink,
    Widget? trailingAction,
    VoidCallback? onBack,
  }) {
    final titleStyle = TextStyle(
      color: foregroundColor,
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );
    return AppBar(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      foregroundColor: foregroundColor,
      elevation: 0,
      leading: onBack == null
          ? null
          : IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
      titleTextStyle: titleStyle,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: titleStyle,
      ),
      actions: trailingAction == null
          ? null
          : [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: trailingAction,
              ),
            ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(
          painter: KoreanVocabularyPaperPainter(),
          child: SizedBox.expand(),
        ),
        child,
      ],
    );
  }
}

class KoreanVocabularyPaperPainter extends CustomPainter {
  const KoreanVocabularyPaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = SocialStudyChrome.paper,
    );
    final line = Paint()
      ..color = SocialStudyChrome.line.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var y = 28.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
