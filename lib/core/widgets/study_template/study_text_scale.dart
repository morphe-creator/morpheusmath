/// 공용 학습 템플릿의 글씨 크기(본문 / 왼쪽 / 오른쪽).
///
/// 배율은 기기 [SharedPreferences]의 `study_ui_v1:` 접두 키에 저장한다.
/// 학생 진도 키(`elem_course_v1:` 등)와 섞이지 않는다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_density.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 글씨 크기를 따로 조절하는 칸.
enum StudyTextSide {
  /// 저학년 한 칸 조절(글 전체).
  body,

  /// 고학년 왼쪽(칠판·문항·발문).
  left,

  /// 고학년 오른쪽(설명·보기·해설).
  right,
}

/// 배율 단계·저장 키·계산.
abstract final class StudyTextScale {
  /// 0.85 ~ 1.6, 기본 1.0.
  static const List<double> steps = [0.85, 1.0, 1.2, 1.4, 1.6];
  static const double normal = 1.0;
  static double get min => steps.first;
  static double get max => steps.last;

  static const String prefix = 'study_ui_v1';

  static String keyFor(StudyTextSide side) => '$prefix:text_scale_${side.name}';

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

  /// 「120%」처럼 보여 줄 글자.
  static String percent(double value) => '${(sanitize(value) * 100).round()}%';
}

/// 본문·왼쪽·오른쪽 배율을 들고, 바뀌면 화면과 설정 창에 함께 알린다.
class StudyTextScaleModel extends ChangeNotifier {
  StudyTextScaleModel({bool autoLoad = true}) {
    if (autoLoad) unawaited(load());
  }

  final Map<StudyTextSide, double> _values = {
    for (final s in StudyTextSide.values) s: StudyTextScale.normal,
  };
  var _disposed = false;

  double scale(StudyTextSide side) => _values[side]!;

  /// [mode]가 한 칸(single)이면 어느 칸을 물어도 본문 배율을 돌려준다.
  double effective(StudyTextSide side, StudyTextScaleMode mode) =>
      mode == StudyTextScaleMode.single ? scale(StudyTextSide.body) : scale(side);

  bool canDecrease(StudyTextSide side) => StudyTextScale.canDecrease(scale(side));
  bool canIncrease(StudyTextSide side) => StudyTextScale.canIncrease(scale(side));

  Future<void> decrease(StudyTextSide side) =>
      set(side, StudyTextScale.decrease(scale(side)));

  Future<void> increase(StudyTextSide side) =>
      set(side, StudyTextScale.increase(scale(side)));

  Future<void> reset() async {
    for (final s in StudyTextSide.values) {
      await set(s, StudyTextScale.normal);
    }
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      for (final s in StudyTextSide.values) {
        _values[s] = StudyTextScale.sanitize(prefs.getDouble(StudyTextScale.keyFor(s)));
      }
      notifyListeners();
    } catch (_) {
      // 저장소를 못 열면(일부 시험) 기본 크기 1.0을 유지한다.
    }
  }

  Future<void> set(StudyTextSide side, double value) async {
    final next = StudyTextScale.sanitize(value);
    if (_values[side] != next) {
      _values[side] = next;
      if (!_disposed) notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(StudyTextScale.keyFor(side), next);
    } catch (_) {
      // 화면 배율은 유지하고 저장만 건너뛴다.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// 공용 학습 템플릿 범위: 배치([layout])와 글씨 크기([StudyTextScaleModel]).
/// [StudyShell]이 씌운다.
class StudyScope extends InheritedNotifier<StudyTextScaleModel> {
  const StudyScope({
    super.key,
    required this.layout,
    required StudyTextScaleModel model,
    required super.child,
  }) : super(notifier: model);

  final StudyTemplateLayout layout;

  StudyTextScaleModel get model => notifier!;

  static StudyScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudyScope>();

  @override
  bool updateShouldNotify(StudyScope oldWidget) =>
      layout != oldWidget.layout || super.updateShouldNotify(oldWidget);
}

/// 한 칸에만 글씨 배율을 적용한다. 기기 접근성 배율에 칸 배율을 곱한다.
/// [StudyScope]가 없으면 그대로 그린다.
class StudyTextPane extends StatelessWidget {
  const StudyTextPane({super.key, required this.side, required this.child});

  const StudyTextPane.body({Key? key, required Widget child})
      : this(key: key, side: StudyTextSide.body, child: child);
  const StudyTextPane.left({Key? key, required Widget child})
      : this(key: key, side: StudyTextSide.left, child: child);
  const StudyTextPane.right({Key? key, required Widget child})
      : this(key: key, side: StudyTextSide.right, child: child);

  final StudyTextSide side;
  final Widget child;

  /// 현재 칸 배율(범위 밖이면 1.0).
  static double scaleOf(BuildContext context, StudyTextSide side) {
    final scope = StudyScope.maybeOf(context);
    if (scope == null) return StudyTextScale.normal;
    return scope.model.effective(side, scope.layout.textScaleMode);
  }

  @override
  Widget build(BuildContext context) {
    final panel = scaleOf(context, side);
    final media = MediaQuery.of(context);
    final combined = media.textScaler.scale(1.0) * panel;
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(combined)),
      child: child,
    );
  }
}
