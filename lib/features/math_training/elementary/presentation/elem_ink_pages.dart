/// 연습장 여러 쪽: 한 문제에서 쪽을 더하고 오가며 쓴다.
///
/// 쪽마다 [ElemInkController] 를 따로 두므로 되돌리기 · 다시하기 · 지우기는 지금 쪽에만 적용된다.
/// 필기 그리기 · 지우개 · 툴바는 기존 [ElemScratchPad] · [ElemInkToolbar] 를 그대로 쓴다.
/// 문항이 바뀌면 [ElemInkPages.reset] 으로 한 쪽만 남기고 모두 지운다(저장하지 않는다).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scratch_pad.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_tap_feedback.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemInkPages extends ChangeNotifier {
  ElemInkPages({this.maxPages = 10}) : _pages = [ElemInkController()];

  /// 한 문제에서 만들 수 있는 쪽 수 상한(메모리 · 화면 정리용).
  final int maxPages;
  final List<ElemInkController> _pages;
  var _index = 0;

  List<ElemInkController> get pages => List.unmodifiable(_pages);
  int get count => _pages.length;
  int get index => _index;
  ElemInkController get current => _pages[_index];
  bool get canAdd => _pages.length < maxPages;
  bool get hasPrev => _index > 0;
  bool get hasNext => _index < _pages.length - 1;

  /// 어느 쪽이든 필기가 있는지.
  bool get hasInk => _pages.any((p) => p.hasInk);

  /// 맨 뒤에 새 쪽을 붙이고 그 쪽으로 간다. 상한이면 false.
  bool addPage() {
    if (!canAdd) return false;
    _pages.add(ElemInkController());
    _index = _pages.length - 1;
    notifyListeners();
    return true;
  }

  void goTo(int i) {
    final next = i.clamp(0, _pages.length - 1);
    if (next == _index) return;
    _index = next;
    notifyListeners();
  }

  void prev() => goTo(_index - 1);
  void next() => goTo(_index + 1);

  /// 문항이 바뀔 때: 한 쪽만 남기고 모두 비운다.
  void reset() {
    for (var i = 1; i < _pages.length; i++) {
      _pages[i].dispose();
    }
    _pages.removeRange(1, _pages.length);
    _pages.first.reset();
    _index = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final p in _pages) {
      p.dispose();
    }
    super.dispose();
  }
}

/// 쪽 넘김이 있는 연습장. 위에 [‹] 1 / 3쪽 [›] [＋ 쪽] 과 필기 도구, 아래에 종이.
class ElemPagedScratchPad extends StatefulWidget {
  const ElemPagedScratchPad({
    super.key,
    this.pages,
    this.enabled = true,
    this.showTools = true,
    this.surfaceKey = const ValueKey('elem-pad-ink'),
  });

  final ElemInkPages? pages;
  final bool enabled;
  final bool showTools;
  final Key surfaceKey;

  @override
  State<ElemPagedScratchPad> createState() => ElemPagedScratchPadState();
}

class ElemPagedScratchPadState extends State<ElemPagedScratchPad> {
  ElemInkPages? _owned;

  ElemInkPages get pages => widget.pages ?? (_owned ??= ElemInkPages());

  @override
  void didUpdateWidget(covariant ElemPagedScratchPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pages != widget.pages && widget.pages != null) {
      _owned?.dispose();
      _owned = null;
    }
  }

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  ButtonStyle _pageStyle({bool active = false}) =>
      elemInkToolStyle(active: active).copyWith(
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(32, 32)),
      );

  Widget _pageControls(ElemInkPages p) {
    return Row(
      key: const ValueKey('elem-pad-pages'),
      mainAxisSize: MainAxisSize.min,
      children: [
        ElemTapScale(
          child: TextButton(
            key: const ValueKey('elem-pad-prev'),
            style: _pageStyle(),
            onPressed: widget.enabled && p.hasPrev ? p.prev : null,
            child: const Text('‹'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '${p.index + 1} / ${p.count}쪽',
            key: const ValueKey('elem-pad-page-label'),
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        ElemTapScale(
          child: TextButton(
            key: const ValueKey('elem-pad-next'),
            style: _pageStyle(),
            onPressed: widget.enabled && p.hasNext ? p.next : null,
            child: const Text('›'),
          ),
        ),
        const SizedBox(width: 4),
        ElemTapScale(
          child: TextButton(
            key: const ValueKey('elem-pad-add'),
            style: _pageStyle(active: true),
            onPressed: widget.enabled && p.canAdd ? p.addPage : null,
            child: const Text('＋ 쪽'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = pages;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final ink = p.current;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showTools)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ElemInkToolbar(
                  controller: ink,
                  enabled: widget.enabled,
                  leading: [_pageControls(p), const SizedBox(width: 8)],
                ),
              ),
            Expanded(
              child: ElemScratchPad(
                key: ValueKey('elem-scratch-page-${p.index}'),
                controller: ink,
                showTools: false,
                enabled: widget.enabled,
                surfaceKey: widget.surfaceKey,
              ),
            ),
          ],
        );
      },
    );
  }
}
