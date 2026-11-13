import 'dart:async';

import 'package:flutter/material.dart';

/// 실험소 책상 실험의 공통 흑설. 귀 없는 SD-B (고양이 귀 없음).
enum LabActorPose { idle, press, recoil }

class LabActorNudge {
  LabActorNudge(this._onTick);

  final VoidCallback _onTick;
  LabActorPose pose = LabActorPose.idle;
  Timer? _timer;

  void nudge() {
    _timer?.cancel();
    pose = LabActorPose.press;
    _onTick();
    _timer = Timer(const Duration(milliseconds: 480), () {
      if (pose != LabActorPose.press) return;
      pose = LabActorPose.idle;
      _onTick();
    });
  }

  void recoil() {
    _timer?.cancel();
    pose = LabActorPose.recoil;
    _onTick();
  }

  void idle() {
    _timer?.cancel();
    pose = LabActorPose.idle;
    _onTick();
  }

  void dispose() => _timer?.cancel();
}

/// 오른쪽 아래. 기구는 왼쪽에 둔다.
class LabActorLayer extends StatelessWidget {
  const LabActorLayer({
    super.key,
    required this.pose,
  });

  final LabActorPose pose;

  static const idleAsset = 'assets/science/heukseol_lab_idle.webp';
  static const pressAsset = 'assets/science/heukseol_lab_press.webp';
  static const recoilAsset = 'assets/science/heukseol_lab_recoil.webp';

  static String assetFor(LabActorPose pose) => switch (pose) {
        LabActorPose.idle => idleAsset,
        LabActorPose.press => pressAsset,
        LabActorPose.recoil => recoilAsset,
      };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final h = (size.height * 0.56).clamp(96.0, 210.0);
        var w = h * 0.78;
        var left = size.width * 0.62;
        final maxW = size.width - left - 4;
        if (w > maxW) w = maxW.clamp(52.0, size.width);
        if (left + w > size.width - 2) {
          left = (size.width - w - 2).clamp(2.0, size.width);
        }
        final top = size.height - h - size.height * 0.04;
        final press = pose == LabActorPose.press;
        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: w,
              height: h,
              child: IgnorePointer(
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOutBack,
                  offset: press ? const Offset(-0.06, 0.02) : Offset.zero,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 120),
                    // Opaque lab SD-B (heukseol_lab_*) — no magenta key, no cat ears.
                    child: ClipRect(
                      child: Image.asset(
                        assetFor(pose),
                        key: ValueKey(pose),
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                        filterQuality: FilterQuality.medium,
                        gaplessPlayback: true,
                        errorBuilder: (context, error, stack) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
