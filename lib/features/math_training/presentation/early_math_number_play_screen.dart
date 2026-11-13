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

/// 유치원 첫 단원: 숫자를 보고 듣고, 손가락 수와 연결하는 놀이.
class EarlyMathNumberPlayScreen extends ConsumerStatefulWidget {
  const EarlyMathNumberPlayScreen({super.key});

  @override
  ConsumerState<EarlyMathNumberPlayScreen> createState() =>
      _EarlyMathNumberPlayScreenState();
}

class _EarlyMathNumberPlayScreenState
    extends ConsumerState<EarlyMathNumberPlayScreen> {
  final _random = Random();
  var _mode = _NumberPlayMode.numberCards;
  var _target = 1;
  var _pictureChoices = const <int>[1, 2, 3, 4];
  int? _selected;
  var _answered = false;
  var _question = 1;
  var _correct = 0;
  var _sessionTotal = 10;
  var _finished = false;
  var _difficultyMax = 5;
  var _modePickerShown = false;

  /// 손가락 그림과 그림 이모지는 1부터 5까지다.
  /// 숫자 카드만 난이도에 따라 그 위로 올라간다.
  int get _roundMax {
    final cap = _mode == _NumberPlayMode.numberCards ? _difficultyMax : 5;
    return cap < 1 ? 1 : cap;
  }

  @override
  void initState() {
    super.initState();
    _pictureChoices = earlyMathPictureChoices(
      target: _target,
      max: _roundMax,
      random: _random,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadDifficulty());
      unawaited(_showModePicker());
    });
  }

  Future<void> _showModePicker() async {
    if (!mounted || _modePickerShown) return;
    _modePickerShown = true;
    final selected = await showDialog<_NumberPlayMode>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const _NumberPlayModeDialog(),
    );
    if (!mounted || selected == null) return;
    final count = await showEarlyMathCountDialog(context);
    if (!mounted || count == null) return;
    setState(() {
      _mode = selected;
      _sessionTotal = count;
      _question = 1;
      _correct = 0;
      _finished = false;
      _startRound(avoidCurrent: false);
    });
    unawaited(_loadDifficulty());
    unawaited(_speakTarget());
  }

  String get _activityId => switch (_mode) {
    _NumberPlayMode.numberCards => 'number_cards',
    _NumberPlayMode.fingers => 'finger_count',
    _NumberPlayMode.sameCount => 'same_count',
    _NumberPlayMode.numberPicture => 'number_picture',
  };

  Future<void> _loadDifficulty() async {
    final repo = await EarlyMathProgressRepository.create();
    if (!mounted) return;
    setState(() => _difficultyMax = repo.difficultyMax(_activityId));
  }

  Future<void> _speak(String text) {
    return ref.read(wordTtsServiceProvider).speakKorean(text, rate: 0.38);
  }

  Future<void> _speakTarget() {
    final prompt = switch (_mode) {
      _NumberPlayMode.numberCards => '숫자 $_target',
      _NumberPlayMode.fingers => '손가락을 세어 보고 숫자를 골라 봐',
      _NumberPlayMode.sameCount => '같은 개수의 그림을 찾아 봐',
      _NumberPlayMode.numberPicture => '숫자 $_target개인 그림을 찾아 봐',
    };
    return _speak(prompt);
  }

  void _choose(int value) {
    if (_answered) return;
    if (_selected == value) {
      _check();
      return;
    }
    setState(() => _selected = value);
    // 선택한 숫자의 이름을 먼저 들려주어 글자를 몰라도 확인할 수 있게 한다.
    unawaited(_speak('$value'));
  }

  void _check() {
    final selected = _selected;
    if (selected == null || _answered) return;
    final correct = selected == _target;
    setState(() {
      _answered = true;
      if (correct) _correct++;
    });
    playQuizAnswerSound(ref, correct);
    unawaited(
      EarlyMathProgressRepository.create().then((repo) async {
        await repo.recordAnswer(activityId: _activityId, correct: correct);
        final max = repo.difficultyMax(_activityId);
        if (mounted && max != _difficultyMax) {
          setState(() => _difficultyMax = max);
        }
      }),
    );
    unawaited(_speak(correct ? '참 잘했어' : '다시 천천히 세어 보자'));
  }

  void _startRound({required bool avoidCurrent}) {
    _target = rollEarlyMathTarget(
      _random,
      _roundMax,
      avoid: avoidCurrent ? _target : null,
    );
    _pictureChoices = earlyMathPictureChoices(
      target: _target,
      max: _roundMax,
      random: _random,
    );
    _selected = null;
    _answered = false;
  }

  bool get _isLast => _question >= _sessionTotal;

  void _next() {
    if (_isLast) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _startRound(avoidCurrent: true);
      _question++;
    });
    unawaited(_speakTarget());
  }

  void _again() {
    setState(() {
      _finished = false;
      _question = 1;
      _correct = 0;
      _startRound(avoidCurrent: false);
    });
    unawaited(_speakTarget());
  }

  @override
  Widget build(BuildContext context) {
    final isFinger = _mode == _NumberPlayMode.fingers;
    final isSameCount = _mode == _NumberPlayMode.sameCount;
    final isNumberPicture = _mode == _NumberPlayMode.numberPicture;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD166),
        foregroundColor: const Color(0xFF4A3212),
        title: const Text(
          '숫자와 친해지기',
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
                '$_correct / ${_question - 1}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: _finished
          ? EarlyMathResultView(
              title: '숫자와 친해지기',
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
                  final question = _QuestionPane(
                    target: _target,
                    speak: _speak,
                    isFinger: isFinger,
                    isSameCount: isSameCount,
                    isNumberPicture: isNumberPicture,
                  );
                  final answer = _AnswerPane(
                    mode: _mode,
                    target: _target,
                    difficultyMax: _roundMax,
                    pictureChoices: _pictureChoices,
                    selected: _selected,
                    answered: _answered,
                    choose: _choose,
                    emoji: _emojiFor(_target.clamp(1, 5)),
                  );
                  final showBanner =
                      constraints.maxHeight >= 680 &&
                      constraints.maxWidth >= 720;
                  return EarlyMathPlayFrameScope(
                    frame: frame,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        frame.gutter,
                        showBanner ? 12 : 8,
                        frame.gutter,
                        8,
                      ),
                      child: Column(
                        children: [
                          if (showBanner) ...[
                            Text(
                              '보고, 듣고, 손가락으로 세어 봐!',
                              style: TextStyle(
                                color: const Color(0xFF4A3212),
                                fontSize: frame.text(22),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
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
                                  key: const Key('early-math-number-split'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: question),
                                    SizedBox(width: frame.px(12)),
                                    Expanded(child: answer),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 36,
                            child: Center(
                              child: _selected != null && !_answered
                                  ? const EarlyMathSecondTapHint()
                                  : const SizedBox.shrink(),
                            ),
                          ),
                          SizedBox(
                            height: 48,
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _answered
                                  ? _next
                                  : (_selected == null ? null : _check),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF25745B),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.zero,
                              ),
                              child: Text(
                                _answered
                                    ? (_isLast ? '결과 보기' : '다음 숫자')
                                    : '정답 확인',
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

class _QuestionPane extends StatelessWidget {
  const _QuestionPane({
    required this.target,
    required this.speak,
    required this.isFinger,
    required this.isSameCount,
    required this.isNumberPicture,
  });

  final int target;
  final Future<void> Function(String) speak;
  final bool isFinger;
  final bool isSameCount;
  final bool isNumberPicture;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final art = isFinger
        ? _FingerHand(count: target)
        : isSameCount
        ? _PictureGroup(count: target, emoji: _emojiFor(target))
        : _NumberTile(
            value: target,
            onTap: () => unawaited(speak('숫자 $target')),
          );
    return Column(
      children: [
        Text(
          isFinger
              ? '손가락을 보고 숫자를 찾아 봐'
              : isSameCount
              ? '기준 그림과 같은 개수를 찾아 봐'
              : isNumberPicture
              ? '숫자와 그림을 연결해 봐'
              : '이 숫자를 찾아 봐',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFF80633C),
            fontSize: frame.text(17),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: Center(child: art)),
        SizedBox(
          height: 40,
          child: IconButton(
            tooltip: '문제 다시 듣기',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            onPressed: () =>
                unawaited(speak(isFinger ? '손가락을 세어 보자' : '숫자 $target')),
            icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF25745B)),
          ),
        ),
      ],
    );
  }
}

class _AnswerPane extends StatelessWidget {
  const _AnswerPane({
    required this.mode,
    required this.target,
    required this.difficultyMax,
    required this.pictureChoices,
    required this.selected,
    required this.answered,
    required this.choose,
    required this.emoji,
  });

  final _NumberPlayMode mode;
  final int target;
  final int difficultyMax;
  final List<int> pictureChoices;
  final int? selected;
  final bool answered;
  final ValueChanged<int> choose;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final pictureMode =
        mode == _NumberPlayMode.sameCount ||
        mode == _NumberPlayMode.numberPicture;
    return AnnexChoiceScale(
      builder: (context, scale) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                Text(
                  pictureMode ? '알맞은 그림을 골라 봐' : '알맞은 숫자를 골라 봐',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF4A3212),
                    fontSize: frame.text(18),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, choiceConstraints) {
                      if (pictureMode) {
                        return _PictureChoices(
                          target: target,
                          choices: pictureChoices,
                          selected: selected,
                          answered: answered,
                          onTap: choose,
                          numberPicture: mode == _NumberPlayMode.numberPicture,
                          emoji: emoji,
                        );
                      }
                      final gap = frame.px(10);
                      final preferred = annexChoiceBox(
                        frame.fit(62, choiceConstraints.maxWidth),
                        scale,
                        choiceConstraints.maxWidth,
                      );
                      final columns = max(
                        1,
                        ((choiceConstraints.maxWidth + gap) / (preferred + gap))
                            .floor(),
                      ).clamp(1, difficultyMax);
                      final rows = (difficultyMax / columns).ceil();
                      final byHeight = choiceConstraints.maxHeight.isFinite
                          ? (choiceConstraints.maxHeight - gap * (rows - 1)) /
                                rows
                          : preferred;
                      final box = min(preferred, max(36.0, byHeight));
                      return Align(
                        alignment: Alignment.center,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (var value = 1; value <= difficultyMax; value++)
                              _AnswerNumber(
                                key: ValueKey('early-math-answer-$value'),
                                value: value,
                                box: box,
                                selected: selected == value,
                                correct: answered && value == target,
                                wrong:
                                    answered &&
                                    selected == value &&
                                    value != target,
                                onTap: () => choose(value),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _NumberPlayModeDialog extends StatelessWidget {
  const _NumberPlayModeDialog();

  @override
  Widget build(BuildContext context) {
    final tileHeight = MediaQuery.sizeOf(context).shortestSide >= 600
        ? 170.0
        : 132.0;
    const items = [
      (
        _NumberPlayMode.numberCards,
        '숫자 카드',
        '숫자를 보고 이름을 들어 봐요',
        Icons.looks_one_rounded,
      ),
      (
        _NumberPlayMode.fingers,
        '손가락 세기',
        '손가락 수와 숫자를 연결해요',
        Icons.pan_tool_alt_rounded,
      ),
      (
        _NumberPlayMode.sameCount,
        '같은 개수',
        '같은 수의 그림을 찾아요',
        Icons.grid_3x3_rounded,
      ),
      (
        _NumberPlayMode.numberPicture,
        '숫자와 그림',
        '숫자와 그림을 이어 봐요',
        Icons.extension_rounded,
      ),
    ];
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
          width: 360,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in items)
                SizedBox(
                  width: 170,
                  height: tileHeight,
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
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item.$4,
                                color: const Color(0xFF25745B),
                                size: 28,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.$2,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF4A3212),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.$3,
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
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _NumberPlayMode { numberCards, fingers, sameCount, numberPicture }

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.value, required this.onTap});
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final byWidth = frame.fit(150, constraints.maxWidth, fraction: 0.72);
        final byHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : byWidth;
        final size = min(byWidth, byHeight);
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(size),
          child: Container(
            key: const Key('early-math-number-tile'),
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFDDF4FF),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$value',
              style: TextStyle(
                color: const Color(0xFF165F9C),
                fontSize: size * (92 / 150),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FingerHand extends StatelessWidget {
  const _FingerHand({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    final handAsset = 'assets/image/early_math/hand_${_handName(count)}.webp';
    return LayoutBuilder(
      builder: (context, constraints) {
        final byWidth = frame.fit(150, constraints.maxWidth, fraction: 0.72);
        final byHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : byWidth;
        final size = min(byWidth, byHeight);
        return SizedBox(
          width: size,
          height: size,
          child: Image.asset(
            handAsset,
            width: size,
            height: size,
            fit: BoxFit.contain,
            cacheWidth: frame.scale <= 1
                ? 256
                : (size * 2).round().clamp(256, 768),
            filterQuality: FilterQuality.low,
          ),
        );
      },
    );
  }

  String _handName(int value) => switch (value) {
    1 => 'one',
    2 => 'two',
    3 => 'three',
    4 => 'four',
    _ => 'five',
  };
}

class _AnswerNumber extends StatelessWidget {
  const _AnswerNumber({
    super.key,
    required this.value,
    required this.box,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });
  final int value;
  final double box;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? const Color(0xFF25745B)
        : wrong
        ? const Color(0xFFE38B74)
        : selected
        ? const Color(0xFF65B6E8)
        : const Color(0xFFFFE39A);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(box * (18 / 62)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: box,
        height: box,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(box * (18 / 62)),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Text(
          '$value',
          style: TextStyle(
            color: const Color(0xFF4A3212),
            fontSize: box * (28 / 62),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

String _emojiFor(int value) => const ['🍎', '⭐', '🐰', '🦋', '🌼'][value - 1];

/// 1부터 [max] 사이에서 다음 문제 숫자를 고른다.
/// [avoid]가 있으면 그 숫자는 바로 다시 나오지 않는다.
int rollEarlyMathTarget(Random random, int max, {int? avoid}) {
  final upper = max < 1 ? 1 : max;
  if (upper == 1) return 1;
  var next = random.nextInt(upper) + 1;
  if (avoid != null && next == avoid) {
    next = next == upper ? 1 : next + 1;
  }
  return next;
}

/// 정답 그림이 항상 첫 칸에 오지 않도록 보기를 섞는다.
List<int> earlyMathPictureChoices({
  required int target,
  required int max,
  required Random random,
}) {
  final upper = max < target ? target : max;
  final pool = <int>[
    for (var value = 1; value <= upper; value++)
      if (value != target) value,
  ];
  pool.shuffle(random);
  final choices = <int>[target, ...pool.take(3)];
  choices.shuffle(random);
  return choices;
}

class _PictureGroup extends StatelessWidget {
  const _PictureGroup({required this.count, required this.emoji});
  final int count;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final byWidth = frame.fit(34, constraints.maxWidth, fraction: 0.34);
        final lines = count <= 3 ? 1.2 : 2.4;
        final byHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight / lines
            : byWidth;
        final mark = min(byWidth, byHeight);
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: frame.px(7),
          runSpacing: frame.px(4),
          children: [
            for (var index = 0; index < count; index++)
              Text(emoji, style: TextStyle(fontSize: mark)),
          ],
        );
      },
    );
  }
}

class _PictureChoices extends StatelessWidget {
  const _PictureChoices({
    required this.target,
    required this.choices,
    required this.selected,
    required this.answered,
    required this.onTap,
    required this.numberPicture,
    required this.emoji,
  });

  final int target;
  final List<int> choices;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onTap;
  final bool numberPicture;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final frame = EarlyMathPlayFrameScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = frame.px(8);
        final cellWidth = max(1.0, (constraints.maxWidth - gap) / 2);
        final cellHeight = constraints.maxHeight.isFinite
            ? max(1.0, (constraints.maxHeight - gap) / 2)
            : cellWidth / 1.05;
        final aspect = (cellWidth / cellHeight).clamp(0.55, 1.8);
        return GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: gap,
          mainAxisSpacing: gap,
          childAspectRatio: aspect,
          children: [
            for (final value in choices.take(4))
              _PictureChoiceCard(
                count: value,
                emoji: numberPicture ? _emojiFor(value.clamp(1, 5)) : emoji,
                selected: selected == value,
                correct: answered && value == target,
                wrong: answered && selected == value && value != target,
                onTap: () => onTap(value),
              ),
          ],
        );
      },
    );
  }
}

class _PictureChoiceCard extends StatelessWidget {
  const _PictureChoiceCard({
    required this.count,
    required this.emoji,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });
  final int count;
  final String emoji;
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
        : const Color(0xFFFFF3C8);
    return InkWell(
      key: ValueKey('early-math-picture-$count'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(frame.px(18)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.all(frame.px(8)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: _PictureGroup(count: count, emoji: emoji),
      ),
    );
  }
}
