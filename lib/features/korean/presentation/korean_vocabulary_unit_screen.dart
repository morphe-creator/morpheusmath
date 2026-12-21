import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_confusion_block.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_sense_block.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_training_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 한 묶음의 개념학습. 연습은 개념을 본 뒤 따로 연다.
class KoreanVocabularyUnitScreen extends StatefulWidget {
  const KoreanVocabularyUnitScreen({
    required this.band,
    required this.unit,
    this.onPracticeFinished,
    super.key,
  });

  final KoreanVocabularyTrainingBand band;
  final KoreanVocabularyTreeUnit unit;
  final void Function(int correct, int total)? onPracticeFinished;

  @override
  State<KoreanVocabularyUnitScreen> createState() =>
      _KoreanVocabularyUnitScreenState();
}

class _KoreanVocabularyUnitScreenState
    extends State<KoreanVocabularyUnitScreen> {
  var _index = 0;
  Set<String> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _remember(0);
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final record = await KoreanVocabularyStudyRecord.open();
    if (!mounted || record == null) return;
    setState(() => _favoriteIds = record.favoriteIds().toSet());
  }

  Future<void> _toggleFavorite(String id) async {
    final nowFavorite = await KoreanVocabularyStudyRecord.toggleFavorite(id);
    if (!mounted) return;
    setState(() {
      final next = {..._favoriteIds};
      if (nowFavorite) {
        next.add(id);
      } else {
        next.remove(id);
      }
      _favoriteIds = next;
    });
  }

  void _remember(int index) {
    final entries = widget.unit.entries;
    if (index < 0 || index >= entries.length) return;
    unawaited(KoreanVocabularyStudyRecord.markSeen(entries[index].id));
  }

  bool get _canPractice {
    final meanings = widget.unit.entries.map((entry) => entry.shortMeaning);
    return meanings.toSet().length >= 4;
  }

  Future<void> _openPractice() async {
    final entries = widget.unit.entries;
    final fallback = await KoreanVocabularyTrainingRepository.forBand(
      widget.band,
    );
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanVocabularyQuizScreen(
          band: widget.band,
          entries: entries,
          fallbackEntries: fallback,
          onFinished: (correct, total) {
            unawaited(
              KoreanVocabularyStars.recordPractice(
                stageId: KoreanVocabularyHomework.stageId(
                  widget.band,
                  widget.unit,
                ),
                correct: correct,
                total: total,
              ),
            );
            widget.onPracticeFinished?.call(correct, total);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pagePadding = responsiveScaled(context, phone: 16, tablet: 28);
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(
          '${widget.band.title} · ${widget.unit.span}',
          trailingAction: FilledButton.icon(
            key: const ValueKey('korean-vocab-start-practice'),
            onPressed: _canPractice ? _openPractice : null,
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('연습 시작'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              disabledBackgroundColor: SocialStudyChrome.paperDeep,
              disabledForegroundColor: SocialStudyChrome.inkSoft,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              pagePadding,
              pagePadding * 0.5,
              pagePadding,
              pagePadding * 0.75,
            ),
            child: _ConceptStudy(
              entries: widget.unit.entries,
              index: _index,
              canPractice: _canPractice,
              favoriteIds: _favoriteIds,
              onChanged: (index) {
                if (index != _index) {
                  playQuizPageTurnSoundFromContext(context);
                }
                setState(() => _index = index);
                _remember(index);
              },
              onToggleFavorite: _toggleFavorite,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConceptStudy extends StatelessWidget {
  const _ConceptStudy({
    required this.entries,
    required this.index,
    required this.canPractice,
    required this.favoriteIds,
    required this.onChanged,
    required this.onToggleFavorite,
  });

  final List<KoreanVocabularyTrainingEntry> entries;
  final int index;
  final bool canPractice;
  final Set<String> favoriteIds;
  final ValueChanged<int> onChanged;
  final ValueChanged<String> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: Text(
          '이 묶음의 낱말을 준비하고 있어요.',
          style: TextStyle(
            color: SocialStudyChrome.inkSoft,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final safe = index.clamp(0, entries.length - 1);
    final entry = entries[safe];
    final titleSize = responsiveScaled(context, phone: 18, tablet: 22);
    final wordSize = responsiveScaled(context, phone: 32, tablet: 44);
    final bodySize = responsiveScaled(context, phone: 16, tablet: 20);
    final columnGap = responsiveScaled(context, phone: 12, tablet: 20);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '개념학습',
              style: TextStyle(
                color: SocialStudyChrome.ink,
                fontSize: titleSize,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: favoriteIds.contains(entry.id)
                  ? '즐겨찾기에서 빼기'
                  : '즐겨찾기에 추가',
              onPressed: () => onToggleFavorite(entry.id),
              icon: Icon(
                favoriteIds.contains(entry.id)
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
              ),
              color: SocialStudyChrome.seal,
              style: IconButton.styleFrom(
                backgroundColor: SocialStudyChrome.paperCard,
                side: const BorderSide(color: SocialStudyChrome.line),
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${safe + 1}/${entries.length}',
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: safe == 0 ? null : () => onChanged(safe - 1),
              icon: const Icon(Icons.chevron_left_rounded),
              label: const Text('이전'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SocialStudyChrome.ink,
                disabledForegroundColor: SocialStudyChrome.inkSoft,
                backgroundColor: SocialStudyChrome.paperCard,
                side: const BorderSide(color: SocialStudyChrome.seal),
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              key: const ValueKey('korean-vocab-concept-next'),
              onPressed: safe + 1 >= entries.length
                  ? null
                  : () => onChanged(safe + 1),
              icon: const Icon(Icons.chevron_right_rounded),
              label: const Text('다음'),
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                disabledForegroundColor: SocialStudyChrome.inkSoft,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (safe + 1) / entries.length,
          color: SocialStudyChrome.seal,
          backgroundColor: SocialStudyChrome.paperDeep,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: _StudyCard(
                  key: const ValueKey('korean-vocab-concept-word'),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '낱말',
                        style: TextStyle(color: SocialStudyChrome.inkSoft),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        entry.word,
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          fontSize: wordSize,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.partOfSpeech,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SocialStudyChrome.seal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: columnGap),
              Expanded(
                flex: 6,
                child: _StudyCard(
                  key: const ValueKey('korean-vocab-concept-note'),
                  child: ListView(
                    children: [
                      if (entry.senseLessons.isNotEmpty)
                        KoreanVocabularySenseBlock(
                          lessons: entry.senseLessons,
                          titleColor: SocialStudyChrome.seal,
                          bodyColor: SocialStudyChrome.ink,
                        )
                      else ...[
                        const Text(
                          '뜻',
                          style: TextStyle(
                            color: SocialStudyChrome.seal,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.meaning,
                          style: TextStyle(
                            color: SocialStudyChrome.ink,
                            fontSize: bodySize,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (entry.displayExample case final example?) ...[
                          const Text(
                            '예문',
                            style: TextStyle(
                              color: SocialStudyChrome.seal,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            example,
                            style: const TextStyle(
                              color: SocialStudyChrome.ink,
                              height: 1.45,
                            ),
                          ),
                        ],
                        KoreanVocabularyConfusionBlock(
                          note: entry.confusionNote,
                          titleColor: SocialStudyChrome.seal,
                          bodyColor: SocialStudyChrome.ink,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!canPractice) ...[
          const SizedBox(height: 8),
          const Text(
            '뜻이 네 개보다 적으면 연습 대신 개념학습으로 확인해 보자.',
            style: TextStyle(color: SocialStudyChrome.inkSoft, fontSize: 12),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}

class _StudyCard extends StatelessWidget {
  const _StudyCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveScaled(context, phone: 20, tablet: 32),
        vertical: responsiveScaled(context, phone: 24, tablet: 30),
      ),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: child,
    );
  }
}
