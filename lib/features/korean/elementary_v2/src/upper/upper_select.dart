/// 초3~6 국어 단원 고르기 — 학기 탭 + 단원 카드(영역·목표·상태).
library;

import 'package:flutter/material.dart';
import '../widgets/common.dart';
import 'upper_models.dart';

enum UpperUnitState { done, open, locked }

/// 1~2학년과 같은 규칙: 학기 첫 단원은 열려 있고, 앞 단원을 마치면 다음 단원이 열린다.
UpperUnitState upperUnitState(UpperKoTerm term, int index, Set<String> completed, {bool unlockAll = false}) {
  final unit = term.units[index];
  if (completed.contains(unit.id)) return UpperUnitState.done;
  if (unlockAll || index == 0 || completed.contains(term.units[index - 1].id)) return UpperUnitState.open;
  return UpperUnitState.locked;
}

class UpperSelectScreen extends StatefulWidget {
  const UpperSelectScreen({
    super.key,
    required this.terms,
    required this.title,
    this.completed = const <String>{},
    this.onOpen,
    this.unlockAll = false,
    this.initialTerm = 0,
    this.onTermChanged,
    this.topBar,
  });

  final List<UpperKoTerm> terms;
  final String title;
  final Set<String> completed;
  final ValueChanged<UpperKoUnit>? onOpen;
  final bool unlockAll;
  final int initialTerm;
  final ValueChanged<int>? onTermChanged;
  final Widget? topBar;

  @override
  State<UpperSelectScreen> createState() => _UpperSelectScreenState();
}

class _UpperSelectScreenState extends State<UpperSelectScreen> {
  late int _term = widget.initialTerm.clamp(0, widget.terms.length - 1);
  String? _lockedHint;
  String? _shakeId;
  int _shakes = 0;

  int get _done => [for (final t in widget.terms) ...t.units].where((u) => widget.completed.contains(u.id)).length;
  int get _total => widget.terms.fold(0, (n, t) => n + t.units.length);

  void _tap(UpperKoTerm term, int i, UpperUnitState s) {
    if (s == UpperUnitState.locked) {
      setState(() {
        _lockedHint = '앞 단원 「${term.units[i - 1].title}」을 마치면 열려요!';
        _shakeId = term.units[i].id;
        _shakes++;
      });
      return;
    }
    setState(() => _lockedHint = null);
    widget.onOpen?.call(term.units[i]);
  }

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    final pad = b.isPhoneLandscape ? 10.0 : (b.isTablet ? 24.0 : 14.0);
    return ColoredBox(
      key: const ValueKey('upper-select'),
      color: kBg,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(pad, b.isPhoneLandscape ? 4 : (b.isTablet ? 14 : 8), pad, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.topBar != null) ...[widget.topBar!, SizedBox(height: b.isPhoneLandscape ? 4 : 8)],
              _header(b),
              SizedBox(height: b.isPhoneLandscape ? 4 : (b.isTablet ? 12 : 8)),
              _tabs(b),
              SizedBox(height: b.isPhoneLandscape ? 6 : (b.isTablet ? 14 : 10)),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: _grid(b, widget.terms[_term])),
                    if (_lockedHint != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: b.isPhoneLandscape ? 6 : 16,
                        child: Center(
                          child: RevealFx(
                            key: ValueKey(_lockedHint),
                            child: Container(
                              key: const ValueKey('upper-locked-hint'),
                              padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 20 : 14, vertical: b.isTablet ? 12 : 8),
                              decoration: BoxDecoration(color: const Color(0xEE4A3426), borderRadius: BorderRadius.circular(18)),
                              child: Text(
                                _lockedHint!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: kStyle(b.isPhoneLandscape ? 13 : (b.isTablet ? 18 : 15), color: Colors.white, height: 1.3),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(ElemKoBreak b) => Row(
    children: [
      HorongAvatar(size: b.isPhoneLandscape ? 30 : (b.isTablet ? 52 : 38)),
      SizedBox(width: b.spaceSm),
      Expanded(
        child: Text(
          widget.title,
          key: const ValueKey('upper-select-title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: kStyle(b.isPhoneLandscape ? 18 : (b.isTablet ? 28 : 21), weight: FontWeight.w800, height: 1.2),
        ),
      ),
      Container(
        key: const ValueKey('upper-select-progress'),
        padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 16 : 10, vertical: b.isTablet ? 6 : 3),
        decoration: BoxDecoration(
          color: kSunSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF2C66D), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, color: const Color(0xFFF2A33B), size: b.isTablet ? 26 : 18),
            const SizedBox(width: 4),
            Text('$_done / $_total', style: kStyle(b.isPhoneLandscape ? 14 : (b.isTablet ? 20 : 16), color: const Color(0xFF8A5A00), height: 1.2)),
          ],
        ),
      ),
    ],
  );

  Widget _tabs(ElemKoBreak b) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var i = 0; i < widget.terms.length; i++) ...[
          if (i > 0) SizedBox(width: b.isTablet ? 12 : 8),
          Builder(
            builder: (_) {
              final t = widget.terms[i];
              final active = i == _term;
              final done = t.units.where((u) => widget.completed.contains(u.id)).length;
              return Semantics(
                button: true,
                selected: active,
                child: GestureDetector(
                  key: ValueKey('uterm-tab-${t.code}'),
                  onTap: () {
                    setState(() {
                      _term = i;
                      _lockedHint = null;
                    });
                    widget.onTermChanged?.call(i);
                  },
                  child: PressScale(
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: fxReduced(context) ? 0 : 180),
                      curve: Curves.easeOut,
                      constraints: BoxConstraints(minHeight: b.isPhoneLandscape ? 36 : (b.isTablet ? 52 : 44)),
                      padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 20 : 12, vertical: b.isPhoneLandscape ? 4 : 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? kGreen : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: active ? kGreen : const Color(0xFFE8D6B5), width: 2),
                      ),
                      child: Text('${t.label}  $done/${t.units.length}', style: kStyle(b.isPhoneLandscape ? 14 : (b.isTablet ? 19 : 15), color: active ? Colors.white : kText, height: 1.2)),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    ),
  );

  Widget _grid(ElemKoBreak b, UpperKoTerm term) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
        final gap = b.isTablet ? 16.0 : 10.0;
        // 태블릿 3열 2줄은 한 화면에 꽉 차게, 폰은 카드 높이를 고정하고 스크롤.
        final fitRows = (cols == 3 && term.units.length <= 6) ? (c.maxHeight - gap - 8) / 2 : 0.0;
        final extent = fitRows >= 150 ? fitRows : (b.isTablet ? 190.0 : (b.isPhoneLandscape ? 112.0 : 128.0));
        return GridView.builder(
          key: ValueKey('upper-grid-${term.code}'),
          padding: const EdgeInsets.only(bottom: 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: gap, crossAxisSpacing: gap, mainAxisExtent: extent),
          itemCount: term.units.length,
          itemBuilder: (context, i) {
            final s = upperUnitState(term, i, widget.completed, unlockAll: widget.unlockAll);
            // 누르면 살짝 눌리고, 잠긴 카드는 좌우로 한 번 흔들린다.
            return ShakeFx(
              trigger: _shakeId == term.units[i].id ? _shakes : null,
              child: PressScale(
                scale: 0.97,
                child: _UpperCard(unit: term.units[i], state: s, onTap: () => _tap(term, i, s)),
              ),
            );
          },
        );
      },
    );
  }
}

class _UpperCard extends StatelessWidget {
  const _UpperCard({required this.unit, required this.state, required this.onTap});
  final UpperKoUnit unit;
  final UpperUnitState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    final locked = state == UpperUnitState.locked;
    final done = state == UpperUnitState.done;
    final border = done ? kGreen : (locked ? const Color(0xFFDCCDB3) : const Color(0xFFF2A33B));
    final fs = b.isPhoneLandscape ? 15.0 : (b.isTablet ? 21.0 : 16.0);
    final (pillBg, pillFg, icon, label) = switch (state) {
      UpperUnitState.done => (kGreenSoft, kGreen, Icons.check_circle_rounded, '다 했어요'),
      UpperUnitState.open => (kCoralSoft, const Color(0xFFC2541F), Icons.play_circle_fill_rounded, '공부하기'),
      UpperUnitState.locked => (const Color(0xFFEDE3D1), kSubText, Icons.lock_rounded, '잠겨 있어요'),
    };
    return Semantics(
      button: true,
      enabled: !locked,
      label: '${unit.unitCode} ${unit.title}, $label',
      child: GestureDetector(
        key: ValueKey('uunit-card-${unit.unitCode}'),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(b.isPhoneLandscape ? 8 : (b.isTablet ? 16 : 10)),
          decoration: BoxDecoration(
            color: locked ? const Color(0xFFF6EFE2) : Colors.white,
            borderRadius: BorderRadius.circular(b.isTablet ? 24 : 18),
            border: Border.all(color: border, width: 2.5),
            boxShadow: locked ? null : const [BoxShadow(color: Color(0x1A6A4A3C), blurRadius: 6, offset: Offset(0, 3))],
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final content = SizedBox(
                width: c.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${unit.unitCode} · ${unit.semester}학기 ${int.parse(unit.unitCode.substring(4))}단원',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: kStyle(fs * 0.72, color: kSubText, height: 1.2),
                          ),
                        ),
                        if (unit.advancedNote != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: const Color(0xFFF1E4FA), borderRadius: BorderRadius.circular(8)),
                            child: Text('심화 포함', style: kStyle(fs * 0.62, color: const Color(0xFF7B3FA6), height: 1.2)),
                          ),
                      ],
                    ),
                    SizedBox(height: b.isPhoneLandscape ? 2 : 4),
                    Text(
                      unit.title,
                      key: ValueKey('uunit-title-${unit.unitCode}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kStyle(fs * 1.05, weight: FontWeight.w800, height: 1.2, color: locked ? kSubText : kText),
                    ),
                    SizedBox(height: b.isPhoneLandscape ? 3 : 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final d in unit.domains)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                            decoration: BoxDecoration(color: const Color(0xFFE6F0FA), borderRadius: BorderRadius.circular(8)),
                            child: Text(d.label, style: kStyle(fs * 0.66, color: const Color(0xFF2E6AA3), height: 1.3)),
                          ),
                      ],
                    ),
                    if (b.isTablet) ...[
                      const SizedBox(height: 8),
                      Text(
                        unit.goal,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: kStyle(fs * 0.74, color: kSubText, weight: FontWeight.w600, height: 1.35),
                      ),
                    ],
                    SizedBox(height: b.isPhoneLandscape ? 4 : 8),
                    Container(
                      key: ValueKey('uunit-state-${unit.unitCode}-${state.name}'),
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: b.isPhoneLandscape ? 2 : 4),
                      decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: fs, color: pillFg),
                          const SizedBox(width: 4),
                          Text(label, style: kStyle(fs * 0.8, color: pillFg, height: 1.2)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
              return Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: content),
              );
            },
          ),
        ),
      ),
    );
  }
}
