/// Step 1 — 인터랙티브 그림책 모험 (3장면).
/// 폰은 「다음」으로 한 장씩, 태블릿은 메신저처럼 대화가 아래로 쌓인다.
library;

import 'package:flutter/material.dart';
import '../art/scenes.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/step_dialogue.dart';

class StorybookStep extends StatefulWidget {
  const StorybookStep({super.key, required this.env, required this.onDone, this.scenes = kStoryScenes});
  final ChapterEnv env;

  /// 첫 도전에 바로 맞힌 장면 수
  final ValueChanged<int> onDone;
  final List<StoryScene> scenes;

  @override
  State<StorybookStep> createState() => _StorybookStepState();
}

class _StorybookStepState extends State<StorybookStep> {
  int _index = 0;
  int _beat = 0;
  StoryChoice? _last;
  bool _solved = false;
  bool _failedThisScene = false;
  int _firstTry = 0;

  StoryScene get _scene => widget.scenes[_index];

  void _pick(StoryChoice c) {
    if (_solved) return;
    final env = widget.env;
    setState(() {
      _last = c;
      if (c.correct) {
        _solved = true;
        if (!_failedThisScene) _firstTry++;
        env.sfx(ElemKoSfx.correct, c.sfxDetail);
      } else {
        _failedThisScene = true;
        env.sfx(ElemKoSfx.funnyWrong, c.sfxDetail);
      }
      _beat = 3; // 반응 단계로
    });
  }

  void _retryChoices() {
    setState(() => _beat = 2);
  }

  void _next() {
    widget.env.sfx(ElemKoSfx.pageTurn, 'story_${_index + 1}');
    if (_index + 1 >= widget.scenes.length) {
      widget.onDone(_firstTry);
      return;
    }
    setState(() {
      _index++;
      _beat = 0;
      _last = null;
      _solved = false;
      _failedThisScene = false;
    });
  }

  List<DialogueBeat> _beats(StoryScene s, StoryChoice? last) {
    return [
      DialogueBeat(
        id: 'narration',
        previewLine: s.narration,
        builder: (context, {required focused}) => _narrationCard(s),
      ),
      DialogueBeat(
        id: 'question',
        previewLine: s.question,
        builder: (context, {required focused}) => HorongSays(text: s.question, fontSize: 20),
      ),
      DialogueBeat(
        id: 'choices',
        canAdvance: false,
        previewLine: last == null ? '어느 말을 넣을까?' : '${s.promptBefore}${last.word}${s.promptAfter}',
        builder: (context, {required focused}) => _blankSentence(s, last),
        actions: (context, {required focused}) => _choiceButtons(s, last),
      ),
      if (last != null)
        DialogueBeat(
          id: last.correct ? 'praise' : 'reaction',
          canAdvance: false,
          previewLine: last.reactionNarration,
          builder: (context, {required focused}) => _reactionCard(last),
          actions: (context, {required focused}) => _reactionActions(last),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = _scene;
    final last = _last;
    final variant = last?.variant ?? ArtVariant.normal;
    final beats = _beats(s, last);
    final beat = _beat.clamp(0, beats.length - 1);
    final b = ElemKoBreak.of(context);
    return StepLayout(
      panelScroll: false,
      artFlex: 12,
      panelFlex: 10,
      art: SceneArt(
        key: ValueKey('s1-art-$_index'),
        scene: s.art,
        variant: variant,
        semanticLabel: '${s.title} 그림',
        overlay: last == null ? null : _SceneCaption(key: ValueKey('s1-caption-${last.word}'), text: last.reactionNarration, funny: !last.correct),
      ),
      panel: StepDialoguePanel(
        beats: beats,
        index: beat,
        threadId: 's1-$_index',
        onAdvance: () => setState(() => _beat = (_beat + 1).clamp(0, beats.length - 1)),
        advanceKey: 's1-advance',
        previousKey: 's1-previous-line',
        titleHint: '그림을 보며 알맞은 말을 찾아 봐요.',
        header: Row(children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 14 : 10, vertical: b.isPhoneLandscape ? 2 : (b.isTablet ? 6 : 4)),
            decoration: BoxDecoration(color: kSunSoft, borderRadius: BorderRadius.circular(14)),
            child: Text('${_index + 1} / ${widget.scenes.length}', key: const ValueKey('s1-counter'), style: kStyle(b.type(16), color: const Color(0xFF8A5A00))),
          ),
          SizedBox(width: b.spaceMd),
          Flexible(child: Text(s.title, style: kStyle(b.type(16), color: kSubText), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }

  Widget _narrationCard(StoryScene s) {
    final b = ElemKoBreak.of(context);
    return SoftCard(
      key: const ValueKey('s1-narration'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text(s.narration, style: kStyle(b.type(24), weight: FontWeight.w800, height: b.bodyHeight))),
        SizedBox(width: b.spaceMd),
        TtsButton(key: ValueKey('s1-tts-$_index'), text: s.readAloud, env: widget.env, compact: true),
      ]),
    );
  }

  Widget _choiceButtons(StoryScene s, StoryChoice? last) {
    final b = ElemKoBreak.of(context);
    final solved = _solved;
    final buttons = [
      for (final c in s.choices)
        BigButton(
          key: ValueKey('s1-choice-${c.word}'),
          minWidth: b.choiceW,
          minHeight: b.choiceH,
          padding: EdgeInsets.symmetric(horizontal: b.isPhoneLandscape ? 8 : 16, vertical: b.isPhoneLandscape ? 6 : 10),
          onTap: () => _pick(c),
          color: solved && c.correct ? kGreenSoft : (last == c && !c.correct ? kCoralSoft : Colors.white),
          borderColor: solved && c.correct ? kGreen : (last == c && !c.correct ? const Color(0xFFF2A07C) : const Color(0xFFE0CBA8)),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(c.word, style: kStyle(b.type(22), weight: FontWeight.w800))),
        ),
    ];
    if (b.splitSideBySide) {
      return Row(children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) SizedBox(width: b.spaceSm),
          Expanded(child: buttons[i]),
        ],
      ]);
    }
    return Wrap(spacing: b.spaceMd, runSpacing: b.spaceMd, children: buttons);
  }

  Widget _blankSentence(StoryScene s, StoryChoice? last) {
    final b = ElemKoBreak.of(context);
    final filled = last != null && last.correct;
    final wrong = last != null && !last.correct;
    final word = last?.word;
    return SoftCard(
      color: const Color(0xFFFFFDF6),
      child: Text.rich(
        key: const ValueKey('s1-sentence'),
        TextSpan(style: kStyle(b.type(24), weight: FontWeight.w700, height: b.sentenceHeight), children: [
          TextSpan(text: s.promptBefore),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              constraints: const BoxConstraints(minWidth: 84),
              decoration: BoxDecoration(
                color: filled ? kGreenSoft : (wrong ? kCoralSoft : const Color(0xFFF4EBD6)),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: filled ? kGreen : (wrong ? const Color(0xFFF2A07C) : const Color(0xFFCDB78F)), width: 2),
              ),
              child: Text(word ?? '　　', textAlign: TextAlign.center, style: kStyle(b.type(24), weight: FontWeight.w800, color: filled ? const Color(0xFF1F6B3A) : kText)),
            ),
          ),
          TextSpan(text: s.promptAfter),
        ]),
      ),
    );
  }

  Widget _reactionCard(StoryChoice c) {
    final ok = c.correct;
    final b = ElemKoBreak.of(context);
    final card = SoftCard(
        key: ValueKey(ok ? 's1-praise' : 's1-reaction'),
        color: ok ? kGreenSoft : kSunSoft,
        border: ok ? kGreen : const Color(0xFFE5A92B),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(c.reactionNarration, style: kStyle(b.type(20), weight: FontWeight.w800, color: ok ? const Color(0xFF1F6B3A) : const Color(0xFF7A4A00), height: b.bodyHeight)),
          SizedBox(height: b.spaceSm),
          HorongSays(text: c.horongSays, fontSize: 18),
        ]),
      );
    return Stack(clipBehavior: Clip.none, children: [
      // 정답은 톡, 엉뚱한 답은 살짝 흔들기(한 번).
      if (ok) PulseFx(trigger: c.word, child: card) else ShakeFx(trigger: c.word, child: card),
      if (ok) const Positioned.fill(child: SparkleBurst()),
    ]);
  }

  Widget _reactionActions(StoryChoice c) {
    final ok = c.correct;
    final b = ElemKoBreak.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: ok
          ? BigButton(
              key: const ValueKey('s1-next'),
              minHeight: b.choiceH,
              color: kGreen,
              borderColor: const Color(0xFF2B7A43),
              onTap: _next,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(_index + 1 >= widget.scenes.length ? '다음 놀이로' : '다음 장면', style: kStyle(b.type(22), color: Colors.white, weight: FontWeight.w800)),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: b.icon),
              ]),
            )
          : BigButton(
              key: const ValueKey('s1-retry'),
              minHeight: b.choiceH,
              onTap: _retryChoices,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('다시 고르기', style: kStyle(b.type(20), weight: FontWeight.w800)),
                const SizedBox(width: 6),
                Icon(Icons.refresh_rounded, size: b.icon),
              ]),
            ),
    );
  }
}

/// 장면 아래쪽에 깔리는 한 줄 자막 (웃긴 반응 / 칭찬)
class _SceneCaption extends StatelessWidget {
  const _SceneCaption({super.key, required this.text, required this.funny});
  final String text;
  final bool funny;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.7, end: 1),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutBack,
          builder: (context, v, child) => Transform.scale(scale: v, child: child),
          child: SceneBubble(
            color: funny ? const Color(0xFFFFF3C4) : const Color(0xFFE6F8E0),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, textScaler: TextScaler.noScaling, style: kStyle(17, weight: FontWeight.w800, color: kText, height: 1.2))),
          ),
        ),
      ),
    );
  }
}
