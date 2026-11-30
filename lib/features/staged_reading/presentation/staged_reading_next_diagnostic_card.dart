import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 한 단계를 마친 뒤에 보여주는 '다음 단계 진단평가' 안내. 내부 코드는 넣지 않는다.
class StagedReadingNextDiagnosticCard extends StatelessWidget {
  const StagedReadingNextDiagnosticCard({
    super.key,
    required this.message,
    required this.onTap,
  });

  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return StagedReadingCard(
      key: const ValueKey('staged-reading-next-diagnostic'),
      highlighted: true,
      onTap: onTap,
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: SocialStudyChrome.seal,
            foregroundColor: Colors.white,
            child: Icon(Icons.quiz_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '다음 단계 진단평가',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: SocialStudyChrome.inkSoft),
        ],
      ),
    );
  }
}
