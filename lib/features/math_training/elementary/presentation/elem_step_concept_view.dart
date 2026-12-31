/// 스텝 개념 화면: 왼쪽 정보 판(종이 카드), 오른쪽 호롱이 대사·입력, 아래 Step 단계.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_readable_choice.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_circular_permutation_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show elemTypeKey, elemUpperTreeId;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_solve_aid.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';

import 'package:morpheusmath/features/math_training/elementary/presentation/elem_branch.dart' show ElemBranches;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart' show ElemExternalFigures;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_graph_recall.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_guide_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_probability_reference.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_solve_aid_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_synthetic_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_choice_mark.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart';

class ElemStepConceptView extends StatefulWidget {
  const ElemStepConceptView({
    super.key,
    required this.title,
    required this.plan,
    this.finishLabel = '이 유형으로 연습',
    this.onFinish,
    this.showRightScale,
    this.koreanSteps = false,
    this.wideChoices = false,
    this.wrapChoices = false,
    this.figureCanAdvance = false,
    this.stepPicker = false,
    this.twoTapConfirm = false,
    this.numberedChoices = false,
    this.accumulateDialogue = false,
    this.headerAction,
  });

  final String title;
  final ElemLessonPlan plan;
  final String finishLabel;
  final VoidCallback? onFinish;

  /// null 이면 오른쪽이 연습장일 때만 숨긴다. 과학 수학 흐름은 false(글자 크기 단추 한 줄만).
  final bool? showRightScale;

  /// true 이면 칩·오른쪽 글을 「1단계」처럼 한글로(과학 수학 흐름). 기본은 수학의 「Step 1」.
  final bool koreanSteps;

  /// true 이면 보기 글이 긴 물음(8자 이상 보기가 하나라도)은 한 줄에 하나씩 넓게 놓는다(사회 수학 흐름).
  /// 기본 false: 수학 · 과학은 예전처럼 80칸 보기 그대로.
  final bool wideChoices;

  /// Opt-in readable text-only cards, without shrinking long prose.
  final bool wrapChoices;

  /// true 이면 그림 칸의 부품(갈림 카드 [ElemBranchCard] 등)이 [ElemStepAdvance.maybeOf] 로 「다음」을 대신 누를 수 있다.
  /// 기본 false: 수학은 예전 그대로(부품이 넘기지 않는다).
  final bool figureCanAdvance;

  /// true 이면 아래 단계 칩 줄 대신 상단 바(뒤로가기와 설정 사이)에 「2/4 단계 이름 ▾」 칩 하나만 두고,
  /// 누르면 단계 목록이 팝업으로 열린다(과학 v2 · 2026-12-05 t3232u, 사회 MidSocLessonPicker 와 같은 방식).
  /// 기본 false: 수학은 예전 그대로(아래 칩 줄).
  final bool stepPicker;

  /// true 이면 보기(①~⑤ · ㄱㄴㄷ 번호 선지 포함)를 두 번 터치해 확정한다: 첫 터치는 강조 + 「한 번 더 누르면 확정」(처음 3번만),
  /// 같은 보기를 다시 터치하면 채점, 다른 보기는 선택만 옮긴다(과학 v2 문제 화면 · 2026-12-05 t3258u). 기본 false: 한 번 터치로 바로 답한다.
  final bool twoTapConfirm;

  /// true 이면 객관식 보기에 원문자(① ② ③ …)를 붙여 보인다(시험지 형식 · 과학 v2 · 2026-12-05 t3260u).
  /// 선지 데이터는 그대로 두고 [elemMarkedChoice] 로 붙인다. 기본 false.
  final bool numberedChoices;

  /// Keeps visited dialogue and answer attempts above the current message.
  /// Legacy lessons keep the step-by-step panel unless they enable this mode.
  final bool accumulateDialogue;

  final Widget? headerAction;

  @override
  State<ElemStepConceptView> createState() => _ElemStepConceptViewState();
}

/// 그림 칸 부품이 개념 틀의 「다음」을 부르는 통로([ElemStepConceptView.figureCanAdvance] 가 켜졌을 때만 있다).
class ElemStepAdvance extends InheritedWidget {
  const ElemStepAdvance({super.key, required this.next, required super.child});

  /// 지금 대사에서 다음으로(물음이 풀리지 않았으면 아무것도 하지 않는다).
  final VoidCallback next;

  static ElemStepAdvance? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ElemStepAdvance>();

  @override
  bool updateShouldNotify(ElemStepAdvance old) => false;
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

class _ElemStepConceptViewState extends State<ElemStepConceptView> with ElemTwoTapState<ElemStepConceptView> {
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
  var _progressPromptOpen = false;
  var _correct = false;
  final _done = <String>{};
  final _visitedTalk = <(bool, int, int)>{};
  final _talkAttempts = <String, List<({String answer, String reply, bool correct})>>{};
  var _inSupplement = false;
  var _suppStep = 0;

  /// 아래 단계 칩: 지금 칩이 「다음」 단추 옆에서 잘리지 않게 보이는 곳으로 굴린다(2026-12-05).
  final _chipKeys = <int, GlobalKey>{};
  String? _chipShown;

  GlobalKey _chipKey(int i) => _chipKeys.putIfAbsent(i, () => GlobalKey(debugLabel: 'elem-step-chip-$i'));

  void _keepChipVisible() {
    final tag = '${_inSupplement ? 's' : 'm'}$_index';
    if (_chipShown == tag) return;
    _chipShown = tag;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _chipKeys[_index]?.currentContext;
      if (ctx == null) return;
      final reduce = ElemPageMotion.off(context);
      Scrollable.ensureVisible(ctx, alignment: .5, duration: reduce ? Duration.zero : const Duration(milliseconds: 220), curve: Curves.easeOutCubic);
    });
  }
  var _returnStep = 0;
  var _returnBeat = 0;
  final _ink = ElemInkSession();
  final _inkByStep = <String, ElemInkController>{};

  /// 풀이 도움 자료: 예제로 보인 걸음 수 · 힌트 그림 위 필기(장면마다) · 칠판 글 높이 재기용 키.
  final _workedShown = <String, int>{};
  final _hintInk = <String, ElemInkController>{};
  final _boardContentKey = GlobalKey();
  final _boardWorkKey = GlobalKey();

  /// 정답·오답 뒤에 붙는 호롱이 대사(반응)가 화면 아래로 밀리면 그 칸이 보이게 끌어온다.
  final _feedbackKey = GlobalKey(debugLabel: 'elem-step-feedback');


  String get _inkKey => '${_inSupplement ? 's' : 'm'}-$_index';

  void _bindInk({bool notify = false}) {
    final ink = _inkByStep.putIfAbsent(_inkKey, ElemInkController.new);
    _ink.bind(ink, notify: notify);
  }

  @override
  void initState() {
    super.initState();
    _bindInk();
    if (widget.twoTapConfirm) initTwoTap();
    _markTalkVisited();
  }

  @override
  void dispose() {
    for (final c in _inkByStep.values) {
      c.dispose();
    }
    for (final c in _hintInk.values) {
      c.dispose();
    }
    _ink.dispose();
    super.dispose();
  }

  ElemLessonPlan get _plan => widget.plan;
  List<ElemConceptStep> get _track => _inSupplement ? _plan.supplements : _plan.steps;
  int get _index => _inSupplement ? _suppStep : _step;
  ElemConceptStep get step => _track[_index];
  ElemStepBeat get beat => step.beats[_beat];
  String get _key => '${_inSupplement ? 's' : 'm'}-$_index-$_beat';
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
    twoTapClear();
    _tries = 0;
    final already = keepDone && _done.contains(_key);
    _resolved = already;
    _correct = already;
    final entries = widget.accumulateDialogue ? _talkAttempts[_key] : null;
    if (entries != null) {
      if (entries.isNotEmpty) {
        _tries = entries.length;
        _picked = entries.last.answer;
        _correct = entries.last.correct;
      }
    }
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
      _bindInk();
      _markTalkVisited();
    });
    if (widget.accumulateDialogue) _scrollToNewTalk();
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
      _bindInk();
      _markTalkVisited();
    });
    if (widget.accumulateDialogue) _scrollToNewTalk();
  }

  void _leaveSupplement() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      _inSupplement = false;
      _forward = false;
      _step = _returnStep;
      _beat = _returnBeat;
      _resetBeat(keepDone: true);
      _bindInk();
      _markTalkVisited();
    });
    if (widget.accumulateDialogue) _scrollToNewTalk();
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

  Future<void> _showProgressPrompt() async {
    if (_progressPromptOpen || _canNext) return;
    final prompt = beat.prompt!;
    final (title, message, action) = switch (prompt) {
      _ when _worked != null => (
        '풀이를 마저 볼까요?',
        '풀이 칸에서 남은 과정을 보면 다음으로 넘어갈 수 있어요.',
        '풀이 이어 보기',
      ),
      _ when widget.twoTapConfirm && tapArmed != null => (
        '고른 보기를 확정해 볼까요?',
        '같은 보기를 한 번 더 눌러 답을 확인해 주세요.',
        '보기로 돌아가기',
      ),
      _ when _tries > 0 => (
        '정답을 다시 찾아볼까요?',
        '아직 답을 확인하는 중이에요. 힌트나 호롱이의 설명을 보고 다시 풀어 보세요.',
        '다시 풀기',
      ),
      _ when prompt.isOpenChoice => (
        '어떻게 생각하는지 골라 볼까요?',
        '보기를 고르면 호롱이의 이야기를 이어서 들을 수 있어요.',
        '보기 고르기',
      ),
      _ => (
        '먼저 답을 찾아볼까요?',
        '이 문제의 답을 확인한 뒤 다음으로 넘어갈 수 있어요.',
        '문제로 돌아가기',
      ),
    };
    _progressPromptOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          key: const ValueKey('elem-concept-progress-prompt'),
          title: Text(title),
          content: Text(message),
          actions: [
            FilledButton(
              key: const ValueKey('elem-concept-progress-return'),
              style: elemFilled(),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(action),
            ),
          ],
        ),
      );
    } finally {
      _progressPromptOpen = false;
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
    if (!prompt.isOpenChoice) {
      ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    }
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
      if (widget.accumulateDialogue) {
        (_talkAttempts[_key] ??= []).add((
          answer: raw,
          reply: _answerReply(prompt, raw, ok),
          correct: ok,
        ));
      }
    });
    // 보기 아래에 호롱이 반응·힌트가 붙으면 다음 프레임에 그 칸까지 스크롤한다.
    _scrollToNewTalk();
  }

  /// 오른쪽 대화 칸에서 새로 붙은 대사가 보이도록 아래로 내린다.
  void _scrollToNewTalk() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _feedbackKey.currentContext;
      if (ctx == null) return;
      final reduce = ElemPageMotion.off(context);
      Scrollable.ensureVisible(
        ctx,
        alignment: 1.0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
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
  bool get _signedKey => elemUpperTreeId(_plan.treeId);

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

  /// 지금 장면이 호롱이 풀어 주는 예제면 그 풀이 도움 자료, 아니면 null.
  ElemWorkedExample? get _worked => beat.prompt?.aid?.worked;

  int get _workedCount => _workedShown[_key] ?? 0;

  void _workedNext() {
    final w = _worked;
    if (w == null) return;
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      final n = (_workedCount + 1).clamp(0, w.steps.length);
      _workedShown[_key] = n;
      if (n >= w.steps.length) {
        _resolved = true;
        _correct = true;
        _done.add(_key);
      }
    });
    // 폰처럼 칠판이 낮으면 새로 쌓인 풀이 줄이 아래로 밀려 가려지므로, 그 줄이 보이게 끌어온다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _boardWorkKey.currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(
        ctx,
        duration: ElemPageMotion.off(context) ? Duration.zero : const Duration(milliseconds: 160),
        alignment: 1.0,
      );
    });
  }

  /// 예제 칠판: 맨 위 큰 줄 + 지금까지 보인 풀이 줄(마지막 줄이 강조).
  _BoardView _workedBoard(ElemWorkedExample w, ElemStepPrompt prompt) {
    final lines = [
      for (final s in w.steps.take(_workedCount))
        if (s.board.isNotEmpty) s.board,
    ];
    final labeled = [for (var i = 0; i < lines.length; i++) _labelWork(i + 1, lines[i])];
    return _BoardView(
      expr: w.expr.isNotEmpty ? w.expr : prompt.question,
      rule: '',
      done: labeled.length > 1 ? labeled.sublist(0, labeled.length - 1) : const [],
      current: labeled.isEmpty ? '' : labeled.last,
    );
  }

  _BoardView _boardView() {
    final w = _worked;
    if (w != null) return _workedBoard(w, beat.prompt!);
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

  /// 줄 앞에 붙은 칠판 번호만 돌려준다. 번호가 없으면 빈 글자.
  String _boardMarkOf(String line) {
    final t = line.trim();
    return t.isNotEmpty && _circ.contains(t[0]) ? t[0] : '';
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

  /// 아래 줄 「이전」 · 「보충학습」 · 그래프 다시 보기: 글자가 테두리에 붙지 않게 양옆 여백을 둔다(2026-12-05).
  ButtonStyle _sideKey(ButtonStyle base) => base.copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
        minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      );

  /// 「다음」만 가로를 조금 넓혀 누르기 쉽게 한다.
  ButtonStyle _nextKey(ButtonStyle base) => base.copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
        minimumSize: const WidgetStatePropertyAll(Size(96, 40)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      );

  @override
  Widget build(BuildContext context) {
    final page = _buildPage(context);
    final withBoardDefault = _plan.treeId == '고3-경우-01'
        ? ElemTextScaleDefault(
            left: 0.85,
            right: ElemTextScaleDefault.maybeOf(context)?.right ?? ElemTextScale.normal,
            child: page,
          )
        : page;
    return widget.figureCanAdvance
        ? ElemStepAdvance(next: () => _next(), child: withBoardDefault)
        : withBoardDefault;
  }

  Widget _buildPage(BuildContext context) {
    final reference = !_inSupplement && !step.isIntro &&
            ElemPageTypes.resolve(step.type) == ElemPageTypes.dialogue
        ? elemProbabilityReferenceFor(_plan.treeId, step.title)
        : null;
    return ElemConceptSpeechHost(
      grade: ElemPrereqMap.unitOfTree(_plan.treeId)?.grade,
      step: step,
      beatIndex: _beat,
      child: ElemPageScaffold(
        title: widget.title,
        right: widget.stepPicker
            ? ''
            : _inSupplement
            ? '보충 ${_suppStep + 1} / ${_plan.supplements.length}'
            : (step.isIntro ? '시작' : (widget.koreanSteps ? '${_stepNumber(_step)} / $_stepTotal단계' : 'Step ${_stepNumber(_step)} / $_stepTotal')),
        showRightScale: widget.showRightScale ?? !_isScratchRight,
        actions: [
          if (widget.stepPicker) _stepPickerChip(),
          if (widget.headerAction case final action?) action,
        ],
        body: ElemInkScope(
          session: _ink,
          toolbarAction: reference == null
              ? null
              : ElemProbabilityReferenceButton(reference: reference),
          child: ElemPageTransition(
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
                aidLeft: _aidLeft,
                resolved: _resolved || _done.contains(_key),
              ),
            ),
          ),
        ),
        bottom: _bottom(),
      ),
    );
  }

  /// 인트로를 뺀 Step 번호(1부터).
  int _stepNumber(int i) => _plan.steps.take(i + 1).where((s) => !s.isIntro).length;

  int get _stepTotal => _plan.steps.where((s) => !s.isIntro).length;

  /// 오른쪽이 연습장뿐인 문제 틀이면 오른쪽 글자 크기 단추를 숨긴다.
  bool get _isScratchRight {
    const problem = {
      ElemPageTypes.choice,
      ElemPageTypes.choiceFigure,
      ElemPageTypes.input,
      ElemPageTypes.inputFigure,
    };
    return problem.contains(ElemPageTypes.resolve(step.type));
  }

  /// 이 페이지에 속한 그림(어느 장면에 붙었든 처음 것).
  ElemFigure? get _stepFigure {
    for (final b in step.beats) {
      if (b.figure != null && !ElemBranches.isFigure(b.figure)) return b.figure;
    }
    return null;
  }


  /// 그래프 · 도형이 지금 화면에 안 보이면 다시 볼 직전 그림(중등 도형 단원, elem_graph_recall.dart). 없으면 null.
  ElemFigure? get _graphRecall => elemFigureRecall(_track, _index, _beat,
      shown: elemShownFigure(step.type, stepFigure: _stepFigure, boardFigure: _boardFigure), treeId: _plan.treeId);


  /// 같은 Step의 이전 장면 도형을 참고용으로 유지하고, 중등 도형 단원에서는 이전 Step의 도형도 이어 보여 준다.
  /// 새 그림이 나오면 그것을 쓰고, 지금 장면의 계산 줄(중간식·채움)이 칠판을 차지할 때만 잠시 숨긴다.
  ElemFigure? get _boardFigure {
    // 호롱이 풀어 주는 예제는 늘 글 칠판에 풀이 줄을 쌓는다(그림은 참고 칸에서 본다).
    if (_worked != null) return null;
    ElemFigure? fig;
    if (elemCarryGeometryFigure(_plan.treeId)) {
      for (var s = 0; s < _index && s < _track.length; s++) {
        if (_track[s].isIntro) continue;
        for (final b in _track[s].beats) {
          if (b.figure != null && !ElemBranches.isFigure(b.figure)) fig = b.figure;
        }
      }
    }
    for (var i = 0; i <= _beat && i < step.beats.length; i++) {
      if (step.beats[i].figure != null && !ElemBranches.isFigure(step.beats[i].figure)) fig = step.beats[i].figure;
    }
    if (fig == null) return null;
    final view = _boardView();
    // 안내 그래프 판은 계산 줄이 나와도 그림을 그대로 두고 한 판에 함께 보인다.
    if (view.current.isNotEmpty && !(fig is ElemPlaneFigure && fig.guideBoard)) return null;
    return fig;
  }

  Widget _board() {
    final visual = _inSupplement ? null : circularPermutationVisual(_plan.treeId, step.title);
    if (visual == null || _worked != null || _boardFigure != null) {
      return _ordinaryBoard();
    }
    final view = _boardView();
    final hasWork = view.expr.isNotEmpty || view.rule.isNotEmpty ||
        view.current.isNotEmpty || view.done.isNotEmpty;
    return Column(
      key: const ValueKey('elem-circular-permutation-left'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasWork) ...[
          Expanded(flex: 4, child: _ordinaryBoard(compactNotes: true)),
          const SizedBox(height: 6),
        ],
        Expanded(flex: 6, child: CircularPermutationBoard(visual: visual)),
      ],
    );
  }

  Widget _ordinaryBoard({bool compactNotes = false}) {
    final view = _boardView();
    final figure = _boardFigure;
    if (figure is ElemPlaneFigure && figure.guideBoard) {
      return ElemGuideBoard(
        figure: figure,
        label: step.title,
        expr: view.expr,
        rule: view.rule,
        done: view.done,
        current: view.current,
      );
    }
    if (figure != null) {
      return ElemFigureCard(
        cardKey: const ValueKey('elem-chalkboard'),
        figure: figure,
        label: step.title,
      );
    }
    return EyPaperCard(
      key: const ValueKey('elem-chalkboard'),
      padding: compactNotes
          ? const EdgeInsets.fromLTRB(12, 8, 12, 8)
          : const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: LayoutBuilder(
              builder: (context, c) {
                final baseExprSize = ElemText.boardSize(view.expr);
                // Compact notes share the column with the diagram and controls.
                final exprSize = compactNotes && baseExprSize > 24.0
                    ? 24.0
                    : baseExprSize;
                return ElemScrollHint(
                  child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                      key: _boardContentKey,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElemPaneLabel(step.title),
                        if (view.expr.isNotEmpty) ...[
                          SizedBox(height: compactNotes ? 7 : 12),
                          elemMathText(
                            view.expr,
                            key: const ValueKey('elem-board-expr'),
                            textAlign: exprSize < ElemText.boardExpr ? TextAlign.start : TextAlign.center,
                            style: TextStyle(color: EyChrome.ink, fontSize: exprSize, fontWeight: FontWeight.w900, height: exprSize < ElemText.boardExpr ? 1.35 : 1.25),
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
                              child: elemIsSyntheticBoardLine(view.done[i])
                                  ? ElemSyntheticBoardTable(
                                      key: ValueKey('elem-board-done-$i'),
                                      spec: elemStripBoardMark(view.done[i]),
                                      mark: _boardMarkOf(view.done[i]),
                                      compact: true,
                                    )
                                  : elemMathText(
                                view.done[i],
                                key: ValueKey('elem-board-done-$i'),
                                style: const TextStyle(color: EyChrome.inkSoft, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3),
                              ),
                            ),
                          if (view.current.isNotEmpty)
                            KeyedSubtree(
                              key: _boardWorkKey,
                              child: Container(
                              key: const ValueKey('elem-board-work'),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: EyChrome.choiceCorrect.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: EyChrome.coreBorder.withValues(alpha: 0.35)),
                              ),
                              child: elemIsSyntheticBoardLine(view.current)
                                  ? ElemSyntheticBoardTable(
                                      spec: elemStripBoardMark(view.current),
                                      mark: '',
                                      compact: false,
                                    )
                                  : elemMathText(
                                view.current,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: EyChrome.ink, fontSize: 24, fontWeight: FontWeight.w900, height: 1.25),
                              ),
                            ),
                            ),
                        ],
                      ],
                        ),
                      ],
                    ),
                  ),
                ),
                );
              },
            ),
    );
  }

  void _markTalkVisited() {
    if (widget.accumulateDialogue) {
      _visitedTalk.add((_inSupplement, _index, _beat));
    }
  }

  /// Only previously opened beats are replayed. Jumping to a page does
  /// not expose the unseen questions or replies in between.
  Iterable<Widget> _earlierTalk(double width) sync* {
    final prefix = _inSupplement ? 's' : 'm';
    for (var s = 0; s <= _index; s++) {
      final beats = _track[s].beats;
      final end = s == _index ? _beat : beats.length;
      for (var b = 0; b < end; b++) {
        if (!_visitedTalk.contains((_inSupplement, s, b))) continue;
        final item = beats[b];
        final id = '$prefix-$s-$b';
        final question = item.prompt?.question;
        if (item.speech.isNotEmpty) {
          yield ElemBubble(
            key: ValueKey('elem-talk-past-$id'),
            student: item.student,
            text: item.speech,
            maxWidth: width,
          );
        }
        if (question != null && question.isNotEmpty && question != item.speech) {
          yield ElemBubble(
            key: ValueKey('elem-talk-question-$id'),
            student: false,
            text: question,
            maxWidth: width,
          );
        }
        yield* _answerBubbles(id, width);
      }
    }
  }

  Iterable<Widget> _answerBubbles(String id, double width) sync* {
    final attempts = _talkAttempts[id] ?? const [];
    for (var i = 0; i < attempts.length; i++) {
      final message = attempts[i];
      yield Padding(
        key: ValueKey('elem-talk-answer-$id-$i'),
        padding: const EdgeInsets.only(top: 4),
        child: ElemBubble(
          student: true,
          text: message.answer,
          maxWidth: width,
        ),
      );
      yield Padding(
        key: ValueKey('elem-talk-reply-$id-$i'),
        padding: const EdgeInsets.only(bottom: 5),
        child: ElemBubble(
          student: false,
          text: message.reply,
          maxWidth: width,
        ),
      );
    }
  }

  String _answerReply(ElemStepPrompt prompt, String raw, bool correct) {
    final authored = prompt.reactions[raw];
    if (authored != null && authored.isNotEmpty) return authored;
    if (prompt.isOpenChoice) return '그렇게 생각했구나. 같이 살펴보자.';
    if (correct) return '맞았어!';
    if (_resolved) return prompt.solvedReveal;
    if (prompt.hint.isNotEmpty) return prompt.hint;
    return '아직 아니야. 다시 해 볼까?';
  }

  Widget _talk() {
    return EyPaperCard(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: LayoutBuilder(
        builder: (context, c) {
          return ElemScrollHint(
            child: SingleChildScrollView(
            key: const ValueKey('elem-talk-scroll'),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.accumulateDialogue) ..._earlierTalk(c.maxWidth),
                  if (beat.speech.isNotEmpty)
                    // The active beat alone keeps its existing reveal animation.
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
                      child: beat.prompt!.aid?.worked != null ? _workedPane(beat.prompt!, c.maxWidth) : _promptPane(beat.prompt!),
                    ),
                  ],
                  // 갈림 카드는 큰 그림 칸 대신 말풍선 아래 작은 카드로(왼쪽 판에는 앞에서 보던 그림이 그대로 남는다).
                  if (ElemBranches.isFigure(beat.figure)) ...[
                    const SizedBox(height: 10),
                    ElemAppear(
                      key: ValueKey('elem-branch-$_step-$_beat'),
                      delay: (beat.speech.isEmpty ? Duration.zero : ElemPageMotion.typing) + ElemPageMotion.afterMessage,
                      child: Builder(builder: (bc) => ElemExternalFigures.buildLoose(bc, beat.figure! as ElemExternalFigure)),
                    ),
                  ],
                  KeyedSubtree(key: _feedbackKey, child: const SizedBox(height: 1)),
                ],
              ),
            ),
          ),
          );
        },
      ),
    );
  }

  Widget _workedPane(ElemStepPrompt prompt, double maxWidth) {
    return ElemWorkedPane(
      example: prompt.aid!.worked!,
      question: prompt.question,
      answer: prompt.answer,
      shown: _workedCount,
      onNext: _workedNext,
      maxWidth: maxWidth,
    );
  }

  /// 왼쪽 판에 참고 칸 · 힌트 탭을 입힌다(이 장면에 풀이 도움 자료가 있을 때만).
  Widget Function(Widget base)? get _aidLeft {
    final aid = beat.prompt?.aid;
    if (aid == null || !aid.hasPanel) return null;
    return (base) => ElemAidPane(
          aid: aid,
          board: base,
          hintInk: _hintInk.putIfAbsent(_key, ElemInkController.new),
          resetKey: _key,
          contentKey: _boardContentKey,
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
        if (prompt.isChoice) _choicesWithHint(prompt) else _keypad(),
        if (widget.accumulateDialogue)
          ..._answerBubbles(_key, 460)
        else ...[
        if (_tries > 0 && !_correct) ...[
          const SizedBox(height: 8),
          Text(
            _resolved ? '정답을 함께 보자.' : '아직 아니야. 다시 해 볼까? (${prompt.maxTries - _tries}번 남았어)',
            key: const ValueKey('elem-step-wrong'),
            style: const TextStyle(color: EyChrome.wrongInk, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
        if (_correct && !prompt.isOpenChoice) ...[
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
      ],
    );
  }

  /// 보기 글이 긴 물음(사회 · 과학의 문장형 보기): 80칸에 줄여 넣으면 글씨가 읽을 수 없이 작아지므로
  /// 한 줄에 하나씩, 칸 너비 그대로 늘리고 글이 길면 줄을 바꾼다(2026-12-05, [ElemStepConceptView.wideChoices] 일 때만).
  static bool longChoices(ElemStepPrompt prompt) => prompt.choices.any((c) => c.characters.length > 7);

  /// 두 번 터치 방식(twoTapConfirm)이 켜졌을 때 첫 터치로 강조된 보기에 굵은 테두리를 준다.
  WidgetStateProperty<BorderSide?>? _armedSide(String c) =>
      widget.twoTapConfirm && !_resolved && tapArmed == c ? WidgetStatePropertyAll(BorderSide(color: EyChrome.ink, width: 3)) : null;

  /// 방금 확정한 보기를 한 번 튀게 한다.
  Widget _popWrap(String c, Widget button) => widget.twoTapConfirm ? ElemTwoTapPop(active: _picked == c && (_resolved || _tries > 0), child: button) : button;

  /// 보기를 터치했다: 두 번 터치 방식이면 첫 터치는 강조, 같은 보기를 다시 터치하면 확정한다.
  void _tapChoice(String c) {
    if (_resolved) return;
    if (!widget.twoTapConfirm) {
      _submit(c);
      return;
    }
    if (twoTap(c, _key)) _submit(c);
  }

  Widget _choicesWithHint(ElemStepPrompt prompt) {
    final cs = _choices(prompt);
    if (!widget.twoTapConfirm) return cs;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      cs,
      if (tapHintOn && tapArmed != null && !_resolved) const Align(alignment: Alignment.centerLeft, child: ElemTwoTapHint()),
    ]);
  }

  /// 보기에 보여 줄 글(원문자 붙임 여부는 [ElemStepConceptView.numberedChoices]).
  String _label(ElemStepPrompt prompt, int i) => widget.numberedChoices ? elemMarkedChoice(i, prompt.choices[i]) : prompt.choices[i];

  /// 시험지 ㄱㄴㄷ 보기(짧은 선지 5개 이하)는 스크롤 없이 한눈에 들어오게 촘촘히 놓는다.
  static bool examChoices(ElemStepPrompt prompt) => prompt.choices.length >= 3 && prompt.choices.every((c) => RegExp(r'^[ㄱㄴㄷㄹ, ]+$').hasMatch(c));

  Widget _choices(ElemStepPrompt prompt) {
    if (widget.wrapChoices) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < prompt.choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ElemReadableChoice(
                text: _label(prompt, i),
                style: const TextStyle(color: EyChrome.ink, fontSize: 16, height: 1.25, fontWeight: FontWeight.w800),
                horizontalSpace: 24,
                buildOption: (label) => _popWrap(prompt.choices[i], OutlinedButton(
                  key: ValueKey('elem-step-choice-$i'),
                  style: elemOutlined().copyWith(
                    alignment: Alignment.centerLeft,
                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
                    backgroundColor: WidgetStatePropertyAll(_choiceFill(prompt, prompt.choices[i])),
                    foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                    side: _armedSide(prompt.choices[i]),
                  ),
                  onPressed: _resolved ? null : () => _tapChoice(prompt.choices[i]),
                  child: label,
                )),
              ),
            ),
        ],
      );
    }
    if (widget.numberedChoices && examChoices(prompt)) {
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < prompt.choices.length; i++)
            _popWrap(
              prompt.choices[i],
              SizedBox(
                height: 38,
                child: OutlinedButton(
                  key: ValueKey('elem-step-choice-$i'),
                  style: _compactKey(elemOutlined()).copyWith(
                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
                    backgroundColor: WidgetStatePropertyAll(_choiceFill(prompt, prompt.choices[i])),
                    foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                    side: _armedSide(prompt.choices[i]),
                  ),
                  onPressed: _resolved ? null : () => _tapChoice(prompt.choices[i]),
                  child: FittedBox(fit: BoxFit.scaleDown, child: elemMathText(_label(prompt, i), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.1))),
                ),
              ),
            ),
        ],
      );
    }
    if (widget.wideChoices && longChoices(prompt)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < prompt.choices.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == prompt.choices.length - 1 ? 0 : 6),
              child: _popWrap(prompt.choices[i], OutlinedButton(
                key: ValueKey('elem-step-choice-$i'),
                style: _compactKey(elemOutlined()).copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 7)),
                  alignment: Alignment.centerLeft,
                  backgroundColor: WidgetStatePropertyAll(_choiceFill(prompt, prompt.choices[i])),
                  foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                  side: _armedSide(prompt.choices[i]),
                ),
                onPressed: _resolved ? null : () => _tapChoice(prompt.choices[i]),
                child: elemMathText(_label(prompt, i), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.25)),
              )),
            ),
        ],
      );
    }
    // 짧은 낱말 보기(4~7자, 예: 「초록과 파랑」): 80칸에 줄여 넣으면 글이 테두리에 붙으므로
    // 글 너비 + 안쪽 여백 14로 늘린다(최소 80). 수 보기(1~3자)와 수학(wideChoices: false)은 80칸 그대로(2026-12-05 rest).
    if (widget.wideChoices && prompt.choices.any((c) => c.characters.length > 3)) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < prompt.choices.length; i++)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 80, minHeight: 44),
              child: _popWrap(prompt.choices[i], OutlinedButton(
                key: ValueKey('elem-step-choice-$i'),
                style: _compactKey(elemOutlined()).copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
                  backgroundColor: WidgetStatePropertyAll(_choiceFill(prompt, prompt.choices[i])),
                  foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                  side: _armedSide(prompt.choices[i]),
                ),
                onPressed: _resolved ? null : () => _tapChoice(prompt.choices[i]),
                child: elemMathText(_label(prompt, i), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.2)),
              )),
            ),
        ],
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < prompt.choices.length; i++)
          SizedBox(
            width: 80,
            height: 40,
            child: _popWrap(prompt.choices[i], OutlinedButton(
              key: ValueKey('elem-step-choice-$i'),
              style: _compactKey(elemOutlined()).copyWith(
                backgroundColor: WidgetStatePropertyAll(_choiceFill(prompt, prompt.choices[i])),
                foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                  side: _armedSide(prompt.choices[i]),
              ),
              onPressed: _resolved ? null : () => _tapChoice(prompt.choices[i]),
              child: FittedBox(fit: BoxFit.scaleDown, child: elemMathText(_label(prompt, i), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
            )),
          ),
      ],
    );
  }

  Color _choiceFill(ElemStepPrompt prompt, String c) {
    if (widget.twoTapConfirm && !_resolved && tapArmed == c) return kElemTwoTapArmedFill;
    if (prompt.isOpenChoice) {
      return _picked == c ? kElemTwoTapArmedFill : EyChrome.paperCard;
    }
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

  /// 단계 이름(칩 · 목록 공용).
  String _trackName(int i) {
    final st = _track[i];
    if (_inSupplement) return '보충 ${i + 1}';
    if (st.isIntro) return '시작';
    final t = st.title.replaceFirst(RegExp(r'^Step\s*\d+\s*[·:.-]?\s*'), '').trim();
    return t.isEmpty ? '${_stepNumber(i)}단계' : t;
  }

  /// 상단 바의 「지금 단계 ▾」 칩([ElemStepConceptView.stepPicker]).
  Widget _stepPickerChip() {
    final n = _track.length;
    final w = MediaQuery.maybeOf(context)?.size.width ?? 1000;
    final maxW = math.min(math.min(w * .34, 380.0), math.max(64.0, w - 420));
    final short = maxW < 130;
    final numbered = _inSupplement ? '${_index + 1}/$n' : (step.isIntro ? '시작' : '${_stepNumber(_index)}/$_stepTotal');
    final label = short || step.isIntro ? numbered : '$numbered ${_trackName(_index)}';
    const ink = EyChrome.ink;
    return PopupMenuButton<int>(
      key: const ValueKey('elem-step-picker'),
      tooltip: '단계 고르기',
      position: PopupMenuPosition.under,
      constraints: BoxConstraints(minWidth: 220, maxWidth: (w * .5).clamp(260.0, 440.0)),
      initialValue: _index,
      onSelected: (i) {
        ElemPageSfx.play(ElemSfxEvent.tap);
        _goto(step: i, beat: 0);
      },
      itemBuilder: (context) => [
        for (var i = 0; i < n; i++)
          PopupMenuItem<int>(
            key: ValueKey('elem-step-chip-$i'),
            value: i,
            height: 40,
            child: Row(children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: i == _index ? EyChrome.ink : (i < _index ? const Color(0xFF3E8E5A) : const Color(0xFFD5CFD2))),
                child: Text(i < _index ? '✓' : (_track[i].isIntro && !_inSupplement ? '•' : '${_inSupplement ? i + 1 : _stepNumber(i)}'),
                    textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(_trackName(i),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: i == _index ? FontWeight.w900 : FontWeight.w600, color: ink)),
              ),
            ]),
          ),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.fromLTRB(12, 5, 4, 5),
          decoration: BoxDecoration(color: const Color(0xFFF3EEE4), borderRadius: BorderRadius.circular(18), border: Border.all(color: ink.withValues(alpha: .3))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(
              child: Text(label,
                  key: const ValueKey('elem-step-current'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: ink)),
            ),
            const Icon(Icons.arrow_drop_down_rounded, color: ink, size: 24),
          ]),
        ),
      ),
    );
  }

  Widget _bottom() {
    _keepChipVisible();
    final tight = (MediaQuery.maybeOf(context)?.textScaler.scale(10) ?? 10) > 11.5 || (MediaQuery.maybeOf(context)?.size.width ?? 1000) < 900;
    return Row(
      children: [
        OutlinedButton(
          key: const ValueKey('elem-concept-prev'),
          style: _sideKey(elemOutlined()),
          onPressed: _index == 0 && _beat == 0 ? null : _prev,
          child: const Text('이전'),
        ),
        if (_canOpenSupplement || _inSupplement) ...[
          const SizedBox(width: 8),
          OutlinedButton(
            key: ValueKey(_inSupplement ? 'elem-concept-main' : 'elem-concept-supplement'),
            style: _sideKey(elemOutlined()),
            onPressed: _inSupplement ? _leaveSupplement : _enterSupplement,
            child: Text(_inSupplement ? '본편으로' : '보충학습'),
          ),
        ],
        if (_graphRecall case final graph?) ...[
          const SizedBox(width: 8),
          OutlinedButton(
            key: const ValueKey('elem-concept-graph-recall'),
            style: _sideKey(elemOutlined()),
            onPressed: () => showElemFigureZoom(context, graph, title: '${elemRecallLabel(graph)} 다시 보기'),
            child: Text(elemRecallLabel(graph)),
          ),
        ],
        const SizedBox(width: 8),
        if (widget.stepPicker)
          const Spacer()
        else
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('elem-step-bar'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _track.length; i++)
                  Padding(
                    key: _chipKey(i),
                    padding: EdgeInsets.symmetric(horizontal: tight ? 2 : 3),
                    child: _StepChip(
                      tight: tight,
                      label: _inSupplement
                          ? '보충 ${i + 1}'
                          : (_track[i].isIntro ? '시작' : (widget.koreanSteps ? '${_stepNumber(i)}단계' : 'Step ${_stepNumber(i)}')),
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
        Semantics(
          key: _canNext ? null : const ValueKey('elem-concept-progress-blocked'),
          hint: _canNext ? null : '아직 넘어갈 수 없어요. 눌러서 안내를 확인하세요.',
          child: FilledButton(
            key: ValueKey(_last ? (_inSupplement ? 'elem-concept-main-next' : 'elem-concept-finish') : 'elem-concept-next'),
            style: _nextKey(_canNext
              ? elemFilled()
              : elemFilled().copyWith(
                  backgroundColor: const WidgetStatePropertyAll(EyChrome.disabledFill),
                  foregroundColor: const WidgetStatePropertyAll(EyChrome.disabledInk),
                  side: const WidgetStatePropertyAll(BorderSide(color: EyChrome.line)),
                )),
            onPressed: _canNext ? _next : _showProgressPrompt,
            child: Text(_last ? (_inSupplement ? '본편으로' : widget.finishLabel) : '다음'),
          ),
        ),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.label, required this.current, required this.onTap, required this.index, this.tight = false});

  /// 좁은 화면 · 큰 글자: 칩 양옆 여백을 줄여 더 많은 칩이 「다음」 앞에 들어가게.
  final bool tight;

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
          padding: EdgeInsets.symmetric(horizontal: tight ? 6 : 8, vertical: 6),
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
