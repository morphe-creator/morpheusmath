/// 초등 사회 개념 5단계 화면 (국어 비문학형 공용 템플릿).
///
/// 왼쪽: 「생활 이야기」(일상 장면 먼저) + 그림(WebP/폴백) + 자료 카드(표·연표).
/// 오른쪽: 핵심 질문 → 핵심 개념 → 쉬운 예시 + 이전/다음 단추.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';

class ElemSocialConceptScreen extends ConsumerStatefulWidget {
  const ElemSocialConceptScreen({super.key, required this.unit, this.initialStep = 0, this.onFinished});

  final ElemSocialUnit unit;
  final int initialStep;

  /// 마지막 단계에서 「개념 끝!」을 누르면 부른다(없으면 화면을 닫는다).
  final VoidCallback? onFinished;

  @override
  ConsumerState<ElemSocialConceptScreen> createState() => _ElemSocialConceptScreenState();
}

class _ElemSocialConceptScreenState extends ConsumerState<ElemSocialConceptScreen> with ElemSocSpeech {
  late int _i = widget.initialStep.clamp(0, widget.unit.steps.length - 1);
  final _left = ScrollController();
  final _right = ScrollController();

  ElemSocialStep get _step => widget.unit.steps[_i];

  @override
  void initState() {
    super.initState();
    sayAfterFrame(_step.spokenText);
  }

  @override
  void dispose() {
    _left.dispose();
    _right.dispose();
    disposeSpeech();
    super.dispose();
  }

  void _go(int next) {
    stopSpeech();
    setState(() => _i = next);
    for (final c in [_left, _right]) {
      if (c.hasClients) c.jumpTo(0);
    }
    sayAfterFrame(_step.spokenText);
  }

  void _finish() {
    stopSpeech();
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    final u = widget.unit;
    final s = _step;
    final last = _i == u.steps.length - 1;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(u.grade),
      title: '${u.number}단원 개념 ${_i + 1}/${u.steps.length}',
      subtitle: s.title,
      accent: Color(u.accent),
      onReplay: () => unawaited(say(s.spokenText, force: true)),
      header: _Dots(count: u.steps.length, index: _i, accent: u.accent),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: StudySplit(
          left: StudyTextPane.left(
            child: StudyScrollPane(
              controller: _left,
              child: Column(
                key: ValueKey('elem-soc-concept-left-${s.id}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElemSocTag(text: '생활 이야기', accent: u.accent, icon: Icons.menu_book_rounded),
                  const SizedBox(height: 8),
                  ElemSocPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [for (final line in s.story) Padding(padding: const EdgeInsets.only(bottom: 4), child: ElemSocBody(line))],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElemSocPicture(art: s.art),
                  if (s.data != null) ...[
                    const SizedBox(height: 10),
                    ElemSocDataCard(data: s.data!, accent: u.accent),
                  ],
                ],
              ),
            ),
          ),
          right: StudyTextPane.right(
            child: StudyScrollPane(
              controller: _right,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElemSocPanel(
                    key: const ValueKey('elem-soc-concept-question'),
                    color: ElemSocColors.tint(u.accent),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ElemSocTag(text: '핵심 질문', accent: u.accent, icon: Icons.help_rounded),
                        const SizedBox(height: 6),
                        ElemSocBody(s.question, bold: true, size: 19),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElemSocPanel(
                    key: const ValueKey('elem-soc-concept-point'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ElemSocTag(text: '핵심 개념', accent: u.accent, icon: Icons.star_rounded),
                        const SizedBox(height: 6),
                        ElemSocBody(s.point),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElemSocPanel(
                    key: const ValueKey('elem-soc-concept-example'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ElemSocTag(text: '쉬운 예시', accent: u.accent, icon: Icons.emoji_objects_rounded),
                        const SizedBox(height: 6),
                        ElemSocBody(s.example),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElemSocButton(
                          key: const ValueKey('elem-soc-concept-prev'),
                          label: '이전',
                          leading: '◀',
                          filled: false,
                          accent: u.accent,
                          onTap: _i == 0 ? null : () => _go(_i - 1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: last
                            ? ElemSocButton(
                                key: const ValueKey('elem-soc-concept-done'),
                                label: '개념 끝!',
                                leading: '✓',
                                accent: u.accent,
                                onTap: _finish,
                              )
                            : ElemSocButton(
                                key: const ValueKey('elem-soc-concept-next'),
                                label: '다음',
                                leading: '▶',
                                accent: u.accent,
                                onTap: () => _go(_i + 1),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.accent});

  final int count;
  final int index;
  final int accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              key: ValueKey('elem-soc-step-dot-$i'),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == index ? 22 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: i <= index ? ElemSocColors.fill(accent) : StudyColors.line,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
        ],
      ),
    );
  }
}
