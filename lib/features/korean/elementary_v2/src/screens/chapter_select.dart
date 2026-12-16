/// 챕터 고르기 화면 — 학년·학기 탭 + 단원 카드(다 했어요 / 놀러 가기 / 잠김).
/// 폰 가로는 3열 2줄을 한 화면에, 폰 세로는 2열 스크롤, 태블릿은 그림을 크게 3열 2줄.
library;

import 'package:flutter/material.dart';
import '../art/scenes.dart';
import '../data/chapter.dart';
import '../data/course.dart';
import '../data/models.dart';
import '../widgets/common.dart';

class ChapterSelectScreen extends StatefulWidget {
  const ChapterSelectScreen({
    super.key,
    this.completed = const <String>{},
    this.onOpen,
    this.unlockAll = false,
    this.initialTerm = 0,
    this.onTermChanged,
    this.terms = kElemKoTerms,
    this.topBar,
    this.soundButton,
  });

  /// 맨 위에 얹는 막대(학년군 바꾸기 등). 없으면 그리지 않는다.
  final Widget? topBar;
  final Widget? soundButton;

  /// 완료한 챕터 id.
  final Set<String> completed;
  final ValueChanged<ElemKoChapter>? onOpen;
  final bool unlockAll;
  final int initialTerm;
  final ValueChanged<int>? onTermChanged;
  final List<ElemKoTerm> terms;

  @override
  State<ChapterSelectScreen> createState() => _ChapterSelectScreenState();
}

class _ChapterSelectScreenState extends State<ChapterSelectScreen> {
  late int _term = widget.initialTerm.clamp(0, widget.terms.length - 1);
  String? _lockedHint;
  String? _shakeId;
  int _shakes = 0;

  int get _doneCount => [for (final t in widget.terms) ...t.chapters].where((c) => widget.completed.contains(c.id)).length;
  int get _total => widget.terms.fold(0, (n, t) => n + t.chapters.length);

  void _selectTerm(int i) {
    setState(() {
      _term = i;
      _lockedHint = null;
    });
    widget.onTermChanged?.call(i);
  }

  void _tap(ElemKoTerm term, int index, ElemKoUnitState state) {
    if (state == ElemKoUnitState.locked) {
      final prev = term.chapters[index - 1];
      setState(() {
        _lockedHint = '앞 단원 「${prev.title}」을 마치면 열려요!';
        _shakeId = term.chapters[index].id;
        _shakes++;
      });
      return;
    }
    setState(() => _lockedHint = null);
    widget.onOpen?.call(term.chapters[index]);
  }

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    final pad = b.isPhoneLandscape ? 10.0 : (b.isTablet ? 24.0 : 14.0);
    return ColoredBox(
      key: const ValueKey('chapter-select'),
      color: kBg,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(pad, b.isPhoneLandscape ? 4 : (b.isTablet ? 14 : 8), pad, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (widget.topBar != null) ...[widget.topBar!, SizedBox(height: b.isPhoneLandscape ? 4 : 8)],
            _header(b),
            SizedBox(height: b.isPhoneLandscape ? 4 : (b.isTablet ? 12 : 8)),
            _tabs(b),
            SizedBox(height: b.isPhoneLandscape ? 6 : (b.isTablet ? 14 : 10)),
            Expanded(child: Stack(children: [
              Positioned.fill(child: _grid(b, widget.terms[_term])),
              if (_lockedHint != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: b.isPhoneLandscape ? 6 : 16,
                  child: Center(child: RevealFx(key: ValueKey(_lockedHint), child: _hint(b, _lockedHint!))),
                ),
            ])),
          ]),
        ),
      ),
    );
  }

  Widget _header(ElemKoBreak b) {
    return Row(children: [
      HorongAvatar(size: b.isPhoneLandscape ? 30 : (b.isTablet ? 52 : 38)),
      SizedBox(width: b.spaceSm),
      Expanded(
        child: Text('국어 그림책 놀이', key: const ValueKey('select-title'), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: kStyle(b.isPhoneLandscape ? 18 : (b.isTablet ? 28 : 21), weight: FontWeight.w800, height: 1.2)),
      ),
      if (widget.soundButton != null) widget.soundButton!,
      SizedBox(width: b.spaceSm),
      Container(
        key: const ValueKey('select-progress'),
        padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 16 : 10, vertical: b.isTablet ? 6 : 3),
        decoration: BoxDecoration(color: kSunSoft, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFF2C66D), width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.star_rounded, color: const Color(0xFFF2A33B), size: b.isTablet ? 26 : 18),
          const SizedBox(width: 4),
          Text('$_doneCount / $_total', style: kStyle(b.isPhoneLandscape ? 14 : (b.isTablet ? 20 : 16), color: const Color(0xFF8A5A00), height: 1.2)),
        ]),
      ),
    ]);
  }

  Widget _tabs(ElemKoBreak b) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (var i = 0; i < widget.terms.length; i++) ...[
          _tab(b, i),
          if (i < widget.terms.length - 1) SizedBox(width: b.isTablet ? 12 : 8),
        ],
      ]),
    );
  }

  Widget _tab(ElemKoBreak b, int i) {
    final t = widget.terms[i];
    final active = i == _term;
    final done = t.chapters.where((c) => widget.completed.contains(c.id)).length;
    final fs = b.isPhoneLandscape ? 14.0 : (b.isTablet ? 19.0 : 15.0);
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        key: ValueKey('term-tab-${t.code}'),
        onTap: () => _selectTerm(i),
        child: PressScale(child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: BoxConstraints(minHeight: b.isPhoneLandscape ? 36 : (b.isTablet ? 52 : 44)),
          padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 20 : 12, vertical: b.isPhoneLandscape ? 4 : 8),
          decoration: BoxDecoration(
            color: active ? kGreen : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: active ? kGreen : const Color(0xFFE8D6B5), width: 2),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(t.label, style: kStyle(fs, color: active ? Colors.white : kText, weight: FontWeight.w800, height: 1.2)),
            const SizedBox(width: 6),
            Text('$done/${t.chapters.length}', style: kStyle(fs * 0.85, color: active ? const Color(0xFFDDF5D8) : kSubText, height: 1.2)),
          ]),
        )),
      ),
    );
  }

  Widget _grid(ElemKoBreak b, ElemKoTerm term) {
    return LayoutBuilder(builder: (context, c) {
      final gap = b.isPhoneLandscape ? 8.0 : (b.isTablet ? 16.0 : 10.0);
      final w = c.maxWidth;
      final cols = w >= 600 ? 3 : 2;
      final rows = (term.chapters.length / cols).ceil();
      final cardW = (w - gap * (cols - 1)) / cols;
      final ts = MediaQuery.textScalerOf(context).scale(10) / 10;
      final fitH = (c.maxHeight - gap * (rows - 1) - 8) / rows;
      // 가로 화면은 두 줄이 한 화면에 들어가게, 세로·좁은 화면은 그림 + 글 높이로 잡고 스크롤.
      final double cardH;
      if (b.isLandscape && fitH >= (b.isTablet ? 200 : 110)) {
        cardH = fitH;
      } else {
        cardH = cardW / 1.6 + (b.isTablet ? 110 : 84) * ts;
      }
      return SingleChildScrollView(
        key: ValueKey('unit-grid-${term.code}'),
        padding: const EdgeInsets.only(bottom: 8),
        child: Wrap(spacing: gap, runSpacing: gap, children: [
          for (var i = 0; i < term.chapters.length; i++)
            SizedBox(
              width: cardW,
              height: cardH,
              // 누르면 살짝 눌리고, 잠긴 카드는 좌우로 한 번 흔들린다.
              child: ShakeFx(
                trigger: _shakeId == term.chapters[i].id ? _shakes : null,
                child: PressScale(
                  scale: 0.97,
                  child: _UnitCard(
                    chapter: term.chapters[i],
                    state: elemKoUnitState(term, i, widget.completed, unlockAll: widget.unlockAll),
                    onTap: () => _tap(term, i, elemKoUnitState(term, i, widget.completed, unlockAll: widget.unlockAll)),
                  ),
                ),
              ),
            ),
        ]),
      );
    });
  }

  Widget _hint(ElemKoBreak b, String text) {
    return GestureDetector(
      onTap: () => setState(() => _lockedHint = null),
      child: Container(
        key: const ValueKey('select-locked-hint'),
        constraints: const BoxConstraints(maxWidth: 560),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: b.isPhoneLandscape ? 6 : 10),
        decoration: BoxDecoration(
          color: const Color(0xFF4A3426),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.lock_rounded, color: const Color(0xFFFFE08A), size: b.isTablet ? 24 : 18),
          const SizedBox(width: 8),
          Flexible(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: kStyle(b.isPhoneLandscape ? 13 : (b.isTablet ? 18 : 15), color: Colors.white, height: 1.3))),
        ]),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.chapter, required this.state, required this.onTap});
  final ElemKoChapter chapter;
  final ElemKoUnitState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    final locked = state == ElemKoUnitState.locked;
    final done = state == ElemKoUnitState.done;
    final border = done ? kGreen : (locked ? const Color(0xFFDCCDB3) : const Color(0xFFF2A33B));
    return Semantics(
      button: true,
      enabled: !locked,
      label: '${chapter.unitCode} ${chapter.title}, ${_stateLabel(state)}',
      child: GestureDetector(
        key: ValueKey('unit-card-${chapter.unitCode}'),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(b.isPhoneLandscape ? 6 : (b.isTablet ? 12 : 8)),
          decoration: BoxDecoration(
            color: locked ? const Color(0xFFF6EFE2) : Colors.white,
            borderRadius: BorderRadius.circular(b.isTablet ? 24 : 18),
            border: Border.all(color: border, width: done || !locked ? 2.5 : 2),
            boxShadow: locked ? null : const [BoxShadow(color: Color(0x1A6A4A3C), blurRadius: 6, offset: Offset(0, 3))],
          ),
          child: LayoutBuilder(builder: (context, c) {
            final horizontal = c.maxWidth / c.maxHeight >= 1.7;
            final art = _art(b, locked, done);
            final info = _info(b, c, horizontal);
            if (horizontal) {
              final artW = (c.maxWidth * 0.46).clamp(0.0, c.maxHeight * 1.6);
              return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(width: artW, child: art),
                SizedBox(width: b.isPhoneLandscape ? 6 : 10),
                Expanded(child: info),
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: art),
              SizedBox(height: b.isTablet ? 8 : 4),
              // 글 칸은 필요한 만큼만 — 큰 글자 배율에서는 카드 높이의 45% 안에서 줄여 넣는다.
              ConstrainedBox(constraints: BoxConstraints(maxHeight: c.maxHeight * 0.45), child: info),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _art(ElemKoBreak b, bool locked, bool done) {
    final scene = chapter.cover;
    return Stack(fit: StackFit.expand, children: [
      Opacity(
        opacity: locked ? 0.35 : 1,
        child: SceneArt(scene: scene, radius: b.isTablet ? 16 : 12, semanticLabel: '${chapter.title} 그림'),
      ),
      if (locked)
        Center(
          child: Container(
            padding: EdgeInsets.all(b.isTablet ? 12 : 7),
            decoration: const BoxDecoration(color: Color(0xCC4A3426), shape: BoxShape.circle),
            child: Icon(Icons.lock_rounded, color: Colors.white, size: b.isTablet ? 30 : 20),
          ),
        ),
      if (done)
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: RewardIcon(kind: RewardKind.shard, size: b.isTablet ? 40 : 26),
          ),
        ),
    ]);
  }

  Widget _info(ElemKoBreak b, BoxConstraints c, bool horizontal) {
    final titleFs = b.isPhoneLandscape ? 15.0 : (b.isTablet ? 21.0 : 16.0);
    final innerW = horizontal ? (c.maxWidth * 0.54 - 10).clamp(60.0, 600.0) : c.maxWidth;
    final column = SizedBox(
      width: innerW,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('${chapter.unitCode} · ${chapter.unitLabel.split(' ').last}', style: kStyle(titleFs * 0.72, color: kSubText, height: 1.2)),
        SizedBox(height: b.isPhoneLandscape ? 1 : 3),
        Text(chapter.title, key: ValueKey('unit-title-${chapter.unitCode}'), maxLines: 2, overflow: TextOverflow.ellipsis,
            style: kStyle(titleFs, weight: FontWeight.w800, height: 1.2, color: state == ElemKoUnitState.locked ? kSubText : kText)),
        SizedBox(height: b.isPhoneLandscape ? 4 : 6),
        _statePill(b, titleFs),
      ]),
    );
    return Align(
      alignment: horizontal ? Alignment.centerLeft : Alignment.topLeft,
      // 세로 카드에서는 글 높이만큼만 차지해 그림이 남는 자리를 쓴다.
      heightFactor: horizontal ? null : 1,
      child: FittedBox(fit: BoxFit.scaleDown, alignment: horizontal ? Alignment.centerLeft : Alignment.topLeft, child: column),
    );
  }

  Widget _statePill(ElemKoBreak b, double fs) {
    final (bg, fg, icon) = switch (state) {
      ElemKoUnitState.done => (kGreenSoft, kGreen, Icons.check_circle_rounded),
      ElemKoUnitState.open => (kCoralSoft, const Color(0xFFC2541F), Icons.play_circle_fill_rounded),
      ElemKoUnitState.locked => (const Color(0xFFEDE3D1), kSubText, Icons.lock_rounded),
    };
    return Container(
      key: ValueKey('unit-state-${chapter.unitCode}-${state.name}'),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: b.isPhoneLandscape ? 2 : 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: fs, color: fg),
        const SizedBox(width: 4),
        Flexible(child: Text(_stateLabel(state), maxLines: 1, overflow: TextOverflow.ellipsis, style: kStyle(fs * 0.8, color: fg, height: 1.2))),
      ]),
    );
  }
}

String _stateLabel(ElemKoUnitState s) => switch (s) {
      ElemKoUnitState.done => '다 했어요',
      ElemKoUnitState.open => '놀러 가기',
      ElemKoUnitState.locked => '잠겨 있어요',
    };
