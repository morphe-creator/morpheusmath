import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 진단평가와 같은 학습지 색. 우주 테마·은설·흑설 말풍선은 쓰지 않는다.
abstract final class StudyPlanTheme {
  static const bgTop = SocialStudyChrome.paper;
  static const bgBottom = SocialStudyChrome.paperDeep;
  static const card = SocialStudyChrome.paperCard;
  static const accent = SocialStudyChrome.seal;
  static const gold = SocialStudyChrome.market;
  static const text = SocialStudyChrome.ink;
  static const muted = SocialStudyChrome.inkSoft;
  static const danger = SocialStudyChrome.justice;
  static const onAccent = Color(0xFFF6F1E7);

  static const background = BoxDecoration(color: SocialStudyChrome.paper);

  static BoxDecoration cardBox({Color? border}) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: border ?? SocialStudyChrome.line, width: 1.2),
    boxShadow: const [
      BoxShadow(color: Color(0x1A2A241C), blurRadius: 8, offset: Offset(0, 3)),
    ],
  );
}
