import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/quiz_screen.dart'
    show DiagnosticQuizProgress;
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

/// 새 학습소 문항으로 보는 수학 입학 진단 · 승급 시험지.
///
/// 새 학습소 연습 화면과 같은 틀로 그린다: 그림([ElemFigureView]) · 보기 그림 · 분수 입력판 ·
/// 근호 · 지수 · 세로 분수 글([elemMathText]) · 학습소와 같은 채점([ElemFractionPolicy]).
/// 진도 · 별 · 오답노트 · 숙제 기록은 건드리지 않는다(입학시험 결과만 돌려준다).
/// 끝나면 [ProblemAttempt] 목록을 돌려주고, 나가면 null을 돌려준다(기존 [QuizScreen] 진단 모드와 같은 약속).
class EntranceNewLabMathQuizScreen extends ConsumerStatefulWidget {
  const EntranceNewLabMathQuizScreen({
    super.key,
    required this.items,
    required this.problems,
    required this.title,
    this.initialIndex = 0,
    this.saveProgressOnLeave = false,
    this.timeLimit,
    this.onProgress,
    this.enableSound = true,
    this.autoAdvance = const Duration(milliseconds: 700),
  }) : assert(items.length == problems.length);

  final List<EntranceMathSessionItem> items;
  final List<ElemProblem> problems;
  final String title;
  final int initialIndex;
  final bool saveProgressOnLeave;
  final Duration? timeLimit;
  final void Function(DiagnosticQuizProgress progress)? onProgress;
  final bool enableSound;
  final Duration autoAdvance;

  @override
  ConsumerState<EntranceNewLabMathQuizScreen> createState() =>
      _EntranceNewLabMathQuizScreenState();
}

class _EntranceNewLabMathQuizScreenState
    extends ConsumerState<EntranceNewLabMathQuizScreen> {
  late int _index;
  var _input = '';
  var _fracNum = '';
  var _fracDen = '';
  var _fracField = 1;
  var _fracNeg = false;
  String? _picked;
  var _answered = false;
  var _lastCorrect = false;
  var _skipped = false;
  var _finished = false;
  final List<ProblemAttempt> _attempts = [];
  final Stopwatch _watch = Stopwatch();
  Timer? _advance;
  Timer? _limitTimer;
  Timer? _ticker;
  DateTime? _deadline;

  ElemProblem get _problem => widget.problems[_index];
  EntranceMathSessionItem get _item => widget.items[_index];
  bool get _upper => (_item.newLabGrade ?? 0) >= 7;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
    _watch.start();
    final limit = widget.timeLimit;
    if (limit != null) {
      _deadline = DateTime.now().add(limit);
      _limitTimer = Timer(limit, _onTimeUp);
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _advance?.cancel();
    _limitTimer?.cancel();
    _ticker?.cancel();
    super.dispose();
  }

  void _notify({required bool finished, required int nextIndex}) {
    widget.onProgress?.call(
      DiagnosticQuizProgress(
        nextIndex: nextIndex,
        attempts: List<ProblemAttempt>.unmodifiable(_attempts),
        finished: finished,
      ),
    );
  }

  void _record(String value, bool ok) {
    _attempts.add(
      ProblemAttempt(
        problemIndex: _index,
        problem: _item.toProblem(),
        userAnswer: value,
        isCorrect: ok,
        elapsedMs: _watch.elapsedMilliseconds,
      ),
    );
    _notify(
      finished: _index + 1 >= widget.items.length,
      nextIndex: _index + 1,
    );
  }

  void _sound(bool ok) {
    if (!widget.enableSound) return;
    try {
      playQuizAnswerSound(ref, ok);
    } catch (_) {
      // 효과음이 없어도 시험은 이어간다.
    }
  }

  void _submit(String value) {
    if (_answered || _finished || value.isEmpty) return;
    _watch.stop();
    final ok = gradeEntranceNewLabAnswer(
      problem: _problem,
      grade: _item.newLabGrade,
      input: value,
    );
    _record(value, ok);
    setState(() {
      _answered = true;
      _picked = value;
      _lastCorrect = ok;
      _skipped = false;
    });
    _sound(ok);
    if (ok) _advance = Timer(widget.autoAdvance, _next);
  }

  /// 「모르겠어요」: 빈 답으로 오답 처리하고 정답 · 풀이를 보여 준다.
  void _skip() {
    if (_answered || _finished) return;
    _watch.stop();
    _record('', false);
    setState(() {
      _answered = true;
      _picked = '';
      _lastCorrect = false;
      _skipped = true;
    });
  }

  void _next() {
    _advance?.cancel();
    if (!mounted || _finished) return;
    if (_index >= widget.items.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _index += 1;
      _input = '';
      _clearFrac();
      _picked = null;
      _answered = false;
      _lastCorrect = false;
      _skipped = false;
    });
    _watch
      ..reset()
      ..start();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _advance?.cancel();
    _limitTimer?.cancel();
    _ticker?.cancel();
    _notify(finished: true, nextIndex: widget.items.length);
    if (mounted) Navigator.of(context).pop(List<ProblemAttempt>.of(_attempts));
  }

  void _onTimeUp() {
    if (!mounted || _finished) return;
    final done = {for (final a in _attempts) a.problemIndex};
    for (var i = 0; i < widget.items.length; i++) {
      if (done.contains(i)) continue;
      _attempts.add(
        ProblemAttempt(
          problemIndex: i,
          problem: widget.items[i].toProblem(),
          userAnswer: '',
          isCorrect: false,
          elapsedMs: 0,
        ),
      );
    }
    _finish();
  }

  Future<void> _confirmLeave() async {
    if (_finished) return;
    final save = widget.saveProgressOnLeave;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('entrance-newlab-leave-dialog'),
        title: Text(save ? '지금은 여기까지 저장할까요?' : '나가면 시험이 저장되지 않아요'),
        content: Text(
          save ? '다시 들어오면 이어서 풀 수 있어요.' : '지금까지 푼 내용은 저장되지 않아요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('계속 풀기'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(save ? '저장하고 나가기' : '나가기'),
          ),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    _finished = true;
    _advance?.cancel();
    _limitTimer?.cancel();
    _ticker?.cancel();
    if (save) {
      _notify(finished: false, nextIndex: _answered ? _index + 1 : _index);
    }
    Navigator.of(context).pop();
  }

  // ---- 분수 입력 ----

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

  // ---- 화면 ----

  String get _remainingText {
    final d = _deadline;
    if (d == null) return '';
    final left = d.difference(DateTime.now());
    final s = left.isNegative ? 0 : left.inSeconds;
    return ' · 남은 시간 ${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = _problem;
    final body = _upper
        ? ElemProblemPracticeBody(
            key: ValueKey('entrance-newlab-body-$_index'),
            problem: p,
            padKey: 'entrance-$_index',
            kindLabel: _item.laneTitle.isNotEmpty ? _item.laneTitle : '문제',
            answerBox: p.isChoice ? null : _answerBox(),
            choiceBox: p.isChoice ? _choiceBox() : null,
            feedback: _answered ? _feedback() : null,
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 52,
                child: ElemTextScalePane.left(child: _questionCard()),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 48,
                child: ElemTextScalePane.right(
                  child: ElemFigurePanel(
                    key: ValueKey('entrance-newlab-figure-$_index'),
                    figure: p.figure,
                    hideComputedLabels: true,
                    emptyText: '그림 없이 문장만 읽고 풀어요.',
                  ),
                ),
              ),
            ],
          );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: ElemPageScaffold(
        key: const ValueKey('entrance-newlab-quiz'),
        title: '${widget.title} · ${_item.titleKo}',
        right: '${_index + 1} / ${widget.items.length}$_remainingText',
        onBack: () => unawaited(_confirmLeave()),
        showRightScale: !_upper,
        actions: [
          if (!_answered)
            TextButton(
              key: const ValueKey('entrance-newlab-skip'),
              onPressed: _skip,
              child: const Text(
                '모르겠어요',
                style: TextStyle(
                  color: EyChrome.seal,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
        body: body,
        bottom: _answered && !_lastCorrect
            ? _nextRow()
            : (_upper && p.isChoice ? null : _answerRow()),
      ),
    );
  }

  Widget _questionCard() {
    final p = _problem;
    return EyPaperCard(
      key: ValueKey('entrance-newlab-question-$_index'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: ElemScrollHint(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: ElemPaneLabel(
                _item.laneTitle.isNotEmpty ? _item.laneTitle : '문제',
              ),
            ),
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
              if (p.solutionFigure != null) ...[
                const SizedBox(height: 10),
                ElemSolutionFigureCard(figure: p.solutionFigure!),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _feedback() {
    final ok = _lastCorrect;
    final hint = ok || _skipped
        ? null
        : ElemFractionPolicy.feedbackHint(
            grade: _item.newLabGrade,
            problem: _problem,
            input: _picked ?? '',
            correct: ok,
          );
    return Container(
      key: const ValueKey('entrance-newlab-feedback'),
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
          if (hint != null) ...[
            const SizedBox(height: 4),
            elemMathText(
              hint,
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 19,
                height: 1.35,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
          if (_problem.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            elemMathText(
              _problem.explanation,
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 19,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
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
        child: elemMathText(
          _input.isEmpty ? '?' : elemRadicalInput(_input),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: EyChrome.ink,
            fontSize: 36,
            fontWeight: FontWeight.w900,
          ),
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
                color: _fracField == field && !_answered
                    ? EyChrome.seal
                    : EyChrome.line,
                width: _fracField == field && !_answered ? 2.5 : 1,
              ),
            ),
            child: Text(
              value.isEmpty ? ' ' : value,
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            key: const ValueKey('elem-frac-sign'),
            onTap: _answered ? null : () => _typeFrac('-'),
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                _fracNeg ? '−' : '+',
                style: TextStyle(
                  color: _fracNeg ? EyChrome.ink : EyChrome.inkSoft,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              box(1, _fracNum, 'num'),
              Container(
                width: 72,
                height: 3,
                margin: const EdgeInsets.symmetric(vertical: 3),
                color: EyChrome.ink,
              ),
              box(2, _fracDen, 'den'),
            ],
          ),
        ],
      ),
    );
  }

  Color _choiceFill(String c) {
    if (!_answered) return EyChrome.paperCard;
    if (c == _problem.answer) return EyChrome.choiceCorrect;
    if (c == _picked) return EyChrome.choiceWrong;
    return EyChrome.paperCard;
  }

  static const _marks = ['①', '②', '③', '④', '⑤'];

  /// 그림 보기: 보기 글 대신 그림을 그린다(학습소와 같은 높이 규칙).
  Widget _figureChoice(int i, ElemFigure figure) {
    final height =
        (MediaQuery.sizeOf(context).height * 0.4).clamp(112.0, 200.0);
    return SizedBox(
      key: ValueKey('elem-choice-figure-$i'),
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: Colors.white,
              child: ElemFigureView(figure, showCaption: false, hideComputedLabels: true),
            ),
          ),
          Positioned(
            left: 2,
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: const Color(0xD9FFFFFF),
              child: Text(
                _marks[i % _marks.length],
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 중등: 왼쪽 카드 안, 문제 글 아래의 ①~⑤ 보기.
  Widget _choiceBox() {
    final p = _problem;
    final choices = p.choices!;
    return Column(
      key: const ValueKey('elem-choice-box'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < choices.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          OutlinedButton(
            key: ValueKey('elem-choice-$i'),
            style: elemOutlined().copyWith(
              alignment: Alignment.centerLeft,
              padding: WidgetStatePropertyAll(
                p.choiceFigures != null
                    ? const EdgeInsets.all(4)
                    : const EdgeInsets.fromLTRB(12, 10, 12, 10),
              ),
              backgroundColor: WidgetStatePropertyAll(_choiceFill(choices[i])),
              foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
            ),
            onPressed: _answered ? null : () => _submit(choices[i]),
            child: p.choiceFigures != null
                ? _figureChoice(i, p.choiceFigures![i])
                : Row(
                    children: [
                      Text(
                        _marks[i % _marks.length],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: elemMathText(choices[i]),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ],
    );
  }

  Widget _answerRow() {
    final p = _problem;
    if (p.isChoice) {
      final choices = p.choices!;
      return Row(
        children: [
          for (var i = 0; i < choices.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                key: ValueKey('elem-choice-$i'),
                style: elemOutlined().copyWith(
                  padding: p.choiceFigures != null
                      ? const WidgetStatePropertyAll(EdgeInsets.all(4))
                      : null,
                  backgroundColor:
                      WidgetStatePropertyAll(_choiceFill(choices[i])),
                  foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                ),
                onPressed: _answered ? null : () => _submit(choices[i]),
                child: p.choiceFigures != null
                    ? _figureChoice(i, p.choiceFigures![i])
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: elemMathText(choices[i]),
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
    return Row(
      key: const ValueKey('entrance-newlab-pad'),
      children: [
        for (final (i, k) in keys.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: OutlinedButton(
              key: ValueKey(
                'elem-key-${k == '.' ? 'dot' : k == '/' ? 'slash' : k}',
              ),
              style: elemOutlined().copyWith(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: const WidgetStatePropertyAll(Size(40, 50)),
              ),
              onPressed: _answered || (!frac && _input.length >= p.inputLimit)
                  ? null
                  : () => frac
                      ? _typeFrac(k)
                      : setState(() => _input = elemTypeKey(_input, k)),
              child: Text(k, style: const TextStyle(fontSize: 22)),
            ),
          ),
        ],
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('elem-key-del'),
          style: elemOutlined().copyWith(
            minimumSize: const WidgetStatePropertyAll(Size(64, 50)),
          ),
          onPressed: _answered ||
                  (frac
                      ? _fracNum.isEmpty && _fracDen.isEmpty
                      : _input.isEmpty)
              ? null
              : () => frac
                  ? _deleteFrac()
                  : setState(
                      () => _input = _input.substring(0, _input.length - 1),
                    ),
          child: const Text('지우기'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('elem-key-ok'),
          style: elemFilled().copyWith(
            minimumSize: const WidgetStatePropertyAll(Size(72, 50)),
          ),
          onPressed: _answered ||
                  (frac ? _fracNum.isEmpty || _fracDen.isEmpty : _input.isEmpty)
              ? null
              : () => _submit(frac ? _fracAnswer : _input),
          child: const Text('확인'),
        ),
      ],
    );
  }

  Widget _nextRow() => Row(
        children: [
          const Spacer(),
          FilledButton(
            key: const ValueKey('entrance-newlab-next'),
            style: elemFilled(),
            onPressed: _next,
            child: Text(
              _index >= widget.items.length - 1 ? '시험 마치기' : '다음 문제',
            ),
          ),
        ],
      );
}
