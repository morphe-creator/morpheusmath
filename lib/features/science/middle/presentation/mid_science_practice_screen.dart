/// 중등 과학 연습(내신 기출형 5지선다 6문항).
///
/// 넓은 화면: 왼쪽 = 유형 태그 · 발문 · 자료(표/그래프) — 그림(WebP)은 넣지 않아 풀이 단서가 없다.
///            오른쪽 = ①~⑤ 보기 · 채점 · 해설 · 「다음 문제」.
/// 한 번 고르면 채점(시험처럼 한 번에), 6문항 중 4문항 이상이면 통과.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_progress.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_data_card.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_flow.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_widgets.dart';

const _marks = ['①', '②', '③', '④', '⑤'];

class MidSciPracticeScreen extends ConsumerStatefulWidget {
  const MidSciPracticeScreen({super.key, required this.unit, required this.setIndex, this.initialProblem = 0, this.textScaleModel});

  final MidSciUnit unit;

  /// 0 = 연습 1, 1 = 연습 2.
  final int setIndex;
  final int initialProblem;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<MidSciPracticeScreen> createState() => _MidSciPracticeScreenState();
}

class _MidSciPracticeScreenState extends ConsumerState<MidSciPracticeScreen> {
  late int _i = widget.initialProblem.clamp(0, _set.problems.length - 1);
  int? _picked;
  int _correct = 0;
  bool _done = false;
  String? _reward;
  StudyTextScaleModel? _own;
  final _feedbackKey = GlobalKey();

  MidSciSet get _set => widget.unit.sets[widget.setIndex];
  MidSciProblem get _p => _set.problems[_i];
  int get _accent => widget.unit.accent;
  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _pick(int k) {
    if (_picked != null) return;
    setState(() {
      _picked = k;
      if (k == _p.answer) _correct++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _feedbackKey.currentContext;
      if (ctx != null && ctx.mounted) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 240), alignment: 1);
    });
  }

  Future<void> _next() async {
    if (_i + 1 < _set.problems.length) {
      setState(() {
        _i++;
        _picked = null;
      });
      return;
    }
    await ref.read(midSciProgressProvider).saveSet(widget.unit, widget.setIndex + 1, _correct);
    final reward = await midSciCheckUnitReward(ref, widget.unit);
    if (!mounted) return;
    setState(() {
      _done = true;
      _reward = reward;
    });
  }

  void _retry() => setState(() {
        _i = 0;
        _picked = null;
        _correct = 0;
        _done = false;
        _reward = null;
      });

  @override
  Widget build(BuildContext context) {
    final title = '${widget.unit.code} 연습 ${widget.setIndex + 1} · ${_set.title}';
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(widget.unit.schoolGrade),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              MidSciTopBar(
                title: title,
                accent: _accent,
                dots: _done ? null : (_i, _set.problems.length),
                progress: _done ? null : '${_i + 1} / ${_set.problems.length}',
                onReplay: _done ? null : () => MidSciSpeaker(ref).speak(_p.prompt),
              ),
              Expanded(child: _done ? _result() : _body()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result() {
    final pass = _correct >= kMidSciSetPass;
    return MidSciResultPanel(
      accent: _accent,
      headline: '${_set.problems.length}문항 중 $_correct문항 정답',
      detail: pass ? '통과! 다음 칸으로 가 볼까요?' : '4문항 이상 맞히면 통과예요. 해설을 떠올리며 한 번 더!',
      mood: pass ? MidSciMood.cheer : MidSciMood.oops,
      reward: _reward,
      actions: [
        MidSciButton(key: const ValueKey('mid-sci-practice-retry'), label: '다시 풀기', accent: _accent, filled: false, onTap: _retry),
        MidSciButton(
          key: const ValueKey('mid-sci-practice-close'),
          label: '단원 지도로',
          accent: _accent,
          onTap: () => Navigator.of(context).maybePop(true),
        ),
      ],
    );
  }

  Widget _body() {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 640;
      final left = StudyTextPane.left(child: _questionPane());
      final right = StudyTextPane.right(child: _choicePane());
      if (wide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(flex: 50, child: left), Expanded(flex: 50, child: right)],
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(children: [
          StudyTextPane.left(child: _questionContent()),
          StudyTextPane.right(child: _choiceContent()),
        ]),
      );
    });
  }

  Widget _questionPane() => SingleChildScrollView(child: _questionContent());

  Widget _questionContent() {
    final p = _p;
    return Padding(
      key: ValueKey('mid-sci-q-${p.id}'),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: MidSciChip(key: const ValueKey('mid-sci-kind'), text: p.kind.label, accent: _accent, icon: Icons.label_rounded),
          ),
          const SizedBox(height: 8),
          Text(
            '${_i + 1}. ${p.prompt}',
            key: const ValueKey('mid-sci-prompt'),
            style: const TextStyle(color: StudyColors.ink, fontSize: 18, fontWeight: FontWeight.w800, height: 1.45),
          ),
          if (p.table != null || p.graph != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: StudyColors.line, width: 1.2),
              ),
              child: Column(children: [
                if (p.table != null) MidSciTableCard(table: p.table!, accent: _accent),
                if (p.table != null && p.graph != null) const SizedBox(height: 8),
                if (p.graph != null) MidSciGraphCard(graph: p.graph!, accent: _accent),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _choicePane() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: SingleChildScrollView(child: _choiceContent(withNext: false))),
        if (_picked != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 16, 10),
            child: _nextButton(),
          ),
      ],
    );
  }

  Widget _nextButton() => MidSciButton(
        key: const ValueKey('mid-sci-practice-next'),
        label: _i + 1 < _set.problems.length ? '다음 문제' : '결과 보기',
        icon: Icons.arrow_forward_rounded,
        accent: _accent,
        onTap: _next,
      );

  Widget _choiceContent({bool withNext = true}) {
    final p = _p;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var k = 0; k < p.choices.length; k++) ...[
            if (k > 0) const SizedBox(height: 6),
            _ChoiceTile(
              key: ValueKey('mid-sci-choice-$k'),
              mark: _marks[k],
              text: p.choices[k],
              accent: _accent,
              state: _picked == null
                  ? _ChoiceState.idle
                  : k == p.answer
                      ? _ChoiceState.correct
                      : k == _picked
                          ? _ChoiceState.wrong
                          : _ChoiceState.dim,
              onTap: _picked == null ? () => _pick(k) : null,
            ),
          ],
          if (_picked != null) ...[
            const SizedBox(height: 10),
            Container(
              key: _feedbackKey,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _picked == p.answer ? MidSciColors.goodTint : MidSciColors.badTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _picked == p.answer ? '정답이에요!' : '정답은 ${_marks[p.answer]} ${p.correctText}',
                    key: const ValueKey('mid-sci-verdict'),
                    style: TextStyle(
                      color: _picked == p.answer ? MidSciColors.good : MidSciColors.bad,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(p.explain, style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w600, height: 1.45)),
                ],
              ),
            ),
            if (withNext) ...[const SizedBox(height: 10), _nextButton()],
          ],
        ],
      ),
    );
  }
}

enum _ChoiceState { idle, correct, wrong, dim }

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({super.key, required this.mark, required this.text, required this.accent, required this.state, this.onTap});

  final String mark;
  final String text;
  final int accent;
  final _ChoiceState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border) = switch (state) {
      _ChoiceState.idle => (Colors.white, MidSciColors.soft(accent)),
      _ChoiceState.correct => (MidSciColors.goodTint, MidSciColors.good),
      _ChoiceState.wrong => (MidSciColors.badTint, MidSciColors.bad),
      _ChoiceState.dim => (Colors.white, StudyColors.line),
    };
    final icon = switch (state) {
      _ChoiceState.correct => Icons.check_circle_rounded,
      _ChoiceState.wrong => Icons.cancel_rounded,
      _ => null,
    };
    return Semantics(
      button: true,
      label: '$mark $text',
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: 1.5)),
            child: Row(
              children: [
                Text(mark, style: const TextStyle(color: StudyColors.ink, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: state == _ChoiceState.dim ? StudyColors.inkSoft : StudyColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
                if (icon != null) Icon(icon, size: 22, color: state == _ChoiceState.correct ? MidSciColors.good : MidSciColors.bad),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
