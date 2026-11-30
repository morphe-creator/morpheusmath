import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_math_layout.dart';
import 'package:morpheusmath/features/duel/domain/duel_pane_ratio.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/duel/data/duel_function_codec.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_answer_mode_badge.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_choice_view.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_function_graph.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_handwriting_pane.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_visual_choice_layout.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_word_cards.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';
import 'package:morpheusmath/features/duel/data/duel_geometry_codec.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

class DuelPlayScreen extends ConsumerStatefulWidget {
  const DuelPlayScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<DuelPlayScreen> createState() => _DuelPlayScreenState();
}

class _DuelPlayScreenState extends ConsumerState<DuelPlayScreen> {
  static const _holdCorrect = Duration(milliseconds: 450);
  static const _holdWrongChoice = Duration(milliseconds: 1100);
  static const _holdCorrectBuild = Duration(milliseconds: 650);
  static const _holdWrongBuild = Duration(milliseconds: 1700);

  int _index = 0;
  int _correct = 0;
  late final DateTime _started;
  bool _submitting = false;
  bool _leftPlay = false;
  Timer? _timer;
  int _remainingSeconds = 0;
  DateTime? _personalDeadline;
  DateTime? _localSubmitAt;
  DuelRoom? _latestRoom;
  DateTime? _lastSettleAttempt;

  // 현재 문항 상태
  bool _answered = false;
  bool _lastCorrect = false;
  int? _picked;
  final List<int> _built = [];
  String? _orderFor;
  List<int> _order = const [];

  @override
  void initState() {
    super.initState();
    _started = DateTime.now();
  }

  bool _hasSubmitted(DuelRoom room) {
    if (_submitting || _localSubmitAt != null) return true;
    final uid = ref.read(cloudSyncServiceProvider).currentUid;
    return room.members[uid]?.status == DuelMemberStatus.submitted;
  }

  void _ensureTimer(DuelRoom room) {
    _latestRoom = room;
    _personalDeadline ??= _started.add(
      Duration(minutes: room.timeLimitMinutes),
    );
    if (room.status == DuelRoomStatus.finished ||
        room.status == DuelRoomStatus.cancelled) {
      _timer?.cancel();
      return;
    }
    if (_timer?.isActive == true) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tickClock());
    _tickClock();
  }

  int _playSecondsLeft(DuelRoom room) {
    final now = DateTime.now();
    var remain =
        _personalDeadline?.difference(now).inSeconds ??
        room.timeLimitMinutes * 60;
    final force = room.forceEndAt;
    if (force != null) {
      final untilForce = force.difference(now).inSeconds;
      if (untilForce < remain) remain = untilForce;
    }
    return remain < 0 ? 0 : remain;
  }

  int _waitSecondsLeft(DuelRoom room) {
    return room.waitSecondsLeft(fallbackStart: _localSubmitAt);
  }

  void _tickClock() {
    final room = _latestRoom;
    if (!mounted || room == null) return;
    if (room.status == DuelRoomStatus.finished ||
        room.status == DuelRoomStatus.cancelled) {
      _timer?.cancel();
      return;
    }
    final submitted = _hasSubmitted(room);
    final remain = submitted ? _waitSecondsLeft(room) : _playSecondsLeft(room);
    if (remain != _remainingSeconds) {
      setState(() => _remainingSeconds = remain);
    }
    if (remain > 0) return;
    if (submitted) {
      unawaited(_requestForceSettle(room.id));
      return;
    }
    unawaited(_finish(room));
  }

  Future<void> _requestForceSettle(String roomId) async {
    final now = DateTime.now();
    if (_lastSettleAttempt != null &&
        now.difference(_lastSettleAttempt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastSettleAttempt = now;
    try {
      await ref.read(duelRepositoryProvider).maybeForceSettle(roomId);
    } catch (_) {
      _lastSettleAttempt = null;
    }
  }

  void _playAnswerSound(bool correct) {
    if (!ref.read(soundEffectsEnabledProvider)) return;
    final sound = ref.read(quizSoundServiceProvider);
    unawaited(correct ? sound.playCorrect() : sound.playWrong());
  }

  void _ensureOrder(DuelQuestion q) {
    final key = '$_index:${q.id}';
    if (_orderFor == key) return;
    _orderFor = key;
    _order = List<int>.generate(q.cards.length, (i) => i);
    _built.clear();
  }

  /// 처음 누르면 고르기만 하고, 고른 보기를 한 번 더 누르면 바로 확인한다.
  /// 다른 보기를 누르면 선택만 옮긴다.
  void _pickChoice(DuelRoom room, DuelQuestion q, int option) {
    if (_answered || _submitting) return;
    if (_picked == option) {
      unawaited(_confirmChoice(room, q));
      return;
    }
    setState(() => _picked = option);
  }

  Future<void> _confirmChoice(DuelRoom room, DuelQuestion q) async {
    if (_answered || _submitting || _picked == null) return;
    final ok = _picked == q.correctIndex;
    await _afterAnswer(room, ok, ok ? _holdCorrect : _holdWrongChoice);
  }

  Future<void> _submitBuild(DuelRoom room, DuelQuestion q) async {
    if (_answered || _submitting || _built.isEmpty) return;
    final words = [for (final i in _built) q.cards[i]];
    final ok = q.acceptsBuilt(words);
    await _afterAnswer(room, ok, ok ? _holdCorrectBuild : _holdWrongBuild);
  }

  /// 필기 대결 채점. 시간·점수 규칙은 객관식과 같다.
  Future<void> _submitWritten(DuelRoom room, DuelQuestion q, String text) async {
    if (_answered || _submitting || text.trim().isEmpty) return;
    final ok = DuelWrittenAnswer.accepts(text, DuelWrittenAnswer.answersOf(q));
    await _afterAnswer(room, ok, ok ? _holdCorrect : _holdWrongChoice);
  }

  Future<void> _afterAnswer(DuelRoom room, bool ok, Duration hold) async {
    _playAnswerSound(ok);
    setState(() {
      _answered = true;
      _lastCorrect = ok;
      if (ok) _correct++;
    });
    await Future<void>.delayed(hold);
    if (!mounted || _submitting) return;
    if (_index + 1 >= room.questions.length) {
      await _finish(room);
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _lastCorrect = false;
      _picked = null;
      _built.clear();
      _orderFor = null;
    });
  }

  Future<void> _openResult(DuelRoom room) async {
    await ref.read(duelRepositoryProvider).writeMyRecord(room.id);
    if (mounted) context.go(AppRoutes.duelResultOf(room.id));
  }

  Future<void> _finish(DuelRoom room) async {
    if (_submitting) return;
    _localSubmitAt ??= DateTime.now();
    setState(() => _submitting = true);
    final elapsed = DateTime.now().difference(_started).inMilliseconds;
    await ref
        .read(duelRepositoryProvider)
        .submitResult(
          roomId: room.id,
          correctCount: _correct,
          elapsedMs: elapsed,
        );
    if (!mounted) return;
    _ensureTimer(room);
    _tickClock();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clock =>
      '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:'
      '${(_remainingSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: StreamBuilder<DuelRoom?>(
        stream: ref.watch(duelRepositoryProvider).watchRoom(widget.roomId),
        builder: (context, snap) {
          final room = snap.data;
          if (room != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _ensureTimer(room);
              if (room.forceEndDue() && room.status == DuelRoomStatus.playing) {
                unawaited(_requestForceSettle(room.id));
              }
            });
            if (!_leftPlay && room.status == DuelRoomStatus.finished) {
              _leftPlay = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _openResult(room);
              });
            }
          }
          final total = room?.questions.length ?? 0;
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              toolbarHeight: 44,
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Flexible(
                    child: Text(
                      '대전 중',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (room != null &&
                      DuelAnswerModeBadge.shows(room.answerMode)) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DuelAnswerModeBadge(
                          mode: room.answerMode,
                          compact: true,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              backgroundColor: DuelTheme.bg,
              automaticallyImplyLeading: false,
              actions: [
                if (total > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Center(
                      child: Text(
                        '${min(_index + 1, total)} / $total   ·   맞힌 수 $_correct   ·   ⏱ $_clock',
                        style: TextStyle(
                          color:
                              _remainingSeconds <= 30 &&
                                  _timer?.isActive == true
                              ? Colors.orangeAccent
                              : DuelTheme.gold,
                          fontWeight: FontWeight.w800,
                          fontSize: scaledFont(context, 14),
                        ),
                      ),
                    ),
                  ),
              ],
              bottom: total > 0
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(3),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        value: min(_index + 1, total) / total,
                        color: DuelTheme.gold,
                        backgroundColor: Colors.white12,
                      ),
                    )
                  : null,
            ),
            body: SafeArea(child: _body(context, room)),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, DuelRoom? room) {
    if (room == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (room.questions.isEmpty) {
      return const Center(
        child: Text('문항이 없습니다.', style: TextStyle(color: Colors.white70)),
      );
    }
    final myUid = ref.watch(cloudSyncServiceProvider).currentUid;
    final mine = room.members[myUid];
    if (_submitting || mine?.status == DuelMemberStatus.submitted) {
      final waitLeft = _waitSecondsLeft(room);
      final waitClock =
          '${(waitLeft ~/ 60).toString().padLeft(2, '0')}:'
          '${(waitLeft % 60).toString().padLeft(2, '0')}';
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: DuelTheme.arenaBox(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '제출했습니다. 맞힌 수 $_correct',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuelTheme.ink,
                  fontSize: scaledFont(context, 16),
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
              SizedBox(height: quizSpacing(context, 12)),
              Text(
                waitLeft > 0 ? '판 종료까지' : '결과를 정리하고 있습니다',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuelTheme.ink.withValues(alpha: 0.78),
                  fontSize: scaledFont(context, 14),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: quizSpacing(context, 8)),
              Text(
                waitClock,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: waitLeft <= 30 ? Colors.orangeAccent : DuelTheme.gold,
                  fontSize: scaledFont(context, 42),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final q = room.questions[_index.clamp(0, room.questions.length - 1)];
    if (q.isBuild) _ensureOrder(q);
    final isMath = room.subject == HomeworkSubject.math;

    final pad = responsivePadding(context);
    final gap = quizPaneGap(context);
    // 필기 대결(국어 어휘·영어 단어): 왼쪽 발문, 오른쪽 필기판.
    if (room.answerMode.isHandwriting && !q.isBuild) {
      return _handwritingBody(context, room, q, pad: pad, gap: gap);
    }
    // 수학 객관식은 연산 풀이와 같은 좌우 칸. 친구 대결과 온라인 대결이 이 화면을 같이 쓴다.
    if (isMath && !q.isBuild) {
      return _mathQuizBody(context, room, q, pad: pad, gap: gap);
    }
    if (!q.isBuild && q.figureAsset.isNotEmpty) {
      return _figureQuizBody(context, room, q, isMath: isMath, pad: pad, gap: gap);
    }
    final left = _pane(
      context,
      SingleChildScrollView(child: _questionPane(context, room, q, isMath)),
    );
    // 객관식 오답의 「정답:」은 보기가 있는 오른쪽에 둔다. 작문은 왼쪽 조립 문장 옆에 둔다.
    final right = _pane(
      context,
      _answerPane(context, room, q, isMath, revealOnChoices: !q.isBuild),
    );
    // 역사는 보기가 길어 발문 2 : 보기 3. 다른 과목은 11 : 10.
    final (questionFlex, choiceFlex) = DuelPaneRatio.questionChoices(
      room.subject,
    );
    return Container(
      color: DuelTheme.bg.withValues(alpha: 0.72),
      padding: pad,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: questionFlex, child: left),
          SizedBox(width: gap),
          Expanded(flex: choiceFlex, child: right),
        ],
      ),
    );
  }

  /// 연산 풀이 본문과 같은 가로 배치.
  ///
  /// 도형·그래프는 오른쪽. 그때 보기는 왼쪽 발문 아래다.
  /// 그림이 없으면 발문은 왼쪽, 보기는 오른쪽 정답란이다.
  Widget _mathQuizBody(
    BuildContext context,
    DuelRoom room,
    DuelQuestion q, {
    required EdgeInsets pad,
    required double gap,
  }) {
    final geo = DuelGeometryCodec.decode(
      q.geometry.isEmpty ? null : q.geometry,
    );
    final fn = DuelFunctionCodec.decode(q.function.isEmpty ? null : q.function);
    final showGraph = fn != null && fn.showGraph;
    // 그림 자료(figureAsset)도 자료다. 발문 아래가 아니라 오른쪽 칸에 둔다.
    final visual =
        DuelMathLayout.visualOnRight(
          hasGeometry: geo != null,
          showGraph: showGraph,
        ) ||
        q.figureAsset.isNotEmpty;
    final highTablet = DuelMathLayout.isHighSchoolTablet(
      tablet: deviceLayoutOf(context) == DeviceLayout.tablet,
      stageIds: room.stageIds,
      gradeOf: (id) => findSkillLevel(id)?.gradeBand,
    );
    final left = _pane(
      context,
      visual ? _mathStemAndChoices(context, room, q) : _mathStem(context, q),
    );
    final right = _pane(
      context,
      visual
          ? _mathVisualPane(
              geo: geo,
              graph: showGraph ? fn : null,
              figureAsset: q.figureAsset,
            )
          : _answerPane(context, room, q, true, revealOnChoices: true),
    );
    return Container(
      color: DuelTheme.bg.withValues(alpha: 0.72),
      padding: pad,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: DuelMathLayout.leftFlex(highSchoolTablet: highTablet),
            child: left,
          ),
          SizedBox(width: gap),
          Expanded(
            flex: DuelMathLayout.rightFlex(highSchoolTablet: highTablet),
            child: right,
          ),
        ],
      ),
    );
  }

  /// 과학·역사처럼 그림을 보고 고르는 문항.
  /// 그림은 오른쪽 칸을 채우고, 보기와 정답 확인은 왼쪽 발문 아래에 둔다.
  Widget _figureQuizBody(
    BuildContext context,
    DuelRoom room,
    DuelQuestion q, {
    required bool isMath,
    required EdgeInsets pad,
    required double gap,
  }) {
    final gapW = SizedBox(height: quizSpacing(context, 10));
    final reveal = _answered && !_lastCorrect && q.answerLabel.isNotEmpty;
    final style = room.subject == HomeworkSubject.grammar
        ? DuelChoiceStyle.quizPanel
        : DuelChoiceStyle.practiceBook;
    final phone = deviceLayoutOf(context) == DeviceLayout.phone;
    final left = _pane(
      context,
      DuelVisualChoiceColumn(
        gap: quizSpacing(context, 10),
        stem: _questionPane(context, room, q, isMath, omitFigure: true),
        choices: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DuelChoiceView(
              options: q.options,
              correctIndex: q.correctIndex,
              style: style,
              selected: _picked,
              answered: _answered,
              onSelect: _answered || _submitting
                  ? null
                  : (i) => _pickChoice(room, q, i),
              dense: phone,
            ),
            if (reveal) ...[gapW, _answerReveal(context, q.answerLabel)],
          ],
        ),
        confirm: _answered ? null : _confirmPad(context, room, q),
      ),
    );
    final right = _pane(context, ScienceRefImage(asset: q.figureAsset));
    return Container(
      color: DuelTheme.bg.withValues(alpha: 0.72),
      padding: pad,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 폰 가로는 높이가 낮아 보기가 두 줄로 꺾이면 넘친다. 왼쪽을 넓힌다.
          Expanded(flex: phone ? 3 : 10, child: left),
          SizedBox(width: gap),
          Expanded(flex: phone ? 2 : 11, child: right),
        ],
      ),
    );
  }

  Widget _handwritingBody(
    BuildContext context,
    DuelRoom room,
    DuelQuestion q, {
    required EdgeInsets pad,
    required double gap,
  }) {
    final gapH = SizedBox(height: quizSpacing(context, 10));
    final hint = DuelWrittenAnswer.hintOf(q.answerLabel, room.subject);
    final left = _pane(
      context,
      SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _questionPane(context, room, q, false),
            if (hint.isNotEmpty) ...[
              gapH,
              Text(
                '도움말  $hint',
                key: const Key('duel-hw-hint'),
                style: TextStyle(
                  color: DuelTheme.gold,
                  fontWeight: FontWeight.w900,
                  fontSize: scaledFont(context, 17),
                  letterSpacing: 1.5,
                ),
              ),
            ],
            if (_answered) ...[
              gapH,
              _lastCorrect
                  ? Text(
                      '정답이에요!',
                      style: TextStyle(
                        color: const Color(0xFF81C784),
                        fontWeight: FontWeight.w900,
                        fontSize: scaledFont(context, 16),
                      ),
                    )
                  : _answerReveal(
                      context,
                      DuelWrittenAnswer.answersOf(q).join(' / '),
                    ),
            ],
          ],
        ),
      ),
    );
    final right = _pane(
      context,
      DuelHandwritingPane(
        key: ValueKey('duel-hw-$_index-${q.id}'),
        korean: room.subject == HomeworkSubject.koreanVocab,
        enabled: !_answered && !_submitting,
        onSubmit: (text) => _submitWritten(room, q, text),
      ),
    );
    // 어휘학습소와 같은 필기판. 칸 너비·높이는 화면에 맞게 묶는다.
    return Container(
      color: DuelTheme.bg.withValues(alpha: 0.72),
      padding: pad,
      child: DuelHandwritingArena(question: left, pad: right, gap: gap),
    );
  }

  Widget _mathStem(BuildContext context, DuelQuestion q) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _mathReadChildren(context, q),
      ),
    );
  }

  /// 객관식 도형·그래프 문항. 보기는 발문 아래, 정답 확인은 칸 아래에 고정한다.
  Widget _mathStemAndChoices(
    BuildContext context,
    DuelRoom room,
    DuelQuestion q,
  ) {
    final gap = SizedBox(height: quizSpacing(context, 10));
    final reveal = _answered && !_lastCorrect && q.answerLabel.isNotEmpty;
    return DuelVisualChoiceColumn(
      gap: quizSpacing(context, 10),
      stem: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _mathReadChildren(context, q, omitFigure: true),
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _mathChoices(room, q),
          if (reveal) ...[gap, _answerRevealMath(context, q.answerLabel)],
        ],
      ),
      confirm: _answered ? null : _confirmPad(context, room, q),
    );
  }

  List<Widget> _mathReadChildren(
    BuildContext context,
    DuelQuestion q, {
    bool omitFigure = false,
  }) {
    final gap = SizedBox(height: quizSpacing(context, 10));
    final text = <Widget>[
      BoxAwareMathText(text: q.prompt, style: _promptStyle(context)),
    ];
    final figure = omitFigure ? null : _figureImage(context, q);
    if (figure != null) {
      text
        ..add(gap)
        ..add(figure);
    }
    if (q.sentence.isNotEmpty) {
      text
        ..add(gap)
        ..add(DuelSentenceBox(text: q.sentence));
    }
    if (q.gloss.isNotEmpty) {
      text
        ..add(gap)
        ..add(DuelGlossBox(q.gloss));
    }
    return text;
  }

  Widget? _figureImage(BuildContext context, DuelQuestion q) {
    if (q.figureAsset.isEmpty) return null;
    return ScienceRefImage(
      asset: q.figureAsset,
      height: scaled(
        context,
        deviceLayoutOf(context) == DeviceLayout.phone ? 132 : 188,
      ),
    );
  }

  Widget _mathChoices(DuelRoom room, DuelQuestion q) {
    return DuelChoiceView(
      options: q.options,
      correctIndex: q.correctIndex,
      style: DuelChoiceStyle.quizPanel,
      selected: _picked,
      answered: _answered,
      onSelect: _answered || _submitting
          ? null
          : (i) => _pickChoice(room, q, i),
    );
  }

  /// 오른쪽 그래프 탭. 도형과 그래프가 같이 있으면 칸을 나눠 둘 다 보여 준다.
  Widget _mathVisualPane({
    required GeometryDiagramExtras? geo,
    required FunctionProblemExtras? graph,
    String figureAsset = '',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (geo != null)
          Expanded(child: GeometryDiagramPanel(extras: geo, expand: true)),
        if (graph != null) Expanded(child: DuelFunctionGraph(extras: graph)),
        if (figureAsset.isNotEmpty)
          Expanded(child: ScienceRefImage(asset: figureAsset)),
      ],
    );
  }

  TextStyle _promptStyle(BuildContext context) => TextStyle(
    color: DuelTheme.ink,
    fontSize: scaledFont(context, 17),
    fontWeight: FontWeight.w800,
    height: 1.45,
  );

  Widget _confirmPad(BuildContext context, DuelRoom room, DuelQuestion q) {
    return Padding(
      padding: EdgeInsets.only(top: quizSpacing(context, 8)),
      child: AnswerConfirmButton(
        onPressed: _picked == null ? null : () => _confirmChoice(room, q),
        enabled: _picked != null && !_submitting,
        label: '정답 확인',
        compact: true,
      ),
    );
  }

  Widget _pane(BuildContext context, Widget child) => Container(
    padding: EdgeInsets.all(quizSpacing(context, 12)),
    decoration: DuelTheme.arenaBox(),
    child: child,
  );

  Widget _questionPane(
    BuildContext context,
    DuelRoom room,
    DuelQuestion q,
    bool isMath, {
    bool omitFigure = false,
  }) {
    final gap = SizedBox(height: quizSpacing(context, 10));
    final promptStyle = _promptStyle(context);
    final isGrammar = room.subject == HomeworkSubject.grammar;
    final text = <Widget>[];
    if (isGrammar) {
      text.add(DuelInstructionText(q.prompt));
    } else if (isMath) {
      text.add(BoxAwareMathText(text: q.prompt, style: promptStyle));
    } else {
      text.add(Text(q.prompt, style: promptStyle));
    }
    if (!omitFigure && q.figureAsset.isNotEmpty) {
      text
        ..add(gap)
        ..add(
          ScienceRefImage(
            asset: q.figureAsset,
            height: scaled(
              context,
              deviceLayoutOf(context) == DeviceLayout.phone ? 132 : 188,
            ),
          ),
        );
    }
    // 사회 해설을 예전에 gloss에 넣어 둔 방도 「한글 뜻」으로 보여 주지 않는다.
    if (q.gloss.isNotEmpty && room.subject != HomeworkSubject.social) {
      text
        ..add(gap)
        ..add(DuelGlossBox(q.gloss));
    }
    if (q.isBuild) {
      final assembled = [for (final i in _built) q.cards[i]].join(' ');
      text
        ..add(gap)
        ..add(
          DuelSentenceBox(
            text: assembled,
            placeholder: '오른쪽 단어 카드를 탭하면 여기에 문장이 이어집니다.',
            borderColor: _answered
                ? (_lastCorrect
                      ? const Color(0xFF81C784)
                      : const Color(0xFFE57373))
                : null,
          ),
        );
      if (_answered && !_lastCorrect && q.accepted.isNotEmpty) {
        text
          ..add(gap)
          ..add(_answerReveal(context, q.accepted.first));
      }
    } else {
      if (q.sentence.isNotEmpty) {
        text
          ..add(gap)
          ..add(DuelSentenceBox(text: q.sentence));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: text,
    );
  }

  Widget _answerRevealMath(BuildContext context, String answer) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(quizSpacing(context, 10)),
    decoration: BoxDecoration(
      color: const Color(0xFF1B5E20).withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFF81C784)),
    ),
    child: BoxAwareMathText(
      text: '정답: $answer',
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: scaledFont(context, 16),
        height: 1.4,
      ),
    ),
  );

  Widget _answerReveal(BuildContext context, String answer) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(quizSpacing(context, 10)),
    decoration: BoxDecoration(
      color: const Color(0xFF1B5E20).withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFF81C784)),
    ),
    child: Text(
      '정답: $answer',
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: scaledFont(context, 16),
        height: 1.4,
      ),
    ),
  );

  Widget _answerPane(
    BuildContext context,
    DuelRoom room,
    DuelQuestion q,
    bool isMath, {
    bool revealOnChoices = false,
  }) {
    if (q.isBuild) {
      return DuelWordCardPane(
        cards: q.cards,
        order: _order,
        usedIndices: _built.toSet(),
        enabled: !_answered && !_submitting,
        onTapCard: (i) {
          if (_answered || _built.contains(i)) return;
          setState(() => _built.add(i));
        },
        onUndo: () {
          if (_answered || _built.isEmpty) return;
          setState(_built.removeLast);
        },
        onReshuffle: () {
          if (_answered) return;
          setState(() {
            _built.clear();
            _order = [..._order]..shuffle();
          });
        },
        onSubmit: !_answered && !_submitting && _built.isNotEmpty
            ? () => _submitBuild(room, q)
            : null,
      );
    }
    final style = isMath || room.subject == HomeworkSubject.grammar
        ? DuelChoiceStyle.quizPanel
        : DuelChoiceStyle.practiceBook;
    return LayoutBuilder(
      builder: (context, c) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight - 52),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DuelChoiceView(
                        options: q.options,
                        correctIndex: q.correctIndex,
                        style: style,
                        selected: _picked,
                        answered: _answered,
                        onSelect: _answered || _submitting
                            ? null
                            : (i) => _pickChoice(room, q, i),
                      ),
                      if (revealOnChoices &&
                          _answered &&
                          !_lastCorrect &&
                          q.answerLabel.isNotEmpty) ...[
                        SizedBox(height: quizSpacing(context, 10)),
                        isMath
                            ? _answerRevealMath(context, q.answerLabel)
                            : _answerReveal(context, q.answerLabel),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!_answered) _confirmPad(context, room, q),
        ],
      ),
    );
  }
}
