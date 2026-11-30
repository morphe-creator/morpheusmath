/// 스텝 개념 화면: 왼쪽 정보 판(종이 카드), 오른쪽 호롱이 대사·입력, 아래 Step 단계.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show elemTypeKey;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

class ElemStepConceptView extends StatefulWidget {
  const ElemStepConceptView({
    super.key,
    required this.title,
    required this.plan,
    this.finishLabel = '이 유형으로 연습',
    this.onFinish,
  });

  final String title;
  final ElemLessonPlan plan;
  final String finishLabel;
  final VoidCallback? onFinish;

  @override
  State<ElemStepConceptView> createState() => _ElemStepConceptViewState();
}

class _BoardView {
  const _BoardView({
    required this.expr,
    required this.rule,
    required this.done,
    required this.current,
  });

  final String expr;
  final String rule;
  final List<String> done;
  final String current;
}

class _ElemStepConceptViewState extends State<ElemStepConceptView> {
  static const _circ = '①②③④⑤⑥⑦⑧⑨⑩';

  var _step = 0;
  var _beat = 0;
  var _forward = true;
  var _input = '';
  // 분수 입력판: 0 = 자연수, 1 = 분자, 2 = 분모.
  var _whole = '';
  var _num = '';
  var _den = '';
  var _field = 1;
  var _hasWhole = false;
  String? _picked;
  var _tries = 0;
  var _resolved = false;
  var _correct = false;
  final _done = <String>{};
  var _inSupplement = false;
  var _suppStep = 0;
  var _returnStep = 0;
  var _returnBeat = 0;

  ElemLessonPlan get _plan => widget.plan;
  List<ElemConceptStep> get _track => _inSupplement ? _plan.supplements : _plan.steps;
  int get _index => _inSupplement ? _suppStep : _step;
  ElemConceptStep get step => _track[_index];
  ElemStepBeat get beat => step.beats[_beat];
  String get _key => (_inSupplement ? 's' : 'm') + '-$_index-$_beat';
  bool get _last {
    if (_inSupplement) {
      return _suppStep >= _plan.supplements.length - 1 && _beat >= step.beats.length - 1;
    }
    return _step >= _plan.steps.length - 1 && _beat >= step.beats.length - 1;
  }

  bool get _canOpenSupplement {
    if (!_plan.hasSupplement || _inSupplement) return false;
    if (step.isIntro) return false;
    final need = _plan.supplementAfter ?? _stepTotal;
    return _stepNumber(_step) >= need;
  }
  bool get _canNext => beat.prompt == null || _resolved || _done.contains(_key);

  void _resetBeat({required bool keepDone}) {
    _input = '';
    _clearFraction();
    _picked = null;
    _tries = 0;
    final already = keepDone && _done.contains(_key);
    _resolved = already;
    _correct = already;
  }

  void _goto({required int step, required int beat}) {
    setState(() {
      _forward = step > _index || (step == _index && beat >= _beat);
      if (_inSupplement) {
        _suppStep = step;
      } else {
        _step = step;
      }
      _beat = beat;
      _resetBeat(keepDone: true);
    });
  }

  void _enterSupplement() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      _returnStep = _step;
      _returnBeat = _beat;
      _inSupplement = true;
      _suppStep = 0;
      _forward = true;
      _beat = 0;
      _resetBeat(keepDone: true);
    });
  }

  void _leaveSupplement() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      _inSupplement = false;
      _forward = false;
      _step = _returnStep;
      _beat = _returnBeat;
      _resetBeat(keepDone: true);
    });
  }

  void _prev() {
    ElemPageSfx.play(ElemSfxEvent.pagePrev);
    if (_beat > 0) {
      _goto(step: _index, beat: _beat - 1);
    } else if (_index > 0) {
      final prev = _track[_index - 1];
      _goto(step: _index - 1, beat: prev.beats.length - 1);
    }
  }

  void _next() {
    if (!_canNext) return;
    ElemPageSfx.play(ElemSfxEvent.pageNext);
    if (_beat < step.beats.length - 1) {
      _goto(step: _index, beat: _beat + 1);
      return;
    }
    if (_index < _track.length - 1) {
      _goto(step: _index + 1, beat: 0);
      return;
    }
    if (_inSupplement) {
      _leaveSupplement();
      return;
    }
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  void _submit(String raw) {
    final prompt = beat.prompt;
    if (prompt == null || _resolved) return;
    final ok = prompt.accepts(raw);
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    setState(() {
      _picked = raw;
      _tries += 1;
      if (ok) {
        _correct = true;
        _resolved = true;
        _done.add(_key);
        _input = raw;
      } else if (_tries >= prompt.maxTries) {
        _correct = false;
        _resolved = true;
        _done.add(_key);
      } else {
        _correct = false;
        _input = '';
        _clearFraction();
      }
    });
  }

  void _clearFraction() {
    _whole = '';
    _num = '';
    _den = '';
    _field = 1;
    _hasWhole = false;
  }

  void _typeKey(String k) {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      if (beat.prompt?.isFraction ?? false) {
        switch (_field) {
          case 0:
            if (_whole.length < 3) _whole += k;
          case 1:
            if (_num.length < 3) _num += k;
          default:
            if (_den.length < 3) _den += k;
        }
      } else if (k == '-') {
        if (_input.isEmpty) _input = '-';
      } else {
        _input = elemTypeKey(_input, k);
      }
    });
  }

  /// 중등 트리(중… ID)는 음수 답이 있어 숫자판에 - 키를 늘 보여 준다.
  bool get _signedKey => _plan.treeId.startsWith('중');

  /// 소수로 답하는 물음이 있는 트리에서만 소수점 키를 보여 준다(초등 정수 화면 배치는 그대로).
  bool get _decimalKey => _plan.usesDecimalKey;

  String get _fractionAnswer => '${_hasWhole && _whole.isNotEmpty ? '$_whole ' : ''}$_num/$_den';

  String _beatKey(int beat) => '$_step-$beat';

  bool _beatResolved(int i) => i == _beat ? _resolved || _done.contains(_key) : _done.contains(_beatKey(i));

  String _filledWork(int i) {
    final b = step.beats[i];
    if (_beatResolved(i) && (b.prompt?.boardFill ?? '').isNotEmpty) {
      return b.prompt!.boardFill;
    }
    return b.boardWork;
  }

  _BoardView _boardView() {
    var expr = '';
    var rule = '';
    var groupStart = 0;
    final beats = step.beats;
    for (var i = 0; i <= _beat && i < beats.length; i++) {
      final b = beats[i];
      if (b.boardExpr.isNotEmpty && b.boardExpr != expr) {
        expr = b.boardExpr;
        rule = b.boardRule;
        groupStart = i;
      } else if (b.boardRule.isNotEmpty) {
        rule = b.boardRule;
      }
    }
    final done = <String>[];
    var current = '';
    var n = 0;
    for (var i = groupStart; i <= _beat && i < beats.length; i++) {
      final work = _filledWork(i);
      if (work.isEmpty) continue;
      n += 1;
      if (i < _beat) {
        done.add(_labelWork(n, work));
      } else {
        current = work;
      }
    }
    return _BoardView(expr: expr, rule: rule, done: done, current: current);
  }

  String _labelWork(int n, String work) {
    final trimmed = work.trim();
    if (trimmed.isEmpty) return trimmed;
    if (n >= 1 && n <= _circ.length && trimmed.startsWith(_circ[n - 1])) {
      return trimmed;
    }
    if (n >= 1 && n <= _circ.length) return '${_circ[n - 1]} $trimmed';
    return trimmed;
  }

  ButtonStyle _compactKey(ButtonStyle base) => base.copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        minimumSize: const WidgetStatePropertyAll(Size(36, 40)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      );

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: widget.title,
      right: _inSupplement
          ? '보충 ${_suppStep + 1} / ${_plan.supplements.length}'
          : (step.isIntro ? '시작' : 'Step ${_stepNumber(_step)} / $_stepTotal'),
      body: ElemPageTransition(
        key: ValueKey('elem-page-${_inSupplement ? "s" : "m"}-$_index'),
        forward: _forward,
        child: ElemPageRegistry.build(
          ElemPageContext(
            step: step,
            stepIndex: _index,
            beatIndex: _beat,
            figure: _stepFigure,
            board: _board,
            chat: _talk,
          ),
        ),
      ),
      bottom: _bottom(),
    );
  }

  /// 인트로를 뺀 Step 번호(1부터).
  int _stepNumber(int i) => _plan.steps.take(i + 1).where((s) => !s.isIntro).length;

  int get _stepTotal => _plan.steps.where((s) => !s.isIntro).length;

  /// 이 페이지에 속한 그림(어느 장면에 붙었든 처음 것).
  ElemFigure? get _stepFigure {
    for (final b in step.beats) {
      if (b.figure != null) return b.figure;
    }
    return null;
  }


  bool get _calculating {
    final view = _boardView();
    return view.done.isNotEmpty || view.current.isNotEmpty;
  }

  /// 계산 줄이 있는 동안은 그림을 숨기고, 그림 전용 단계에서는 이전 장면의 그림을 유지한다.
  ElemFigure? get _boardFigure {
    if (_calculating) return null;
    ElemFigure? fig;
    for (var i = 0; i <= _beat && i < step.beats.length; i++) {
      if (step.beats[i].figure != null) fig = step.beats[i].figure;
    }
    return fig;
  }

  Widget _board() {
    final view = _boardView();
    final figure = _boardFigure;
    if (figure != null) {
      return ElemFigureCard(
        cardKey: const ValueKey('elem-chalkboard'),
        figure: figure,
        label: step.title,
      );
    }
    return EyPaperCard(
      key: const ValueKey('elem-chalkboard'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: LayoutBuilder(
              builder: (context, c) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElemPaneLabel(step.title),
                        if (view.expr.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          elemMathText(
                            view.expr,
                            key: const ValueKey('elem-board-expr'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: EyChrome.ink, fontSize: 30, fontWeight: FontWeight.w900, height: 1.25),
                          ),
                        ],
                        if (view.rule.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: EyChrome.keyFill,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: EyChrome.keyBorder),
                            ),
                            child: elemMathText(
                              view.rule,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: EyChrome.keyTitle, fontSize: 16, fontWeight: FontWeight.w800, height: 1.3),
                            ),
                          ),
                        ],
                        if (view.done.isNotEmpty || view.current.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          for (var i = 0; i < view.done.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: elemMathText(
                                view.done[i],
                                key: ValueKey('elem-board-done-$i'),
                                style: const TextStyle(color: EyChrome.inkSoft, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3),
                              ),
                            ),
                          if (view.current.isNotEmpty)
                            Container(
                              key: const ValueKey('elem-board-work'),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: EyChrome.choiceCorrect.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: EyChrome.coreBorder.withValues(alpha: 0.35)),
                              ),
                              child: elemMathText(
                                view.current,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: EyChrome.ink, fontSize: 24, fontWeight: FontWeight.w900, height: 1.25),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _talk() {
    return EyPaperCard(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: LayoutBuilder(
        builder: (context, c) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (beat.speech.isNotEmpty)
                    ElemChatMessage(
                      key: ValueKey('elem-chat-$_step-$_beat'),
                      student: beat.student,
                      child: ElemBubble(
                        key: const ValueKey('elem-step-speech'),
                        student: beat.student,
                        text: beat.speech,
                        maxWidth: c.maxWidth,
                      ),
                    ),
                  if (beat.prompt != null) ...[
                    const SizedBox(height: 8),
                    ElemAppear(
                      key: ValueKey('elem-prompt-$_step-$_beat'),
                      delay: (beat.speech.isEmpty
                              ? Duration.zero
                              : beat.student
                                  ? ElemPageMotion.studentTyping
                                  : ElemPageMotion.typing) +
                          ElemPageMotion.afterMessage,
                      child: _promptPane(beat.prompt!),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _promptPane(ElemStepPrompt prompt) {
    final reaction = _reaction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        elemMathText(
          prompt.question,
          key: const ValueKey('elem-step-prompt'),
          style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        if (prompt.isChoice) _choices(prompt) else _keypad(),
        if (_tries > 0 && !_correct) ...[
          const SizedBox(height: 8),
          Text(
            _resolved ? '정답을 함께 보자.' : '아직 아니야. 다시 해 볼까? (${prompt.maxTries - _tries}번 남았어)',
            key: const ValueKey('elem-step-wrong'),
            style: const TextStyle(color: EyChrome.wrongInk, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
        if (_correct) ...[
          const SizedBox(height: 8),
          const Text(
            '맞았어!',
            key: ValueKey('elem-step-correct'),
            style: TextStyle(color: EyChrome.correctInk, fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ],
        if (reaction != null) ...[
          const SizedBox(height: 6),
          ElemChatMessage(
            key: ValueKey('elem-reaction-$_step-$_beat-$_picked'),
            typing: const Duration(milliseconds: 360),
            child: ElemBubble(student: false, text: reaction, maxWidth: 460),
          ),
        ] else if (_tries > 0 && !_correct && prompt.hint.isNotEmpty && !_resolved) ...[
          const SizedBox(height: 6),
          elemMathText(prompt.hint, key: const ValueKey('elem-step-hint'), style: const TextStyle(color: EyChrome.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.25)),
        ] else if (_resolved && !_correct) ...[
          const SizedBox(height: 6),
          elemMathText(
            prompt.solvedReveal,
            key: const ValueKey('elem-step-reveal'),
            style: const TextStyle(color: EyChrome.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.25),
          ),
        ],
      ],
    );
  }

  Widget _choices(ElemStepPrompt prompt) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < prompt.choices.length; i++)
          SizedBox(
            width: 80,
            height: 40,
            child: OutlinedButton(
              key: ValueKey('elem-step-choice-$i'),
              style: _compactKey(elemOutlined()).copyWith(
                backgroundColor: WidgetStatePropertyAll(_choiceFill(prompt, prompt.choices[i])),
                foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
              ),
              onPressed: _resolved ? null : () => _submit(prompt.choices[i]),
              child: FittedBox(fit: BoxFit.scaleDown, child: elemMathText(prompt.choices[i], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
            ),
          ),
      ],
    );
  }

  Color _choiceFill(ElemStepPrompt prompt, String c) {
    if (!_resolved && _picked != c) return EyChrome.paperCard;
    if (prompt.accepts(c) && (_resolved || _picked == c)) return EyChrome.choiceCorrect;
    if (_picked == c) return EyChrome.choiceWrong;
    return EyChrome.paperCard;
  }

  Widget _keypad() {
    final fractionMode = beat.prompt?.isFraction ?? false;
    Widget digit(String k) => Expanded(
          child: OutlinedButton(
            key: ValueKey('elem-key-$k'),
            style: _compactKey(elemOutlined()),
            onPressed: _resolved
                ? null
                : () {
                    _typeKey(k);
                  },
            child: Text(k, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        );
    Widget row(List<String> keys) => Row(
          children: [
            for (var i = 0; i < keys.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              digit(keys[i]),
            ],
          ],
        );
    final pad = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: const ValueKey('elem-step-input'),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: EyChrome.line),
          ),
          child: fractionMode ? _fractionDisplay() : Text(
            _input.isEmpty ? ' ' : _input,
            style: const TextStyle(color: EyChrome.ink, fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ),
        if (fractionMode) ...[
          const SizedBox(height: 4),
          Text(
            _resolved ? ' ' : _fieldHint,
            key: const ValueKey('elem-frac-hint'),
            style: const TextStyle(color: EyChrome.seal, fontSize: 14, fontWeight: FontWeight.w900),
          ),
        ],
        const SizedBox(height: 6),
        row(const ['1', '2', '3', '4', '5']),
        const SizedBox(height: 4),
        row(const ['6', '7', '8', '9', '0']),
        const SizedBox(height: 4),
        Row(
          children: [
            if (fractionMode) ...[
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('elem-key-slash'),
                  style: _compactKey(elemOutlined()),
                  onPressed: _resolved ? null : _nextField,
                  child: const Text('/ 칸 이동'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('elem-key-whole'),
                  style: _compactKey(elemOutlined()),
                  onPressed: _resolved
                      ? null
                      : () => setState(() {
                            _hasWhole = !_hasWhole;
                            _whole = '';
                            _field = _hasWhole ? 0 : 1;
                          }),
                  child: Text(_hasWhole ? '대분수 끄기' : '대분수'),
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (!fractionMode && _signedKey) ...[
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('elem-key--'),
                  style: _compactKey(elemOutlined()),
                  onPressed: _resolved ? null : () => _typeKey('-'),
                  child: const Text('−', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (!fractionMode && _decimalKey) ...[
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('elem-key-dot'),
                  style: _compactKey(elemOutlined()),
                  onPressed: _resolved ? null : () => _typeKey('.'),
                  child: const Text('.', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('elem-key-del'),
                style: _compactKey(elemOutlined()),
                onPressed: fractionMode
                    ? (_resolved ? null : _deleteFractionChar)
                    : (_resolved || _input.isEmpty ? null : () => setState(() => _input = _input.substring(0, _input.length - 1))),
                child: const Text('지우기'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FilledButton(
                key: const ValueKey('elem-key-ok'),
                style: _compactKey(elemFilled()),
                onPressed: fractionMode
                    ? (_resolved || _num.isEmpty || _den.isEmpty ? null : () => _submit(_fractionAnswer))
                    : (_resolved || _input.isEmpty ? null : () => _submit(_input)),
                child: const Text('확인'),
              ),
            ),
          ],
        ),
      ],
    );
    if (!fractionMode) return pad;
    return Focus(autofocus: true, onKeyEvent: _fractionKey, child: pad);
  }

  String get _fieldHint => switch (_field) {
        0 => '자연수 입력 중  (/ 키나 Enter로 칸 이동)',
        1 => '분자 입력 중  (/ 키나 Enter로 칸 이동)',
        _ => '분모 입력 중  (/ 키나 Enter로 칸 이동)',
      };

  /// 자연수(있으면) → 분자 → 분모 → 처음 칸으로 돌아간다.
  void _nextField() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      final order = _hasWhole ? const [0, 1, 2] : const [1, 2];
      final at = order.indexOf(_field);
      _field = order[(at + 1) % order.length];
    });
  }

  KeyEventResult _fractionKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _resolved || !(beat.prompt?.isFraction ?? false)) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.slash || k == LogicalKeyboardKey.numpadDivide) {
      _nextField();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.backspace) {
      _deleteFractionChar();
      return KeyEventResult.handled;
    }
    final label = k.keyLabel;
    if (label.length == 1 && '0123456789'.contains(label)) {
      _typeKey(label);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _deleteFractionChar() {
    setState(() {
      String cut(String s) => s.isEmpty ? s : s.substring(0, s.length - 1);
      switch (_field) {
        case 0:
          _whole = cut(_whole);
        case 1:
          _num = cut(_num);
        default:
          _den = cut(_den);
      }
    });
  }

  /// 자연수(선택) · 분자 / 분모 칸. 칸을 누르면 그 칸에 입력한다.
  Widget _fractionDisplay() {
    Widget box(int field, String value, String name) => GestureDetector(
          key: ValueKey('elem-frac-box-$name'),
          onTap: _resolved ? null : () => setState(() => _field = field),
          child: Container(
            constraints: const BoxConstraints(minWidth: 52),
            height: 34,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _field == field && !_resolved ? EyChrome.seal : EyChrome.line,
                width: _field == field && !_resolved ? 2.5 : 1,
              ),
            ),
            child: Text(value.isEmpty ? ' ' : value, style: const TextStyle(color: EyChrome.ink, fontSize: 22, fontWeight: FontWeight.w900)),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_hasWhole) ...[box(0, _whole, 'whole'), const SizedBox(width: 8)],
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            box(1, _num, 'num'),
            Container(key: const ValueKey('elem-frac-bar'), width: 64, height: 3, margin: const EdgeInsets.symmetric(vertical: 3), color: EyChrome.ink),
            box(2, _den, 'den'),
          ],
        ),
      ],
    );
  }

  String? get _reaction {
    final prompt = beat.prompt;
    if (prompt == null || _picked == null) return null;
    return prompt.reactions[_picked!];
  }

  Widget _bottom() {
    return Row(
      children: [
        OutlinedButton(
          key: const ValueKey('elem-concept-prev'),
          style: _compactKey(elemOutlined()),
          onPressed: _index == 0 && _beat == 0 ? null : _prev,
          child: const Text('이전'),
        ),
        if (_canOpenSupplement || _inSupplement) ...[
          const SizedBox(width: 8),
          OutlinedButton(
            key: ValueKey(_inSupplement ? 'elem-concept-main' : 'elem-concept-supplement'),
            style: _compactKey(elemOutlined()),
            onPressed: _inSupplement ? _leaveSupplement : _enterSupplement,
            child: Text(_inSupplement ? '본편으로' : '보충학습'),
          ),
        ],
        const SizedBox(width: 8),
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('elem-step-bar'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _track.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _StepChip(
                      label: _inSupplement
                          ? '보충 ${i + 1}'
                          : (_track[i].isIntro ? '시작' : 'Step ${_stepNumber(i)}'),
                      current: i == _index,
                      onTap: () {
                        ElemPageSfx.play(ElemSfxEvent.tap);
                        _goto(step: i, beat: 0);
                      },
                      index: i,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: ValueKey(_last ? (_inSupplement ? 'elem-concept-main-next' : 'elem-concept-finish') : 'elem-concept-next'),
          style: _compactKey(elemFilled()),
          onPressed: _canNext ? _next : null,
          child: Text(_last ? (_inSupplement ? '본편으로' : widget.finishLabel) : '다음'),
        ),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.label, required this.current, required this.onTap, required this.index});

  final String label;
  final bool current;
  final VoidCallback onTap;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: current ? EyChrome.seal : EyChrome.paperDeep,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: ValueKey('elem-step-chip-$index'),
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              color: current ? EyChrome.scheme.onPrimary : EyChrome.ink,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
