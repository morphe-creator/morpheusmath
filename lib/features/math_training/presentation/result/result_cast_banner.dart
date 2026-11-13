import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_cast.dart';

class ResultCastBanner extends StatelessWidget {
  const ResultCastBanner({super.key, required this.grade});

  final String grade;

  @override
  Widget build(BuildContext context) {
    final speaker = resultSpeakerForGrade(grade);
    final useRuehn = speaker == SchoolCast.dad;
    final lines = useRuehn
        ? ruehnMathResultLines(grade)
        : mathResultLines(speaker, grade);
    final line = lines[(grade.codeUnitAt(0) + lines.length) % lines.length];
    final sprite = useRuehn
        ? ClassroomTeacher.math.spriteAsset
        : switch (speaker) {
            SchoolCast.eunseol => SchoolCastAssets.eunseolCounsel,
            SchoolCast.heukseol => SchoolCastAssets.heukseolCounsel,
            _ => SchoolCastAssets.sdOf(speaker),
          };
    final bubbleMax = MediaQuery.sizeOf(context).width * 0.45;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: bubbleMax + 90),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 72,
              height: 88,
              child: Image.asset(
                sprite,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: SchoolSpeechBubble(text: line, maxWidth: bubbleMax),
            ),
          ],
        ),
      ),
    );
  }
}
