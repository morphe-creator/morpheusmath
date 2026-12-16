/// 오른쪽 패널의 단계 진행: 데이터([DialogueBeat])와 표시([StepDialoguePanel])를 분리한다.
///
/// 폰은 「다음」으로 현재 단계 카드 한 장만 보여 주고, 직전 대사는 한 줄로만 남긴다.
/// 태블릿(짧은 변 ≥ 600dp)은 메신저처럼 대화가 아래로 쌓이는 로그로 보여 주며,
/// 선택지·다시 고르기 같은 행동 버튼은 로그 하단에 고정한다.
/// 입체 대화 스택은 쓰지 않는다. 표시만 바꿔도 되도록 [DialogueBeat] 목록은 그대로 둔다.
library;

import 'package:flutter/material.dart';
import 'common.dart';

/// 패널에 올라가는 한 단계(장면 문장, 호롱 질문, 선택지, 반응 등). 표시 방식과 무관한 데이터.
class DialogueBeat {
  const DialogueBeat({
    required this.id,
    required this.builder,
    this.actions,
    this.canAdvance = true,
    this.advanceLabel = '다음',
    this.previewLine,
  });

  final String id;

  /// 대화 카드(문장, 호롱 말, 반응 등)를 만든다. [focused]는 지금 단계이면 true.
  /// 나중에 다른 표시로 바꿀 때를 위해 인자를 남겨 둔다.
  final Widget Function(BuildContext context, {required bool focused}) builder;

  /// 선택지·다시 고르기처럼 사용자가 누르는 행동. 태블릿에서는 로그 하단에 고정하고,
  /// 폰에서는 현재 카드 아래에 붙인다. 없으면 [canAdvance]일 때 「다음」을 쓴다.
  final Widget Function(BuildContext context, {required bool focused})? actions;

  /// true면 하단에 「다음」 버튼을 보여 다음 단계로 넘어갈 수 있다.
  final bool canAdvance;
  final String advanceLabel;

  /// 이 단계가 지나간 뒤, 다음 카드 위에 한 줄로 남길 짧은 요약(폰).
  final String? previewLine;
}

/// 폰: 현재 [index] 카드만. 태블릿: 0..이미 본 단계까지 메신저 로그로 쌓고 행동은 하단 고정.
class StepDialoguePanel extends StatefulWidget {
  const StepDialoguePanel({
    super.key,
    required this.beats,
    required this.index,
    this.onAdvance,
    this.header,
    this.threadId,
    this.advanceKey = 'dialogue-advance',
    this.previousKey = 'dialogue-previous-line',
    this.titleHint,
  });

  final List<DialogueBeat> beats;
  final int index;
  final VoidCallback? onAdvance;
  final Widget? header;

  /// 장면·문항이 바뀌면 로그를 처음부터 다시 쌓는다.
  final String? threadId;
  final String advanceKey;
  final String previousKey;

  /// 태블릿 메신저 로그 상단을 채우는 장면 안내 한 줄.
  final String? titleHint;

  @override
  State<StepDialoguePanel> createState() => _StepDialoguePanelState();
}

class _StepDialoguePanelState extends State<StepDialoguePanel> {
  final _scroll = ScrollController();
  late int _shown;
  late String? _thread;
  int? _arrive;

  @override
  void initState() {
    super.initState();
    _shown = widget.index;
    _thread = widget.threadId;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StepDialoguePanel old) {
    super.didUpdateWidget(old);
    if (widget.threadId != _thread) {
      _thread = widget.threadId;
      _shown = widget.index;
      _arrive = null;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      return;
    }
    if (widget.beats.isEmpty) return;
    final last = widget.beats.length - 1;
    final target = widget.index.clamp(0, last);
    final nextShown = target > _shown ? target : (last > _shown && target >= last ? last : _shown);
    if (nextShown > _shown) {
      _arrive = nextShown;
      _shown = nextShown;
      _scrollToLatest();
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(0, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.beats.isEmpty) return const SizedBox.shrink();
    final b = ElemKoBreak.of(context);
    if (b.isTablet) return _tablet(context, b);
    return _phone(context, b);
  }

  Widget _phone(BuildContext context, ElemKoBreak b) {
    final i = widget.index.clamp(0, widget.beats.length - 1);
    final beat = widget.beats[i];
    final prev = i > 0 ? widget.beats[i - 1] : null;
    final prevLine = prev?.previewLine?.trim();
    final actions = _actionBar(context, b, beat);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.header != null) ...[widget.header!, SizedBox(height: b.spaceSm)],
      if (prevLine != null && prevLine.isNotEmpty) ...[
        Text(
          prevLine,
          key: ValueKey(widget.previousKey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: kStyle(b.type(13), color: kSubText, weight: FontWeight.w600, height: 1.25),
        ),
        SizedBox(height: b.spaceSm),
      ],
      Expanded(
        child: Align(
          alignment: Alignment.topCenter,
          child: beat.builder(context, focused: true),
        ),
      ),
      if (widget.beats.length > 1) ...[
        SizedBox(height: b.spaceSm),
        _Dots(count: widget.beats.length, index: i),
      ],
      if (actions != null) ...[SizedBox(height: b.spaceSm), actions],
    ]);
  }

  Widget _tablet(BuildContext context, ElemKoBreak b) {
    final last = widget.beats.length - 1;
    final current = widget.index.clamp(0, last);
    final shown = _shown.clamp(0, last);
    final actions = _actionBar(context, b, widget.beats[current]);
    final count = shown + 1;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.header != null || (widget.titleHint != null && widget.titleHint!.isNotEmpty)) ...[
        _titleCard(b),
        SizedBox(height: b.spaceSm),
      ],
      Expanded(
        child: SingleChildScrollView(
          key: const ValueKey('dialogue-log'),
          controller: _scroll,
          reverse: true,
          padding: EdgeInsets.only(bottom: b.spaceSm),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // SingleChildScrollView(reverse: true)는 마지막 자식을 아래에 두므로,
            // 시간 순(오래된 것 → 최신)으로 쌓아 최신이 버튼 바로 위에 오게 한다.
            for (var i = 0; i < count; i++)
              Padding(
                key: ValueKey('dialogue-log-${widget.beats[i].id}'),
                padding: EdgeInsets.only(top: b.spaceSm),
                child: _LogArrival(
                  animate: _arrive == i,
                  child: widget.beats[i].builder(context, focused: i == current),
                ),
              ),
          ]),
        ),
      ),
      if (actions != null)
        Material(
          color: kBg,
          child: Padding(
            padding: EdgeInsets.only(top: b.spaceSm),
            child: actions,
          ),
        ),
    ]);
  }

  Widget _titleCard(ElemKoBreak b) {
    return SoftCard(
      key: const ValueKey('dialogue-title-card'),
      color: const Color(0xFFFFFDF6),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: b.isTightTablet ? 8 : 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.header != null) widget.header!,
        if (widget.titleHint != null && widget.titleHint!.isNotEmpty) ...[
          if (widget.header != null) SizedBox(height: b.spaceSm),
          Text(
            widget.titleHint!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: kStyle(b.type(16), color: kSubText, weight: FontWeight.w600, height: 1.3),
          ),
        ],
      ]),
    );
  }

  Widget? _actionBar(BuildContext context, ElemKoBreak b, DialogueBeat beat) {
    final custom = beat.actions;
    if (custom != null) return custom(context, focused: true);
    if (!beat.canAdvance || widget.onAdvance == null) return null;
    return Align(
      alignment: Alignment.centerRight,
      child: BigButton(
        key: ValueKey(widget.advanceKey),
        minHeight: b.buttonH,
        color: kGreen,
        borderColor: const Color(0xFF2B7A43),
        onTap: widget.onAdvance,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(beat.advanceLabel, style: kStyle(b.type(20), color: Colors.white, weight: FontWeight.w800)),
          const SizedBox(width: 4),
          Icon(Icons.arrow_forward_rounded, color: Colors.white, size: b.icon),
        ]),
      ),
    );
  }
}

class _LogArrival extends StatefulWidget {
  const _LogArrival({required this.child, required this.animate});
  final Widget child;
  final bool animate;
  @override
  State<_LogArrival> createState() => _LogArrivalState();
}

class _LogArrivalState extends State<_LogArrival> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void didUpdateWidget(_LogArrival old) {
    super.didUpdateWidget(old);
    if (widget.animate && !old.animate) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(curved),
        child: widget.child,
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});
  final int count;
  final int index;
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (var i = 0; i < count; i++)
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == index ? kGreen : const Color(0xFFE0CBA8),
          ),
        ),
    ]);
  }
}
