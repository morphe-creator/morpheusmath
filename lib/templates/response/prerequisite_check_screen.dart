import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart'
    show EyPaperCard;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart'
    show kElemTwoTapArmedFill;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

enum _K { horong, pick }

class _M {
  const _M(this.k, this.text, {this.ok = false});
  final _K k;
  final String text;
  final bool ok;
}

/// A question and its topic are provided by each course; the template owns only presentation and pacing.
class PrerequisiteQuestion {
  const PrerequisiteQuestion({
    required this.statement,
    required this.isTrue,
    required this.explain,
    required this.topicId,
  });
  final String statement, explain, topicId;
  final bool isTrue;
}

class PrerequisiteTopic {
  const PrerequisiteTopic({
    required this.id,
    required this.label,
    required this.review,
    this.linkLabel,
    this.onOpen,
  });
  final String id, label;
  final List<String> review;
  final String? linkLabel;
  final void Function(BuildContext)? onOpen;
}

enum _Phase { intro, question, feedback, result, review, done }

class PrerequisiteCheckScreen extends StatefulWidget {
  const PrerequisiteCheckScreen({
    super.key,
    this.screenKey,
    required this.title,
    required this.intro,
    required this.questions,
    required this.topics,
    required this.passMark,
    required this.onStart,
    this.onResult,
    this.reopen = false,
  }) : assert(questions.length > 0),
       assert(passMark > 0 && passMark <= questions.length);

  final Key? screenKey;
  final String title, intro;
  final List<PrerequisiteQuestion> questions;
  final List<PrerequisiteTopic> topics;
  final int passMark;
  final VoidCallback onStart;
  final void Function(String)? onResult;
  final bool reopen;

  @override
  State<PrerequisiteCheckScreen> createState() =>
      _PrerequisiteCheckScreenState();
}

class _PrerequisiteCheckScreenState extends State<PrerequisiteCheckScreen> {
  final _msgs = <_M>[];
  final _right = <bool>[];
  var _phase = _Phase.intro;
  var _wentLink = false, _reviewIndex = 0;
  bool? _armed;
  int get _i => _right.length;
  int get _score => _right.where((e) => e).length;
  bool get _done => _phase == _Phase.done;
  bool get _passed => _score >= widget.passMark;

  List<PrerequisiteTopic> get _missed {
    final ids = <String>{
      for (var i = 0; i < _right.length; i++)
        if (!_right[i]) widget.questions[i].topicId,
    };
    return widget.topics.where((topic) => ids.contains(topic.id)).toList();
  }

  List<String> get _reviewLines => [
    for (final topic in _missed) ...topic.review,
  ];

  @override
  void initState() {
    super.initState();
    _say(widget.intro);
  }

  void _say(String text) => _msgs.add(_M(_K.horong, text));

  void _showQuestion() {
    _phase = _Phase.question;
    _armed = null;
    _say(
      '${widget.questions.length > 1 ? '${_i + 1}번. ' : ''}${widget.questions[_i].statement}',
    );
  }

  void _answer(bool o) {
    if (_phase != _Phase.question) return;
    if (_armed != o) {
      setState(() => _armed = o);
      return;
    }
    final it = widget.questions[_i];
    final ok = o == it.isTrue;
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    setState(() {
      _msgs.add(_M(_K.pick, o ? 'O' : 'X', ok: ok));
      _say(
        '${ok ? '맞아요! ' : '아쉬워요. 답은 ${it.isTrue ? 'O' : 'X'}예요. '}${it.explain}',
      );
      _right.add(ok);
      _phase = _Phase.feedback;
      _armed = null;
    });
    if (_i == widget.questions.length) {
      widget.onResult?.call(
        '${_passed ? 'pass' : 'review'}:$_score/${widget.questions.length}',
      );
    }
  }

  void _next() {
    setState(() {
      switch (_phase) {
        case _Phase.intro:
          _showQuestion();
        case _Phase.feedback:
          if (_i < widget.questions.length) {
            _showQuestion();
          } else {
            final n = widget.questions.length;
            _say(
              _passed
                  ? '준비 완료! ${n}개 가운데 ${_score}개 맞혔어요. 바로 시작해요.'
                  : '${n}개 가운데 ${_score}개 맞혔어요. 틀린 개념만 짧게 다시 볼게요.',
            );
            _phase = _passed || _reviewLines.isEmpty
                ? _Phase.done
                : _Phase.result;
          }
        case _Phase.result:
        case _Phase.review:
          final lines = _reviewLines;
          _say(lines[_reviewIndex++]);
          _phase = _reviewIndex >= lines.length ? _Phase.done : _Phase.review;
        case _Phase.question:
        case _Phase.done:
          break;
      }
    });
  }

  void _skip() {
    if (!widget.reopen && _i < widget.questions.length)
      widget.onResult?.call('skip');
    widget.onStart();
  }

  Widget _pickChip(_M m) {
    final col = m.ok ? const Color(0xFF2E7D4F) : const Color(0xFFC0392B);
    return Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        label: '고른 답 ${m.text}, ${m.ok ? '맞음' : '틀림'}',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
              Text(
                m.text,
                style: TextStyle(
                  color: col,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chat() => LayoutBuilder(
    builder: (context, c) => ListView(
      reverse: true,
      padding: EdgeInsets.zero,
      children: [
        for (var i = _msgs.length - 1; i >= 0; i--)
          Padding(
            key: ValueKey('prereq-msg-$i'),
            padding: const EdgeInsets.only(bottom: 8),
            child: _chatLine(i, c.maxWidth),
          ),
      ],
    ),
  );

  Widget _chatLine(int i, double width) {
    final message = _msgs[i];
    if (message.k == _K.pick) return _pickChip(message);
    final bubble = ElemBubble(
      student: false,
      text: message.text,
      maxWidth: width,
    );
    // Appending a line must never replay the animation of prior lines.
    return i == _msgs.length - 1 ? ElemChatMessage(child: bubble) : bubble;
  }

  Widget _dots() {
    final n = widget.questions.length;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < n; i++)
          Container(
            key: ValueKey('prereq-dot-$i'),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _i
                  ? (_right[i]
                        ? const Color(0xFF2E7D4F)
                        : const Color(0xFFC0392B))
                  : (i == _i && _phase == _Phase.question
                        ? EyChrome.seal
                        : Colors.white),
              border: Border.all(
                color: i == _i && !_done ? EyChrome.seal : EyChrome.line,
                width: 1.6,
              ),
            ),
          ),
      ],
    );
  }

  Widget _left() => EyPaperCard(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
    child: LayoutBuilder(
      builder: (context, c) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(children: [ElemPaneLabel('연관 개념 확인')]),
              const SizedBox(height: 8),
              _dots(),
              const SizedBox(height: 4),
              Text(
                _i == widget.questions.length
                    ? '$_score / ${widget.questions.length} 맞힘'
                    : '${_i + 1} / ${widget.questions.length}',
                style: const TextStyle(
                  color: EyChrome.inkSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final cc in widget.topics) _conceptRow(cc),
            ],
          ),
        );
      },
    ),
  );

  Widget _conceptRow(PrerequisiteTopic cc) {
    final idx = [
      for (var i = 0; i < _right.length; i++)
        if (widget.questions[i].topicId == cc.id) i,
    ];
    final state = idx.isEmpty ? null : idx.every((i) => _right[i]);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: state == null
            ? Colors.white
            : (state ? EyChrome.choiceCorrect : const Color(0xFFFBE9E7)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EyChrome.line),
      ),
      child: Row(
        children: [
          Icon(
            state == null
                ? Icons.circle_outlined
                : (state ? Icons.check_circle_rounded : Icons.replay_rounded),
            size: 18,
            color: state == null
                ? EyChrome.inkSoft
                : (state ? const Color(0xFF2E7D4F) : const Color(0xFFC0392B)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              cc.label,
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions() {
    final startLabel = widget.reopen
        ? '단원 지도로'
        : (_done && !_passed && !_wentLink ? '그냥 시작' : '단원 시작');
    if (!_done) {
      return Row(
        children: [
          TextButton(
            key: const ValueKey('prereq-skip'),
            onPressed: _skip,
            child: const FittedBox(fit: BoxFit.scaleDown, child: Text('건너뛰기')),
          ),
          const Spacer(),
          if (_phase == _Phase.question && _armed != null)
            const Flexible(
              child: Text('같은 답을 한 번 더 눌러요.', textAlign: TextAlign.end),
            ),
          if (_phase == _Phase.question)
            MidSciOxButton(
              armed: _armed == true,
              key: const ValueKey('prereq-o'),
              o: true,
              onTap: () => _answer(true),
            ),
          if (_phase == _Phase.question) const SizedBox(width: 14),
          if (_phase == _Phase.question)
            MidSciOxButton(
              armed: _armed == false,
              key: const ValueKey('prereq-x'),
              o: false,
              onTap: () => _answer(false),
            ),
          if (_phase != _Phase.question)
            FilledButton(
              key: const ValueKey('prereq-next'),
              onPressed: _next,
              style: elemFilled(),
              child: Text(switch (_phase) {
                _Phase.intro => '다음',
                _Phase.feedback =>
                  _i == widget.questions.length ? '결과 보기' : '다음 문제',
                _Phase.result || _Phase.review => '다음 복습',
                _ => '다음',
              }),
            ),
        ],
      );
    }
    final links = [
      for (final c in _missed)
        if (c.onOpen != null && c.linkLabel != null) c,
    ];
    final seen = <String>{};
    final uniq = [
      for (final c in links)
        if (seen.add(c.linkLabel!)) c,
    ];
    final passed = _passed;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (!passed)
          for (var i = 0; i < uniq.length; i++)
            FilledButton(
              key: ValueKey('prereq-link-$i'),
              style: elemFilled(),
              onPressed: () {
                setState(() => _wentLink = true);
                uniq[i].onOpen!(context);
              },
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(uniq[i].linkLabel!),
              ),
            ),
        if (passed || uniq.isEmpty || _wentLink)
          FilledButton(
            key: const ValueKey('prereq-start'),
            style: elemFilled(),
            onPressed: widget.onStart,
            child: Text(startLabel),
          )
        else
          OutlinedButton(
            key: const ValueKey('prereq-start'),
            style: elemOutlined(),
            onPressed: widget.onStart,
            child: Text(startLabel),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      key: widget.screenKey,
      title: '${widget.title} · 연관 개념 확인',
      right: '호롱이와 O/X',
      showRightScale: false,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 8, child: ElemTextScalePane.left(child: _left())),
          const SizedBox(width: 10),
          Expanded(
            flex: 13,
            child: ElemTextScalePane.right(
              child: EyPaperCard(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _chat()),
                    const SizedBox(height: 6),
                    _actions(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 크게 누르는 O / X 단추(누르면 살짝 작아졌다 돌아온다. 애니메이션 줄이기면 바로).
class MidSciOxButton extends StatefulWidget {
  const MidSciOxButton({
    super.key,
    required this.o,
    required this.onTap,
    this.armed = false,
  });
  final bool o;

  /// 두 번 터치 방식에서 첫 터치로 강조된 상태(굵은 테두리 · 커짐 · 바탕색).
  final bool armed;
  final VoidCallback onTap;

  @override
  State<MidSciOxButton> createState() => MidSciOxButtonState();
}

class MidSciOxButtonState extends State<MidSciOxButton> {
  var _down = false;

  @override
  Widget build(BuildContext context) {
    final col = widget.o ? const Color(0xFF2F6FDE) : const Color(0xFFD9262B);
    final off = ElemPageMotion.off(context);
    return Semantics(
      button: true,
      label: widget.o ? 'O, 맞아요' : 'X, 아니에요',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .86 : (widget.armed ? 1.12 : 1),
          duration: off ? Duration.zero : const Duration(milliseconds: 110),
          child: Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.armed ? kElemTwoTapArmedFill : Colors.white,
              border: Border.all(color: col, width: widget.armed ? 5 : 3),
              boxShadow: _down || off
                  ? null
                  : [
                      BoxShadow(
                        color: col.withValues(alpha: .25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.o ? 'O' : 'X',
                style: TextStyle(
                  color: col,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
