import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/syn_ant_entry_tile.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_study_font_scale.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/prep_adverb_contrast_card.dart';

/// 주관식(cloze) 정답 제출 후 — 유의어·반의어·형태 분석 해설
class ClozeQuizExplanationPanel extends ConsumerStatefulWidget {
  const ClozeQuizExplanationPanel({
    super.key,
    required this.group,
    required this.wordEn,
    required this.wordKo,
    required this.isCorrect,
    required this.metrics,
  });

  final WordGroup group;
  final String wordEn;
  final String wordKo;
  final bool isCorrect;
  final WordStudyMetrics metrics;

  @override
  ConsumerState<ClozeQuizExplanationPanel> createState() =>
      _ClozeQuizExplanationPanelState();
}

class _ClozeQuizExplanationPanelState
    extends ConsumerState<ClozeQuizExplanationPanel> {
  var _speechSerial = 0;

  @override
  void dispose() {
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).stop());
    super.dispose();
  }

  String _interpretationKo(WordGroup group) {
    final fromGroup = group.exampleKo?.trim() ?? '';
    if (fromGroup.isNotEmpty) return fromGroup;
    return group.cloze?.exampleKo.trim() ?? '';
  }

  String _colloquialKo(WordGroup group) => group.colloquialKo?.trim() ?? '';

  void _speakSynAnt(SynAntEntry entry) {
    final serial = ++_speechSerial;
    final tts = ref.read(wordTtsServiceProvider);
    unawaited(() async {
      await tts.speakWordAndMeaning(en: entry.en, ko: entry.ko);
      if (!mounted || serial != _speechSerial) return;
    }());
  }

  @override
  Widget build(BuildContext context) {
    final metrics = widget.metrics;
    final group = widget.group;
    final sectionStyle = TextStyle(
      color: WordLibraryPalette.rose,
      fontWeight: FontWeight.bold,
      fontSize: metrics.fs(12),
    );
    final itemStyle = TextStyle(
      color: Colors.white,
      fontSize: metrics.fs(13),
      height: 1.35,
    );
    final subStyle = itemStyle.copyWith(color: Colors.white70);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: widget.isCorrect
              ? Colors.lightGreenAccent.withValues(alpha: 0.35)
              : Colors.redAccent.withValues(alpha: 0.35),
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(metrics.sp(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isCorrect ? '정답' : '정답 · 정리',
              style: sectionStyle.copyWith(
                color: widget.isCorrect
                    ? Colors.lightGreenAccent
                    : Colors.orangeAccent,
              ),
            ),
            SizedBox(height: metrics.sp(4)),
            Text(
              '${widget.wordEn} — ${widget.wordKo}',
              style: itemStyle.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: metrics.fs(15),
                color: widget.isCorrect
                    ? Colors.lightGreenAccent
                    : Colors.white,
              ),
            ),
            if (_interpretationKo(group).isNotEmpty ||
                _colloquialKo(group).isNotEmpty) ...[
              SizedBox(height: metrics.sp(8)),
              Text('해석', style: sectionStyle),
              SizedBox(height: metrics.sp(4)),
              if (_interpretationKo(group).isNotEmpty)
                Text(_interpretationKo(group), style: subStyle),
              if (_colloquialKo(group).isNotEmpty) ...[
                SizedBox(height: metrics.sp(4)),
                Text(_colloquialKo(group), style: subStyle),
              ],
            ],
            if (group.difference.trim().isNotEmpty) ...[
              SizedBox(height: metrics.sp(8)),
              Text('구분', style: sectionStyle),
              SizedBox(height: metrics.sp(4)),
              Text(group.difference.trim(), style: subStyle),
            ],
            Padding(
              padding: EdgeInsets.only(top: metrics.sp(8)),
              child: PrepAdverbContrastCard(
                lemma: widget.wordEn,
                pos: group.cloze?.agreement.wordClass,
                clozeSentence: group.cloze?.sentence,
                metrics: metrics,
                compact: true,
              ),
            ),
            if (group.morpheme != null &&
                group.morpheme!.structureKo.isNotEmpty) ...[
              SizedBox(height: metrics.sp(8)),
              Text('형태 분석', style: sectionStyle),
              SizedBox(height: metrics.sp(4)),
              Text(group.morpheme!.structureKo, style: subStyle),
            ],
            if (group.synonyms.isNotEmpty || group.antonyms.isNotEmpty) ...[
              SizedBox(height: metrics.sp(8)),
              SynAntTwoColumn(
                synonyms: group.synonyms,
                antonyms: group.antonyms,
                onSpeak: _speakSynAnt,
                titleStyle: sectionStyle,
                itemStyle: subStyle,
                titleSpacing: metrics.sp(3),
                columnSpacing: metrics.sp(8),
                itemSpacing: metrics.sp(2),
                iconSize: metrics.sp(13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}