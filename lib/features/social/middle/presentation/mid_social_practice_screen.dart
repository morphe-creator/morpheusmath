/// 중등 사회 연습 화면 (국어 비문학형 공용 템플릿).
///
/// 한 세트 = O/X 4 + 5지선다 4 = 8문항. 첫 번째 고른 답으로 채점하고,
/// 채점 뒤에 친근한 해요체 해설을 보여 준다.
/// 왼쪽: 문제 번호 + 중립 그림(정답 단서 없음). 오른쪽: 질문 · 보기 · 해설 · 다음.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';

class MidSocialPracticeScreen extends StatefulWidget {
  const MidSocialPracticeScreen({super.key, required this.unit, required this.setIndex, this.onFinished});

  final MidSocialUnit unit;

  /// 0~3.
  final int setIndex;

  /// 세트를 끝내면 맞힌 개수로 부른다.
  final ValueChanged<int>? onFinished;

  @override
  State<MidSocialPracticeScreen> createState() => _MidSocialPracticeScreenState();
}

class _MidSocialPracticeScreenState extends State<MidSocialPracticeScreen> {
  late final MidSocialSet _set = widget.unit.sets[widget.setIndex];
  var _i = 0;
  int? _picked;
  var _correct = 0;
  var _done = false;
  final _right = ScrollController();

  MidSocialProblem get _p => _set.problems[_i];

  @override
  void dispose() {
    _right.dispose();
    super.dispose();
  }

  void _pick(int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (i == _p.answer) _correct++;
    });
  }

  void _next() {
    if (_i + 1 >= _set.problems.length) {
      setState(() => _done = true);
      widget.onFinished?.call(_correct);
      return;
    }
    setState(() {
      _i++;
      _picked = null;
    });
    if (_right.hasClients) _right.jumpTo(0);
  }

  void _retry() => setState(() {
        _i = 0;
        _picked = null;
        _correct = 0;
        _done = false;
      });

  int get _stars => _correct >= 8 ? 3 : (_correct >= 6 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final total = _set.problems.length;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(u.grade),
      title: '${u.number}단원 ${_set.title}',
      subtitle: _done ? '결과' : '${_i + 1} / $total',
      accent: Color(u.accent),
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            key: const ValueKey('mid-soc-practice-progress'),
            value: _done ? 1 : (_i + (_picked == null ? 0 : 1)) / total,
            minHeight: 8,
            color: MidSocColors.fill(u.accent),
            backgroundColor: StudyColors.line,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: _done ? _result(u, total) : _question(u, total),
      ),
    );
  }

  Widget _result(MidSocialUnit u, int total) {
    final msg = _correct == total
        ? '모두 맞혔어요! 이 세트의 내용을 정말 잘 이해했어요.'
        : _correct >= 6
            ? '잘했어요! 틀린 문제의 해설을 한 번 더 읽어 보면 더 단단해져요.'
            : '괜찮아요. 개념을 다시 살펴보고 한 번 더 도전해 봐요.';
    return StudyScrollPane(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: MidSocResultPanel(
            key: const ValueKey('mid-soc-practice-summary'),
            title: '$total문제 가운데 $_correct문제를 맞혔어요',
            message: msg,
            stars: _stars,
            accent: u.accent,
            onRetry: _retry,
            onDone: () => Navigator.of(context).maybePop(_correct),
          ),
        ),
      ),
    );
  }

  Widget _question(MidSocialUnit u, int total) {
    final p = _p;
    final answered = _picked != null;
    final ok = _picked == p.answer;
    return StudySplit(
      left: StudyTextPane.left(
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MidSocTag(text: p.isOx ? 'O/X 문제 ${_i + 1}' : '5지선다 문제 ${_i + 1}', accent: u.accent, icon: Icons.quiz_rounded),
              const SizedBox(height: 8),
              MidSocPicture(key: ValueKey('mid-soc-problem-art-${p.id}'), art: p.art, showStickers: false),
              const SizedBox(height: 8),
              const MidSocBody('그림 속 장면을 떠올리며 오른쪽 질문에 답해 봐요.', size: 15, color: StudyColors.inkSoft),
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
              MidSocPanel(
                color: MidSocColors.tint(u.accent),
                child: MidSocBody(p.prompt, bold: true, size: 19, key: const ValueKey('mid-soc-prompt')),
              ),
              const SizedBox(height: 10),
              if (p.isOx)
                Row(
                  children: [
                    for (var i = 0; i < 2; i++) ...[
                      if (i == 1) const SizedBox(width: 10),
                      Expanded(child: _choice(u, p, i, answered, big: true)),
                    ],
                  ],
                )
              else
                for (var i = 0; i < p.choices.length; i++)
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: _choice(u, p, i, answered)),
              if (answered) ...[
                const SizedBox(height: 10),
                MidSocFeedback(
                  key: ValueKey(ok ? 'mid-soc-feedback-good' : 'mid-soc-feedback-bad'),
                  tone: ok ? MidSocFeedbackTone.good : MidSocFeedbackTone.bad,
                  title: ok ? '정답이에요!' : '정답은 「${p.correctText}」예요.',
                  text: p.explain,
                ),
                const SizedBox(height: 10),
                MidSocButton(
                  key: const ValueKey('mid-soc-next'),
                  label: _i + 1 >= total ? '결과 보기' : '다음 문제',
                  leading: '▶',
                  accent: u.accent,
                  onTap: _next,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _choice(MidSocialUnit u, MidSocialProblem p, int i, bool answered, {bool big = false}) {
    Color? bg;
    Color? fg;
    if (answered) {
      if (i == p.answer) {
        bg = MidSocColors.goodBg;
        fg = MidSocColors.goodInk;
      } else if (i == _picked) {
        bg = MidSocColors.badBg;
        fg = MidSocColors.badInk;
      }
    }
    final label = p.isOx ? (i == 0 ? '⭕ 맞아요' : '❌ 아니에요') : p.choices[i];
    return MidSocButton(
      key: ValueKey('mid-soc-choice-$i'),
      label: label,
      leading: p.isOx ? null : '①②③④⑤'[i],
      accent: u.accent,
      filled: false,
      background: bg,
      foreground: fg,
      minHeight: big ? 64 : 48,
      onTap: answered ? () {} : () => _pick(i),
    );
  }
}
