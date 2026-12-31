import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/english/presentation/english_horongi_find.dart';

/// Optional observation game; it never modifies lesson progress, assessment
/// scores, currency or rewards. The target is tied to one approved WebP.
class ElemSciHiddenObjectPanel extends StatefulWidget {
  const ElemSciHiddenObjectPanel({
    super.key,
    required this.asset,
    required this.target,
    required this.targetName,
    required this.fallback,
    required this.correctSound,
  });

  final String asset;
  final Rect target;
  final String targetName;
  final Widget fallback;
  final Future<void> Function() correctSound;

  @override
  State<ElemSciHiddenObjectPanel> createState() => _ElemSciHiddenObjectPanelState();
}

class _ElemSciHiddenObjectPanelState extends State<ElemSciHiddenObjectPanel> {
  bool _found = false, _skipped = false, _hint = false, _missed = false;

  @override
  void didUpdateWidget(covariant ElemSciHiddenObjectPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset || oldWidget.target != widget.target || oldWidget.targetName != widget.targetName) {
      _found = _skipped = _hint = _missed = false;
    }
  }

  void _correct() {
    if (_found || _skipped) return;
    setState(() => _found = true);
    unawaited(widget.correctSound().catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final status = _found ? '${widget.targetName} 찾기 성공!' :
      _skipped ? '그림 놀이는 건너뛰었어요.' :
      _hint ? '표시된 곳을 눌러 봐요.' :
      _missed ? '조금 더 살펴봐요.' : '그림 속 ${widget.targetName} 찾기!';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ColoredBox(
            color: const Color(0xFFFFF8EC),
            child: HorongiTargetImage(
              key: const ValueKey('elem-sci-hidden-object-image'),
              asset: widget.asset,
              target: widget.target,
              active: !_found && !_skipped,
              found: _found,
              hint: _hint && !_skipped,
              sceneLabel: '과학 개념 삽화',
              targetLabel: '그림 속 ${widget.targetName}',
              hitKey: const ValueKey('elem-sci-hidden-object-hit'),
              errorFallback: widget.fallback,
              ringKey: const ValueKey('elem-sci-hidden-object-ring'),
              hintRingKey: const ValueKey('elem-sci-hidden-object-hint-ring'),
              onCorrect: _correct,
              onMiss: () { if (!_missed) setState(() => _missed = true); },
            ),
          ),
        ),
        const SizedBox(height: 3),
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            key: ValueKey(_found ? 'elem-sci-hidden-object-correct' : 'elem-sci-hidden-object-status'),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
              color: _found ? const Color(0xFF17645E) : const Color(0xFF4E342E)),
          ),
        ),
        if (!_found && !_skipped)
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              TextButton(
                key: const ValueKey('elem-sci-hidden-object-hint'),
                onPressed: _hint ? null : () => setState(() => _hint = true),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('힌트 보기'),
              ),
              TextButton(
                key: const ValueKey('elem-sci-hidden-object-skip'),
                onPressed: () => setState(() => _skipped = true),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('건너뛰기'),
              ),
            ],
          ),
      ],
    );
  }
}
