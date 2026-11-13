import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sentence_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_word_listen_bank.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 고른 단계의 낱말을 듣고 네 개 중에서 찾는다.
class KoreanDictationWordQuizScreen extends ConsumerStatefulWidget {
  const KoreanDictationWordQuizScreen({
    super.key,
    required this.level,
    this.subLevel = 1,
    this.stageLabel,
    this.wrongAgeId,
    this.oneSyllableCatalog = false,
    this.onFinished,
  });

  final KoreanDictationLevel level;

  /// 작은 단계 번호(2-1이면 1, 2-2면 2). 1이면 예전 고정 20문제다.
  final int subLevel;

  /// 제목에 보일 단계 이름(예: '2-2'). 없으면 단계 숫자를 쓴다.
  final String? stageLabel;

  /// 이번 판의 모든 문제를 한 번씩 확인하면, 처음 확인에서 맞힌 수와
  /// 전체 문항 수를 한 번 알려 준다.
  final void Function(int correct, int total)? onFinished;

  /// 한글 놀이 나이. 없으면 틀린문제에 저장하지 않는다.
  final String? wrongAgeId;

  /// 1단계를 한 글자 낱말 전체에서 20문제씩 고른다.
  final bool oneSyllableCatalog;

  @override
  ConsumerState<KoreanDictationWordQuizScreen> createState() =>
      _KoreanDictationWordQuizScreenState();
}

class _KoreanDictationWordQuizScreenState
    extends ConsumerState<KoreanDictationWordQuizScreen> {
  final _tts = WordTtsService();
  final _random = Random();
  late final Future<KoreanVocabularyProgressRepository> _repositoryFuture;
  var _questions = const <KoreanWordListenQuestion>[];
  var _poolSize = 0;
  KoreanWordListenQuestion? _presented;
  var _index = 0;
  var _ready = false;
  String? _selected;
  var _checked = false;
  var _correct = false;

  /// 문항 번호별 첫 확인 결과.
  final Map<int, bool> _firstResults = {};
  var _reported = false;

  @override
  void initState() {
    super.initState();
    _repositoryFuture = SharedPreferences.getInstance().then(
      (prefs) => KoreanVocabularyProgressRepository(prefs),
    );
    _load();
  }

  bool get _fullOneSyllable =>
      widget.oneSyllableCatalog &&
      widget.level == KoreanDictationLevel.syllable;

  Future<void> _load() async {
    final questions = _fullOneSyllable
        ? await KoreanWordListenBank.loadOneSyllable()
        : await KoreanWordListenBank.loadSubLevel(
            widget.level,
            widget.subLevel,
          );
    if (!mounted || questions.isEmpty) return;
    final repository = await _repositoryFuture;
    if (!mounted) return;
    _poolSize = questions.length;
    _questions = _fullOneSyllable
        ? KoreanWordListenBank.oneSyllableRound(
            questions,
            repository.readAll(),
            _random,
          )
        : shuffledDictationRound(questions, _random);
    if (_questions.isEmpty) return;
    _show(0, speak: true);
  }

  void _show(int index, {required bool speak}) {
    final presented = _questions[index].withShuffledChoices(_random);
    setState(() {
      _index = index;
      _presented = presented;
      _selected = null;
      _checked = false;
      _correct = false;
      _ready = true;
    });
    if (speak) {
      unawaited(
        _tts.speakKorean(
          presented.answer,
          rate: ref.read(hangulSpeechRateProvider),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  Future<void> _check(KoreanVocabularyProgressRepository repository) async {
    final presented = _presented;
    if (presented == null || _selected == null || _checked) return;
    final correct = _selected == presented.answer;
    await repository.record(id: presented.vocabularyId, correct: correct);
    if (!mounted) return;
    setState(() {
      _checked = true;
      _correct = correct;
    });
    _firstResults.putIfAbsent(_index, () => correct);
    final onFinished = widget.onFinished;
    if (onFinished != null &&
        !_reported &&
        _firstResults.length >= _questions.length) {
      _reported = true;
      final firstCorrect = _firstResults.values.where((value) => value).length;
      onFinished(firstCorrect, _questions.length);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            '한 판을 다 풀었어요! 처음에 맞힌 문제 $firstCorrect/${_questions.length}',
          ),
        ),
      );
    }
    playQuizAnswerSound(ref, correct);
    unawaited(
      _tts.speakKorean(
        presented.answer,
        rate: ref.read(hangulSpeechRateProvider),
      ),
    );
    final ageId = widget.wrongAgeId;
    final correctIndex = presented.choices.indexOf(presented.answer);
    if (correct || ageId == null || correctIndex < 0) return;
    unawaited(
      KoreanHangulWrongNote.remember(
        ageId: ageId,
        source: KoreanHangulWrongSource.dictation,
        questionId: presented.id,
        prompt: '소리를 듣고 같은 낱말을 골라 봐요.',
        choices: presented.choices,
        correctIndex: correctIndex,
        explanation: '들려준 낱말은 ${presented.answer}야.',
        audioText: presented.answer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        title: Text('${widget.stageLabel ?? widget.level.number}단계 · 단어 듣고 찾기'),
        backgroundColor: const Color(0xFFEAF8FF),
        foregroundColor: const Color(0xFF12345B),
        elevation: 0,
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            key: const Key('word-dictation-settings'),
            tooltip: '소리 설정',
            onPressed: () => showPronunciationSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.icon(
            key: const Key('word-dictation-next'),
            onPressed: _checked
                ? () => _show((_index + 1) % _questions.length, speak: true)
                : null,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('다음 단어'),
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
          final presented = _presented;
          if (!snapshot.hasData || !_ready || presented == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildBody(context, snapshot.data!, presented);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    KoreanVocabularyProgressRepository repository,
    KoreanWordListenQuestion question,
  ) {
    final card = _ListenCard(
      question: question,
      selected: _selected,
      checked: _checked,
      correct: _correct,
      onSpeak: () => _tts.speakKorean(
        question.answer,
        rate: ref.read(hangulSpeechRateProvider),
      ),
    );
    final choices = _ChoiceGrid(
      question: question,
      selected: _selected,
      checked: _checked,
      onSelected: (choice) {
        if (_checked) {
          if (ref.read(hangulChoicePreviewEnabledProvider)) {
            unawaited(
              _tts.speakKorean(
                choice,
                rate: ref.read(hangulSpeechRateProvider),
              ),
            );
          }
          return;
        }
        setState(() => _selected = choice);
        if (ref.read(hangulChoicePreviewEnabledProvider)) {
          unawaited(
            _tts.speakKorean(choice, rate: ref.read(hangulSpeechRateProvider)),
          );
        }
      },
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _poolSize > _questions.length
                      ? '한 글자 낱말 $_poolSize개 가운데 이번 판 ${_questions.length}문제예요.'
                      : '${widget.level.description} 모두 ${_questions.length}문제예요.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${_index + 1}/${_questions.length}',
                style: const TextStyle(
                  color: Color(0xFF52708C),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _checked
                ? _correct
                      ? '정답을 확인했어요. 단어를 다시 들어 봐요.'
                      : '틀렸어요. 다시 풀거나 다음 단어로 갈 수 있어요.'
                : '단어를 듣고 골라 봐요.',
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: card),
                const SizedBox(width: 12),
                Expanded(child: choices),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (_checked && !_correct)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('dictation-retry'),
                onPressed: () => _show(_index, speak: true),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('다시 풀기'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF287BC1),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
                  side: const BorderSide(color: Color(0xFF287BC1), width: 2),
                ),
              ),
            )
          else if (!_checked)
            FilledButton.icon(
              onPressed: _selected == null ? null : () => _check(repository),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('정답 확인'),
              style: _dictationPrimaryButtonStyle,
            ),
        ],
      ),
    );
  }
}

class _ListenCard extends StatelessWidget {
  const _ListenCard({
    required this.question,
    required this.selected,
    required this.checked,
    required this.correct,
    required this.onSpeak,
  });

  final KoreanWordListenQuestion question;
  final String? selected;
  final bool checked;
  final bool correct;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final shown = selected ?? '______';
    final mark = !checked
        ? null
        : Icon(
            correct ? Icons.circle_outlined : Icons.check_rounded,
            key: Key(
              correct ? 'word-listen-mark-circle' : 'word-listen-mark-check',
            ),
            size: 28,
            color: correct ? const Color(0xFF247A3E) : const Color(0xFFC44848),
          );
    return Container(
      key: const Key('word-listen-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB7E3F5), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: onSpeak,
            icon: const Icon(Icons.volume_up_rounded),
            label: const FittedBox(fit: BoxFit.scaleDown, child: Text('단어 듣기')),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF287BC1),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  shown,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (mark != null) ...[const SizedBox(width: 8), mark],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({
    required this.question,
    required this.selected,
    required this.checked,
    required this.onSelected,
  });

  final KoreanWordListenQuestion question;
  final String? selected;
  final bool checked;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - 10) / 2;
        final cellHeight = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - 10) / 2
            : cellWidth / 1.6;
        final aspect = cellHeight <= 1 ? 1.6 : cellWidth / cellHeight;
        return GridView.builder(
          key: const Key('word-listen-choices'),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: question.choices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: aspect.clamp(0.7, 3.2),
          ),
          itemBuilder: (context, index) {
            final choice = question.choices[index];
            final isSelected = choice == selected;
            final isAnswer = choice == question.answer;
            final showCircle = checked && isAnswer;
            final showCheck = checked && isSelected && !isAnswer;
            return OutlinedButton(
              onPressed: () => onSelected(choice),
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
                      key: Key('word-listen-mark-circle'),
                      size: 20,
                      color: Color(0xFF247A3E),
                    ),
                  if (showCheck)
                    const Icon(
                      Icons.check_rounded,
                      key: Key('word-listen-mark-check'),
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

const _dictationPrimaryButtonStyle = ButtonStyle(
  backgroundColor: WidgetStatePropertyAll(Color(0xFF287BC1)),
  foregroundColor: WidgetStatePropertyAll(Colors.white),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 15)),
  textStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w900)),
);
