import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 호롱(하얀 부엉이) 자리 표시. 앱 자산에 부엉이 그림이 없어 이모지 placeholders를 쓴다.
class HorongOwlBadge extends StatelessWidget {
  const HorongOwlBadge({super.key, this.size = 72, this.caption = '호롱'});

  final double size;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F1E3),
            borderRadius: BorderRadius.circular(size * 0.22),
            border: Border.all(color: const Color(0xFFB0703A), width: 1.4),
          ),
          child: Text(
            '🦉',
            style: TextStyle(fontSize: size * 0.52, height: 1),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          caption,
          style: const TextStyle(
            color: SocialStudyChrome.inkSoft,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
