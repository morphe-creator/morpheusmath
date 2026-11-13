import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/data/early_math_progress_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_play_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_session.dart';

/// 1부터 10까지 센 다음, 2·5·10씩 뛰어 빈칸의 수를 찾는 놀이.
class EarlyMathSkipCountScreen extends ConsumerStatefulWidget {
  const EarlyMathSkipCountScreen({super.key});

  @override
  ConsumerState<EarlyMathSkipCountScreen> createState() =>
      _EarlyMathSkipCountScreenState();
}

class _EarlyMathSkipCountScreenState
    extends ConsumerState<EarlyMathSkipCountScreen> {
  final _random = Random();
  var _step = 2;
  var _problem = rollEarlyMathSkip(random: Random(1), step: 2);
  int? _selected;
  var _answered = false;
  var _correct = 0;
  var _round = 0;
  var _sessionTotal = 10;
  var _index = 0;
  var _finished = false;
  var _modePickerShown = false;

  @override
  void initState() {
    super.initState();
    _problem = rollEarlyMathSkip(random: _random, step: _step);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_showStepPicker());
    });
  }

  Future<void> _speak(String text) =>
      ref.read(wordTtsServiceProvider).speakKorean(text, rate: 0.38);

  /// 단계를 고른 뒤 처음 세 문제만 읽어 준다.
  void _maybeSpeak(String text) {
    if (_round > 3) return;
    unawaited(_speak(text));
  }

  Future<void> _showStepPicker() async {
    if (!mounted || _modePickerShown) return;
    _modePickerShown = true;
    final selected = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _SkipStepDialog(),
    );
    if (!mounted || selected == null) return;
    final count = await showEarlyMathCountDialog(context);
    if (!mounted || count == null) return;
    setState(() {
      _step = selected;
      _sessionTotal = count;
      _index = 0;
      _correct = 0;
      _finished = false;
      _round = 0;
      _start(avoidCurrent: false);
    });
    _maybeSpeak(_prompt);
  }

  String get _prompt => '$_step씩 뛰어세기';

  void _start({required bool avoidCurrent}) {
    _problem = rollEarlyMathSkip(
      random: _random,
      step: _step,
      avoidAnswer: avoidCurrent ? _problem.answer : null,
    );
    _selected = null;
    _answered = false;
    _round++;
  }

  void _choose(int value) {
    if (_answered) return;
    if (_selected == value) {
      _check();
      return;
    }
    setState(() => _selected = value);
    _maybeSpeak('$value');
  }

  void _check() {
    if (_selected == null || _answered) return;
    final ok = _selected == _problem.answer;
    setState(() {
      _answered = true;
      if (ok) _correct++;
    });
    playQuizAnswerSound(ref, ok);
    unawaited(
      EarlyMathProgressRepository.create().then((repo) async {
        await repo.recordAnswer(activityId: 'skip_$_step', correct: ok);
      }),
    );
    _maybeSpeak(ok ? '맞았어, ${_problem.answer}' : '하나씩 뛰어 다시 세어 보자');
  }

  bool get _isLast => _index >= _sessionTotal - 1;

  void _next() {
    if (_isLast) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _start(avoidCurrent: true);
    });
    _maybeSpeak(_prompt);
  }

  void _again() {
    setState(() {
      _finished = false;
      _index = 0;
      _correct = 0;
      _round = 0;
      _start(avoidCurrent: false);
    });
    _maybeSpeak(_prompt);
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD166),
        foregroundColor: const Color(0xFF4A3212),
        title: Text(
          _prompt,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '몇 씩 셀지 바꾸기',
            onPressed: () {
              _modePickerShown = false;
              unawaited(_showStepPicker());
            },
            icon: const Icon(Icons.grid_view_rounded),
          ),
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
              title: '$_step씩 뛰어세기',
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
                  final promptLine = frame.text(18) * 1.35;
                  final ok = _selected == problem.answer;
                  return EarlyMathPlayFrameScope(
                    frame: frame,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        frame.gutter,
                        8,
                        frame.gutter,
                        8,
                      ),
                      child: Column(
                        children: [
                          Expanded(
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
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  12,
                                  12,
                                  8,
                                ),
                                child: Row(
                                  key: const Key('early-math-skip-split'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: promptLine * 2,
                                            child: Align(
                                              child: Text(
                                                _selected != null && !_answered
                                                    ? '한 번 더 정답을 눌러봐.'
                                                    : '빈칸에 들어갈 수를 찾아 봐',
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: const Color(
                                                    0xFF80633C,
                                                  ),
                                                  fontSize: frame.text(18),
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: Wrap(
                                                alignment: WrapAlignment.center,
                                                spacing: frame.px(8),
                                                runSpacing: frame.px(8),
                                                children: [
                                                  for (final term
                                                      in problem.terms)
                                                    _SkipTerm(
                                                      value: term,
                                                      answer: problem.answer,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: frame.px(12)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: Center(
                                              child: Wrap(
                                                alignment: WrapAlignment.center,
                                                spacing: frame.px(10),
                                                runSpacing: frame.px(10),
                                                children: [
                                                  for (final value
                                                      in problem.choices)
                                                    _SkipChoice(
                                                      value: value,
                                                      selected:
                                                          _selected == value,
                                                      correct:
                                                          _answered &&
                                                          value ==
                                                              problem.answer,
                                                      wrong:
                                                          _answered &&
                                                          _selected == value &&
                                                          value !=
                                                              problem.answer,
                                                      onTap: () =>
                                                          _choose(value),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 32,
                                            child: _answered
                                                ? FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Text(
                                                      ok
                                                          ? '정답이야!'
                                                          : '괜찮아. $_step씩 다시 뛰어 보자.',
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: TextStyle(
                                                        color: ok
                                                            ? const Color(
                                                                0xFF1F7555,
                                                              )
                                                            : const Color(
                                                                0xFF8F4E27,
                                                              ),
                                                        fontSize: frame.text(
                                                          17,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                          SizedBox(
                                            height: 48,
                                            child: Align(
                                              alignment: Alignment.centerRight,
                                              child: _answered
                                                  ? FilledButton(
                                                      onPressed: _next,
                                                      style: FilledButton.styleFrom(
                                                        backgroundColor:
                                                            const Color(
                                                              0xFF25745B,
                                                            ),
                                                        foregroundColor:
                                                            Colors.white,
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 18,
                                                            ),
                                                        visualDensity:
                                                            VisualDensity
                                                                .compact,
                                                        tapTargetSize:
                                                            MaterialTapTargetSize
                                                                .shrinkWrap,
                                                      ),
                                                      child: Text(
                                                        _isLast
                                                            ? '결과 보기'
                                                            : '다음 수',
                                                      ),
                                                    )
                                                  : const SizedBox.shrink(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 48,
                            width: double.infinity,
                            child: _answered
                                ? const SizedBox.shrink()
                                : FilledButton(
                                    onPressed: _selected == null
                                        ? null
                                        : _check,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF25745B),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: const Text('정답 확인'),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _SkipTerm extends StatelessWidget {
  const _SkipTerm({required this.value, required this.answer});

  final int? value;
  final int answer;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final hole = value == null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = frame.fit(68, constraints.maxWidth, fraction: 0.22);
        return Container(
          key: hole ? ValueKey('early-math-skip-answer-$answer') : null,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: hole ? const Color(0xFFFFE39A) : const Color(0xFFDDF4FF),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: Text(
            hole ? '?' : '$value',
            style: TextStyle(
              color: const Color(0xFF165F9C),
              fontSize: size * (28 / 68),
              fontWeight: FontWeight.w900,
            ),
          ),
        );
      },
    );
  }
}

class _SkipChoice extends ConsumerWidget {
  const _SkipChoice({
    required this.value,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });

  final int value;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final scale = annexChoiceEffectiveScale(
      context,
      ref.watch(annexChoiceFontScaleProvider),
    );
    final color = correct
        ? const Color(0xFFBCE8D7)
        : wrong
        ? const Color(0xFFFFD0C5)
        : selected
        ? const Color(0xFFCDEBFA)
        : const Color(0xFFFFE39A);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = annexChoiceBox(
          frame.fit(64, constraints.maxWidth, fraction: 0.22),
          scale,
          constraints.maxWidth,
        );
        return InkWell(
          key: ValueKey('early-math-skip-choice-$value'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(size * (18 / 64)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size * (18 / 64)),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Text(
              '$value',
              style: TextStyle(
                color: const Color(0xFF4A3212),
                fontSize: size * (26 / 64),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SkipStepDialog extends StatelessWidget {
  const _SkipStepDialog();

  @override
  Widget build(BuildContext context) {
    const items = <(int, String)>[(2, '2씩'), (5, '5씩'), (10, '10씩')];
    return AnnexChoiceFontScope(
      child: AlertDialog(
        backgroundColor: const Color(0xFFFFFCF4),
        title: const Text(
          '몇 씩 뛰어 셀까?',
          style: TextStyle(
            color: Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: 360,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in items)
                SizedBox(
                  width: 108,
                  height: 72,
                  child: Material(
                    color: const Color(0xFFFFE39A),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(item.$1),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFFD166),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            item.$2,
                            style: const TextStyle(
                              color: Color(0xFF4A3212),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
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

/// 한 판의 뛰어세기 문제. [terms] 안의 null이 빈칸이다.
class EarlyMathSkipProblem {
  const EarlyMathSkipProblem({
    required this.terms,
    required this.answer,
    required this.choices,
  });

  final List<int?> terms;
  final int answer;
  final List<int> choices;
}

/// [step]씩 다섯 칸. 2씩이면 2, 4, 6, 8, 10이다.
List<int> earlyMathSkipSequence(int step) {
  final safe = step < 1 ? 1 : step;
  return [for (var index = 1; index <= 5; index++) safe * index];
}

/// 빈칸 하나가 있는 네 수를 만들고, 보기는 섞어서 돌려준다.
EarlyMathSkipProblem rollEarlyMathSkip({
  required Random random,
  required int step,
  int? avoidAnswer,
}) {
  final sequence = earlyMathSkipSequence(step);
  final start = sequence.length > 4 ? random.nextInt(sequence.length - 3) : 0;
  final window = sequence.sublist(start, start + 4);
  var hole = random.nextInt(window.length);
  if (avoidAnswer != null) {
    for (var shift = 0; shift < window.length; shift++) {
      final candidate = (hole + shift) % window.length;
      if (window[candidate] != avoidAnswer) {
        hole = candidate;
        break;
      }
    }
  }
  final answer = window[hole];
  return EarlyMathSkipProblem(
    terms: [
      for (var index = 0; index < window.length; index++)
        index == hole ? null : window[index],
    ],
    answer: answer,
    choices: earlyMathSkipChoices(
      answer: answer,
      step: step < 1 ? 1 : step,
      max: sequence.last,
      random: random,
    ),
  );
}

/// 정답 보기가 항상 첫 칸에 오지 않도록 네 수를 섞는다.
List<int> earlyMathSkipChoices({
  required int answer,
  required int step,
  required int max,
  required Random random,
}) {
  final pool = <int>[];
  for (final value in [
    answer - step,
    answer + step,
    answer - 1,
    answer + 1,
    answer + step * 2,
    answer - step * 2,
  ]) {
    if (value >= 1 &&
        value <= max &&
        value != answer &&
        !pool.contains(value)) {
      pool.add(value);
    }
  }
  pool.shuffle(random);
  final choices = <int>[answer, ...pool.take(3)];
  var extra = 1;
  while (choices.length < 4 && extra <= max + 4) {
    if (!choices.contains(extra)) choices.add(extra);
    extra++;
  }
  choices.shuffle(random);
  return choices;
}
