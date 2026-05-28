import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class WordWrongPoolPanel extends ConsumerWidget {
  const WordWrongPoolPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(wordWrongRefreshProvider);
    final l10n = AppLocalizations.of(context)!;
    final records = ref.read(wordWrongRepositoryProvider).loadAll();

    return Container(
      padding: EdgeInsets.all(scaledSpacing(context, 12)),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.wordWrongPoolTitle,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Text(
            l10n.wordWrongPoolSubtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          Text(
            l10n.wordWrongPoolCount(records.length),
            style: TextStyle(
              color: records.isEmpty ? Colors.white54 : Colors.amber,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          Expanded(
            child: records.isEmpty
                ? Center(
                    child: Text(
                      l10n.wordWrongPoolEmptyHint,
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    itemCount: records.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final r = records[index];
                      return _WrongPoolTile(record: r);
                    },
                  ),
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          StarBurstButton(
            onPressed: records.isEmpty
                ? null
                : () => context.push(
                      '${AppRoutes.wordQuiz}?mode=wrong&theme=wrong&count=${records.length}',
                    ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l10n.wordWrongPoolStart),
          ),
        ],
      ),
    );
  }
}

class _WrongPoolTile extends StatelessWidget {
  const _WrongPoolTile({required this.record});

  final WordWrongRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.ko,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  record.en,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          if (record.correctStreak > 0)
            Text(
              l10n.wordWrongPoolStreakCount(
                record.correctStreak,
                WordWrongRepository.streakToRemove,
              ),
              style: const TextStyle(color: Colors.lightGreenAccent, fontSize: 10),
            ),
        ],
      ),
    );
  }
}
