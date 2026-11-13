import 'dart:async';

import 'package:flutter/material.dart';

import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_one_syllable_catalog.dart';
import 'package:morpheusmath/features/korean/data/korean_sentence_dictation_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_word_listen_bank.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_word_quiz_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_sequential_dictation_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';

/// 받아쓰기 시작에서 단어 단계나 문장 단계를 고른 뒤 들어간다.
///
/// [maxWordLevel]과 [maxSentenceLevel]보다 높은 단계는 보여 주지 않는다.
/// 단어장에서 열 때는 전체 단계를 그대로 둔다.
Future<void> openKoreanDictation(
  BuildContext context, {
  int maxWordLevel = KoreanWordListenBank.wordLevelCount,
  int maxSentenceLevel = KoreanSentenceDictationBank.levelCount,
  String? wrongAgeId,
  bool oneSyllableCatalog = false,
}) async {
  final selection = await showDialog<_DictationStartSelection>(
    context: context,
    builder: (context) => KoreanDictationStartDialog(
      maxWordLevel: maxWordLevel,
      maxSentenceLevel: maxSentenceLevel,
      oneSyllableCatalog: oneSyllableCatalog,
    ),
  );
  if (selection == null || !context.mounted) return;
  final screen = selection.wordLevel != null
      ? KoreanDictationWordQuizScreen(
          level: selection.wordLevel!,
          wrongAgeId: wrongAgeId,
          oneSyllableCatalog: oneSyllableCatalog,
        )
      : KoreanSequentialDictationScreen(
          sentenceLevel: selection.sentenceLevel!,
          wrongAgeId: wrongAgeId,
        );
  await Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));
}

class _DictationStartSelection {
  const _DictationStartSelection.word(this.wordLevel) : sentenceLevel = null;

  const _DictationStartSelection.sentence(this.sentenceLevel)
    : wordLevel = null;

  final KoreanDictationLevel? wordLevel;
  final int? sentenceLevel;
}

class KoreanDictationStartDialog extends StatefulWidget {
  const KoreanDictationStartDialog({
    super.key,
    this.maxWordLevel = KoreanWordListenBank.wordLevelCount,
    this.maxSentenceLevel = KoreanSentenceDictationBank.levelCount,
    this.oneSyllableCatalog = false,
  });

  final int maxWordLevel;
  final int maxSentenceLevel;

  /// 한글 놀이에서는 1단계가 한 글자 낱말 전체다. 한 판은 20문제다.
  final bool oneSyllableCatalog;

  @override
  State<KoreanDictationStartDialog> createState() =>
      _KoreanDictationStartDialogState();
}

class _KoreanDictationStartDialogState
    extends State<KoreanDictationStartDialog> {
  KoreanDictationLevel? _wordLevel;
  int? _sentenceLevel;
  int? _oneSyllableCount;

  @override
  void initState() {
    super.initState();
    if (widget.oneSyllableCatalog) unawaited(_loadOneSyllableCount());
  }

  Future<void> _loadOneSyllableCount() async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    if (!mounted) return;
    setState(() {
      _oneSyllableCount = KoreanOneSyllableCatalog.fromEntries(entries).length;
    });
  }

  String get _oneSyllableLine {
    final count = _oneSyllableCount;
    if (count == null) {
      return '1단계는 한 글자 낱말 전체를 ${KoreanWordListenBank.questionsPerLevel}문제씩 돌아가며 들려줘요.';
    }
    return '1단계는 한 글자 낱말 $count개를 ${KoreanWordListenBank.questionsPerLevel}문제씩 돌아가며 들려줘요.';
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final summary = _wordLevel != null
        ? '${_wordLevel!.number}단계 단어 ${KoreanWordListenBank.questionsPerLevel}문제를 듣고 찾아요.'
        : _sentenceLevel != null
        ? '$_sentenceLevel단계 · ${KoreanSentenceDictationBank.eojeolCount(_sentenceLevel!)}어절 문장 ${KoreanSentenceDictationBank.sentencesPerLevel}문제를 받아써요.'
        : '연습할 종류와 단계를 골라 주세요.';
    return Dialog(
      key: const Key('dictation-start-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: height * 0.86),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: KoreanChildDialog.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF9ED7F2), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330D4770),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '받아쓰기 시작',
                  style: TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  summary,
                  style: const TextStyle(
                    color: Color(0xFF52708C),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SectionTitle('단어를 듣고 찾기'),
                        const SizedBox(height: 4),
                        Text(
                          widget.oneSyllableCatalog
                              ? '한 단계에 ${KoreanWordListenBank.questionsPerLevel}문제예요. $_oneSyllableLine'
                              : '1단계부터 ${widget.maxWordLevel}단계까지, 한 단계에 ${KoreanWordListenBank.questionsPerLevel}문제예요.',
                          style: const TextStyle(color: Color(0xFF52708C)),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final level
                                in KoreanDictationLevel.values.take(
                                  widget.maxWordLevel,
                                ))
                              _LevelChip(
                                key: Key(
                                  'dictation-word-level-${level.number}',
                                ),
                                label: '${level.number}단계',
                                detail: '단어',
                                selected: _wordLevel == level,
                                onTap: () => setState(() {
                                  _wordLevel = level;
                                  _sentenceLevel = null;
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const _SectionTitle('문장 받아쓰기'),
                        const SizedBox(height: 4),
                        Text(
                          widget.maxSentenceLevel >=
                                  KoreanSentenceDictationBank.levelCount
                              ? '1단계는 2어절, 20단계는 20어절입니다. 한 단계에 ${KoreanSentenceDictationBank.sentencesPerLevel}문제예요.'
                              : '이 레벨에서는 ${widget.maxSentenceLevel}단계, ${KoreanSentenceDictationBank.eojeolCount(widget.maxSentenceLevel)}어절까지입니다. 한 단계에 ${KoreanSentenceDictationBank.sentencesPerLevel}문제예요.',
                          style: const TextStyle(color: Color(0xFF52708C)),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (
                              var level = 1;
                              level <= widget.maxSentenceLevel;
                              level++
                            )
                              _LevelChip(
                                key: Key('dictation-sentence-level-$level'),
                                label: '$level단계',
                                detail:
                                    '${KoreanSentenceDictationBank.eojeolCount(level)}어절',
                                selected: _sentenceLevel == level,
                                onTap: () => setState(() {
                                  _sentenceLevel = level;
                                  _wordLevel = null;
                                }),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: KoreanChildDialog.outlinedButtonStyle(),
                      child: const Text('닫기'),
                    ),
                    const Spacer(),
                    FilledButton(
                      key: const Key('dictation-start-confirm'),
                      onPressed: _wordLevel == null && _sentenceLevel == null
                          ? null
                          : () {
                              final selection = _wordLevel != null
                                  ? _DictationStartSelection.word(_wordLevel!)
                                  : _DictationStartSelection.sentence(
                                      _sentenceLevel!,
                                    );
                              Navigator.of(context).pop(selection);
                            },
                      style: KoreanChildDialog.filledButtonStyle().copyWith(
                        backgroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.disabled)) {
                            return const Color(0xFFD5E3EE);
                          }
                          return KoreanChildDialog.primary;
                        }),
                        foregroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.disabled)) {
                            return const Color(0xFF7B94A8);
                          }
                          return Colors.white;
                        }),
                      ),
                      child: const Text('시작'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF12345B),
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({
    super.key,
    required this.label,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFFFE08A) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 92,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFFE4AE28)
                  : const Color(0xFFB7E3F5),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF173D67),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(
                  color: Color(0xFF52708C),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
