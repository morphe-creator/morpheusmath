import 'package:flutter/material.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 초등→중등, 중등→고등 계보로 넘어갈 때 보여주는 안내. 내부 코드는 넣지 않는다.
class StagedReadingTrackHandoffCard extends StatelessWidget {
  const StagedReadingTrackHandoffCard({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onTap;

  factory StagedReadingTrackHandoffCard.toMiddle({
    Key? key,
    required VoidCallback onTap,
  }) {
    return StagedReadingTrackHandoffCard(
      key: key ?? const ValueKey('staged-reading-handoff-middle'),
      title: '중등독해 훈련소로 이어져요',
      message: '초등독해 훈련소 이야기를 마쳤어요. 이제 중등독해 훈련소에서 이어서 봐요.',
      actionLabel: StagedReadingTrack.middle.labelKo,
      onTap: onTap,
    );
  }

  factory StagedReadingTrackHandoffCard.toHighSchool({
    Key? key,
    required VoidCallback onTap,
  }) {
    return StagedReadingTrackHandoffCard(
      key: key ?? const ValueKey('staged-reading-handoff-high'),
      title: '철학 계보로 이어져요',
      message:
          '중등독해 훈련소를 마쳤어요. ${NonfictionLabels.highSchoolTraining}의 철학 계보에서 이어서 볼 수 있어요.',
      actionLabel: '철학 계보 보기',
      onTap: onTap,
    );
  }

  static String highSchoolLineagePath() => AppRoutes.nonfictionLineage;

  @override
  Widget build(BuildContext context) {
    return StagedReadingCard(
      highlighted: true,
      onTap: onTap,
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: SocialStudyChrome.seal,
            foregroundColor: Colors.white,
            child: Icon(Icons.south_east),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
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
                const SizedBox(height: 6),
                Text(
                  actionLabel,
                  style: const TextStyle(
                    color: SocialStudyChrome.seal,
                    fontWeight: FontWeight.w800,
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
