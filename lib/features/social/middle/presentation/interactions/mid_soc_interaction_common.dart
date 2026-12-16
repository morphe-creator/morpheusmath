/// 사회 인터랙션 4종 공용 조각.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_webp_slot.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';

/// 인터랙션이 끝나면 별(1~3)로 부른다.
typedef MidSocFinished = void Function(int stars);

/// 틀린 횟수로 별을 정한다(0번 → 3, [twoStarMax]번 이하 → 2, 그 밖 → 1).
int midSocStarsForMistakes(int mistakes, {int twoStarMax = 2}) =>
    mistakes <= 0 ? 3 : (mistakes <= twoStarMax ? 2 : 1);

/// 1,000 단위 쉼표.
String midSocComma(int n) {
  final neg = n < 0;
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return neg ? '-$b' : b.toString();
}

/// 인터랙션 배경(WebP가 있으면 그림, 없으면 옅은 강조색 바탕 + 이모지).
class MidSocActBackdrop extends StatelessWidget {
  const MidSocActBackdrop({super.key, required this.slotId, required this.accent, required this.child});

  final String slotId;
  final int accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: MidSocialWebpOr(
            slotId: slotId,
            fallback: DecoratedBox(
              decoration: BoxDecoration(
                color: MidSocColors.tint(accent),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: StudyColors.line),
              ),
            ),
          ),
        ),
        Positioned.fill(child: Padding(padding: const EdgeInsets.all(10), child: child)),
      ],
    );
  }
}

/// 위쪽 안내 카드(제목 + 안내).
class MidSocMission extends StatelessWidget {
  const MidSocMission({super.key, required this.title, required this.text, required this.accent});

  final String title;
  final String text;
  final int accent;

  @override
  Widget build(BuildContext context) {
    return MidSocPanel(
      key: const ValueKey('mid-soc-mission'),
      color: MidSocColors.tint(accent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MidSocTag(text: title, accent: accent, icon: Icons.flag_rounded),
          const SizedBox(height: 6),
          MidSocBody(text, size: 16),
        ],
      ),
    );
  }
}
