import 'package:flutter/material.dart';

import '../domain/sail_crew_dialogue.dart';
import '../domain/sail_lodging.dart';
import 'sail_theme.dart';

class SailCrewLine extends StatelessWidget {
  const SailCrewLine({super.key, required this.beat, this.compact = false});
  final SailCrewBeat beat;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final companion = sailCompanions.firstWhere((e) => e.id == beat.role);
    final name = '${companion.name} · ${companion.role}';
    final path =
        (beat.role == 'secretary' ? sailVioletPortrait('C') : null) ??
        sailCompanionPortrait(beat.role, 'C');
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 4 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact) ...[
            Image.asset(
              path,
              width: 38,
              height: 56,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            const SizedBox(width: 7),
          ],
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$name  ',
                    style: const TextStyle(
                      color: SailColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: beat.text),
                ],
              ),
              style: compact ? kSailDim : kSailBody,
            ),
          ),
        ],
      ),
    );
  }
}
