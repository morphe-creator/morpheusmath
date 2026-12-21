import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_confusion_block.dart';
import 'package:morpheusmath/features/korean/presentation/korean_answer_status_mark.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_sense_block.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';

/// 익힌 낱말 또는 오답노트를 객관식·주관식으로 다시 푼다.
class KoreanVocabularyReviewScreen extends StatefulWidget {
  const KoreanVocabularyReviewScreen({
    required this.entries,
    required this.wrongOnly,
    this.fixedEntries,
    this.questionCount,
    this.screenTitle,
    super.key,
  });

  final List<KoreanVocabularyTrainingEntry> entries;
  final bool wrongOnly;

  /// 제공하면 저장된 학습 기록 대신 이 목록에서만 문제를 뽑는다.
  final List<KoreanVocabularyTrainingEntry>? fixedEntries;

  /// 고정 목록에서 출제할 문항 수. 실제 고유 낱말 수보다 많으면 가능한 만큼 낸다.
  final int? questionCount;

  final String? screenTitle;

  @override
  State<KoreanVocabularyReviewScreen> createState() =>
      _KoreanVocabularyReviewScreenState();
}

class _KoreanVocabularyReviewScreenState
    extends State<KoreanVocabularyReviewScreen> {
  final _random = Random();
  final Map<int, List<String>?> _choiceCache = {};

  var _loading = true;

  /// null이면 아직 방식을 고르지 않았다. true는 객관식, false는 필기 주관식.
  bool? _choiceMode;
  var _index = 0;
  var _score = 0;
  var _answered = false;
  String? _selectedWord;
  String _inkText = '';
  List<KoreanVocabularyTrainingEntry> _questions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted && !_loading) {
      setState(() {
        _choiceMode = null;
        _clearDraft();
      });
    }
    final record = await KoreanVocabularyStudyRecord.open();
    if (!mounted) return;
    final selected =
        widget.fixedEntries ??
        selectReviewEntries(
          entries: widget.entries,
          ids: widget.wrongOnly
              ? (record?.wrongIds() ?? const <String>[])
              : (record?.learnedIds() ?? const <String>[]),
        );
    setState(() {
      _loading = false;
      _choiceMode = null;
      _questions = sampleReviewEntries(
        selected,
        _random,
        limit: widget.questionCount ?? koreanVocabularyReviewLimit,
      );
      _index = 0;
      _score = 0;
      _answered = false;
      _selectedWord = null;
      _choiceCache.clear();
      _clearDraft();
    });
  }

  void _clearDraft() {
    _inkText = '';
  }

  KoreanVocabularyTrainingEntry? get _current =>
      _questions.isEmpty ? null : _questions[_index];

  List<String>? get _choices {
    final current = _current;
    if (current == null) return null;
    return _choiceCache.putIfAbsent(
      _index,
      () => meaningToWordChoices(
        answer: current,
        distractorPool: widget.fixedEntries ?? widget.entries,
        random: _random,
      ),
    );
  }

  Future<void> _openWrongWordList() async {
    final record = await KoreanVocabularyStudyRecord.open();
    if (!mounted) return;
    final wrongItems =
        record?.wrongItems() ?? const <({String id, int streak})>[];
    final wrongEntries = selectReviewEntries(
      entries: widget.entries,
      ids: [for (final item in wrongItems) item.id],
    );
    final streaks = {for (final item in wrongItems) item.id: item.streak};
    final screen = MediaQuery.sizeOf(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('오답 단어 목록'),
        content: SizedBox(
          width: (screen.width * 0.72).clamp(280.0, 640.0),
          height: (screen.height * 0.58).clamp(280.0, 520.0),
          child: wrongEntries.isEmpty
              ? const Center(child: Text('현재 오답노트에 단어가 없어.'))
              : ListView.separated(
                  itemCount: wrongEntries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = wrongEntries[index];
                    return ListTile(
                      title: Text(
                        entry.word,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      subtitle: Text(
                        entry.shortMeaning,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        '${streaks[entry.id] ?? 0}/${KoreanVocabularyStudyRecord.streakToClear}',
                        style: const TextStyle(
                          color: SocialStudyChrome.seal,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  void _pickMode(bool choice) {
    setState(() {
      _choiceMode = choice;
      _clearDraft();
    });
    if (!choice) unawaited(DigitalInkService.instance.ensureKoreanReady());
  }

  void _grade(String answer, {required bool correct}) {
    if (_answered) return;
    final current = _current;
    if (current == null) return;
    setState(() {
      _answered = true;
      _selectedWord = answer;
      if (correct) _score++;
    });
    if (correct) {
      unawaited(KoreanVocabularyStudyRecord.markCorrect(current.id));
    } else {
      unawaited(KoreanVocabularyStudyRecord.markWrong(current.id));
    }
    playQuizAnswerSoundFromContext(context, correct);
  }

  void _answerChoice(String word) {
    final current = _current;
    if (current == null) return;
    _grade(word, correct: word == current.word);
  }

  void _submitDraft() {
    final current = _current;
    if (current == null || _inkText.trim().isEmpty) return;
    _grade(_inkText, correct: koreanVocabAnswersMatch(_inkText, current.word));
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _selectedWord = null;
      _clearDraft();
    });
  }

  void _showResult() {
    final total = _questions.length;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('학습 결과'),
        content: Text('$total문제 중 $_score문제를 맞혔어.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              _load();
            },
            child: const Text('다시 풀기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pagePadding = responsiveScaled(context, phone: 16, tablet: 28);
    final actionHeight = relativeShortSide(context, 0.10, min: 36, max: 52);
    final actionIconSize = relativeShortSide(context, 0.05, min: 18, max: 24);
    final actionPadding = relativeShortSide(context, 0.028, min: 10, max: 18);
    final actionTextSize = relativeShortSide(context, 0.04, min: 14, max: 19);
    final canCheckWrittenAnswer =
        _choiceMode == false && !_answered && _inkText.trim().isNotEmpty;
    final canGoNext = _choiceMode != null && _answered;
    final canOpenWrongList = widget.wrongOnly;
    final title = widget.screenTitle ?? (widget.wrongOnly ? '오답노트' : '종합 복습훈련');
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(
          title,
          trailingAction:
              !canOpenWrongList && !canCheckWrittenAnswer && !canGoNext
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (canOpenWrongList)
                      IconButton(
                        key: const ValueKey('korean-vocab-wrong-list'),
                        tooltip: '오답 단어 목록',
                        onPressed: _openWrongWordList,
                        icon: const Icon(Icons.list_alt_rounded),
                        color: SocialStudyChrome.seal,
                      ),
                    if (canCheckWrittenAnswer)
                      FilledButton.icon(
                        key: const ValueKey('korean-vocab-review-submit-top'),
                        onPressed: _submitDraft,
                        icon: Icon(Icons.check_rounded, size: actionIconSize),
                        label: Text(
                          '정답 확인',
                          style: TextStyle(fontSize: actionTextSize),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF119B87),
                          foregroundColor: Colors.white,
                          minimumSize: Size(0, actionHeight),
                          padding: EdgeInsets.symmetric(
                            horizontal: actionPadding,
                          ),
                        ),
                      ),
                    if (canCheckWrittenAnswer && canGoNext)
                      const SizedBox(width: 8),
                    if (canGoNext)
                      FilledButton.icon(
                        key: const ValueKey('korean-vocab-review-next'),
                        onPressed: _next,
                        icon: Icon(
                          Icons.arrow_forward_rounded,
                          size: actionIconSize,
                        ),
                        label: Text(
                          _index + 1 == _questions.length ? '결과 보기' : '다음 문제',
                          style: TextStyle(fontSize: actionTextSize),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF119B87),
                          foregroundColor: Colors.white,
                          minimumSize: Size(0, actionHeight),
                          padding: EdgeInsets.symmetric(
                            horizontal: actionPadding,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              pagePadding,
              pagePadding * 0.5,
              pagePadding,
              pagePadding * 0.75,
            ),
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: SocialStudyChrome.seal,
                    ),
                  )
                : _questions.isEmpty
                ? _EmptyNote(wrongOnly: widget.wrongOnly)
                : _choiceMode == null
                ? _gate()
                : _body(),
          ),
        ),
      ),
    );
  }

  Widget _gate() {
    final titleSize = responsiveScaled(context, phone: 22, tablet: 28);
    final cardGap = responsiveScaled(context, phone: 12, tablet: 20);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.wrongOnly) ...[
          const _WrongStreakNote(),
          const SizedBox(height: 16),
        ],
        Text(
          '어떻게 풀까?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF12345B),
            fontSize: titleSize,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _PickCard(
                  key: const ValueKey('korean-vocab-review-pick-choice'),
                  title: '객관식',
                  detail: '뜻을 보고 알맞은 낱말을 고른다.',
                  onTap: () => _pickMode(true),
                ),
              ),
              SizedBox(width: cardGap),
              Expanded(
                child: _PickCard(
                  key: const ValueKey('korean-vocab-review-pick-written'),
                  title: '주관식',
                  detail: '초성을 보고 낱말을 쓴다.',
                  onTap: () => _pickMode(false),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _body() {
    final current = _current!;
    final titleSize = responsiveScaled(context, phone: 18, tablet: 22);
    final panelGap = responsiveScaled(context, phone: 12, tablet: 20);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.wrongOnly) ...[
          const _WrongStreakNote(),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Text(
              widget.screenTitle ?? (widget.wrongOnly ? '오답노트' : '종합 학습훈련'),
              style: TextStyle(
                color: Color(0xFF12345B),
                fontSize: titleSize,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Text(
              '${_index + 1}/${_questions.length}',
              style: TextStyle(
                color: SocialStudyChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_index + 1) / _questions.length,
          color: SocialStudyChrome.seal,
          backgroundColor: SocialStudyChrome.paperDeep,
        ),
        const SizedBox(height: 12),
        Expanded(child: _splitBody(current, panelGap)),
      ],
    );
  }

  Widget _meaningCard(KoreanVocabularyTrainingEntry entry) {
    final meaningSize = responsiveScaled(context, phone: 22, tablet: 28);
    return _Card(
      child: ListView(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '뜻 :',
                style: TextStyle(
                  color: Color(0xFF119B87),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.shortMeaning,
                  key: const ValueKey('korean-vocab-review-meaning'),
                  style: TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: meaningSize,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _splitBody(KoreanVocabularyTrainingEntry entry, double panelGap) {
    if (_choiceMode == true) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: _meaningCard(entry)),
          SizedBox(width: panelGap),
          Expanded(flex: 3, child: _answerPane(entry)),
        ],
      );
    }
    if (_answered) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: _meaningCard(entry)),
          SizedBox(width: panelGap),
          Expanded(
            flex: 3,
            child: _buildWritingResultPane(
              entry,
              correct: koreanVocabAnswersMatch(_selectedWord ?? '', entry.word),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 2, child: _writingPromptCard(entry)),
        SizedBox(width: panelGap),
        Expanded(flex: 3, child: _writingInkCard()),
      ],
    );
  }

  Widget _writingPromptCard(KoreanVocabularyTrainingEntry entry) {
    final meaningSize = responsiveScaled(context, phone: 22, tablet: 28);
    return _Card(
      child: ListView(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '뜻 :',
                style: TextStyle(
                  color: Color(0xFF119B87),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.shortMeaning,
                  key: const ValueKey('korean-vocab-review-meaning'),
                  style: TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: meaningSize,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '초성',
                style: TextStyle(
                  color: Color(0xFF119B87),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                ' : ',
                style: TextStyle(
                  color: Color(0xFF119B87),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  koreanVocabChoseong(entry.word),
                  key: const ValueKey('korean-vocab-review-choseong'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '입력한 정답',
              style: TextStyle(
                color: Color(0xFF119B87),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            key: const ValueKey('korean-vocab-review-draft'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F7F7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFB8DAD5)),
            ),
            child: Text(
              _inkText.trim().isEmpty ? '아직 인식된 답이 없어.' : _inkText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _inkText.trim().isEmpty
                    ? SocialStudyChrome.inkSoft
                    : SocialStudyChrome.ink,
                fontSize: _inkText.trim().isEmpty ? 14 : 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _writingInkCard() {
    final buttonHeight = relativeShortSide(context, 0.122, min: 44, max: 56);
    final buttonTextSize = relativeShortSide(context, 0.042, min: 15, max: 20);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: HandwritingAnswerSurface(
              key: ValueKey('korean-vocab-ink-$_index'),
              problemKey: _index,
              enabled: !_answered,
              recognitionMode: InkRecognitionMode.korean,
              strokeColor: SocialStudyChrome.ink,
              controlsOnTop: true,
              topLabel: '필기 입력',
              topLabelColor: SocialStudyChrome.ink,
              controlColor: SocialStudyChrome.ink,
              onCleared: () {
                if (_answered) return;
                setState(() => _inkText = '');
              },
              onRecognized: (text) {
                if (_answered) return;
                setState(() => _inkText = text);
              },
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const ValueKey('korean-vocab-review-submit'),
            onPressed: _answered || _inkText.trim().isEmpty
                ? null
                : _submitDraft,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF119B87),
              minimumSize: Size(double.infinity, buttonHeight),
            ),
            child: Text('확인', style: TextStyle(fontSize: buttonTextSize)),
          ),
        ],
      ),
    );
  }

  Widget _answerPane(KoreanVocabularyTrainingEntry entry) {
    if (_choiceMode == true) {
      final choices = _choices;
      if (choices == null) {
        return const _Card(
          child: Center(
            child: Text(
              '이 낱말은 보기를 만들기 어려워. 주관식으로 입력해 보자.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF12345B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }
      return _Card(
        child: Column(
          children: [
            Expanded(
              child: Column(
                children: [
                  for (var row = 0; row < 2; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var column = 0; column < 2; column++) ...[
                            if (column == 1) const SizedBox(width: 8),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  bottom: row == 0 ? 8 : 0,
                                ),
                                child: _WordChoice(
                                  index: row * 2 + column,
                                  word: choices[row * 2 + column],
                                  answered: _answered,
                                  selected:
                                      _selectedWord ==
                                      choices[row * 2 + column],
                                  correct:
                                      choices[row * 2 + column] == entry.word,
                                  onTap: () =>
                                      _answerChoice(choices[row * 2 + column]),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_answered) ...[const SizedBox(height: 12), _feedback(entry)],
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildWritingResultPane(
    KoreanVocabularyTrainingEntry entry, {
    required bool correct,
  }) {
    final titleSize = responsiveScaled(context, phone: 20, tablet: 28);
    final answerSize = responsiveScaled(context, phone: 24, tablet: 34);
    return _Card(
      child: SingleChildScrollView(
        key: const ValueKey('korean-vocab-review-writing-result'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              correct ? '정답이야.' : '아쉽지만 정답은 이거야.',
              style: TextStyle(
                color: correct
                    ? const Color(0xFF119B87)
                    : const Color(0xFFD33F49),
                fontSize: titleSize,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '정답',
              style: TextStyle(
                color: Color(0xFF119B87),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              entry.word,
              style: TextStyle(
                color: const Color(0xFF12345B),
                fontSize: answerSize,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              '해설',
              style: TextStyle(
                color: Color(0xFF119B87),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              entry.shortMeaning,
              style: const TextStyle(
                color: Color(0xFF12345B),
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (entry.senseLessons.isNotEmpty)
              KoreanVocabularySenseBlock(
                lessons: entry.senseLessons,
                titleColor: const Color(0xFF119B87),
                bodyColor: const Color(0xFF12345B),
                compact: true,
              )
            else ...[
              if (entry.displayExample case final example?) ...[
                const Text(
                  '예문',
                  style: TextStyle(
                    color: Color(0xFF119B87),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  example,
                  style: TextStyle(color: Color(0xFF12345B), height: 1.4),
                ),
              ],
              KoreanVocabularyConfusionBlock(
                note: entry.confusionNote,
                titleColor: const Color(0xFF119B87),
                bodyColor: const Color(0xFF12345B),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _feedback(KoreanVocabularyTrainingEntry entry) {
    final correct = koreanVocabAnswersMatch(_selectedWord ?? '', entry.word);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 240),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8FFF8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF66D9C1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                correct ? '맞았어.' : '정답은 ${entry.word}${_copula(entry.word)}.',
                style: const TextStyle(
                  color: Color(0xFF119B87),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              if (entry.senseLessons.isNotEmpty)
                KoreanVocabularySenseBlock(
                  lessons: entry.senseLessons,
                  titleColor: const Color(0xFF119B87),
                  bodyColor: const Color(0xFF12345B),
                  compact: true,
                )
              else ...[
                if (entry.displayExample case final example?) ...[
                  Text(
                    example,
                    style: const TextStyle(
                      color: Color(0xFF12345B),
                      height: 1.35,
                    ),
                  ),
                ],
                KoreanVocabularyConfusionBlock(
                  note: entry.confusionNote,
                  titleColor: const Color(0xFF119B87),
                  bodyColor: const Color(0xFF12345B),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.wrongOnly});

  final bool wrongOnly;

  @override
  Widget build(BuildContext context) {
    final message = wrongOnly
        ? '틀린 낱말이 없어.\n연습문제나 복습에서 틀리면 여기에 모여.'
        : '아직 익힌 낱말이 없어.\n묶음에서 개념학습이나 연습문제를 하면 여기에 모여.';
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: SocialStudyChrome.ink,
          fontWeight: FontWeight.w700,
          height: 1.45,
        ),
      ),
    );
  }
}

class _WrongStreakNote extends StatelessWidget {
  const _WrongStreakNote();

  @override
  Widget build(BuildContext context) {
    return const Text(
      '같은 낱말을 세 번 연속으로 맞히면 노트에서 빠져.',
      style: TextStyle(color: SocialStudyChrome.inkSoft, fontSize: 12),
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.title,
    required this.detail,
    required this.onTap,
    super.key,
  });

  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleSize = relativeShortSide(context, 0.067, min: 24, max: 36);
    final cardPadding = relativeShortSide(context, 0.10, min: 24, max: 40);
    final titleGap = relativeShortSide(context, 0.033, min: 12, max: 20);
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(cardPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF12345B),
                  fontSize: titleSize,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: titleGap),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordChoice extends StatelessWidget {
  const _WordChoice({
    required this.index,
    required this.word,
    required this.answered,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final int index;
  final String word;
  final bool answered;
  final bool selected;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final markerSize = relativeShortSide(context, 0.055, min: 20, max: 26);
    final wordFontSize = relativeShortSide(context, 0.061, min: 22, max: 28);
    final choicePadding = relativeShortSide(context, 0.022, min: 8, max: 18);
    final choiceGap = relativeShortSide(context, 0.017, min: 6, max: 12);
    final showCorrect = answered && correct;
    final showWrong = answered && selected && !correct;
    final border = showCorrect
        ? const Color(0xFF119B87)
        : showWrong
        ? const Color(0xFFE85D4C)
        : const Color(0xFFD5E2EA);
    final fill = showCorrect
        ? const Color(0xFFE8FFF8)
        : showWrong
        ? const Color(0xFFFFF1EF)
        : Colors.white.withValues(alpha: 0.96);
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey('korean-vocab-review-word-$word'),
        onTap: answered ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.all(choicePadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
          ),
          child: Row(
            children: [
              Text(
                koreanVocabularyChoiceMarker(index),
                style: TextStyle(
                  color: Color(0xFF4F7191),
                  fontSize: markerSize,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: choiceGap),
              Expanded(
                child: Text(
                  word,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: wordFontSize,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (showCorrect)
                const KoreanAnswerCircleMark(
                  key: ValueKey('korean-vocab-review-correct-circle'),
                )
              else if (showWrong)
                const Icon(
                  Icons.close_rounded,
                  key: ValueKey('korean-vocab-review-wrong-mark'),
                  color: Color(0xFFD33F49),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveScaled(context, phone: 16, tablet: 28),
        vertical: responsiveScaled(context, phone: 18, tablet: 24),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

String _copula(String word) {
  if (word.isEmpty) return '이야';
  final last = word.runes.last;
  if (last < 0xAC00 || last > 0xD7A3) return '이야';
  return (last - 0xAC00) % 28 == 0 ? '야' : '이야';
}
