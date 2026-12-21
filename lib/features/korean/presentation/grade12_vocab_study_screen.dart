import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade12_chosung_vocab.dart';
import 'package:morpheusmath/features/korean/data/grade_vocab_display_title.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/services/korean_read_aloud_session.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/grade12_vocab_illustration.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 이 너비 이상이면 왼쪽 문제 / 오른쪽 초성 한글카드 2단 배치.
/// 더 좁은 세로 화면에서는 오버플로우 없이 상하로 자연스럽게 전환한다.
const double kGrade12SideBySideMinWidth = 560;

enum Grade12StudyPhase { concept, quiz }

/// 초등 어휘학습소 「1·2학년 어휘」 개념정리 + 초성 한글카드 문제풀이 화면.
class Grade12VocabStudyScreen extends ConsumerStatefulWidget {
  const Grade12VocabStudyScreen({
    super.key,
    required this.levelNumber,
    this.random,
    this.session,
    this.initialPhase = Grade12StudyPhase.concept,
    this.autoSpeak = true,
    this.onFinished,
  });

  final int levelNumber;
  final Random? random;
  final Grade12ChosungSession? session;
  final Grade12StudyPhase initialPhase;
  final bool autoSpeak;
  final void Function(int correct, int total, List<String> collectedIds)?
  onFinished;

  @override
  ConsumerState<Grade12VocabStudyScreen> createState() =>
      _Grade12VocabStudyScreenState();
}

class _Grade12VocabStudyScreenState
    extends ConsumerState<Grade12VocabStudyScreen> {
  static const _correctFill = Color(0xFFD8F5E3);
  static const _correctBorder = Color(0xFF21824A);
  static const _wrongFill = Color(0xFFFFF1E6);
  static const _wrongBorder = Color(0xFFD96B27);

  late Grade12ChosungSession _session;
  late AnnexGrade12VocabLevel _level;
  late Grade12StudyPhase _phase;
  int _conceptIndex = 0;
  double _fontScale = 1.0;
  bool _reported = false;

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
    _level = AnnexGrade12Vocab.levelByNumber(widget.levelNumber);
    _session =
        widget.session ??
        Grade12ChosungSession.forLevel(
          widget.levelNumber,
          random: widget.random,
        );
    _phase = widget.initialPhase;
    if (_phase == Grade12StudyPhase.quiz && widget.autoSpeak) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_speakCurrentMeaning());
      });
    }
  }

  List<AnnexGrade12VocabEntry> get _conceptEntries => [
    for (final q in _session.questions) q.entry,
  ];

  void _adjustFont(double delta) {
    setState(() {
      _fontScale = (_fontScale + delta).clamp(0.85, 1.35);
    });
  }

  Future<void> _speakKorean(String text) => _readAloud.play(text);

  Future<void> _speakConceptEntry(AnnexGrade12VocabEntry entry) async {
    if (_readAloud.isReading) {
      _readAloud.stop();
      return;
    }
    await _speakKorean('${entry.word}. ${entry.childMeaning} ${entry.example}');
  }

  Future<void> _speakCurrentMeaning({bool interactive = false}) async {
    if (interactive && _readAloud.isReading) {
      _readAloud.stop();
      return;
    }
    if (_session.finished || _session.isEmpty) return;
    await _speakKorean(_session.current.entry.childMeaning);
  }

  void _moveConcept(int delta) {
    _readAloud.stop();
    setState(() => _conceptIndex += delta);
  }

  void _playSound(bool correct) {
    try {
      final sound = ref.read(quizSoundServiceProvider);
      unawaited(correct ? sound.playCorrect() : sound.playWrong());
    } catch (_) {}
  }

  void _switchPhase(Grade12StudyPhase nextPhase) {
    if (_phase == nextPhase) return;
    _readAloud.stop();
    setState(() {
      _phase = nextPhase;
    });
    if (nextPhase == Grade12StudyPhase.quiz && widget.autoSpeak) {
      unawaited(_speakCurrentMeaning());
    }
  }

  void _onToggleCard(int cardIndex) {
    if (!_session.toggleCard(cardIndex)) return;
    setState(() {});
  }

  void _onRemoveSlot(int slotIndex) {
    if (!_session.removeSlotAt(slotIndex)) return;
    setState(() {});
  }

  void _onBackspace() {
    if (!_session.backspace()) return;
    setState(() {});
  }

  void _onClear() {
    _session.clearSelection();
    setState(() {});
  }

  void _onSubmit() {
    if (!_session.isCompleteSelection || _session.resolved) return;
    final ok = _session.submit();
    _playSound(ok);
    setState(() {});
    if (ok && widget.autoSpeak) {
      unawaited(_speakKorean(_session.current.entry.word));
    }
  }

  void _onNext() {
    if (!_session.resolved) return;
    _readAloud.stop();
    _session.next();
    if (_session.finished && !_reported) {
      _reported = true;
      widget.onFinished?.call(
        _session.firstTryCorrect,
        _session.totalCount,
        _session.collectedIds.toList(growable: false),
      );
    }
    setState(() {});
    if (!_session.finished && widget.autoSpeak) {
      unawaited(_speakCurrentMeaning());
    }
  }

  void _restartRound({required Grade12StudyPhase phase}) {
    _readAloud.stop();
    setState(() {
      _session = Grade12ChosungSession.forLevel(
        widget.levelNumber,
        random: widget.random,
      );
      _conceptIndex = 0;
      _reported = false;
      _phase = phase;
    });
    if (phase == Grade12StudyPhase.quiz && widget.autoSpeak) {
      unawaited(_speakCurrentMeaning());
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleText = annexGrade12VocabDisplayTitle(_level.title);
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      appBar: AppBar(
        backgroundColor: SocialStudyChrome.paperCard,
        foregroundColor: SocialStudyChrome.ink,
        iconTheme: const IconThemeData(color: SocialStudyChrome.ink),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: SocialStudyChrome.line),
        ),
        title: Text(
          '1·2학년 어휘 · $titleText',
          style: const TextStyle(
            color: SocialStudyChrome.ink,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('grade12-font-down'),
            onPressed: () => _adjustFont(-0.1),
            style: TextButton.styleFrom(
              foregroundColor: SocialStudyChrome.ink,
              minimumSize: const Size(38, 36),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            child: const Text(
              '가-',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
          TextButton(
            key: const ValueKey('grade12-font-up'),
            onPressed: () => _adjustFont(0.1),
            style: TextButton.styleFrom(
              foregroundColor: SocialStudyChrome.ink,
              minimumSize: const Size(38, 36),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            child: const Text(
              '가+',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
          IconButton(
            tooltip: '소리 설정',
            onPressed: () => showElementarySoundSettings(context),
            icon: const Icon(Icons.volume_up_rounded),
            color: SocialStudyChrome.ink,
          ),
        ],
      ),
      body: KoreanVocabularyPaper(
        child: SafeArea(
        child: _session.isEmpty
            ? const Center(
                child: Text(
                  '이 단원의 낱말을 준비하고 있어요.',
                  style: TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Column(
                children: [
                  if (!_session.finished) _buildModeBar(),
                  Expanded(
                    child: _session.finished
                        ? _buildResultView()
                        : _phase == Grade12StudyPhase.concept
                        ? _buildConceptView()
                        : _buildQuizView(),
                  ),
                ],
              ),
        ),
      ),
    );
  }

  Widget _buildModeBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _PhaseTabButton(
                key: const ValueKey('grade12-tab-concept'),
                icon: Icons.auto_stories_rounded,
                label: '개념정리',
                selected: _phase == Grade12StudyPhase.concept,
                onTap: () => _switchPhase(Grade12StudyPhase.concept),
              ),
              _PhaseTabButton(
                key: const ValueKey('grade12-tab-quiz'),
                icon: Icons.grid_view_rounded,
                label: '초성 카드 문제',
                selected: _phase == Grade12StudyPhase.quiz,
                onTap: () => _switchPhase(Grade12StudyPhase.quiz),
              ),
            ],
          ),
          Text(
            _phase == Grade12StudyPhase.concept
                ? '낱말 ${_conceptIndex + 1} / ${_conceptEntries.length}'
                : '문제 ${_session.displayNumber} / ${_session.totalCount}',
            style: const TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConceptView() {
    final entries = _conceptEntries;
    final entry = entries[_conceptIndex.clamp(0, entries.length - 1)];
    final chosungs = Grade12ChosungVocab.extractChosung(entry.word);
    final isLast = _conceptIndex + 1 >= entries.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kGrade12SideBySideMinWidth;
        final tall = constraints.maxHeight >= 520;

        Widget chosungBadges(double fontSize) => Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final c in chosungs)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: fontSize * 0.7,
                  vertical: fontSize * 0.28,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F2F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: SocialStudyChrome.seal.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  c,
                  style: TextStyle(
                    color: SocialStudyChrome.seal,
                    fontSize: fontSize * _fontScale,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        );

        Widget speakButton({bool big = false}) => FilledButton.tonalIcon(
          key: const ValueKey('grade12-concept-tts'),
          onPressed: () => _speakConceptEntry(entry),
          icon: Icon(
            _readAloud.isReading ? Icons.stop_rounded : Icons.volume_up_rounded,
            size: big ? 26 : 22,
          ),
          label: Text(
            _readAloud.isReading ? '그만 읽기' : '읽어주기',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: big ? 18 : 14,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFE7F2F5),
            foregroundColor: SocialStudyChrome.seal,
            padding: EdgeInsets.symmetric(
              horizontal: big ? 22 : 14,
              vertical: big ? 14 : 10,
            ),
          ),
        );

        Widget infoCard({
          required String label,
          required String text,
          required Color labelColor,
          required Color fill,
          required Color border,
          required double fontSize,
          Key? textKey,
        }) => Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontSize: 15 * _fontScale,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text,
                key: textKey,
                style: TextStyle(
                  color: SocialStudyChrome.ink,
                  fontSize: fontSize * _fontScale,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );

        Widget wordIndex() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '이 판의 낱말  ${_conceptIndex + 1} / ${entries.length}',
              style: TextStyle(
                color: SocialStudyChrome.inkSoft,
                fontSize: 14 * _fontScale,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < entries.length; i++)
                  Material(
                    color: i == _conceptIndex
                        ? SocialStudyChrome.seal
                        : i < _conceptIndex
                        ? const Color(0xFFE7F2F5)
                        : SocialStudyChrome.paperCard,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      key: ValueKey('grade12-concept-index-$i'),
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _conceptIndex = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: i == _conceptIndex
                                ? SocialStudyChrome.seal
                                : SocialStudyChrome.line,
                          ),
                        ),
                        child: Text(
                          '${i + 1}. ${i <= _conceptIndex ? entries[i].word : '？'}',
                          style: TextStyle(
                            color: i == _conceptIndex
                                ? Colors.white
                                : SocialStudyChrome.ink,
                            fontSize: 16 * _fontScale,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );

        final panelDecoration = BoxDecoration(
          color: SocialStudyChrome.paperCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: SocialStudyChrome.line, width: 1.4),
        );

        Widget body;
        if (wide) {
          final artSize = tall
              ? (constraints.maxHeight * 0.46).clamp(220.0, 330.0)
              : 190.0;
          body = Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Container(
                  key: const ValueKey('grade12-concept-left'),
                  padding: const EdgeInsets.all(22),
                  decoration: panelDecoration,
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Grade12VocabIllustration(
                            entry: entry,
                            size: artSize,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            entry.word,
                            key: const ValueKey('grade12-concept-word'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: SocialStudyChrome.ink,
                              fontSize: 56 * _fontScale,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 14),
                          chosungBadges(28),
                          const SizedBox(height: 18),
                          speakButton(big: true),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: Container(
                  key: const ValueKey('grade12-concept-right'),
                  padding: const EdgeInsets.all(22),
                  decoration: panelDecoration,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        infoCard(
                          label: '뜻',
                          text: entry.childMeaning,
                          labelColor: SocialStudyChrome.seal,
                          fill: SocialStudyChrome.paper,
                          border: SocialStudyChrome.line,
                          fontSize: 28,
                          textKey: const ValueKey('grade12-concept-meaning'),
                        ),
                        const SizedBox(height: 16),
                        infoCard(
                          label: '예문',
                          text: entry.example,
                          labelColor: const Color(0xFF8A5A12),
                          fill: const Color(0xFFFFF8EC),
                          border: const Color(0xFFE8D5B2),
                          fontSize: 24,
                        ),
                        const SizedBox(height: 20),
                        wordIndex(),
                      ],
                  ),
                ),
              ),
            ],
          );
          body = Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
            child: body,
          );
        } else {
          body = SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: panelDecoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Grade12VocabIllustration(entry: entry, size: 168),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    entry.word,
                    key: const ValueKey('grade12-concept-word'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: SocialStudyChrome.ink,
                      fontSize: 40 * _fontScale,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  chosungBadges(22),
                  const SizedBox(height: 12),
                  Center(child: speakButton()),
                  const SizedBox(height: 16),
                  infoCard(
                    label: '뜻',
                    text: entry.childMeaning,
                    labelColor: SocialStudyChrome.seal,
                    fill: SocialStudyChrome.paper,
                    border: SocialStudyChrome.line,
                    fontSize: 22,
                    textKey: const ValueKey('grade12-concept-meaning'),
                  ),
                  const SizedBox(height: 12),
                  infoCard(
                    label: '예문',
                    text: entry.example,
                    labelColor: const Color(0xFF8A5A12),
                    fill: const Color(0xFFFFF8EC),
                    border: const Color(0xFFE8D5B2),
                    fontSize: 19,
                  ),
                  const SizedBox(height: 16),
                  wordIndex(),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            Expanded(child: body),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              decoration: BoxDecoration(
                color: SocialStudyChrome.paperCard.withValues(alpha: 0.92),
                border: const Border(
                  top: BorderSide(color: SocialStudyChrome.line),
                ),
              ),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const ValueKey('grade12-concept-prev'),
                        onPressed: _conceptIndex > 0
                            ? () => _moveConcept(-1)
                            : null,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('이전'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SocialStudyChrome.ink,
                          backgroundColor: SocialStudyChrome.paperCard,
                          side: const BorderSide(color: SocialStudyChrome.line),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                      if (!isLast)
                        OutlinedButton.icon(
                          key: const ValueKey('grade12-concept-next'),
                          onPressed: () => _moveConcept(1),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('다음 낱말'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SocialStudyChrome.seal,
                            backgroundColor: SocialStudyChrome.paperCard,
                            side: const BorderSide(
                              color: SocialStudyChrome.seal,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  FilledButton.icon(
                    key: const ValueKey('grade12-start-quiz'),
                    onPressed: () => _switchPhase(Grade12StudyPhase.quiz),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      '초성 카드 문제 풀기',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: SocialStudyChrome.seal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuizView() {
    final question = _session.current;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kGrade12SideBySideMinWidth;
        final problemPane = _buildProblemPane(question, fill: wide);
        final cardsPane = _buildCardsPane(question, fill: wide);

        if (wide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 10, child: problemPane),
                const SizedBox(width: 16),
                Expanded(flex: 10, child: cardsPane),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              problemPane,
              const SizedBox(height: 14),
              cardsPane,
            ],
          ),
        );
      },
    );
  }

  Widget _buildProblemPane(Grade12ChosungQuestion question, {bool fill = false}) {
    final progress = _session.totalCount == 0
        ? 0.0
        : _session.displayNumber / _session.totalCount;
    final placed = _session.placedSyllables;

    final pane = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: SocialStudyChrome.paperDeep,
              color: SocialStudyChrome.seal,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F2F5),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  '뜻을 듣고 초성에 맞는 낱말 만들기',
                  style: TextStyle(
                    color: SocialStudyChrome.seal,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('grade12-tts-meaning'),
                onPressed: () => _speakCurrentMeaning(interactive: true),
                icon: Icon(
                  _readAloud.isReading ? Icons.stop_rounded : Icons.volume_up_rounded,
                  size: 20,
                ),
                label: Text(
                  _readAloud.isReading ? '그만 읽기' : '뜻 다시 듣기',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE7F2F5),
                  foregroundColor: SocialStudyChrome.seal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SocialStudyChrome.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SocialStudyChrome.line),
            ),
            child: Text(
              question.entry.childMeaning,
              key: const ValueKey('grade12-quiz-meaning'),
              style: TextStyle(
                color: SocialStudyChrome.ink,
                fontSize: (fill ? 28 : 22) * _fontScale,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '초성 힌트',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            key: const ValueKey('grade12-chosung-hints'),
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final c in question.chosungList)
                Container(
                  width: fill ? 60 : 48,
                  height: fill ? 60 : 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4D6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE0A51B),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    c,
                    style: TextStyle(
                      color: const Color(0xFF7A4F00),
                      fontSize: (fill ? 34 : 24) * _fontScale,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: fill ? 16 : 18),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                '정답 칸 (카드를 눌러 채워요)',
                style: TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (!_session.resolved && placed.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                TextButton.icon(
                  key: const ValueKey('grade12-backspace'),
                  onPressed: _onBackspace,
                  icon: const Icon(Icons.backspace_outlined, size: 16),
                  label: const Text('하나 지우기'),
                  style: TextButton.styleFrom(
                    foregroundColor: SocialStudyChrome.inkSoft,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                TextButton(
                  key: const ValueKey('grade12-clear'),
                  onPressed: _onClear,
                  style: TextButton.styleFrom(
                    foregroundColor: SocialStudyChrome.inkSoft,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('모두 비우기'),
                ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < question.slotCount; i++)
                _AnswerSlotTile(
                  key: ValueKey('grade12-slot-$i'),
                  syllable: i < placed.length ? placed[i] : null,
                  chosungHint: question.chosungList[i],
                  fontScale: _fontScale,
                  resolvedCorrect: _session.resolved,
                  wrongHighlight: _session.lastWrong,
                  big: fill,
                  onTap: !_session.resolved && i < placed.length
                      ? () => _onRemoveSlot(i)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_session.resolved)
            Container(
              key: const ValueKey('grade12-feedback-correct'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _correctFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _correctBorder, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: _correctBorder,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '정답이에요! 「${question.entry.word}」',
                        style: TextStyle(
                          color: _correctBorder,
                          fontSize: 16 * _fontScale,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '예문: ${question.entry.example}',
                    style: TextStyle(
                      color: SocialStudyChrome.ink,
                      fontSize: 14 * _fontScale,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else if (_session.lastWrong)
            Container(
              key: const ValueKey('grade12-feedback-wrong'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _wrongFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _wrongBorder, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: _wrongBorder),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '조금 아쉬워요! 초성 힌트와 뜻을 다시 살펴보고 카드를 바꿔 볼까요?',
                      style: TextStyle(
                        color: SocialStudyChrome.ink,
                        fontSize: 14 * _fontScale,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (fill) const Spacer() else const SizedBox(height: 14),
          if (fill) const SizedBox(height: 14),
          if (!_session.resolved)
            FilledButton.icon(
              key: const ValueKey('grade12-submit'),
              onPressed: _session.isCompleteSelection ? _onSubmit : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text(
                '정답 확인',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                disabledBackgroundColor: SocialStudyChrome.paperDeep,
                disabledForegroundColor: SocialStudyChrome.inkSoft,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            )
          else
            FilledButton.icon(
              key: const ValueKey('grade12-next'),
              onPressed: _onNext,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                _session.currentIndex + 1 >= _session.totalCount
                    ? '결과 보기'
                    : '다음 문제',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _correctBorder,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
        ],
    );

    return Container(
      key: const ValueKey('grade12-problem-pane'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SocialStudyChrome.line, width: 1.5),
      ),
      child: fill
          ? LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: IntrinsicHeight(child: pane),
                ),
              ),
            )
          : pane,
    );
  }

  Widget _buildCardsPane(Grade12ChosungQuestion question, {bool fill = false}) {
    final uniqueChosungs = <String>[];
    for (final c in question.chosungList) {
      if (!uniqueChosungs.contains(c)) uniqueChosungs.add(c);
    }
    final count = question.cards.length;

    Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.style_rounded,
              color: SocialStudyChrome.seal,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              '초성 한글카드',
              style: TextStyle(
                color: SocialStudyChrome.ink,
                fontSize: fill ? 20 : 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            for (final c in uniqueChosungs)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F2F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    c,
                    style: const TextStyle(
                      color: SocialStudyChrome.seal,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          '필요한 글자 카드를 순서대로 눌러 보세요.',
          style: TextStyle(
            color: SocialStudyChrome.inkSoft,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    Widget cardAt(int i, double w, double h) => _ChosungCardButton(
      key: ValueKey('grade12-card-$i'),
      card: question.cards[i],
      selected: _session.isCardSelected(i),
      disabled: _session.resolved,
      fontScale: _fontScale,
      width: w,
      height: h,
      onTap: () => _onToggleCard(i),
    );

    Widget grid;
    if (fill) {
      grid = Expanded(
        child: LayoutBuilder(
          builder: (context, c) {
            // 카드 수에 맞춰 열 수를 정해 큼직하게 배치한다.
            // 5~6장: 3열, 7~9장: 3열, 10~12장: 4열.
            final cols = count <= 9 ? 3 : 4;
            final rows = (count / cols).ceil();
            const gap = 16.0;
            final byWidth = (c.maxWidth - gap * (cols - 1)) / cols;
            final byHeight = (c.maxHeight - gap * (rows - 1)) / rows;
            final w = min(byWidth, byHeight * 1.05).clamp(64.0, 210.0);
            final h = min(byHeight, w * 1.0).clamp(64.0, 200.0);
            return Center(
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                alignment: WrapAlignment.center,
                runAlignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < count; i++) cardAt(i, w, h),
                ],
              ),
            );
          },
        ),
      );
    } else {
      grid = Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < count; i++) cardAt(i, 84, 88),
          ],
        ),
      );
    }

    return Container(
      key: const ValueKey('grade12-cards-pane'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SocialStudyChrome.line, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        children: [header, grid],
      ),
    );
  }

  Widget _buildResultView() {
    final stars = _session.earnedStars;
    final passed = stars >= 1;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            key: const ValueKey('grade12-result-card'),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: SocialStudyChrome.paperCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: SocialStudyChrome.line, width: 1.5),
            ),
            child: Column(
              children: [
                Text(
                  '★' * stars + '☆' * (3 - stars),
                  style: const TextStyle(
                    color: Color(0xFFE0A51B),
                    fontSize: 38,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  passed ? '참 잘했어요!' : '조금만 더 연습해 볼까요?',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '첫 시도 정답: ${_session.firstTryCorrect} / ${_session.totalCount}',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                for (final q in _session.questions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: SocialStudyChrome.paper,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _speakConceptEntry(q.entry),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Text(
                                q.entry.word,
                                style: const TextStyle(
                                  color: SocialStudyChrome.ink,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  q.entry.childMeaning,
                                  style: const TextStyle(
                                    color: SocialStudyChrome.inkSoft,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.volume_up_rounded,
                                size: 20,
                                color: SocialStudyChrome.seal,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          _restartRound(phase: Grade12StudyPhase.concept),
                      icon: const Icon(Icons.auto_stories_rounded),
                      label: const Text('개념 다시 보기'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SocialStudyChrome.ink,
                        side: const BorderSide(color: SocialStudyChrome.line),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _restartRound(phase: Grade12StudyPhase.quiz),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('새 문제 풀기'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SocialStudyChrome.seal,
                        side: const BorderSide(color: SocialStudyChrome.seal),
                      ),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: SocialStudyChrome.seal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('단원 목록으로'),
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

class _PhaseTabButton extends StatelessWidget {
  const _PhaseTabButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SocialStudyChrome.seal : SocialStudyChrome.paperCard,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? SocialStudyChrome.seal : SocialStudyChrome.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : SocialStudyChrome.inkSoft,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : SocialStudyChrome.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerSlotTile extends StatelessWidget {
  const _AnswerSlotTile({
    super.key,
    required this.syllable,
    required this.chosungHint,
    required this.fontScale,
    required this.resolvedCorrect,
    required this.wrongHighlight,
    required this.onTap,
    this.big = false,
  });

  final bool big;

  final String? syllable;
  final String chosungHint;
  final double fontScale;
  final bool resolvedCorrect;
  final bool wrongHighlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final filled = syllable != null;
    final bg = resolvedCorrect
        ? const Color(0xFFD8F5E3)
        : wrongHighlight
        ? const Color(0xFFFFF1E6)
        : filled
        ? Colors.white
        : SocialStudyChrome.paper;
    final borderColor = resolvedCorrect
        ? const Color(0xFF21824A)
        : wrongHighlight
        ? const Color(0xFFD96B27)
        : filled
        ? SocialStudyChrome.seal
        : SocialStudyChrome.line;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: big ? 88 : 66,
          height: big ? 86 : 68,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: filled ? 2.4 : 1.8,
            ),
          ),
          child: filled
              ? Text(
                  syllable!,
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: (big ? 44 : 28) * fontScale,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : Text(
                  chosungHint,
                  style: TextStyle(
                    color: SocialStudyChrome.inkSoft.withValues(alpha: 0.45),
                    fontSize: (big ? 34 : 22) * fontScale,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
      ),
    );
  }
}

class _ChosungCardButton extends StatelessWidget {
  const _ChosungCardButton({
    super.key,
    required this.card,
    required this.selected,
    required this.disabled,
    required this.fontScale,
    required this.onTap,
    this.width = 78,
    this.height = 82,
  });

  final double width;
  final double height;
  final Grade12ChosungCard card;
  final bool selected;
  final bool disabled;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? SocialStudyChrome.paperDeep : Colors.white;
    final border = selected
        ? SocialStudyChrome.seal.withValues(alpha: 0.5)
        : SocialStudyChrome.line;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      elevation: selected ? 0 : 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: disabled ? null : onTap,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: selected ? 2.2 : 1.6),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 6,
                left: 8,
                child: Text(
                  card.chosung,
                  style: TextStyle(
                    color: selected
                        ? SocialStudyChrome.inkSoft
                        : SocialStudyChrome.seal.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (selected)
                const Positioned(
                  top: 5,
                  right: 6,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: SocialStudyChrome.seal,
                  ),
                ),
              Center(
                child: Text(
                  card.syllable,
                  style: TextStyle(
                    color: selected
                        ? SocialStudyChrome.inkSoft
                        : SocialStudyChrome.ink,
                    fontSize: (width * 0.4).clamp(28.0, 76.0) * fontScale,
                    fontWeight: FontWeight.w900,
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
