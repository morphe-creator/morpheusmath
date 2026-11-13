import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_pronunciation.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

/// 소리를 듣고 같은 글자나 적을 글자를 고른다.
///
/// 보기는 한 번 누르면 그 소리를 듣고, 같은 보기를 한 번 더 누르면 답이 정해진다.
class KoreanHangulPronunciationScreen extends ConsumerStatefulWidget {
  const KoreanHangulPronunciationScreen({
    super.key,
    required this.level,
    this.questions,
    this.random,
    this.wrongAgeId,
    this.playSounds = true,
    this.speakText,
    this.choicePreview,
    this.stage,
    this.onFinished,
  });

  final KoreanHangulLearningLevel level;

  /// 한글학습소 발음 단계(1~6). 있으면 그 단계 문제에서 뽑는다.
  final int? stage;

  /// 한 판을 마치면 맞힌 수와 전체 문항 수를 알려 준다.
  final void Function(int correct, int total)? onFinished;

  /// 테스트를 위해 문항을 고정할 때 쓴다. 없으면 레벨 은행에서 고른다.
  final List<KoreanHangulPracticeQuestion>? questions;
  final Random? random;

  /// 한글 놀이 레벨 식별자. 없으면 틀린문제에 저장하지 않는다.
  final String? wrongAgeId;

  /// 효과음. 위젯 테스트에서는 끈다.
  final bool playSounds;

  /// 테스트에서 음성 엔진 대신 글자를 받는다. 없으면 한국어 TTS를 쓴다.
  final Future<void> Function(String text)? speakText;

  /// 테스트에서 보기 미리듣기를 고정한다. 없으면 설정값을 읽는다.
  final bool? choicePreview;

  @override
  ConsumerState<KoreanHangulPronunciationScreen> createState() =>
      _KoreanHangulPronunciationScreenState();
}

class _KoreanHangulPronunciationScreenState
    extends ConsumerState<KoreanHangulPronunciationScreen> {
  late List<KoreanHangulPracticeItem> _items;
  var _index = 0;
  int? _selected;
  var _answered = false;
  var _correct = 0;
  var _finished = false;

  @override
  void initState() {
    super.initState();
    _items = _draw();
  }

  List<KoreanHangulPracticeItem> _draw() {
    final random = widget.random ?? Random();
    final injected = widget.questions;
    final stage = widget.stage;
    final round = injected != null
        ? [...injected]
        : stage != null
        ? KoreanHangulPronunciation.drawStage(stage, random)
        : KoreanHangulPronunciation.drawRound(widget.level, random);
    return [for (final question in round) question.shuffled(random)];
  }

  String get _instruction {
    if (_selected != null && !_answered) {
      return '정답이면 한 번 더 눌러 줘요.';
    }
    return switch (widget.level) {
      KoreanHangulLearningLevel.preschool => '발음을 듣고 같은 글자를 골라 봐요.',
      KoreanHangulLearningLevel.grade1 => '자음, 모음, 낱말의 소리를 듣고 골라 봐요.',
      KoreanHangulLearningLevel.grade2 => '들리는 발음에 맞는 글자를 골라 봐요.',
    };
  }

  bool get _previewOn {
    final fixed = widget.choicePreview;
    if (fixed != null) return fixed;
    try {
      return ref.read(hangulChoicePreviewEnabledProvider);
    } catch (_) {
      return true;
    }
  }

  Future<void> _speak(String? text) async {
    if (text == null || text.isEmpty) return;
    final injected = widget.speakText;
    if (injected != null) {
      await injected(text);
      return;
    }
    try {
      await ref
          .read(wordTtsServiceProvider)
          .speakKorean(text, rate: ref.read(hangulSpeechRateProvider));
    } catch (error) {
      debugPrint('발음 연습 음성: $error');
    }
  }

  Future<void> _speakCurrent() => _speak(_items[_index].question.audioText);

  Future<void> _select(int choice) async {
    if (_answered || _finished) return;
    if (_selected != choice) {
      setState(() => _selected = choice);
      if (_previewOn) {
        await _speak(
          KoreanHangulPronunciation.spokenLabel(_items[_index].choices[choice]),
        );
      }
      return;
    }
    _confirm(choice);
  }

  void _confirm(int choice) {
    final item = _items[_index];
    final correct = choice == item.correctIndex;
    setState(() {
      _selected = choice;
      _answered = true;
      if (correct) _correct++;
    });
    final ageId = widget.wrongAgeId;
    if (!correct && ageId != null) {
      final question = item.question;
      unawaited(
        KoreanHangulWrongNote.remember(
          ageId: ageId,
          source: KoreanHangulWrongSource.pronounce,
          questionId: question.id,
          prompt: question.prompt,
          choices: item.choices,
          correctIndex: item.correctIndex,
          explanation: question.explanation,
          audioText: question.audioText,
        ),
      );
    }
    if (widget.playSounds) {
      final sound = ref.read(quizSoundServiceProvider);
      unawaited(correct ? sound.playCorrect() : sound.playWrong());
    }
  }

  void _next() {
    if (!_answered) return;
    if (_index == _items.length - 1) {
      setState(() => _finished = true);
      widget.onFinished?.call(_correct, _items.length);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
  }

  void _restart() {
    setState(() {
      _items = _draw();
      _index = 0;
      _selected = null;
      _answered = false;
      _correct = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('발음 연습'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            key: const Key('pronounce-settings'),
            tooltip: '설정',
            onPressed: () => showPronunciationSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.icon(
            key: const Key('pronounce-next'),
            onPressed: _answered ? _next : null,
            icon: Icon(
              _index == _items.length - 1
                  ? Icons.flag_outlined
                  : Icons.chevron_right,
            ),
            label: Text(_index == _items.length - 1 ? '결과 보기' : '다음'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF287BC1),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFD6E5EE),
              disabledForegroundColor: const Color(0xFF6E8494),
              minimumSize: const Size(0, 36),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF75D1F5), Color(0xFFFFEBC8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: _finished ? _result() : _lesson(),
          ),
        ),
      ),
    );
  }

  Widget _lesson() {
    final item = _items[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_index + 1}/${_items.length}  $_instruction',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF173D67),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _Board(
            item: item,
            selected: _selected,
            answered: _answered,
            onSelect: _select,
            onSpeak: _speakCurrent,
          ),
        ),
      ],
    );
  }

  Widget _result() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$_correct/${_items.length}',
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _restart, child: const Text('다시 하기')),
        ],
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.item,
    required this.selected,
    required this.answered,
    required this.onSelect,
    required this.onSpeak,
  });

  final KoreanHangulPracticeItem item;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final question = item.question;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                children: [
                  Text(
                    question.prompt,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF173D67),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SizedBox.expand(
                      child: FilledButton(
                        key: const Key('pronounce-speaker'),
                        onPressed: onSpeak,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF287BC1),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.all(8),
                        ),
                        child: const FittedBox(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.volume_up_rounded, size: 72),
                              SizedBox(height: 4),
                              Text(
                                '들어 봐',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (answered) ...[
                    const SizedBox(height: 8),
                    Text(
                      question.explanation,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF204B38),
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: _ChoiceGrid(
            item: item,
            selected: selected,
            answered: answered,
            onSelect: onSelect,
          ),
        ),
      ],
    );
  }
}

class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({
    required this.item,
    required this.selected,
    required this.answered,
    required this.onSelect,
  });

  final KoreanHangulPracticeItem item;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final count = item.choices.length;
    final rows = (count / 2).ceil();
    return Column(
      children: [
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _at(row * 2)),
                const SizedBox(width: 8),
                Expanded(
                  child: row * 2 + 1 < count
                      ? _at(row * 2 + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _at(int index) {
    return _Choice(
      key: ValueKey('pronounce-choice-$index'),
      label: item.choices[index],
      preview: !answered && selected == index,
      correct: answered && index == item.correctIndex,
      wrong: answered && selected == index && index != item.correctIndex,
      onTap: answered ? null : () => onSelect(index),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.preview,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });

  final String label;
  final bool preview;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? const Color(0xFFBFEFC7)
        : wrong
        ? const Color(0xFFFFCACA)
        : preview
        ? const Color(0xFFD7F0FF)
        : Colors.white;
    return SizedBox.expand(
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: preview ? const Color(0xFF287BC1) : const Color(0xFF9ED7F2),
            width: preview ? 3 : 2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnnexChoiceFontScope(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF173D67),
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
