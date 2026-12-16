/// 초등 사회 연습 화면 (국어 비문학형 공용 템플릿).
///
/// 한 세트 = O/X 4 + 객관식 4 = 8문항. 첫 번째 고른 답으로 채점하고,
/// 채점 뒤에 친근한 해요체 해설을 보여 준다.
/// 왼쪽: 문제 번호 + 중립 그림(정답 단서 없음). 오른쪽: 질문 · 보기 · 해설 · 다음.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';

class ElemSocialPracticeScreen extends ConsumerStatefulWidget {
  const ElemSocialPracticeScreen({super.key, required this.unit, required this.setIndex, this.onFinished});

  final ElemSocialUnit unit;

  /// 0~3.
  final int setIndex;

  /// 세트를 끝내면 맞힌 개수로 부른다.
  final ValueChanged<int>? onFinished;

  @override
  ConsumerState<ElemSocialPracticeScreen> createState() => _ElemSocialPracticeScreenState();
}

class _ElemSocialPracticeScreenState extends ConsumerState<ElemSocialPracticeScreen> with ElemSocSpeech {
  late final ElemSocialSet _set = widget.unit.sets[widget.setIndex];
  var _i = 0;
  int? _picked;
  var _correct = 0;
  var _done = false;
  final _right = ScrollController();

  ElemSocialProblem get _p => _set.problems[_i];

  @override
  void initState() {
    super.initState();
    sayAfterFrame(_promptSpeech(_p));
  }

  @override
  void dispose() {
    _right.dispose();
    disposeSpeech();
    super.dispose();
  }

  String _promptSpeech(ElemSocialProblem p) {
    final n = _i + 1;
    if (p.isOx) {
      return '$n번 문제. ${p.prompt} 맞으면 오, 틀리면 엑스를 골라요.';
    }
    final opts = [for (var i = 0; i < p.choices.length; i++) '${i + 1}번, ${p.choices[i]}.'].join(' ');
    return '$n번 문제. ${p.prompt} $opts';
  }

  String get _resultMessage {
    final total = _set.problems.length;
    if (_correct == total) return '모두 맞혔어요! 이 세트의 내용을 정말 잘 이해했어요.';
    if (_correct >= 6) return '잘했어요! 틀린 문제의 해설을 한 번 더 읽어 보면 더 단단해져요.';
    return '괜찮아요. 개념을 다시 살펴보고 한 번 더 도전해 봐요.';
  }

  String get _resultSpeech => '${_set.problems.length}문제 가운데 $_correct문제를 맞혔어요. $_resultMessage';

  void _pick(int i) {
    if (_picked != null) return;
    stopSpeech();
    setState(() {
      _picked = i;
      if (i == _p.answer) _correct++;
    });
    final ok = i == _p.answer;
    if (!ok) unawaited(_saveWrong(_p));
    final head = ok ? '정답이에요!' : '정답은 ${_p.correctText}예요.';
    unawaited(say('$head ${_p.explain}', voice: ElemSocVoice.narrator));
  }

  Future<void> _saveWrong(ElemSocialProblem p) async {
    final unit = widget.unit;
    try {
      final store = await StudyWrongNoteStore.open();
      await store.wrong('elem_soc_g${unit.grade}', {
        'id': '${unit.id}|${p.id}', 'unit': unit.title, 'prompt': p.prompt,
        'options': p.choices, 'answer': p.answer, 'explanation': p.explain,
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  void _next() {
    stopSpeech();
    if (_i + 1 >= _set.problems.length) {
      setState(() => _done = true);
      widget.onFinished?.call(_correct);
      sayAfterFrame(_resultSpeech, voice: ElemSocVoice.narrator);
      return;
    }
    setState(() {
      _i++;
      _picked = null;
    });
    if (_right.hasClients) _right.jumpTo(0);
    sayAfterFrame(_promptSpeech(_p));
  }

  void _retry() {
    stopSpeech();
    setState(() {
      _i = 0;
      _picked = null;
      _correct = 0;
      _done = false;
    });
    sayAfterFrame(_promptSpeech(_p));
  }

  int get _stars => _correct >= 8 ? 3 : (_correct >= 6 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    final u = widget.unit;
    final total = _set.problems.length;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(u.grade),
      title: '${u.number}단원 ${_set.title}',
      subtitle: _done ? '결과' : '${_i + 1} / $total',
      accent: Color(u.accent),
      onReplay: () => unawaited(
        say(
          _done
              ? _resultSpeech
              : (_picked != null
                  ? '${_picked == _p.answer ? '정답이에요!' : '정답은 ${_p.correctText}예요.'} ${_p.explain}'
                  : _promptSpeech(_p)),
          force: true,
          voice: (_done || _picked != null) ? ElemSocVoice.narrator : ElemSocVoice.guide,
        ),
      ),
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            key: const ValueKey('elem-soc-practice-progress'),
            value: _done ? 1 : (_i + (_picked == null ? 0 : 1)) / total,
            minHeight: 8,
            color: ElemSocColors.fill(u.accent),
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

  Widget _result(ElemSocialUnit u, int total) {
    return StudyScrollPane(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ElemSocResultPanel(
            key: const ValueKey('elem-soc-practice-summary'),
            title: '$total문제 가운데 $_correct문제를 맞혔어요',
            message: _resultMessage,
            stars: _stars,
            accent: u.accent,
            onRetry: _retry,
            onDone: () {
              stopSpeech();
              Navigator.of(context).maybePop(_correct);
            },
          ),
        ),
      ),
    );
  }

  Widget _question(ElemSocialUnit u, int total) {
    final p = _p;
    final answered = _picked != null;
    final ok = _picked == p.answer;
    return StudySplit(
      left: StudyTextPane.left(
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElemSocTag(text: p.isOx ? 'O/X 문제 ${_i + 1}' : '객관식 문제 ${_i + 1}', accent: u.accent, icon: Icons.quiz_rounded),
              const SizedBox(height: 8),
              ElemSocPicture(key: ValueKey('elem-soc-problem-art-${p.id}'), art: p.art, showStickers: false),
              const SizedBox(height: 8),
              const ElemSocBody('오른쪽 질문을 읽고 답을 골라 봐요.', size: 15, color: StudyColors.inkSoft),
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
                color: ElemSocColors.tint(u.accent),
                child: ElemSocBody(p.prompt, bold: true, size: 19, key: const ValueKey('elem-soc-prompt')),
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
                ElemSocFeedback(
                  key: ValueKey(ok ? 'elem-soc-feedback-good' : 'elem-soc-feedback-bad'),
                  tone: ok ? ElemSocFeedbackTone.good : ElemSocFeedbackTone.bad,
                  title: ok ? '정답이에요!' : '정답은 「${p.correctText}」예요.',
                  text: p.explain,
                ),
                const SizedBox(height: 10),
                ElemSocButton(
                  key: const ValueKey('elem-soc-next'),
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

  Widget _choice(ElemSocialUnit u, ElemSocialProblem p, int i, bool answered, {bool big = false}) {
    Color? bg;
    Color? fg;
    if (answered) {
      if (i == p.answer) {
        bg = ElemSocColors.goodBg;
        fg = ElemSocColors.goodInk;
      } else if (i == _picked) {
        bg = ElemSocColors.badBg;
        fg = ElemSocColors.badInk;
      }
    }
    final label = p.isOx ? (i == 0 ? '⭕ 맞아요' : '❌ 아니에요') : p.choices[i];
    return ElemSocButton(
      key: ValueKey('elem-soc-choice-$i'),
      label: label,
      leading: p.isOx ? null : '${i + 1}',
      accent: u.accent,
      filled: false,
      background: bg,
      foreground: fg,
      minHeight: big ? 64 : 48,
      onTap: answered ? () {} : () => _pick(i),
    );
  }
}
