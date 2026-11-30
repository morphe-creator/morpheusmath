import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

class StagedReadingPhilosopherBlock extends StatelessWidget {
  const StagedReadingPhilosopherBlock({
    super.key,
    required this.philosophers,
    this.passages = const [],
    this.heading = '이 글을 쓴 생각',
  });

  final List<StagedReadingPhilosopher> philosophers;
  final List<String> passages;
  final String heading;

  @override
  Widget build(BuildContext context) {
    if (philosophers.isEmpty && passages.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          heading,
          style: const TextStyle(
            color: SocialStudyChrome.seal,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        if (passages.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: StagedReadingParagraphs(paragraphs: passages),
          ),
        for (final person in philosophers) ...[
          StagedReadingCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  person.nameKo,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                if (person.oneLine.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    person.oneLine,
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _openLineage(context, person),
                    child: Text(
                      person.hasLineageLink ? '이 철학자 더 읽기' : '곧 열릴 예정',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  void _openLineage(BuildContext context, StagedReadingPhilosopher person) {
    if (!person.hasLineageLink) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(person.nameKo),
          content: const Text('이 철학자의 계보 단원은 곧 열릴 예정이에요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기'),
            ),
          ],
        ),
      );
      return;
    }
    context.push('${AppRoutes.nonfictionNotes}/${person.nonfictionUnitId}');
  }
}
