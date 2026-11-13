import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_album.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 「낱말 도감」. 모은 낱말의 뜻·예문을 보고 소리를 들을 수 있다.
class Grade34VocabAlbumScreen extends ConsumerStatefulWidget {
  const Grade34VocabAlbumScreen({super.key});

  @override
  ConsumerState<Grade34VocabAlbumScreen> createState() =>
      _Grade34VocabAlbumScreenState();
}

class _Grade34VocabAlbumScreenState
    extends ConsumerState<Grade34VocabAlbumScreen> {
  Set<String> _ids = {};
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ids = await Grade34VocabAlbum.loadIds();
    if (!mounted) return;
    setState(() {
      _ids = ids;
      _loading = false;
    });
  }

  Future<void> _speak(String text) async {
    await ref
        .read(wordTtsServiceProvider)
        .speakKorean(text, rate: ref.read(hangulSpeechRateProvider));
  }

  @override
  Widget build(BuildContext context) {
    final total = Grade34Vocab.questionEntries().length;
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      appBar: KoreanVocabularyPaper.appBar(
        '낱말 도감',
        trailingAction: IconButton(
          tooltip: '소리 설정',
          onPressed: () => showPronunciationSettings(context),
          icon: const Icon(Icons.settings_outlined),
        ),
      ),
      body: KoreanVocabularyPaper(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    _Header(collected: _ids.length, total: total),
                    const SizedBox(height: 12),
                    for (final level in Grade34Vocab.playableLevels) ...[
                      _LevelChapter(
                        level: level,
                        collectedIds: _ids,
                        onSpeak: _speak,
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      Grade34Vocab.sourceLine,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.collected, required this.total});

  final int collected;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '모은 낱말 $collected/$total',
            key: const Key('grade34-vocab-album-count'),
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : collected / total,
              minHeight: 8,
              backgroundColor: SocialStudyChrome.paperDeep,
              color: SocialStudyChrome.future,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '놀이를 하며 맞힌 낱말이 여기에 쌓여요. 아직 모으지 않은 낱말은 가려 두었어요.',
            style: TextStyle(color: SocialStudyChrome.inkSoft, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _LevelChapter extends StatelessWidget {
  const _LevelChapter({
    required this.level,
    required this.collectedIds,
    required this.onSpeak,
  });

  final Grade34VocabLevel level;
  final Set<String> collectedIds;
  final Future<void> Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    final entries = level.questionEntries;
    final got = entries.where((entry) => collectedIds.contains(entry.id)).length;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${Grade34Vocab.displayIndexOf(level.number)}단계 · ${level.title}  ($got/${entries.length})',
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in entries)
            _WordTile(
              entry: entry,
              collected: collectedIds.contains(entry.id),
              onSpeak: onSpeak,
            ),
        ],
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.entry,
    required this.collected,
    required this.onSpeak,
  });

  final Grade34VocabEntry entry;
  final bool collected;
  final Future<void> Function(String text) onSpeak;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: collected ? SocialStudyChrome.paper : SocialStudyChrome.paperDeep,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SocialStudyChrome.line),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(
                collected
                    ? Icons.auto_stories_rounded
                    : Icons.lock_outline_rounded,
                color: collected
                    ? SocialStudyChrome.seal
                    : SocialStudyChrome.inkSoft,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: collected
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.word,
                            style: const TextStyle(
                              color: SocialStudyChrome.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            entry.childMeaning,
                            style: const TextStyle(color: SocialStudyChrome.inkSoft),
                          ),
                          if (entry.example.isNotEmpty)
                            Text(
                              entry.example,
                              style: const TextStyle(
                                color: SocialStudyChrome.inkSoft,
                                height: 1.3,
                              ),
                            ),
                        ],
                      )
                    : const Text(
                        '아직 모으지 못한 낱말',
                        style: TextStyle(color: SocialStudyChrome.inkSoft),
                      ),
              ),
              if (collected)
                IconButton(
                  tooltip: '소리 듣기',
                  onPressed: () => onSpeak(entry.word),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: SocialStudyChrome.seal,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
