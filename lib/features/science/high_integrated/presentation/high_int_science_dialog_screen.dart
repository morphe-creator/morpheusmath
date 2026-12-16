/// 고등 통합과학 개념 학습 — 호롱이 대화형 화면 (초등 사회 UX v2와 같은 틀).
///
/// ┌──────── 얇은 위 막대(50px): 뒤로 · 단원 코드 · 단원명 · 진행 점 + n/N · 다시 듣기 · ⚙️ ────────┐
/// │ 왼쪽 46% : 실제 WebP 그림 1장(16:9, 탭하면 크게)  │ 오른쪽 54% : 호롱이 + 말풍선(1~3문장)          │
/// │            + 한 줄 캡션 칩(그림 속 글자 없음)      │   일상 장면·실험 → 질문 → 학생이 고름 → 맞춤 반응 │
/// │                                                   │   원리·공식 카드는 장면을 본 뒤(3번째 스텝부터) │
/// └────────────────────────────────────────────────────────────────────────────────────────────────┘
/// - talk: 어떤 답이든 맞춤 반응 후 「다음으로」. check: 틀린 단추는 잠기고 도움말 → 정답을 고를 때까지.
/// - finale: 「연습 문제」 · 「인터랙션」 · 「단원 지도로」.
/// - 폭 560 미만이면 위(그림) 4 : 아래(대화) 6으로 쌓는다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

enum HighIntSciDialogExit { done, practice, game }

class HighIntSciDialogScreen extends ConsumerStatefulWidget {
  const HighIntSciDialogScreen({super.key, required this.unit, this.initialStep = 0, this.onFinished, this.textScaleModel});

  final HighIntSciUnit unit;
  final int initialStep;
  final ValueChanged<HighIntSciDialogExit>? onFinished;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<HighIntSciDialogScreen> createState() => _HighIntSciDialogScreenState();
}

class _HighIntSciDialogScreenState extends ConsumerState<HighIntSciDialogScreen> {
  late int _i = widget.initialStep.clamp(0, widget.unit.steps.length - 1);
  StudyTextScaleModel? _own;
  int? _picked;
  final Set<int> _wrong = {};
  final Map<int, int> _resolved = {};
  bool _marked = false;

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());
  List<HighIntSciStep> get _steps => widget.unit.steps;
  HighIntSciStep get _step => _steps[_i];
  int get _accent => widget.unit.accent;
  bool get _solved => _step.kind == HighIntSciStepKind.finale || _step.replies.isEmpty || _resolved.containsKey(_i);

  String get _bubble {
    final p = _picked ?? _resolved[_i];
    return p != null ? _step.replies[p].reaction : _step.lines.join('\n');
  }

  HighIntSciMood get _mood {
    final p = _picked ?? _resolved[_i];
    return p != null ? _step.replies[p].mood : _step.mood;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HighIntSciSpeaker(ref).auto(_bubble);
      _maybeMark();
    });
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _maybeMark() {
    if (_marked || _step.kind != HighIntSciStepKind.finale) return;
    _marked = true;
    ref.read(highIntSciProgressProvider).markConcept(widget.unit);
  }

  void _go(int next) {
    setState(() {
      _i = next.clamp(0, _steps.length - 1);
      _picked = null;
      _wrong.clear();
    });
    HighIntSciSpeaker(ref).auto(_bubble);
    _maybeMark();
  }

  void _reply(int k) {
    final r = _step.replies[k];
    setState(() {
      _picked = k;
      if (_step.kind == HighIntSciStepKind.check && r.correct == false) {
        _wrong.add(k);
      } else {
        _resolved[_i] = k;
      }
    });
    HighIntSciSpeaker(ref).auto(_bubble);
  }

  void _exit(HighIntSciDialogExit e) {
    if (widget.onFinished != null) {
      widget.onFinished!(e);
    } else {
      Navigator.of(context).maybePop(e);
    }
  }

  void _zoom() {
    final art = widget.unit.arts[_step.art];
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        backgroundColor: Colors.black,
        child: GestureDetector(
          key: const ValueKey('high-is-zoom'),
          onTap: () => Navigator.of(ctx).pop(),
          child: InteractiveViewer(child: HighIntSciArt(path: art, accent: _accent, fit: BoxFit.contain, radius: 8)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(widget.unit.schoolGrade),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              HighIntSciTopBar(
                title: widget.unit.title,
                badge: widget.unit.code,
                accent: _accent,
                dots: (_i, _steps.length),
                progress: '${_i + 1} / ${_steps.length}',
                onReplay: () => HighIntSciSpeaker(ref).speak(_bubble),
                onBack: () => _i > 0 ? _go(_i - 1) : Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 560;
                    final left = StudyTextPane.left(child: _ArtPane(step: _step, unit: widget.unit, onZoom: _zoom));
                    final right = StudyTextPane.right(child: _talkPane());
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [Expanded(flex: 46, child: left), Expanded(flex: 54, child: right)],
                      );
                    }
                    return Column(children: [Expanded(flex: 4, child: left), Expanded(flex: 6, child: right)]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _talkPane() {
    final step = _step;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HighIntSciHorongAvatar(mood: _mood, size: 54, bounceKey: '$_i-$_picked'),
                      const SizedBox(width: 10),
                      Expanded(child: _Bubble(text: _bubble, accent: _accent, keyId: '$_i-$_picked')),
                    ],
                  ),
                  if (step.formula != null) ...[
                    const SizedBox(height: 10),
                    _FormulaCard(text: step.formula!, accent: _accent),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _actions(),
        ],
      ),
    );
  }

  Widget _actions() {
    final step = _step;
    if (step.kind == HighIntSciStepKind.finale) {
      return LayoutBuilder(builder: (context, c) {
        final buttons = [
          HighIntSciButton(
            key: const ValueKey('high-is-finale-practice'),
            label: '연습 문제',
            icon: Icons.edit_note_rounded,
            accent: _accent,
            onTap: () => _exit(HighIntSciDialogExit.practice),
          ),
          HighIntSciButton(
            key: const ValueKey('high-is-finale-game'),
            label: '인터랙션',
            icon: Icons.sports_esports_rounded,
            accent: _accent,
            filled: false,
            onTap: () => _exit(HighIntSciDialogExit.game),
          ),
          HighIntSciButton(
            key: const ValueKey('high-is-finale-done'),
            label: '단원 지도로',
            accent: _accent,
            filled: false,
            onTap: () => _exit(HighIntSciDialogExit.done),
          ),
        ];
        return _row(buttons, c.maxWidth >= 380);
      });
    }
    if (!_solved) {
      return LayoutBuilder(builder: (context, c) {
        final rowOk = c.maxWidth >= 300 * (step.replies.length / 2);
        final buttons = [
          for (var k = 0; k < step.replies.length; k++)
            HighIntSciButton(
              key: ValueKey('high-is-reply-$k'),
              label: step.replies[k].label,
              icon: _wrong.contains(k) ? Icons.close_rounded : null,
              accent: _accent,
              filled: false,
              fontSize: 15,
              onTap: _wrong.contains(k) ? null : () => _reply(k),
            ),
        ];
        return _row(buttons, rowOk);
      });
    }
    return Row(
      children: [
        Expanded(
          child: HighIntSciButton(
            key: const ValueKey('high-is-next'),
            label: '다음으로',
            icon: Icons.arrow_forward_rounded,
            accent: _accent,
            onTap: () => _go(_i + 1),
          ),
        ),
      ],
    );
  }

  Widget _row(List<Widget> buttons, bool asRow) {
    if (asRow) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var k = 0; k < buttons.length; k++) ...[
            if (k > 0) const SizedBox(width: 8),
            Expanded(child: buttons[k]),
          ],
        ],
      ).withIntrinsicHeight();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var k = 0; k < buttons.length; k++) ...[if (k > 0) const SizedBox(height: 6), buttons[k]],
      ],
    );
  }
}

extension on Row {
  Widget withIntrinsicHeight() => IntrinsicHeight(child: this);
}

class _ArtPane extends StatelessWidget {
  const _ArtPane({required this.step, required this.unit, required this.onZoom});

  final HighIntSciStep step;
  final HighIntSciUnit unit;
  final VoidCallback onZoom;

  @override
  Widget build(BuildContext context) {
    final path = unit.arts[step.art];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Semantics(
                  label: '${step.caption} 그림, 누르면 크게 보기',
                  button: true,
                  child: GestureDetector(
                    key: const ValueKey('high-is-art'),
                    onTap: onZoom,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: HighIntSciArt(key: ValueKey(path), path: path, accent: unit.accent),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          HighIntSciChip(key: const ValueKey('high-is-caption'), text: step.caption, accent: unit.accent, icon: Icons.photo_rounded),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.accent, required this.keyId});

  final String text;
  final int accent;
  final String keyId;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey('high-is-bubble-$keyId'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(18),
            topLeft: Radius.circular(4),
          ),
          border: Border.all(color: HighIntSciColors.soft(accent), width: 1.5),
        ),
        child: Text(text, style: const TextStyle(color: StudyColors.ink, fontSize: 17, fontWeight: FontWeight.w700, height: 1.45)),
      ),
    );
  }
}

class _FormulaCard extends StatelessWidget {
  const _FormulaCard({required this.text, required this.accent});

  final String text;
  final int accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('high-is-formula'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: HighIntSciColors.tint(accent),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HighIntSciColors.soft(accent)),
      ),
      child: Row(
        children: [
          const Text('📐', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w900, height: 1.35))),
        ],
      ),
    );
  }
}
