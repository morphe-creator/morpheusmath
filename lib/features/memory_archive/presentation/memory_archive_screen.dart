import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_story_episode1_screen.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_catalog.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_progress_store.dart';
import 'package:morpheusmath/features/memory_archive/domain/memory_character.dart';
import 'package:morpheusmath/features/memory_archive/domain/memory_episode.dart';
import 'package:morpheusmath/features/memory_archive/domain/memory_unlock.dart';

class MemoryArchiveScreen extends ConsumerWidget {
  const MemoryArchiveScreen({super.key});

  static const _paper = Color(0xFFF4F0E6);
  static const _ink = Color(0xFF2F2A21);
  static const _soft = Color(0xFF665D4D);
  static const _bar = Color(0xFF4A2C12);
  static const _barInk = Color(0xFFFFF3C4);
  static const _card = Color(0xFFFFF9EC);
  static const _line = Color(0xFFD4BE91);
  static const _seal = Color(0xFF9A531D);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(entranceExamControllerProvider).storyEpisode1Unlocked;
    final prefs = ref.watch(sharedPreferencesProvider);
    final store = MemoryProgressStore(prefs);
    final progress = store.load();
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _bar,
        foregroundColor: _barInk,
        title: const Text('기억앨범'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          const Text(
            '기억보관소',
            style: TextStyle(color: _ink, fontWeight: FontWeight.w900, fontSize: 20),
          ),
          const SizedBox(height: 6),
          const Text(
            '호롱과, 그 다음에 오는 친구들의 이야기를 모아 둔 앨범이에요.',
            style: TextStyle(color: _soft, height: 1.45),
          ),
          const SizedBox(height: 20),
          for (final character in MemoryCatalog.characters) ...[
            _CharacterBlock(
              character: character,
              episodes: MemoryCatalog.episodesOf(character.id),
              storyEpisode1Unlocked: unlocked,
              progress: progress,
              onOpenEpisode: (episode) async {
                await store.markOpened(episode.id);
                if (!context.mounted) return;
                if (episode.id == MemoryCatalog.horongEpisode1Id) {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EntranceStoryEpisode1Screen(),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _CharacterBlock extends StatelessWidget {
  const _CharacterBlock({
    required this.character,
    required this.episodes,
    required this.storyEpisode1Unlocked,
    required this.progress,
    required this.onOpenEpisode,
  });

  final MemoryCharacter character;
  final List<MemoryEpisode> episodes;
  final bool storyEpisode1Unlocked;
  final Map<String, MemoryEpisodeProgress> progress;
  final Future<void> Function(MemoryEpisode episode) onOpenEpisode;

  bool _isOpen(MemoryEpisode episode) {
    return switch (episode.unlock.kind) {
      MemoryUnlockKind.always => true,
      MemoryUnlockKind.entranceFirstSubject => storyEpisode1Unlocked,
      MemoryUnlockKind.previousEpisode =>
        progress[episode.unlock.previousEpisodeId]?.completed == true,
      MemoryUnlockKind.lockedSlot => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MemoryArchiveScreen._card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MemoryArchiveScreen._line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              character.displayNameKo,
              style: const TextStyle(
                color: MemoryArchiveScreen._ink,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 8),
            if (character.slotOnly || episodes.isEmpty)
              Text(
                '아직 이야기가 없어요. 자리가 비어 있어요.',
                key: ValueKey('memory-empty-slot-${character.id}'),
                style: const TextStyle(color: MemoryArchiveScreen._soft, height: 1.4),
              )
            else
              for (final episode in episodes)
                _EpisodeTile(
                  episode: episode,
                  unlocked: _isOpen(episode),
                  opened: progress[episode.id]?.opened == true,
                  onOpen: () => onOpenEpisode(episode),
                ),
          ],
        ),
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({
    required this.episode,
    required this.unlocked,
    required this.opened,
    required this.onOpen,
  });

  final MemoryEpisode episode;
  final bool unlocked;
  final bool opened;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: InkWell(
        key: ValueKey('memory-episode-${episode.id}'),
        onTap: unlocked ? onOpen : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                unlocked ? Icons.auto_stories_outlined : Icons.lock_outline,
                size: 20,
                color: unlocked
                    ? MemoryArchiveScreen._seal
                    : MemoryArchiveScreen._soft,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  episode.titleKo,
                  style: TextStyle(
                    color: unlocked
                        ? MemoryArchiveScreen._ink
                        : MemoryArchiveScreen._soft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                unlocked ? (opened ? '이어 보기' : '열림') : '잠김',
                style: const TextStyle(
                  color: MemoryArchiveScreen._soft,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
