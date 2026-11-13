import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 세로 입력 화면들이 공유하는 방향 잠금.
/// 화면 교체 중에는 세로를 유지하고, 마지막 화면을 나갈 때 가로로 복귀한다.
class AppPortraitLock extends StatefulWidget {
  const AppPortraitLock({super.key, required this.child});

  final Widget child;

  @override
  State<AppPortraitLock> createState() => _AppPortraitLockState();
}

class _AppPortraitLockState extends State<AppPortraitLock> {
  static int _owners = 0;
  static bool _updateScheduled = false;
  static bool _portraitRequested = false;

  static void _scheduleOrientationUpdate() {
    if (_updateScheduled) return;
    _updateScheduled = true;
    // 라우트 교체 시 새 화면의 initState와 이전 화면의 dispose 순서에
    // 관계없이, 이번 프레임의 소유자 변경이 끝난 후 한 번만 적용한다.
    scheduleMicrotask(() {
      _updateScheduled = false;
      final portrait = _owners > 0;
      if (portrait == _portraitRequested) return;
      _portraitRequested = portrait;
      unawaited(
        SystemChrome.setPreferredOrientations(
          portrait
              ? const [DeviceOrientation.portraitUp]
              : const [
                  DeviceOrientation.landscapeLeft,
                  DeviceOrientation.landscapeRight,
                ],
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _owners++;
    _scheduleOrientationUpdate();
  }

  @override
  void dispose() {
    _owners--;
    _scheduleOrientationUpdate();
    super.dispose();
  }

  // 실제 회전은 운영체제에 맡긴다. 회전 대기 중이거나 방향 잠금을
  // 지원하지 않는 창에서도 내용을 강제로 돌리거나 좌표계를 바꾸지 않는다.
  @override
  Widget build(BuildContext context) => widget.child;
}
