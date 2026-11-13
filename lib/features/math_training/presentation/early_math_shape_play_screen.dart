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

/// 유치원 네 번째 단원: 모양과 위치를 몸으로 익히는 놀이.
class EarlyMathShapePlayScreen extends ConsumerStatefulWidget {
  const EarlyMathShapePlayScreen({super.key});

  @override
  ConsumerState<EarlyMathShapePlayScreen> createState() =>
      _EarlyMathShapePlayScreenState();
}

class _EarlyMathShapePlayScreenState
    extends ConsumerState<EarlyMathShapePlayScreen> {
  final _random = Random();
  final _shapes = const ['동그라미', '세모', '네모'];
  var _targetShape = '동그라미';
  var _targetPosition = '위';
  var _mode = _ShapeMode.findShape;
  String? _selected;
  var _answered = false;
  var _correct = 0;
  var _sessionTotal = 10;
  var _index = 0;
  var _finished = false;
  var _modePickerShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_showModePicker());
    });
  }

  Future<void> _showModePicker() async {
    if (!mounted || _modePickerShown) return;
    _modePickerShown = true;
    final selected = await showDialog<_ShapeMode>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ShapeModeDialog(),
    );
    if (!mounted || selected == null) return;
    final count = await showEarlyMathCountDialog(context);
    if (!mounted || count == null) return;
    setState(() {
      _mode = selected;
      _sessionTotal = count;
      _index = 0;
      _correct = 0;
      _finished = false;
      _roll(avoidCurrent: false);
    });
    unawaited(_speak(_prompt));
  }

  String get _prompt => _mode == _ShapeMode.findShape
      ? '동그라미, 세모, 네모 중에서 찾아 봐'
      : '위, 아래, 왼쪽, 오른쪽, 중앙 중에서 찾아 봐';

  Future<void> _speak(String text) =>
      ref.read(wordTtsServiceProvider).speakKorean(text, rate: 0.38);

  void _choose(String value) {
    if (_answered) return;
    if (_selected == value) {
      _check();
      return;
    }
    setState(() => _selected = value);
    unawaited(_speak(value));
  }

  void _check() {
    if (_selected == null || _answered) return;
    final answer = _mode == _ShapeMode.findShape
        ? _targetShape
        : _targetPosition;
    final ok = _selected == answer;
    setState(() {
      _answered = true;
      if (ok) _correct++;
    });
    playQuizAnswerSound(ref, ok);
    unawaited(_speak(ok ? '맞았어' : '다시 살펴보자'));
    if (ok) {
      unawaited(
        EarlyMathProgressRepository.create().then((repo) {
          return repo.markCompleted(
            unitId: 'early-number-04',
            activityId: _mode.name,
          );
        }),
      );
    }
  }

  static const _positions = ['위', '아래', '왼쪽', '오른쪽', '중앙'];

  void _roll({required bool avoidCurrent}) {
    _targetShape = rollEarlyMathLabel(
      _random,
      _shapes,
      avoid: avoidCurrent ? _targetShape : null,
    );
    _targetPosition = rollEarlyMathLabel(
      _random,
      _positions,
      avoid: avoidCurrent ? _targetPosition : null,
    );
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
    unawaited(_speak(_prompt));
  }

  void _again() {
    setState(() {
      _finished = false;
      _index = 0;
      _correct = 0;
      _roll(avoidCurrent: false);
    });
    unawaited(_speak(_prompt));
  }

  @override
  Widget build(BuildContext context) {
    final isShape = _mode == _ShapeMode.findShape;
    final answer = isShape ? _targetShape : _targetPosition;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD166),
        foregroundColor: const Color(0xFF4A3212),
        title: const Text(
          '모양과 위치 놀이',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '놀이 바꾸기',
            onPressed: () {
              _modePickerShown = false;
              unawaited(_showModePicker());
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
              title: '모양과 위치 놀이',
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
                  final question = _ShapeQuestionPane(
                    isShape: isShape,
                    shape: _targetShape,
                    position: _targetPosition,
                    onSpeak: (label) => unawaited(_speak(label)),
                  );
                  final choices = _ShapeAnswerPane(
                    mode: _mode,
                    answer: answer,
                    selected: _selected,
                    answered: _answered,
                    shapes: _shapes,
                    choose: _choose,
                    check: _check,
                    next: _next,
                    isLast: _isLast,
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
                            '모양과 위치를 찾아 봐!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF4A3212),
                              fontSize: frame.text(22),
                              fontWeight: FontWeight.w900,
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
                                  key: const Key('early-math-shape-split'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: question),
                                    SizedBox(width: frame.px(12)),
                                    Expanded(child: choices),
                                  ],
                                ),
                              ),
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

enum _ShapeMode { findShape, findPosition }

/// 모양과 위치 이름 중에서 다음 문제의 정답을 고른다.
/// [avoid]가 있으면 그 이름은 바로 다시 나오지 않는다.
String rollEarlyMathLabel(Random random, List<String> values, {String? avoid}) {
  if (values.isEmpty) return '';
  if (values.length == 1) return values.first;
  var next = values[random.nextInt(values.length)];
  if (avoid != null && next == avoid) {
    final index = values.indexOf(next);
    final safeIndex = index < 0 ? 0 : index;
    next = values[(safeIndex + 1) % values.length];
  }
  return next;
}

class _ShapeModeDialog extends StatelessWidget {
  const _ShapeModeDialog();

  @override
  Widget build(BuildContext context) {
    return AnnexChoiceFontScope(
      child: AlertDialog(
        backgroundColor: const Color(0xFFFFFCF4),
        title: const Text(
          '어떤 놀이를 해 볼까?',
          style: TextStyle(
            color: Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 156),
              child: const IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ModeCard(
                        title: '모양 찾기',
                        icon: '▲',
                        description: '알맞은 모양을 찾아요',
                        mode: _ShapeMode.findShape,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _ModeCard(
                        title: '위치 찾기',
                        icon: '⭐',
                        description: '위·아래·왼쪽·오른쪽·중앙을 찾아요',
                        mode: _ShapeMode.findPosition,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.icon,
    required this.description,
    required this.mode,
  });

  final String title;
  final String icon;
  final String description;
  final _ShapeMode mode;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFE39A),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => Navigator.of(context).pop(mode),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFD166), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  icon,
                  style: const TextStyle(
                    color: Color(0xFF25745B),
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF4A3212),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF80633C),
                    fontSize: 11,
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

class _ShapeQuestionPane extends StatelessWidget {
  const _ShapeQuestionPane({
    required this.isShape,
    required this.shape,
    required this.position,
    required this.onSpeak,
  });
  final bool isShape;
  final String shape;
  final String position;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return Column(
      children: [
        Text(
          isShape ? '알맞은 모양을 찾아 봐' : '별의 위치를 찾아 봐',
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
          child: isShape
              ? _ShapeScene(shape: shape)
              : _PositionCross(position: position, onSpeak: onSpeak),
        ),
      ],
    );
  }
}

class _ShapeAnswerPane extends StatelessWidget {
  const _ShapeAnswerPane({
    required this.mode,
    required this.answer,
    required this.selected,
    required this.answered,
    required this.shapes,
    required this.choose,
    required this.check,
    required this.next,
    required this.isLast,
  });
  final _ShapeMode mode;
  final String answer;
  final String? selected;
  final bool answered;
  final List<String> shapes;
  final ValueChanged<String> choose;
  final VoidCallback check;
  final VoidCallback next;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final findingShape = mode == _ShapeMode.findShape;
    final ok = selected == answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: findingShape
                ? Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final choice in shapes)
                        _Choice(
                          label: choice,
                          selected: selected == choice,
                          correct: answered && choice == answer,
                          wrong:
                              answered &&
                              selected == choice &&
                              choice != answer,
                          onTap: () => choose(choice),
                        ),
                    ],
                  )
                : _PositionChoiceGrid(
                    answer: answer,
                    selected: selected,
                    answered: answered,
                    onTap: choose,
                  ),
          ),
        ),
        SizedBox(
          height: 44,
          child: !answered && selected != null
              ? const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: EarlyMathSecondTapHint(),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(
          height: 44,
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: answered ? next : (selected == null ? null : check),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF25745B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(answered ? (isLast ? '결과 보기' : '다음') : '정답 확인'),
            ),
          ),
        ),
        SizedBox(
          height: 32,
          child: answered
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    ok ? '정답이야!' : '괜찮아. 다시 찾아 보자.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: ok
                          ? const Color(0xFF1F7555)
                          : const Color(0xFF8F4E27),
                      fontSize: frame.text(15),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ShapeScene extends StatelessWidget {
  const _ShapeScene({required this.shape});
  final String shape;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final pane = constraints.maxWidth;
        final avail = constraints.maxHeight;
        var boxW = pane.isFinite
            ? min(pane * 0.92, frame.px(240))
            : frame.px(240);
        var boxH = boxW * (130 / 240);
        if (avail.isFinite && boxH > avail && avail > 0) {
          boxH = avail;
          boxW = min(boxW, boxH * (240 / 130));
          if (pane.isFinite) boxW = min(boxW, pane * 0.92);
          boxH = boxW * (130 / 240);
        }
        return Center(
          child: SizedBox(
            width: boxW,
            height: boxH,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  key: const Key('early-math-shape-scene'),
                  width: boxW,
                  height: boxH,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F8FF),
                    borderRadius: BorderRadius.circular(frame.px(20)),
                    border: Border.all(
                      color: const Color(0xFFB7D8EE),
                      width: 2,
                    ),
                  ),
                ),
                _ShapeIcon(
                  key: ValueKey('early-math-shape-target-$shape'),
                  shape: shape,
                  fontSize: boxH * (72 / 130),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 위치 보기는 2행 3열이다. 마지막 칸은 비워 둔다.
const _positionRows = <List<String>>[
  ['위', '왼쪽', '오른쪽'],
  ['아래', '중앙', ''],
];

class _PositionChoiceGrid extends StatelessWidget {
  const _PositionChoiceGrid({
    required this.answer,
    required this.selected,
    required this.answered,
    required this.onTap,
  });

  final String answer;
  final String? selected;
  final bool answered;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return Column(
      children: [
        for (final row in _positionRows) ...[
          Row(
            children: [
              for (final label in row)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(frame.px(4)),
                    child: label.isEmpty
                        ? SizedBox(height: frame.px(48))
                        : _Choice(
                            label: label,
                            selected: selected == label,
                            correct: answered && label == answer,
                            wrong:
                                answered &&
                                selected == label &&
                                label != answer,
                            onTap: () => onTap(label),
                            expand: true,
                          ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

const _positionSpots = <(String, Alignment)>[
  ('위', Alignment(0, -0.72)),
  ('아래', Alignment(0, 0.72)),
  ('왼쪽', Alignment(-0.72, 0)),
  ('오른쪽', Alignment(0.72, 0)),
  ('중앙', Alignment.center),
];

class _PositionCross extends StatelessWidget {
  const _PositionCross({required this.position, required this.onSpeak});

  final String position;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final pane = constraints.maxWidth;
        var side = pane.isFinite
            ? min(pane * 0.92, frame.px(220))
            : frame.px(220);
        if (constraints.maxHeight.isFinite) {
          side = min(side, constraints.maxHeight);
        }
        final star = side * 0.22;
        final spot = side * 0.32;
        return Center(
          child: SizedBox(
            key: const Key('early-math-position-cross'),
            width: side,
            height: side,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(side, side),
                  painter: const _CrossPainter(),
                ),
                Align(
                  alignment: switch (position) {
                    '위' => const Alignment(0, -0.72),
                    '아래' => const Alignment(0, 0.72),
                    '왼쪽' => const Alignment(-0.72, 0),
                    '오른쪽' => const Alignment(0.72, 0),
                    _ => Alignment.center,
                  },
                  child: Text(
                    '⭐',
                    key: ValueKey('early-math-position-target-$position'),
                    style: TextStyle(fontSize: star),
                  ),
                ),
                for (final spotInfo in _positionSpots)
                  Align(
                    alignment: spotInfo.$2,
                    child: Semantics(
                      button: true,
                      label: spotInfo.$1,
                      child: InkWell(
                        key: ValueKey(
                          'early-math-position-spot-${spotInfo.$1}',
                        ),
                        onTap: () => onSpeak(spotInfo.$1),
                        borderRadius: BorderRadius.circular(spot / 2),
                        child: SizedBox(width: spot, height: spot),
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
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final arm = size.width * 0.36;
    final radius = Radius.circular(arm * 0.28);
    final vertical = RRect.fromRectAndRadius(
      Rect.fromLTWH((size.width - arm) / 2, 2, arm, size.height - 4),
      radius,
    );
    final horizontal = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, (size.height - arm) / 2, size.width - 4, arm),
      radius,
    );
    final cross = Path.combine(
      PathOperation.union,
      Path()..addRRect(vertical),
      Path()..addRRect(horizontal),
    );
    canvas.drawPath(cross, Paint()..color = const Color(0xFFF2F8FF));
    canvas.drawPath(
      cross,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF7EB6D8),
    );
  }

  @override
  bool shouldRepaint(covariant _CrossPainter oldDelegate) => false;
}

class _ShapeIcon extends StatelessWidget {
  const _ShapeIcon({super.key, required this.shape, required this.fontSize});
  final String shape;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Text(
    shape == '동그라미'
        ? '●'
        : shape == '세모'
        ? '▲'
        : '■',
    style: TextStyle(color: const Color(0xFF165F9C), fontSize: fontSize),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
    this.expand = false,
  });
  final String label;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback onTap;
  final bool expand;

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
        width: expand ? double.infinity : null,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: frame.px(8),
          vertical: frame.px(13),
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(frame.px(16)),
        ),
        child: Text(
          label,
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
