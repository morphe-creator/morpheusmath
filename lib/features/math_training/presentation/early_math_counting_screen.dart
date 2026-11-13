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

/// 유치원 두 번째 단원: 1부터 10까지 하나씩 세고 순서를 익히는 놀이.
class EarlyMathCountingScreen extends ConsumerStatefulWidget {
  const EarlyMathCountingScreen({super.key});

  @override
  ConsumerState<EarlyMathCountingScreen> createState() =>
      _EarlyMathCountingScreenState();
}

class _EarlyMathCountingScreenState
    extends ConsumerState<EarlyMathCountingScreen> {
  final _random = Random();
  var _mode = _CountingMode.tapAndCount;
  var _target = 5;
  var _choices = const <int>[2, 3, 4, 5];
  var _tapped = 0;
  int? _selected;
  var _answered = false;
  var _correct = 0;
  var _round = 1;
  var _sessionTotal = 10;
  var _finished = false;
  var _maxCount = 5;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(wordTtsServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_showMaxCountPicker()),
    );
  }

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

  String get _activityId => switch (_mode) {
    _CountingMode.tapAndCount => 'tap_and_count',
    _CountingMode.missingNumber => 'missing_number',
    _CountingMode.countChoice => 'count_choice',
  };

  Future<void> _showMaxCountPicker() async {
    if (!mounted) return;
    final selected = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _MaxCountDialog(),
    );
    if (!mounted || selected == null) return;
    final count = await showEarlyMathCountDialog(context);
    if (!mounted || count == null) return;
    setState(() {
      _maxCount = selected;
      _sessionTotal = count;
      _round = 1;
      _correct = 0;
      _finished = false;
      _rollQuestion();
    });
    unawaited(_speak('최대 $_maxCount개까지 세어 볼까요'));
  }

  bool get _isLast => _round >= _sessionTotal;

  void _newRound() {
    if (_isLast) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _rollQuestion();
      _round++;
    });
    unawaited(_speak('천천히 하나씩 세어 보자'));
  }

  void _again() {
    setState(() {
      _finished = false;
      _round = 1;
      _correct = 0;
      _rollQuestion();
    });
    unawaited(_speak('천천히 하나씩 세어 보자'));
  }

  void _tapObject() {
    if (_tapped >= _target || _answered) return;
    setState(() {
      _tapped++;
    });
    unawaited(
      _speak(
        _tapped == _target
            ? '$_tapped. 모두 몇 개였을까? 알맞은 숫자를 골라 봐'
            : '$_tapped',
      ),
    );
  }

  void _rollQuestion() {
    _target = _random.nextInt(_maxCount) + 1;
    _choices = earlyMathCountChoices(
      answer: _target,
      max: _maxCount,
      random: _random,
    );
    _tapped = 0;
    _selected = null;
    _answered = false;
  }

  void _choose(int value) {
    if (_answered) return;
    if (_selected == value) {
      _check();
      return;
    }
    setState(() => _selected = value);
    unawaited(_speak('$value'));
  }

  void _check() {
    if (_selected == null || _answered) return;
    final ok = _selected == _target;
    setState(() {
      _answered = true;
      if (ok) _correct++;
    });
    playQuizAnswerSound(ref, ok);
    unawaited(
      EarlyMathProgressRepository.create().then((repo) async {
        await repo.recordAnswer(activityId: _activityId, correct: ok);
      }),
    );
    unawaited(_speak(ok ? '맞았어, $_target개야' : '다시 천천히 세어 보자'));
  }

  @override
  Widget build(BuildContext context) {
    final isTap = _mode == _CountingMode.tapAndCount;
    final isMissing = _mode == _CountingMode.missingNumber;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD166),
        foregroundColor: const Color(0xFF4A3212),
        title: const Text(
          '1부터 10까지 세기',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '최대 개수 바꾸기',
            onPressed: () => unawaited(_showMaxCountPicker()),
            icon: const Icon(Icons.tune_rounded),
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
              title: '1부터 10까지 세기',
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
                          Text(
                            '하나씩 세어 보자!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF4A3212),
                              fontSize: frame.text(22),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 48,
                            child: _CountingModeSwitch(
                              mode: _mode,
                              onChanged: (mode) {
                                setState(() {
                                  _mode = mode;
                                  _selected = null;
                                  _answered = false;
                                  _tapped = 0;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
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
                                  key: const Key('early-math-count-split'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: _countQuestion(frame)),
                                    SizedBox(width: frame.px(12)),
                                    Expanded(
                                      child: isTap && _tapped < _target
                                          ? _tapExplanation(frame)
                                          : _choicePane(
                                              frame,
                                              isMissing
                                                  ? _target.clamp(1, _maxCount)
                                                  : _target,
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
                            child: Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => unawaited(
                                      _speak(
                                        isTap
                                            ? '사물을 하나씩 눌러 세어 봐'
                                            : '알맞은 숫자를 골라 봐',
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(Icons.volume_up_rounded),
                                    label: const Text('다시 듣기'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: isTap
                                        ? (_tapped < _target
                                              ? null
                                              : (_answered
                                                    ? _newRound
                                                    : (_selected == null
                                                          ? null
                                                          : _check)))
                                        : (_answered
                                              ? _newRound
                                              : (_selected == null
                                                    ? null
                                                    : _check)),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF25745B),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      isTap
                                          ? (_tapped < _target
                                                ? '세어 보세요'
                                                : (_answered
                                                      ? (_isLast
                                                            ? '결과 보기'
                                                            : '다음 문제')
                                                      : '정답 확인'))
                                          : (_answered
                                                ? (_isLast ? '결과 보기' : '다음 문제')
                                                : '정답 확인'),
                                    ),
                                  ),
                                ),
                              ],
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

  Widget _countQuestion(EarlyMathPlayFrame frame) {
    final isTap = _mode == _CountingMode.tapAndCount;
    final isMissing = _mode == _CountingMode.missingNumber;
    final prompt = isTap
        ? (_tapped == _target ? '모두 몇 개였을까?' : '사물을 하나씩 눌러 봐.')
        : isMissing
        ? '빠진 숫자를 찾아 봐.'
        : '그림은 모두 몇 개일까?';
    return Column(
      children: [
        Text(
          prompt,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFF80633C),
            fontSize: frame.text(18),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: frame.px(8)),
        Expanded(
          child: isTap
              ? _tokenWrap(frame)
              : isMissing
              ? _missingRow(frame)
              : _starWrap(frame),
        ),
      ],
    );
  }

  Widget _tapExplanation(EarlyMathPlayFrame frame) {
    return Center(
      child: Text(
        '지금 $_tapped개를 세었어.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF4A3212),
          fontSize: frame.text(18),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _choicePane(EarlyMathPlayFrame frame, int answer) {
    final ok = _selected == answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '알맞은 숫자를 골라 봐',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFF80633C),
            fontSize: frame.text(18),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: frame.px(8)),
        Expanded(child: _numberChoices(answer, frame)),
        SizedBox(
          height: 44,
          child: _selected != null && !_answered
              ? const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: EarlyMathSecondTapHint(),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(
          height: 36,
          child: _answered
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    ok
                        ? (_mode != _CountingMode.missingNumber
                              ? '정답이야! $answer개야.'
                              : '정답이야!')
                        : '괜찮아. 다시 세어 보자.',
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
      ],
    );
  }

  Widget _tokenWrap(EarlyMathPlayFrame frame) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = frame.px(10);
        final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : frame.px(62);
        final size = _fitGrid(
          preferred: frame.fit(62, maxW),
          maxWidth: maxW,
          maxHeight: constraints.maxHeight,
          count: _target,
          spacing: spacing,
        );
        return Align(
          alignment: Alignment.center,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (var index = 0; index < _target; index++)
                InkWell(
                  onTap: _tapObject,
                  borderRadius: BorderRadius.circular(size * (18 / 62)),
                  child: AnimatedContainer(
                    key: index == 0
                        ? const Key('early-math-count-token')
                        : null,
                    duration: const Duration(milliseconds: 180),
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index < _tapped
                          ? const Color(0xFFBCE8D7)
                          : const Color(0xFFFFE7A8),
                      borderRadius: BorderRadius.circular(size * (18 / 62)),
                    ),
                    child: Text(
                      index < _tapped ? '${index + 1}' : '🍎',
                      style: TextStyle(
                        fontSize: index < _tapped
                            ? size * (25 / 62)
                            : size * (34 / 62),
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF4A3212),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _missingRow(EarlyMathPlayFrame frame) {
    final missing = _target.clamp(1, _maxCount);
    return LayoutBuilder(
      builder: (context, constraints) {
        final row = Wrap(
          alignment: WrapAlignment.center,
          spacing: frame.px(10),
          runSpacing: frame.px(4),
          children: [
            for (var value = 1; value <= _maxCount; value++)
              Text(
                value == missing ? '?' : '$value',
                key: value == missing
                    ? ValueKey('early-math-count-answer-$missing')
                    : null,
                style: TextStyle(
                  color: const Color(0xFF165F9C),
                  fontSize: frame.px(36),
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        );
        if (!constraints.maxWidth.isFinite || !constraints.maxHeight.isFinite) {
          return row;
        }
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: max(constraints.maxWidth, 1), child: row),
        );
      },
    );
  }

  Widget _starWrap(EarlyMathPlayFrame frame) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final row = Wrap(
          alignment: WrapAlignment.center,
          spacing: frame.px(8),
          runSpacing: frame.px(5),
          children: [
            for (var i = 0; i < _target; i++)
              Text('⭐', style: TextStyle(fontSize: frame.px(34))),
          ],
        );
        if (!constraints.maxWidth.isFinite || !constraints.maxHeight.isFinite) {
          return row;
        }
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: max(constraints.maxWidth, 1), child: row),
        );
      },
    );
  }

  Widget _numberChoices(int answer, EarlyMathPlayFrame frame) {
    final choices = _choices;
    final choiceScale = annexChoiceEffectiveScale(
      context,
      ref.watch(annexChoiceFontScaleProvider),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : frame.px(64);
        final preferred = annexChoiceBox(
          frame.fit(64, maxW),
          choiceScale,
          maxW,
        );
        final size = _fitGrid(
          preferred: preferred,
          maxWidth: maxW,
          maxHeight: constraints.maxHeight,
          count: choices.length,
          spacing: frame.px(12),
        );
        return Align(
          alignment: Alignment.center,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: frame.px(12),
            runSpacing: frame.px(8),
            children: [
              for (final value in choices)
                InkWell(
                  key: ValueKey('early-math-count-choice-$value'),
                  onTap: () => _choose(value),
                  borderRadius: BorderRadius.circular(size * (18 / 64)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _answered && value == answer
                          ? const Color(0xFFBCE8D7)
                          : _answered && _selected == value
                          ? const Color(0xFFFFD0C5)
                          : _selected == value
                          ? const Color(0xFFCDEBFA)
                          : const Color(0xFFFFE39A),
                      borderRadius: BorderRadius.circular(size * (18 / 64)),
                    ),
                    child: Text(
                      '$value',
                      style: TextStyle(
                        color: const Color(0xFF4A3212),
                        fontSize: size * (28 / 64),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 칸 너비와 높이에 들어가게 정사각 칸을 줄인다.
/// 이미 들어가면 [preferred]를 그대로 둔다.
double _fitGrid({
  required double preferred,
  required double maxWidth,
  required double maxHeight,
  required int count,
  required double spacing,
}) {
  if (count <= 0 || preferred <= 0) return preferred;
  final width = maxWidth.isFinite && maxWidth > 0 ? maxWidth : preferred;
  bool fits(double size) {
    final columns = max(1, ((width + spacing) / (size + spacing)).floor());
    final rows = (count + columns - 1) ~/ columns;
    final gridWidth = columns * size + (columns - 1) * spacing;
    final gridHeight = rows * size + (rows - 1) * spacing;
    final heightOk = !maxHeight.isFinite || gridHeight <= maxHeight + 0.5;
    return gridWidth <= width + 0.5 && heightOk;
  }

  if (fits(preferred)) return preferred;
  var low = 18.0;
  var high = preferred;
  if (!fits(low)) return low;
  for (var step = 0; step < 16; step++) {
    final mid = (low + high) / 2;
    if (fits(mid)) {
      low = mid;
    } else {
      high = mid;
    }
  }
  return low;
}

class _MaxCountDialog extends StatelessWidget {
  const _MaxCountDialog();

  @override
  Widget build(BuildContext context) {
    return AnnexChoiceFontScope(
      child: AlertDialog(
        backgroundColor: const Color(0xFFFFFCF4),
        title: const Text(
          '몇 개를 최대로 할까?',
          style: TextStyle(
            color: Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: 312,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var value = 2; value <= 10; value++)
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Material(
                    color: const Color(0xFFFFE39A),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(value),
                      borderRadius: BorderRadius.circular(14),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFFFD166),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$value',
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

/// 빠진 숫자와 개수 고르기의 보기를 작은 수부터 놓는다.
/// 정답 숫자가 항상 왼쪽 첫 칸에 오지 않게 한다.
List<int> earlyMathCountChoices({
  required int answer,
  required int max,
  Random? random,
}) {
  final upper = max < 1 ? 1 : max;
  final target = answer.clamp(1, upper);
  const wanted = 4;
  // 최대 개수가 2~3이어도 보기는 항상 네 개가 되도록 보기 숫자만 넓힌다.
  final pool = upper < wanted ? wanted : upper;
  final candidates = <int>{
    target - 1,
    target + 1,
    target - 2,
    target + 2,
    1,
    pool,
    for (var value = 1; value <= pool; value++) value,
  }.where((value) => value >= 1 && value <= pool && value != target).toList();
  final rng = random ?? Random();
  candidates.shuffle(rng);
  final choices = <int>[target, ...candidates.take(wanted - 1)];
  choices.shuffle(rng);
  return choices;
}

enum _CountingMode { tapAndCount, missingNumber, countChoice }

class _CountingModeSwitch extends StatelessWidget {
  const _CountingModeSwitch({required this.mode, required this.onChanged});
  final _CountingMode mode;
  final ValueChanged<_CountingMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CountingChip(
            label: '하나씩 세기',
            selected: mode == _CountingMode.tapAndCount,
            onTap: () => onChanged(_CountingMode.tapAndCount),
          ),
          _CountingChip(
            label: '빠진 숫자',
            selected: mode == _CountingMode.missingNumber,
            onTap: () => onChanged(_CountingMode.missingNumber),
          ),
          _CountingChip(
            label: '개수 고르기',
            selected: mode == _CountingMode.countChoice,
            onTap: () => onChanged(_CountingMode.countChoice),
          ),
        ],
      ),
    );
  }
}

class _CountingChip extends StatelessWidget {
  const _CountingChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF25745B),
      backgroundColor: const Color(0xFFFFE39A),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF6B4A20),
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
