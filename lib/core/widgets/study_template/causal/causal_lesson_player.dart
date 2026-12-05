/// 인과 개념 재생기(가로 화면): 왼쪽 무대(장치 + 원인 사슬), 오른쪽 호롱이 말 + 「다음」.
///
/// 규칙
/// - 호롱이만 말한다. 말 한 마디 = [CausalBeat] 하나(긴 말은 [causalChunks]로 미리 나눠 둔다).
/// - 예상 먼저([CausalBeat.predict]): 맞히기 전에는 「다음」이 잠겨 설명으로 못 넘어간다. 틀린 보기는 잠기고 그 보기의 반응이 나온다.
/// - 조작 먼저([CausalBeat.interact]): 왼쪽 카드를 움직여 목표를 이루면 「다음」이 열린다(조작 → 질문 순서).
/// - 원인 사슬은 블록이 끝날 때까지 왼쪽에 남고, 마디가 넘어갈 때 [CausalBeat.reveal]만큼 칸이 늘어난다.
/// - 장치(움직임 · 대비 · 만약)는 새 장치가 나올 때까지 왼쪽에 그대로 남는다.
library;

import 'package:flutter/material.dart';

import 'causal_chain_card.dart';
import 'causal_contrast_card.dart';
import 'causal_motion_view.dart';
import 'causal_predict_card.dart';
import 'causal_specs.dart';
import 'causal_style.dart';
import 'causal_what_if_card.dart';

class CausalLessonPlayer extends StatefulWidget {
  const CausalLessonPlayer({
    super.key,
    required this.spec,
    this.onFinish,
    this.onBack,
    this.reduceMotion,
    this.initialBlock = 0,
    this.initialBeat = 0,
    this.avatarAsset = 'assets/images/mid_social/common/horong_avatar.webp',
  });

  final CausalLessonSpec spec;
  final VoidCallback? onFinish;
  final VoidCallback? onBack;
  final bool? reduceMotion;
  final int initialBlock;
  final int initialBeat;
  final String avatarAsset;

  @override
  State<CausalLessonPlayer> createState() => CausalLessonPlayerState();
}

class CausalLessonPlayerState extends State<CausalLessonPlayer> {
  late int _blk = widget.initialBlock;
  late int _bt = widget.initialBeat;
  final Set<String> _solved = {};
  final Map<String, Set<int>> _wrong = {};
  final Map<String, int> _last = {};
  final Set<String> _goal = {};
  final _scroll = ScrollController();

  /// 시험용: 지금 블록 · 마디
  int get block => _blk;
  int get beat => _bt;

  CausalBlock get _block => widget.spec.blocks[_blk];
  CausalBeat get _beat => _block.beats[_bt];
  String get _id => '$_blk:$_bt';
  bool get _isLast => _blk == widget.spec.blocks.length - 1 && _bt == _block.beats.length - 1;
  int get _total => widget.spec.blocks.fold(0, (a, b) => a + b.beats.length);
  int get _flatIndex => widget.spec.blocks.take(_blk).fold(0, (a, b) => a + b.beats.length) + _bt;

  /// 「다음」을 누를 수 있나(예상 먼저 · 조작 먼저 잠금)
  bool get canAdvance => switch (_beat.kind) {
        CausalBeatKind.predict => _solved.contains(_id),
        CausalBeatKind.interact => _goal.contains(_id),
        _ => true,
      };

  /// 이 블록에서 지금까지 보일 사슬 칸 수(한 번 보인 칸은 남는다)
  int get revealed {
    var r = 0;
    for (var i = 0; i <= _bt; i++) {
      final v = _block.beats[i].reveal;
      if (v != null && v > r) r = v;
    }
    return r;
  }

  void _go(int dBlk, int bt) {
    setState(() {
      _blk = dBlk;
      _bt = bt;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void next() {
    if (!canAdvance) return;
    if (_bt + 1 < _block.beats.length) {
      _go(_blk, _bt + 1);
    } else if (_blk + 1 < widget.spec.blocks.length) {
      _go(_blk + 1, 0);
    } else {
      widget.onFinish?.call();
    }
  }

  void prev() {
    if (_bt > 0) {
      _go(_blk, _bt - 1);
    } else if (_blk > 0) {
      _go(_blk - 1, widget.spec.blocks[_blk - 1].beats.length - 1);
    } else {
      widget.onBack?.call();
    }
  }

  void _pick(int i) {
    final p = _beat.predict!;
    setState(() {
      _last[_id] = i;
      if (i == p.answer) {
        _solved.add(_id);
      } else {
        (_wrong[_id] ??= {}).add(i);
      }
    });
  }

  String get _bubble {
    final b = _beat;
    if (b.kind == CausalBeatKind.predict) {
      final p = b.predict!;
      if (_solved.contains(_id)) return p.right;
      final l = _last[_id];
      if (l != null && p.reactions[l].isNotEmpty) return p.reactions[l];
    }
    return b.text;
  }

  /// 지금 왼쪽에 둘 장치(이 블록에서 가장 최근에 나온 것)
  Widget? _visual(Color accent, bool rm) {
    for (var i = _bt; i >= 0; i--) {
      final b = _block.beats[i];
      if (b.whatIf != null) {
        final id = '$_blk:$i';
        return CausalWhatIfCard(
          key: ValueKey('causal-whatif-$id'),
          spec: b.whatIf!,
          reduceMotion: rm,
          accent: accent,
          onGoal: () {
            if (i == _bt && !_goal.contains(id)) setState(() => _goal.add(id));
          },
        );
      }
      if (b.contrast != null) return CausalContrastCard(key: ValueKey('causal-contrast-$_blk:$i'), spec: b.contrast!, reduceMotion: rm, accent: accent);
      if (b.motion != null) return CausalMotionView(key: ValueKey('causal-motion-$_blk'), spec: b.motion!, reduceMotion: rm, accent: accent, height: 120);
    }
    return null;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(widget.spec.accent);
    final rm = causalReduceMotion(context, widget.reduceMotion);
    final b = _beat;
    final visual = _visual(accent, rm);
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _header(accent),
            const SizedBox(height: 6),
            Expanded(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  flex: 11,
                  child: SingleChildScrollView(
                    key: const ValueKey('causal-stage'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (visual != null) ...[visual, const SizedBox(height: 8)],
                      if (_block.chain != null)
                        CausalChainCard(
                          key: ValueKey('causal-chain-$_blk'),
                          spec: _block.chain!,
                          revealed: revealed,
                          accent: accent,
                          reduceMotion: rm,
                        ),
                    ]),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(flex: 9, child: _talk(accent, b)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _header(Color accent) => Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(14)),
          child: Text(widget.spec.badge, style: causalText(13.5, weight: FontWeight.w900, color: Colors.white, height: 1.2)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text('${_blk + 1}. ${_block.title}',
              key: const ValueKey('causal-block-title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: causalText(15.5, weight: FontWeight.w900, height: 1.2)),
        ),
        for (var i = 0; i < widget.spec.blocks.length; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: i == _blk ? 18 : 8,
            height: 8,
            decoration: BoxDecoration(color: i <= _blk ? accent : CausalColors.line, borderRadius: BorderRadius.circular(4)),
          ),
        const SizedBox(width: 8),
        Text('${_flatIndex + 1} / $_total',
            key: const ValueKey('causal-beat-counter'), style: causalText(13, weight: FontWeight.w800, color: CausalColors.inkSoft, height: 1.2)),
      ]);

  Widget _talk(Color accent, CausalBeat b) {
    final predict = b.kind == CausalBeatKind.predict ? b.predict : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (b.tag != null || predict != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(color: CausalColors.tint(accent, .18), borderRadius: BorderRadius.circular(12)),
                  child: Text(b.tag ?? '먼저 예상해 봐요', style: causalText(12.5, weight: FontWeight.w900, color: accent, height: 1.3)),
                ),
              ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Avatar(asset: widget.avatarAsset, accent: accent),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: causalReduceMotion(context, widget.reduceMotion) ? Duration.zero : const Duration(milliseconds: 220),
                  child: Container(
                    key: ValueKey('causal-bubble-$_id-${_last[_id]}-${_solved.contains(_id)}'),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CausalColors.line, width: 1.4),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text('호롱이', style: causalText(12, weight: FontWeight.w900, color: accent, height: 1.2)),
                      Text(_bubble, key: const ValueKey('causal-bubble'), style: causalText(16, weight: FontWeight.w600, height: 1.45)),
                    ]),
                  ),
                ),
              ),
            ]),
            if (predict != null) ...[
              const SizedBox(height: 8),
              Text(predict.ask, key: const ValueKey('causal-predict-ask'), style: causalText(15.5, weight: FontWeight.w900)),
              const SizedBox(height: 6),
              CausalPredictChoices(
                spec: predict,
                wrong: _wrong[_id] ?? const {},
                solved: _solved.contains(_id),
                accent: accent,
                onPick: _pick,
              ),
            ],
            if (b.kind == CausalBeatKind.interact && !_goal.contains(_id))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  Icon(Icons.touch_app_rounded, color: accent, size: 20),
                  const SizedBox(width: 6),
                  Expanded(child: Text('왼쪽 카드를 직접 움직여 봐요', key: const ValueKey('causal-interact-hint'), style: causalText(14, weight: FontWeight.w800, color: accent))),
                ]),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 6),
      Row(children: [
        SizedBox(
          width: 100,
          child: OutlinedButton(
            key: const ValueKey('causal-prev'),
            onPressed: (_blk == 0 && _bt == 0 && widget.onBack == null) ? null : prev,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), side: BorderSide(color: accent, width: 1.6), shape: const StadiumBorder()),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text('◀ 이전', maxLines: 1, softWrap: false, style: causalText(14, weight: FontWeight.w900, color: accent))),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _NextButton(
            key: const ValueKey('causal-next'),
            label: _isLast ? '개념 끝!' : (b.next ?? '다음'),
            enabled: canAdvance,
            accent: accent,
            reduceMotion: causalReduceMotion(context, widget.reduceMotion),
            onTap: next,
          ),
        ),
      ]),
    ]);
  }
}

/// 「다음」 단추: 누르면 살짝 눌렸다가(크기) 글이 옆으로 밀린다. 움직임 줄이기면 그대로.
class _NextButton extends StatefulWidget {
  const _NextButton({super.key, required this.label, required this.enabled, required this.accent, required this.reduceMotion, required this.onTap});

  final String label;
  final bool enabled;
  final Color accent;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  State<_NextButton> createState() => _NextButtonState();
}

class _NextButtonState extends State<_NextButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.enabled ? widget.accent : CausalColors.line;
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: widget.enabled ? (_) => setState(() => _down = false) : null,
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedScale(
        scale: _down && !widget.reduceMotion ? .96 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(24)),
          child: AnimatedSwitcher(
            duration: widget.reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
            transitionBuilder: (child, a) => SlideTransition(position: Tween(begin: const Offset(.25, 0), end: Offset.zero).animate(a), child: FadeTransition(opacity: a, child: child)),
            child: Text('${widget.label}  ▶',
                key: ValueKey(widget.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: causalText(15.5, weight: FontWeight.w900, color: widget.enabled ? Colors.white : CausalColors.inkSoft, height: 1.2)),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.asset, required this.accent});

  final String asset;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(shape: BoxShape.circle, color: CausalColors.tint(accent, .2), border: Border.all(color: accent, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(asset, fit: BoxFit.cover, errorBuilder: (_, _, _) => Icon(Icons.emoji_nature_rounded, color: accent)),
      );
}
