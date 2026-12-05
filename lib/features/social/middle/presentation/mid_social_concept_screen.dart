/// 중등 사회 개념 학습 — 호롱이 대화형 화면.
///
/// ┌ 위 막대: 뒤로 · 「n단원 개념 k/5」 · 개념 이름 · 진행 점 · 다시 듣기 · ⚙️ ┐
/// │ 왼쪽: 깨끗한 장면 WebP 1장(개념마다 고정) + 이름 칩 + 개념 지도(5단계) │
/// │ 오른쪽: 호롱이 + 말풍선(짧게) → 학생이 단추로 반응·답하기                │
/// └──────────────────────────────────────────────────────────────────────────┘
/// 개념 하나는 짧은 대화 4~6마디로 진행한다.
///   ① 생각 열기(생활 이야기 + 핵심 질문) → ② 호롱이 문답(3지, 틀리면 잠기고 도움말)
///   → ③ 개념 풀이(1~3마디, 한 마디 2문장 안팎) → ④ 예시(+ 자료 카드) → 다음 개념.
/// 마지막에 「정리」 마디에서 5개념을 돌아보고 「개념 끝!」.
library;

import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal_chain_card.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal_motion_view.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal_specs.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_art.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_speech.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_lesson_picker.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';

enum MidSocBeatKind { open, check, explain, example, finale }

/// 대화 한 마디.
class MidSocBeat {
  const MidSocBeat({required this.kind, required this.step, required this.text, this.reply, this.part, this.parts});

  final MidSocBeatKind kind;

  /// 몇 번째 개념(0부터). 정리 마디는 마지막 개념 번호.
  final int step;
  final String text;

  /// 다음으로 넘어가는 반응 단추 글.
  final String? reply;

  /// 개념 풀이 몇 번째/몇 마디.
  final int? part;
  final int? parts;
}

/// 문장 단위로 나눈 뒤 2문장 안팎(최대 [maxLen]자)씩 묶는다.
List<String> midSocChunks(String text, {int maxLen = 95}) {
  final sentences = text
      .split(RegExp(r'(?<=[.!?])\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final out = <String>[];
  var cur = '';
  for (final s in sentences) {
    if (cur.isEmpty) {
      cur = s;
    } else if (cur.length + s.length + 1 <= maxLen) {
      cur = '$cur $s';
    } else {
      out.add(cur);
      cur = s;
    }
  }
  if (cur.isNotEmpty) out.add(cur);
  return out;
}

/// 단원 하나의 대화 마디 목록.
List<MidSocBeat> midSocBeats(MidSocialUnit u) {
  final beats = <MidSocBeat>[];
  for (var i = 0; i < u.steps.length; i++) {
    final s = u.steps[i];
    beats.add(MidSocBeat(
      kind: MidSocBeatKind.open,
      step: i,
      text: '${s.story.join(' ')}\n\n${s.question}',
      reply: '같이 생각해 볼래!',
    ));
    if (s.check != null) {
      beats.add(MidSocBeat(kind: MidSocBeatKind.check, step: i, text: s.check!.ask, reply: '왜 그런지 알려 줘'));
    }
    final chunks = midSocChunks(s.point);
    for (var k = 0; k < chunks.length; k++) {
      beats.add(MidSocBeat(
        kind: MidSocBeatKind.explain,
        step: i,
        text: chunks[k],
        reply: k + 1 < chunks.length ? '아하, 그다음은?' : '예를 들어 줘!',
        part: k + 1,
        parts: chunks.length,
      ));
    }
    beats.add(MidSocBeat(
      kind: MidSocBeatKind.example,
      step: i,
      text: '예를 들어 볼게. ${s.example}',
      reply: i + 1 < u.steps.length ? '다음 개념으로' : '정리하러 가자',
    ));
  }
  beats.add(MidSocBeat(
    kind: MidSocBeatKind.finale,
    step: u.steps.length - 1,
    text: '오늘 함께 알아본 개념 ${u.steps.length}가지야. 하나씩 떠올려 보고, 연습 문제로 확인해 보자!',
  ));
  return beats;
}

class MidSocialConceptScreen extends ConsumerStatefulWidget {
  const MidSocialConceptScreen({super.key, required this.unit, this.initialStep = 0, this.onFinished});

  final MidSocialUnit unit;

  /// 몇 번째 개념부터 시작할까(그 개념의 「생각 열기」부터).
  final int initialStep;

  /// 「개념 끝!」을 누르면 부른다(없으면 화면을 닫는다).
  final VoidCallback? onFinished;

  @override
  ConsumerState<MidSocialConceptScreen> createState() => _MidSocialConceptScreenState();
}

class _MidSocialConceptScreenState extends ConsumerState<MidSocialConceptScreen> {
  late final List<MidSocBeat> _beats = midSocBeats(widget.unit);
  late int _b = _firstBeatOf(widget.initialStep.clamp(0, widget.unit.steps.length - 1));
  final Set<int> _wrong = {};
  final Set<int> _solved = {};
  int? _lastWrong;
  final _right = ScrollController();

  int _firstBeatOf(int step) => _beats.indexWhere((b) => b.step == step);

  MidSocBeat get _beat => _beats[_b];
  MidSocialStep get _step => widget.unit.steps[_beat.step];
  /// 지금 마디까지 열린 사슬 칸 수(생각 열기 · 문답에서는 0 — 답을 미리 보여 주지 않는다).
  int get _revealed {
    final c = _step.chain;
    if (c == null) return 0;
    final b = _beat;
    return switch (b.kind) {
      MidSocBeatKind.open || MidSocBeatKind.check => 0,
      MidSocBeatKind.explain => c.revealedAt((b.part ?? 1) - 1, b.parts ?? 1),
      MidSocBeatKind.example || MidSocBeatKind.finale => c.nodes.length,
    };
  }

  bool get _checkSolved => _beat.kind != MidSocBeatKind.check || _solved.contains(_b);

  String get _bubble {
    final b = _beat;
    if (b.kind == MidSocBeatKind.check) {
      final c = _step.check!;
      if (_solved.contains(_b)) return '맞아, 「${c.choices[c.answer]}」! 잘 생각했어. 이제 왜 그런지 차근차근 알려 줄게.';
      if (_lastWrong != null) return '음, 그건 아니야. ${c.hint}';
    }
    return b.text;
  }

  MidSocHorongMood get _mood {
    switch (_beat.kind) {
      case MidSocBeatKind.check:
        if (_solved.contains(_b)) return MidSocHorongMood.happy;
        return _lastWrong != null ? MidSocHorongMood.sad : MidSocHorongMood.calm;
      case MidSocBeatKind.finale:
      case MidSocBeatKind.example:
        return MidSocHorongMood.happy;
      default:
        return MidSocHorongMood.calm;
    }
  }

  @override
  void dispose() {
    _right.dispose();
    super.dispose();
  }

  void _go(int next) {
    setState(() {
      _b = next.clamp(0, _beats.length - 1);
      _wrong.clear();
      _lastWrong = null;
    });
    if (_right.hasClients) _right.jumpTo(0);
  }

  void _answer(int i) {
    final c = _step.check!;
    setState(() {
      if (i == c.answer) {
        _solved.add(_b);
        _lastWrong = null;
      } else {
        _wrong.add(i);
        _lastWrong = i;
      }
    });
  }

  void _finish() {
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  String get _beatTag => switch (_beat.kind) {
        MidSocBeatKind.open => '생각 열기',
        MidSocBeatKind.check => '호롱이 문답',
        MidSocBeatKind.explain => '개념 풀이 ${_beat.part}/${_beat.parts}',
        MidSocBeatKind.example => '예시로 확인',
        MidSocBeatKind.finale => '오늘의 정리',
      };

  IconData get _beatIcon => switch (_beat.kind) {
        MidSocBeatKind.open => Icons.wb_sunny_rounded,
        MidSocBeatKind.check => Icons.help_rounded,
        MidSocBeatKind.explain => Icons.star_rounded,
        MidSocBeatKind.example => Icons.emoji_objects_rounded,
        MidSocBeatKind.finale => Icons.flag_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final finale = _beat.kind == MidSocBeatKind.finale;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(u.grade),
      title: finale ? '${u.number}단원 개념 정리' : '${u.number}단원 개념',
      subtitle: u.title,
      // 차시 순서는 아래 목록 대신 상단 바의 「지금 차시 ▾」 칩 하나로(2026-12-05)
      trailing: MidSocLessonPicker(
        titles: [for (final x in u.steps) x.title],
        index: finale ? -1 : _beat.step,
        doneUpTo: finale ? u.steps.length : _beat.step,
        accent: u.accent,
        onPick: (i) => _go(_firstBeatOf(i)),
      ),
      accent: Color(u.accent),
      onReplay: () => unawaited(ref.read(midSocialSpeakerProvider).speak(_bubble)),
      header: _Dots(count: u.steps.length, index: _beat.step, accent: u.accent, done: finale),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: StudySplit(
          left: StudyTextPane.left(child: _leftPane()),
          right: StudyTextPane.right(child: _talkPane()),
        ),
      ),
    );
  }

  Widget _leftPane() {
    final u = widget.unit;
    final s = _step;
    return StudyScrollPane(
      child: Column(
        key: ValueKey('mid-soc-concept-left-${s.id}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (causalMotionFor(s.motions, _revealed) case final m?)
            LayoutBuilder(
              builder: (context, box) => CausalMotionView(
                key: ValueKey('mid-soc-motion-${s.id}-${m.kind.name}'),
                spec: m,
                accent: Color(u.accent),
                height: math.min(box.maxWidth * .42, MediaQuery.sizeOf(context).height * .34).clamp(110.0, 230.0),
              ),
            )
          else
            MidSocSceneImage(
              key: ValueKey('mid-soc-concept-art-${s.id}'),
              slotId: s.art.slotId,
              aspect: 5 / 3,
              caption: s.title,
              accent: u.accent,
              fallback: MidSocialArtView(art: s.art, showStickers: false),
            ),
          if (s.chain != null) ...[
            const SizedBox(height: 10),
            CausalChainCard(
              key: ValueKey('mid-soc-chain-${s.id}'),
              spec: s.chain!,
              revealed: _revealed,
              accent: Color(u.accent),
            ),
          ],
        ],
      ),
    );
  }

  Widget _talkPane() {
    final u = widget.unit;
    final b = _beat;
    final s = _step;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: StudyScrollPane(
            controller: _right,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    MidSocTag(text: _beatTag, accent: u.accent, icon: _beatIcon),
                    const Spacer(),
                    Text('${_b + 1} / ${_beats.length}',
                        key: const ValueKey('mid-soc-concept-beat'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: StudyColors.inkSoft)),
                  ],
                ),
                const SizedBox(height: 10),
                KeyedSubtree(
                  key: ValueKey(b.kind == MidSocBeatKind.check ? 'mid-soc-concept-question' : 'mid-soc-concept-talk'),
                  child: MidSocHorongSays(
                    key: ValueKey('mid-soc-bubble-$_b-${_solved.contains(_b)}-$_lastWrong'),
                    text: _bubble,
                    mood: _mood,
                    avatar: 60,
                    size: 18,
                    showBadge: false,
                    textKey: const ValueKey('mid-soc-concept-bubble'),
                  ),
                ),
                if (b.kind == MidSocBeatKind.example && s.data != null) ...[
                  const SizedBox(height: 12),
                  MidSocDataCard(data: s.data!, accent: u.accent),
                ],
                if (b.kind == MidSocBeatKind.finale) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < u.steps.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: MidSocColors.tint(u.accent),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text('${i + 1}. ${u.steps[i].title}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: StudyColors.ink)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ..._actions(),
      ],
    );
  }

  List<Widget> _actions() {
    final u = widget.unit;
    final b = _beat;
    final prev = MidSocButton(
      key: const ValueKey('mid-soc-concept-prev'),
      label: '이전',
      leading: '◀',
      filled: false,
      accent: u.accent,
      onTap: _b == 0 ? null : () => _go(_b - 1),
    );
    if (b.kind == MidSocBeatKind.check && !_checkSolved) {
      final c = _step.check!;
      return [
        for (var i = 0; i < c.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MidSocButton(
              key: ValueKey('mid-soc-check-$i'),
              label: c.choices[i],
              leading: '①②③④'[i],
              filled: false,
              accent: u.accent,
              background: _wrong.contains(i) ? MidSocColors.badBg : null,
              onTap: _wrong.contains(i) ? null : () => _answer(i),
            ),
          ),
      ];
    }
    final Widget main = b.kind == MidSocBeatKind.finale
        ? MidSocButton(
            key: const ValueKey('mid-soc-concept-done'),
            label: '개념 끝!',
            leading: '✓',
            accent: u.accent,
            onTap: _finish,
          )
        : MidSocButton(
            key: const ValueKey('mid-soc-concept-next'),
            label: b.reply ?? '다음',
            leading: '▶',
            accent: u.accent,
            onTap: () => _go(_b + 1),
          );
    return [
      Row(
        children: [
          SizedBox(width: 108, child: prev),
          const SizedBox(width: 10),
          Expanded(child: main),
        ],
      ),
    ];
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.accent, this.done = false});

  final int count;
  final int index;
  final int accent;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              key: ValueKey('mid-soc-step-dot-$i'),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == index && !done ? 22 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: i <= index || done ? MidSocColors.fill(accent) : StudyColors.line,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
        ],
      ),
    );
  }
}
