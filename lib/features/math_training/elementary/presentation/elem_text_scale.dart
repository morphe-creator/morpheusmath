/// 초등·중등 학습소 개념·문제 화면의 왼쪽·오른쪽 글자 크기.
///
/// 배율은 기기 [SharedPreferences]에 저장한다. 진도 키(`elem_course_v1:`)와는
/// 다른 `elem_ui_v1:` 접두를 써서 진도·별·점수와 섞이지 않는다.
/// 화면은 [ElemTextScaleHost]가 배율을 읽고, [ElemTextScalePane]이 해당 패널에만
/// 적용한다. 분수·근호·순환소수·지수는 둘레 글의 [TextStyle]과 [MediaQuery]
/// 글자 배율을 따르므로 같은 배율로 함께 커진다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 왼쪽 칠판·문항 / 오른쪽 호롱 대화.
enum ElemTextScaleSide { left, right }

/// 배율 단계와 저장 키.
abstract final class ElemTextScale {
  /// 0.7 ~ 1.6, 기본 1.0. 0.7은 기본(1.0)보다 한 단계 더 줄일 수 있는 A− 하한.
  static const List<double> steps = [0.7, 0.85, 1.0, 1.2, 1.4, 1.6];
  static const double normal = 1.0;

  static const String _prefix = 'elem_ui_v1';
  static const String leftKey = '$_prefix:text_scale_left';
  static const String rightKey = '$_prefix:text_scale_right';

  static String keyFor(ElemTextScaleSide side) =>
      side == ElemTextScaleSide.left ? leftKey : rightKey;

  /// 가장 가까운 단계로 맞춘다. 값이 없으면 1.0.
  static double sanitize(double? value) {
    if (value == null || value.isNaN || value.isInfinite) return normal;
    var best = steps.first;
    var dist = (value - best).abs();
    for (final step in steps) {
      final d = (value - step).abs();
      if (d < dist) {
        best = step;
        dist = d;
      }
    }
    return best;
  }

  static bool canDecrease(double value) => sanitize(value) > steps.first + 1e-9;

  static bool canIncrease(double value) => sanitize(value) < steps.last - 1e-9;

  static double decrease(double value) {
    final current = sanitize(value);
    for (var i = steps.length - 1; i >= 0; i--) {
      if (steps[i] < current - 1e-9) return steps[i];
    }
    return steps.first;
  }

  static double increase(double value) {
    final current = sanitize(value);
    for (final step in steps) {
      if (step > current + 1e-9) return step;
    }
    return steps.last;
  }

  static ElemTextScaleController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ElemTextScaleController>();

  static ElemTextScaleController of(BuildContext context) {
    final found = maybeOf(context);
    assert(found != null, 'ElemTextScaleHost 아래에서만 글자 크기를 바꿀 수 있어요.');
    return found!;
  }
}

/// 저장된 값이 없을 때의 기본 배율(과학 v2: 호롱 대사 칸을 한 단계 줄여 시작 · 2026-12-05 t3260u).
/// 사용자가 A− / A+ 로 바꾼 값(저장)이 있으면 그 값이 우선한다. 없으면 기본 1.0.
class ElemTextScaleDefault extends InheritedWidget {
  const ElemTextScaleDefault({super.key, this.left = ElemTextScale.normal, this.right = ElemTextScale.normal, required super.child});
  final double left;
  final double right;

  static ElemTextScaleDefault? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<ElemTextScaleDefault>();

  @override
  bool updateShouldNotify(ElemTextScaleDefault old) => old.left != left || old.right != right;
}

/// 배율을 읽고 자손에게 알린다. [ElemPageScaffold]가 씌운다.
class ElemTextScaleHost extends StatefulWidget {
  const ElemTextScaleHost({super.key, required this.child});

  final Widget child;

  @override
  State<ElemTextScaleHost> createState() => _ElemTextScaleHostState();
}

class _ElemTextScaleHostState extends State<ElemTextScaleHost> {
  double _left = ElemTextScale.normal;
  double _right = ElemTextScale.normal;
  double _defLeft = ElemTextScale.normal;
  double _defRight = ElemTextScale.normal;

  @override
  void initState() {
    super.initState();
    final d = ElemTextScaleDefault.maybeOf(context);
    _defLeft = ElemTextScale.sanitize(d?.left);
    _defRight = ElemTextScale.sanitize(d?.right);
    _left = _defLeft;
    _right = _defRight;
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _left = prefs.getDouble(ElemTextScale.leftKey) == null ? _defLeft : ElemTextScale.sanitize(prefs.getDouble(ElemTextScale.leftKey));
        _right = prefs.getDouble(ElemTextScale.rightKey) == null ? _defRight : ElemTextScale.sanitize(prefs.getDouble(ElemTextScale.rightKey));
      });
    } catch (_) {
      // 저장소를 못 열면(테스트 등) 기본 크기 1.0을 유지한다.
    }
  }

  Future<void> _set(ElemTextScaleSide side, double value) async {
    final next = ElemTextScale.sanitize(value);
    setState(() {
      if (side == ElemTextScaleSide.left) {
        _left = next;
      } else {
        _right = next;
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(ElemTextScale.keyFor(side), next);
    } catch (_) {
      // 화면에 반영된 배율은 유지하고, 저장만 건너뛴다.
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElemTextScaleController(
      left: _left,
      right: _right,
      setScale: _set,
      child: widget.child,
    );
  }
}

/// 현재 왼쪽·오른쪽 배율과 바꾸기 함수.
class ElemTextScaleController extends InheritedWidget {
  const ElemTextScaleController({
    super.key,
    required this.left,
    required this.right,
    required this.setScale,
    required super.child,
  });

  final double left;
  final double right;
  final Future<void> Function(ElemTextScaleSide side, double value) setScale;

  double scale(ElemTextScaleSide side) =>
      side == ElemTextScaleSide.left ? left : right;

  Future<void> decrease(ElemTextScaleSide side) =>
      setScale(side, ElemTextScale.decrease(scale(side)));

  Future<void> increase(ElemTextScaleSide side) =>
      setScale(side, ElemTextScale.increase(scale(side)));

  bool canDecrease(ElemTextScaleSide side) => ElemTextScale.canDecrease(scale(side));

  bool canIncrease(ElemTextScaleSide side) => ElemTextScale.canIncrease(scale(side));

  @override
  bool updateShouldNotify(ElemTextScaleController oldWidget) =>
      left != oldWidget.left || right != oldWidget.right;
}

/// 화면 전체의 기본 글자 배율(호롱 대사 · 개념 본문 · 보기) — 사회 학습 화면이 쓴다(2026-12-05 사용자 요청: 기본 10~15% 줄임).
/// 패널 배율(A− / A+)에 곱해지고, 그림 안 글자는 [ElemExternalFigures] 가 되돌려 그대로 둔다. 없으면 1.0.
/// [chipAtEnd] 가 참이면 상단 바의 「n / m단계」 칩을 오른쪽 끝에 붙인다.
class ElemBaseTextScale extends InheritedWidget {
  const ElemBaseTextScale({super.key, required this.scale, this.chipAtEnd = false, required super.child});
  final double scale;
  final bool chipAtEnd;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ElemBaseTextScale>()?.scale ?? 1.0;
  static bool chipAtEndOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ElemBaseTextScale>()?.chipAtEnd ?? false;

  @override
  bool updateShouldNotify(ElemBaseTextScale old) => scale != old.scale || chipAtEnd != old.chipAtEnd;
}

/// 한 패널에만 글자 배율을 적용한다. 기기 접근성 배율에 패널 배율을 곱한다.
class ElemTextScalePane extends StatelessWidget {
  const ElemTextScalePane({super.key, required this.side, required this.child});

  const ElemTextScalePane.left({Key? key, required Widget child})
      : this(key: key, side: ElemTextScaleSide.left, child: child);

  const ElemTextScalePane.right({Key? key, required Widget child})
      : this(key: key, side: ElemTextScaleSide.right, child: child);

  final ElemTextScaleSide side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final panel = ElemTextScale.maybeOf(context)?.scale(side) ?? ElemTextScale.normal;
    final media = MediaQuery.of(context);
    final combined = media.textScaler.scale(1.0) * panel * ElemBaseTextScale.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(combined)),
      child: child,
    );
  }
}

/// 뒤로가기와 같은 줄에 두는 A− / A+ 단추. 왼쪽·오른쪽을 따로 조절한다.
class ElemTextScaleButtons extends StatelessWidget {
  const ElemTextScaleButtons({super.key, required this.side});

  final ElemTextScaleSide side;

  @override
  Widget build(BuildContext context) {
    final ctrl = ElemTextScale.maybeOf(context);
    final name = side == ElemTextScaleSide.left ? '왼쪽' : '오른쪽';
    final canDown = ctrl?.canDecrease(side) ?? false;
    final canUp = ctrl?.canIncrease(side) ?? false;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ScaleGlyphButton(
          key: ValueKey('elem-scale-${side.name}-down'),
          tooltip: '$name 글자 작게',
          glyph: 'A−',
          large: false,
          onPressed: canDown ? () => unawaited(ctrl!.decrease(side)) : null,
        ),
        _ScaleGlyphButton(
          key: ValueKey('elem-scale-${side.name}-up'),
          tooltip: '$name 글자 크게',
          glyph: 'A+',
          large: true,
          onPressed: canUp ? () => unawaited(ctrl!.increase(side)) : null,
        ),
      ],
    );
  }
}

class _ScaleGlyphButton extends StatelessWidget {
  const _ScaleGlyphButton({
    super.key,
    required this.tooltip,
    required this.glyph,
    required this.large,
    required this.onPressed,
  });

  final String tooltip;
  final String glyph;
  final bool large;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    // 상한(1.6) · 하한(0.7)에 닿은 단추는 흐리게 보이고 눌리지 않는다.
    final color = enabled ? EyChrome.ink : EyChrome.ink.withValues(alpha: 0.28);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Text(
                  glyph,
                  style: TextStyle(
                    color: color,
                    fontSize: large ? 16 : 13,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
