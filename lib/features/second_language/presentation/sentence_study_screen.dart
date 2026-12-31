/// 교과서 기초 코스 단원 학습 화면(문장·대화 Step 템플릿).
///
/// Step 1 핵심 단어 → Step 2 상황 대화 → Step 3 핵심 문형 · 실수 교정 →
/// Step 4 문장 조합 → Step 5 확인 퀴즈 순서로 진행한다. 수학학습소 스텝 개념 화면처럼 왼쪽은 학습 판,
/// 오른쪽은 호롱이 순차 설명이며, 왼손잡이 설정이면 좌우가 바뀐다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/sentence_step_template.dart';
import 'package:morpheusmath/features/second_language/services/japanese_correct_sound.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';

class SentenceStudyScreen extends ConsumerStatefulWidget {
  const SentenceStudyScreen({
    super.key,
    required this.unit,
    this.repository,
    this.ttsClient,
    this.leftHanded,
    this.initialStep = 0,
  });

  final VocabConversationUnit unit;
  final SecondLanguageRepository? repository;
  final JapaneseTtsClient? ttsClient;

  /// 테스트·미리보기용 강제 지정. null이면 앱의 왼손/오른손 설정을 읽는다.
  final bool? leftHanded;
  final int initialStep;

  @override
  ConsumerState<SentenceStudyScreen> createState() =>
      _SentenceStudyScreenState();
}

class _KanjiLink {
  const _KanjiLink(this.ref, this.unit, this.entry);
  final LinkedKanjiRef ref;
  final KanjiUnit unit;
  final KanjiEntry entry;
}

class _SentenceStudyScreenState extends ConsumerState<SentenceStudyScreen> {
  static const _accent = Color(0xFF0F766E);
  static const _guideKeys = ['vocab', 'dialogue', 'pattern', 'build', 'quiz'];

  late int _step = widget.initialStep.clamp(0, 4);
  double _fontScale = 1.0;
  final Set<int> _visited = {};
  int _guideShown = 1;

  // Step 1 핵심 단어
  int _wordIndex = 0;
  final Map<int, List<List<Offset>>> _wordInk = {};
  bool _showWordGuide = true;

  // Step 2 상황 대화
  int _activeTurn = -1;
  bool _showTranslation = true;

  /// 지금까지 열린 대화 턴 수(처음에는 1번째 턴만).
  int _revealedTurns = 1;
  bool _showAllTurns = false;

  // Step 3
  List<_KanjiLink> _kanjiLinks = const [];

  // Step 4
  int _buildIndex = 0;
  final List<int> _picked = [];
  bool? _buildCorrect;
  bool _hintShown = false;
  final Set<int> _solvedBuilds = {};

  // Step 5
  int _quizIndex = 0;
  int _quizPending = -1;
  int _quizSubmitted = -1;
  int _quizCorrect = 0;
  bool _quizFinished = false;
  final List<ReadingQuizItem> _quizWrong = [];
  Future<void>? _answerSound;

  SchoolLessonSteps get _lesson => widget.unit.lesson;
  List<LanguageExampleWord> get _vocab =>
      _lesson.vocabulary.isNotEmpty ? _lesson.vocabulary : widget.unit.words;
  List<SentenceBuildItem> get _builds => _lesson.sentenceBuilds;
  List<ReadingQuizItem> get _quiz => widget.unit.questions;

  JapaneseTtsClient get _tts =>
      widget.ttsClient ??
      WordJapaneseTtsClient(ref.read(wordTtsServiceProvider));

  @override
  void initState() {
    super.initState();
    _visited.add(_step);
    _loadKanji();
  }

  Future<void> _loadKanji() async {
    if (_lesson.linkedKanji.isEmpty) return;
    try {
      final catalog =
          await (widget.repository ?? SecondLanguageRepository()).loadCatalog();
      final links = <_KanjiLink>[];
      for (final ref in _lesson.linkedKanji) {
        for (final unit in catalog.kanjiUnits) {
          for (final entry in unit.entries) {
            if (entry.id == ref.kanjiId) {
              links.add(_KanjiLink(ref, unit, entry));
            }
          }
        }
      }
      if (mounted) setState(() => _kanjiLinks = links);
    } catch (_) {
      // 한자 자산을 읽지 못해도 어휘 카드 학습은 계속할 수 있다.
    }
  }

  Future<void> _speak(String text, {bool slow = false}) async {
    final pendingSound = _answerSound;
    if (pendingSound != null) await pendingSound;
    if (!mounted || text.trim().isEmpty) return;
    final ok = slow ? await _tts.speakSlow(text) : await _tts.speakNormal(text);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('이 기기에는 일본어 음성이 없어 읽기 표기를 보고 연습해 주세요.')),
    );
  }

  Future<void> _playDialogue() async {
    final turns = _lesson.dialogue;
    for (var i = 0; i < turns.length; i++) {
      if (!mounted) return;
      setState(() => _activeTurn = i);
      await _tts.speakNormal(turns[i].japanese);
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    if (mounted) setState(() => _activeTurn = -1);
  }

  void _changeStep(int next) {
    setState(() {
      _step = next.clamp(0, 4);
      _visited.add(_step);
      _guideShown = 1;
    });
  }

  void _completeStudy() {
    SecondLanguageProgress.recordFromContext(
      context,
      unitId: widget.unit.id,
      part: SecondLanguageProgress.partStudy,
      correct: 1,
      total: 1,
    );
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(true);
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('학습 완료로 기록했어요!')));
  }

  Future<void> _openKanji(_KanjiLink link) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => KanjiStudyScreen(
          unit: link.unit,
          initialEntryId: link.entry.id,
          ttsClient: widget.ttsClient,
        ),
      ),
    );
  }

  Future<void> _openFullQuiz() async {
    if (_quiz.isEmpty) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ReadingQuizScreen(
          title: '${widget.unit.title} · 확인 퀴즈',
          unitId: widget.unit.id,
          items: _quiz,
          accentColor: _accent,
          ttsClient: widget.ttsClient,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final leftHanded =
        widget.leftHanded ?? SecondLanguageHandedness.readFromContext(context);
    return Theme(
      data: SecondLanguageChrome.lightTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: SecondLanguageChrome.paper,
        appBar: SecondLanguageStudyAppBar(
          title: widget.unit.title,
          stepLabel: 'Step ${_step + 1} / 5',
          previousTooltip: '이전 Step',
          nextTooltip: '다음 Step',
          onPrevious: _step > 0 ? () => _changeStep(_step - 1) : null,
          onNext: _step < 4 ? () => _changeStep(_step + 1) : null,
          onFontSmaller: _fontScale > 0.85
              ? () => setState(() => _fontScale -= 0.1)
              : null,
          onFontLarger: _fontScale < 1.4
              ? () => setState(() => _fontScale += 0.1)
              : null,
          actions: [
            TextButton.icon(
              key: const ValueKey('sentence-study-complete'),
              style: SecondLanguageChrome.textButtonStyle(color: _accent),
              onPressed: _visited.length >= 3 || _quizFinished
                  ? _completeStudy
                  : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('학습 완료'),
            ),
          ],
        ),
        body: SafeArea(
          child: withSecondLanguageFontScale(
            context,
            _fontScale,
            SentenceStepTemplate(
              stepIndex: _step,
              onStepChanged: _changeStep,
              leftHanded: leftHanded,
              accentColor: _accent,
              completedSteps: {
                for (final i in _visited)
                  if (i != _step) i,
              },
              leftBanner: sentenceStepLabels[_step],
              leftBuilder: _buildLeft,
              rightBuilder: _buildRight,
              onFinish: _completeStudy,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeft(BuildContext context) => switch (_step) {
    0 => _wordLeft(),
    1 => _dialogueLeft(),
    2 => _patternLeft(),
    3 => _buildLeftPane(),
    _ => _quizLeft(),
  };

  // ---------------------------------------------------------- right pane

  List<LanguageGuideCard> _guidesFor(int step) {
    final guides = _lesson.stepGuides[_guideKeys[step]] ?? const [];
    if (guides.isNotEmpty) return guides;
    if (step == 2 && widget.unit.conceptCards.isNotEmpty) {
      return widget.unit.conceptCards;
    }
    return [
      LanguageGuideCard(title: sentenceStepLabels[step], text: widget.unit.summary),
    ];
  }

  Widget _buildRight(BuildContext context) {
    if (_step == 1 && _lesson.dialogue.isNotEmpty) {
      return _dialogueRight();
    }
    if (_step == 0 && _vocab.isNotEmpty) {
      return _wordRight();
    }
    final guides = _guidesFor(_step);
    final shown = _guideShown.clamp(1, guides.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            key: ValueKey('sentence-guide-list-$_step'),
            children: [
              for (var i = 0; i < shown; i++) ...[
                HorongSpeechBubble(
                  title: guides[i].title,
                  accentColor: _accent,
                  showAvatar: i == 0,
                  child: Text(guides[i].text),
                ),
                const SizedBox(height: 10),
              ],
              if (_step == 3) _buildFeedbackBubble(),
              if (_step == 4) _quizFeedbackBubble(),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              '호롱이 설명 $shown / ${guides.length}',
              style: const TextStyle(
                color: SecondLanguageChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (shown > 1)
              TextButton(
                onPressed: () => setState(() => _guideShown = shown - 1),
                style: SecondLanguageChrome.textButtonStyle(),
                child: const Text('이전 설명'),
              ),
            if (shown < guides.length)
              FilledButton(
                key: const ValueKey('sentence-guide-next'),
                style: SecondLanguageChrome.filledButtonStyle(
                  background: _accent,
                ),
                onPressed: () => setState(() => _guideShown = shown + 1),
                child: const Text('다음 설명'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _navRow({
    required String label,
    required bool canPrev,
    required bool canNext,
    required VoidCallback onPrev,
    required VoidCallback onNext,
    required String prevText,
    required String nextText,
    Key? nextKey,
    Key? prevKey,
  }) => Row(
    children: [
      Flexible(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: SecondLanguageChrome.inkSoft,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const Spacer(),
      if (canPrev)
        TextButton(
          key: prevKey,
          onPressed: onPrev,
          style: SecondLanguageChrome.textButtonStyle(),
          child: Text(prevText),
        ),
      if (canNext)
        FilledButton(
          key: nextKey,
          style: SecondLanguageChrome.filledButtonStyle(background: _accent),
          onPressed: onNext,
          child: Text(nextText),
        ),
    ],
  );

  // Step 1: 현재 단어의 호롱이 설명 + 연계 한자 버튼.
  Widget _wordRight() {
    final words = _vocab;
    final idx = _wordIndex.clamp(0, words.length - 1);
    final w = words[idx];
    final links = [
      for (final link in _kanjiLinks)
        if (w.kanjiIds.contains(link.entry.id)) link,
    ];
    final text = w.horongText.isNotEmpty
        ? w.horongText
        : '「${w.word}」는 「${w.meaningKo}」라는 뜻이에요. 소리를 들어 보고 왼쪽 칸에 흐린 글자를 따라 써 보세요.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            key: ValueKey('sentence-word-guide-$idx'),
            children: [
              HorongSpeechBubble(
                title: w.horongTitle.isNotEmpty
                    ? w.horongTitle
                    : '호롱이의 단어 설명',
                accentColor: _accent,
                child: Text(text),
              ),
              const SizedBox(height: 10),
              HorongSpeechBubble(
                title: '호롱 · 쓰는 방법',
                accentColor: _accent,
                showAvatar: false,
                child: const Text(
                  '아이우에오를 배울 때처럼, 왼쪽 칸의 흐린 글자를 따라 한 번 쓰고 「지우기」를 누른 뒤 보지 않고 한 번 더 써 보세요.',
                ),
              ),
              if (links.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  '연계 한자 · 누르면 따라쓰기 화면으로 이동',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF8B4513),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final link in links) _kanjiCard(link)],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        _navRow(
          label: '단어 ${idx + 1} / ${words.length}',
          canPrev: idx > 0,
          canNext: idx + 1 < words.length,
          onPrev: () => _goWord(idx - 1),
          onNext: () => _goWord(idx + 1),
          prevText: '이전 단어',
          nextText: '다음 단어',
          prevKey: const ValueKey('sentence-word-prev'),
          nextKey: const ValueKey('sentence-word-next'),
        ),
      ],
    );
  }

  void _goWord(int index) {
    setState(() => _wordIndex = index.clamp(0, _vocab.length - 1));
  }

  // Step 2: 열린 마지막 턴과 1:1로 맞춘 호롱이 설명.
  int get _currentTurn {
    final n = _lesson.dialogue.length;
    if (_showAllTurns) return n - 1;
    return (_revealedTurns - 1).clamp(0, n - 1);
  }

  Widget _dialogueRight() {
    final turns = _lesson.dialogue;
    final idx = _currentTurn;
    final turn = turns[idx];
    final fallback = _lesson.stepGuides['dialogue'] ?? const [];
    final title = turn.horongTitle.isNotEmpty
        ? turn.horongTitle
        : '${idx + 1}번째 대화';
    final text = turn.horongText.isNotEmpty
        ? turn.horongText
        : (fallback.isNotEmpty
              ? fallback[idx.clamp(0, fallback.length - 1)].text
              : widget.unit.summary);
    final allOpen = _showAllTurns || _revealedTurns >= turns.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            key: ValueKey('sentence-dialogue-guide-$idx-$_showAllTurns'),
            children: [
              HorongSpeechBubble(
                title: title,
                accentColor: _accent,
                child: Text(text, key: const ValueKey('sentence-dialogue-guide-text')),
              ),
              if (turn.alternativeResponses.isNotEmpty) ...[
                const SizedBox(height: 10),
                HorongSpeechBubble(
                  title: '호롱 · 대답에 따라 달라지는 인상',
                  accentColor: _accent,
                  showAvatar: false,
                  child: Text(
                    '같은 상황에서도 대답하는 방식에 따라 상대가 받는 느낌이 달라져요. 왼쪽의 「다양한 대답과 인상」 카드에서 ${turn.alternativeResponses.map((a) => a.impression).where((x) => x.isNotEmpty).join(' / ')} 느낌을 비교해 보세요.',
                  ),
                ),
              ],
              if (allOpen && idx == turns.length - 1) ...[
                const SizedBox(height: 10),
                HorongSpeechBubble(
                  title: '호롱 · 대화 전체 정리',
                  accentColor: _accent,
                  showAvatar: false,
                  child: const Text(
                    '대화를 모두 열었어요! 왼쪽의 「대화 전체 듣기」로 처음부터 다시 들어 보고, 「다음」을 눌러 핵심 문형과 실수 교정으로 넘어가 볼까요?',
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        _navRow(
          label: _showAllTurns
              ? '전체 보기 · 대화 ${turns.length} / ${turns.length}'
              : '대화 $_revealedTurns / ${turns.length}',
          canPrev: !_showAllTurns && _revealedTurns > 1,
          canNext: !_showAllTurns && _revealedTurns < turns.length,
          onPrev: () => setState(() => _revealedTurns--),
          onNext: () => setState(() => _revealedTurns++),
          prevText: '이전 설명',
          nextText: '다음 설명',
          prevKey: const ValueKey('sentence-dialogue-prev'),
          nextKey: const ValueKey('sentence-dialogue-next'),
        ),
      ],
    );
  }

  // ------------------------------------------------------------- helpers

  Widget _audioButtons(String text, {String? keyPrefix}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        key: keyPrefix == null ? null : ValueKey('$keyPrefix-normal'),
        tooltip: '듣기',
        visualDensity: VisualDensity.compact,
        color: _accent,
        onPressed: () => _speak(text),
        icon: const Icon(Icons.volume_up_rounded),
      ),
      IconButton(
        key: keyPrefix == null ? null : ValueKey('$keyPrefix-slow'),
        tooltip: '천천히 듣기',
        visualDensity: VisualDensity.compact,
        color: SecondLanguageChrome.inkSoft,
        onPressed: () => _speak(text, slow: true),
        icon: const Icon(Icons.slow_motion_video_rounded),
      ),
    ],
  );

  Widget _emptyNote(String text) => Center(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: SecondLanguageChrome.inkSoft, fontSize: 16),
    ),
  );

  // ------------------------------------------------------- Step 1 대화

  Widget _dialogueLeft() {
    final turns = _lesson.dialogue;
    if (turns.isEmpty) return _emptyNote('이 단원의 상황 대화는 준비 중이에요.');
    final allOpen = _showAllTurns || _revealedTurns >= turns.length;
    final visible = _showAllTurns
        ? turns.length
        : _revealedTurns.clamp(1, turns.length);
    final latest = _currentTurn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (allOpen)
              FilledButton.icon(
                key: const ValueKey('sentence-dialogue-play-all'),
                style: SecondLanguageChrome.filledButtonStyle(
                  background: _accent,
                ),
                onPressed: _playDialogue,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('대화 전체 듣기'),
              )
            else
              Container(
                key: const ValueKey('sentence-dialogue-progress'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: SecondLanguageChrome.paperDeep,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '대화 $visible / ${turns.length} · 오른쪽 「다음 설명」을 누르면 다음 대화가 열려요',
                  style: const TextStyle(
                    color: SecondLanguageChrome.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            FilterChip(
              key: const ValueKey('sentence-dialogue-show-all'),
              selected: _showAllTurns,
              onSelected: (v) => setState(() => _showAllTurns = v),
              label: const Text('전체 보기'),
              labelStyle: const TextStyle(
                color: SecondLanguageChrome.ink,
                fontWeight: FontWeight.w700,
              ),
              backgroundColor: SecondLanguageChrome.paperDeep,
              selectedColor: const Color(0xFFD7EBE7),
              checkmarkColor: SecondLanguageChrome.ink,
            ),
            FilterChip(
              key: const ValueKey('sentence-dialogue-translation'),
              selected: _showTranslation,
              onSelected: (v) => setState(() => _showTranslation = v),
              label: const Text('한국어 뜻 보기'),
              labelStyle: const TextStyle(
                color: SecondLanguageChrome.ink,
                fontWeight: FontWeight.w700,
              ),
              backgroundColor: SecondLanguageChrome.paperDeep,
              selectedColor: const Color(0xFFD7EBE7),
              checkmarkColor: SecondLanguageChrome.ink,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            key: ValueKey('sentence-dialogue-list-$visible'),
            children: [
              for (var i = 0; i < visible; i++) ...[
                _turnBubble(turns[i], i, highlight: i == latest),
                if (i == latest && turns[i].alternativeResponses.isNotEmpty)
                  _alternativesCard(turns[i]),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _turnBubble(DialogueTurn turn, int index, {bool highlight = false}) {
    final isA = turn.speaker.isEmpty ? index.isEven : turn.speaker == 'A';
    final active = _activeTurn == index || highlight;
    final bubbleColor = isA ? const Color(0xFFE8F1FB) : const Color(0xFFFFF3D0);
    final bubble = Flexible(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? _accent : SecondLanguageChrome.line,
            width: active ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    turn.speakerKo.isEmpty
                        ? turn.speaker
                        : '${turn.speaker} · ${turn.speakerKo}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: SecondLanguageChrome.inkSoft,
                    ),
                  ),
                  if (turn.reading.isNotEmpty && turn.reading != turn.japanese)
                    Text(
                      turn.reading,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SecondLanguageChrome.inkSoft,
                      ),
                    ),
                  Text(
                    turn.japanese,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: SecondLanguageChrome.ink,
                      height: 1.35,
                    ),
                  ),
                  if (_showTranslation && turn.meaningKo.isNotEmpty)
                    Text(
                      turn.meaningKo,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            _audioButtons(turn.japanese, keyPrefix: 'sentence-turn-$index'),
          ],
        ),
      ),
    );
    final avatar = CircleAvatar(
      radius: 17,
      backgroundColor: isA ? const Color(0xFF2B6CB0) : const Color(0xFFB7791F),
      child: Text(
        turn.speaker.isEmpty ? '${index + 1}' : turn.speaker,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
    );
    return Row(
      mainAxisAlignment: isA ? MainAxisAlignment.start : MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: isA
          ? [avatar, const SizedBox(width: 8), bubble, const SizedBox(width: 36)]
          : [const SizedBox(width: 36), bubble, const SizedBox(width: 8), avatar],
    );
  }

  Widget _alternativesCard(DialogueTurn turn) {
    Color tone(String impression) {
      if (impression.contains('거리') || impression.contains('가벼')) {
        return SecondLanguageChrome.warnInk;
      }
      if (impression.contains('친근')) return const Color(0xFFB7791F);
      return _accent;
    }

    return Container(
      key: const ValueKey('sentence-alternatives-card'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paperCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accent.withValues(alpha: 0.45), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '다양한 대답과 인상 비교',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: _accent,
              fontSize: 14.5,
            ),
          ),
          const SizedBox(height: 6),
          for (final alt in turn.alternativeResponses)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
              decoration: BoxDecoration(
                color: SecondLanguageChrome.paper,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SecondLanguageChrome.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              alt.japanese,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: SecondLanguageChrome.ink,
                              ),
                            ),
                            if (alt.impression.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: tone(alt.impression).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  alt.impression,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: tone(alt.impression),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          alt.meaningKo,
                          style: const TextStyle(
                            fontSize: 13,
                            color: SecondLanguageChrome.inkSoft,
                          ),
                        ),
                        if (alt.impressionNote.isNotEmpty)
                          Text(
                            alt.impressionNote,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              color: SecondLanguageChrome.ink,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _audioButtons(alt.japanese),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------- Step 3 문형

  Widget _patternLeft() {
    final cards = widget.unit.conceptCards;
    final examples = _lesson.patternExamples.isNotEmpty
        ? _lesson.patternExamples
        : widget.unit.words;
    return ListView(
      children: [
        for (var i = 0; i < cards.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: SecondLanguageChrome.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SecondLanguageChrome.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: _accent,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cards[i].title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: SecondLanguageChrome.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cards[i].text.replaceFirst(RegExp(r'^호롱이:\s*'), ''),
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.45,
                          color: SecondLanguageChrome.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (_lesson.commonMistakes.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(2, 8, 2, 6),
            child: Text(
              '한국인이 자주 하는 실수 교정',
              key: ValueKey('sentence-mistakes-title'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: SecondLanguageChrome.warnInk,
              ),
            ),
          ),
          for (var i = 0; i < _lesson.commonMistakes.length; i++)
            _mistakeCard(_lesson.commonMistakes[i], i),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 6, 2, 6),
          child: Text(
            '대표 예문',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: _accent,
            ),
          ),
        ),
        for (final ex in examples) _exampleRow(ex),
      ],
    );
  }

  Widget _exampleRow(LanguageExampleWord ex) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
    decoration: BoxDecoration(
      color: const Color(0xFFF3F8F7),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: SecondLanguageChrome.line),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ex.word,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: SecondLanguageChrome.ink,
                ),
              ),
              Text(
                '${ex.reading}   ·   ${ex.meaningKo}',
                style: const TextStyle(
                  fontSize: 13,
                  color: SecondLanguageChrome.inkSoft,
                ),
              ),
            ],
          ),
        ),
        _audioButtons(ex.word),
      ],
    ),
  );

  Widget _mistakeCard(CommonMistake m, int index) {
    Widget side({
      required String label,
      required String text,
      required String note,
      required Color color,
      required Color bg,
    }) => Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: SecondLanguageChrome.ink,
            ),
          ),
          if (note.isNotEmpty)
            Text(
              note,
              style: const TextStyle(
                fontSize: 12.5,
                color: SecondLanguageChrome.inkSoft,
              ),
            ),
        ],
      ),
    );

    final wrong = side(
      label: '❌ 흔한 실수',
      text: m.wrong,
      note: m.wrongNote,
      color: SecondLanguageChrome.warnInk,
      bg: SecondLanguageChrome.warnBg,
    );
    final natural = side(
      label: '⭕ 자연스러운 표현',
      text: m.natural,
      note: m.naturalNote,
      color: SecondLanguageChrome.doneInk,
      bg: SecondLanguageChrome.doneBg,
    );
    return Container(
      key: ValueKey('sentence-mistake-$index'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paperCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SecondLanguageChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (m.title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${index + 1}. ${m.title}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: SecondLanguageChrome.ink,
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, c) => c.maxWidth < 420
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [wrong, const SizedBox(height: 6), natural],
                  )
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: wrong),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Center(
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: SecondLanguageChrome.inkSoft,
                            ),
                          ),
                        ),
                        Expanded(child: natural),
                      ],
                    ),
                  ),
          ),
          if (m.explanation.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                m.explanation,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: SecondLanguageChrome.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------- Step 1 핵심 단어

  Widget _wordLeft() {
    final words = _vocab;
    if (words.isEmpty) return _emptyNote('이 단원의 핵심 단어는 준비 중이에요.');
    final idx = _wordIndex.clamp(0, words.length - 1);
    final w = words[idx];
    final strokes = _wordInk[idx] ?? const <List<Offset>>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: words.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              final selected = i == idx;
              final written = (_wordInk[i] ?? const []).isNotEmpty;
              return ChoiceChip(
                key: ValueKey('sentence-word-chip-$i'),
                selected: selected,
                onSelected: (_) => _goWord(i),
                avatar: written && !selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: SecondLanguageChrome.doneInk,
                      )
                    : null,
                label: Text('${i + 1}  ${words[i].word}'),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : SecondLanguageChrome.ink,
                  fontWeight: FontWeight.w800,
                ),
                selectedColor: _accent,
                backgroundColor: written
                    ? SecondLanguageChrome.doneBg
                    : SecondLanguageChrome.paperDeep,
                showCheckmark: false,
                side: BorderSide(
                  color: selected ? _accent : SecondLanguageChrome.line,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8F7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SecondLanguageChrome.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (w.reading.isNotEmpty && w.reading != w.word)
                      Text(
                        w.reading,
                        style: const TextStyle(
                          fontSize: 13,
                          color: SecondLanguageChrome.inkSoft,
                        ),
                      ),
                    Text(
                      w.word,
                      key: const ValueKey('sentence-word-current'),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: SecondLanguageChrome.ink,
                      ),
                    ),
                    Text(
                      '${w.meaningKo}${w.romaji.isEmpty ? '' : '   [${w.romaji}]'}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _accent,
                      ),
                    ),
                  ],
                ),
              ),
              _audioButtons(w.word, keyPrefix: 'sentence-word-$idx'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _WordWritingPad(
            key: ValueKey('sentence-word-pad-$idx'),
            guide: w.word,
            strokes: strokes,
            showGuide: _showWordGuide,
            accentColor: _accent,
            onChanged: (next) => setState(() => _wordInk[idx] = next),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('sentence-word-guide-toggle'),
              style: SecondLanguageChrome.outlinedButtonStyle(),
              onPressed: () => setState(() => _showWordGuide = !_showWordGuide),
              icon: Icon(
                _showWordGuide
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
              ),
              label: Text(_showWordGuide ? '흐린 글자 숨기기' : '흐린 글자 보기'),
            ),
            OutlinedButton.icon(
              key: const ValueKey('sentence-word-undo'),
              style: SecondLanguageChrome.outlinedButtonStyle(),
              onPressed: strokes.isEmpty
                  ? null
                  : () => setState(
                      () => _wordInk[idx] = strokes.sublist(
                        0,
                        strokes.length - 1,
                      ),
                    ),
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('한 획 지우기'),
            ),
            OutlinedButton.icon(
              key: const ValueKey('sentence-word-clear'),
              style: SecondLanguageChrome.outlinedButtonStyle(),
              onPressed: strokes.isEmpty
                  ? null
                  : () => setState(() => _wordInk[idx] = <List<Offset>>[]),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('지우기'),
            ),
            Text(
              '단어 ${idx + 1} / ${words.length}',
              style: const TextStyle(
                color: SecondLanguageChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kanjiCard(_KanjiLink link) {
    final e = link.entry;
    return Material(
      color: const Color(0xFFFBF3E6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('sentence-kanji-${e.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openKanji(link),
        child: Container(
          width: 190,
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD8BE9A)),
          ),
          child: Row(
            children: [
              Text(
                e.char,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: SecondLanguageChrome.ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.koreanHunEum,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: SecondLanguageChrome.ink,
                      ),
                    ),
                    Text(
                      link.ref.note.isNotEmpty
                          ? link.ref.note
                          : '음독 ${e.onyomi.join("·")}  훈독 ${e.kunyomi.join("·")}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SecondLanguageChrome.inkSoft,
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(
                          Icons.draw_rounded,
                          size: 14,
                          color: Color(0xFF8B4513),
                        ),
                        SizedBox(width: 3),
                        Text(
                          '따라쓰기',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF8B4513),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------- Step 4 문장 조합

  SentenceBuildItem? get _currentBuild =>
      _builds.isEmpty ? null : _builds[_buildIndex.clamp(0, _builds.length - 1)];

  Future<void> _checkBuild() async {
    if (_buildCorrect == true) return;
    final item = _currentBuild;
    if (item == null) return;
    final made = [for (final i in _picked) item.tokens[i]];
    final ok =
        made.length == item.answer.length &&
        List.generate(made.length, (i) => made[i] == item.answer[i]).every((x) => x);
    setState(() {
      _buildCorrect = ok;
      if (ok) _solvedBuilds.add(_buildIndex);
    });
    if (ok) {
      final index = _buildIndex;
      final sound = playJapaneseCorrectSound(context, beforePlay: _tts.stop);
      _answerSound = sound;
      await sound;
      if (mounted && _step == 3 && _buildIndex == index &&
          _buildCorrect == true) {
        await _speak(item.sentence);
      }
    }
  }

  Widget _buildLeftPane() {
    final item = _currentBuild;
    if (item == null) return _emptyNote('이 단원의 문장 조합 문제는 준비 중이에요.');
    final solved = _buildCorrect == true;
    return ListView(
      children: [
        Row(
          children: [
            Text(
              '문장 조합 ${_buildIndex + 1} / ${_builds.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: _accent,
              ),
            ),
            const Spacer(),
            Text(
              '맞힌 문장 ${_solvedBuilds.length} / ${_builds.length}',
              style: const TextStyle(
                color: SecondLanguageChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          item.promptKo,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: SecondLanguageChrome.ink,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          key: const ValueKey('sentence-build-answer'),
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: solved
                ? SecondLanguageChrome.doneBg
                : SecondLanguageChrome.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _buildCorrect == false
                  ? SecondLanguageChrome.warnInk
                  : solved
                  ? SecondLanguageChrome.doneInk
                  : SecondLanguageChrome.line,
              width: 1.4,
            ),
          ),
          child: _picked.isEmpty
              ? const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '아래 카드를 순서대로 눌러 문장을 만들어요.',
                    style: TextStyle(color: SecondLanguageChrome.inkSoft),
                  ),
                )
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var k = 0; k < _picked.length; k++)
                      _tokenChip(
                        key: ValueKey('sentence-build-picked-$k'),
                        label: item.tokens[_picked[k]],
                        filled: true,
                        onTap: solved
                            ? null
                            : () => setState(() {
                                _picked.removeAt(k);
                                _buildCorrect = null;
                              }),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < item.tokens.length; i++)
              if (!_picked.contains(i))
                _tokenChip(
                  key: ValueKey('sentence-build-token-$i'),
                  label: item.tokens[i],
                  filled: false,
                  onTap: solved
                      ? null
                      : () => setState(() {
                          _picked.add(i);
                          _buildCorrect = null;
                        }),
                ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('sentence-build-hint'),
              style: SecondLanguageChrome.outlinedButtonStyle(),
              onPressed: () => setState(() => _hintShown = true),
              icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
              label: const Text('힌트'),
            ),
            OutlinedButton.icon(
              key: const ValueKey('sentence-build-reset'),
              style: SecondLanguageChrome.outlinedButtonStyle(),
              onPressed: _picked.isEmpty
                  ? null
                  : () => setState(() {
                      _picked.clear();
                      _buildCorrect = null;
                    }),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('다시 놓기'),
            ),
            if (!solved)
              FilledButton.icon(
                key: const ValueKey('sentence-build-check'),
                style: SecondLanguageChrome.filledButtonStyle(
                  background: _accent,
                ),
                onPressed: _picked.isEmpty ? null : _checkBuild,
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('확인'),
              ),
            if (solved)
              FilledButton.icon(
                key: const ValueKey('sentence-build-next'),
                style: SecondLanguageChrome.filledButtonStyle(
                  background: _accent,
                ),
                onPressed: () => setState(() {
                  _buildIndex = (_buildIndex + 1) % _builds.length;
                  _picked.clear();
                  _buildCorrect = null;
                  _hintShown = false;
                }),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(
                  _buildIndex + 1 < _builds.length ? '다음 문장' : '처음 문장으로',
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tokenChip({
    Key? key,
    required String label,
    required bool filled,
    required VoidCallback? onTap,
  }) {
    return Material(
      key: key,
      color: filled ? _accent : SecondLanguageChrome.paperCard,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: filled ? _accent : SecondLanguageChrome.seal,
              width: 1.3,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: filled ? Colors.white : SecondLanguageChrome.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackBubble() {
    final item = _currentBuild;
    if (item == null) return const SizedBox.shrink();
    String? text;
    String title = '호롱 · 문장 조합';
    if (_buildCorrect == true) {
      title = '호롱 · 정답!';
      text =
          '「${item.answer.join(' ')}」 완성! ${item.meaningKo} ${item.explanation}';
    } else if (_buildCorrect == false) {
      title = '호롱 · 다시 볼까요?';
      text = '아직 순서가 맞지 않아요. ${item.hint}';
    } else if (_hintShown) {
      title = '호롱 · 힌트';
      text = item.hint;
    }
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HorongSpeechBubble(
        title: title,
        accentColor: _accent,
        showAvatar: false,
        child: Text(text, key: const ValueKey('sentence-build-feedback')),
      ),
    );
  }

  // ---------------------------------------------------- Step 5 확인 퀴즈

  void _tapQuizChoice(int index) {
    if (_quizSubmitted >= 0) return;
    setState(() {
      if (_quizPending != index) {
        _quizPending = index;
        return;
      }
      _quizSubmitted = index;
      final item = _quiz[_quizIndex];
      if (index == item.correctIndex) {
        _quizCorrect++;
      } else {
        _quizWrong.add(item);
      }
    });
    if (_quizSubmitted == index && index == _quiz[_quizIndex].correctIndex) {
      _answerSound = playJapaneseCorrectSound(context, beforePlay: _tts.stop);
    }
  }

  void _nextQuiz() {
    if (_quizIndex + 1 < _quiz.length) {
      setState(() {
        _quizIndex++;
        _quizPending = -1;
        _quizSubmitted = -1;
      });
      return;
    }
    SecondLanguageProgress.recordFromContext(
      context,
      unitId: widget.unit.id,
      part: SecondLanguageProgress.partQuiz,
      correct: _quizCorrect,
      total: _quiz.length,
    );
    setState(() => _quizFinished = true);
  }

  Widget _quizLeft() {
    if (_quiz.isEmpty) return _emptyNote('이 단원의 확인 퀴즈는 준비 중이에요.');
    if (_quizFinished) {
      final score = (_quizCorrect * 100 / _quiz.length).round();
      return ListView(
        children: [
          Text(
            '확인 퀴즈 완료! $score점 ($_quizCorrect / ${_quiz.length})',
            key: const ValueKey('sentence-quiz-result'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: SecondLanguageChrome.ink,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                style: SecondLanguageChrome.outlinedButtonStyle(),
                onPressed: () => setState(() {
                  _quizIndex = 0;
                  _quizPending = -1;
                  _quizSubmitted = -1;
                  _quizCorrect = 0;
                  _quizFinished = false;
                  _quizWrong.clear();
                }),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('다시 풀기'),
              ),
              FilledButton.icon(
                key: const ValueKey('sentence-quiz-finish'),
                style: SecondLanguageChrome.filledButtonStyle(
                  background: _accent,
                ),
                onPressed: _completeStudy,
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('학습 완료'),
              ),
            ],
          ),
        ],
      );
    }
    final item = _quiz[_quizIndex];
    final submitted = _quizSubmitted >= 0;
    return ListView(
      children: [
        Row(
          children: [
            Text(
              '문제 ${_quizIndex + 1} / ${_quiz.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: _accent,
              ),
            ),
            const SizedBox(width: 8),
            if (item.badge != null)
              Flexible(
                child: Text(
                  item.badge!,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SecondLanguageChrome.inkSoft,
                    fontSize: 12.5,
                  ),
                ),
              ),
            const Spacer(),
            TextButton(
              onPressed: _openFullQuiz,
              style: SecondLanguageChrome.textButtonStyle(color: _accent),
              child: const Text('전체 화면 퀴즈'),
            ),
          ],
        ),
        if (item.isListening)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F1FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.headphones_rounded, color: Color(0xFF2B6CB0)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '듣기 문제 · 소리를 듣고 알맞은 답을 골라요.',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: SecondLanguageChrome.ink,
                    ),
                  ),
                ),
                _audioButtons(
                  item.ttsText ?? '',
                  keyPrefix: 'sentence-quiz-listen',
                ),
              ],
            ),
          ),
        Text(
          item.prompt,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: SecondLanguageChrome.ink,
            height: 1.4,
          ),
        ),
        if (item.subPrompt != null && item.subPrompt!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              item.subPrompt!,
              style: const TextStyle(
                fontSize: 16,
                color: SecondLanguageChrome.ink,
              ),
            ),
          ),
        if (!item.isListening && item.ttsText != null)
          Align(
            alignment: Alignment.centerLeft,
            child: _audioButtons(item.ttsText!),
          ),
        const SizedBox(height: 10),
        for (var i = 0; i < item.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: _choiceTile(item, i, submitted),
          ),
        if (!submitted)
          const Text(
            '보기를 한 번 누르면 선택, 같은 보기를 한 번 더 누르면 채점해요.',
            style: TextStyle(
              fontSize: 12.5,
              color: SecondLanguageChrome.inkSoft,
            ),
          ),
        if (submitted) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _quizSubmitted == item.correctIndex
                  ? SecondLanguageChrome.doneBg
                  : SecondLanguageChrome.warnBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${_quizSubmitted == item.correctIndex ? '정답이에요! ' : '아쉬워요. 정답은 「${item.choices[item.correctIndex]}」예요. '}'
              '${item.isListening && item.ttsText != null ? '들은 문장: ${item.ttsText} ' : ''}'
              '${item.explanation}',
              key: const ValueKey('sentence-quiz-explanation'),
              style: const TextStyle(
                color: SecondLanguageChrome.ink,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              key: const ValueKey('sentence-quiz-next'),
              style: SecondLanguageChrome.filledButtonStyle(background: _accent),
              onPressed: _nextQuiz,
              child: Text(_quizIndex + 1 < _quiz.length ? '다음 문제' : '결과 보기'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _choiceTile(ReadingQuizItem item, int i, bool submitted) {
    final pending = !submitted && _quizPending == i;
    Color bg = SecondLanguageChrome.paperCard;
    Color border = SecondLanguageChrome.line;
    if (submitted) {
      if (i == item.correctIndex) {
        bg = SecondLanguageChrome.doneBg;
        border = SecondLanguageChrome.doneInk;
      } else if (i == _quizSubmitted) {
        bg = SecondLanguageChrome.warnBg;
        border = SecondLanguageChrome.warnInk;
      }
    } else if (pending) {
      bg = const Color(0xFFD7EBE7);
      border = _accent;
    }
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: ValueKey('sentence-quiz-choice-$i'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => _tapQuizChoice(i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: pending ? 2 : 1.2),
          ),
          child: Row(
            children: [
              Text(
                ['①', '②', '③', '④'][i.clamp(0, 3)],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: SecondLanguageChrome.ink,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.choices[i],
                  style: const TextStyle(
                    fontSize: 16,
                    color: SecondLanguageChrome.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quizFeedbackBubble() {
    if (_quiz.isEmpty || _quizFinished || _quizSubmitted < 0) {
      return const SizedBox.shrink();
    }
    final item = _quiz[_quizIndex];
    final ok = _quizSubmitted == item.correctIndex;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HorongSpeechBubble(
        title: ok ? '호롱 · 잘했어요!' : '호롱 · 같이 다시 봐요',
        accentColor: _accent,
        showAvatar: false,
        child: Text(item.explanation),
      ),
    );
  }
}

/// Step 1 핵심 단어용 자유 필기 패드.
///
/// 흐린 단어 글자(가이드) 위에 손가락·펜으로 따라 쓰고, 가이드를 숨긴 뒤
/// 다시 써 볼 수 있다. 획 목록은 부모가 단어별로 보관한다.
class _WordWritingPad extends StatefulWidget {
  const _WordWritingPad({
    super.key,
    required this.guide,
    required this.strokes,
    required this.showGuide,
    required this.accentColor,
    required this.onChanged,
  });

  final String guide;
  final List<List<Offset>> strokes;
  final bool showGuide;
  final Color accentColor;
  final ValueChanged<List<List<Offset>>> onChanged;

  @override
  State<_WordWritingPad> createState() => _WordWritingPadState();
}

class _WordWritingPadState extends State<_WordWritingPad> {
  List<Offset>? _current;

  void _start(Offset p) => setState(() => _current = [p]);

  void _update(Offset p) {
    final current = _current;
    if (current == null) return;
    setState(() => current.add(p));
  }

  void _end() {
    final current = _current;
    if (current == null) return;
    _current = null;
    if (current.length < 2) {
      setState(() {});
      return;
    }
    widget.onChanged([...widget.strokes, current]);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SecondLanguageChrome.line, width: 1.3),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, c) {
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => _start(e.localPosition),
            onPointerMove: (e) => _update(e.localPosition),
            onPointerUp: (_) => _end(),
            onPointerCancel: (_) => _end(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.showGuide)
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          widget.guide,
                          key: const ValueKey('sentence-word-guide-text'),
                          style: TextStyle(
                            fontSize: (c.maxHeight * 0.55).clamp(40.0, 120.0),
                            fontWeight: FontWeight.w700,
                            color: SecondLanguageChrome.ink.withValues(
                              alpha: 0.16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                CustomPaint(
                  painter: _WordInkPainter(
                    strokes: widget.strokes,
                    current: _current,
                    color: widget.accentColor,
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 8,
                  child: Text(
                    widget.showGuide ? '흐린 글자를 따라 써 보세요' : '보지 않고 써 보세요',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: SecondLanguageChrome.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WordInkPainter extends CustomPainter {
  const _WordInkPainter({
    required this.strokes,
    required this.current,
    required this.color,
  });

  final List<List<Offset>> strokes;
  final List<Offset>? current;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in [...strokes, ?current,]) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WordInkPainter oldDelegate) => true;
}
