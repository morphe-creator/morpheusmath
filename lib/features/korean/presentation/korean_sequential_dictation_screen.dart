import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sentence_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/data/korean_sentence_dictation_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KoreanSequentialDictationScreen extends ConsumerStatefulWidget {
  const KoreanSequentialDictationScreen({
    super.key,
    this.sentenceLevel = 1,
    this.wrongAgeId,
    this.onFinished,
    this.roundSize,
  });

  /// 1단계는 2어절, 20단계는 20어절이다.
  final int sentenceLevel;

  /// 한글 놀이 나이. 없으면 틀린문제에 저장하지 않는다.
  final String? wrongAgeId;

  /// 한 판(처음 [hangulRoundSize]문항, [roundSize]가 있으면 그 수)이 끝나면
  /// 처음에 맞힌 수와 문항 수를 알려 준다.
  final void Function(int correct, int total)? onFinished;

  /// 한 단계에서 낼 문항 수. 있으면 문제 풀(단계마다 50문장)을 섞어 그만큼만
  /// 내고, 다 풀면 결과를 보여 주며 끝난다. 없으면 풀 전체를 돌아가며 낸다.
  final int? roundSize;

  /// 별관 한글 길에서 진도를 매기는 한 단계 문항 수.
  static const hangulRoundSize = 10;

  @override
  ConsumerState<KoreanSequentialDictationScreen> createState() =>
      _KoreanSequentialDictationScreenState();
}

class _KoreanSequentialDictationScreenState
    extends ConsumerState<KoreanSequentialDictationScreen> {
  final _tts = WordTtsService();
  final _random = Random();
  late final Future<KoreanVocabularyProgressRepository> _repositoryFuture;

  var _questionIndex = 0;
  var _roundDone = false;
  var _source = const <KoreanDictationSentenceQuestion>[];
  var _roundAttempted = 0;
  var _roundCorrect = 0;
  var _roundReported = false;
  final Set<int> _firstAttemptScored = <int>{};
  var _bank = const <KoreanDictationSentenceQuestion>[];
  var _ready = false;
  KoreanDictationSentenceQuestion? _presented;
  var _tokenIndex = 0;
  var _selected = <String?>[];
  var _checked = false;
  var _correct = false;

  KoreanDictationSentenceQuestion get _question =>
      _presented ?? _bank[_questionIndex];

  KoreanDictationTokenQuestion get _token => _question.tokens[_tokenIndex];

  @override
  void initState() {
    super.initState();
    _repositoryFuture = SharedPreferences.getInstance().then(
      (prefs) => KoreanVocabularyProgressRepository(prefs),
    );
    _loadLevelBank();
  }

  Future<void> _loadLevelBank() async {
    final level = widget.sentenceLevel
        .clamp(1, KoreanSentenceDictationBank.levelCount)
        .toInt();
    final generated = await KoreanSentenceDictationBank.loadLevel(level);
    if (!mounted) return;
    final source = generated.isEmpty ? koreanDictationSentenceBank : generated;
    setState(() {
      _source = source;
      _startRound();
      _ready = true;
    });
  }

  int get _reportSize =>
      widget.roundSize ?? KoreanSequentialDictationScreen.hangulRoundSize;

  bool get _isLastInRound =>
      widget.roundSize != null && _questionIndex >= _bank.length - 1;

  /// 풀을 섞어 한 판을 만든다. [KoreanSequentialDictationScreen.roundSize]가
  /// 있으면 그 수만큼만 고른다.
  void _startRound() {
    final shuffled = shuffledDictationRound(_source, _random);
    final size = widget.roundSize;
    _bank = size == null || size >= shuffled.length
        ? shuffled
        : shuffled.take(size).toList();
    _questionIndex = 0;
    _roundDone = false;
    _roundAttempted = 0;
    _roundCorrect = 0;
    _roundReported = false;
    _firstAttemptScored.clear();
    _resetQuestion();
  }

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  void _resetQuestion() {
    _presented = _bank[_questionIndex].withShuffledChoices(_random);
    _tokenIndex = 0;
    _selected = List<String?>.filled(_question.tokens.length, null);
    _checked = false;
    _correct = false;
  }

  Future<void> _playSentence() =>
      _tts.speakKorean(
        _question.sentence,
        rate: ref.read(hangulSpeechRateProvider),
      );

  Future<void> _playWord(String word) => _tts.speakKorean(
    word,
    rate: ref.read(hangulSpeechRateProvider),
  );

  void _selectChoice(String choice) {
    if (_checked) return;
    setState(() => _selected[_tokenIndex] = choice);
    if (ref.read(hangulChoicePreviewEnabledProvider)) _playWord(choice);
  }

  void _goNextToken() {
    if (_selected[_tokenIndex] == null || _checked) return;
    if (_tokenIndex < _question.tokens.length - 1) {
      setState(() => _tokenIndex += 1);
    }
  }

  /// 이미 고른 앞 어절로 돌아가 다시 선택할 수 있게 한다.
  void _goPreviousToken() {
    if (_checked || _tokenIndex == 0) return;
    setState(() => _tokenIndex -= 1);
  }

  Future<void> _checkAnswer(
    KoreanVocabularyProgressRepository repository,
  ) async {
    if (_selected.any((value) => value == null) || _checked) return;
    final isCorrect = List.generate(
      _question.tokens.length,
      (index) => _selected[index] == _question.tokens[index].answer,
    ).every((value) => value);
    for (var index = 0; index < _question.tokens.length; index++) {
      await repository.record(
        id: _question.tokens[index].id,
        correct: _selected[index] == _question.tokens[index].answer,
      );
    }
    if (!mounted) return;
    setState(() {
      _checked = true;
      _correct = isCorrect;
    });
    playQuizAnswerSound(ref, isCorrect);
    if (_firstAttemptScored.add(_questionIndex)) {
      _roundAttempted += 1;
      if (isCorrect) _roundCorrect += 1;
      if (!_roundReported && _roundAttempted >= _reportSize) {
        _roundReported = true;
        widget.onFinished?.call(_roundCorrect, _roundAttempted);
      }
    }
    await _playSentence();
    if (!mounted) return;
    final ageId = widget.wrongAgeId;
    if (ageId == null) return;
    for (var index = 0; index < _question.tokens.length; index++) {
      final token = _question.tokens[index];
      if (_selected[index] == token.answer) continue;
      final correctIndex = token.choices.indexOf(token.answer);
      if (correctIndex < 0) continue;
      unawaited(
        KoreanHangulWrongNote.remember(
          ageId: ageId,
          source: KoreanHangulWrongSource.dictation,
          questionId: token.id,
          prompt: '${_question.sentence} 가운데 ${index + 1}번째 말을 골라 봐요.',
          choices: token.choices,
          correctIndex: correctIndex,
          explanation: '알맞은 말은 ${token.answer}야.',
          audioText: token.answer,
        ),
      );
    }
  }

  void _nextQuestion() {
    if (_isLastInRound) {
      setState(() => _roundDone = true);
      return;
    }
    setState(() {
      _questionIndex = (_questionIndex + 1) % _bank.length;
      _resetQuestion();
    });
  }

  void _restartRound() {
    setState(_startRound);
  }

  void _retryQuestion() {
    setState(_resetQuestion);
    unawaited(_playSentence());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        title: const Text('문장 받아쓰기'),
        backgroundColor: const Color(0xFFEAF8FF),
        foregroundColor: const Color(0xFF12345B),
        elevation: 0,
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            key: const Key('sentence-dictation-settings'),
            tooltip: '소리 설정',
            onPressed: () => showPronunciationSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.icon(
            key: const Key('sentence-dictation-next'),
            onPressed: _checked && !_roundDone ? _nextQuestion : null,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(_isLastInRound ? '결과 보기' : '다음 문장'),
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
      body: FutureBuilder<KoreanVocabularyProgressRepository>(
        future: _repositoryFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData || !_ready || _bank.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_roundDone) {
            return _RoundDone(
              correct: _roundCorrect,
              total: _bank.length,
              onAgain: _restartRound,
              onClose: () => Navigator.of(context).maybePop(),
            );
          }
          return _buildBody(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    KoreanVocabularyProgressRepository repository,
  ) {
    final selectedWord = _selected[_tokenIndex];
    final lastToken = _tokenIndex == _question.tokens.length - 1;
    final VoidCallback? action;
    if (_checked) {
      action = _nextQuestion;
    } else if (!lastToken) {
      action = selectedWord == null ? null : _goNextToken;
    } else if (_selected.any((value) => value == null)) {
      action = null;
    } else {
      action = () {
        _checkAnswer(repository);
      };
    }
    final actionLabel = _checked
        ? (_isLastInRound ? '결과 보기' : '다음 문장')
        : lastToken
        ? '정답 확인'
        : '다음 어절';
    final actionIcon = _checked || !lastToken
        ? Icons.arrow_forward_rounded
        : Icons.check_circle_outline_rounded;
    final sentence = _SentenceCard(
      question: _question,
      selected: _selected,
      checked: _checked,
      onSpeakWord: _playWord,
      onSpeakSentence: _playSentence,
    );
    final choices = _ChoiceGrid(
      token: _token,
      selected: selectedWord,
      checked: _checked,
      onSelected: _selectChoice,
      onSpeak: _playWord,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProgressHeader(
            question: _question,
            index: _questionIndex,
            bankLength: _bank.length,
          ),
          const SizedBox(height: 8),
          Text(
            _checked
                ? _correct
                      ? '정답을 확인했어요. 단어를 눌러 소리를 다시 들어 봐요.'
                      : '틀렸어요. 다시 풀기로 이 문장을 처음부터 고를 수 있어요.'
                : '${_tokenIndex + 1}번째 어절을 골라 봐요. 이 단계는 문장 ${_bank.length}문제예요.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF173D67),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final sideBySide = useSideBySideLearningLayout(context, constraints.maxWidth);
                if (!sideBySide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: constraints.maxHeight * 0.46,
                        ),
                        child: ListView(shrinkWrap: true, children: [sentence]),
                      ),
                      const SizedBox(height: 10),
                      Expanded(child: choices),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: SingleChildScrollView(child: sentence)),
                    const SizedBox(width: 12),
                    Expanded(child: choices),
                  ],
                );
              },
            ),
          ),
          if (_checked) ...[
            const SizedBox(height: 8),
            _ResultNote(correct: _correct),
          ],
          const SizedBox(height: 10),
          if (_checked && !_correct)
            _RetryOnly(onRetry: _retryQuestion)
          else if (!_checked)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _tokenIndex == 0 ? null : _goPreviousToken,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('이전 어절'),
                    style: _secondaryButtonStyle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: action,
                    icon: Icon(actionIcon),
                    label: Text(actionLabel),
                    style: _primaryButtonStyle,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 한 판을 다 풀었을 때의 결과. 처음에 맞힌 문장 수로 진도를 매긴다.
class _RoundDone extends StatelessWidget {
  const _RoundDone({
    required this.correct,
    required this.total,
    required this.onAgain,
    required this.onClose,
  });

  final int correct;
  final int total;
  final VoidCallback onAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            key: const Key('sentence-dictation-round-done'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFB7E3F5), width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '이 단계를 다 풀었어요',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '처음에 맞힌 문장 $correct/$total',
                  key: const Key('sentence-dictation-round-score'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF173D67),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('sentence-dictation-round-again'),
                  onPressed: onAgain,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('다시 하기'),
                  style: _primaryButtonStyle,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('sentence-dictation-round-close'),
                  onPressed: onClose,
                  icon: const Icon(Icons.list_rounded),
                  label: const Text('단계 목록으로'),
                  style: _secondaryButtonStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RetryOnly extends StatelessWidget {
  const _RetryOnly({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        key: const Key('dictation-retry'),
        onPressed: onRetry,
        icon: const Icon(Icons.replay_rounded),
        label: const Text('다시 풀기'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF287BC1),
          padding: const EdgeInsets.symmetric(vertical: 15),
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
          side: const BorderSide(color: Color(0xFF287BC1), width: 2),
        ),
      ),
    );
  }
}

const _primaryButtonStyle = ButtonStyle(
  backgroundColor: WidgetStatePropertyAll(Color(0xFF287BC1)),
  foregroundColor: WidgetStatePropertyAll(Colors.white),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 15)),
  textStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w900)),
);

const _secondaryButtonStyle = ButtonStyle(
  foregroundColor: WidgetStatePropertyAll(Color(0xFF287BC1)),
  side: WidgetStatePropertyAll(BorderSide(color: Color(0xFF9ED7F2), width: 1.5)),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 15)),
  textStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w900)),
);

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.question,
    required this.index,
    required this.bankLength,
  });

  final KoreanDictationSentenceQuestion question;
  final int index;
  final int bankLength;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '${question.levelNumber}단계 · ${question.tokens.length}어절',
            style: const TextStyle(
              color: Color(0xFF12345B),
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          '${index + 1}/$bankLength',
          style: const TextStyle(
            color: Color(0xFF52708C),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SentenceCard extends StatelessWidget {
  const _SentenceCard({
    required this.question,
    required this.selected,
    required this.checked,
    required this.onSpeakWord,
    required this.onSpeakSentence,
  });

  final KoreanDictationSentenceQuestion question;
  final List<String?> selected;
  final bool checked;
  final ValueChanged<String> onSpeakWord;
  final VoidCallback onSpeakSentence;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('dictation-sentence'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB7E3F5), width: 2),
      ),
      child: Column(
        children: [
          OutlinedButton.icon(
            onPressed: onSpeakSentence,
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('문장 듣기'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF287BC1),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var index = 0; index < question.tokens.length; index++)
                _FilledToken(
                  text: selected[index] ?? '______',
                  filled: selected[index] != null,
                  checked: checked,
                  correct: selected[index] == question.tokens[index].answer,
                  onTap: selected[index] == null
                      ? null
                      : () => onSpeakWord(selected[index]!),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilledToken extends StatelessWidget {
  const _FilledToken({
    required this.text,
    required this.filled,
    required this.checked,
    required this.correct,
    required this.onTap,
  });

  final String text;
  final bool filled;
  final bool checked;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final mark = !checked
        ? null
        : Icon(
            correct ? Icons.circle_outlined : Icons.check_rounded,
            key: Key(
              correct ? 'dictation-mark-circle' : 'dictation-mark-check',
            ),
            size: 22,
            color: correct ? const Color(0xFF247A3E) : const Color(0xFFC44848),
          );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: !filled
              ? const Color(0xFFF0F7FB)
              : checked
              ? (correct ? const Color(0xFFDDF5E5) : const Color(0xFFFFE4E4))
              : const Color(0xFFFFF0B8),
          borderRadius: BorderRadius.circular(12),
          border: checked
              ? Border.all(
                  color: correct
                      ? const Color(0xFF45A564)
                      : const Color(0xFFC44848),
                  width: 2,
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (mark != null) ...[const SizedBox(width: 6), mark],
          ],
        ),
      ),
    );
  }
}

class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({
    required this.token,
    required this.selected,
    required this.checked,
    required this.onSelected,
    required this.onSpeak,
  });

  final KoreanDictationTokenQuestion token;
  final String? selected;
  final bool checked;
  final ValueChanged<String> onSelected;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        const columns = 2;
        final count = token.choices.length;
        final rows = (count / columns).ceil();
        final cellWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        final cellHeight = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - gap * (rows - 1)) / rows
            : cellWidth / 1.6;
        final aspect = cellHeight <= 1 ? 1.6 : cellWidth / cellHeight;
        return GridView.builder(
          key: const Key('dictation-choices'),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            childAspectRatio: aspect,
          ),
          itemBuilder: (context, index) {
            final choice = token.choices[index];
            final isSelected = choice == selected;
            final isAnswer = choice == token.answer;
            final showCircle = checked && isAnswer;
            final showCheck = checked && isSelected && !isAnswer;
            return OutlinedButton(
              onPressed: checked
                  ? () => onSpeak(choice)
                  : () => onSelected(choice),
              style: OutlinedButton.styleFrom(
                backgroundColor: showCircle
                    ? const Color(0xFFDDF5E5)
                    : showCheck
                    ? const Color(0xFFFFE4E4)
                    : isSelected
                    ? const Color(0xFFFFF0B8)
                    : Colors.white,
                foregroundColor: const Color(0xFF173D67),
                side: BorderSide(
                  color: showCircle
                      ? const Color(0xFF45A564)
                      : showCheck
                      ? const Color(0xFFC44848)
                      : const Color(0xFFB7E3F5),
                  width: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showCircle)
                    const Icon(
                      Icons.circle_outlined,
                      key: Key('dictation-mark-circle'),
                      size: 20,
                      color: Color(0xFF247A3E),
                    ),
                  if (showCheck)
                    const Icon(
                      Icons.check_rounded,
                      key: Key('dictation-mark-check'),
                      size: 22,
                      color: Color(0xFFC44848),
                    ),
                  if (showCircle || showCheck) const SizedBox(width: 4),
                  Flexible(
                    child: AnnexChoiceFontScope(
                      child: Text(
                        choice,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ResultNote extends StatelessWidget {
  const _ResultNote({required this.correct});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: correct ? const Color(0xFFE7F8EC) : const Color(0xFFFFF4DD),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            correct ? Icons.circle_outlined : Icons.check_rounded,
            key: Key(
              correct ? 'dictation-mark-circle' : 'dictation-mark-check',
            ),
            size: 36,
            color: correct ? const Color(0xFF247A3E) : const Color(0xFFC44848),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  correct ? '참 잘했어요!' : '다시 들어 보고 확인해 봐요.',
                  style: TextStyle(
                    color: correct
                        ? const Color(0xFF247A3E)
                        : const Color(0xFF8A6200),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  correct
                      ? '문장의 어절을 모두 바르게 골랐어요.'
                      : '다시 풀기를 누르면 첫 어절부터 다시 고릅니다.',
                  style: const TextStyle(color: Color(0xFF52708C)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
