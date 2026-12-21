import '../data/korean_vocabulary_usage.dart';
import 'dart:async';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/features/korean/data/korean_nonfiction_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_glossary_dialog.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 비문학 어휘 하나의 개념학습. 연습은 개념을 본 뒤 따로 연다.
class KoreanNonfictionTermScreen extends StatelessWidget {
  const KoreanNonfictionTermScreen({required this.term, super.key});

  final KoreanNonfictionTerm term;

  @override
  Widget build(BuildContext context) {
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(term.word),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _NonfictionConcept(term: term)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('korean-nfic-start'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            KoreanNonfictionPracticeScreen(term: term),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('개념문제'),
                  style: FilledButton.styleFrom(
                    backgroundColor: SocialStudyChrome.seal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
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

/// 비문학 어휘 연습. 개념 화면과 별도 경로다.
class KoreanNonfictionPracticeScreen extends StatefulWidget {
  const KoreanNonfictionPracticeScreen({
    required this.term,
    this.title,
    this.questionLimit,
    super.key,
  });

  final KoreanNonfictionTerm term;
  final String? title;
  final int? questionLimit;

  @override
  State<KoreanNonfictionPracticeScreen> createState() =>
      _KoreanNonfictionPracticeScreenState();
}

class _KoreanNonfictionPracticeScreenState
    extends State<KoreanNonfictionPracticeScreen> {
  VoidCallback? _nextAction;
  String? _nextLabel;

  void _updateNextAction(VoidCallback? action, String? label) {
    if (!mounted) return;
    setState(() {
      _nextAction = action;
      _nextLabel = label;
    });
  }

  @override
  Widget build(BuildContext context) {
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(
          widget.title ?? '${widget.term.word} 개념문제',
          backgroundColor: SocialStudyChrome.seal,
          foregroundColor: Colors.white,
          trailingAction: FilledButton.icon(
            key: const ValueKey('korean-nfic-next'),
            onPressed: _nextAction,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(_nextLabel ?? '다음 문제'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: SocialStudyChrome.seal,
              disabledBackgroundColor: SocialStudyChrome.paperDeep,
              disabledForegroundColor: SocialStudyChrome.inkSoft,
              visualDensity: VisualDensity.compact,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: _NonfictionPractice(
              term: widget.term,
              questionLimit: widget.questionLimit,
              onNextActionChanged: _updateNextAction,
            ),
          ),
        ),
      ),
    );
  }
}

class _NonfictionConcept extends StatelessWidget {
  const _NonfictionConcept({required this.term});

  final KoreanNonfictionTerm term;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: DecoratedBox(
          key: const ValueKey('korean-nfic-body'),
          decoration: BoxDecoration(
            color: SocialStudyChrome.paperCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SocialStudyChrome.line),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
            children: [
              Text(
                term.word,
                style: const TextStyle(
                  color: Color(0xFF119B87),
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              if (term.glossary.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    key: const ValueKey('korean-nfic-glossary'),
                    onPressed: () => showGlossaryDialogFor(
                      context,
                      title: '용어 정리',
                      subtitle: '비문학 · ${term.word}',
                      items: [
                        for (final item in term.glossary)
                          GlossaryDialogItem(
                            term: item.term,
                            explanation: item.explanation,
                          ),
                      ],
                    ),
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const Text('용어 정리'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SocialStudyChrome.seal,
                      side: const BorderSide(color: SocialStudyChrome.line),
                    ),
                  ),
                ),
              if (term.glossary.isNotEmpty) const SizedBox(height: 12),
              FutureBuilder<KoreanVocabularyUsage>(
                future: KoreanVocabularyUsage.load(),
                initialData: KoreanVocabularyUsage.current,
                builder: (context, snapshot) {
                  final sample = snapshot.data?.nonfiction[term.id];
                  if (sample == null) return const SizedBox.shrink();
                  return Container(
                    key: const ValueKey('korean-nfic-reviewed-example'),
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SocialStudyChrome.paperDeep,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '어휘 사용 예시',
                          style: TextStyle(
                            color: SocialStudyChrome.seal,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sample,
                          style: const TextStyle(
                            color: Color(0xFF12345B),
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              for (final paragraph in term.paragraphs) ...[
                Text(
                  paragraph,
                  style: const TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: 16,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NonfictionPractice extends StatefulWidget {
  const _NonfictionPractice({
    required this.term,
    required this.questionLimit,
    required this.onNextActionChanged,
  });

  final KoreanNonfictionTerm term;
  final int? questionLimit;
  final void Function(VoidCallback? action, String? label) onNextActionChanged;

  @override
  State<_NonfictionPractice> createState() => _NonfictionPracticeState();
}

class _NonfictionPracticeState extends State<_NonfictionPractice> {
  var _index = 0;
  var _correct = 0;
  var _picked = -1;
  var _confirmed = false;
  late List<KoreanNonfictionQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _shuffleQuestions();
  }

  void _shuffleQuestions() {
    final random = Random();
    final pool = KoreanNonfictionVocabulary.randomizedRoundOf(
      widget.term,
      random,
    );
    final limit = widget.questionLimit;
    if (limit != null && limit > 0 && pool.length > limit) {
      pool.shuffle(random);
      _questions = pool.take(limit).toList(growable: false);
    } else {
      _questions = pool;
    }
  }

  KoreanNonfictionQuestion get _question => _questions[_index];

  void _pick(int index) {
    if (_confirmed) return;
    if (_picked == index) {
      setState(() {
        _confirmed = true;
        if (index == _question.answerIndex) _correct++;
      });
      widget.onNextActionChanged(
        _next,
        _index + 1 >= _questions.length ? '결과 보기' : '다음 문제',
      );
      return;
    }
    setState(() {
      _picked = index;
    });
  }

  void _next() {
    if (!_confirmed) return;
    if (_index + 1 >= _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _picked = -1;
      _confirmed = false;
    });
    widget.onNextActionChanged(null, null);
  }

  void _finish() {
    final total = _questions.length;
    final stars = LessonStarPolicy.starsFromAccuracy(
      correct: _correct,
      total: total,
    );
    if (total > 0) {
      unawaited(
        KoreanVocabularyStars.recordPractice(
          stageId: widget.term.stageId,
          correct: _correct,
          total: total,
        ),
      );
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('학습 결과'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$total문제 중 $_correct문제를 맞혔어.'),
            const SizedBox(height: 12),
            AchievementStarRow(stars: stars),
            const SizedBox(height: 4),
            Text(
              SocialStudyChrome.gradeLetter(stars),
              key: const ValueKey('korean-nfic-result-grade'),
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
                _index = 0;
                _correct = 0;
                _picked = -1;
                _confirmed = false;
                _shuffleQuestions();
              });
              widget.onNextActionChanged(null, null);
            },
            child: const Text('다시 풀기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _question;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text(
                  '개념문제',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_index + 1}/${_questions.length}',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_index + 1) / _questions.length,
              color: SocialStudyChrome.seal,
              backgroundColor: SocialStudyChrome.paperDeep,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 2, child: _questionPane(question)),
                  const SizedBox(width: 12),
                  Expanded(flex: 3, child: _choicesPane(question)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _questionPane(KoreanNonfictionQuestion question) {
    return DecoratedBox(
      key: const ValueKey('korean-nfic-question'),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        children: [
          const Text(
            '문제와 설명',
            style: TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          if (question.passage != null) ...[
            Text(
              question.passage!,
              key: const ValueKey('korean-nfic-passage'),
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            question.stem,
            key: const ValueKey('korean-nfic-stem'),
            style: const TextStyle(
              color: Color(0xFF294966),
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          if (_confirmed) ...[
            const SizedBox(height: 18),
            Text(
              _picked == question.answerIndex ? '맞았어.' : '다시 생각해 보자.',
              key: const ValueKey('korean-nfic-feedback'),
              style: const TextStyle(
                color: Color(0xFF119B87),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              question.note,
              style: const TextStyle(color: Color(0xFF294966), height: 1.45),
            ),
          ],
        ],
      ),
    );
  }

  Widget _choicesPane(KoreanNonfictionQuestion question) {
    return DecoratedBox(
      key: const ValueKey('korean-nfic-choices'),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        children: [
          const Text(
            '보기',
            style: TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _picked < 0
                ? '한 번 눌러 선택하고, 같은 보기를 한 번 더 눌러 정답을 확인해.'
                : '선택한 보기를 한 번 더 눌러 정답을 확인해.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < question.choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: _choiceColor(i),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  key: ValueKey('korean-nfic-choice-$i'),
                  onTap: () => _pick(i),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD5E2EA)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          koreanVocabularyChoiceMarker(i),
                          style: const TextStyle(
                            color: Color(0xFF4F7191),
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            question.choices[i],
                            style: const TextStyle(
                              color: Color(0xFF12345B),
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _choiceColor(int index) {
    if (_picked < 0) return Colors.white;
    if (!_confirmed) {
      return index == _picked ? const Color(0xFFDCEEFF) : Colors.white;
    }
    if (index == _question.answerIndex) return const Color(0xFFD9F5EF);
    if (index == _picked) return const Color(0xFFFDE2E1);
    return Colors.white;
  }
}
