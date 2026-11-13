import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/features/math_training/data/early_math_progress_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_play_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_session.dart';

/// 유치원 세 번째 단원: 두 묶음의 수를 비교하는 놀이.
class EarlyMathCompareScreen extends ConsumerStatefulWidget {
  const EarlyMathCompareScreen({super.key});

  @override
  ConsumerState<EarlyMathCompareScreen> createState() =>
      _EarlyMathCompareScreenState();
}

class _EarlyMathCompareScreenState
    extends ConsumerState<EarlyMathCompareScreen> {
  final _random = Random();
  var _left = 2;
  var _right = 4;
  var _asksLess = false;
  _CompareAnswer? _selected;
  var _answered = false;
  var _correct = 0;
  var _sessionTotal = 10;
  var _index = 0;
  var _finished = false;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(wordTtsServiceProvider);
    _roll(avoidCurrent: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_showCountPicker());
    });
  }

  Future<void> _showCountPicker() async {
    if (!mounted) return;
    final count = await showEarlyMathCountDialog(context);
    if (!mounted || count == null) return;
    setState(() {
      _sessionTotal = count;
      _index = 0;
      _correct = 0;
      _finished = false;
      _roll(avoidCurrent: false);
    });
    unawaited(_speak(_questionPrompt));
  }

  _CompareAnswer get _answer => _left == _right
      ? _CompareAnswer.same
      : (_asksLess ? _left < _right : _left > _right)
      ? _CompareAnswer.left
      : _CompareAnswer.right;

  String get _questionPrompt => _asksLess ? '어느 쪽이 더 적을까?' : '어느 쪽이 더 많을까?';

  @override
  void dispose() {
    _stopTts();
    super.dispose();
  }

  WordTtsService? _tts;

  void _stopTts() {
    final tts = _tts;
    if (tts == null) return;
    unawaited(tts.stop().catchError((Object _) {}));
  }

  Future<void> _speak(String text) =>
      ref.read(wordTtsServiceProvider).speakKorean(text, rate: 0.38);

  void _choose(_CompareAnswer value) {
    if (_answered) return;
    if (_selected == value) {
      _check();
      return;
    }
    setState(() => _selected = value);
    unawaited(_speak(value.label));
  }

  void _check() {
    if (_selected == null || _answered) return;
    final ok = _selected == _answer;
    setState(() {
      _answered = true;
      if (ok) _correct++;
    });
    playQuizAnswerSound(ref, ok);
    unawaited(
      EarlyMathProgressRepository.create().then(
        (repo) =>
            repo.recordAnswer(activityId: 'compare_more_less', correct: ok),
      ),
    );
    unawaited(_speak(ok ? '맞았어' : '다시 세어 보자. 정답은 ${_answer.label}'));
  }

  void _roll({required bool avoidCurrent}) {
    final problem = rollEarlyMathCompare(
      random: _random,
      previousLeft: avoidCurrent ? _left : null,
      previousRight: avoidCurrent ? _right : null,
    );
    _left = problem.left;
    _right = problem.right;
    _asksLess = problem.asksLess;
    _selected = null;
    _answered = false;
  }

  bool get _isLast => _index >= _sessionTotal - 1;

  void _next() {
    if (_isLast) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _roll(avoidCurrent: true);
    });
    unawaited(_speak(_questionPrompt));
  }

  void _again() {
    setState(() {
      _finished = false;
      _index = 0;
      _correct = 0;
      _roll(avoidCurrent: false);
    });
    unawaited(_speak(_questionPrompt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD166),
        foregroundColor: const Color(0xFF4A3212),
        title: const Text(
          '많다·적다·같다',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          const AnnexChoiceFontControls(),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '맞힌 수 $_correct',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: _finished
          ? EarlyMathResultView(
              title: '많다·적다·같다',
              correct: _correct,
              total: _sessionTotal,
              onAgain: _again,
              onLeave: () => leaveEarlyMathPlay(context),
            )
          : SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final frame = EarlyMathPlayFrame.of(
                    constraints,
                    fontScale: ref.watch(annexChoiceFontScaleProvider),
                  );
                  final ok = _selected == _answer;
                  return EarlyMathPlayFrameScope(
                    frame: frame,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        frame.gutter,
                        8,
                        frame.gutter,
                        8,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: const Color(0xFFFFD166),
                            width: 2,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: Row(
                            key: const Key('early-math-compare-split'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: _compareProblem(frame)),
                              SizedBox(width: frame.px(12)),
                              Expanded(child: _compareAnswers(frame, ok)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _compareProblem(EarlyMathPlayFrame frame) {
    return Column(
      children: [
        Text(
          _questionPrompt,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFF4A3212),
            fontSize: frame.text(22),
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: frame.px(8)),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: max(constraints.maxWidth, 1),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CountGroup(
                          title: '왼쪽',
                          count: _left,
                          color: const Color(0xFFDDF4FF),
                          onTap: () => unawaited(_speak('왼쪽 $_left개')),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: frame.px(8),
                          vertical: frame.px(28),
                        ),
                        child: Text(
                          'VS',
                          style: TextStyle(
                            color: const Color(0xFF7A4C00),
                            fontSize: frame.text(16),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _CountGroup(
                          title: '오른쪽',
                          count: _right,
                          color: const Color(0xFFFFE7D6),
                          onTap: () => unawaited(_speak('오른쪽 $_right개')),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _compareAnswers(EarlyMathPlayFrame frame, bool ok) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.center,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final answer in _CompareAnswer.values)
                  _AnswerChip(
                    answer: answer,
                    selected: _selected == answer,
                    correct: _answered && _answer == answer,
                    wrong:
                        _answered && _selected == answer && _answer != answer,
                    onTap: () => _choose(answer),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: !_answered && _selected != null
              ? const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: EarlyMathSecondTapHint(),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(
          height: 32,
          child: _answered
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    ok ? '정답이야!' : '괜찮아. 다시 세어 보자.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ok
                          ? const Color(0xFF1F7555)
                          : const Color(0xFF8F4E27),
                      fontSize: frame.text(17),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(
          height: 44,
          child: FilledButton(
            onPressed: _answered ? _next : (_selected == null ? null : _check),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF25745B),
              foregroundColor: Colors.white,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(_answered ? (_isLast ? '결과 보기' : '다음') : '정답 확인'),
          ),
        ),
      ],
    );
  }
}

enum _CompareAnswer {
  left('왼쪽이에요'),
  right('오른쪽이에요'),
  same('같아요');

  const _CompareAnswer(this.label);
  final String label;
}

class EarlyMathCompareProblem {
  const EarlyMathCompareProblem({
    required this.left,
    required this.right,
    required this.asksLess,
  });

  final int left;
  final int right;
  final bool asksLess;

  String get prompt => asksLess ? '어느 쪽이 더 적을까?' : '어느 쪽이 더 많을까?';
}

EarlyMathCompareProblem rollEarlyMathCompare({
  required Random random,
  int? previousLeft,
  int? previousRight,
}) {
  for (var attempt = 0; attempt < 12; attempt++) {
    final makeSame = random.nextInt(4) == 0;
    final left = random.nextInt(5) + 1;
    final right = makeSame ? left : random.nextInt(5) + 1;
    if (left == previousLeft && right == previousRight) continue;
    return EarlyMathCompareProblem(
      left: left,
      right: right,
      asksLess: random.nextBool(),
    );
  }
  final left = previousLeft == 5 ? 1 : (previousLeft ?? 1) + 1;
  return EarlyMathCompareProblem(
    left: left,
    right: previousRight ?? 2,
    asksLess: random.nextBool(),
  );
}

class _CountGroup extends StatelessWidget {
  const _CountGroup({
    required this.title,
    required this.count,
    required this.color,
    required this.onTap,
  });
  final String title;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final mark = frame.fit(27, constraints.maxWidth, fraction: 0.42);
        return Material(
          color: color,
          borderRadius: BorderRadius.circular(frame.px(18)),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(frame.px(18)),
            child: Padding(
              padding: EdgeInsets.all(frame.px(10)),
              child: Column(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: const Color(0xFF4A3212),
                      fontWeight: FontWeight.w900,
                      fontSize: frame.scale == 1 ? null : frame.text(16),
                    ),
                  ),
                  SizedBox(height: frame.px(8)),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: frame.px(4),
                    runSpacing: frame.px(2),
                    children: [
                      for (var i = 0; i < count; i++)
                        Text(
                          '🍎',
                          key: i == 0
                              ? Key('early-math-compare-mark-$title')
                              : null,
                          style: TextStyle(fontSize: mark),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnswerChip extends StatelessWidget {
  const _AnswerChip({
    required this.answer,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });
  final _CompareAnswer answer;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final color = correct
        ? const Color(0xFFBCE8D7)
        : wrong
        ? const Color(0xFFFFD0C5)
        : selected
        ? const Color(0xFFCDEBFA)
        : const Color(0xFFFFE39A);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(frame.px(16)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: frame.px(14),
          vertical: frame.px(12),
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(frame.px(16)),
        ),
        child: Text(
          answer.label,
          style: TextStyle(
            color: const Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
            fontSize: frame.text(16),
          ),
        ),
      ),
    );
  }
}
