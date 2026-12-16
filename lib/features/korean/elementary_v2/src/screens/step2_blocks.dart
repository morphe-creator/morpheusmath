/// Step 2 — 말덩어리 문장 블록 조립 놀이 (3문항).
library;

import 'package:flutter/material.dart';
import '../art/scenes.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/step_dialogue.dart';

/// 말덩어리 종류별 색 (누가 하늘색 / 어디서 연두색 / 어떻게 노란색 / 무엇을 했어요 살구색)
Color blockColor(BlockKind k) => switch (k) {
      BlockKind.who => const Color(0xFFBFE4FF),
      BlockKind.where => const Color(0xFFCFF0A8),
      BlockKind.how => const Color(0xFFFFE680),
      BlockKind.did => const Color(0xFFFFCFAE),
    };

Color blockEdge(BlockKind k) => switch (k) {
      BlockKind.who => const Color(0xFF5BA9E6),
      BlockKind.where => const Color(0xFF7DB93E),
      BlockKind.how => const Color(0xFFE0B21B),
      BlockKind.did => const Color(0xFFE88C4D),
    };

class SentenceBlocksStep extends StatefulWidget {
  const SentenceBlocksStep({super.key, required this.env, required this.onDone, this.items = kSentenceItems});
  final ChapterEnv env;
  final ValueChanged<int> onDone;
  final List<SentenceItem> items;

  @override
  State<SentenceBlocksStep> createState() => _SentenceBlocksStepState();
}

class _SentenceBlocksStepState extends State<SentenceBlocksStep> {
  int _index = 0;
  int _beat = 0; // 0 힌트, 1 조립, 2 반응/완성
  late List<String?> _slots = List.filled(4, null);
  bool _solved = false;
  bool _failedThisItem = false;
  int _firstTry = 0;
  int? _oddSlot; // 힌트로 반짝이는 칸
  String? _funny; // 완성된 엉뚱 문장

  SentenceItem get _item => widget.items[_index];

  String _sentenceOf(List<String?> s) => s.whereType<String>().join(' ');

  void _tapBlock(BlockKind kind, String text) {
    if (_solved) return;
    final i = kind.index;
    setState(() {
      _slots[i] = _slots[i] == text ? null : text;
      _funny = null;
      _oddSlot = null;
      if (_beat > 1) _beat = 1;
    });
    widget.env.sfx(ElemKoSfx.blockSnap, text);
    _evaluate();
  }

  void _tapSlot(int i) {
    if (_solved || _slots[i] == null) return;
    setState(() {
      _slots[i] = null;
      _funny = null;
      _oddSlot = null;
      if (_beat > 1) _beat = 1;
    });
    widget.env.sfx(ElemKoSfx.tap, 'slot_clear');
  }

  void _evaluate() {
    if (_slots.any((s) => s == null)) return;
    final ans = _item.answer;
    var odd = -1;
    for (var i = 0; i < 4; i++) {
      if (_slots[i] != ans[i]) {
        odd = i;
        break;
      }
    }
    if (odd == -1) {
      setState(() {
        _solved = true;
        if (!_failedThisItem) _firstTry++;
        _beat = 2;
      });
      widget.env.sfx(ElemKoSfx.sentenceDone, _item.sentence);
    } else {
      setState(() {
        _failedThisItem = true;
        _funny = _sentenceOf(_slots);
        _oddSlot = odd;
        _beat = 2;
      });
      widget.env.sfx(ElemKoSfx.funnyWrong, _funny!);
    }
  }

  void _next() {
    widget.env.sfx(ElemKoSfx.pageTurn, 'blocks_${_index + 1}');
    if (_index + 1 >= widget.items.length) {
      widget.onDone(_firstTry);
      return;
    }
    setState(() {
      _index++;
      _beat = 0;
      _slots = List.filled(4, null);
      _solved = false;
      _failedThisItem = false;
      _funny = null;
      _oddSlot = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final it = _item;
    final b = ElemKoBreak.of(context);
    final beats = <DialogueBeat>[
      DialogueBeat(id: 'hint', previewLine: it.pictureHint, builder: (context, {required focused}) => HorongSays(text: it.pictureHint, fontSize: 20)),
      DialogueBeat(
        id: 'play',
        canAdvance: false,
        previewLine: '말덩어리를 칸에 넣어 보세요.',
        builder: (context, {required focused}) => HorongSays(text: '말덩어리를 칸에 넣어 보세요.', fontSize: 18),
        actions: (context, {required focused}) => _playPanel(it),
      ),
      if (_funny != null || _solved)
        DialogueBeat(
          id: _solved ? 'success' : 'funny',
          canAdvance: false,
          previewLine: _solved ? it.sentence : _funny,
          builder: (context, {required focused}) => _solved ? _successCard(it) : _funnyCard(it),
          actions: (context, {required focused}) => _solved ? _successActions(it) : _funnyActions(),
        ),
    ];
    final beat = _beat.clamp(0, beats.length - 1);
    return StepLayout(
      panelScroll: false,
      artFlex: 10,
      panelFlex: 11,
      art: SceneArt(key: ValueKey('s2-art-$_index'), scene: it.art, semanticLabel: '문장 만들기 그림'),
      artFooter: beat >= 1 ? _tray(it) : null,
      panel: StepDialoguePanel(
        beats: beats,
        index: beat,
        threadId: 's2-$_index',
        onAdvance: () => setState(() => _beat = (_beat + 1).clamp(0, beats.length - 1)),
        advanceKey: 's2-advance',
        previousKey: 's2-previous-line',
        titleHint: '말덩어리를 칸에 넣어 문장을 만들어요.',
        header: Row(children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 14 : 10, vertical: b.isPhoneLandscape ? 2 : (b.isTablet ? 6 : 4)),
            decoration: BoxDecoration(color: kSunSoft, borderRadius: BorderRadius.circular(14)),
            child: Text('${_index + 1} / ${widget.items.length}', key: const ValueKey('s2-counter'), style: kStyle(b.type(16), color: const Color(0xFF8A5A00))),
          ),
          SizedBox(width: b.spaceMd),
          Flexible(child: Text('말덩어리로 문장 만들기', style: kStyle(b.type(16), color: kSubText), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }

  Widget _tray(SentenceItem it) {
    final b = ElemKoBreak.of(context);
    final tight = b.isPhone;
    final slots = [
      for (var i = 0; i < 4; i++) tight ? Expanded(child: _slot(i, tight: true)) : _slot(i, tight: false),
    ];
    return SoftCard(
      key: const ValueKey('s2-tray'),
      color: _solved ? kGreenSoft : const Color(0xFFFFFDF6),
      border: _solved ? kGreen : const Color(0xFFE8D6B5),
      padding: EdgeInsets.all(tight ? 6 : 10),
      child: tight
          ? Row(children: [
              for (var i = 0; i < slots.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                slots[i],
              ],
            ])
          : Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (var i = 0; i < 4; i++) _slot(i, tight: false)]),
    );
  }

  Widget _slot(int i, {required bool tight}) {
    final kind = BlockKind.values[i];
    final text = _slots[i];
    final odd = _oddSlot == i;
    final b = ElemKoBreak.of(context);
    return GestureDetector(
      key: ValueKey('s2-slot-$i'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _tapSlot(i),
      child: PressScale(child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: BoxConstraints(minWidth: tight ? 0 : b.slotMinW, minHeight: tight ? (b.isPhoneLandscape ? 40 : 46) : b.slotMinH),
        padding: EdgeInsets.symmetric(horizontal: tight ? 4 : 12, vertical: tight ? 4 : 8),
        decoration: BoxDecoration(
          color: text == null ? blockColor(kind).withValues(alpha: 0.28) : blockColor(kind),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: odd ? const Color(0xFFF08A3C) : blockEdge(kind), width: odd ? 4 : 2.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(kind.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: kStyle(b.type(tight ? 11 : 13), color: kSubText, height: 1.1)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text ?? '　', maxLines: 1, textScaler: TextScaler.noScaling, style: kStyle(b.type(tight ? 14 : 22), weight: FontWeight.w800, height: 1.1)),
          ),
        ]),
      )),
    );
  }

  Widget _playPanel(SentenceItem it) {
    final b = ElemKoBreak.of(context);
    if (!b.splitSideBySide) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < BlockKind.values.length; i++) ...[
          if (i > 0) SizedBox(height: b.spaceSm),
          _paletteGroup(BlockKind.values[i], it.pool[BlockKind.values[i]]!, stacked: true),
        ],
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final kind in BlockKind.values) ...[
        _paletteGroup(kind, it.pool[kind]!, stacked: false),
        SizedBox(height: b.spaceSm),
      ],
    ]);
  }

  Widget _paletteGroup(BlockKind kind, List<String> blocks, {required bool stacked}) {
    final i = kind.index;
    final br = ElemKoBreak.of(context);
    final label = Container(
      width: stacked ? null : (br.isTablet ? 88 : 74),
      padding: EdgeInsets.symmetric(horizontal: stacked ? 8 : 0, vertical: stacked ? 3 : 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: blockEdge(kind), borderRadius: BorderRadius.circular(12)),
      child: Text(kind.label, textAlign: TextAlign.center, style: kStyle(br.type(14), color: Colors.white, height: 1.15)),
    );
    // 폰 가로에서는 긴 말덩어리가 줄바꿈되어 판이 넘치지 않도록 한 줄에 나란히 놓고 글자를 줄여 넣는다.
    final buttons = br.isPhone
        ? Row(children: [
            for (var n = 0; n < blocks.length; n++) ...[
              if (n > 0) SizedBox(width: br.spaceSm),
              Expanded(
                child: BigButton(
                  key: ValueKey('s2-block-${blocks[n]}'),
                  minHeight: br.blockH,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  color: _slots[i] == blocks[n] ? blockColor(kind).withValues(alpha: 0.4) : blockColor(kind),
                  borderColor: blockEdge(kind),
                  shadow: _slots[i] != blocks[n],
                  onTap: () => _tapBlock(kind, blocks[n]),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(blocks[n], maxLines: 1, style: kStyle(br.type(18), weight: FontWeight.w800, height: 1.15)),
                  ),
                ),
              ),
            ],
          ])
        : Wrap(spacing: br.spaceSm, runSpacing: br.spaceSm, children: [
      for (final text in blocks)
        BigButton(
          key: ValueKey('s2-block-$text'),
          minHeight: br.blockH,
          padding: EdgeInsets.symmetric(horizontal: stacked ? 8 : 12, vertical: 6),
          color: _slots[i] == text ? blockColor(kind).withValues(alpha: 0.4) : blockColor(kind),
          borderColor: blockEdge(kind),
          shadow: _slots[i] != text,
          onTap: () => _tapBlock(kind, text),
          child: Text(text, style: kStyle(br.type(stacked ? 16 : 20), weight: FontWeight.w800, height: 1.2)),
        ),
    ]);
    if (stacked) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: Alignment.centerLeft, child: label),
        const SizedBox(height: 4),
        Row(children: [
          for (var n = 0; n < blocks.length; n++) ...[
            if (n > 0) SizedBox(width: br.spaceSm),
            Expanded(
              child: BigButton(
                key: ValueKey('s2-block-${blocks[n]}'),
                minHeight: br.blockH,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                color: _slots[i] == blocks[n] ? blockColor(kind).withValues(alpha: 0.4) : blockColor(kind),
                borderColor: blockEdge(kind),
                shadow: _slots[i] != blocks[n],
                onTap: () => _tapBlock(kind, blocks[n]),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(blocks[n], maxLines: 1, textScaler: TextScaler.noScaling, style: kStyle(br.type(16), weight: FontWeight.w800, height: 1.1)),
                ),
              ),
            ),
          ],
        ]),
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      label,
      SizedBox(width: br.spaceSm),
      Expanded(child: buttons),
    ]);
  }

  Widget _funnyCard(SentenceItem it) {
    final note = _oddSlot == null ? null : it.oddNotes[_slots[_oddSlot!]];
    final b = ElemKoBreak.of(context);
    return ShakeFx(trigger: _funny, child: SoftCard(
      key: const ValueKey('s2-funny'),
      color: kSunSoft,
      border: const Color(0xFFE5A92B),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('$_funny? 어라, 조금 이상한데?', maxLines: 3, overflow: TextOverflow.ellipsis, style: kStyle(b.type(b.isPhone ? 18 : 22), weight: FontWeight.w800, color: const Color(0xFF7A4A00), height: b.bodyHeight)),
        SizedBox(height: b.spaceSm),
        HorongSays(text: '${note ?? '그림과 잘 어울리는지 다시 볼까?'} 반짝이는 칸을 눌러서 바꿔 봐요!', fontSize: b.isPhone ? 16 : 19, maxLines: 3),
      ]),
    ));
  }

  Widget _funnyActions() {
    final b = ElemKoBreak.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: BigButton(
        key: const ValueKey('s2-retry'),
        minHeight: b.buttonH,
        onTap: () => setState(() => _beat = 1),
        child: Text('다시 만들기', style: kStyle(b.type(20), weight: FontWeight.w800)),
      ),
    );
  }

  Widget _successCard(SentenceItem it) {
    return Stack(clipBehavior: Clip.none, children: [
      PulseFx(trigger: it.sentence, child: SoftCard(
        key: const ValueKey('s2-success'),
        color: kGreenSoft,
        border: kGreen,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(it.sentence, key: const ValueKey('s2-sentence-result'), maxLines: 2, overflow: TextOverflow.ellipsis, style: kStyle(ElemKoBreak.of(context).type(ElemKoBreak.of(context).isPhone ? 20 : 26), weight: FontWeight.w800, color: const Color(0xFF1F6B3A), height: ElemKoBreak.of(context).bodyHeight)),
          const SizedBox(height: 4),
          Text('멋진 문장이 완성됐어요! 반짝반짝!', style: kStyle(ElemKoBreak.of(context).type(18), color: const Color(0xFF2B7A43), height: 1.25), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      )),
      const Positioned.fill(child: SparkleBurst()),
    ]);
  }

  Widget _successActions(SentenceItem it) {
    final last = _index + 1 >= widget.items.length;
    final b = ElemKoBreak.of(context);
    return Row(children: [
      TtsButton(key: ValueKey('s2-tts-$_index'), text: it.sentence, env: widget.env, compact: true),
      const SizedBox(width: 8),
      Flexible(
        child: Align(
          alignment: Alignment.centerRight,
          child: BigButton(
            key: const ValueKey('s2-next'),
            minHeight: b.buttonH,
            color: kGreen,
            borderColor: const Color(0xFF2B7A43),
            onTap: _next,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(last ? '다음 놀이로' : '다음 문장', style: kStyle(b.type(20), color: Colors.white, weight: FontWeight.w800)),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: b.icon),
            ]),
          ),
        ),
      ),
    ]);
  }
}
