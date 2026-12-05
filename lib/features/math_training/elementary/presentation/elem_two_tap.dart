/// 보기를 두 번 터치해 확정하는 공용 조각(2026-12-05 t3258u · 과학 v2 문제 화면).
///
/// 첫 터치: 그 보기를 강조하고 짧은 안내 「한 번 더 누르면 확정」을 보인다(처음 [kElemTwoTapHintMax] 번만, 횟수는 SharedPreferences).
/// 같은 보기를 다시 터치: 확정하고 채점한다(작은 튀는 애니메이션). 다른 보기를 터치하면 선택만 옮긴다.
/// 화면마다 `twoTapConfirm` 를 켠 곳에서만 쓰며, 기본(끔)은 예전처럼 한 번 터치로 바로 답한다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 안내를 보여 준 횟수를 저장하는 키.
const kElemTwoTapHintKey = 'elem_two_tap_hint_shown';

/// 안내는 처음 이만큼만 보인다.
const kElemTwoTapHintMax = 3;

/// 첫 터치로 강조된 보기 바탕색.
const kElemTwoTapArmedFill = Color(0xFFFFF1B8);

Future<int> elemTwoTapHintCount() async {
  try {
    return (await SharedPreferences.getInstance()).getInt(kElemTwoTapHintKey) ?? 0;
  } catch (_) {
    return 0;
  }
}

Future<void> elemTwoTapHintBump() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setInt(kElemTwoTapHintKey, (p.getInt(kElemTwoTapHintKey) ?? 0) + 1);
  } catch (_) {}
}

/// 두 번 터치 상태(강조된 보기 · 안내). 화면 State 에 섞어 쓴다.
mixin ElemTwoTapState<T extends StatefulWidget> on State<T> {
  /// 첫 터치로 강조된(아직 확정 전) 보기의 이름표.
  Object? tapArmed;

  /// 지금 안내를 보이는 중.
  bool tapHintOn = false;
  int _hintSeen = 0;
  Object? _hintFor;

  void initTwoTap() {
    elemTwoTapHintCount().then((c) {
      if (mounted) _hintSeen = c;
    });
  }

  /// 보기 [key] 를 터치했다. 확정이면 true(그대로 채점하면 된다). 첫 터치 · 다른 보기면 false.
  /// [question] 이 같은 물음에서는 안내를 한 번만 센다.
  bool twoTap(Object key, Object question) {
    if (tapArmed == key) {
      setState(() {
        tapArmed = null;
        tapHintOn = false;
      });
      return true;
    }
    setState(() {
      tapArmed = key;
      if (_hintFor != question) {
        _hintFor = question;
        if (_hintSeen < kElemTwoTapHintMax) {
          _hintSeen++;
          tapHintOn = true;
          elemTwoTapHintBump();
        } else {
          tapHintOn = false;
        }
      }
    });
    return false;
  }

  /// 물음이 바뀌었을 때 강조 · 안내를 지운다(setState 안에서 부른다).
  void twoTapClear() {
    tapArmed = null;
    tapHintOn = false;
  }
}

/// 「한 번 더 누르면 확정」 안내.
class ElemTwoTapHint extends StatelessWidget {
  const ElemTwoTapHint({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Container(
          key: const ValueKey('two-tap-hint'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: kElemTwoTapArmedFill, borderRadius: BorderRadius.circular(999), border: Border.all(color: EyChrome.ink.withValues(alpha: .35))),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.touch_app_rounded, size: 16, color: EyChrome.ink),
            SizedBox(width: 5),
            Text('한 번 더 누르면 확정', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: EyChrome.ink)),
          ]),
        ),
      );
}

/// 확정할 때 한 번 튀는 애니메이션([active] 가 켜질 때마다 처음부터). 모션을 끄면 그냥 보여 준다.
class ElemTwoTapPop extends StatelessWidget {
  const ElemTwoTapPop({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active || ElemPageMotion.off(context)) return child;
    return TweenAnimationBuilder<double>(
      key: const ValueKey('two-tap-pop'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
      builder: (_, t, c) => Transform.scale(scale: 1 + .12 * math.sin(math.pi * t), child: c),
      child: child,
    );
  }
}
