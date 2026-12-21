import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_confusion_block.dart';
import 'package:morpheusmath/features/korean/presentation/korean_answer_status_mark.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_sense_block.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class KoreanHomonymTrainingScreen extends StatefulWidget {
  const KoreanHomonymTrainingScreen({required this.groups, super.key});

  final List<List<KoreanVocabularyTrainingEntry>> groups;

  @override
  State<KoreanHomonymTrainingScreen> createState() =>
      _KoreanHomonymTrainingScreenState();
}

class _KoreanHomonymTrainingScreenState
    extends State<KoreanHomonymTrainingScreen> {
  late final TextEditingController _searchController;
  String _query = '';
  int _unitIndex = 0;
  Set<String> _favoriteIds = {};

  static const _unitSize = 10;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final record = await KoreanVocabularyStudyRecord.open();
    if (!mounted || record == null) return;
    setState(() => _favoriteIds = record.favoriteIds().toSet());
  }

  Future<void> _toggleGroupFavorite(
    List<KoreanVocabularyTrainingEntry> group,
  ) async {
    final shouldFavorite = !group.every(
      (entry) => _favoriteIds.contains(entry.id),
    );
    for (final entry in group) {
      final isFavorite = _favoriteIds.contains(entry.id);
      if (isFavorite != shouldFavorite) {
        await KoreanVocabularyStudyRecord.toggleFavorite(entry.id);
      }
    }
    await _loadFavorites();
  }

  Future<void> _openFavorites() async {
    final entries = widget.groups.expand((group) => group).toList();
    final selected = {..._favoriteIds};
    final screen = MediaQuery.sizeOf(context);
    final dialogWidth = (screen.width * 0.72).clamp(280.0, 720.0);
    final dialogHeight = (screen.height * 0.62).clamp(320.0, 560.0);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final favorites = [
            for (final entry in entries)
              if (selected.contains(entry.id)) entry,
          ];
          return AlertDialog(
            title: const Text('즐겨찾기'),
            content: SizedBox(
              width: dialogWidth,
              height: dialogHeight,
              child: favorites.isEmpty
                  ? const Center(child: Text('아직 즐겨찾기한 낱말이 없어.'))
                  : ListView.separated(
                      itemCount: favorites.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = favorites[index];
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
                          trailing: IconButton(
                            tooltip: '즐겨찾기에서 빼기',
                            onPressed: () async {
                              await KoreanVocabularyStudyRecord.toggleFavorite(
                                entry.id,
                              );
                              if (!mounted) return;
                              setState(() => _favoriteIds.remove(entry.id));
                              setDialogState(() => selected.remove(entry.id));
                            },
                            icon: const Icon(Icons.star_rounded),
                            color: SocialStudyChrome.seal,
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
          );
        },
      ),
    );
    if (!mounted) return;
    await _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<List<KoreanVocabularyTrainingEntry>> get _filteredGroups {
    final query = _query.trim();
    if (query.isEmpty) return widget.groups;
    return widget.groups
        .where((group) => group.first.word.contains(query))
        .toList(growable: false);
  }

  List<List<List<KoreanVocabularyTrainingEntry>>> get _units =>
      KoreanVocabularyTrainingRepository.chunkHomonymGroups(
        _filteredGroups,
        chunkSize: _unitSize,
      );

  void _changeUnit(int delta) {
    final next = _unitIndex + delta;
    final units = _units;
    if (next < 0 || next >= units.length || next == _unitIndex) return;
    playQuizPageTurnSoundFromContext(context);
    setState(() => _unitIndex = next);
  }

  @override
  Widget build(BuildContext context) {
    final units = _units;
    final safeUnitIndex = units.isEmpty ? 0 : min(_unitIndex, units.length - 1);
    final groups = units.isEmpty
        ? const <List<KoreanVocabularyTrainingEntry>>[]
        : units[safeUnitIndex];
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(
          '동음이의어 학습',
          trailingAction: IconButton(
            tooltip: '즐겨찾기',
            onPressed: _openFavorites,
            icon: Icon(
              _favoriteIds.isEmpty
                  ? Icons.star_border_rounded
                  : Icons.star_rounded,
              color: SocialStudyChrome.seal,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '같은 낱말이 문맥에 따라 어떤 뜻으로 쓰이는지 비교해 보자.',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() {
                    _query = value;
                    _unitIndex = 0;
                  }),
                  style: const TextStyle(color: Color(0xFF12345B)),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.95),
                    hintText: '낱말 검색하기',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _unitIndex = 0;
                              });
                            },
                            icon: const Icon(Icons.clear_rounded),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (units.isNotEmpty)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _query.isEmpty
                              ? '${widget.groups.length}개 낱말 묶음 · 10개씩 학습'
                              : '검색 결과 ${_filteredGroups.length}개 · 10개씩 학습',
                          style: const TextStyle(
                            color: SocialStudyChrome.inkSoft,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: safeUnitIndex == 0
                            ? null
                            : () => _changeUnit(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: const Text('이전 10개'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: safeUnitIndex + 1 >= units.length
                            ? null
                            : () => _changeUnit(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                        label: const Text('다음 10개'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF119B87),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    _query.isEmpty
                        ? '${widget.groups.length}개 낱말 묶음 · 10개씩 학습'
                        : '검색 결과 ${_filteredGroups.length}개 · 10개씩 학습',
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontSize: 12,
                    ),
                  ),
                if (units.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '학습 묶음 ${safeUnitIndex + 1} / ${units.length} · 이번 묶음 ${groups.length}개',
                    style: const TextStyle(
                      color: SocialStudyChrome.seal,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Expanded(
                  child: groups.isEmpty
                      ? const Center(
                          child: Text(
                            '검색된 동음이의어가 없어.',
                            style: TextStyle(
                              color: SocialStudyChrome.inkSoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                mainAxisExtent: 88,
                              ),
                          itemCount: groups.length,
                          itemBuilder: (context, index) {
                            final group = groups[index];
                            return _HomonymGroupTile(
                              group: group,
                              isFavorite: group.every(
                                (entry) => _favoriteIds.contains(entry.id),
                              ),
                              onToggleFavorite: () =>
                                  _toggleGroupFavorite(group),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      _KoreanHomonymDetailScreen(group: group),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomonymGroupTile extends StatelessWidget {
  const _HomonymGroupTile({
    required this.group,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  final List<KoreanVocabularyTrainingEntry> group;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      group.first.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF12345B),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: isFavorite ? '즐겨찾기에서 빼기' : '즐겨찾기 추가',
                    onPressed: onToggleFavorite,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    icon: Icon(
                      isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 20,
                      color: SocialStudyChrome.seal,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${group.length}가지 뜻을 비교해 보기',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF55758A),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF119B87),
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KoreanHomonymDetailScreen extends StatelessWidget {
  const _KoreanHomonymDetailScreen({required this.group});

  final List<KoreanVocabularyTrainingEntry> group;

  @override
  Widget build(BuildContext context) {
    final titleSize = responsiveScaled(context, phone: 32, tablet: 44);
    final cardPadding = responsiveScaled(context, phone: 20, tablet: 32);
    final columnGap = responsiveScaled(context, phone: 12, tablet: 20);
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar('‘${group.first.word}’ 뜻 비교'),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: cardPadding,
                      vertical: responsiveScaled(
                        context,
                        phone: 28,
                        tablet: 36,
                      ),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '낱말',
                          style: TextStyle(color: Color(0xFF294966)),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          group.first.word,
                          textAlign: TextAlign.center,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFF12345B),
                            fontSize: titleSize,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '같은 표기라도 뜻과 품사가 다를 수 있어.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF55758A),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: columnGap),
                Expanded(
                  flex: 6,
                  child: ListView.separated(
                    itemCount: group.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final entry = group[index];
                      return Container(
                        padding: EdgeInsets.all(cardPadding * 0.8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '뜻 ${index + 1}',
                              style: const TextStyle(
                                color: Color(0xFF119B87),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              entry.partOfSpeech.isEmpty
                                  ? '품사 정보 없음'
                                  : entry.partOfSpeech,
                              style: const TextStyle(
                                color: Color(0xFF119B87),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (entry.senseLessons.isNotEmpty)
                              KoreanVocabularySenseBlock(
                                lessons: entry.senseLessons,
                                titleColor: const Color(0xFF119B87),
                                bodyColor: const Color(0xFF12345B),
                                compact: true,
                                hideLoneHeading: true,
                              )
                            else ...[
                              Text(
                                entry.meaning,
                                style: const TextStyle(
                                  color: Color(0xFF12345B),
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (entry.displayExample case final example?) ...[
                                Text(
                                  example,
                                  style: const TextStyle(
                                    color: Color(0xFF294966),
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                              KoreanVocabularyConfusionBlock(
                                note: entry.confusionNote,
                                titleColor: const Color(0xFF119B87),
                                bodyColor: const Color(0xFF294966),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KoreanVocabularyQuizScreen extends StatefulWidget {
  const KoreanVocabularyQuizScreen({
    required this.band,
    required this.entries,
    this.fallbackEntries = const [],
    this.title,
    this.onFinished,
    super.key,
  });

  final KoreanVocabularyTrainingBand band;
  final List<KoreanVocabularyTrainingEntry> entries;
  final List<KoreanVocabularyTrainingEntry> fallbackEntries;
  final String? title;
  final void Function(int correct, int total)? onFinished;

  @override
  State<KoreanVocabularyQuizScreen> createState() =>
      _KoreanVocabularyQuizScreenState();
}

class _KoreanVocabularyQuizScreenState
    extends State<KoreanVocabularyQuizScreen> {
  VoidCallback? _nextAction;
  String? _nextLabel;
  VoidCallback? _checkAction;

  void _updateNextAction(VoidCallback? action, String? label) {
    if (!mounted) return;
    setState(() {
      _nextAction = action;
      _nextLabel = label;
    });
  }

  void _updateCheckAction(VoidCallback? action) {
    if (!mounted) return;
    setState(() => _checkAction = action);
  }

  @override
  Widget build(BuildContext context) {
    final actionHeight = relativeShortSide(context, 0.10, min: 36, max: 52);
    final actionIconSize = relativeShortSide(context, 0.05, min: 18, max: 24);
    final actionPadding = relativeShortSide(context, 0.028, min: 10, max: 18);
    final actionTextSize = relativeShortSide(context, 0.04, min: 14, max: 19);
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(
          widget.title ?? '${widget.band.title} 연습',
          trailingAction: _nextAction == null && _checkAction == null
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_checkAction != null)
                      FilledButton.icon(
                        key: const ValueKey('korean-vocab-practice-check'),
                        onPressed: _checkAction,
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
                    if (_checkAction != null && _nextAction != null)
                      const SizedBox(width: 8),
                    if (_nextAction != null)
                      FilledButton.icon(
                        key: const ValueKey('korean-vocab-practice-next'),
                        onPressed: _nextAction,
                        icon: Icon(
                          Icons.arrow_forward_rounded,
                          size: actionIconSize,
                        ),
                        label: Text(
                          _nextLabel ?? '다음 문제',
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
          child: KoreanVocabularyPracticeView(
            entries: widget.entries,
            fallbackEntries: widget.fallbackEntries,
            onFinished: widget.onFinished,
            onNextActionChanged: _updateNextAction,
            onCheckActionChanged: _updateCheckAction,
          ),
        ),
      ),
    );
  }
}

/// 연습문제 본문. 개념학습과 같은 줄 노트 위에 둔다.
class KoreanVocabularyPracticeView extends StatefulWidget {
  const KoreanVocabularyPracticeView({
    required this.entries,
    this.fallbackEntries = const [],
    this.onFinished,
    this.onNextActionChanged,
    this.onCheckActionChanged,
    super.key,
  });

  final List<KoreanVocabularyTrainingEntry> entries;
  final List<KoreanVocabularyTrainingEntry> fallbackEntries;
  final void Function(int correct, int total)? onFinished;
  final void Function(VoidCallback? action, String? label)? onNextActionChanged;
  final void Function(VoidCallback? action)? onCheckActionChanged;

  @override
  State<KoreanVocabularyPracticeView> createState() =>
      _KoreanVocabularyPracticeViewState();
}

class _KoreanVocabularyPracticeViewState
    extends State<KoreanVocabularyPracticeView> {
  late List<KoreanVocabularyTrainingEntry> _questions;
  late List<String> _options;
  int _questionIndex = 0;
  int _score = 0;
  bool _answered = false;
  String? _selectedAnswer;
  String _inkText = '';

  static const _multipleChoiceCount = 5;

  KoreanVocabularyTrainingEntry get _current => _questions[_questionIndex];

  bool get _isWritingQuestion => _questionIndex >= _multipleChoiceCount;

  void _publishNextAction() {
    if (!_answered) {
      widget.onNextActionChanged?.call(null, null);
      return;
    }
    widget.onNextActionChanged?.call(
      _next,
      _questionIndex + 1 == _questions.length ? '결과 보기' : '다음 문제',
    );
  }

  void _publishActions() {
    _publishNextAction();
    widget.onCheckActionChanged?.call(null);
  }

  bool get _currentAnswerCorrect {
    if (!_answered) return false;
    if (_isWritingQuestion) {
      return koreanVocabAnswersMatch(_selectedAnswer ?? '', _current.word);
    }
    return _selectedAnswer == _current.shortMeaning;
  }

  @override
  void initState() {
    super.initState();
    _makeQuiz();
  }

  void _makeQuiz() {
    final random = Random();
    final unique = [
      ...KoreanVocabularyTrainingRepository.uniqueWords(widget.entries),
    ]..shuffle(random);
    _questions = unique.take(min(10, unique.length)).toList();
    if (_questions.isEmpty) {
      _options = [];
      return;
    }
    _setOptions(random);
  }

  void _setOptions(Random random) {
    _options = koreanVocabularyMeaningChoices(
      answer: _current,
      entries: widget.entries,
      fallbackEntries: widget.fallbackEntries,
      random: random,
    );
  }

  void _answer(String answer) {
    if (_answered) return;
    final correct = answer == _current.shortMeaning;
    setState(() {
      _answered = true;
      _selectedAnswer = answer;
      if (correct) _score++;
    });
    if (correct) {
      unawaited(KoreanVocabularyStudyRecord.markCorrect(_current.id));
    } else {
      unawaited(KoreanVocabularyStudyRecord.markWrong(_current.id));
    }
    playQuizAnswerSoundFromContext(context, correct);
    _publishActions();
  }

  void _submitWrittenAnswer() {
    if (_answered || _inkText.trim().isEmpty) return;
    final answer = _inkText.trim();
    final correct = koreanVocabAnswersMatch(answer, _current.word);
    setState(() {
      _answered = true;
      _selectedAnswer = answer;
      if (correct) _score++;
    });
    if (correct) {
      unawaited(KoreanVocabularyStudyRecord.markCorrect(_current.id));
    } else {
      unawaited(KoreanVocabularyStudyRecord.markWrong(_current.id));
    }
    playQuizAnswerSoundFromContext(context, correct);
    _publishActions();
  }

  void _next() {
    widget.onNextActionChanged?.call(null, null);
    widget.onCheckActionChanged?.call(null);
    if (_questionIndex + 1 >= _questions.length) {
      _showResult();
      return;
    }
    final random = Random();
    setState(() {
      _questionIndex++;
      _answered = false;
      _selectedAnswer = null;
      _inkText = '';
      if (!_isWritingQuestion) _setOptions(random);
    });
    if (_isWritingQuestion) {
      unawaited(DigitalInkService.instance.ensureKoreanReady());
    }
  }

  void _showResult() {
    final finished = widget.onFinished;
    final total = _questions.length;
    final stars = LessonStarPolicy.starsFromAccuracy(
      correct: _score,
      total: total,
    );
    if (finished != null && total > 0) finished(_score, total);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('학습 결과'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_questions.length}문제 중 $_score문제를 맞혔어.'),
            const SizedBox(height: 12),
            AchievementStarRow(stars: stars),
            const SizedBox(height: 4),
            Text(
              SocialStudyChrome.gradeLetter(stars),
              key: const ValueKey('korean-vocab-result-grade'),
              style: const TextStyle(
                color: SocialStudyChrome.seal,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _questionIndex = 0;
                _score = 0;
                _answered = false;
                _selectedAnswer = null;
                _inkText = '';
                _makeQuiz();
              });
            },
            child: const Text('다시 풀기'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressHeader() {
    final labelSize = responsiveScaled(context, phone: 13, tablet: 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${_questionIndex + 1}/${_questions.length}',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontWeight: FontWeight.w700,
              fontSize: labelSize,
            ),
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (_questionIndex + 1) / _questions.length,
          minHeight: 6,
          color: SocialStudyChrome.seal,
          backgroundColor: SocialStudyChrome.paperDeep,
        ),
      ],
    );
  }

  Widget _buildQuestionPane() {
    final pad = responsiveScaled(context, phone: 16, tablet: 28);
    return Container(
      key: const ValueKey('korean-vocab-practice-question'),
      padding: EdgeInsets.symmetric(horizontal: pad, vertical: pad),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
      ),
      child: _isWritingQuestion ? _buildWritingPrompt() : _buildChoicePrompt(),
    );
  }

  Widget _buildChoicePrompt() {
    final wordSize = responsiveScaled(
      context,
      phone: _answered ? 28 : 36,
      tablet: _answered ? 40 : 56,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '다음 낱말의 뜻으로 알맞은 것을 골라 보자.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF294966)),
        ),
        const SizedBox(height: 12),
        if (_answered) ...[
          Text(
            _current.word,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF12345B),
              fontSize: wordSize,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _current.partOfSpeech,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF119B87),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildFeedbackList()),
        ] else
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _current.word,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF12345B),
                      fontSize: wordSize,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _current.partOfSpeech,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF119B87),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWritingPrompt() {
    if (_answered) return _buildWritingVerdict();
    final labelSize = responsiveScaled(context, phone: 16, tablet: 20);
    final valueSize = responsiveScaled(context, phone: 24, tablet: 32);
    final meaningSize = responsiveScaled(context, phone: 16, tablet: 20);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '초성 :',
                      style: TextStyle(
                        color: const Color(0xFF119B87),
                        fontWeight: FontWeight.w800,
                        fontSize: labelSize,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        koreanVocabChoseong(_current.word),
                        key: ValueKey(
                          'korean-vocab-practice-choseong-$_questionIndex',
                        ),
                        style: TextStyle(
                          color: const Color(0xFF12345B),
                          fontSize: valueSize,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '뜻 :',
                      style: TextStyle(
                        color: const Color(0xFF119B87),
                        fontWeight: FontWeight.w800,
                        fontSize: labelSize,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _current.shortMeaning,
                        key: ValueKey(
                          'korean-vocab-practice-meaning-$_questionIndex',
                        ),
                        style: TextStyle(
                          color: const Color(0xFF12345B),
                          fontSize: meaningSize,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '입력한 정답',
                  style: TextStyle(
                    color: const Color(0xFF119B87),
                    fontWeight: FontWeight.w800,
                    fontSize: labelSize,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  key: ValueKey(
                    'korean-vocab-practice-recognized-$_questionIndex',
                  ),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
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
                          ? const Color(0xFF6F858A)
                          : const Color(0xFF12345B),
                      fontSize: _inkText.trim().isEmpty ? 14 : 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWritingVerdict() {
    final titleSize = responsiveScaled(context, phone: 20, tablet: 28);
    final answerSize = responsiveScaled(context, phone: 32, tablet: 48);
    final meaningSize = responsiveScaled(context, phone: 16, tablet: 22);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _currentAnswerCorrect ? '정답이야.' : '아쉽지만 정답은 이거야.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _currentAnswerCorrect
                ? const Color(0xFF119B87)
                : const Color(0xFFD33F49),
            fontSize: titleSize,
            fontWeight: FontWeight.w900,
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          _current.word,
                          key: ValueKey(
                            'korean-vocab-practice-answer-$_questionIndex',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF12345B),
                            fontSize: answerSize,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        _currentAnswerCorrect
                            ? Icons.circle_outlined
                            : Icons.close_rounded,
                        key: ValueKey(
                          _currentAnswerCorrect
                              ? 'korean-vocab-practice-correct-circle-$_questionIndex'
                              : 'korean-vocab-practice-wrong-mark-$_questionIndex',
                        ),
                        color: const Color(0xFFD33F49),
                        size: 30,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _current.shortMeaning,
                    key: ValueKey(
                      'korean-vocab-practice-meaning-$_questionIndex',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF12345B),
                      fontSize: meaningSize,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackList() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8FFF8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF66D9C1)),
          ),
          child: _buildFeedbackBody(),
        ),
      ],
    );
  }

  Widget _buildFeedbackBody() {
    if (_current.senseLessons.isNotEmpty) {
      return KoreanVocabularySenseBlock(
        lessons: _current.senseLessons,
        titleColor: const Color(0xFF119B87),
        bodyColor: const Color(0xFF12345B),
        compact: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_current.displayExample case final example?) ...[
          const Text(
            '예문',
            style: TextStyle(
              color: Color(0xFF119B87),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            example,
            style: const TextStyle(color: Color(0xFF12345B), height: 1.35),
          ),
        ],
        KoreanVocabularyConfusionBlock(
          note: _current.confusionNote,
          titleColor: const Color(0xFF119B87),
          bodyColor: const Color(0xFF12345B),
        ),
      ],
    );
  }

  Widget _buildAnswerPane() {
    if (_isWritingQuestion) return _buildWritingAnswerPane();
    return _buildChoiceAnswerPane();
  }

  Widget _buildChoiceAnswerPane() {
    final gap = responsiveScaled(context, phone: 8, tablet: 12);
    return Container(
      key: const ValueKey('korean-vocab-practice-choices'),
      padding: EdgeInsets.all(gap),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
      ),
      child: _buildChoiceGrid(gap),
    );
  }

  Widget _buildChoiceGrid(double gap) {
    final count = _options.length;
    if (count == 0) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = count == 1 || constraints.maxWidth < 340 ? 1 : 2;
        return _choiceColumn(count, columns, gap);
      },
    );
  }

  Widget _choiceColumn(int count, int columns, double gap) {
    final rows = (count / columns).ceil();
    return Column(
      children: [
        for (var row = 0; row < rows; row++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: row == rows - 1 ? 0 : gap),
              child: Row(
                children: [
                  for (var column = 0; column < columns; column++) ...[
                    if (column > 0) SizedBox(width: gap),
                    Expanded(child: _choiceCell(row * columns + column, count)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _choiceCell(int index, int count) {
    if (index >= count) return const SizedBox.expand();
    return _AnswerButton(
      index: index,
      text: _options[index],
      answered: _answered,
      selected: _selectedAnswer == _options[index],
      correct: _options[index] == _current.shortMeaning,
      onTap: () => _answer(_options[index]),
    );
  }

  Widget _buildWritingAnswerPane() {
    if (_answered) return _buildWritingResultPane();
    final panePadding = responsiveScaled(context, phone: 12, tablet: 20);
    final buttonHeight = relativeShortSide(context, 0.09, min: 44, max: 52);
    final buttonTextSize = responsiveScaled(context, phone: 16, tablet: 18);
    return Container(
      key: const ValueKey('korean-vocab-practice-writing'),
      padding: EdgeInsets.all(panePadding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: HandwritingAnswerSurface(
              key: ValueKey('korean-vocab-practice-ink-$_questionIndex'),
              problemKey: _questionIndex,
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
                _publishActions();
              },
              onRecognized: (text) {
                if (_answered) return;
                setState(() => _inkText = text);
                _publishActions();
              },
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const ValueKey('korean-vocab-practice-check'),
            onPressed: _inkText.trim().isEmpty ? null : _submitWrittenAnswer,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF119B87),
              minimumSize: Size(double.infinity, buttonHeight),
            ),
            child: Text('정답 확인', style: TextStyle(fontSize: buttonTextSize)),
          ),
        ],
      ),
    );
  }

  Widget _buildWritingResultPane() {
    return Container(
      key: ValueKey('korean-vocab-practice-writing-result-$_questionIndex'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB8DAD5)),
      ),
      child: _buildFeedbackList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Center(
        child: Text(
          '연습문제를 만들 낱말이 부족해.',
          style: TextStyle(
            color: SocialStudyChrome.inkSoft,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final gap = responsiveScaled(context, phone: 12, tablet: 16);
    return Padding(
      padding: responsivePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProgressHeader(),
          SizedBox(height: gap),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 2, child: _buildQuestionPane()),
                SizedBox(width: gap),
                Expanded(flex: 3, child: _buildAnswerPane()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.index,
    required this.text,
    required this.answered,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool answered;
  final bool selected;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final markerSize = responsiveScaled(context, phone: 16, tablet: 20);
    final optionFontSize = responsiveScaled(context, phone: 16, tablet: 22);
    final optionGap = responsiveScaled(context, phone: 8, tablet: 12);
    final isCorrect = answered && correct;
    final isWrong = answered && selected && !correct;
    final background = isCorrect
        ? const Color(0xFFD9F8E9)
        : isWrong
        ? const Color(0xFFFFE2E2)
        : Colors.white.withValues(alpha: 0.96);
    final border = isCorrect
        ? const Color(0xFF159447)
        : isWrong
        ? const Color(0xFFD34A4A)
        : const Color(0xFFB5CBD7);
    return SizedBox.expand(
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: answered ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: markerSize + 8,
                          child: Text(
                            koreanVocabularyChoiceMarker(index),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFF4F7191),
                              fontSize: markerSize,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: optionGap),
                        Expanded(
                          child: Text(
                            text,
                            style: TextStyle(
                              color: const Color(0xFF12345B),
                              fontSize: optionFontSize,
                              height: 1.35,
                            ),
                          ),
                        ),
                        if (isCorrect)
                          const KoreanAnswerCircleMark(
                            key: ValueKey(
                              'korean-vocab-practice-correct-circle',
                            ),
                          )
                        else if (isWrong)
                          const Icon(
                            Icons.close_rounded,
                            key: ValueKey('korean-vocab-practice-wrong-mark'),
                            color: Color(0xFFD33F49),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
