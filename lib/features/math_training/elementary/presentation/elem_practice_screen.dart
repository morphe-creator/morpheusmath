/// 초등 연습 화면: 연산 반복 · 문장제 3단계 · 응용·심화 공통.
///
/// 한 회 10·20·30문항(고를 수 있음), 문항마다 시간을 재고, 90%(9·18·27개) 이상 + 평균 시간이
/// 단계 기준 이하이면 통과.
/// 숫자 입력은 아래 한 줄 숫자판, 보기 문항은 아래 한 줄 보기 버튼으로 답한다.
///
/// 읽어주기: 뒤로가기 옆 토글(저장됨). 켜면 문제가 나올 때 문제를 읽어 주고([elemSpeechText]로
/// 수식·단위를 우리말로 바꿔 읽는다), 보기는 한 번 누르면 읽어 주며 고른 표시만 하고
/// 같은 보기를 한 번 더 눌러야 답으로 정한다. 끄면 예전처럼 한 번 누르면 바로 답이 된다.
/// 읽어 주는 동안은 문제 시간을 멈춘다(읽기 때문에 시간 기준에서 손해 보지 않게).
///
/// 결과: 기존 통과 판정·진도 저장은 그대로 두고 등급(S·A·B·C·D)과 호롱 대사를 얹는다.
/// 같은 대단원 D가 누적 2번 이상이면 아랫단계(선수 단원)를 팝업으로 권한다([ElemPrereqMap]).
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_grade_lines.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_grade_result_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';

class ElemPracticeScreen extends ConsumerStatefulWidget {
  const ElemPracticeScreen({
    super.key,
    required this.tree,
    required this.stageIndex,
    this.random,
    this.store,
    this.enableSound = true,
    this.autoAdvance = const Duration(milliseconds: 800),
    this.questionCount,
  });

  final ElemTree tree;
  final int stageIndex;
  final Random? random;
  final ElemProgressStore? store;
  final bool enableSound;

  /// 맞힌 뒤 다음 문항으로 넘어가기까지 기다리는 시간.
  final Duration autoAdvance;

  /// 한 회 문항 수(10·20·30). 없으면 저장된 값, 그것도 없으면 10.
  final int? questionCount;

  @override
  ConsumerState<ElemPracticeScreen> createState() => _ElemPracticeScreenState();
}

class _ElemPracticeScreenState extends ConsumerState<ElemPracticeScreen> {
  late final Random _random = widget.random ?? Random();
  late List<ElemProblem> _problems;
  var _index = 0;
  var _input = '';
  var _fracNum = '';
  var _fracDen = '';
  var _fracField = 1;
  var _fracNeg = false;
  String? _picked;
  var _answered = false;
  final List<bool> _results = [];
  final List<double> _times = [];
  final Stopwatch _watch = Stopwatch();
  Timer? _advance;
  var _finished = false;
  ElemVerdict? _verdict;
  ElemProgressStore? _store;
  late int _count;

  // 읽어주기
  var _readAloud = false;
  String? _pending;
  var _sayToken = 0;
  var _pausedForSpeech = false;
  WordTtsService? _tts;

  // 등급
  ElemGrade? _grade;
  var _gradeLine = '';
  List<ElemUnitRef> _lowerRefs = const [];
  var _suggestLower = false;
  final Random _lineRandom = Random();

  ElemStage get _stage => widget.tree.stages[widget.stageIndex];
  ElemProblem get _problem => _problems[_index];

  @override
  void initState() {
    super.initState();
    _store = widget.store;
    _count = widget.questionCount ?? _store?.questionCount ?? 10;
    _readAloud = _store?.readAloud ?? false;
    if (_store == null) {
      ElemProgressStore.open().then((s) {
        if (!mounted) return;
        _store = s;
        if (s.readAloud && !_readAloud) {
          setState(() => _readAloud = true);
          _speakPrompt();
        }
      });
    }
    _start();
  }

  @override
  void dispose() {
    _advance?.cancel();
    unawaited(_tts?.stop());
    super.dispose();
  }

  // ---- 읽어주기 ----

  WordTtsService? get _ttsService {
    if (_tts != null) return _tts;
    try {
      _tts = ref.read(wordTtsServiceProvider);
    } catch (_) {
      // 음성 엔진이 없어도 문제는 풀 수 있다.
    }
    return _tts;
  }

  void _speakPrompt() {
    if (!_readAloud || _finished || !mounted) return;
    unawaited(_say(_problem.prompt));
  }

  /// 읽어 주는 동안 문제 시간을 멈추고, 다 읽으면 다시 잰다.
  Future<void> _say(String text) async {
    final token = ++_sayToken;
    final index = _index;
    if (_watch.isRunning && !_answered) {
      _watch.stop();
      _pausedForSpeech = true;
    }
    try {
      await _ttsService?.speakKorean(elemSpeechText(text));
    } catch (_) {
      // 읽기 실패는 조용히 넘긴다.
    }
    if (!mounted || token != _sayToken) return;
    _resumeAfterSpeech(index);
  }

  void _resumeAfterSpeech(int index) {
    if (_pausedForSpeech && index == _index && !_answered && !_finished) _watch.start();
    _pausedForSpeech = false;
  }

  void _stopSpeech() {
    _sayToken++;
    unawaited(_tts?.stop());
    _resumeAfterSpeech(_index);
  }

  void _toggleReadAloud() {
    final on = !_readAloud;
    setState(() {
      _readAloud = on;
      _pending = null;
    });
    unawaited(_store?.setReadAloud(on));
    if (on) {
      _speakPrompt();
    } else {
      _stopSpeech();
    }
  }

  /// 보기 누르기: 읽어주기가 켜져 있으면 첫 번째는 읽고 고르기만, 같은 보기를 다시 누르면 확정.
  void _tapChoice(String c) {
    if (_answered) return;
    if (!_readAloud || _pending == c) {
      _submit(c);
      return;
    }
    setState(() => _pending = c);
    unawaited(_say(c));
  }

  List<Widget> _topActions() => [
        Tooltip(
          message: _readAloud ? '읽어주기 끄기' : '문제 읽어주기 켜기',
          child: TextButton.icon(
            key: const ValueKey('elem-read-toggle'),
            style: TextButton.styleFrom(
              foregroundColor: _readAloud ? EyChrome.seal : EyChrome.inkSoft,
              backgroundColor: _readAloud ? EyChrome.choiceSelected : Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: _readAloud ? EyChrome.seal : EyChrome.line),
              ),
            ),
            onPressed: _toggleReadAloud,
            icon: Icon(_readAloud ? Icons.volume_up_rounded : Icons.volume_off_rounded, size: 20),
            label: Text(
              _readAloud ? '읽어주기 켬' : '읽어주기 끔',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (_readAloud && !_finished) ...[
          const SizedBox(width: 4),
          IconButton(
            key: const ValueKey('elem-read-replay'),
            tooltip: '문제 다시 듣기',
            onPressed: () => unawaited(_say(_problem.prompt)),
            icon: const Icon(Icons.replay_rounded, color: EyChrome.seal),
          ),
        ],
      ];

  void _start() {
    _problems = _stage.buildSet(_random, count: _count);
    _index = 0;
    _input = '';
    _clearFrac();
    _picked = null;
    _pending = null;
    _answered = false;
    _results.clear();
    _times.clear();
    _finished = false;
    _verdict = null;
    _grade = null;
    _suggestLower = false;
    _lowerRefs = const [];
    _pausedForSpeech = false;
    _watch
      ..reset()
      ..start();
    if (_readAloud) WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  void _sound(bool ok) {
    if (!widget.enableSound) return;
    try {
      if (!ref.read(soundEffectsEnabledProvider)) return;
      final s = ref.read(quizSoundServiceProvider);
      unawaited(ok ? s.playCorrect() : s.playWrong());
    } catch (_) {
      // 효과음이 없어도 연습은 이어간다.
    }
  }

  void _submit(String value) {
    if (_answered || value.isEmpty) return;
    _watch.stop();
    _pausedForSpeech = false;
    _pending = null;
    if (_readAloud) {
      _sayToken++;
      unawaited(_tts?.stop());
    }
    final ok = _problem.isCorrect(value);
    setState(() {
      _answered = true;
      _picked = value;
      _results.add(ok);
      _times.add(_watch.elapsedMilliseconds / 1000);
    });
    _sound(ok);
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    if (ok) {
      _advance = Timer(widget.autoAdvance, _next);
    }
  }

  void _next() {
    _advance?.cancel();
    // 마지막 문제에서 「다음」을 빠르게 두 번 눌러도 결과(등급·D 누적)는 한 번만 낸다.
    if (!mounted || _finished) return;
    if (_index >= _problems.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _index += 1;
      _input = '';
      _clearFrac();
      _picked = null;
      _pending = null;
      _answered = false;
    });
    _pausedForSpeech = false;
    _watch
      ..reset()
      ..start();
    _speakPrompt();
  }

  double get _avg => _times.isEmpty ? 0 : _times.reduce((a, b) => a + b) / _times.length;
  int get _correct => _results.where((v) => v).length;

  void _finish() {
    if (_finished) return;
    final verdict = ElemPassPolicy.judge(
      correct: _correct,
      total: _results.length,
      averageSeconds: _avg,
      stage: _stage,
      hasLowerStage: _lowerIndex != null,
    );
    final grade = ElemGradePolicy.judge(
      correct: _correct,
      total: _results.length,
      averageSeconds: _avg,
      limitSeconds: _stage.seconds,
    );
    final unitRef = ElemPrereqMap.unitOfTree(widget.tree.id);
    var dCount = 0;
    if (grade == ElemGrade.d && unitRef != null) {
      dCount = (_store?.gradeDCount(unitRef.unit.id) ?? 0) + 1;
      unawaited(_store?.addGradeD(unitRef.unit.id));
    }
    final suggest = ElemGradePolicy.suggestLower(grade: grade, dCountIncludingThis: dCount);
    final lower = suggest && unitRef != null ? ElemPrereqMap.lowerOf(unitRef.unit.id) : const <ElemUnitRef>[];
    _stopSpeech();
    setState(() {
      _finished = true;
      _verdict = verdict;
      _grade = grade;
      _suggestLower = suggest;
      _lowerRefs = lower;
      _gradeLine = !suggest
          ? ElemGradeLines.pick(grade, _lineRandom)
          : lower.isNotEmpty
              ? ElemGradeLines.lower(lower.first.label, _lineRandom)
              : ElemGradeLines.noLower(_lineRandom);
    });
    unawaited(_store?.saveRun(
      _stage.id,
      passed: verdict == ElemVerdict.passed,
      correct: _correct,
      averageSeconds: _avg,
    ));
  }

  /// 문장제 2·3단계에서 한 단계 아래(그림이 더 많은 단계).
  int? get _lowerIndex {
    if (!_stage.kind.isWord || _stage.kind == ElemStageKind.wordPicture) return null;
    final i = widget.stageIndex - 1;
    return i >= 0 && widget.tree.stages[i].kind.isWord ? i : null;
  }

  int? get _nextIndex =>
      widget.stageIndex + 1 < widget.tree.stages.length ? widget.stageIndex + 1 : null;

  /// 다른 단계로 가기: 이 화면을 닫으며 단계 번호를 돌려준다(목록 화면이 연다).
  void _goStage(int i) => Navigator.of(context).pop(i);

  /// 등급이 나타난 뒤: 읽어주기가 켜져 있으면 호롱 대사를 읽는다.
  void _onGradeShown() {
    if (_readAloud && _gradeLine.isNotEmpty) unawaited(_say(_gradeLine));
  }

  /// 결과 애니메이션이 끝난 뒤: D가 쌓였으면 아랫단계 팝업.
  Future<void> _onResultShown() async {
    if (!_suggestLower || _lowerRefs.isEmpty || !mounted) return;
    final go = await showDialog<ElemUnitRef>(
      context: context,
      builder: (ctx) => Theme(
        data: EyChrome.theme(Theme.of(ctx)),
        child: AlertDialog(
          key: const ValueKey('elem-lower-dialog'),
          backgroundColor: EyChrome.paperCard,
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ElemHollongAvatar(size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '「${widget.tree.title}」 단원이 자꾸 어렵게 느껴지면 아랫단계부터 다시 다져 봐요.\n'
                  '기초를 연습하고 오면 훨씬 쉬워질 거예요!',
                  style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w800, height: 1.4),
                ),
              ),
            ],
          ),
          actions: [
            OutlinedButton(
              key: const ValueKey('elem-lower-later'),
              style: elemOutlined(),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('다음에 할게요'),
            ),
            for (final (i, r) in _lowerRefs.take(2).indexed)
              FilledButton(
                key: ValueKey('elem-lower-go-$i'),
                style: elemFilled(),
                onPressed: () => Navigator.of(ctx).pop(r),
                child: Text('${r.label} 하러 가기'),
              ),
          ],
        ),
      ),
    );
    if (go == null || !mounted) return;
    Navigator.of(context).pop(ElemGoUnit(grade: go.grade, unitId: go.unit.id));
  }

  @override
  Widget build(BuildContext context) {
    final title = '${widget.tree.title} · ${_stage.title}';
    if (_finished) {
      return ElemPageScaffold(
        title: title,
        right: '결과',
        actions: _topActions(),
        body: _resultBody(),
        bottom: _resultButtons(),
      );
    }
    final mid = widget.tree.id.startsWith('중');
    return ElemPageScaffold(
      title: title,
      right: '${_index + 1} / ${_problems.length} · 기준 ${_stage.seconds.toStringAsFixed(0)}초',
      actions: _topActions(),
      body: mid
          ? ElemProblemPracticeBody(
              problem: _problem,
              padKey: '$_index',
              kindLabel: _stage.kind.labelKo,
              answerBox: _problem.isChoice ? null : _answerBox(),
              feedback: _answered ? _feedback() : null,
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 52, child: _questionCard()),
                const SizedBox(width: 10),
                Expanded(
                  flex: 48,
                  child: ElemFigurePanel(
                    key: ValueKey('elem-practice-figure-$_index'),
                    figure: _problem.figure,
                    label: _stage.kind == ElemStageKind.wordHint ? '힌트 그림' : '그림',
                    emptyText: _stage.kind == ElemStageKind.wordText
                        ? '그림 없이 문장만 읽고 풀어요.'
                        : '머릿속으로 빠르게 계산해요.',
                  ),
                ),
              ],
            ),
      bottom: _answered && !_results.last ? _nextRow() : _answerRow(),
    );
  }


  void _clearFrac() {
    _fracNum = '';
    _fracDen = '';
    _fracField = 1;
    _fracNeg = false;
  }

  String get _fracAnswer => '${_fracNeg ? '-' : ''}$_fracNum/$_fracDen';

  void _typeFrac(String k) {
    if (_answered) return;
    setState(() {
      if (k == '-') {
        _fracNeg = !_fracNeg;
        return;
      }
      if (k == '/') {
        _fracField = _fracField == 1 ? 2 : 1;
        return;
      }
      if (_fracField == 1) {
        if (_fracNum.length < 3) _fracNum += k;
      } else if (_fracDen.length < 3) {
        _fracDen += k;
      }
    });
  }

  void _deleteFrac() {
    if (_answered) return;
    setState(() {
      String cut(String s) => s.isEmpty ? s : s.substring(0, s.length - 1);
      if (_fracField == 1) {
        _fracNum = cut(_fracNum);
      } else {
        _fracDen = cut(_fracDen);
      }
    });
  }

  void _nextFracField() {
    if (_answered) return;
    setState(() => _fracField = _fracField == 1 ? 2 : 1);
  }

  KeyEventResult _fracKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _answered || !_problem.isFraction) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.slash || k == LogicalKeyboardKey.numpadDivide) {
      _nextFracField();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.backspace) {
      _deleteFrac();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.minus || k == LogicalKeyboardKey.numpadSubtract) {
      _typeFrac('-');
      return KeyEventResult.handled;
    }
    final label = k.keyLabel;
    if (label.length == 1 && '0123456789'.contains(label)) {
      _typeFrac(label);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  Widget _answerBox() {
    if (_problem.isFraction) return _fractionBox();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('elem-answer-box'),
        constraints: const BoxConstraints(minWidth: 120),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: EyChrome.seal, width: 2.5),
        ),
        child: Text(
          _input.isEmpty ? '?' : _input,
          textAlign: TextAlign.center,
          style: const TextStyle(color: EyChrome.ink, fontSize: 36, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  Widget _fractionBox() {
    Widget box(int field, String value, String name) => GestureDetector(
          key: ValueKey('elem-frac-box-$name'),
          onTap: _answered ? null : () => setState(() => _fracField = field),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56),
            height: 40,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _fracField == field && !_answered ? EyChrome.seal : EyChrome.line,
                width: _fracField == field && !_answered ? 2.5 : 1,
              ),
            ),
            child: Text(value.isEmpty ? ' ' : value, style: const TextStyle(color: EyChrome.ink, fontSize: 24, fontWeight: FontWeight.w900)),
          ),
        );
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            key: const ValueKey('elem-frac-sign'),
            onTap: _answered ? null : () => _typeFrac('-'),
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(_fracNeg ? '−' : '+', style: TextStyle(color: _fracNeg ? EyChrome.ink : EyChrome.inkSoft, fontSize: 32, fontWeight: FontWeight.w900)),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              box(1, _fracNum, 'num'),
              Container(key: const ValueKey('elem-frac-bar'), width: 72, height: 3, margin: const EdgeInsets.symmetric(vertical: 3), color: EyChrome.ink),
              box(2, _fracDen, 'den'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _questionCard() {
    final p = _problem;
    return EyPaperCard(
      key: ValueKey('elem-question-$_index'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Align(alignment: Alignment.centerLeft, child: ElemPaneLabel(_stage.kind.labelKo)),
          const SizedBox(height: 10),
          elemMathText(
            p.prompt,
            key: const ValueKey('elem-prompt'),
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: ElemText.prompt + 2,
              height: 1.4,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (!p.isChoice) ...[
            const SizedBox(height: 12),
            _answerBox(),
          ],
          if (_answered) ...[
            const SizedBox(height: 12),
            _feedback(),
          ],
        ],
      ),
    );
  }

  Widget _feedback() {
    final ok = _results.last;
    return Container(
      key: const ValueKey('elem-feedback'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: ok ? EyChrome.choiceCorrect : EyChrome.choiceWrong,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          elemMathText(
            ok ? '맞았어요!' : '정답은 ${_problem.answer}',
            style: TextStyle(
              color: ok ? EyChrome.correctInk : EyChrome.wrongInk,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          elemMathText(
            _problem.explanation,
            style: const TextStyle(color: EyChrome.ink, fontSize: 19, height: 1.35, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  /// 그림 객관식 보기 단추 안: 번호와 그림(보기 글은 보이지 않는다).
  Widget _figureChoice(int i, ElemFigure figure, {required bool pending}) {
    const marks = ['①', '②', '③', '④', '⑤'];
    return SizedBox(
      key: ValueKey('elem-choice-figure-$i'),
      height: 112,
      child: Column(
        children: [
          Text(
            pending ? '${marks[i % marks.length]}  한 번 더 누르면 답!' : marks[i % marks.length],
            key: pending ? const ValueKey('elem-choice-confirm-hint') : null,
            style: TextStyle(
              color: pending ? EyChrome.keyTitle : EyChrome.ink,
              fontSize: pending ? 13 : 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: ColoredBox(color: Colors.white, child: ElemFigureView(figure, showCaption: false)),
          ),
        ],
      ),
    );
  }

  Widget _answerRow() {
    final p = _problem;
    if (p.isChoice) {
      return Row(
        children: [
          for (var i = 0; i < p.choices!.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                key: ValueKey('elem-choice-$i'),
                style: elemOutlined().copyWith(
                  backgroundColor: WidgetStatePropertyAll(_choiceFill(p.choices![i])),
                  foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                  side: !_answered && p.choices![i] == _pending
                      ? const WidgetStatePropertyAll(BorderSide(color: EyChrome.keyBorder, width: 3))
                      : null,
                ),
                onPressed: _answered ? null : () => _tapChoice(p.choices![i]),
                child: p.choiceFigures != null
                    ? _figureChoice(i, p.choiceFigures![i], pending: !_answered && p.choices![i] == _pending)
                    : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: !_answered && p.choices![i] == _pending
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            elemMathText(p.choices![i]),
                            const Text(
                              '한 번 더 누르면 답!',
                              key: ValueKey('elem-choice-confirm-hint'),
                              style: TextStyle(color: EyChrome.keyTitle, fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        )
                      : elemMathText(p.choices![i]),
                ),
              ),
            ),
          ],
        ],
      );
    }
    final frac = p.isFraction;
    final extra = [...p.extraKeys];
    if (frac && !extra.contains('/')) extra.add('/');
    if ((frac || p.signed) && !extra.contains('-')) extra.add('-');
    final keys = [for (var d = 1; d <= 10; d++) '${d % 10}', ...extra];
    final pad = Row(
      children: [
        for (final (i, k) in keys.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: OutlinedButton(
              key: ValueKey('elem-key-${k == '.' ? 'dot' : k == '/' ? 'slash' : k}'),
              style: elemOutlined().copyWith(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: const WidgetStatePropertyAll(Size(40, 50)),
              ),
              onPressed: _answered || (!frac && _input.length >= p.inputLimit)
                  ? null
                  : () => frac ? _typeFrac(k) : setState(() => _input = elemTypeKey(_input, k)),
              child: Text(k, style: const TextStyle(fontSize: 22)),
            ),
          ),
        ],
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('elem-key-del'),
          style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(64, 50))),
          onPressed: _answered || (frac ? _fracNum.isEmpty && _fracDen.isEmpty : _input.isEmpty)
              ? null
              : () => frac ? _deleteFrac() : setState(() => _input = _input.substring(0, _input.length - 1)),
          child: const Text('지우기'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('elem-key-ok'),
          style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(72, 50))),
          onPressed: _answered || (frac ? _fracNum.isEmpty || _fracDen.isEmpty : _input.isEmpty)
              ? null
              : () => _submit(frac ? _fracAnswer : _input),
          child: const Text('확인'),
        ),
      ],
    );
    if (!frac) return pad;
    return Focus(autofocus: true, onKeyEvent: _fracKey, child: pad);
  }

  Color _choiceFill(String c) {
    if (!_answered) return c == _pending ? EyChrome.keyFill : EyChrome.paperCard;
    if (c == _problem.answer) return EyChrome.choiceCorrect;
    if (c == _picked) return EyChrome.choiceWrong;
    return EyChrome.paperCard;
  }

  Widget _nextRow() => Row(
        children: [
          const Spacer(),
          FilledButton(
            key: const ValueKey('elem-next'),
            style: elemFilled(),
            onPressed: _next,
            child: Text(_index >= _problems.length - 1 ? '결과 보기' : '다음 문제'),
          ),
        ],
      );

  String get _verdictText => switch (_verdict!) {
        ElemVerdict.passed => '통과! 아주 잘했어요.',
        ElemVerdict.accurateButSlow => '정확해요! 조금 더 빠르게 한 번 더 해 봐요.',
        ElemVerdict.retry => '조금만 더! 같은 단계를 다시 해 봐요.',
        ElemVerdict.stepDown => '그림이 있는 단계에서 다시 연습해 봐요.',
      };

  Widget _resultBody() {
    return ElemGradeResultView(
      key: ValueKey('elem-grade-result-${_grade!.name}'),
      grade: _grade!,
      line: _gradeLine,
      total: _results.length,
      correct: _correct,
      averageSeconds: _avg,
      limitSeconds: _stage.seconds,
      passRule: '통과 기준: ${_results.length}문제 중 ${ElemPassPolicy.needFor(_results.length)}개 이상',
      verdict: Text(
        _verdictText,
        key: ValueKey('elem-verdict-${_verdict!.name}'),
        style: TextStyle(
          color: _verdict == ElemVerdict.passed ? EyChrome.correctInk : EyChrome.wrongInk,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      footer: ElemCountPicker(
        label: '다음 회 문제 수',
        value: _count,
        onChanged: (n) {
          setState(() => _count = n);
          unawaited(_store?.setQuestionCount(n));
        },
      ),
      onGradeShown: _onGradeShown,
      onFinished: () => unawaited(_onResultShown()),
    );
  }

  Widget _resultButtons() {
    final lower = _lowerIndex;
    final next = _nextIndex;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton(
          key: const ValueKey('elem-result-list'),
          style: elemOutlined(),
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('목록으로'),
        ),
        const SizedBox(width: 10),
        if (_verdict == ElemVerdict.stepDown && lower != null) ...[
          OutlinedButton(
            key: const ValueKey('elem-result-down'),
            style: elemOutlined(),
            onPressed: () => _goStage(lower),
            child: const Text('한 단계 아래로'),
          ),
          const SizedBox(width: 10),
        ],
        FilledButton(
          key: const ValueKey('elem-result-retry'),
          style: _verdict == ElemVerdict.passed ? elemOutlined() : elemFilled(),
          onPressed: () => setState(_start),
          child: const Text('다시 하기'),
        ),
        if (_verdict == ElemVerdict.passed && next != null) ...[
          const SizedBox(width: 10),
          FilledButton(
            key: const ValueKey('elem-result-next'),
            style: elemFilled(),
            onPressed: () => _goStage(next),
            child: Text('다음: ${widget.tree.stages[next].title}'),
          ),
        ],
      ],
    );
  }
}
