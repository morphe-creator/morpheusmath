import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/data/early_math_clock.dart';
import 'package:morpheusmath/features/math_training/data/early_math_progress_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_session.dart';

/// 별관 시계 읽기. 왼쪽 시계가 지금 시각을 가리키고 오른쪽에서 답을 고른다.
class EarlyMathClockScreen extends ConsumerStatefulWidget {
  const EarlyMathClockScreen({super.key});

  @override
  ConsumerState<EarlyMathClockScreen> createState() =>
      _EarlyMathClockScreenState();
}

class _EarlyMathClockScreenState extends ConsumerState<EarlyMathClockScreen>
    with SingleTickerProviderStateMixin {
  final _random = math.Random();
  late final AnimationController _hands;
  var _level = EarlyMathClockLevel.onHour;
  var _sessionTotal = 10;
  var _index = 0;
  var _correct = 0;
  var _ready = false;
  var _finished = false;
  var _picking = false;
  var _moving = false;
  var _answered = false;
  var _guides = false;
  EarlyMathClockProblem? _problem;
  ClockTime? _selected;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(wordTtsServiceProvider);
    _hands = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_pickSession());
    });
  }

  @override
  void dispose() {
    _hands.dispose();
    _stopTts();
    super.dispose();
  }

  Future<void> _pickSession() async {
    if (!mounted || _picking) return;
    _picking = true;
    final level = await showDialog<EarlyMathClockLevel>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ClockLevelDialog(),
    );
    if (!mounted || level == null) {
      _picking = false;
      return;
    }
    final count = await showEarlyMathCountDialog(context);
    if (!mounted || count == null) {
      _picking = false;
      return;
    }
    setState(() {
      _level = level;
      _sessionTotal = count;
      _index = 0;
      _correct = 0;
      _finished = false;
      _ready = true;
      _moving = false;
      _answered = false;
      _selected = null;
      _problem = rollEarlyMathClock(random: _random, level: level);
    });
    _hands.value = 0;
    _speakProblem(_problem!);
    _picking = false;
  }

  bool get _isLast => _index >= _sessionTotal - 1;

  WordTtsService? _tts;

  void _stopTts() {
    final tts = _tts;
    if (tts == null) return;
    unawaited(tts.stop().catchError((Object _) {}));
  }

  String _answerLine(ClockTime time) =>
      '정답은 ${time.label}${time.minute == 0 ? '야' : '이야'}';

  Future<void> _speak(String text) =>
      ref.read(wordTtsServiceProvider).speakKorean(text, rate: 0.38);

  void _speakProblem(EarlyMathClockProblem problem) {
    unawaited(_speak(problem.prompt));
  }

  void _choose(ClockTime time) {
    if (_answered || _moving) return;
    if (_selected == time) {
      _confirm();
      return;
    }
    setState(() => _selected = time);
  }

  void _confirm() {
    final problem = _problem;
    final selected = _selected;
    if (problem == null || selected == null || _answered || _moving) return;
    final ok = selected == problem.answer;
    setState(() => _moving = true);
    unawaited(
      _speak(
        ok
            ? '맞았어. ${_answerLine(problem.answer)}'
            : _answerLine(problem.answer),
      ),
    );
    _hands.forward(from: 0).then<void>((_) {
      if (!mounted || _problem != problem) return;
      setState(() {
        _moving = false;
        _answered = true;
        if (ok) _correct++;
      });
      playQuizAnswerSound(ref, ok);
      unawaited(
        EarlyMathProgressRepository.create().then((repo) {
          return repo.recordAnswer(
            activityId: problem.level.activityId,
            correct: ok,
          );
        }),
      );
    }, onError: (Object _) {});
  }

  void _next() {
    final problem = _problem;
    if (problem == null || !_answered) return;
    if (_isLast) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _moving = false;
      _selected = null;
      _problem = rollEarlyMathClock(
        random: _random,
        level: _level,
        avoidAnswer: problem.answer,
      );
    });
    _hands.value = 0;
    _speakProblem(_problem!);
  }

  void _again() {
    setState(() {
      _finished = false;
      _index = 0;
      _correct = 0;
      _answered = false;
      _moving = false;
      _selected = null;
      _problem = rollEarlyMathClock(random: _random, level: _level);
    });
    _hands.value = 0;
    _speakProblem(_problem!);
  }

  String _line(EarlyMathClockProblem problem) {
    if (_answered) {
      return _selected == problem.answer
          ? '정답이야!'
          : _answerLine(problem.answer);
    }
    if (_moving) return '시계가 정답으로 가고 있어.';
    if (_selected != null) return '한 번 더 정답을 눌러봐.';
    return problem.prompt;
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
          _ready ? '시계 읽기 · 레벨 ${_level.number}' : '시계 읽기',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            key: const Key('early-math-clock-guides'),
            tooltip: '보조선',
            onPressed: () => setState(() => _guides = !_guides),
            icon: Icon(
              Icons.straighten_rounded,
              color: _guides ? const Color(0xFF1F6F8A) : null,
            ),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: _guides ? const Color(0xFFCDEBFA) : null,
              tapTargetSize: MaterialTapTargetSize.padded,
              minimumSize: const Size(48, 48),
            ),
          ),
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '레벨 바꾸기',
            onPressed: () => unawaited(_pickSession()),
            icon: const Icon(Icons.grid_view_rounded),
          ),
          if (_ready)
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
              title: '시계 읽기',
              correct: _correct,
              total: _sessionTotal,
              showScore: true,
              onAgain: _again,
              onLeave: () => leaveEarlyMathPlay(context),
            )
          : problem == null
          ? const SizedBox.expand()
          : SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final clock = _ClockPane(
                    problem: problem,
                    hands: _hands,
                    moving: _moving,
                    answered: _answered,
                    showGuides: _guides,
                  );
                  final question = AnnexChoiceFontScope(
                    child: _ClockQuestion(
                      problem: problem,
                      line: _line(problem),
                      selected: _selected,
                      answered: _answered,
                      moving: _moving,
                      isLast: _isLast,
                      onChoose: _choose,
                      onReplay: () => _speakProblem(problem),
                      onNext: _next,
                    ),
                  );
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      key: const Key('early-math-clock-split'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: clock),
                        const SizedBox(width: 12),
                        Expanded(child: question),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _ClockPane extends StatelessWidget {
  const _ClockPane({
    required this.problem,
    required this.hands,
    required this.moving,
    required this.answered,
    required this.showGuides,
  });

  final EarlyMathClockProblem problem;
  final AnimationController hands;
  final bool moving;
  final bool answered;
  final bool showGuides;

  double get _minutes {
    final t = answered ? 1.0 : (moving ? hands.value : 0.0);
    return clockHandMinutes(
      start: problem.start,
      addHours: problem.addHours,
      addMinutes: problem.addMinutes,
      t: t,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: hands,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final room = math.min(constraints.maxWidth, constraints.maxHeight);
            final side = room.isFinite ? room.clamp(48.0, 460.0) : 280.0;
            return Center(
              child: SizedBox(
                key: ValueKey(
                  'early-math-clock-shown-${problem.start.hour}-${problem.start.minute}',
                ),
                width: side,
                height: side,
                child: KeyedSubtree(
                  key: ValueKey(
                    showGuides
                        ? 'early-math-clock-guides-on'
                        : 'early-math-clock-guides-off',
                  ),
                  child: CustomPaint(
                    key: const ValueKey('early-math-clock-face'),
                    painter: _ClockPainter(
                      minutes: _minutes,
                      showGuides: showGuides,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ClockQuestion extends StatelessWidget {
  const _ClockQuestion({
    required this.problem,
    required this.line,
    required this.selected,
    required this.answered,
    required this.moving,
    required this.isLast,
    required this.onChoose,
    required this.onReplay,
    required this.onNext,
  });

  final EarlyMathClockProblem problem;
  final String line;
  final ClockTime? selected;
  final bool answered;
  final bool moving;
  final bool isLast;
  final ValueChanged<ClockTime> onChoose;
  final VoidCallback onReplay;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final answeredOk = answered && selected == problem.answer;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD166), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 52,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: answered
                        ? (answeredOk
                              ? const Color(0xFF1F7555)
                              : const Color(0xFF8F4E27))
                        : const Color(0xFF80633C),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                children: [
                  for (var row = 0; row < 2; row++) ...[
                    if (row == 1) const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          for (var col = 0; col < 2; col++) ...[
                            if (col == 1) const SizedBox(width: 8),
                            Expanded(
                              child: _ClockChoice(
                                time: problem.choices[row * 2 + col],
                                answer: problem.answer,
                                selected: selected,
                                answered: answered,
                                enabled: !answered && !moving,
                                onTap: () =>
                                    onChoose(problem.choices[row * 2 + col]),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReplay,
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('다시 듣기'),
                    ),
                  ),
                  if (answered) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: onNext,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF25745B),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(isLast ? '결과 보기' : '다음'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClockChoice extends StatelessWidget {
  const _ClockChoice({
    required this.time,
    required this.answer,
    required this.selected,
    required this.answered,
    required this.enabled,
    required this.onTap,
  });

  final ClockTime time;
  final ClockTime answer;
  final ClockTime? selected;
  final bool answered;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAnswer = time == answer;
    final isSelected = selected == time;
    final correct = answered && isAnswer;
    final wrong = answered && isSelected && !isAnswer;
    final color = correct
        ? const Color(0xFFBCE8D7)
        : wrong
        ? const Color(0xFFFFD0C5)
        : isSelected
        ? const Color(0xFFCDEBFA)
        : const Color(0xFFFFE39A);
    return Material(
      key: ValueKey(
        isAnswer
            ? 'early-math-clock-answer-${time.hour}-${time.minute}'
            : 'early-math-clock-choice-${time.hour}-${time.minute}',
      ),
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected || correct
                  ? const Color(0xFF4A3212)
                  : const Color(0xFFFFD166),
              width: isSelected ? 3 : 2,
            ),
          ),
          child: Center(
            child: Text(
              time.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF4A3212),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClockLevelDialog extends StatelessWidget {
  const _ClockLevelDialog();

  @override
  Widget build(BuildContext context) {
    return AnnexChoiceFontScope(
      child: AlertDialog(
        backgroundColor: const Color(0xFFFFFCF4),
        title: const Text(
          '어느 레벨로 할까?',
          style: TextStyle(
            color: Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final level in EarlyMathClockLevel.values)
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 128,
                      minHeight: 72,
                    ),
                    child: Material(
                      color: const Color(0xFFFFE39A),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(level),
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFFFD166),
                              width: 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '레벨 ${level.number}',
                                  style: const TextStyle(
                                    color: Color(0xFF4A3212),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  level.blurb,
                                  style: const TextStyle(
                                    color: Color(0xFF80633C),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({required this.minutes, required this.showGuides});

  final double minutes;
  final bool showGuides;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // 보조선의 분 표시가 시계 바깥에 들어갈 수 있도록 가장자리에 여백을 둔다.
    final face = size.shortestSide / 2 * 0.80;
    canvas.drawCircle(center, face, Paint()..color = const Color(0xFFFFD166));
    canvas.drawCircle(
      center,
      face * 0.92,
      Paint()..color = const Color(0xFFFFFCF4),
    );
    canvas.drawCircle(
      center,
      face * 0.92,
      Paint()
        ..color = const Color(0xFF4A3212)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (var i = 0; i < 60; i++) {
      final angle = (i * 6 - 90) * math.pi / 180;
      final major = i % 5 == 0;
      final outer = face * 0.86;
      final inner = face * (major ? 0.74 : 0.80);
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * outer,
        center + dir * inner,
        Paint()
          ..color = const Color(
            0xFF4A3212,
          ).withValues(alpha: major ? 0.9 : 0.35)
          ..strokeWidth = major ? 3 : 1.2
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var n = 1; n <= 12; n++) {
      final angle = (n * 30 - 90) * math.pi / 180;
      final painter = TextPainter(
        text: TextSpan(
          text: '$n',
          style: TextStyle(
            color: const Color(0xFF4A3212),
            fontSize: face * 0.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (face * 0.60) -
          Offset(painter.width / 2, painter.height / 2);
      painter.paint(canvas, at);
    }
    _hand(
      canvas,
      center,
      face,
      minutes * 0.5,
      0.46,
      math.max(5, face * 0.045),
      const Color(0xFF4A3212),
    );
    _hand(
      canvas,
      center,
      face,
      minutes * 6,
      0.70,
      math.max(3, face * 0.026),
      const Color(0xFF1F6F8A),
    );
    canvas.drawCircle(
      center,
      face * 0.055,
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.drawCircle(
      center,
      face * 0.028,
      Paint()..color = const Color(0xFF4A3212),
    );
    if (!showGuides) return;
    for (var n = 1; n <= 12; n++) {
      final angle = (n * 30 - 90) * math.pi / 180;
      final guide = TextPainter(
        text: TextSpan(
          text: '${clockGuideMinute(n)}',
          style: TextStyle(
            color: const Color(0xFF1F6F8A),
            fontSize: face * 0.09,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final guideAt =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (face * 0.46) -
          Offset(guide.width / 2, guide.height / 2);
      guide.paint(canvas, guideAt);
    }
    _paintMinuteHints(canvas, center, face);
  }

  void _paintMinuteHints(Canvas canvas, Offset center, double face) {
    final currentMinute = minutes.round() % 60;
    final hints = clockMinuteHints(currentMinute);
    final blue = const Color(0xFF1976D2);
    final markerPaint = Paint()
      ..color = blue
      ..strokeWidth = math.max(2, face * 0.018)
      ..strokeCap = StrokeCap.round;

    for (final hint in hints) {
      final angle = (hint.clockMinute * 6 - 90) * math.pi / 180;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (face * 1.00),
        center + direction * (face * 1.09),
        markerPaint,
      );

      final label = TextPainter(
        text: TextSpan(
          text: '${hint.elapsed}',
          style: TextStyle(
            color: blue,
            fontSize: math.max(9, face * 0.085),
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelAt =
          center +
          direction * (face * 1.16) -
          Offset(label.width / 2, label.height / 2);
      label.paint(canvas, labelAt);
    }
  }

  void _hand(
    Canvas canvas,
    Offset center,
    double face,
    double degrees,
    double length,
    double width,
    Color color,
  ) {
    final angle = (degrees - 90) * math.pi / 180;
    final end =
        center + Offset(math.cos(angle), math.sin(angle)) * (face * length);
    canvas.drawLine(
      center,
      end,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) =>
      oldDelegate.minutes != minutes || oldDelegate.showGuides != showGuides;
}
