/// 대본 재생 템플릿: 왼쪽 칠판(그래프) + 오른쪽 메신저식 대화(위로 올라감).
///
/// 「다음」을 누를 때마다 대사가 하나씩 나오고, 그 대사의 「왼쪽:」 상태로 칠판이 바뀐다.
/// 선택지가 있는 질문은 맞힐 때까지 다음으로 못 넘어가고, 맞히면 afterLeft 로 칠판이 바뀐다.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import 'left_graph_panel.dart';
import 'math_script_model.dart';
import 'math_text.dart';

class MathScriptPlayer extends StatefulWidget {
  const MathScriptPlayer({
    super.key,
    required this.script,
    this.onFinished,
    this.stepInterval = const Duration(milliseconds: 2200),
  });

  final MathScript script;
  final VoidCallback? onFinished;

  /// 「재생」 자동 진행 간격.
  final Duration stepInterval;

  @override
  State<MathScriptPlayer> createState() => _MathScriptPlayerState();
}

class _MathScriptPlayerState extends State<MathScriptPlayer> {
  int page = 0;
  int shown = 0; // 이 쪽에서 보여 준 대사 수
  final picks = <String, List<int>>{}; // '쪽:대사' → 고른 보기들
  final scroll = ScrollController();
  Timer? timer;

  MathScript get script => widget.script;
  ScriptPage? get cur => script.pages.isEmpty ? null : script.pages[page];

  String _k(int p, int s) => '$p:$s';
  bool _solved(int p, int s) {
    final st = script.pages[p].steps[s];
    if (!st.hasChoices || st.answer == null) return true;
    return (picks[_k(p, s)] ?? const []).contains(st.answer);
  }

  bool get _gated {
    final c = cur;
    if (c == null || shown == 0) return false;
    return !_solved(page, shown - 1);
  }

  bool get _atEnd =>
      cur == null ||
      (page == script.pages.length - 1 && shown >= cur!.steps.length);

  LeftState get _left {
    final c = cur;
    if (c == null) return LeftState.empty;
    if (shown == 0) return c.initialLeft;
    final st = c.steps[shown - 1];
    if (st.afterLeft != null && st.hasChoices && _solved(page, shown - 1)) {
      return st.afterLeft!;
    }
    return st.left;
  }

  void _next() {
    final c = cur;
    if (c == null || _gated) return;
    setState(() {
      if (shown < c.steps.length) {
        shown++;
      } else if (page < script.pages.length - 1) {
        page++;
        shown = 0;
      }
    });
    _scrollDown();
    if (_atEnd) {
      _stop();
      widget.onFinished?.call();
    }
  }

  void _prev() {
    _stop();
    setState(() {
      if (shown > 0) {
        shown--;
      } else if (page > 0) {
        page--;
        shown = script.pages[page].steps.length;
      }
    });
  }

  void _restart() {
    _stop();
    setState(() {
      page = 0;
      shown = 0;
      picks.clear();
    });
  }

  void _togglePlay() {
    if (timer != null) return _stop();
    timer = Timer.periodic(widget.stepInterval, (_) {
      if (_atEnd || _gated) return _stop();
      _next();
    });
    setState(() {});
  }

  void _stop() {
    timer?.cancel();
    timer = null;
    if (mounted) setState(() {});
  }

  void _pick(int idx) {
    setState(() => picks.putIfAbsent(_k(page, shown - 1), () => []).add(idx));
    _scrollDown();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = cur;
    if (c == null) {
      return const Center(child: Text('보여 줄 대사가 없어요'));
    }
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 640;
      final left = LeftGraphPanel(state: _left);
      final right = _chat(c);
      return Column(
        children: [
          Expanded(
            child: wide
                ? Row(children: [
                    Expanded(flex: 5, child: Padding(padding: const EdgeInsets.all(8), child: left)),
                    Expanded(flex: 6, child: right),
                  ])
                : Column(children: [
                    SizedBox(
                      height: box.maxHeight * 0.4,
                      child: Padding(padding: const EdgeInsets.all(8), child: left),
                    ),
                    Expanded(child: right),
                  ]),
          ),
          _controls(c),
        ],
      );
    });
  }

  Widget _controls(ScriptPage c) {
    final more = shown < c.steps.length || page < script.pages.length - 1;
    final label = shown >= c.steps.length && page < script.pages.length - 1
        ? '다음 쪽'
        : '다음';
    return Material(
      color: const Color(0xFFF5EFE6),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('ms-restart'),
                tooltip: '처음부터',
                onPressed: _restart,
                icon: const Icon(Icons.replay_rounded),
              ),
              IconButton(
                key: const ValueKey('ms-prev'),
                tooltip: '이전',
                onPressed: (page == 0 && shown == 0) ? null : _prev,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '${page + 1}/${script.pages.length}쪽 · 대사 $shown/${c.steps.length}'
                  '${_gated ? ' · 보기를 골라 보세요' : ''}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                key: const ValueKey('ms-play'),
                tooltip: timer == null ? '자동 재생' : '멈춤',
                onPressed: (_atEnd || _gated) && timer == null ? null : _togglePlay,
                icon: Icon(timer == null ? Icons.play_arrow_rounded : Icons.pause_rounded),
              ),
              FilledButton(
                key: const ValueKey('ms-next'),
                onPressed: (!more || _gated) ? null : _next,
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chat(ScriptPage c) {
    final items = <Widget>[];
    if (page == 0 && (script.problem.isNotEmpty || script.bogi.isNotEmpty)) {
      items.add(ProblemCard(script: script));
    }
    if (c.title.isNotEmpty) {
      items.add(Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(c.title,
              key: ValueKey('ms-page-title-$page'),
              style: const TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w700)),
        ),
      ));
    }
    for (var i = 0; i < shown; i++) {
      final st = c.steps[i];
      items.add(_Bubble(step: st, key: ValueKey('ms-bubble-$page-$i')));
      if (st.hasChoices) {
        final ps = picks[_k(page, i)] ?? const <int>[];
        for (final p in ps) {
          items.add(_StudentBubble(text: st.choices[p].text));
          final r = st.choices[p].reaction;
          if (r != null) {
            items.add(_Bubble(
              step: ScriptStep(kind: StepKind.horong, text: r, left: st.left, line: st.line),
            ));
          }
        }
        if (i == shown - 1 && !_solved(page, i)) {
          items.add(_Choices(step: st, tried: ps, onPick: _pick));
        }
      }
    }
    return ListView(
      key: const ValueKey('ms-chat'),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      children: items,
    );
  }
}

class ProblemCard extends StatelessWidget {
  const ProblemCard({super.key, required this.script});
  final MathScript script;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey('ms-problem'),
      color: const Color(0xFFFFFBF0),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final l in script.problem)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: MathText(l, style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87)),
              ),
            if (script.bogi.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black38),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final b in script.bogi)
                      MathText(b, style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({super.key, required this.step});
  final ScriptStep step;

  @override
  Widget build(BuildContext context) {
    final isQ = step.kind == StepKind.question;
    final isCard = step.kind == StepKind.card;
    final bg = isCard
        ? const Color(0xFFE3F2FD)
        : isQ
            ? const Color(0xFFFFF8E1)
            : const Color(0xFFFFF3E0);
    final border = isCard
        ? const Color(0xFF90CAF9)
        : isQ
            ? const Color(0xFFFFB300)
            : const Color(0xFFFFCC80);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 36),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 이식할 때 앱의 호롱이 아바타로 바꿀 자리
          const CircleAvatar(
            radius: 15,
            backgroundColor: Color(0xFF8D6E63),
            child: Text('호', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(color: border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isCard)
                    const Text('조건 카드',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1565C0))),
                  MathText(step.text,
                      style: const TextStyle(fontSize: 15, height: 1.45, color: Colors.black87)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentBubble extends StatelessWidget {
  const _StudentBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFDCEDC8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: MathText(text, style: const TextStyle(fontSize: 15, color: Colors.black87)),
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.step, required this.tried, required this.onPick});
  final ScriptStep step;
  final List<int> tried;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    const nums = '①②③④⑤';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 36),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < step.choices.length; i++)
            OutlinedButton(
              key: ValueKey('ms-choice-$i'),
              onPressed: tried.contains(i) ? null : () => onPick(i),
              child: MathText('${nums[i]} ${step.choices[i].text}',
                  style: const TextStyle(fontSize: 14, color: Colors.black87)),
            ),
        ],
      ),
    );
  }
}
