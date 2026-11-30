import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum HubHapticKind { selection, light, medium }

/// Compact in-world tap target: haptic + 0.92→1.0 bounce (120ms).
class HubTapObject extends StatefulWidget {
  const HubTapObject({
    super.key,
    required this.onTap,
    required this.child,
    this.haptic = HubHapticKind.selection,
    this.enabled = true,
    this.borderRadius,
  });

  final VoidCallback? onTap;
  final Widget child;
  final HubHapticKind haptic;
  final bool enabled;
  final BorderRadius? borderRadius;

  @override
  State<HubTapObject> createState() => _HubTapObjectState();
}

class _HubTapObjectState extends State<HubTapObject>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  Future<void> _fireHaptic() async {
    switch (widget.haptic) {
      case HubHapticKind.selection:
        await HapticFeedback.selectionClick();
      case HubHapticKind.light:
        await HapticFeedback.lightImpact();
      case HubHapticKind.medium:
        await HapticFeedback.mediumImpact();
    }
  }

  Future<void> _onTap() async {
    if (!widget.enabled || widget.onTap == null) return;
    widget.onTap!();
    if (!mounted) return;
    await _fireHaptic();
    if (!mounted) return;
    await _bounce.forward(from: 0);
    if (mounted) _bounce.reset();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounce,
      builder: (context, child) {
        final t = _bounce.value;
        final scale = t <= 0.5
            ? 1.0 - 0.08 * (t / 0.5)
            : 0.92 + 0.08 * ((t - 0.5) / 0.5);
        return Transform.scale(scale: scale, child: child);
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.enabled ? _onTap : null,
          borderRadius: widget.borderRadius,
          splashColor: const Color(0x33FFFFFF),
          highlightColor: const Color(0x1AFFFFFF),
          child: widget.child,
        ),
      ),
    );
  }
}
