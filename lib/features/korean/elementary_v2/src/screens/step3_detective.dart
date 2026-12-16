/// Step 3 — 표정·말풍선 탐정 놀이 (3문항). 말풍선 대사 스티커 + 문장부호(! ? .)를 톡 붙인다.
library;

import 'package:flutter/material.dart';
import '../art/scenes.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/step_dialogue.dart';

class DetectiveStep extends StatefulWidget {
  const DetectiveStep({super.key, required this.env, required this.onDone, this.items = kDetectiveItems});
  final ChapterEnv env;
  final ValueChanged<int> onDone;
  final List<DetectiveItem> items;

  @override
  State<DetectiveStep> createState() => _DetectiveStepState();
}

enum _Fb { none, nudgeLine, nudgePunct, lineOops, punctOops, solved }

class _DetectiveStepState extends State<DetectiveStep> {
  int _index = 0;
  int _beat = 0; // 0 단서, 1 붙이기, 2 반응
  int? _line;
  String? _punct;
  bool _failed = false;
  int _firstTry = 0;
  _Fb _fb = _Fb.none;
  bool get _solved => _fb == _Fb.solved;

  DetectiveItem get _item => widget.items[_index];

  void _pickLine(int i) {
    if (_solved) return;
    setState(() => _line = i);
    widget.env.sfx(ElemKoSfx.tap, 'sticker_$i');
    _evaluate();
  }

  void _pickPunct(String p) {
    if (_solved) return;
    setState(() => _punct = p);
    widget.env.sfx(ElemKoSfx.tap, 'punct_$p');
    _evaluate();
  }

  void _evaluate() {
    final it = _item;
    final env = widget.env;
    if (_line == null) {
      setState(() => _fb = _Fb.nudgeLine);
      return;
    }
    if (_line != it.correctLine) {
      _failed = true;
      setState(() { _fb = _Fb.lineOops; _beat = 2; });
      env.sfx(ElemKoSfx.funnyWrong, 'sticker_${_line!}');
      return;
    }
    if (_punct == null) {
      setState(() => _fb = _Fb.nudgePunct);
      return;
    }
    if (_punct != it.correctPunct) {
      _failed = true;
      setState(() { _fb = _Fb.punctOops; _beat = 2; });
      env.sfx(ElemKoSfx.funnyWrong, 'punct_${_punct!}');
      return;
    }
    if (!_failed) _firstTry++;
    setState(() { _fb = _Fb.solved; _beat = 2; });
    env.sfx(ElemKoSfx.correct, 'detective_${_index + 1}');
  }

  void _next() {
    widget.env.sfx(ElemKoSfx.pageTurn, 'detective_${_index + 1}');
    if (_index + 1 >= widget.items.length) {
      widget.onDone(_firstTry);
      return;
    }
    setState(() {
      _index++;
      _line = null;
      _punct = null;
      _failed = false;
      _fb = _Fb.none;
      _beat = 0;
    });
  }

  Mood get _sceneMood {
    if (_fb == _Fb.lineOops || _fb == _Fb.punctOops) return Mood.confused;
    if (_solved) return _item.solvedMood ?? Mood.smile;
    return _item.mood;
  }

  ArtScene get _sceneArt => _solved ? (_item.solvedArt ?? _item.art) : _item.art;

  @override
  Widget build(BuildContext context) {
    final it = _item;
    final b = ElemKoBreak.of(context);
    final text = _line == null ? '' : it.lines[_line!];
    final bubbleText = _line == null ? '…' : '$text${_punct ?? ''}';
    final showResult = _fb == _Fb.lineOops || _fb == _Fb.punctOops || _fb == _Fb.solved;
    final beats = <DialogueBeat>[
      DialogueBeat(id: 'clue', previewLine: it.clue, builder: (context, {required focused}) => _clueCard(it)),
      DialogueBeat(
        id: 'play',
        canAdvance: false,
        previewLine: '대사와 문장부호를 붙여 보세요.',
        builder: (context, {required focused}) => HorongSays(text: '대사와 문장부호를 붙여 보세요.', fontSize: 18),
        actions: (context, {required focused}) => _playPanel(it),
      ),
      if (showResult)
        DialogueBeat(
          id: 'result',
          canAdvance: false,
          previewLine: _solved ? it.answerText : '다시 살펴볼까?',
          builder: (context, {required focused}) => _feedback(it),
          actions: (context, {required focused}) => _feedbackActions(it),
        ),
    ];
    final beat = _beat.clamp(0, beats.length - 1);
    return StepLayout(
      panelScroll: false,
      art: SceneArt(
        key: ValueKey('s3-art-$_index'),
        scene: _sceneArt,
        mood: _sceneMood,
        semanticLabel: '표정 탐정 그림',
        overlay: Align(
          alignment: it.bubbleLeft ? Alignment.topLeft : Alignment.topRight,
          child: FractionallySizedBox(
            widthFactor: 0.62,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: SceneBubble(
                tailLeft: it.bubbleLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(bubbleText, key: const ValueKey('s3-bubble-text'), textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: kStyle(ElemKoBreak.of(context).type(19), weight: FontWeight.w800, height: 1.25)),
                ),
              ),
            ),
          ),
        ),
      ),
      panel: StepDialoguePanel(
        beats: beats,
        index: beat,
        threadId: 's3-$_index',
        onAdvance: () => setState(() => _beat = (_beat + 1).clamp(0, beats.length - 1)),
        advanceKey: 's3-advance',
        previousKey: 's3-previous-line',
        titleHint: '표정에 맞는 말과 문장부호를 붙여 봐요.',
        header: Row(children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 14 : 10, vertical: b.isPhoneLandscape ? 2 : (b.isTablet ? 6 : 4)),
            decoration: BoxDecoration(color: kSunSoft, borderRadius: BorderRadius.circular(14)),
            child: Text('${_index + 1} / ${widget.items.length}', key: const ValueKey('s3-counter'), style: kStyle(b.type(16), color: const Color(0xFF8A5A00))),
          ),
          SizedBox(width: b.spaceMd),
          Flexible(child: Text('표정·말풍선 탐정', style: kStyle(b.type(16), color: kSubText), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }

  Widget _clueCard(DetectiveItem it) {
    final b = ElemKoBreak.of(context);
    return SoftCard(
      key: const ValueKey('s3-clue'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text(it.clue, style: kStyle(b.type(21), weight: FontWeight.w800, height: b.bodyHeight))),
        SizedBox(width: b.spaceSm),
        TtsButton(key: ValueKey('s3-tts-$_index'), text: it.clue, env: widget.env, compact: true),
      ]),
    );
  }

  Widget _playPanel(DetectiveItem it) {
    final b = ElemKoBreak.of(context);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('1. 말풍선 대사 스티커 붙이기', style: kStyle(b.type(16), color: kSubText, height: 1.2)),
      SizedBox(height: b.spaceSm),
      Wrap(spacing: b.spaceSm, runSpacing: b.spaceSm, children: [
        for (var i = 0; i < it.lines.length; i++)
          BigButton(
            key: ValueKey('s3-sticker-$i'),
            minHeight: b.isPhoneLandscape ? 40 : (b.isTablet ? 72 : 56),
            padding: EdgeInsets.symmetric(horizontal: b.isPhoneLandscape ? 10 : 16, vertical: b.isPhoneLandscape ? 4 : 8),
            color: _line == i ? const Color(0xFFFFF3C4) : Colors.white,
            borderColor: _line == i ? const Color(0xFFE5A92B) : const Color(0xFFE0CBA8),
            onTap: () => _pickLine(i),
            child: Text(it.lines[i], style: kStyle(b.type(b.isPhoneLandscape ? 16 : 20), weight: FontWeight.w800, height: 1.2)),
          ),
      ]),
      SizedBox(height: b.spaceSm),
      Text('2. 문장부호 붙이기', style: kStyle(b.type(16), color: kSubText, height: 1.2)),
      SizedBox(height: b.spaceSm),
      Row(children: [
        for (final p in kPunctMarks) ...[
          BigButton(
            key: ValueKey('s3-punct-$p'),
            minHeight: b.isPhoneLandscape ? 40 : b.buttonH,
            minWidth: b.isTablet ? 92 : (b.isPhoneLandscape ? 56 : 76),
            padding: EdgeInsets.symmetric(horizontal: b.isPhoneLandscape ? 8 : 14, vertical: 4),
            color: _punct == p ? const Color(0xFFFFF3C4) : Colors.white,
            borderColor: _punct == p ? const Color(0xFFE5A92B) : const Color(0xFFE0CBA8),
            onTap: () => _pickPunct(p),
            child: Text(p, style: kStyle(b.type(b.isPhoneLandscape ? 28 : 36), weight: FontWeight.w800, height: 1.1)),
          ),
          SizedBox(width: b.spaceSm),
        ],
        Expanded(child: Text('느낌표 · 물음표 · 마침표', style: kStyle(b.type(14), color: kSubText, weight: FontWeight.w500, height: 1.2), maxLines: 2)),
      ]),
      if (_fb == _Fb.nudgeLine || _fb == _Fb.nudgePunct) ...[
        SizedBox(height: b.spaceMd),
        _feedback(it),
      ],
    ]);
  }

  Widget _feedback(DetectiveItem it) {
    switch (_fb) {
      case _Fb.none:
        return const SizedBox.shrink();
      case _Fb.nudgeLine:
        return const HorongSays(key: ValueKey('s3-fb-nudge'), text: '먼저 어울리는 대사 스티커를 붙여 볼까요?');
      case _Fb.nudgePunct:
        return const HorongSays(key: ValueKey('s3-fb-nudge'), text: '대사가 딱이에요! 이제 어울리는 문장부호를 붙여 봐요.');
      case _Fb.lineOops:
        return _oops(it.lineOops[_line] ?? '어? 표정이랑 조금 다르네요. 다시 볼까요?', 's3-fb-oops');
      case _Fb.punctOops:
        return _oops(it.punctOops[_punct] ?? '어? 느낌이 조금 달라요. 다시 골라 볼까요?', 's3-fb-oops');
      case _Fb.solved:
        return Stack(clipBehavior: Clip.none, children: [
          PulseFx(trigger: 'solved', child: SoftCard(
            key: const ValueKey('s3-fb-solved'),
            color: kGreenSoft,
            border: kGreen,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${it.answerText}', style: kStyle(ElemKoBreak.of(context).type(24), weight: FontWeight.w800, color: const Color(0xFF1F6B3A))),
              const SizedBox(height: 8),
              if (it.solvedSays != null) ...[
                Text(it.solvedSays!, maxLines: 2, overflow: TextOverflow.ellipsis, style: kStyle(ElemKoBreak.of(context).type(16), height: 1.35, color: const Color(0xFF1F6B3A))),
                const SizedBox(height: 6),
              ],
              HorongSays(text: it.punctWhy, fontSize: 17, maxLines: 2),
            ]),
          )),
          const Positioned.fill(child: SparkleBurst()),
        ]);
    }
  }

  Widget _feedbackActions(DetectiveItem it) {
    if (_fb == _Fb.lineOops || _fb == _Fb.punctOops) return _retryButton();
    if (_fb != _Fb.solved) return const SizedBox.shrink();
    final last = _index + 1 >= widget.items.length;
    final b = ElemKoBreak.of(context);
    return Row(children: [
      TtsButton(key: ValueKey('s3-answer-tts-$_index'), text: it.answerText, env: widget.env, compact: true),
      const SizedBox(width: 8),
      Flexible(
        child: Align(
          alignment: Alignment.centerRight,
          child: BigButton(
            key: const ValueKey('s3-next'),
            minHeight: b.buttonH,
            color: kGreen,
            borderColor: const Color(0xFF2B7A43),
            onTap: _next,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(last ? '도감 받으러 가기' : '다음 탐정 놀이', style: kStyle(b.type(21), color: Colors.white, weight: FontWeight.w800)),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: b.icon),
            ]),
          ),
        ),
      ),
    ]);
  }

  Widget _oops(String text, String key) {
    return ShakeFx(trigger: text, child: SoftCard(
      key: ValueKey(key),
      color: kSunSoft,
      border: const Color(0xFFE5A92B),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(text, style: kStyle(ElemKoBreak.of(context).type(18), weight: FontWeight.w800, color: const Color(0xFF7A4A00), height: ElemKoBreak.of(context).bodyHeight), maxLines: 3, overflow: TextOverflow.ellipsis),
        SizedBox(height: ElemKoBreak.of(context).spaceSm),
        const HorongSays(text: '히히, 표정을 다시 살펴볼까? 다른 스티커로 바꿔 붙여 봐요!', fontSize: 17, maxLines: 2),
      ]),
    ));
  }

  Widget _retryButton() {
    final b = ElemKoBreak.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: BigButton(
        key: const ValueKey('s3-retry'),
        minHeight: b.buttonH,
        onTap: () => setState(() => _beat = 1),
        child: Text('다시 고르기', style: kStyle(b.type(20), weight: FontWeight.w800)),
      ),
    );
  }
}
