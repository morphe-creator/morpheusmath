import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_choice_order.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_elementary_progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_study_theme.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_editor_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_screen.dart';

class KoreanElementaryTopicScreen extends ConsumerStatefulWidget {
  const KoreanElementaryTopicScreen({
    super.key,
    required this.topic,
    this.showPractice = false,
    this.titleText,
    this.conceptPages,
    this.interactiveCards,
    this.commonMistakes,
    this.conceptQuestions,
    this.practiceQuestions,
    this.subtitleText,
    this.showPracticeTab = true,
    this.spacious = false,
    this.wrongAgeId,
    this.wrongSource = KoreanHangulWrongSource.concept,
    this.situationLevel,
    this.showAdvancedSpeech = false,
    this.onFinished,
  });

  /// 한글학습소 단계에서 열 때 쓴다. 개념 흐름이나 연습 흐름을 끝까지 마치면
  /// 그 흐름의 문제를 처음에 맞힌 수와 전체 문항 수를 알려 준다.
  /// 이때는 이전에 멈춘 자리를 불러오지 않고 처음부터 시작한다.
  final void Function(int correct, int total)? onFinished;

  final KoreanElementaryTopic topic;
  final bool showPractice;

  /// 레벨별 개념에서 앱 바 제목을 바꿀 때 쓴다. 없으면 주제 제목이다.
  final String? titleText;

  /// null이면 주제 원본의 페이지, 카드, 기억, 문제를 그대로 쓴다.
  final List<KoreanElementaryConceptPage>? conceptPages;
  final List<KoreanJamoAssemblyCard>? interactiveCards;
  final List<String>? commonMistakes;
  final List<KoreanConceptQuestionA>? conceptQuestions;
  final List<KoreanElementaryPracticeQuestion>? practiceQuestions;
  final String? subtitleText;

  /// 레벨별 짧은 개념은 연습 탭 없이 페이지만 보여 준다.
  final bool showPracticeTab;

  /// 들어올 때 개념·연습을 이미 고른 화면은 내용 창을 크게 둔다.
  final bool spacious;

  /// 한글 놀이 레벨 식별자. 기존 저장 키와의 호환을 위해 필드명은 유지한다.
  final String? wrongAgeId;
  final String wrongSource;

  /// 상황에 맞는 말에서 말해 보기를 열 때 쓴다.
  final KoreanHangulLearningLevel? situationLevel;

  /// 3단계 상황 학습에서 개념·연습 탭과 별도로 심화 듣기 문제를 연다.
  final bool showAdvancedSpeech;

  @override
  ConsumerState<KoreanElementaryTopicScreen> createState() =>
      _KoreanElementaryTopicScreenState();
}

class _KoreanElementaryTopicScreenState
    extends ConsumerState<KoreanElementaryTopicScreen> {
  final Map<String, int> _selected = {};
  final Set<String> _revealed = {};
  final Set<String> _noted = {};

  /// 문항별로 처음 확인했을 때 맞혔는지.
  final Map<String, bool> _firstCorrect = {};

  /// 문항별 보기 배치. 이 화면(한 번의 학습)에서는 그대로이고, 다시 들어오면 새로 섞는다.
  final Map<String, List<int>> _choiceOrders = {};
  final _random = Random();
  var _showPractice = false;
  var _conceptStep = 0;
  var _practiceStep = 0;
  var _conceptCompleted = false;
  var _practiceCompleted = false;
  late final Future<KoreanElementaryProgressRepository> _progressRepository;

  @override
  void initState() {
    super.initState();
    _showPractice = widget.showPractice;
    _progressRepository = SharedPreferences.getInstance().then(
      (prefs) => KoreanElementaryProgressRepository(prefs),
    );
    if (widget.onFinished == null) _restoreProgress();
  }

  void _reportFinished(Iterable<String> questionIds) {
    final onFinished = widget.onFinished;
    if (onFinished == null) return;
    final ids = questionIds.toList();
    final correct = ids.where((id) => _firstCorrect[id] == true).length;
    onFinished(correct, ids.length);
  }

  Future<void> _restoreProgress() async {
    final ageId = widget.wrongAgeId;
    if (ageId == null) return;
    final repository = await _progressRepository;
    final progress = repository.read(ageId: ageId, topicId: widget.topic.id);
    if (!mounted) return;
    setState(() {
      _conceptStep = progress.conceptStep;
      _practiceStep = progress.practiceStep;
      _conceptCompleted = progress.conceptCompleted;
      _practiceCompleted = progress.practiceCompleted;
    });
  }

  Future<void> _saveProgress() async {
    final ageId = widget.wrongAgeId;
    if (ageId == null) return;
    final repository = await _progressRepository;
    await repository.save(
      ageId: ageId,
      topicId: widget.topic.id,
      progress: KoreanElementaryTopicProgress(
        conceptStep: _conceptStep,
        practiceStep: _practiceStep,
        conceptCompleted: _conceptCompleted,
        practiceCompleted: _practiceCompleted,
      ),
    );
  }

  Future<void> _speakKorean(String text) async {
    await ref
        .read(wordTtsServiceProvider)
        .speakKorean(text, rate: ref.read(hangulSpeechRateProvider));
  }

  List<int> _choiceOrder(
    String questionId,
    String question,
    List<String> choices,
  ) {
    return _choiceOrders.putIfAbsent(questionId, () {
      final order = List<int>.generate(choices.length, (index) => index);
      final keep =
          KoreanGrammarChoiceOrder.lockReason(questionId, question, choices) !=
          null;
      if (!keep) order.shuffle(_random);
      return order;
    });
  }

  List<String> _orderedChoices(
    String questionId,
    String question,
    List<String> choices,
  ) {
    final order = _choiceOrder(questionId, question, choices);
    return [for (final index in order) choices[index]];
  }

  int _orderedCorrectIndex(
    String questionId,
    String question,
    List<String> choices,
    int correctIndex,
  ) {
    return _choiceOrder(questionId, question, choices).indexOf(correctIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: elementaryLightStudyTheme(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4FBFF),
        appBar: AppBar(
          title: Text(widget.titleText ?? widget.topic.title),
          backgroundColor: const Color(0xFFEAF8FF),
          foregroundColor: const Color(0xFF12345B),
          actions: [
            if (widget.showAdvancedSpeech)
              IconButton(
                key: const Key('speech-advanced-open'),
                tooltip: '심화 상황',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KoreanSituationSpeechScreen(
                        level:
                            widget.situationLevel ??
                            KoreanHangulLearningLevel.grade2,
                        wrongAgeId: widget.wrongAgeId,
                        advanced: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome_rounded),
                color: const Color(0xFF12345B),
              ),
            if (widget.situationLevel != null)
              TextButton.icon(
                key: const Key('speech-practice-open'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KoreanSituationSpeechEditorScreen(
                        level: widget.situationLevel!,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.mic_none_rounded, size: 19),
                label: const Text('부모님 녹음'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF12345B),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: widget.spacious
                ? const EdgeInsets.fromLTRB(8, 6, 8, 8)
                : const EdgeInsets.fromLTRB(14, 14, 14, 18),
            child: Column(
              children: [
                if (!widget.spacious) ...[
                  _TopicHeader(
                    topic: widget.topic,
                    subtitle: widget.subtitleText,
                  ),
                  const SizedBox(height: 14),
                ],
                if (widget.showPracticeTab) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _ModeButton(
                          label: '개념 학습',
                          selected: !_showPractice,
                          onTap: () => setState(() => _showPractice = false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ModeButton(
                          label: '연습문제',
                          selected: _showPractice,
                          onTap: () => setState(() => _showPractice = true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                Expanded(
                  child: _showPractice
                      ? _buildPracticeFlow()
                      : _buildConceptFlow(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConceptFlow() {
    final conceptQuestions =
        widget.conceptQuestions ??
        KoreanElementaryGrammar.questionsForTopic(widget.topic.id);
    final mistakes = widget.commonMistakes ?? widget.topic.commonMistakes;
    final pages = widget.conceptPages ?? widget.topic.conceptPages;
    final cards = widget.interactiveCards ?? widget.topic.interactiveCards;
    final hasMemory = mistakes.isNotEmpty;
    final storyCount = pages.length;
    final hasInteractive = cards.isNotEmpty;
    final interactiveIndex = storyCount;
    final memoryIndex = storyCount + (hasInteractive ? 1 : 0);
    final quizStart = memoryIndex + (hasMemory ? 1 : 0);
    final total = quizStart + conceptQuestions.length;
    final safeStep = _conceptStep.clamp(0, total - 1);
    final onQuiz = safeStep >= quizStart;

    Widget content;
    String label;
    if (safeStep < storyCount) {
      label = widget.wrongAgeId == 'preschool' ? '글자 놀이' : '개념 정리';
      content = _fillContent(
        _ConceptCard(
          page: pages[safeStep],
          onSpeak: _speakKorean,
          sectionLabel: _conceptSectionLabel(safeStep, storyCount),
          quickCheck: widget.wrongAgeId != 'preschool' && safeStep % 2 == 1,
          spacious: widget.spacious,
        ),
      );
    } else if (hasMemory && safeStep == memoryIndex) {
      label = '핵심 기억';
      content = _fillContent(
        _MistakeCard(items: mistakes, spacious: widget.spacious),
      );
    } else if (hasInteractive && safeStep == interactiveIndex) {
      label = widget.wrongAgeId == 'preschool' ? '글자 만들기 놀이' : '자음·모음 만들어 보기';
      content = _JamoAssemblyLab(cards: cards, onSpeak: _speakKorean);
    } else {
      final question = conceptQuestions[safeStep - quizStart];
      final choices = _orderedChoices(
        question.id,
        question.question,
        question.choices,
      );
      final correctIndex = _orderedCorrectIndex(
        question.id,
        question.question,
        question.choices,
        question.correctIndex,
      );
      label = '개념문제 A ${safeStep - quizStart + 1}/${conceptQuestions.length}';
      content = _fillContent(
        _QuestionCard(
          id: question.id,
          question: question.question,
          choices: choices,
          correctIndex: correctIndex,
          explanation: question.explanation,
          selected: _selected[question.id],
          revealed: _revealed.contains(question.id),
          spacious: widget.spacious,
          secondTapConfirms: true,
          onSelect: (index) => setState(() => _selected[question.id] = index),
          onReveal: () => _revealQuestion(
            id: question.id,
            prompt: question.question,
            choices: question.choices,
            correctIndex: question.correctIndex,
            shownCorrectIndex: correctIndex,
            explanation: question.explanation,
          ),
        ),
      );
    }

    return _ProgressFrame(
      label: label,
      progress: '${safeStep + 1}/$total',
      spacious: widget.spacious,
      content: content,
      canGoBack: safeStep > 0,
      onBack: () => setState(() => _conceptStep = safeStep - 1),
      onNext: () {
        if (onQuiz &&
            !_revealed.contains(conceptQuestions[safeStep - quizStart].id)) {
          return;
        }
        if (safeStep == total - 1) {
          setState(() => _conceptCompleted = true);
          unawaited(_saveProgress());
          _reportFinished(conceptQuestions.map((question) => question.id));
          Navigator.of(context).pop();
          return;
        }
        setState(() => _conceptStep = safeStep + 1);
        unawaited(_saveProgress());
      },
      nextLabel: safeStep == total - 1 ? '학습완료' : '다음',
      completed: _conceptCompleted,
    );
  }

  /// [choices]·[correctIndex]는 원고 순서(틀린문제 저장용 원래 보기),
  /// [shownCorrectIndex]는 이번에 섞여 보인 자리(채점용)다.
  void _revealQuestion({
    required String id,
    required String prompt,
    required List<String> choices,
    required int correctIndex,
    required int shownCorrectIndex,
    required String explanation,
  }) {
    final already = _revealed.contains(id);
    final selected = _selected[id];
    if (!already) {
      final correct = selected != null && selected == shownCorrectIndex;
      _firstCorrect[id] = correct;
      if (selected != null) playQuizAnswerSoundFromContext(context, correct);
    }
    setState(() => _revealed.add(id));
    final ageId = widget.wrongAgeId;
    if (already ||
        ageId == null ||
        selected == null ||
        selected == shownCorrectIndex) {
      return;
    }
    if (!_noted.add(id)) return;
    unawaited(
      KoreanHangulWrongNote.remember(
        ageId: ageId,
        source: widget.wrongSource,
        questionId: id,
        prompt: prompt,
        choices: choices,
        correctIndex: correctIndex,
        explanation: explanation,
      ),
    );
  }

  Widget _buildPracticeFlow() {
    final questions =
        widget.practiceQuestions ??
        KoreanElementaryGrammar.practiceForTopic(widget.topic.id);
    if (questions.isEmpty) {
      return const Center(
        child: Text(
          '연습문제가 아직 준비되지 않았어요.',
          style: TextStyle(color: Color(0xFF52708C)),
        ),
      );
    }
    final safeStep = _practiceStep.clamp(0, questions.length - 1);
    final question = questions[safeStep];
    final choices = _orderedChoices(
      question.id,
      question.question,
      question.choices,
    );
    final correctIndex = _orderedCorrectIndex(
      question.id,
      question.question,
      question.choices,
      question.correctIndex,
    );
    final isRevealed = _revealed.contains(question.id);
    return _ProgressFrame(
      label: '연습문제',
      progress: '${safeStep + 1}/${questions.length}',
      content: _fillContent(
        _QuestionCard(
          id: question.id,
          question: question.question,
          choices: choices,
          correctIndex: correctIndex,
          explanation: question.explanation,
          selected: _selected[question.id],
          revealed: isRevealed,
          spacious: widget.spacious,
          onSelect: (index) => setState(() => _selected[question.id] = index),
          onReveal: () => _revealQuestion(
            id: question.id,
            prompt: question.question,
            choices: question.choices,
            correctIndex: question.correctIndex,
            shownCorrectIndex: correctIndex,
            explanation: question.explanation,
          ),
        ),
      ),
      canGoBack: safeStep > 0,
      onBack: () => setState(() => _practiceStep = safeStep - 1),
      onNext: () {
        if (!isRevealed) return;
        if (safeStep == questions.length - 1) {
          setState(() => _practiceCompleted = true);
          unawaited(_saveProgress());
          _reportFinished(questions.map((question) => question.id));
          Navigator.of(context).pop();
          return;
        }
        setState(() => _practiceStep = safeStep + 1);
        unawaited(_saveProgress());
      },
      nextLabel: safeStep == questions.length - 1 ? '학습완료' : '다음',
      completed: _practiceCompleted,
      spacious: widget.spacious,
    );
  }

  Widget _fillContent(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        final minHeight = maxHeight.isFinite
            ? (maxHeight - 8).clamp(0.0, maxHeight)
            : 0.0;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: child,
          ),
        );
      },
    );
  }

  String _conceptSectionLabel(int step, int pageCount) {
    if (pageCount <= 1) return '오늘의 한 걸음';
    final first = (pageCount / 3).ceil();
    final second = (pageCount * 2 / 3).ceil();
    if (step < first) return '첫걸음';
    if (step < second) return '읽어 보기';
    return '도전해 보기';
  }
}

class _JamoAssemblyLab extends StatefulWidget {
  const _JamoAssemblyLab({required this.cards, required this.onSpeak});

  final List<KoreanJamoAssemblyCard> cards;
  final Future<void> Function(String text) onSpeak;

  @override
  State<_JamoAssemblyLab> createState() => _JamoAssemblyLabState();
}

class _JamoAssemblyLabState extends State<_JamoAssemblyLab> {
  static const consonants = [
    'ㄱ',
    'ㄴ',
    'ㄷ',
    'ㄹ',
    'ㅁ',
    'ㅂ',
    'ㅅ',
    'ㅇ',
    'ㅈ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
  ];
  static const vowels = ['ㅏ', 'ㅑ', 'ㅓ', 'ㅕ', 'ㅗ', 'ㅛ', 'ㅜ', 'ㅠ', 'ㅡ', 'ㅣ'];
  static const jamoNames = {
    'ㄱ': '기역',
    'ㄴ': '니은',
    'ㄷ': '디귿',
    'ㄹ': '리을',
    'ㅁ': '미음',
    'ㅂ': '비읍',
    'ㅅ': '시옷',
    'ㅇ': '이응',
    'ㅈ': '지읒',
    'ㅊ': '치읓',
    'ㅋ': '키읔',
    'ㅌ': '티읕',
    'ㅍ': '피읖',
    'ㅎ': '히읗',
    'ㅏ': '아',
    'ㅑ': '야',
    'ㅓ': '어',
    'ㅕ': '여',
    'ㅗ': '오',
    'ㅛ': '요',
    'ㅜ': '우',
    'ㅠ': '유',
    'ㅡ': '으',
    'ㅣ': '이',
  };

  var _cardIndex = 0;
  int? _selectedPart;
  var _jamoTab = 0;
  var _resultPulse = false;

  KoreanJamoAssemblyCard get _card => widget.cards[_cardIndex];

  void _selectPart(int index) {
    setState(() => _selectedPart = index);
    unawaited(widget.onSpeak(_card.partNames[index]));
  }

  void _speakResult() {
    setState(() {
      _selectedPart = null;
      _resultPulse = true;
    });
    unawaited(widget.onSpeak(_card.result));
    Future<void>.delayed(const Duration(milliseconds: 520), () {
      if (mounted) setState(() => _resultPulse = false);
    });
  }

  void _nextCard() {
    setState(() {
      _cardIndex = (_cardIndex + 1) % widget.cards.length;
      _selectedPart = null;
    });
  }

  Widget _jamoTile(String jamo, {bool selected = false}) {
    return InkWell(
      onTap: () => unawaited(widget.onSpeak(jamoNames[jamo] ?? jamo)),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF0B8) : const Color(0xFFF7FCFF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFFE0A51B) : const Color(0xFFC8E6F7),
          ),
        ),
        child: Text(
          jamo,
          style: const TextStyle(
            color: Color(0xFF173D67),
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _jamoList(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.lightBlueAccent,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final item in items) _jamoTile(item)],
        ),
      ],
    );
  }

  Widget _palette() {
    return SingleChildScrollView(
      key: const Key('jamo-palette-scroll'),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '탭을 골라 글자를 누르면 소리를 들을 수 있어.',
            style: TextStyle(color: Color(0xFF294966), height: 1.45),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ModeButton(
                  label: '자음',
                  selected: _jamoTab == 0,
                  onTap: () => setState(() => _jamoTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ModeButton(
                  label: '모음',
                  selected: _jamoTab == 1,
                  onTap: () => setState(() => _jamoTab = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _jamoList(
            _jamoTab == 0 ? '자음 목록' : '모음 목록',
            _jamoTab == 0 ? consonants : vowels,
          ),
        ],
      ),
    );
  }

  Widget _assemblyCard(KoreanJamoAssemblyCard card) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '문자카드',
          style: TextStyle(
            color: Color(0xFF287BC1),
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 7,
          children: [
            for (var i = 0; i < card.parts.length; i++) ...[
              InkWell(
                onTap: () => _selectPart(i),
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _selectedPart == i
                        ? const Color(0xFFFFF0B8)
                        : const Color(0xFFF7FCFF),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: _selectedPart == i
                          ? const Color(0xFFE0A51B)
                          : const Color(0xFFC8E6F7),
                    ),
                  ),
                  child: Text(
                    card.parts[i],
                    style: const TextStyle(
                      color: Color(0xFF173D67),
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              if (i < card.parts.length - 1)
                const Text(
                  '+',
                  style: TextStyle(color: Color(0xFF52708C), fontSize: 20),
                ),
            ],
            const Text(
              '=',
              style: TextStyle(color: Color(0xFF52708C), fontSize: 20),
            ),
            AnimatedScale(
              scale: _resultPulse ? 1.12 : 1,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: InkWell(
                onTap: _speakResult,
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _resultPulse
                        ? const Color(0xFFFFF0B8)
                        : const Color(0xFFE8F4FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _resultPulse
                          ? const Color(0xFFE0A51B)
                          : const Color(0xFF287BC1),
                    ),
                  ),
                  child: Text(
                    card.result,
                    key: const Key('jamo-assembly-result'),
                    style: const TextStyle(
                      color: Color(0xFF12345B),
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          card.hint ?? '각 글자를 눌러 소리를 확인해 봐.',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF52708C), height: 1.35),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _nextCard,
          icon: const Icon(Icons.refresh),
          label: const Text('문자카드 변경'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF287BC1),
            side: const BorderSide(color: Color(0xFF287BC1)),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = _card;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = useSideBySideLearningLayout(context, constraints.maxWidth);
        final assembly = _assemblyCard(card);
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 4,
                  ),
                  child: assembly,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(flex: 4, child: _palette()),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            assembly,
            const SizedBox(height: 8),
            Expanded(child: _palette()),
          ],
        );
      },
    );
  }
}

class _ProgressFrame extends StatelessWidget {
  const _ProgressFrame({
    required this.label,
    required this.progress,
    required this.content,
    required this.canGoBack,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
    this.completed = false,
    this.spacious = false,
  });

  final String label;
  final String progress;
  final Widget content;
  final bool canGoBack;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String nextLabel;
  final bool completed;
  final bool spacious;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: spacious ? const Key('topic-content-frame') : null,
      padding: spacious
          ? const EdgeInsets.fromLTRB(12, 8, 12, 4)
          : const EdgeInsets.fromLTRB(18, 16, 18, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF9ED7F2), width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xFF287BC1),
                    fontSize: spacious ? 16 : 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                progress,
                style: const TextStyle(color: Color(0xFF52708C), fontSize: 12),
              ),
              if (completed) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.verified_rounded,
                  color: Color(0xFFE0A51B),
                  size: 20,
                ),
              ],
            ],
          ),
          SizedBox(height: spacious ? 4 : 6),
          Expanded(child: content),
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF52708C),
                ),
                onPressed: canGoBack ? onBack : null,
                child: const Text('이전'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: onNext,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF287BC1),
                ),
                child: Text(nextLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopicHeader extends StatelessWidget {
  const _TopicHeader({required this.topic, this.subtitle});

  final KoreanElementaryTopic topic;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Text(
      subtitle ?? topic.subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Color(0xFF52708C),
        fontSize: 14,
        height: 1.3,
      ),
    );
  }
}

class _ConceptCard extends StatelessWidget {
  const _ConceptCard({
    required this.page,
    required this.onSpeak,
    this.sectionLabel,
    this.quickCheck = false,
    this.spacious = false,
  });

  final KoreanElementaryConceptPage page;
  final Future<void> Function(String text) onSpeak;
  final String? sectionLabel;
  final bool quickCheck;
  final bool spacious;

  @override
  Widget build(BuildContext context) {
    final titleSize = spacious ? 22.0 : 15.0;
    final bodySize = spacious ? 18.0 : 14.0;
    final exampleSize = spacious ? 17.0 : 14.0;
    return Padding(
      padding: EdgeInsets.only(bottom: spacious ? 8 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (sectionLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F4FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                sectionLabel!,
                style: TextStyle(
                  color: const Color(0xFF287BC1),
                  fontSize: spacious ? 13 : 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          if (sectionLabel != null) const SizedBox(height: 9),
          Text(
            page.title,
            style: TextStyle(
              color: const Color(0xFF287BC1),
              fontSize: titleSize,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          SizedBox(height: spacious ? 12 : 7),
          Text(
            page.body,
            style: TextStyle(
              color: const Color(0xFF173D67),
              fontSize: bodySize,
              height: spacious ? 1.7 : 1.55,
            ),
          ),
          for (final example in page.examples)
            Padding(
              padding: EdgeInsets.only(top: spacious ? 10 : 6),
              child: Material(
                color: const Color(0xFFFFFAED),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => unawaited(
                    onSpeak(example.replaceAll('→', ' ').replaceAll('+', ' ')),
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.volume_up_rounded,
                          size: spacious ? 20 : 17,
                          color: const Color(0xFFB67600),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '예시 · $example',
                            style: TextStyle(
                              color: const Color(0xFF8F6200),
                              fontSize: exampleSize,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (quickCheck) ...[
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFEFF9FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFC8E6F7)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                child: Text(
                  '잠깐 해 봐 · 예시를 눌러 소리를 듣고 한 번 따라 읽어 봐.',
                  style: TextStyle(
                    color: const Color(0xFF287BC1),
                    fontSize: spacious ? 15 : 13,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),
            ),
          ],
          SizedBox(height: spacious ? 16 : 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => unawaited(onSpeak(page.body)),
              icon: Icon(Icons.volume_up_rounded, size: spacious ? 22 : 18),
              label: const Text('설명 듣기'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF287BC1),
                side: const BorderSide(color: Color(0xFF9ED7F2)),
                visualDensity: spacious
                    ? VisualDensity.standard
                    : VisualDensity.compact,
                textStyle: TextStyle(
                  fontSize: spacious ? 16 : 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({required this.items, this.spacious = false});

  final List<String> items;
  final bool spacious;

  @override
  Widget build(BuildContext context) {
    final bodySize = spacious ? 17.0 : 14.0;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '헷갈리기 쉬운 점',
            style: TextStyle(
              color: const Color(0xFFD27A00),
              fontSize: spacious ? 18 : 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '· $item',
                style: TextStyle(
                  color: const Color(0xFF52708C),
                  fontSize: bodySize,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.id,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    required this.selected,
    required this.revealed,
    required this.onSelect,
    required this.onReveal,
    this.spacious = false,
    this.secondTapConfirms = false,
  });

  final String id;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final int? selected;
  final bool revealed;
  final ValueChanged<int> onSelect;
  final VoidCallback onReveal;
  final bool spacious;

  /// 개념문제는 같은 보기를 한 번 더 눌러야 정답으로 확정한다.
  final bool secondTapConfirms;

  @override
  Widget build(BuildContext context) {
    final questionSize = spacious ? 18.0 : 14.0;
    final choiceSize = spacious ? 17.0 : 14.0;
    var longest = 0;
    for (final choice in choices) {
      if (choice.runes.length > longest) longest = choice.runes.length;
    }
    return Card(
      color: Colors.white,
      margin: EdgeInsets.only(bottom: spacious ? 4 : 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: EdgeInsets.all(spacious ? 16 : 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide =
                constraints.maxWidth >= 560 ||
                (constraints.maxWidth >= 320 &&
                    longest <= 16 &&
                    choices.length <= 4);
            final questionPane = Text(
              question,
              style: TextStyle(
                color: const Color(0xFF12345B),
                fontSize: questionSize,
                height: spacious ? 1.6 : 1.5,
              ),
            );
            final choicePane = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < choices.length; i++)
                  InkWell(
                    onTap: revealed
                        ? null
                        : () {
                            if (secondTapConfirms && selected == i) {
                              onReveal();
                              return;
                            }
                            onSelect(i);
                          },
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: EdgeInsets.symmetric(
                        horizontal: spacious ? 14 : 10,
                        vertical: spacious ? 14 : 9,
                      ),
                      decoration: BoxDecoration(
                        color: selected == i
                            ? Colors.tealAccent.withValues(alpha: 0.16)
                            : const Color(0xFFF7FCFF),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: selected == i
                              ? const Color(0xFF287BC1)
                              : const Color(0xFFC8E6F7),
                        ),
                      ),
                      child: Text(
                        '${i + 1}. ${choices[i]}',
                        style: TextStyle(
                          color: const Color(0xFF294966),
                          fontSize: choiceSize,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
              ],
            );
            final footer = <Widget>[
              if (secondTapConfirms && !revealed && selected != null) ...[
                const SizedBox(height: 4),
                Text(
                  '정답이면 한 번 더 눌러 줘요.',
                  style: TextStyle(
                    color: const Color(0xFF287BC1),
                    fontSize: spacious ? 15 : 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: selected == null ? null : onReveal,
                  child: Text(revealed ? '해설 닫기' : '정답·해설 보기'),
                ),
              ),
              if (revealed)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F4FF),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '정답: ${correctIndex + 1}번\n$explanation',
                    style: const TextStyle(
                      color: Color(0xFF173D67),
                      height: 1.45,
                    ),
                  ),
                ),
            ];
            if (!sideBySide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  questionPane,
                  SizedBox(height: spacious ? 12 : 9),
                  choicePane,
                  ...footer,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: questionPane),
                    const SizedBox(width: 12),
                    Expanded(flex: 6, child: choicePane),
                  ],
                ),
                ...footer,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: selected
            ? const Color(0xFF287BC1)
            : const Color(0xFF52708C),
        side: BorderSide(
          color: selected ? const Color(0xFF287BC1) : const Color(0xFFC8E6F7),
        ),
        backgroundColor: selected ? const Color(0xFFE8F4FF) : Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 11),
      ),
      child: Text(label),
    );
  }
}
