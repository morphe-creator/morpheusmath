import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/features/korean/data/korean_expression_methods.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/presentation/korean_answer_status_mark.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 표현 방법 하나의 개념학습. 연습은 개념을 본 뒤 따로 연다.
class KoreanExpressionMethodScreen extends StatelessWidget {
  const KoreanExpressionMethodScreen({required this.method, super.key});

  final KoreanExpressionMethod method;

  @override
  Widget build(BuildContext context) {
    return KoreanVocabularyPaper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: KoreanVocabularyPaper.appBar(method.name),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              responsiveScaled(context, phone: 16, tablet: 28),
              scaledSpacing(context, 8),
              responsiveScaled(context, phone: 16, tablet: 28),
              scaledSpacing(context, 12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _ExpressionConcept(method: method)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('korean-expr-start'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            KoreanExpressionPracticeScreen(method: method),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('연습 시작'),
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

/// 표현 방법 연습. 개념 화면과 별도 경로다.
class KoreanExpressionPracticeScreen extends StatefulWidget {
  const KoreanExpressionPracticeScreen({required this.method, super.key});

  final KoreanExpressionMethod method;

  @override
  State<KoreanExpressionPracticeScreen> createState() =>
      _KoreanExpressionPracticeScreenState();
}

class _KoreanExpressionPracticeScreenState
    extends State<KoreanExpressionPracticeScreen> {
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
          '${widget.method.name} 연습',
          trailingAction: FilledButton.icon(
            key: const ValueKey('korean-expr-next'),
            onPressed: _nextAction,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(_nextLabel ?? '다음 문제'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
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
            padding: EdgeInsets.fromLTRB(
              responsiveScaled(context, phone: 16, tablet: 28),
              scaledSpacing(context, 8),
              responsiveScaled(context, phone: 16, tablet: 28),
              scaledSpacing(context, 12),
            ),
            child: _ExpressionPractice(
              method: widget.method,
              onNextActionChanged: _updateNextAction,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpressionConcept extends StatelessWidget {
  const _ExpressionConcept({required this.method});

  final KoreanExpressionMethod method;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth *
                    (deviceLayoutOf(context) == DeviceLayout.tablet
                        ? 0.94
                        : 0.98))
                .clamp(0.0, 1100.0);
        final inner = scaledSpacing(context, 22);
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: DecoratedBox(
              key: const ValueKey('korean-expr-body'),
              decoration: BoxDecoration(
                color: SocialStudyChrome.paperCard,
                borderRadius: BorderRadius.circular(scaledSpacing(context, 20)),
                border: Border.all(color: SocialStudyChrome.line),
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  inner,
                  inner,
                  inner,
                  scaledSpacing(context, 28),
                ),
                children: [
                  Text(
                    method.name,
                    style: TextStyle(
                      color: const Color(0xFF119B87),
                      fontWeight: FontWeight.w900,
                      fontSize: scaledFont(context, 14),
                    ),
                  ),
                  SizedBox(height: scaledSpacing(context, 12)),
                  for (final paragraph in method.paragraphs) ...[
                    Text(
                      paragraph,
                      style: TextStyle(
                        color: const Color(0xFF12345B),
                        fontSize: scaledFont(context, 16),
                        height: 1.55,
                      ),
                    ),
                    SizedBox(height: scaledSpacing(context, 14)),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExpressionPractice extends ConsumerStatefulWidget {
  const _ExpressionPractice({
    required this.method,
    required this.onNextActionChanged,
  });

  final KoreanExpressionMethod method;
  final void Function(VoidCallback? action, String? label) onNextActionChanged;

  @override
  ConsumerState<_ExpressionPractice> createState() =>
      _ExpressionPracticeState();
}

class _ExpressionPracticeState extends ConsumerState<_ExpressionPractice> {
  var _index = 0;
  var _correct = 0;
  var _picked = -1;
  late List<KoreanExpressionQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _shuffleQuestions();
  }

  void _shuffleQuestions() {
    final random = Random();
    _questions = [
      for (final question in widget.method.drawQuestions(random))
        question.shuffled(random),
    ];
  }

  KoreanExpressionQuestion get _question => _questions[_index];

  void _pick(int index) {
    if (_picked >= 0) return;
    final correct = index == _question.answerIndex;
    setState(() {
      _picked = index;
      if (correct) _correct++;
    });
    // 어휘 훈련소와 같은 정답음·오답음(설정의 효과음 on/off 반영).
    playQuizAnswerSound(ref, correct);
    widget.onNextActionChanged(
      _next,
      _index + 1 >= _questions.length ? '결과 보기' : '다음 문제',
    );
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _picked = -1;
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
          stageId: widget.method.stageId,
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
              key: const ValueKey('korean-expr-result-grade'),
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
    final picked = _picked;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth *
                    (deviceLayoutOf(context) == DeviceLayout.tablet
                        ? 0.94
                        : 0.98))
                .clamp(0.0, 1100.0);
        final cardPadding = scaledSpacing(context, 18);
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${_index + 1}/${_questions.length}',
                  style: TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                    fontSize: scaledFont(context, 14),
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 8)),
                LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  color: SocialStudyChrome.seal,
                  backgroundColor: SocialStudyChrome.paperDeep,
                ),
                SizedBox(height: scaledSpacing(context, 16)),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: SocialStudyChrome.paperCard,
                      borderRadius: BorderRadius.circular(
                        scaledSpacing(context, 20),
                      ),
                      border: Border.all(color: SocialStudyChrome.line),
                    ),
                    child: ListView(
                      padding: EdgeInsets.all(cardPadding),
                      children: [
                        if (question.passage != null) ...[
                          Text(
                            question.passage!,
                            key: const ValueKey('korean-expr-passage'),
                            style: TextStyle(
                              color: const Color(0xFF12345B),
                              fontSize: scaledFont(context, 18),
                              fontWeight: FontWeight.w800,
                              height: 1.45,
                            ),
                          ),
                          SizedBox(height: scaledSpacing(context, 14)),
                        ],
                        Text(
                          question.stem,
                          key: const ValueKey('korean-expr-stem'),
                          style: TextStyle(
                            color: const Color(0xFF294966),
                            fontSize: scaledFont(context, 16),
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: scaledSpacing(context, 14)),
                        for (var i = 0; i < question.choices.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: scaledSpacing(context, 8),
                            ),
                            child: Material(
                              color: _choiceColor(i),
                              borderRadius: BorderRadius.circular(
                                scaledSpacing(context, 14),
                              ),
                              child: InkWell(
                                key: ValueKey('korean-expr-choice-$i'),
                                onTap: () => _pick(i),
                                borderRadius: BorderRadius.circular(
                                  scaledSpacing(context, 14),
                                ),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: scaledSpacing(context, 14),
                                    vertical: scaledSpacing(context, 12),
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      scaledSpacing(context, 14),
                                    ),
                                    border: Border.all(
                                      color: _choiceBorder(i),
                                      width: _choiceMarked(i) ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        koreanVocabularyChoiceMarker(i),
                                        style: TextStyle(
                                          color: const Color(0xFF4F7191),
                                          fontSize: scaledFont(context, 18),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(
                                        width: scaledSpacing(context, 8),
                                      ),
                                      Expanded(
                                        child: Text(
                                          question.choices[i],
                                          style: TextStyle(
                                            color: const Color(0xFF12345B),
                                            fontSize: scaledFont(context, 15),
                                            fontWeight: _choiceMarked(i)
                                                ? FontWeight.w900
                                                : FontWeight.w700,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                      if (picked >= 0 &&
                                          i == question.answerIndex)
                                        const KoreanAnswerCircleMark(
                                          key: ValueKey(
                                            'korean-expr-correct-mark',
                                          ),
                                        )
                                      else if (picked == i)
                                        const Icon(
                                          Icons.close_rounded,
                                          key: ValueKey(
                                            'korean-expr-wrong-mark',
                                          ),
                                          color: Color(0xFFD33F49),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (picked >= 0) ...[
                          SizedBox(height: scaledSpacing(context, 6)),
                          Row(
                            children: [
                              Icon(
                                picked == question.answerIndex
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                key: ValueKey(
                                  picked == question.answerIndex
                                      ? 'korean-expr-feedback-check'
                                      : 'korean-expr-feedback-cross',
                                ),
                                color: picked == question.answerIndex
                                    ? _correctGreen
                                    : _wrongRed,
                                size: scaledFont(context, 22),
                              ),
                              SizedBox(width: scaledSpacing(context, 6)),
                              Expanded(
                                child: Text(
                                  picked == question.answerIndex
                                      ? '맞았어.'
                                      : '다시 생각해 보자.',
                                  key: const ValueKey('korean-expr-feedback'),
                                  style: TextStyle(
                                    color: picked == question.answerIndex
                                        ? _correctGreen
                                        : _wrongRed,
                                    fontSize: scaledFont(context, 16),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (picked != question.answerIndex) ...[
                            SizedBox(height: scaledSpacing(context, 6)),
                            Text(
                              '정답은 ${koreanVocabularyChoiceMarker(question.answerIndex)} '
                              '${question.choices[question.answerIndex]}',
                              key: const ValueKey('korean-expr-correct-answer'),
                              style: TextStyle(
                                color: _correctGreen,
                                fontSize: scaledFont(context, 15),
                                fontWeight: FontWeight.w900,
                                height: 1.4,
                              ),
                            ),
                          ],
                          SizedBox(height: scaledSpacing(context, 6)),
                          Text(
                            question.note,
                            style: TextStyle(
                              color: const Color(0xFF294966),
                              fontSize: scaledFont(context, 15),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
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

  // 어휘 훈련소 객관식(_AnswerButton)과 같은 정답·오답 색.
  static const _correctGreen = Color(0xFF159447);
  static const _wrongRed = Color(0xFFD34A4A);

  /// 답이 공개된 뒤 정답 칸이거나 내가 고른 칸이면 true.
  bool _choiceMarked(int index) =>
      _picked >= 0 && (index == _question.answerIndex || index == _picked);

  Color _choiceColor(int index) {
    if (_picked < 0) return Colors.white;
    if (index == _question.answerIndex) return const Color(0xFFD9F8E9);
    if (index == _picked) return const Color(0xFFFFE2E2);
    return Colors.white;
  }

  Color _choiceBorder(int index) {
    if (_picked < 0) return const Color(0xFFD5E2EA);
    if (index == _question.answerIndex) return _correctGreen;
    if (index == _picked) return _wrongRed;
    return const Color(0xFFD5E2EA);
  }
}
