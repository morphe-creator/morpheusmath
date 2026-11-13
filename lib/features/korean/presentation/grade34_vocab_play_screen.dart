import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

const double _kVocabOptionDimOpacity = 0.42;
const Color _kVocabCorrectFill = Color(0xFFD8F5E3);
const Color _kVocabCorrectBorder = Color(0xFF21824A);
const Color _kVocabWrongFill = Color(0xFFFFE1E1);
const Color _kVocabWrongBorder = Color(0xFFC4453A);

/// 본관 어휘학습소 「3·4학년 어휘」한 판. 문제지 테마를 쓴다.
class Grade34VocabPlayScreen extends ConsumerStatefulWidget {
  const Grade34VocabPlayScreen({
    super.key,
    required this.levelNumber,
    this.random,
    this.session,
    this.onFinished,
  });

  final int levelNumber;
  final Random? random;

  /// 테스트나 미리보기용. 있으면 단계 은행 대신 이 판을 연다.
  final Grade34VocabSession? session;
  final void Function(int correct, int total, List<String> collectedIds)?
  onFinished;

  @override
  ConsumerState<Grade34VocabPlayScreen> createState() =>
      _Grade34VocabPlayScreenState();
}

class _Grade34VocabPlayScreenState
    extends ConsumerState<Grade34VocabPlayScreen> {
  late Grade34VocabSession _session;
  late String _title;
  String? _placedBlank;
  String? _picked;
  var _reported = false;
  final _writeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _title = Grade34Vocab.levelByNumber(widget.levelNumber).title;
    _session =
        widget.session ??
        Grade34VocabSession.forLevel(widget.levelNumber, random: widget.random);
    _prepareItem();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeSpeakListen();
    });
  }

  @override
  void dispose() {
    _writeController.dispose();
    super.dispose();
  }

  void _prepareItem() {
    _placedBlank = null;
    _picked = null;
    _writeController.clear();
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    await ref
        .read(wordTtsServiceProvider)
        .speakKorean(text, rate: ref.read(hangulSpeechRateProvider));
  }

  Future<void> _maybeSpeakListen() async {
    if (_session.isEmpty || _session.finished) return;
    if (_session.current.kind != Grade34VocabActivityKind.listenChoice) return;
    await _speak(_session.current.speakText);
  }

  Future<void> _readPrompt() async {
    if (_session.finished || _session.isEmpty) return;
    final question = _session.current;
    final text = question.speakText.isNotEmpty
        ? question.speakText
        : question.prompt;
    await _speak(text);
  }

  void _playSound(bool correct) {
    final sound = ref.read(quizSoundServiceProvider);
    unawaited(correct ? sound.playCorrect() : sound.playWrong());
  }

  void _onChoice(String value) {
    if (_session.finished || _session.resolved) return;
    setState(() => _picked = value);
    final ok = _session.submit(value);
    _playSound(ok);
    setState(() {});
    if (ok) return;
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted || _session.resolved) return;
      setState(() => _picked = null);
    });
  }

  void _placeBlank(String word) {
    if (_session.finished || _session.resolved) return;
    setState(() => _placedBlank = word);
    final ok = _session.submit(word);
    _playSound(ok);
    if (!ok) {
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        setState(() => _placedBlank = null);
      });
    }
  }

  bool _willFinishAfterNext() {
    if (!_session.resolved) return false;
    if (_session.retryPhase) {
      return _session.displayNumber == _session.displayTotal;
    }
    return _session.displayNumber == _session.scoredTotal &&
        !_session.hasPendingRetries;
  }

  String _nextLabel() {
    if (_willFinishAfterNext()) return '결과 보기';
    if (!_session.retryPhase &&
        _session.displayNumber == _session.scoredTotal &&
        _session.hasPendingRetries) {
      return '다시 풀기';
    }
    return '다음';
  }

  void _next() {
    if (!_session.canAdvance) return;
    if (_willFinishAfterNext()) {
      _session.next();
      if (!_reported) {
        _reported = true;
        widget.onFinished?.call(
          _session.firstTryCorrect,
          _session.scoredTotal,
          _session.collectedIds.toList(),
        );
      }
      setState(() {});
      return;
    }
    _session.next();
    _prepareItem();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeSpeakListen();
    });
  }

  void _restart() {
    setState(() {
      _session = Grade34VocabSession.forLevel(
        widget.levelNumber,
        random: widget.random,
      );
      _reported = false;
      _prepareItem();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeSpeakListen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      appBar: KoreanVocabularyPaper.appBar(
        '3·4학년 어휘  ·  $_title',
        trailingAction: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: const Key('grade34-vocab-settings'),
              tooltip: '소리 설정',
              onPressed: () => showPronunciationSettings(context),
              icon: const Icon(Icons.settings_outlined),
            ),
            FilledButton.icon(
              key: const Key('grade34-vocab-next'),
              onPressed: _session.canAdvance ? _next : null,
              icon: Icon(
                _willFinishAfterNext()
                    ? Icons.flag_outlined
                    : Icons.chevron_right,
              ),
              label: Text(_nextLabel()),
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                disabledBackgroundColor: SocialStudyChrome.paperDeep,
                disabledForegroundColor: SocialStudyChrome.inkSoft,
                minimumSize: const Size(0, 36),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
          ],
        ),
      ),
      body: KoreanVocabularyPaper(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: _session.isEmpty
                ? const Center(child: Text('이 단계의 낱말을 불러오지 못했어요.'))
                : _session.finished
                ? _ResultPanel(
                    correct: _session.firstTryCorrect,
                    total: _session.scoredTotal,
                    passed: _session.passed,
                    onRestart: _restart,
                  )
                : _lesson(),
          ),
        ),
      ),
    );
  }

  Widget _lesson() {
    final question = _session.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              _session.retryPhase
                  ? '다시 ${_session.displayNumber}/${_session.displayTotal}'
                  : '${_session.displayNumber}/${_session.displayTotal}',
              style: const TextStyle(
                color: SocialStudyChrome.seal,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _session.retryPhase
                    ? '아까 틀린 낱말을 다시 풀어 봐요.'
                    : question.kind.instruction,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(child: _activity(question)),
        if (_session.resolved)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _session.missedCurrent && !_session.current.isRetry
                  ? '이번에는 맞혔어요. 이 낱말은 마지막에 한 번 더 만나요.'
                  : '정답이에요! 아래의 다음 버튼을 눌러 봐요.',
              style: TextStyle(
                color: _session.missedCurrent
                    ? SocialStudyChrome.market
                    : SocialStudyChrome.peace,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  Widget _activity(Grade34VocabQuestion question) {
    return switch (question.kind) {
      Grade34VocabActivityKind.meaningChoice ||
      Grade34VocabActivityKind.synonymAntonym => _ChoiceActivity(
        prompt: question.prompt,
        promptBig: true,
        choices: question.choices,
        answer: question.answer,
        selected: _picked,
        resolved: _session.resolved,
        onRead: _readPrompt,
        onChoose: _onChoice,
      ),
      Grade34VocabActivityKind.listenChoice => _ChoiceActivity(
        prompt: question.prompt,
        promptBig: false,
        choices: question.choices,
        answer: question.answer,
        selected: _picked,
        resolved: _session.resolved,
        onRead: _readPrompt,
        onChoose: _onChoice,
        readLabel: '다시 들려 주기',
      ),
      Grade34VocabActivityKind.blankFill => _BlankActivity(
        prompt: question.prompt,
        hint: question.target.childMeaning,
        choices: question.choices,
        answer: question.answer,
        placed: _placedBlank,
        resolved: _session.resolved,
        onPlace: _placeBlank,
        onRead: _readPrompt,
      ),
      Grade34VocabActivityKind.choseongWrite => _WriteActivity(
        prompt: question.prompt,
        slots: question.choseongSlots,
        controller: _writeController,
        resolved: _session.resolved,
        missed: _session.missedCurrent,
        answer: question.answer,
        onRead: _readPrompt,
        onSubmit: _onChoice,
      ),
    };
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: SocialStudyChrome.paperCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: SocialStudyChrome.line),
    ),
    child: child,
  );
}

class _ReadButton extends StatelessWidget {
  const _ReadButton({required this.onPressed, this.label = '소리 듣기'});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.volume_up_rounded),
      label: Text(label),
      style: TextButton.styleFrom(foregroundColor: SocialStudyChrome.seal),
    );
  }
}

class _ChoiceActivity extends StatelessWidget {
  const _ChoiceActivity({
    required this.prompt,
    required this.promptBig,
    required this.choices,
    required this.answer,
    required this.selected,
    required this.resolved,
    required this.onRead,
    required this.onChoose,
    this.readLabel = '소리 듣기',
  });

  final String prompt;
  final bool promptBig;
  final List<String> choices;
  final String answer;
  final String? selected;
  final bool resolved;
  final VoidCallback onRead;
  final ValueChanged<String> onChoose;
  final String readLabel;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: SizedBox()),
              _ReadButton(onPressed: onRead, label: readLabel),
            ],
          ),
          Text(
            prompt,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w900,
              fontSize: promptBig ? 28 : 16,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: choices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                return _choiceButton(i);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _choiceButton(int index) {
    final choice = choices[index];
    final isAnswer = choice == answer;
    final isWrongPick = selected == choice && choice != answer;
    final showCorrect = resolved && isAnswer;
    final dim = resolved && !isAnswer;
    final border = showCorrect
        ? _kVocabCorrectBorder
        : isWrongPick
        ? _kVocabWrongBorder
        : SocialStudyChrome.line;
    final fill = showCorrect
        ? _kVocabCorrectFill
        : isWrongPick
        ? _kVocabWrongFill
        : SocialStudyChrome.paper;
    return Opacity(
      key: Key('grade34-vocab-choice-fade-$index'),
      opacity: dim ? _kVocabOptionDimOpacity : 1,
      child: IgnorePointer(
        ignoring: resolved,
        child: OutlinedButton(
          key: Key('grade34-vocab-choice-$index'),
          onPressed: () => onChoose(choice),
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: SocialStudyChrome.ink,
            backgroundColor: fill,
            side: BorderSide(
              color: border,
              width: showCorrect || isWrongPick ? 2.5 : 2,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          child: Row(
            children: [
              if (showCorrect)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: _kVocabCorrectBorder,
                    size: 22,
                  ),
                ),
              if (isWrongPick)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.cancel_rounded,
                    color: _kVocabWrongBorder,
                    size: 22,
                  ),
                ),
              Expanded(
                child: Text(
                  '${koreanVocabularyChoiceMarker(index)}  $choice',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: SocialStudyChrome.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlankActivity extends StatelessWidget {
  const _BlankActivity({
    required this.prompt,
    required this.hint,
    required this.choices,
    required this.answer,
    required this.placed,
    required this.resolved,
    required this.onPlace,
    required this.onRead,
  });

  final String prompt;
  final String hint;
  final List<String> choices;
  final String answer;
  final String? placed;
  final bool resolved;
  final ValueChanged<String> onPlace;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: SizedBox()),
              _ReadButton(onPressed: onRead),
            ],
          ),
          Text(
            prompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: SocialStudyChrome.inkSoft),
          ),
          const SizedBox(height: 12),
          DragTarget<String>(
            onAcceptWithDetails: (details) => onPlace(details.data),
            builder: (context, candidate, _) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: candidate.isNotEmpty
                      ? const Color(0xFFFFF0B8)
                      : placed == null
                      ? SocialStudyChrome.paper
                      : placed == answer
                      ? _kVocabCorrectFill
                      : _kVocabWrongFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: placed == null
                        ? SocialStudyChrome.line
                        : placed == answer
                        ? _kVocabCorrectBorder
                        : _kVocabWrongBorder,
                    width: 2,
                  ),
                ),
                child: Text(
                  placed ?? '이곳으로 끌어다 놓아요',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: placed == null
                        ? SocialStudyChrome.inkSoft
                        : SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [for (var i = 0; i < choices.length; i++) _optionChip(i)],
          ),
        ],
      ),
    );
  }

  Widget _optionChip(int index) {
    final word = choices[index];
    final correct = resolved && word == answer;
    final wrong = placed == word && word != answer;
    final dim = resolved && !correct;
    final chip = _chip(
      word,
      selected: placed == word,
      correct: correct,
      wrong: wrong,
    );
    final faded = Opacity(
      key: Key('grade34-vocab-choice-fade-$index'),
      opacity: dim ? _kVocabOptionDimOpacity : 1,
      child: GestureDetector(
        onTap: resolved ? null : () => onPlace(word),
        child: chip,
      ),
    );
    if (resolved) return faded;
    return Draggable<String>(
      data: word,
      feedback: Material(
        color: Colors.transparent,
        child: _chip(word, selected: true),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: _chip(word)),
      child: faded,
    );
  }

  Widget _chip(
    String text, {
    bool selected = false,
    bool correct = false,
    bool wrong = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: correct
            ? _kVocabCorrectFill
            : wrong
            ? _kVocabWrongFill
            : selected
            ? const Color(0xFFFFF0B8)
            : SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: correct
              ? _kVocabCorrectBorder
              : wrong
              ? _kVocabWrongBorder
              : selected
              ? const Color(0xFFE0A51B)
              : SocialStudyChrome.line,
          width: correct || wrong ? 2.5 : 2,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: SocialStudyChrome.ink,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      ),
    );
  }
}

class _WriteActivity extends StatelessWidget {
  const _WriteActivity({
    required this.prompt,
    required this.slots,
    required this.controller,
    required this.resolved,
    required this.missed,
    required this.answer,
    required this.onRead,
    required this.onSubmit,
  });

  final String prompt;
  final List<String> slots;
  final TextEditingController controller;
  final bool resolved;
  final bool missed;
  final String answer;
  final VoidCallback onRead;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: SizedBox()),
              _ReadButton(onPressed: onRead),
            ],
          ),
          Text(
            prompt,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '초성  ${slots.join(' ')}',
            key: const Key('grade34-vocab-choseong-hint'),
            style: const TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
              fontSize: 28,
              letterSpacing: 4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('grade34-vocab-write-field'),
            controller: controller,
            readOnly: resolved,
            enabled: true,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 22,
              color: SocialStudyChrome.ink,
            ),
            decoration: InputDecoration(
              hintText: '낱말을 써 보세요',
              filled: true,
              fillColor: resolved
                  ? _kVocabCorrectFill
                  : SocialStudyChrome.paper,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: SocialStudyChrome.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: resolved
                      ? _kVocabCorrectBorder
                      : SocialStudyChrome.line,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: resolved
                      ? _kVocabCorrectBorder
                      : SocialStudyChrome.seal,
                ),
              ),
            ),
            onSubmitted: (value) {
              if (!resolved && value.trim().isNotEmpty) {
                onSubmit(value.trim());
              }
            },
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const Key('grade34-vocab-write-submit'),
            onPressed: resolved
                ? null
                : () {
                    final value = controller.text.trim();
                    if (value.isNotEmpty) onSubmit(value);
                  },
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
            ),
            child: const Text('확인'),
          ),
          if (resolved) ...[
            const SizedBox(height: 8),
            Text(
              missed ? '정답은 "$answer"이에요.' : '바로 그 낱말이에요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: missed
                    ? SocialStudyChrome.market
                    : SocialStudyChrome.peace,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.correct,
    required this.total,
    required this.passed,
    required this.onRestart,
  });

  final int correct;
  final int total;
  final bool passed;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: SocialStudyChrome.paperCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SocialStudyChrome.line),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      passed
                          ? Icons.celebration_rounded
                          : Icons.emoji_emotions_outlined,
                      color: const Color(0xFFE0A51B),
                      size: 54,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      passed ? '잘했어요!' : '한 번 더 해 볼까요?',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$total문항 가운데 $correct개를 처음에 맞혔어요.',
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      passed
                          ? '이 단계를 통과했어요. 별 ${Grade34Vocab.starsForRound(correct, total: total)}개를 기록해요.'
                          : '다섯 개 이상 맞혀야 다음 단계가 열려요.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: SocialStudyChrome.seal,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      children: [
                        OutlinedButton(
                          key: const Key('grade34-vocab-restart'),
                          onPressed: onRestart,
                          child: const Text('다시 해 보기'),
                        ),
                        FilledButton(
                          key: const Key('grade34-vocab-pop'),
                          onPressed: () => Navigator.of(context).pop(),
                          style: FilledButton.styleFrom(
                            backgroundColor: SocialStudyChrome.seal,
                          ),
                          child: const Text('학습소로'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
          ),
        );
      },
    );
  }
}
