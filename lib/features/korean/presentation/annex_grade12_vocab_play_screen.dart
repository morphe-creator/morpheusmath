import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/services/korean_read_aloud_session.dart';

/// 글자 카드 맞추기에서 문제와 보기를 좌우로 두는 최소 너비.
/// 이보다 좁은 세로 화면에서는 위아래로 두고, 보기는 2행 n열을 유지한다.
const double kAnnexVocabSyllableSideBySideMinWidth = 560;

/// 낱말 뒤집기를 4열로 두는 최소 너비. 가로로도 충분히 넓을 때만 쓴다.
const double kAnnexVocabMatchFourColumnMinWidth = 620;

/// 낱말 뒤집기 한 판을 시작하기 전에, 카드를 모두 보여 주는 시간.
const Duration kAnnexVocabFlipPreviewDuration = Duration(seconds: 30);

/// 앞면 낱말 카드. 연한 파란 종이.
const Color kAnnexVocabFlipWordFill = Color(0xFFD6EBF8);

/// 앞면 뜻 카드. 연한 크림 노랑 종이.
const Color kAnnexVocabFlipMeaningFill = Color(0xFFFFF3D1);

const Color kAnnexVocabFlipWordBorder = Color(0xFF7EB8D8);
const Color kAnnexVocabFlipMeaningBorder = Color(0xFFE0C06A);

/// 뒷면은 종류를 색으로 드러내지 않는다.
const Color kAnnexVocabFlipBackFill = Color(0xFF287BC1);

const double _kVocabOptionDimOpacity = 0.42;
const Color _kVocabCorrectFill = Color(0xFFD8F5E3);
const Color _kVocabCorrectBorder = Color(0xFF21824A);
const Color _kVocabWrongFill = Color(0xFFFFE1E1);
const Color _kVocabWrongBorder = Color(0xFFC4453A);

/// 별관 한글학습소 「1·2학년 어휘」한 판.
class AnnexGrade12VocabPlayScreen extends ConsumerStatefulWidget {
  const AnnexGrade12VocabPlayScreen({
    super.key,
    required this.levelNumber,
    this.random,
    this.session,
    this.onFinished,
  });

  final int levelNumber;
  final Random? random;

  /// 테스트나 미리보기용. 있으면 단계 은행 대신 이 판을 연다.
  final AnnexVocabSession? session;

  /// 처음 맞힌 수, 문항 수, 도감에 올릴 항목 id.
  final void Function(int correct, int total, List<String> collectedIds)?
  onFinished;

  @override
  ConsumerState<AnnexGrade12VocabPlayScreen> createState() =>
      _AnnexGrade12VocabPlayScreenState();
}

class _AnnexGrade12VocabPlayScreenState
    extends ConsumerState<AnnexGrade12VocabPlayScreen> {
  late AnnexVocabSession _session;
  late String _title;
  String? _placedBlank;
  String? _selectedChip;
  String? _picked;
  List<String?> _syllablePlaced = [];
  late List<_MatchCard> _cards;
  final List<int> _open = [];
  var _lockMatch = false;
  var _reported = false;
  var _previewing = false;

  WordTtsService? _activeTts;
  late final KoreanReadAloudSession _readAloud = KoreanReadAloudSession(
    speak: (text, isCurrent) {
      final WordTtsService tts = _activeTts ??
          ref.read<WordTtsService>(wordTtsServiceProvider);
      _activeTts = tts;
      return tts.speakKoreanAtRateWhile(
        text,
        isCurrent,
        rate: ref.read(hangulSpeechRateProvider),
      );
    },
    stopAudio: () async {
      await _activeTts?.stop();
    },
    onChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void dispose() {
    _readAloud.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _title = AnnexGrade12Vocab.levelByNumber(widget.levelNumber).title;
    _session =
        widget.session ??
        AnnexVocabSession.forLevel(widget.levelNumber, random: widget.random);
    _prepareItem();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeSpeakListen();
    });
  }

  void _prepareItem() {
    _placedBlank = null;
    _selectedChip = null;
    _picked = null;
    _open.clear();
    _lockMatch = false;
    _previewing = false;
    if (_session.isEmpty || _session.finished) {
      _syllablePlaced = [];
      _cards = [];
      return;
    }
    final question = _session.current;
    _syllablePlaced = List<String?>.filled(question.syllableSlots.length, null);
    _cards = _buildCards(question);
    _previewing = question.kind == AnnexVocabActivityKind.cardMatch;
  }

  List<_MatchCard> _buildCards(AnnexVocabQuestion question) {
    if (question.kind != AnnexVocabActivityKind.cardMatch) return const [];
    final cards = <_MatchCard>[
      for (final entry in question.pairs) ...[
        _MatchCard(
          key: 'w-${entry.id}',
          pairId: entry.id,
          text: entry.word,
          isWord: true,
        ),
        _MatchCard(
          key: 'm-${entry.id}',
          pairId: entry.id,
          text: entry.childMeaning,
          isWord: false,
        ),
      ],
    ]..shuffle(widget.random ?? Random());
    return cards;
  }

  Future<void> _maybeSpeakListen() async {
    if (_session.isEmpty || _session.finished) return;
    if (_session.current.kind != AnnexVocabActivityKind.listenChoice) return;
    await _readAloud.play(_session.current.speakText);
  }

  Future<void> _readPrompt() async {
    if (_session.finished || _session.isEmpty) return;
    if (_readAloud.isReading) {
      _readAloud.stop();
      return;
    }
    final question = _session.current;
    await _readAloud.play(
      question.speakText.isNotEmpty ? question.speakText : question.prompt,
    );
  }

  void _playSound(bool correct) {
    final sound = ref.read(quizSoundServiceProvider);
    unawaited(correct ? sound.playCorrect() : sound.playWrong());
  }

  void _onChoice(String value) {
    if (_session.resolved || _session.finished) return;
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
    if (_session.resolved || _session.finished) return;
    setState(() => _placedBlank = word);
    final ok = _session.submit(word);
    _playSound(ok);
    if (!ok) {
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (!mounted || _session.resolved) return;
        setState(() => _placedBlank = null);
      });
    } else {
      setState(() {});
    }
  }

  void _placeSyllable(int slot, String block) {
    if (_session.resolved || _session.finished) return;
    setState(() {
      // 같은 글자가 두 번 들어가는 낱말도 앞 칸을 지우지 않는다.
      _syllablePlaced = annexPlaceSyllableBlock(
        placed: _syllablePlaced,
        pool: _session.current.syllablePool,
        slot: slot,
        block: block,
      );
      _selectedChip = null;
    });
    if (_syllablePlaced.any((block) => block == null)) return;
    final ok = _session.submit(
      _syllablePlaced.map((block) => block!).join(' '),
    );
    _playSound(ok);
    if (!ok) {
      setState(() {
        _syllablePlaced = List<String?>.filled(
          _session.current.syllableSlots.length,
          null,
        );
      });
    } else {
      setState(() {});
    }
  }

  void _clearSyllableSlot(int slot) {
    if (_session.resolved) return;
    setState(() => _syllablePlaced[slot] = null);
  }

  void _endFlipPreview() {
    if (!_previewing) return;
    setState(() {
      _previewing = false;
      _open.clear();
    });
  }

  void _tapMatch(int index) {
    if (_previewing || _session.resolved || _session.finished || _lockMatch) {
      return;
    }
    final card = _cards[index];
    if (card.matched || _open.contains(index)) return;
    setState(() => _open.add(index));
    if (_open.length < 2) return;
    final first = _cards[_open[0]];
    final second = _cards[_open[1]];
    if (first.pairId == second.pairId && first.isWord != second.isWord) {
      setState(() {
        first.matched = true;
        second.matched = true;
        _open.clear();
      });
      if (_cards.every((card) => card.matched)) {
        _session.completeMatch();
        _playSound(true);
        setState(() {});
      }
      return;
    }
    _session.markMatchMiss();
    _playSound(false);
    _lockMatch = true;
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _open.clear();
        _lockMatch = false;
      });
    });
  }

  void _next() {
    if (!_session.canAdvance) return;
    _readAloud.stop();
    _session.next();
    if (_session.finished && !_reported) {
      _reported = true;
      widget.onFinished?.call(
        _session.firstTryCorrect,
        _session.scoredTotal,
        _session.collectedIds.toList(growable: false),
      );
    }
    setState(_prepareItem);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeSpeakListen();
    });
  }

  void _restart() {
    _readAloud.stop();
    setState(() {
      _session = AnnexVocabSession.forLevel(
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
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: Text('1·2학년 어휘  ·  $_title'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            key: const Key('annex-vocab-settings'),
            tooltip: '소리 설정',
            onPressed: () => showPronunciationSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          FilledButton.icon(
            key: const Key('annex-vocab-next'),
            onPressed: _session.canAdvance ? _next : null,
            icon: Icon(
              _session.resolved &&
                      (_session.retryPhase
                          ? _session.displayNumber == _session.displayTotal
                          : _session.displayNumber == _session.scoredTotal &&
                                _session.current.isRetry == false &&
                                _willFinishAfterNext())
                  ? Icons.flag_outlined
                  : Icons.chevron_right,
            ),
            label: Text(_nextLabel()),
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
          image: DecorationImage(
            image: AssetImage(
              'assets/image/hangul/hangul_classroom_landscape.webp',
            ),
            fit: BoxFit.cover,
            opacity: 0.88,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF75D1F5), Color(0xFFFFEBC8)],
          ),
        ),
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

  bool _willFinishAfterNext() {
    // 다음을 누르면 재시도가 없을 때만 결과가 나온다.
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
                color: Color(0xFF287BC1),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF173D67),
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
                    ? const Color(0xFFC06B00)
                    : const Color(0xFF21824A),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  Widget _activity(AnnexVocabQuestion question) {
    return switch (question.kind) {
      AnnexVocabActivityKind.meaningChoice => _ChoiceActivity(
        prompt: question.prompt,
        promptBig: true,
        choices: question.choices,
        answer: question.answer,
        selected: _picked,
        resolved: _session.resolved,
        onRead: _readPrompt,
        isReading: _readAloud.isReading,
        onChoose: _onChoice,
      ),
      AnnexVocabActivityKind.listenChoice => _ChoiceActivity(
        prompt: question.prompt,
        promptBig: false,
        choices: question.choices,
        answer: question.answer,
        selected: _picked,
        resolved: _session.resolved,
        onRead: _readPrompt,
        isReading: _readAloud.isReading,
        onChoose: _onChoice,
        readLabel: '다시 들려 주기',
      ),
      AnnexVocabActivityKind.blankDrag => _BlankActivity(
        prompt: question.prompt,
        hint: question.target.childMeaning,
        choices: question.choices,
        answer: question.answer,
        placed: _placedBlank,
        resolved: _session.resolved,
        onPlace: _placeBlank,
        onRead: _readPrompt,
        isReading: _readAloud.isReading,
      ),
      AnnexVocabActivityKind.syllableBlocks => _SyllableActivity(
        prompt: question.prompt,
        slots: question.syllableSlots,
        pool: question.syllablePool,
        placed: _syllablePlaced,
        selected: _selectedChip,
        resolved: _session.resolved,
        onSelectChip: (block) => setState(() => _selectedChip = block),
        onPlace: _placeSyllable,
        onClear: _clearSyllableSlot,
        onRead: _readPrompt,
        isReading: _readAloud.isReading,
      ),
      AnnexVocabActivityKind.cardMatch => _MatchActivity(
        cards: _cards,
        open: _open,
        previewing: _previewing,
        mismatching: _lockMatch,
        onTap: _tapMatch,
        onSkipPreview: _endFlipPreview,
        onPreviewFinished: _endFlipPreview,
      ),
    };
  }
}

class _MatchCard {
  _MatchCard({
    required this.key,
    required this.pairId,
    required this.text,
    required this.isWord,
  });

  final String key;
  final String pairId;
  final String text;
  final bool isWord;
  var matched = false;
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white),
    ),
    child: child,
  );
}

class _ReadButton extends StatelessWidget {
  const _ReadButton({
    required this.onPressed,
    required this.isReading,
    this.label = '문제 읽어 주기',
  });

  final VoidCallback onPressed;
  final String label;
  final bool isReading;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const Key('annex-vocab-read'),
      onPressed: onPressed,
      icon: Icon(
        isReading ? Icons.stop_rounded : Icons.record_voice_over_rounded,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(isReading ? '그만 읽기' : label),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF287BC1),
        side: const BorderSide(color: Color(0xFF9ED7F2), width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      ),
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
    required this.isReading,
    required this.onChoose,
    this.readLabel = '문제 읽어 주기',
  });

  final String prompt;
  final bool promptBig;
  final List<String> choices;
  final String answer;
  final String? selected;
  final bool resolved;
  final VoidCallback onRead;
  final bool isReading;
  final ValueChanged<String> onChoose;
  final String readLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: _Panel(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    prompt,
                    style: TextStyle(
                      color: const Color(0xFF12345B),
                      fontSize: promptBig ? 28 : 20,
                      height: 1.35,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ReadButton(
                    onPressed: onRead,
                    isReading: isReading,
                    label: readLabel,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: _Panel(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < choices.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _choiceButton(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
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
        : const Color(0xFFC8E6F7);
    final fill = showCorrect
        ? _kVocabCorrectFill
        : isWrongPick
        ? _kVocabWrongFill
        : const Color(0xFFF7FCFF);
    return Opacity(
      key: Key('annex-vocab-choice-fade-$index'),
      opacity: dim ? _kVocabOptionDimOpacity : 1,
      child: IgnorePointer(
        ignoring: resolved,
        child: OutlinedButton(
          key: Key('annex-vocab-choice-$index'),
          onPressed: () => onChoose(choice),
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: const Color(0xFF12345B),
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
                child: AnnexChoiceFontScope(
                  child: Text(
                    choice,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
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
    required this.isReading,
  });

  final String prompt;
  final String hint;
  final List<String> choices;
  final String answer;
  final String? placed;
  final bool resolved;
  final ValueChanged<String> onPlace;
  final VoidCallback onRead;
  final bool isReading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _Panel(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    prompt,
                    style: const TextStyle(
                      color: Color(0xFF12345B),
                      fontSize: 22,
                      height: 1.45,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DragTarget<String>(
                    key: const Key('annex-vocab-blank'),
                    onWillAcceptWithDetails: (_) => !resolved,
                    onAcceptWithDetails: (details) => onPlace(details.data),
                    builder: (context, candidate, rejected) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: candidate.isNotEmpty
                              ? const Color(0xFFFFF0B8)
                              : _blankFill(),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _blankBorder(), width: 2),
                        ),
                        child: Text(
                          placed ?? '여기에 낱말을 놓아 봐요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: placed == null
                                ? const Color(0xFF6E8494)
                                : const Color(0xFF12345B),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hint,
                    style: const TextStyle(
                      color: Color(0xFF294966),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ReadButton(onPressed: onRead, isReading: isReading),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < choices.length; i++)
                _DragChip(
                  keyName: 'annex-vocab-choice-$i',
                  text: choices[i],
                  enabled: !resolved,
                  correct: resolved && choices[i] == answer,
                  wrong: placed == choices[i] && choices[i] != answer,
                  dim: resolved && choices[i] != answer,
                  onTap: () => onPlace(choices[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Color _blankFill() {
    if (placed == null) return const Color(0xFFEFF8FF);
    if (placed == answer) return _kVocabCorrectFill;
    return _kVocabWrongFill;
  }

  Color _blankBorder() {
    if (placed == null) return const Color(0xFF9ED7F2);
    if (placed == answer) return _kVocabCorrectBorder;
    return _kVocabWrongBorder;
  }
}

class _SyllableActivity extends StatelessWidget {
  const _SyllableActivity({
    required this.prompt,
    required this.slots,
    required this.pool,
    required this.placed,
    required this.selected,
    required this.resolved,
    required this.onSelectChip,
    required this.onPlace,
    required this.onClear,
    required this.onRead,
    required this.isReading,
  });

  final String prompt;
  final List<String> slots;
  final List<String> pool;
  final List<String?> placed;
  final String? selected;
  final bool resolved;
  final ValueChanged<String> onSelectChip;
  final void Function(int slot, String block) onPlace;
  final ValueChanged<int> onClear;
  final VoidCallback onRead;
  final bool isReading;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= kAnnexVocabSyllableSideBySideMinWidth;
        final question = SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                prompt,
                style: const TextStyle(
                  color: Color(0xFF12345B),
                  fontSize: 22,
                  height: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < slots.length; i++)
                    DragTarget<String>(
                      key: Key('annex-vocab-slot-$i'),
                      onWillAcceptWithDetails: (_) => !resolved,
                      onAcceptWithDetails: (details) =>
                          onPlace(i, details.data),
                      builder: (context, candidate, rejected) {
                        final filled = placed[i];
                        return GestureDetector(
                          onTap: filled == null
                              ? (selected == null
                                    ? null
                                    : () => onPlace(i, selected!))
                              : () => onClear(i),
                          child: Container(
                            width: 72,
                            height: 72,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: candidate.isNotEmpty
                                  ? const Color(0xFFFFF0B8)
                                  : resolved && filled != null
                                  ? _kVocabCorrectFill
                                  : const Color(0xFFEFF8FF),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: resolved && filled != null
                                    ? _kVocabCorrectBorder
                                    : const Color(0xFF9ED7F2),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              // 빈 칸에는 숫자를 쓰지 않는다. 숫자가 답처럼 보인다.
                              filled ?? '',
                              key: Key('annex-vocab-slot-text-$i'),
                              style: TextStyle(
                                color: filled == null
                                    ? const Color(0xFF9AABB8)
                                    : const Color(0xFF12345B),
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _ReadButton(onPressed: onRead, isReading: isReading),
            ],
          ),
        );
        final options = _optionBoard(fillHeight: sideBySide);
        if (sideBySide) {
          return Row(
            key: const Key('annex-vocab-syllable-layout-side'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: _Panel(child: question)),
              const SizedBox(width: 12),
              Expanded(flex: 6, child: _Panel(child: options)),
            ],
          );
        }
        return Column(
          key: const Key('annex-vocab-syllable-layout-stack'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _Panel(child: question)),
            const SizedBox(height: 10),
            _Panel(child: options),
          ],
        );
      },
    );
  }

  Widget _optionBoard({required bool fillHeight}) {
    final visible = <int>[
      for (var i = 0; i < pool.length; i++)
        if (!_isPlacedInstance(i)) i,
    ];
    final columns = visible.length <= 1 ? 1 : (visible.length + 1) ~/ 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final rows = visible.isEmpty
            ? 1
            : (visible.length / columns).ceil().clamp(1, 8);
        final colWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final double areaHeight;
        if (fillHeight &&
            constraints.maxHeight.isFinite &&
            constraints.maxHeight > 0) {
          areaHeight = constraints.maxHeight;
        } else {
          final cell = colWidth.clamp(64.0, 88.0);
          final desired = cell * rows + spacing * (rows - 1);
          final maxH = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : desired;
          areaHeight = desired.clamp(0.0, maxH).toDouble();
        }
        return SizedBox(
          key: const Key('annex-vocab-syllable-options'),
          height: areaHeight,
          width: constraints.maxWidth,
          child: visible.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    for (var r = 0; r < rows; r++) ...[
                      if (r > 0) const SizedBox(height: spacing),
                      Expanded(
                        child: Row(
                          children: [
                            for (var c = 0; c < columns; c++) ...[
                              if (c > 0) const SizedBox(width: spacing),
                              Expanded(
                                child: _optionCell(
                                  index: r * columns + c,
                                  visible: visible,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Widget _optionCell({required int index, required List<int> visible}) {
    if (index >= visible.length) return const SizedBox.shrink();
    final poolIndex = visible[index];
    return _DragChip(
      keyName: 'annex-vocab-block-$poolIndex',
      text: pool[poolIndex],
      enabled: !resolved,
      selected: selected == pool[poolIndex],
      dim: resolved,
      onTap: () => onSelectChip(pool[poolIndex]),
      expand: true,
    );
  }

  bool _isPlacedInstance(int poolIndex) {
    // 같은 글자가 여러 장일 수 있어, 앞에서부터 놓인 개수만큼만 숨긴다.
    final block = pool[poolIndex];
    final before = pool.take(poolIndex).where((item) => item == block).length;
    final used = placed.where((item) => item == block).length;
    return before < used;
  }
}

class _DragChip extends StatelessWidget {
  const _DragChip({
    required this.keyName,
    required this.text,
    required this.enabled,
    required this.onTap,
    this.selected = false,
    this.expand = false,
    this.correct = false,
    this.wrong = false,
    this.dim = false,
  });

  final String keyName;
  final String text;
  final bool enabled;
  final VoidCallback onTap;
  final bool selected;
  final bool expand;
  final bool correct;
  final bool wrong;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    Widget chip = Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key(keyName),
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: correct
                ? _kVocabCorrectFill
                : wrong
                ? _kVocabWrongFill
                : selected
                ? const Color(0xFFFFF0B8)
                : const Color(0xFFF7FCFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: correct
                  ? _kVocabCorrectBorder
                  : wrong
                  ? _kVocabWrongBorder
                  : selected
                  ? const Color(0xFFE0A51B)
                  : const Color(0xFFC8E6F7),
              width: correct || wrong ? 2.5 : 2,
            ),
          ),
          child: AnnexChoiceFontScope(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  color: const Color(0xFF12345B),
                  fontSize: expand ? 28 : 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final body = chip;
    if (expand) {
      chip = SizedBox.expand(child: body);
    }
    chip = Opacity(
      key: Key('$keyName-fade'),
      opacity: dim ? _kVocabOptionDimOpacity : 1,
      child: chip,
    );
    if (!enabled) return chip;
    return Draggable<String>(
      data: text,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.08,
          child: SizedBox(width: 88, height: 88, child: body),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: chip),
      child: chip,
    );
  }
}

class _MatchActivity extends StatelessWidget {
  const _MatchActivity({
    required this.cards,
    required this.open,
    required this.previewing,
    required this.mismatching,
    required this.onTap,
    required this.onSkipPreview,
    required this.onPreviewFinished,
  });

  final List<_MatchCard> cards;
  final List<int> open;
  final bool previewing;
  final bool mismatching;
  final ValueChanged<int> onTap;
  final VoidCallback onSkipPreview;
  final VoidCallback onPreviewFinished;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        children: [
          if (previewing) ...[
            _FlipPreviewBanner(
              duration: kAnnexVocabFlipPreviewDuration,
              onSkip: onSkipPreview,
              onFinished: onPreviewFinished,
            ),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: IgnorePointer(
              ignoring: previewing,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final landscape =
                      constraints.maxWidth >= constraints.maxHeight * 0.9;
                  final wideEnough =
                      constraints.maxWidth >=
                      kAnnexVocabMatchFourColumnMinWidth;
                  final crossAxisCount = (wideEnough && landscape) ? 4 : 2;
                  final rows = (cards.length / crossAxisCount).ceil().clamp(
                    1,
                    8,
                  );
                  const spacing = 10.0;
                  final cellW =
                      (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
                      crossAxisCount;
                  final cellH =
                      (constraints.maxHeight - spacing * (rows - 1)) / rows;
                  final shortSide = [
                    cellW,
                    if (cellH.isFinite && cellH > 0) cellH,
                  ].reduce(min);
                  final faceDownSize = (shortSide * 0.22).clamp(20.0, 28.0);
                  final faceUpSize = (shortSide * 0.16).clamp(18.0, 24.0);
                  return Column(
                    key: const Key('annex-vocab-match-grid'),
                    children: [
                      for (var r = 0; r < rows; r++) ...[
                        if (r > 0) const SizedBox(height: spacing),
                        Expanded(
                          child: Row(
                            children: [
                              for (var c = 0; c < crossAxisCount; c++) ...[
                                if (c > 0) const SizedBox(width: spacing),
                                Expanded(
                                  child: _cardAt(
                                    r * crossAxisCount + c,
                                    faceDownSize: faceDownSize,
                                    faceUpSize: faceUpSize,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardAt(
    int index, {
    required double faceDownSize,
    required double faceUpSize,
  }) {
    if (index >= cards.length) return const SizedBox.shrink();
    final card = cards[index];
    final faceUp = previewing || card.matched || open.contains(index);
    final mismatch = mismatching && open.contains(index);
    final typeFill = card.isWord
        ? kAnnexVocabFlipWordFill
        : kAnnexVocabFlipMeaningFill;
    final typeBorder = card.isWord
        ? kAnnexVocabFlipWordBorder
        : kAnnexVocabFlipMeaningBorder;
    final Color fill;
    final Color border;
    final double borderWidth;
    if (!faceUp) {
      fill = kAnnexVocabFlipBackFill;
      border = Colors.white;
      borderWidth = 2;
    } else if (card.matched) {
      fill = typeFill;
      border = _kVocabCorrectBorder;
      borderWidth = 3;
    } else if (mismatch) {
      fill = typeFill;
      border = _kVocabWrongBorder;
      borderWidth = 3;
    } else {
      fill = typeFill;
      border = typeBorder;
      borderWidth = 2;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('annex-vocab-card-$index'),
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: borderWidth),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (faceUp)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        card.isWord ? '낱말' : '뜻',
                        style: TextStyle(
                          color: card.matched
                              ? _kVocabCorrectBorder
                              : mismatch
                              ? _kVocabWrongBorder
                              : typeBorder,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          height: 1,
                        ),
                      ),
                    ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      faceUp ? card.text : (card.isWord ? '낱말' : '뜻'),
                      key: Key('annex-vocab-card-text-$index'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: faceUp ? const Color(0xFF12345B) : Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: faceUp ? faceUpSize : faceDownSize,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlipPreviewBanner extends StatelessWidget {
  const _FlipPreviewBanner({
    required this.duration,
    required this.onSkip,
    required this.onFinished,
  });

  final Duration duration;
  final VoidCallback onSkip;
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) {
    final totalSeconds = duration.inSeconds;
    return TweenAnimationBuilder<double>(
      key: const Key('annex-vocab-flip-preview'),
      tween: Tween(begin: 1, end: 0),
      duration: duration,
      onEnd: onFinished,
      builder: (context, t, child) {
        final seconds = (t * totalSeconds).ceil().clamp(0, totalSeconds);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '외워 보세요  $seconds',
                    key: const Key('annex-vocab-flip-preview-label'),
                    style: const TextStyle(
                      color: Color(0xFF12345B),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('annex-vocab-flip-preview-skip'),
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF287BC1),
                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  child: const Text('바로 시작'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                key: const Key('annex-vocab-flip-preview-bar'),
                value: t,
                minHeight: 8,
                backgroundColor: const Color(0xFFE8F4FB),
                color: const Color(0xFF287BC1),
              ),
            ),
          ],
        );
      },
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
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(26),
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
                        color: Color(0xFF12345B),
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$total문항 가운데 $correct개를 처음에 맞혔어요.',
                      style: const TextStyle(
                        color: Color(0xFF294966),
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      children: [
                        OutlinedButton(
                          key: const Key('annex-vocab-restart'),
                          onPressed: onRestart,
                          child: const Text('다시 해 보기'),
                        ),
                        FilledButton(
                          key: const Key('annex-vocab-pop'),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('학습소로'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AnnexGrade12Vocab.sourceLine,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF6E8494),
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
