/// 미니게임 공용 「시간 도전」 틀.
///
/// 손전등 그림자놀이에서 시작한 구조를 모든 초등 과학 미니게임이 함께 쓴다.
///
/// - 가로 화면은 좌우 2단(약 45:55): 왼쪽 = 게임마다 다른 실험 무대,
///   오른쪽 = 미션 · 남은 시간 · 라운드 칩 · 보기 단추 · 시작/재도전 단추.
/// - 제한시간 안에 모든 라운드를 이어서 맞히면 걸린 시간으로 S·A·B 등급과 별을 준다.
/// - 오답은 감점 없이 짧게 흔들고 바로 다시 고르게 한다.
/// - 정답 연출 동안(약 0.6초)은 시계를 잠깐 멈춘다.
/// - 모든 타이머는 `dispose()`에서 취소한다.
///
/// 새 게임은 [ElemSciTimeSpec]과 왼쪽 무대·오른쪽 보기 단추 위젯만 만들어
/// [ElemSciTimeAttackBoard]에 끼우면 된다(초2~6 과학 미니게임에서도 재사용).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/minigames/elem_sci_game_shell.dart';

/// 시간 도전 등급(S/A/B). 따뜻한 칭호와 별 개수를 함께 가진다.
class ElemSciGrade {
  const ElemSciGrade(this.letter, this.title, this.emoji, this.stars, this.maxMs);

  final String letter;
  final String title;
  final String emoji;
  final int stars;

  /// 이 시간(ms) 이하로 끝내면 받는 등급.
  final int maxMs;
}

/// 게임 하나의 시간 도전 규칙.
class ElemSciTimeSpec {
  const ElemSciTimeSpec({
    required this.limitMs,
    required this.grades,
    required this.color,
    required this.mission,
    required this.principle,
    this.readyTip = '',
    this.flashMs = 600,
    this.tickMs = 50,
    this.cheer = '✨ 딱 맞았어요!',
  });

  /// 제한시간(ms).
  final int limitMs;

  /// 높은 등급부터(S, A, B). 마지막 등급의 [ElemSciGrade.maxMs]는 제한시간과 같다.
  final List<ElemSciGrade> grades;
  final Color color;

  /// 시작 전 미션 문장.
  final String mission;

  /// 끝난 뒤 한 줄로 되짚어 주는 과학 원리.
  final String principle;

  /// 시작 전 말풍선의 둘째 줄.
  final String readyTip;

  /// 정답 연출 시간(ms). 이 동안은 시계가 멈춘다.
  final int flashMs;
  final int tickMs;
  final String cheer;

  int get limitSeconds => limitMs ~/ 1000;

  /// 걸린 시간(ms)으로 등급을 정한다. 제한시간을 넘으면 null.
  ElemSciGrade? gradeFor(int ms) {
    for (final g in grades) {
      if (ms <= g.maxMs) return g;
    }
    return null;
  }

  static String seconds(int ms) => (ms / 1000).toStringAsFixed(1);
}

enum ElemSciTaPhase { ready, playing, done, timeout }

/// 무대·보기 위젯이 읽는 지금 상태.
class ElemSciTimeAttackView {
  const ElemSciTimeAttackView({
    required this.c,
    required this.spec,
    required this.phase,
    required this.elapsedMs,
    required this.flashing,
    required this.correctCount,
    required this.onPick,
  });

  final ElemSciGameController c;
  final ElemSciTimeSpec spec;
  final ElemSciTaPhase phase;
  final int elapsedMs;
  final bool flashing;

  /// 정답을 맞힐 때마다 늘어나는 번호(무대 애니메이션 시작 신호).
  final int correctCount;
  final ValueChanged<int> onPick;

  ElemSciGameRound get round => c.round;
  List<ElemSciGameOption> get options => c.options;
  bool get isReady => phase == ElemSciTaPhase.ready;
  bool get isDone => phase == ElemSciTaPhase.done;
  bool get canPick => phase == ElemSciTaPhase.playing && !flashing && !c.solved;

  /// 이번 판을 막 맞힌 상태(정답 연출 중이거나 마지막 판을 끝낸 뒤).
  bool get celebrating => c.solved;

  /// 지금까지 맞힌 판 수(이번 판을 맞혔다면 포함).
  int get solvedCount => c.index + (c.solved ? 1 : 0);

  bool wrongPicked(int i) => c.lastOk == false && c.lastPick == i;

  void pick(int i) => onPick(i);
}

typedef ElemSciTaBuilder = Widget Function(BuildContext context, ElemSciTimeAttackView v);

/// 시간 도전 보드: 좌우 2단 틀 + 시계 + 라운드 칩 + 등급.
class ElemSciTimeAttackBoard extends StatefulWidget {
  const ElemSciTimeAttackBoard({
    super.key,
    required this.c,
    required this.spec,
    required this.stage,
    required this.controls,
  });

  final ElemSciGameController c;
  final ElemSciTimeSpec spec;

  /// 왼쪽 실험 무대.
  final ElemSciTaBuilder stage;

  /// 오른쪽 보기 단추(도전 중에만 보인다).
  final ElemSciTaBuilder controls;

  @override
  State<ElemSciTimeAttackBoard> createState() => _ElemSciTimeAttackBoardState();
}

class _ElemSciTimeAttackBoardState extends State<ElemSciTimeAttackBoard> {
  static const _talkStyle = TextStyle(color: ElemSciColors.ink, fontSize: 19, height: 1.4, fontWeight: FontWeight.w700);
  static const _smallStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ElemSciColors.inkSoft);

  var _phase = ElemSciTaPhase.ready;
  var _elapsedMs = 0;
  var _flashLeft = 0;
  var _correctCount = 0;
  ElemSciGrade? _grade;
  Timer? _timer;

  ElemSciGameController get c => widget.c;
  ElemSciTimeSpec get spec => widget.spec;
  bool get _flashing => _flashLeft > 0;

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  ElemSciTimeAttackView get _view => ElemSciTimeAttackView(
    c: c,
    spec: spec,
    phase: _phase,
    elapsedMs: _elapsedMs,
    flashing: _flashing,
    correctCount: _correctCount,
    onPick: _pick,
  );

  /// 「도전 시작!」「다시 도전!」: 시간을 0으로 돌리고 1번째 판부터 시작한다.
  void _start() {
    _stopTimer();
    if (_phase != ElemSciTaPhase.ready) c.restart();
    setState(() {
      _phase = ElemSciTaPhase.playing;
      _elapsedMs = 0;
      _flashLeft = 0;
      _grade = null;
    });
    _timer = Timer.periodic(Duration(milliseconds: spec.tickMs), (_) => _tick());
  }

  void _tick() {
    if (!mounted) {
      _stopTimer();
      return;
    }
    if (_flashing) {
      _flashLeft -= spec.tickMs;
      if (_flashLeft <= 0) {
        _flashLeft = 0;
        c.next();
      }
      setState(() {});
      return;
    }
    _elapsedMs += spec.tickMs;
    if (_elapsedMs >= spec.limitMs) {
      _stopTimer();
      setState(() {
        _elapsedMs = spec.limitMs;
        _phase = ElemSciTaPhase.timeout;
      });
      return;
    }
    setState(() {});
  }

  void _pick(int i) {
    if (_phase != ElemSciTaPhase.playing || _flashing || c.solved) return;
    if (i != c.round.answer) {
      // 오답: 감점 없이 짧게 흔들고 바로 다시 고르게 한다.
      c.submit(false, picked: i);
      setState(() {});
      return;
    }
    _correctCount++;
    if (c.index + 1 >= c.rounds.length) {
      _stopTimer();
      final grade = spec.gradeFor(_elapsedMs) ?? spec.grades.last;
      c.starsOverride = grade.stars;
      c.summary = '${ElemSciTimeSpec.seconds(_elapsedMs)}초 만에 해냈어요! ${grade.letter}등급 ${grade.title}';
      c.submit(true, picked: i);
      setState(() {
        _grade = grade;
        _phase = ElemSciTaPhase.done;
      });
    } else {
      c.submit(true, picked: i);
      setState(() => _flashLeft = spec.flashMs);
    }
  }

  void _finish() {
    if (c.solved) c.next();
  }

  @override
  Widget build(BuildContext context) {
    final v = _view;
    return ElemSciSplit(
      leftFlex: 9,
      rightFlex: 11,
      left: _stage(context, v),
      right: _panel(context, v),
    );
  }

  // ---------------- 왼쪽: 실험 무대 ----------------

  Widget _stage(BuildContext context, ElemSciTimeAttackView v) {
    final glow = v.celebrating;
    final cover = _phase == ElemSciTaPhase.ready || _phase == ElemSciTaPhase.timeout;
    return AnimatedContainer(
      key: const ValueKey('elem-sci-ta-stage'),
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: glow ? ElemSciColors.good : Colors.transparent, width: 4),
        boxShadow: glow ? [BoxShadow(color: ElemSciColors.good.withValues(alpha: 0.45), blurRadius: 16)] : const [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(child: widget.stage(context, v)),
            if (cover)
              Positioned.fill(
                child: Container(
                  key: const ValueKey('elem-sci-ta-stage-cover'),
                  color: Colors.white.withValues(alpha: _phase == ElemSciTaPhase.ready ? 0.9 : 0.72),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _phase == ElemSciTaPhase.ready ? '🎮\n준비되면\n「도전 시작!」' : '⏰\n시간이 다 됐어요',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, height: 1.35, fontWeight: FontWeight.w900, color: spec.color),
                  ),
                ),
              ),
            if (v.celebrating)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Center(
                  child: ElemSciPop(
                    key: ValueKey('ta-ok-${c.index}-${c.tapCount}'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: ElemSciColors.goodFill, borderRadius: BorderRadius.circular(18)),
                      child: Text(
                        spec.cheer,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ElemSciColors.good),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- 오른쪽: 미션 · 시간 · 칩 · 보기 · 단추 ----------------

  Widget _panel(BuildContext context, ElemSciTimeAttackView v) {
    final String title;
    switch (_phase) {
      case ElemSciTaPhase.playing:
        title = c.round.prompt;
      case ElemSciTaPhase.done:
        title = '🎉 모두 해냈어요!';
      case ElemSciTaPhase.ready:
      case ElemSciTaPhase.timeout:
        title = spec.mission;
    }
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          key: const ValueKey('elem-sci-game-prompt'),
          style: const TextStyle(color: ElemSciColors.ink, fontSize: 23, height: 1.3, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        ..._content(context, v),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => ElemSciScrollPane(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: math.max(0.0, box.maxHeight - 18)),
                child: body,
              ),
            ),
          ),
        ),
        ..._actions(),
      ],
    );
  }

  List<Widget> _content(BuildContext context, ElemSciTimeAttackView v) {
    switch (_phase) {
      case ElemSciTaPhase.ready:
        return [
          ElemSciBubble(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '「도전 시작!」을 누르면 ${spec.limitSeconds}초가 시작돼요. ${c.rounds.length}판을 이어서 맞혀 봐요!',
                  style: _talkStyle,
                ),
                if (spec.readyTip.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(spec.readyTip, style: _talkStyle),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('빨리 끝낼수록 높은 등급!', style: _smallStyle),
          const SizedBox(height: 6),
          _gradeGuide(),
        ];
      case ElemSciTaPhase.playing:
        return [
          _timerCard(),
          const SizedBox(height: 8),
          _roundChips(),
          const SizedBox(height: 10),
          widget.controls(context, v),
          const SizedBox(height: 10),
          _feedbackCard(),
        ];
      case ElemSciTaPhase.done:
        return [_resultCard(), const SizedBox(height: 10), _feedbackCard()];
      case ElemSciTaPhase.timeout:
        return [_timeoutCard()];
    }
  }

  Widget _gradeGuide() {
    return Wrap(
      key: const ValueKey('elem-sci-ta-grade-guide'),
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final g in spec.grades)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: spec.color.withValues(alpha: 0.5), width: 2),
            ),
            child: Text(
              '${g.emoji} ${g.letter} ${g.maxMs ~/ 1000}초 이하',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: spec.color),
            ),
          ),
      ],
    );
  }

  Widget _timerCard() {
    final left = spec.limitMs - _elapsedMs;
    final urgent = left <= 8000;
    final color = urgent ? const Color(0xFFD84315) : spec.color;
    return Container(
      key: const ValueKey('elem-sci-ta-timer'),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('⏱️', style: TextStyle(fontSize: urgent ? 28 : 24)),
              const SizedBox(width: 8),
              Text(
                '${ElemSciTimeSpec.seconds(left)}초',
                key: const ValueKey('elem-sci-ta-time-left'),
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: color),
              ),
              const Spacer(),
              const Text('남은 시간', style: _smallStyle),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: left / spec.limitMs,
              minHeight: 10,
              color: color,
              backgroundColor: const Color(0xFFEDE7DC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundChips() {
    final total = c.rounds.length;
    return Row(
      key: const ValueKey('elem-sci-ta-rounds'),
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: _chip(i, total)),
        ],
      ],
    );
  }

  Widget _chip(int i, int total) {
    final done = i < c.index || (i == c.index && c.solved);
    final now = i == c.index && !done;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? ElemSciColors.goodFill : (now ? const Color(0xFFFFF3D6) : const Color(0xFFF1ECE2)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: done ? ElemSciColors.good : (now ? ElemSciColors.sun : const Color(0xFFE0D7C6)),
          width: 2.5,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          done ? '✅ ${i + 1}/$total' : '${i + 1}/$total',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
        ),
      ),
    );
  }

  /// 오답은 짧은 다시-고르기 안내, 정답은 칭찬과 까닭.
  Widget _feedbackCard() {
    final fb = c.feedback;
    if (fb == null) return const SizedBox(height: 4);
    final ok = fb.isCorrect;
    return ElemSciPop(
      key: ValueKey('fb-${c.index}-${c.tapCount}'),
      child: Container(
        key: const ValueKey('elem-sci-game-feedback'),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        decoration: BoxDecoration(
          color: ok ? ElemSciColors.goodFill : ElemSciColors.softFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ok ? ElemSciColors.good : ElemSciColors.soft, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ok ? '🎉 ${fb.title}' : fb.title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ok ? ElemSciColors.good : ElemSciColors.soft),
            ),
            Text(
              fb.body,
              style: const TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w700, color: ElemSciColors.ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard() {
    final g = _grade ?? spec.grades.last;
    final color = spec.color;
    return Container(
      key: const ValueKey('elem-sci-ta-result'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${ElemSciTimeSpec.seconds(_elapsedMs)}초',
            key: const ValueKey('elem-sci-ta-total-time'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: color),
          ),
          const Text('걸린 시간', textAlign: TextAlign.center, style: _smallStyle),
          const SizedBox(height: 6),
          Text(
            '${g.emoji} ${g.letter}등급',
            key: const ValueKey('elem-sci-ta-grade'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: color),
          ),
          Text(
            g.title,
            key: const ValueKey('elem-sci-ta-grade-title'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
          ),
          const SizedBox(height: 4),
          Center(child: ElemSciStarStamp(stars: g.stars, size: 38)),
          const SizedBox(height: 4),
          Text(
            spec.principle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.35, fontWeight: FontWeight.w700, color: ElemSciColors.inkSoft),
          ),
        ],
      ),
    );
  }

  Widget _timeoutCard() {
    return Container(
      key: const ValueKey('elem-sci-ta-timeout'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: ElemSciColors.softFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ElemSciColors.soft, width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '⏰ 시간 초과!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ElemSciColors.soft),
          ),
          const SizedBox(height: 8),
          Text(
            '${c.rounds.length}판 중 ${c.index}판을 맞혔어요. 괜찮아요! 천천히 다시 도전해 봐요.',
            textAlign: TextAlign.center,
            style: _talkStyle,
          ),
          const SizedBox(height: 6),
          Text(spec.principle, textAlign: TextAlign.center, style: _smallStyle),
        ],
      ),
    );
  }

  /// 오른쪽 아래에 고정되는 큰 단추들.
  List<Widget> _actions() {
    const gap = SizedBox(height: 8);
    switch (_phase) {
      case ElemSciTaPhase.ready:
        return [
          gap,
          ElemSciBigButton(
            key: const ValueKey('elem-sci-ta-start'),
            label: '도전 시작!',
            icon: Icons.play_arrow_rounded,
            color: spec.color,
            onPressed: _start,
          ),
        ];
      case ElemSciTaPhase.playing:
        return const [];
      case ElemSciTaPhase.timeout:
        return [
          gap,
          ElemSciBigButton(
            key: const ValueKey('elem-sci-ta-retry'),
            label: '다시 도전!',
            icon: Icons.refresh_rounded,
            color: spec.color,
            onPressed: _start,
          ),
        ];
      case ElemSciTaPhase.done:
        return [
          gap,
          Row(
            children: [
              Expanded(
                child: ElemSciBigButton(
                  key: const ValueKey('elem-sci-ta-retry'),
                  label: '다시 도전!',
                  icon: Icons.refresh_rounded,
                  color: const Color(0xFF8D8A94),
                  onPressed: _start,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElemSciBigButton(
                  key: const ValueKey('elem-sci-game-next'),
                  label: '결과 보기',
                  icon: Icons.arrow_forward_rounded,
                  color: spec.color,
                  onPressed: _finish,
                ),
              ),
            ],
          ),
        ];
    }
  }
}

/// 보기 단추 하나(흔들림·통통·정답 표시 포함). 모든 시간 도전 게임이 같이 쓴다.
class ElemSciTaChoice extends StatelessWidget {
  const ElemSciTaChoice({
    super.key,
    required this.v,
    required this.index,
    required this.color,
    this.height = 68,
    this.vertical = false,
    this.emojiSize = 34,
  });

  final ElemSciTimeAttackView v;
  final int index;
  final Color color;
  final double height;

  /// true면 그림 위·글자 아래(오감 단추), false면 그림 왼쪽·글자 오른쪽.
  final bool vertical;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    final o = v.options[index];
    final isAnswer = v.celebrating && index == v.round.answer;
    final label = Text(
      o.label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: vertical ? 19 : 20, fontWeight: FontWeight.w900, color: isAnswer ? ElemSciColors.good : color),
    );
    final emoji = ElemSciEmoji(o.emoji, size: emojiSize);
    return ElemSciShake(
      trigger: v.c.tapCount,
      active: v.wrongPicked(index),
      child: ElemSciBounce(
        trigger: v.c.tapCount,
        active: isAnswer,
        child: Material(
          color: isAnswer ? ElemSciColors.goodFill : Colors.white,
          borderRadius: BorderRadius.circular(22),
          elevation: 2,
          child: InkWell(
            key: ValueKey('elem-sci-game-opt-$index'),
            borderRadius: BorderRadius.circular(22),
            onTap: v.canPick ? () => v.pick(index) : null,
            child: Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: isAnswer ? ElemSciColors.good : color, width: 4),
              ),
              child: vertical
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [emoji, label])
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [emoji, const SizedBox(width: 8), Flexible(child: label)],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 지금까지 맞힌 판으로 모은 보기 이모지 목록(예: 찾은 단서). 상태 없이 [ElemSciTimeAttackView]에서 계산한다.
List<ElemSciGameRound> elemSciSolvedRounds(ElemSciTimeAttackView v) => v.c.rounds.take(v.solvedCount).toList();
