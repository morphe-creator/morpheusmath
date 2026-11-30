import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

const double _kVocabOptionDimOpacity = 0.42;
const Color _kVocabCorrectFill = Color(0xFFD8F5E3);
const Color _kVocabCorrectBorder = Color(0xFF21824A);
const Color _kVocabWrongFill = Color(0xFFFFE1E1);
const Color _kVocabWrongBorder = Color(0xFFC4453A);

/// 이 너비부터 3·4학년 어휘의 모든 유형을 좌우(왼쪽 문제 | 오른쪽 답)로 나눈다.
/// 더 좁은 세로 화면에서는 문제 위, 답 아래로 쌓는다.
const double kGrade34SideBySideMinWidth = 560;

/// 예전 이름. 「초성 보고 쓰기」도 같은 기준을 쓴다.
const double kGrade34WriteSideBySideMinWidth = kGrade34SideBySideMinWidth;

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

  /// 필기로 인식한 낱말. 3·4학년 쓰기는 필기 입력이 기본이다.
  String _inkText = '';

  /// 필기판을 새로 그릴 때마다 올린다(틀린 뒤 다시 쓰기).
  var _inkRound = 0;

  /// 필기 인식을 못 쓰는 기기(PC·웹)이거나 학생이 자판을 고른 경우.
  var _useKeyboard = !digitalInkSupported;

  @override
  void initState() {
    super.initState();
    _title = Grade34Vocab.levelByNumber(widget.levelNumber).title;
    _session =
        widget.session ??
        Grade34VocabSession.forLevel(widget.levelNumber, random: widget.random);
    _prepareItem();
    if (digitalInkSupported) {
      unawaited(DigitalInkService.instance.ensureKoreanReady());
    }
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
    _inkText = '';
    _inkRound++;
  }

  void _onWriteSubmit(String value) {
    if (_session.finished || _session.resolved) return;
    final answer = value.trim();
    if (answer.isEmpty) return;
    final ok = _session.submit(answer);
    _playSound(ok);
    setState(() {
      if (!ok) {
        // 틀리면 필기판과 입력칸을 비우고 다시 쓰게 한다.
        _inkText = '';
        _inkRound++;
        _writeController.clear();
      } else if (!_useKeyboard) {
        _inkText = answer;
      }
    });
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
        onSubmit: _onWriteSubmit,
        useKeyboard: _useKeyboard,
        canHandwrite: digitalInkSupported,
        inkText: _inkText,
        inkKey: '${question.id}-$_inkRound',
        onInkRecognized: (text) {
          if (_session.resolved) return;
          setState(() => _inkText = text);
        },
        onInkCleared: () {
          if (_session.resolved) return;
          setState(() => _inkText = '');
        },
        onToggleKeyboard: digitalInkSupported
            ? () => setState(() {
                _useKeyboard = !_useKeyboard;
                _inkText = '';
                _inkRound++;
                _writeController.clear();
              })
            : null,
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

/// 3·4학년 어휘 한 문항의 공통 틀: 왼쪽 문제, 오른쪽 답(보기·카드·필기판).
/// 좁은 세로 화면에서는 문제 위, 답 아래로 쌓는다.
/// 문제 쪽은 길면 스크롤되고, 답 쪽은 남은 높이를 모두 쓴다.
class _QuestionAnswerSplit extends StatelessWidget {
  const _QuestionAnswerSplit({
    required this.keyPrefix,
    required this.question,
    required this.answer,
  });

  /// 예: `grade34-vocab-choice` → `-layout-side`, `-question`, `-input`.
  final String keyPrefix;
  final Widget Function(bool compact) question;
  final Widget answer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= kGrade34SideBySideMinWidth;
        final questionPanel = _Panel(
          child: SingleChildScrollView(
            key: Key('$keyPrefix-question'),
            child: question(!sideBySide),
          ),
        );
        final answerPanel = _Panel(
          child: KeyedSubtree(key: Key('$keyPrefix-input'), child: answer),
        );
        if (sideBySide) {
          return Row(
            key: Key('$keyPrefix-layout-side'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: questionPanel),
              const SizedBox(width: 12),
              Expanded(flex: 6, child: answerPanel),
            ],
          );
        }
        return Column(
          key: Key('$keyPrefix-layout-stack'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(flex: 2, child: questionPanel),
            const SizedBox(height: 10),
            Expanded(flex: 3, child: answerPanel),
          ],
        );
      },
    );
  }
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
    // 왼쪽: 소리 듣기·문제 / 오른쪽: 보기
    return _QuestionAnswerSplit(
      keyPrefix: 'grade34-vocab-choice',
      question: (compact) => Column(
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
            key: const Key('grade34-vocab-prompt'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w900,
              fontSize: promptBig ? (compact ? 24 : 28) : 16,
              height: 1.35,
            ),
          ),
        ],
      ),
      answer: ListView.separated(
        key: const Key('grade34-vocab-choice-list'),
        itemCount: choices.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _choiceButton(i),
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
    // 왼쪽: 빈칸 문장·뜻 / 오른쪽: 빈칸 자리와 낱말 카드
    return _QuestionAnswerSplit(
      keyPrefix: 'grade34-vocab-blank',
      question: (compact) => Column(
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
            key: const Key('grade34-vocab-prompt'),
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
        ],
      ),
      answer: SingleChildScrollView(
        key: const Key('grade34-vocab-blank-options'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DragTarget<String>(
              key: const Key('grade34-vocab-blank-target'),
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
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < choices.length; i++) _optionChip(i),
              ],
            ),
          ],
        ),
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
    required this.useKeyboard,
    required this.canHandwrite,
    required this.inkText,
    required this.inkKey,
    required this.onInkRecognized,
    required this.onInkCleared,
    this.onToggleKeyboard,
  });

  final String prompt;
  final List<String> slots;
  final TextEditingController controller;
  final bool resolved;
  final bool missed;
  final String answer;
  final VoidCallback onRead;
  final ValueChanged<String> onSubmit;
  final bool useKeyboard;
  final bool canHandwrite;
  final String inkText;
  final String inkKey;
  final ValueChanged<String> onInkRecognized;
  final VoidCallback onInkCleared;
  final VoidCallback? onToggleKeyboard;

  @override
  Widget build(BuildContext context) {
    // 필기판은 앱 번역(AppLocalizations)을 쓴다. 없는 화면에서는 자판으로 둔다.
    final inkReady =
        canHandwrite &&
        Localizations.of<AppLocalizations>(context, AppLocalizations) != null;
    // 왼쪽: 뜻·초성·소리 듣기 / 오른쪽: 필기판·확인
    return _QuestionAnswerSplit(
      keyPrefix: 'grade34-vocab-write',
      question: (compact) => _questionColumn(compact: compact),
      answer: _inputColumn(inkReady: inkReady),
    );
  }

  Widget _questionColumn({required bool compact}) {
    return Column(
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
        SizedBox(height: compact ? 8 : 16),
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
        if (resolved) ...[
          const SizedBox(height: 12),
          Text(
            missed ? '정답은 "$answer"이에요.' : '바로 그 낱말이에요.',
            key: const Key('grade34-vocab-write-feedback'),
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
    );
  }

  Widget _inputColumn({required bool inkReady}) {
    final keyboard = useKeyboard || !inkReady;
    final toggle = onToggleKeyboard == null || !inkReady
        ? null
        : Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('grade34-vocab-write-toggle'),
              onPressed: resolved ? null : onToggleKeyboard,
              icon: Icon(
                useKeyboard ? Icons.draw_outlined : Icons.keyboard_outlined,
                size: 18,
              ),
              label: Text(useKeyboard ? '필기로 쓰기' : '자판으로 쓰기'),
              style: TextButton.styleFrom(
                foregroundColor: SocialStudyChrome.inkSoft,
                visualDensity: VisualDensity.compact,
              ),
            ),
          );
    if (keyboard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?toggle,
          if (!inkReady)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                '이 기기에서는 필기 인식을 쓸 수 없어 자판으로 써요.',
                key: Key('grade34-vocab-write-keyboard-note'),
                textAlign: TextAlign.center,
                style: TextStyle(color: SocialStudyChrome.inkSoft),
              ),
            ),
          const Spacer(),
          TextField(
            key: const Key('grade34-vocab-write-field'),
            controller: controller,
            readOnly: resolved,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 22,
              color: SocialStudyChrome.ink,
            ),
            decoration: _fieldDecoration(),
            onSubmitted: (value) {
              if (!resolved && value.trim().isNotEmpty) {
                onSubmit(value.trim());
              }
            },
          ),
          const SizedBox(height: 10),
          _submitButton(() => controller.text),
          const Spacer(),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        // 휴대폰 가로처럼 답 칸이 낮으면 필기 결과와 확인 단추를 한 줄에 둔다.
        final tight = constraints.maxHeight < 260;
        final draft = _inkDraft();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?toggle,
            Expanded(child: _inkSurface()),
            const SizedBox(height: 8),
            if (tight)
              Row(
                children: [
                  Expanded(child: draft),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 96,
                    child: _submitButton(() => inkText, wide: false),
                  ),
                ],
              )
            else ...[
              draft,
              const SizedBox(height: 8),
              _submitButton(() => inkText),
            ],
          ],
        );
      },
    );
  }

  Widget _inkSurface() {
    return HandwritingAnswerSurface(
      key: ValueKey('grade34-vocab-ink-$inkKey'),
      problemKey: inkKey.hashCode,
      enabled: !resolved,
      recognitionMode: InkRecognitionMode.korean,
      strokeColor: SocialStudyChrome.ink,
      controlsOnTop: true,
      topLabel: '필기 입력',
      topLabelColor: SocialStudyChrome.ink,
      controlColor: SocialStudyChrome.ink,
      onCleared: onInkCleared,
      onRecognized: onInkRecognized,
    );
  }

  Widget _inkDraft() {
    return Container(
      key: const Key('grade34-vocab-ink-draft'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: resolved ? _kVocabCorrectFill : SocialStudyChrome.paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: resolved ? _kVocabCorrectBorder : SocialStudyChrome.line,
        ),
      ),
      child: Text(
        inkText.trim().isEmpty ? '낱말을 쓰면 여기에 보여요' : inkText,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: inkText.trim().isEmpty
              ? SocialStudyChrome.inkSoft
              : SocialStudyChrome.ink,
          fontSize: inkText.trim().isEmpty ? 14 : 22,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _submitButton(String Function() read, {bool wide = true}) {
    return FilledButton(
      key: const Key('grade34-vocab-write-submit'),
      onPressed: resolved
          ? null
          : () {
              final value = read().trim();
              if (value.isNotEmpty) onSubmit(value);
            },
      style: FilledButton.styleFrom(
        backgroundColor: SocialStudyChrome.seal,
        foregroundColor: Colors.white,
        minimumSize: Size(wide ? double.infinity : 0, 48),
      ),
      child: const Text('확인'),
    );
  }

  InputDecoration _fieldDecoration() {
    return InputDecoration(
      hintText: '낱말을 써 보세요',
      filled: true,
      fillColor: resolved ? _kVocabCorrectFill : SocialStudyChrome.paper,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SocialStudyChrome.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: resolved ? _kVocabCorrectBorder : SocialStudyChrome.line,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: resolved ? _kVocabCorrectBorder : SocialStudyChrome.seal,
        ),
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
