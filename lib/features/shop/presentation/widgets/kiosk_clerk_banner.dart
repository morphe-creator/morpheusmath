import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/shop/data/kiosk_clerk_lines.dart';

/// 매점 알바 하나 SD + 말풍선.
class KioskClerkBanner extends StatefulWidget {
  const KioskClerkBanner({
    super.key,
    required this.mood,
    required this.onDismissMood,
    this.useBust = false,
  });

  final KioskClerkMood mood;
  final VoidCallback onDismissMood;

  /// true면 흉상, false면 SD.
  final bool useBust;

  @override
  State<KioskClerkBanner> createState() => _KioskClerkBannerState();
}

class _KioskClerkBannerState extends State<KioskClerkBanner> {
  Timer? _idleTimer;
  late String _line;

  static const _cream = Color(0xFFFFF6E4);
  static const _teal = Color(0xFF2A9D8F);
  static const _navy = Color(0xFF1B3358);

  @override
  void initState() {
    super.initState();
    _line = KioskClerk.pick(widget.mood);
    _syncIdleTimer();
  }

  @override
  void didUpdateWidget(covariant KioskClerkBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      setState(() {
        _line = KioskClerk.pick(widget.mood, previous: _line);
      });
      _syncIdleTimer();
    }
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  void _syncIdleTimer() {
    _idleTimer?.cancel();
    if (widget.mood != KioskClerkMood.idle) return;
    _idleTimer = Timer.periodic(const Duration(seconds: 14), (_) {
      if (!mounted || widget.mood != KioskClerkMood.idle) return;
      setState(() {
        _line = KioskClerk.pick(KioskClerkMood.idle, previous: _line);
      });
    });
  }

  void _onTap() {
    HapticFeedback.selectionClick();
    if (widget.mood != KioskClerkMood.idle) {
      widget.onDismissMood();
      return;
    }
    setState(() {
      _line = KioskClerk.pick(KioskClerkMood.idle, previous: _line);
    });
    _syncIdleTimer();
  }

  @override
  Widget build(BuildContext context) {
    final spriteH = scaled(context, 94);
    final asset = widget.useBust ? KioskClerk.bust : KioskClerk.sd;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _onTap,
          child: SizedBox(
            height: spriteH,
            width: spriteH * 0.46,
            child: Image.asset(
              asset,
              height: spriteH,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        SizedBox(width: scaledSpacing(context, 8)),
        Expanded(
          child: GestureDetector(
            onTap: _onTap,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                scaledSpacing(context, 12),
                scaledSpacing(context, 8),
                scaledSpacing(context, 12),
                scaledSpacing(context, 10),
              ),
              decoration: BoxDecoration(
                color: _cream,
                borderRadius: BorderRadius.circular(scaled(context, 14)),
                border: Border.all(color: _teal.withValues(alpha: 0.7), width: 1.6),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    KioskClerk.name,
                    style: TextStyle(
                      color: _teal,
                      fontWeight: FontWeight.w900,
                      fontSize: scaledFont(context, 12),
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(height: scaledSpacing(context, 3)),
                  Text(
                    _line,
                    style: TextStyle(
                      color: _navy,
                      fontWeight: FontWeight.w700,
                      fontSize: scaledFont(context, 13),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
