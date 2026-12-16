/// 미니게임 공용 진행기와 화면 틀.
///
/// 판 진행·연속 정답(콤보)·칭찬/힌트·별 도장·읽어주기를 맡고,
/// 판 그림과 손놀림은 게임마다 다른 보드 위젯이 맡는다.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';

enum ElemSciGameFeedbackKind { correct, retry, reveal }

class ElemSciGameFeedback {
  const ElemSciGameFeedback(this.kind, this.title, this.body);

  final ElemSciGameFeedbackKind kind;
  final String title;
  final String body;

  bool get isCorrect => kind == ElemSciGameFeedbackKind.correct;
  bool get canGoNext => kind != ElemSciGameFeedbackKind.retry;
  String get spoken => '$title $body';
}

class ElemSciGameController extends ChangeNotifier {
  ElemSciGameController(this.game, {Random? random})
    : _random = random ?? Random(),
      rounds = const [] {
    restart();
  }

  final ElemScienceMiniGame game;
  final Random _random;
  List<ElemSciGameRound> rounds;
  var index = 0;
  var firstTry = 0;
  var combo = 0;
  var bestCombo = 0;
  var wrongThisRound = 0;
  var sparkle = 0;
  var finished = false;

  /// 보드가 직접 정하는 별 개수(예: 시간 도전 등급). 없으면 첫 시도 정답 수로 센다.
  int? starsOverride;

  /// 보드가 직접 정하는 마무리 한 줄(예: 걸린 시간·등급). 없으면 기본 문장.
  String? summary;

  /// 마지막으로 누른 보기 번호(보드 반응용).
  int? lastPick;

  /// 마지막 누름이 정답인지.
  bool? lastOk;

  /// 누를 때마다 늘어난다(흔들기·통통 효과 다시 재생용).
  var tapCount = 0;
  ElemSciGameFeedback? feedback;

  ElemSciGameRound get round => rounds[index];
  List<ElemSciGameOption> get options => game.optionsFor(round);
  bool get solved => feedback?.isCorrect == true || feedback?.kind == ElemSciGameFeedbackKind.reveal;
  int get stars => starsOverride ?? ElemScienceSession.starsFor(firstTry, rounds.length);

  void restart() {
    rounds = ElemScienceSession.gameRounds(game, random: _random);
    index = 0;
    firstTry = 0;
    combo = 0;
    bestCombo = 0;
    wrongThisRound = 0;
    finished = false;
    starsOverride = null;
    summary = null;
    feedback = null;
    lastPick = null;
    lastOk = null;
    notifyListeners();
  }

  /// 보기 번호로 답한다.
  bool answer(int option, {bool retryOnWrong = true}) =>
      submit(option == round.answer, picked: option, retryOnWrong: retryOnWrong);

  /// 보드가 직접 맞고 틀림을 정한다(그림자 놀이 등).
  bool submit(bool ok, {int? picked, bool retryOnWrong = true, String? hint}) {
    if (finished || solved) return false;
    tapCount++;
    lastPick = picked;
    lastOk = ok;
    if (ok) {
      if (wrongThisRound == 0) firstTry++;
      combo++;
      bestCombo = max(bestCombo, combo);
      sparkle++;
      final comboText = combo >= 3 ? ' 🔥 $combo연속 정답!' : '';
      feedback = ElemSciGameFeedback(
        ElemSciGameFeedbackKind.correct,
        '${elemSciPraise(index + combo)}$comboText',
        round.why,
      );
    } else {
      combo = 0;
      wrongThisRound++;
      if (!retryOnWrong) {
        feedback = ElemSciGameFeedback(ElemSciGameFeedbackKind.reveal, '앗, 생각과 달랐네요!', round.why);
      } else {
        final body = hint ?? (wrongThisRound >= 2 ? round.why : '그림을 다시 잘 보고 골라 봐요.');
        feedback = ElemSciGameFeedback(ElemSciGameFeedbackKind.retry, elemSciRetry(wrongThisRound - 1), body);
      }
    }
    notifyListeners();
    return ok;
  }

  void next() {
    if (!solved) return;
    if (index + 1 >= rounds.length) {
      finished = true;
    } else {
      index++;
    }
    wrongThisRound = 0;
    feedback = null;
    lastPick = null;
    lastOk = null;
    notifyListeners();
  }
}

typedef ElemSciBoardBuilder = Widget Function(BuildContext context, ElemSciGameController controller);

class ElemSciGameShell extends ConsumerStatefulWidget {
  const ElemSciGameShell({
    super.key,
    required this.unit,
    required this.board,
    this.random,
    this.onFinished,
    this.onGoPractice,
  });

  final ElemScienceUnit unit;
  final ElemSciBoardBuilder board;
  final Random? random;
  final ValueChanged<int>? onFinished;
  final VoidCallback? onGoPractice;

  @override
  ConsumerState<ElemSciGameShell> createState() => _ElemSciGameShellState();
}

class _ElemSciGameShellState extends ConsumerState<ElemSciGameShell> with ElemSciSpeech {
  late final ElemSciGameController _c = ElemSciGameController(widget.unit.game, random: widget.random);
  var _lastIndex = -1;
  ElemSciGameFeedback? _lastFeedback;
  var _reported = false;
  var _introDone = false;

  ElemScienceMiniGame get _game => widget.unit.game;
  Color get _accent => Color(widget.unit.accent);

  @override
  void initState() {
    super.initState();
    _c.addListener(_onChange);
    _onChange(rebuild: false);
  }

  @override
  void dispose() {
    _c.removeListener(_onChange);
    _c.dispose();
    disposeSpeech();
    super.dispose();
  }

  void _onChange({bool rebuild = true}) {
    if (_c.finished) {
      if (!_reported) {
        _reported = true;
        widget.onFinished?.call(_c.stars);
        sayAfterFrame(
          _c.summary != null
              ? '미니게임 끝! ${_c.summary} 정말 멋져요!'
              : '미니게임 끝! ${_c.rounds.length}판 중에 ${_c.firstTry}판을 한 번에 맞혔어요. 정말 멋져요!',
        );
      }
      if (rebuild && mounted) setState(() {});
      return;
    }
    if (_c.index != _lastIndex) {
      _lastIndex = _c.index;
      _lastFeedback = null;
      final intro = _introDone ? '' : '${_game.title}. ${_game.intro} ';
      _introDone = true;
      sayAfterFrame('$intro${_c.round.prompt}');
    } else if (_c.feedback != null && !identical(_c.feedback, _lastFeedback)) {
      _lastFeedback = _c.feedback;
      stopSpeech();
      unawaited(say(_c.feedback!.spoken, voice: ElemSciVoice.narrator));
    }
    if (rebuild && mounted) setState(() {});
  }

  void _restart() {
    _reported = false;
    _lastIndex = -1;
    _c.restart();
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E8),
      body: SafeArea(
        child: Column(
          children: [
            ElemSciTopBar(
              title: '🎮 ${_game.title}',
              subtitle: '${widget.unit.number}단원 미니게임',
              accent: _accent,
              onReplay: _c.finished
                  ? null
                  : () => unawaited(say(_c.feedback?.spoken ?? '${_game.intro} ${_c.round.prompt}', force: true)),
            ),
            Expanded(
              child: _c.finished
                  ? _finish()
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                            child: widget.board(context, _c),
                          ),
                        ),
                        Positioned.fill(child: ElemSciSparkle(trigger: _c.sparkle)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// 끝: 왼쪽 = 메달·별·점수, 오른쪽 = 한 번 더 / 연습 문제 단추.
  Widget _finish() {
    final left = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          key: const ValueKey('elem-sci-game-finish'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const ElemSciPop(child: Text('🏅', style: TextStyle(fontSize: 72))),
            ElemSciStarStamp(stars: _c.stars, size: 64),
            const SizedBox(height: 10),
            Text(
              _c.summary ?? '${_c.rounds.length}판 중 ${_c.firstTry}판을 한 번에 맞혔어요!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
            ),
            if (_c.summary == null && _c.bestCombo >= 2)
              Text('최고 ${_c.bestCombo}연속 정답 🔥', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFFBF360C))),
          ],
        ),
      ),
    );
    final right = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElemSciBigButton(
              key: const ValueKey('elem-sci-game-again'),
              label: '한 번 더!',
              icon: Icons.refresh_rounded,
              color: const Color(0xFF8D8A94),
              onPressed: _restart,
            ),
            const SizedBox(height: 12),
            ElemSciBigButton(
              key: const ValueKey('elem-sci-game-to-practice'),
              label: '연습 문제 풀러 가기',
              icon: Icons.edit_note_rounded,
              color: _accent,
              onPressed: () {
                if (widget.onGoPractice != null) {
                  widget.onGoPractice!();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: ElemSciSplit(left: left, right: right),
    );
  }
}

/// 틀렸을 때 좌우로 흔드는 효과. [trigger]가 바뀌면 다시 흔든다.
class ElemSciShake extends StatelessWidget {
  const ElemSciShake({super.key, required this.trigger, required this.active, required this.child});

  final int trigger;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey('shake-$trigger'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 480),
      builder: (context, v, child) => Transform.translate(
        offset: Offset(sin(v * pi * 6) * 10 * (1 - v), 0),
        child: child,
      ),
      child: child,
    );
  }
}

/// 맞혔을 때 통통 튀는 효과.
class ElemSciBounce extends StatelessWidget {
  const ElemSciBounce({super.key, required this.trigger, required this.active, required this.child});

  final int trigger;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey('bounce-$trigger'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, v, child) => Transform.scale(scale: 1 + sin(v * pi) * 0.14, child: child),
      child: child,
    );
  }
}
