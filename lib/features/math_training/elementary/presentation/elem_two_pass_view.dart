/// 호롱이 「두 번 풀이」 안내 화면([ElemTwoPass]): 난도가 오른 문제 앞에서
/// ① 호롱이 문제 유형을 한 번 설명하고(무엇을 묻나 · 중요한 값 · 첫 걸음),
/// ② 같은 문제를 학생과 한 걸음씩 다시 풀며(호롱이 작은 질문 → 학생이 보기 누름 → 호롱 반응 → 칠판에 결과가 쌓임),
/// ③ 문제 전체를 직접 풀러 간다([onDone]).
///
/// 왼쪽은 문제 · 그림 · 쌓이는 칠판, 오른쪽은 호롱이 대화다. 폰은 그림 | 칠판 가로 배치, 태블릿은 위 그림 / 아래 칠판.
///
/// 선택 사항(기본값은 수학의 원래 흐름 그대로):
/// - [ElemTwoPassView.explainFirst]: 1회차에 유형 설명 뒤 호롱이 걸음마다 직접 풀어 설명한다(칠판도 함께 쌓임).
///   2회차는 칠판을 비우고 같은 걸음을 학생에게 묻는다(과학 수학식 흐름).
/// - [ElemTwoPassView.studentBubble]: false 면 학생 말풍선을 띄우지 않고, 고른 보기를 표시된 보기 칩(✓/✗)으로만 남긴다
///   (과학 원칙: 말하는 사람은 호롱이 하나).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_synthetic_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart' show ElemChatMessage;
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_choice_mark.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

enum _MsgKind { horong, student, pick }

class _Msg {
  const _Msg(this.kind, this.text, {this.ok = false});
  final _MsgKind kind;
  final String text;

  /// [_MsgKind.pick] 일 때 맞게 골랐는지.
  final bool ok;
}

class ElemTwoPassView extends StatefulWidget {
  const ElemTwoPassView({
    super.key,
    required this.problem,
    required this.guide,
    required this.onDone,
    this.explainFirst = false,
    this.studentBubble = true,
    this.twoTapConfirm = false,
    this.numberedChoices = false,
  });

  final ElemProblem problem;
  final ElemTwoPass guide;

  /// 1회차: 호롱이 유형 설명 뒤 걸음마다 직접 풀어 설명(→ 2회차에 같은 걸음을 묻는다).
  final bool explainFirst;

  /// true 이면 보기를 두 번 터치해 확정한다(첫 터치는 강조 + 안내, 같은 보기를 다시 터치하면 채점 · 2026-12-05 t3258u). 기본 false.
  final bool twoTapConfirm;

  /// true 이면 보기에 원문자(① ② …)를 붙여 보인다(시험지 형식 · 2026-12-05 t3260u). 기본 false.
  final bool numberedChoices;

  /// false 면 학생 말풍선 대신 고른 보기를 표시된 칩으로만 남긴다.
  final bool studentBubble;

  /// 「문제 풀러 가기」(또는 「바로 풀기」)를 눌렀을 때.
  final VoidCallback onDone;

  @override
  State<ElemTwoPassView> createState() => _ElemTwoPassViewState();
}

class _ElemTwoPassViewState extends State<ElemTwoPassView>
    with ElemTwoTapState<ElemTwoPassView> {
  /// -1 = 1회차(설명), 0.. = 2회차 걸음 번호, steps.length = 끝(직접 풀기 전).
  var _phase = -1;
  var _tries = 0;
  var _resolved = false;

  /// [ElemTwoPassView.explainFirst] 1회차: 호롱이 설명한 걸음 수(0 = 아직), [_exDone] = 마지막 정리까지 들음.
  var _exShown = 0;
  var _exDone = false;
  var _showHistory = false;
  final _closing = <String>[];
  var _closingShown = 0;

  /// 2회차 지금 걸음에서 이미 고른(틀린) 보기.
  final _wrongPicked = <int>{};
  final _msgs = <_Msg>[];
  final _board = <String>[];
  final _scroll = ScrollController();

  ElemTwoPass get _g => widget.guide;

  @override
  void initState() {
    super.initState();
    if (widget.twoTapConfirm) initTwoTap();
    final entry = _g.entryPrompt?.trim() ?? '';
    final opening = entry.isNotEmpty
        ? entry
        : _g.workedExample != null
        ? '먼저 같은 유형의 예제를 볼까요?'
        : widget.explainFirst
        ? '먼저 제가 이 문제를 한 단계씩 풀어 볼게요.'
        : '먼저 어떤 순서로 풀면 좋을지 같이 살펴봐요.';
    // 예제가 있는 유형별 풀이 학습은 시작할 때 풀 문제 전체를 대화에서도 먼저 보여 준다(2026-12-30).
    // 문제 전문은 왼쪽 맨 위 「문제」 칸에 늘 보이므로, 대화에서는 되풀이하지 않는다(2026-12-30).
    _msgs.add(_Msg(_MsgKind.horong, opening));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 대화는 아래가 최신이라 목록을 거꾸로(reverse) 쌓아, 새 말풍선이 자라도 맨 아래가 따라 올라온다.
  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  /// 1회차 풀이 설명 한 걸음(정답 반응 앞의 「맞아요.」 같은 말은 떼어 낸다).
  String _explainText(int i) {
    final st = _g.steps[i];
    final own = st.explain;
    if (own != null && own.trim().isNotEmpty) return own;
    final why = st.ifRight.replaceFirst(
      RegExp(r'^(맞아요|정답이에요|좋아요)[.!]?\s*'),
      '',
    );
    return '${st.ask} 답은 「${st.choices[st.answer]}」이에요. $why';
  }

  void _explainNext() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      if (_exShown < _g.steps.length) {
        _msgs.add(
          _Msg(_MsgKind.horong, '${_exShown + 1}단계. ${_explainText(_exShown)}'),
        );
        _board.add(_g.steps[_exShown].board);
        _exShown += 1;
      } else {
        final summary =
            (_g.workedExample?.summary ?? widget.problem.explanation).trim();
        _msgs.add(
          _Msg(
            _MsgKind.horong,
            summary.isEmpty ? '지금까지의 풀이를 왼쪽에서 다시 볼 수 있어요.' : '정리하면, $summary',
          ),
        );
        _exDone = true;
      }
    });
    _toEnd();
  }

  void _startPass2() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      _phase = 0;
      _tries = 0;
      _resolved = false;
      _wrongPicked.clear();
      if (widget.explainFirst) _board.clear();
      _msgs.add(_Msg(_MsgKind.horong, _g.steps[0].ask));
    });
    _toEnd();
  }

  /// 보기 터치: 두 번 터치 방식이면 첫 터치는 강조, 같은 보기를 다시 터치하면 확정.
  String _lbl(List<String> cs, int i) =>
      widget.numberedChoices ? elemMarkedChoice(i, cs[i]) : cs[i];

  void _tapPick(int i) {
    if (_phase < 0 || _phase >= _g.steps.length || _resolved) return;
    if (widget.twoTapConfirm && !twoTap(i, _phase)) return;
    _pick(i);
  }

  void _pick(int i) {
    if (_phase < 0 || _phase >= _g.steps.length || _resolved) return;
    final st = _g.steps[_phase];
    final ok = i == st.answer;
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    setState(() {
      twoTapClear();
      _msgs.add(
        widget.studentBubble
            ? _Msg(_MsgKind.student, st.choices[i])
            : _Msg(_MsgKind.pick, _lbl(st.choices, i), ok: ok),
      );
      if (!ok) _wrongPicked.add(i);
      _tries += 1;
      if (ok) {
        _msgs.add(_Msg(_MsgKind.horong, st.ifRight));
        _resolved = true;
        _board.add(st.board);
      } else if (_tries >= 2) {
        // 두 번 틀리면 답을 알려 주고 넘어간다.
        _msgs.add(
          _Msg(
            _MsgKind.horong,
            '정답은 「${st.choices[st.answer]}」이에요. ${st.ifRight}',
          ),
        );
        _resolved = true;
        _board.add(st.board);
      } else {
        _msgs.add(_Msg(_MsgKind.horong, st.ifWrong));
      }
    });
    _toEnd();
  }

  void _next() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(() {
      _phase += 1;
      _tries = 0;
      _resolved = false;
      _wrongPicked.clear();
      if (_phase < _g.steps.length) {
        _msgs.add(_Msg(_MsgKind.horong, _g.steps[_phase].ask));
      } else {
        final comparison = _g.comparison?.trim() ?? '';
        final caution = _g.whyNot?.trim() ?? '';
        _closing.addAll([
          for (final alt in _g.alternatives)
            '다른 풀이도 있어요. 「${alt.name}」: ${alt.how}',
          if (comparison.isNotEmpty) '두 풀이를 견주면, $comparison',
          if (caution.isNotEmpty) '이런 경우는 조심해요. $caution',
          _g.handoff,
        ]);
        _appendClosing();
      }
    });
    _toEnd();
  }

  void _appendClosing() {
    if (_closingShown >= _closing.length) return;
    _msgs.add(_Msg(_MsgKind.horong, _closing[_closingShown++]));
  }

  void _nextClosing() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    setState(_appendClosing);
    _toEnd();
  }

  int get _currentMessageStart {
    final previous = _msgs.length - 2;
    if (previous >= 0 &&
        (_msgs[previous].kind == _MsgKind.student ||
            _msgs[previous].kind == _MsgKind.pick)) {
      return previous;
    }
    return _msgs.length - 1;
  }

  void _showGuide() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('풀이 길잡이'),
        content: SingleChildScrollView(child: _brief()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  ElemFigure? get _figure {
    final at = _phase >= 0
        ? _phase
        : (widget.explainFirst && _exShown > 0 ? _exShown - 1 : -1);
    if (at >= 0) {
      for (
        var i = (at < _g.steps.length ? at : _g.steps.length - 1);
        i >= 0;
        i--
      ) {
        final f = _g.steps[i].figure;
        if (f != null) return f;
      }
    }
    return _g.figure ??
        (_g.workedExample == null ? widget.problem.figure : null);
  }

  String get _stageLabel {
    if (_phase < 0) {
      if (widget.explainFirst && _exShown > 0)
        return _exDone ? '① 호롱이 풀이 정리' : '① 호롱이 풀이 $_exShown단계';
      return '① 먼저 설명';
    }
    return _phase < _g.steps.length ? '② 같이 풀기 ${_phase + 1}단계' : '③ 직접 풀기';
  }

  /// 학생이 고른 보기(말풍선 대신): 오른쪽에 붙는 표시된 보기 칩.
  Widget _pickChip(_Msg m) {
    final col = m.ok ? const Color(0xFF2E7D4F) : const Color(0xFFC0392B);
    final chip = Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        label: m.ok ? '고른 보기 ${m.text}, 맞음' : '고른 보기 ${m.text}, 다시',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: m.ok ? EyChrome.choiceCorrect : const Color(0xFFFBE9E7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: col, width: 1.6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                m.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 18,
                color: col,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: elemMathText(
                  m.text,
                  style: TextStyle(
                    color: EyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return widget.twoTapConfirm
        ? ElemTwoTapPop(active: true, child: chip)
        : chip;
  }

  /// 칠판 줄 번호. 걸음이 6개를 넘으면 ⑦ 뒤로 이어 쓰고, 20개를 넘으면 숫자로 쓴다.
  String _boardMark(int i) {
    const marks = '①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳';
    return i < marks.length ? marks[i] : '${i + 1}.';
  }

  Widget _left() {
    return EyPaperCard(
      key: const ValueKey('elem-twopass-board'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: LayoutBuilder(
        builder: (context, c) {
          final compact = c.maxHeight < 330;
          final fig = _figure;
          final boardLines = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _board.length; i++)
                // 조립제법 표는 가장 최근 것만 보여 준다(앞 단계 표는 그 안에 쌓여 있다).
                if (!(_board[i].startsWith(kElemSyntheticBoardPrefix) &&
                    _board
                        .skip(i + 1)
                        .any((b) => b.startsWith(kElemSyntheticBoardPrefix))))
                Container(
                  key: ValueKey('elem-twopass-line-$i'),
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: i == _board.length - 1
                        ? EyChrome.choiceCorrect.withValues(alpha: 0.35)
                        : EyChrome.keyFill,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: EyChrome.keyBorder),
                  ),
                  child: _board[i].startsWith(kElemSyntheticBoardPrefix)
                      ? ElemSyntheticBoardTable(
                          spec: _board[i],
                          mark: _boardMark(i),
                          compact: compact,
                        )
                      : elemMathText(
                    '${_boardMark(i)} ${_board[i]}',
                    style: TextStyle(
                      color: EyChrome.ink,
                      fontSize: compact ? 13 : 18,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                ),
            ],
          );
          final statement = Container(
            key: const ValueKey('elem-twopass-problem'),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: EyChrome.line),
            ),
            child: elemMathText(
              (_g.workedExample?.prompt ?? widget.problem.prompt).trim(),
              style: TextStyle(
                color: EyChrome.ink,
                fontSize: compact ? 13 : 17,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          );
          final figBox = fig == null
              ? const SizedBox.shrink()
              : Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: EyChrome.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ElemFigureView(
                        fig,
                        key: const ValueKey('elem-twopass-figure'),
                      ),
                    ),
                  ),
                );
          final wide = c.maxWidth > c.maxHeight * 1.25;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [ElemPaneLabel(_stageLabel)]),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: compact ? 92 : 150),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: ElemPaneLabel('문제'),
                      ),
                      const SizedBox(height: 3),
                      statement,
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: fig == null
                    ? SingleChildScrollView(child: boardLines)
                    : wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 11, child: figBox),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 9,
                            child: SingleChildScrollView(
                              reverse: true,
                              child: boardLines,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 6, child: figBox),
                          const SizedBox(height: 6),
                          Expanded(
                            flex: 3,
                            child: SingleChildScrollView(
                              reverse: true,
                              child: boardLines,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _brief() {
    Widget row(String n, String head, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: EyChrome.seal,
              shape: BoxShape.circle,
            ),
            child: Text(
              n,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  head,
                  style: const TextStyle(
                    color: EyChrome.inkSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                elemMathText(
                  body,
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      key: const ValueKey('elem-twopass-brief'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(
        color: EyChrome.teacherBubble,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EyChrome.keyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          elemMathText(
            '유형: ${_g.kind}',
            style: const TextStyle(
              color: EyChrome.seal,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          row('1', '무엇을 묻나요?', _g.asked),
          row('2', '어떤 값이 중요한가요?', _g.data),
          row('3', '첫 걸음은?', _g.firstMove),
        ],
      ),
    );
  }

  Widget _chat() {
    return LayoutBuilder(
      builder: (context, c) {
        // 폰(낮은 칸)에서는 말풍선 글자를 조금 줄여 질문 · 보기가 한 화면에 들어오게 한다.
        final small = c.maxHeight < 260;
        final scaler = MediaQuery.textScalerOf(context);
        final list = ListView(
          controller: _scroll,
          reverse: true,
          padding: EdgeInsets.zero,
          children: [
            for (
              var i = _msgs.length - 1;
              i >= (_showHistory ? 0 : _currentMessageStart);
              i--
            )
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _msgs[i].kind == _MsgKind.pick
                    ? KeyedSubtree(
                        key: ValueKey('elem-twopass-msg-$i'),
                        child: _pickChip(_msgs[i]),
                      )
                    : ElemChatMessage(
                        key: ValueKey('elem-twopass-msg-$i'),
                        student: _msgs[i].kind == _MsgKind.student,
                        child: ElemBubble(
                          student: _msgs[i].kind == _MsgKind.student,
                          text: _msgs[i].text,
                          maxWidth: c.maxWidth,
                        ),
                      ),
              ),
          ],
        );
        if (!small) return list;
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scaler.scale(1) * 0.82)),
          child: list,
        );
      },
    );
  }

  Widget _actions() {
    if (_phase < 0 && widget.explainFirst && _exShown > 0) {
      final label = _exDone
          ? '이번엔 같이 풀어 볼까요?'
          : (_exShown < _g.steps.length ? '다음 설명' : '정리 듣기');
      return Row(
        children: [
          TextButton(
            key: const ValueKey('elem-twopass-skip'),
            onPressed: widget.onDone,
            child: const FittedBox(fit: BoxFit.scaleDown, child: Text('바로 풀기')),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: ValueKey(
                  _exDone ? 'elem-twopass-start' : 'elem-twopass-explain-next',
                ),
                style: elemFilled(),
                onPressed: _exDone ? _startPass2 : _explainNext,
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
              ),
            ),
          ),
        ],
      );
    }
    if (_phase < 0) {
      return Row(
        children: [
          TextButton(
            key: const ValueKey('elem-twopass-skip'),
            onPressed: widget.onDone,
            child: const FittedBox(fit: BoxFit.scaleDown, child: Text('바로 풀기')),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: ValueKey(
                  widget.explainFirst
                      ? 'elem-twopass-explain'
                      : 'elem-twopass-start',
                ),
                style: elemFilled(),
                onPressed: widget.explainFirst ? _explainNext : _startPass2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(widget.explainFirst ? '호롱이 풀이 듣기' : '같이 풀어 볼까요?'),
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (_phase >= _g.steps.length) {
      return Row(
        children: [
          const Spacer(),
          FilledButton(
            key: ValueKey(
              _closingShown < _closing.length
                  ? 'elem-twopass-recap-next'
                  : 'elem-twopass-go',
            ),
            style: elemFilled(),
            onPressed: _closingShown < _closing.length
                ? _nextClosing
                : widget.onDone,
            child: Text(_closingShown < _closing.length ? '다음 정리' : '문제 풀러 가기'),
          ),
        ],
      );
    }
    final st = _g.steps[_phase];
    if (_resolved) {
      return Row(
        children: [
          const Spacer(),
          FilledButton(
            key: const ValueKey('elem-twopass-next'),
            style: elemFilled(),
            onPressed: _next,
            child: Text(_phase == _g.steps.length - 1 ? '마지막 정리' : '다음 질문'),
          ),
        ],
      );
    }
    final wrap = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < st.choices.length; i++)
          OutlinedButton(
            key: ValueKey('elem-twopass-choice-$i'),
            style: elemOutlined().copyWith(
              backgroundColor: widget.twoTapConfirm && tapArmed == i
                  ? const WidgetStatePropertyAll(kElemTwoTapArmedFill)
                  : null,
              side: widget.twoTapConfirm && tapArmed == i
                  ? WidgetStatePropertyAll(
                      BorderSide(color: EyChrome.ink, width: 3),
                    )
                  : null,
            ),
            // 말풍선 없는 흐름에서는 이미 틀린 보기를 ✗ 로 표시하고 다시 누를 수 없게 한다.
            onPressed: !widget.studentBubble && _wrongPicked.contains(i)
                ? null
                : () => _tapPick(i),
            child: !widget.studentBubble && _wrongPicked.contains(i)
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Color(0xFFC0392B),
                      ),
                      const SizedBox(width: 4),
                      elemMathText(
                        _lbl(st.choices, i),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  )
                : elemMathText(
                    _lbl(st.choices, i),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
          ),
      ],
    );
    if (!widget.twoTapConfirm) return wrap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        wrap,
        if (tapHintOn && tapArmed != null) const ElemTwoTapHint(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('elem-twopass'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 12, child: ElemTextScalePane.left(child: _left())),
        const SizedBox(width: 10),
        Expanded(
          flex: 9,
          child: ElemTextScalePane.right(
            child: EyPaperCard(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_phase < 0 || _currentMessageStart > 0)
                    Row(
                      children: [
                        if (_phase < 0)
                          Flexible(
                            child: TextButton(
                              key: const ValueKey('elem-twopass-guide-open'),
                              onPressed: _showGuide,
                              child: const Text('풀이 길잡이'),
                            ),
                          ),
                        if (_currentMessageStart > 0)
                          Flexible(
                            child: TextButton(
                              key: const ValueKey('elem-twopass-history'),
                              onPressed: () {
                                setState(() => _showHistory = !_showHistory);
                                _toEnd();
                              },
                              child: Text(_showHistory ? '현재 대화만' : '이전 대화 보기'),
                            ),
                          ),
                      ],
                    ),
                  Expanded(child: _chat()),
                  const SizedBox(height: 6),
                  _actions(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
