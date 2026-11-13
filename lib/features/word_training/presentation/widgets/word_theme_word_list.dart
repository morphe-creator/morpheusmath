import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_priority_stars.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_syn_ant_compact.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_verb_forms_summary.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 테마 단어 목록 — 우선순위 별(3/2/1) 또는 품사 태그, 동사 3단·유의어·반의어
class WordThemeWordList extends StatelessWidget {
  const WordThemeWordList({
    super.key,
    required this.words,
    this.theme,
    this.maxHeight = 200,
    this.expand = false,
    this.showPriorityLegend = true,
    this.showPos = false,
    this.showRichDetails = true,
  });

  final List<WordEntry> words;
  final WordTheme? theme;
  final double maxHeight;
  final bool expand;
  final bool showPriorityLegend;
  final bool showPos;
  final bool showRichDetails;

  static const _posLabels = {
    'noun': '명',
    'verb': '동',
    'adjective': '형',
    'adverb': '부',
    'pronoun': '대',
    'preposition': '전',
    'conjunction': '접',
  };

  bool get _hasGroups => theme != null && theme!.groups.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final sorted = List<WordEntry>.from(words)
      ..sort((a, b) {
        if (showPos) {
          final posCmp = (a.pos ?? '').compareTo(b.pos ?? '');
          if (posCmp != 0) return posCmp;
        }
        final byPriority = b.priority.compareTo(a.priority);
        if (byPriority != 0) return byPriority;
        return a.en.compareTo(b.en);
      });

    // expand=true 일 때: 부모가 유계 높이(고정 height / Expanded 안)를 줘야 함.
    // 내부 Expanded는 이 Column의 직계 자식이어야 함 (Dialog 등에서 필수).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (showPriorityLegend)
          const Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WordPriorityStars(priority: 3, size: 12),
                  SizedBox(width: 4),
                  Text(
                    '중등 핵심',
                    style: TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WordPriorityStars(priority: 2, size: 12),
                  SizedBox(width: 4),
                  Text(
                    '고등 기초',
                    style: TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WordPriorityStars(priority: 1, size: 12),
                  SizedBox(width: 4),
                  Text(
                    '수능',
                    style: TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        if (showPriorityLegend) const SizedBox(height: 8),
        if (expand)
          Expanded(child: _buildList(sorted))
        else
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: _buildList(sorted),
          ),
      ],
    );
  }

  Widget _buildList(List<WordEntry> sorted) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: ListView.separated(
        shrinkWrap: !expand,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => Divider(
          height: 10,
          color: Colors.white.withValues(alpha: 0.08),
        ),
        itemBuilder: (context, i) => _WordListTile(
          word: sorted[i],
          group: _hasGroups ? theme!.groupFor(sorted[i].en) : null,
          showPos: showPos,
          showSynAnt: showRichDetails && _hasGroups,
        ),
      ),
    );
  }
}

class _WordListTile extends StatelessWidget {
  const _WordListTile({
    required this.word,
    this.group,
    required this.showPos,
    required this.showSynAnt,
  });

  final WordEntry word;
  final WordGroup? group;
  final bool showPos;
  final bool showSynAnt;

  @override
  Widget build(BuildContext context) {
    final posLabel = WordThemeWordList._posLabels[word.pos] ?? word.pos;
    final cloze = group?.cloze;
    final verbForms = WordVerbFormsSummary.formsForDisplay(
      word: word,
      cloze: cloze,
    );
    final showVerbForms = verbForms != null;
    final showSynAntRow = showSynAnt &&
        group != null &&
        (group!.synonyms.isNotEmpty || group!.antonyms.isNotEmpty);

    final morphLine = group?.morpheme?.structureKo.trim();
    final hasMorph = morphLine != null && morphLine.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPos && posLabel != null && posLabel.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: WordLibraryPalette.moonLight.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: WordLibraryPalette.moonLight.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              posLabel,
              style: const TextStyle(
                color: WordLibraryPalette.moonLight,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          WordPriorityStars(priority: word.priority, size: 13),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                word.en,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                word.ko,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  height: 1.25,
                ),
              ),
              if (hasMorph) ...[
                const SizedBox(height: 3),
                Text(
                  morphLine,
                  style: TextStyle(
                    color: WordLibraryPalette.moon.withValues(alpha: 0.9),
                    fontSize: 10.5,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (showVerbForms) ...[
                const SizedBox(height: 4),
                WordVerbFormsSummary(forms: verbForms),
              ],
              if (showSynAntRow) ...[
                const SizedBox(height: 3),
                WordSynAntCompact(
                  synonyms: group!.synonyms,
                  antonyms: group!.antonyms,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}