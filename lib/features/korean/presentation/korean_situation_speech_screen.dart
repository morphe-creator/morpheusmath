import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_study_theme.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech_voice_repository.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_editor_screen.dart';

/// 누가 한 말을 듣고, 뭐라고 말하면 좋을지 네 답 중에서 고른다.
class KoreanSituationSpeechScreen extends ConsumerStatefulWidget {
  const KoreanSituationSpeechScreen({
    super.key,
    required this.level,
    this.questions,
    this.random,
    this.wrongAgeId,
    this.playSounds = true,
    this.advanced = false,
    this.speakText,
    this.onFinished,
  });

  final KoreanHangulLearningLevel level;

  /// 한 판을 마치면 맞힌 수와 전체 문항 수를 알려 준다.
  final void Function(int correct, int total)? onFinished;
  final List<KoreanSituationSpeechQuestion>? questions;
  final Random? random;
  final String? wrongAgeId;
  final bool playSounds;
  final bool advanced;

  /// 테스트에서 음성 엔진 대신 글자를 받는다.
  final Future<void> Function(String text)? speakText;

  @override
  ConsumerState<KoreanSituationSpeechScreen> createState() =>
      _KoreanSituationSpeechScreenState();
}

class _KoreanSituationSpeechScreenState
    extends ConsumerState<KoreanSituationSpeechScreen> {
  final _random = Random();
  late List<KoreanSituationSpeechQuestion> _items;
  var _index = 0;
  KoreanSituationSpeechQuestion? _presented;
  var _selected = -1;
  var _answered = false;
  var _correct = 0;
  var _finished = false;
  final _voicePlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    final base =
        widget.questions ??
        (widget.advanced
            ? KoreanSituationSpeech.advancedQuestionsFor(widget.level)
            : KoreanSituationSpeech.questionsFor(widget.level));
    final overrides = widget.questions == null
        ? ref.read(koreanSituationSpeechRepositoryProvider).loadOverrides()
        : const <String, KoreanSituationSpeechQuestion>{};
    final source = [for (final item in base) overrides[item.id] ?? item];
    _items = [...source]..shuffle(widget.random ?? _random);
    if (_items.isNotEmpty) _present(0);
  }

  void _present(int index) {
    _index = index;
    _presented = _items[index].shuffled(widget.random ?? _random);
    _selected = -1;
    _answered = false;
  }

  @override
  void dispose() {
    _voicePlayer.dispose();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    if (text.isEmpty) return;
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
      debugPrint('상황에 맞는 말 음성: $error');
    }
  }

  Future<void> _speakQuestion(KoreanSituationSpeechQuestion item) async {
    final path = ref
        .read(koreanSituationSpeechVoiceRepositoryProvider)
        .pathFor(item.id, kind: 'prompt');
    if (path != null) {
      try {
        await _voicePlayer.stop();
        await _voicePlayer.play(DeviceFileSource(path));
        return;
      } catch (error) {
        debugPrint('부모님 녹음 재생 실패: $error');
      }
    }
    await _speak(item.line);
  }

  void _select(int index) {
    if (_answered || _finished) return;
    final item = _presented;
    if (item == null) return;
    setState(() => _selected = index);
    if (ref.read(hangulChoicePreviewEnabledProvider)) {
      unawaited(_speak(item.choices[index]));
    }
  }

  void _check() {
    final item = _presented;
    if (item == null || _selected < 0 || _answered) return;
    final correct = item.choices[_selected] == item.answer;
    setState(() {
      _answered = true;
      if (correct) _correct++;
    });
    final ageId = widget.wrongAgeId;
    if (!correct && ageId != null) {
      final correctIndex = item.choices.indexOf(item.answer);
      if (correctIndex >= 0) {
        unawaited(
          KoreanHangulWrongNote.remember(
            ageId: ageId,
            source: KoreanHangulWrongSource.speech,
            questionId: item.id,
            prompt: '${item.speakerLabel} ${item.line}',
            choices: item.choices,
            correctIndex: correctIndex,
            explanation: item.explanation,
            audioText: item.line,
          ),
        );
      }
    }
    if (widget.playSounds) {
      final sound = ref.read(quizSoundServiceProvider);
      unawaited(correct ? sound.playCorrect() : sound.playWrong());
    }
  }

  void _next() {
    if (!_answered) return;
    if (_index >= _items.length - 1) {
      setState(() => _finished = true);
      widget.onFinished?.call(_correct, _items.length);
      return;
    }
    setState(() => _present(_index + 1));
  }

  void _restart() {
    setState(() {
      _items.shuffle(widget.random ?? _random);
      _correct = 0;
      _finished = false;
      if (_items.isNotEmpty) _present(0);
    });
  }

  Future<void> _openParentRecording() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            KoreanSituationSpeechEditorScreen(level: widget.level),
      ),
    );
    if (!mounted || widget.questions != null) return;
    final overrides = ref
        .read(koreanSituationSpeechRepositoryProvider)
        .loadOverrides();
    final base = widget.advanced
        ? KoreanSituationSpeech.advancedQuestionsFor(widget.level)
        : KoreanSituationSpeech.questionsFor(widget.level);
    setState(() {
      _items = [for (final item in base) overrides[item.id] ?? item]
        ..shuffle(widget.random ?? _random);
      _correct = 0;
      _finished = false;
      if (_items.isNotEmpty) _present(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: elementaryLightStudyTheme(),
      child: Scaffold(
        backgroundColor: const Color(0xFFBFE8FF),
        appBar: AppBar(
          title: Text(
            widget.advanced ? '상황에 맞는 말 · 심화' : '상황에 맞는 말',
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontWeight: FontWeight.w900,
            ),
          ),
          backgroundColor: const Color(0xFFE8F4FC),
          elevation: 0,
          foregroundColor: const Color(0xFF12345B),
          surfaceTintColor: Colors.transparent,
          actions: [
            TextButton.icon(
              key: const Key('situation-speech-parent-recording'),
              onPressed: _openParentRecording,
              icon: const Icon(Icons.mic_none_outlined, size: 18),
              label: const Text('부모님 녹음'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF12345B),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const AnnexChoiceFontControls(),
            IconButton(
              key: const Key('situation-speech-settings'),
              tooltip: '소리 설정',
              onPressed: () => showPronunciationSettings(context),
              icon: const Icon(Icons.settings_outlined),
            ),
            FilledButton.icon(
              key: const Key('speech-next'),
              onPressed: _answered ? _next : null,
              icon: const Icon(Icons.chevron_right),
              label: const Text('다음'),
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _finished || _items.isEmpty ? _result() : _lesson(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _lesson() {
    final item = _presented!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_index + 1}/${_items.length}  들은 말에 알맞게 답해 봐요.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF173D67),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final sideBySide = useSideBySideLearningLayout(context, constraints.maxWidth);
              final question = _QuestionPane(
                item: item,
                answered: _answered,
                expandSpeaker: sideBySide,
                onSpeak: () => _speakQuestion(item),
              );
              final answers = _AnswerPane(
                item: item,
                selected: _selected,
                answered: _answered,
                onSelect: _select,
              );
              if (!sideBySide) {
                return Column(
                  children: [
                    question,
                    const SizedBox(height: 8),
                    Expanded(child: answers),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: question),
                  const SizedBox(width: 10),
                  Expanded(flex: 6, child: answers),
                ],
              );
            },
          ),
        ),
        if (!_answered) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: const Key('speech-check'),
              onPressed: _selected < 0 ? null : _check,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('이 말로 할게요'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF287BC1),
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _result() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _items.isEmpty ? '문제가 없어요.' : '$_correct/${_items.length}',
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (_items.isNotEmpty) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: _restart, child: const Text('다시 하기')),
          ],
        ],
      ),
    );
  }
}

class _QuestionPane extends StatelessWidget {
  const _QuestionPane({
    required this.item,
    required this.answered,
    required this.expandSpeaker,
    required this.onSpeak,
  });

  final KoreanSituationSpeechQuestion item;
  final bool answered;
  final bool expandSpeaker;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final speaker = FilledButton(
      key: const Key('speech-speaker'),
      onPressed: onSpeak,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF287BC1),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.all(8),
        minimumSize: const Size(0, 72),
      ),
      child: const FittedBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.volume_up_rounded, size: 48),
            SizedBox(height: 4),
            Text(
              '질문 듣기',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              item.speakerLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF173D67),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            if (expandSpeaker) Expanded(child: speaker) else speaker,
            const SizedBox(height: 8),
            Text(
              item.line,
              key: const Key('speech-line'),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.3,
              ),
            ),
            if (answered) ...[
              const SizedBox(height: 6),
              Text(
                item.explanation,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF204B38), height: 1.3),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerPane extends StatelessWidget {
  const _AnswerPane({
    required this.item,
    required this.selected,
    required this.answered,
    required this.onSelect,
  });

  final KoreanSituationSpeechQuestion item;
  final int selected;
  final bool answered;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '뭐라고 말해야할까요?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF173D67),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: item.usesTwoByTwo
              ? _grid()
              : Column(
                  children: [
                    for (
                      var index = 0;
                      index < item.choices.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: 8),
                      Expanded(child: _choice(index)),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _grid() {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: _choice(0)),
              const SizedBox(width: 8),
              Expanded(child: _choice(1)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _choice(2)),
              const SizedBox(width: 8),
              Expanded(child: _choice(3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _choice(int index) {
    final label = item.choices[index];
    final picked = selected == index;
    final correct = answered && label == item.answer;
    final wrong = answered && picked && label != item.answer;
    final color = correct
        ? const Color(0xFFBFEFC7)
        : wrong
        ? const Color(0xFFFFCACA)
        : picked
        ? const Color(0xFFD7F0FF)
        : Colors.white;
    return SizedBox.expand(
      child: Material(
        key: ValueKey('speech-choice-$index'),
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: picked ? const Color(0xFF287BC1) : const Color(0xFF9ED7F2),
            width: picked ? 3 : 2,
          ),
        ),
        child: InkWell(
          onTap: answered ? null : () => onSelect(index),
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: AnnexChoiceFontScope(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: item.usesTwoByTwo ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF173D67),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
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
