/// 다른 과목이 개념 틀(칠판 · 인포그래픽 · 비교)에 끼워 넣는 그림 등록표.
///
/// 원고에서 `그림: ext:이름:값1,값2 | 설명` 으로 쓰면 [ElemExternalFigure] 가 되고,
/// 여기 등록한 그리기 함수가 칸을 가득 채워 그린다. 수학 그림은 이 등록표를 쓰지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart' show ElemBaseTextScale;

typedef ElemExternalFigureBuilder = Widget Function(BuildContext context, ElemExternalFigure figure);

abstract final class ElemExternalFigures {
  static final Map<String, ElemExternalFigureBuilder> _builders = {};

  /// [name] 그림을 등록한다(같은 이름은 덮어쓴다). 원고를 읽기 전에 불러야 한다.
  static void register(String name, ElemExternalFigureBuilder builder) {
    _builders[name] = builder;
    ElemExternalFigureNames.add(name);
  }

  static bool has(String name) => _builders.containsKey(name);

  static Widget build(BuildContext context, ElemExternalFigure f) {
    final b = _builders[f.name];
    if (b == null) {
      return const SizedBox.expand(child: Center(child: Icon(Icons.image_not_supported_outlined)));
    }
    return SizedBox.expand(child: _unbase(context, b(context, f)));
  }

  /// [build] 와 같지만 칸을 꽉 채우지 않고 그림 자기 크기로 둔다(말풍선 아래 작은 카드 · 갈림 카드용).
  static Widget buildLoose(BuildContext context, ElemExternalFigure f) {
    final w = _builders[f.name]?.call(context, f);
    return w == null ? const SizedBox.shrink() : _unbase(context, w);
  }

  /// 기본 글자 배율([ElemBaseTextScale])을 줄인 화면에서도 그림 안 글자는 줄이지 않는다.
  static Widget _unbase(BuildContext context, Widget child) {
    final base = ElemBaseTextScale.of(context);
    if ((base - 1.0).abs() < 1e-6) return child;
    final media = MediaQuery.of(context);
    return MediaQuery(data: media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1.0) / base)), child: child);
  }
}

// ───────────────── 설계 칸 그림판 · 글자 최소 크기 (2026-12-05) ─────────────────
//
// 과학 · 사회 그림은 400 × 260 같은 설계 칸에 그린 뒤 칸에 맞게 줄인다. 가로 폰(800 × 360)에서는
// 0.4배 안팎까지 줄어 그림 속 이름표가 5~6 px 로 읽기 어려웠다. [ElemFigureStage] 로 그리면
// 줄어든 배율을 [ElemFigureLabels.size] 가 알아서, 이름표만 화면에서 [ElemFigureLabels.minPx] 이상이 되게
// 키운다(최대 [ElemFigureLabels.maxBoost]배 — 더 키우면 옆 글자와 겹친다). 그림 안 단추도 같은 비율로 키운다.

abstract final class ElemFigureLabels {
  /// 화면에서 이름표가 적어도 이만큼(논리 px)은 되게.
  static const double minPx = 10.5;

  /// 이름표를 설계 크기의 몇 배까지 키울지.
  static const double maxBoost = 1.45;

  static double _scale = 1;

  /// 지금 그리는 그림의 축소 배율(설계 칸 → 화면). [ElemFigureStage] 밖에서는 1.
  static double get scale => _scale;

  /// 설계 글자 크기 [design] → 그릴 글자 크기(설계 칸 단위).
  static double size(double design) => elemFigureLabelSize(design, _scale);

  /// 이름표 하나를 키워 잡되, 설계 크기일 때보다 줄 수가 늘면(→ 옆 · 아래 글자와 겹침) 줄 수가 같아질 때까지 줄인다.
  /// [span] 은 글자 크기를 받아 글을 만든다. 배율이 1 근처면 설계 크기 그대로.
  static TextPainter fit(TextSpan Function(double size) span, double design, {double maxW = double.infinity, TextAlign align = TextAlign.center}) {
    TextPainter lay(double sz, double w) => TextPainter(text: span(sz), textDirection: TextDirection.ltr, textAlign: align)..layout(maxWidth: w);
    final want = size(design);
    if (want <= design) return lay(design, maxW);
    final base = lay(design, maxW);
    final lines = base.computeLineMetrics().length;
    // 키운 글은 너비를 조금(최대 1.2배) 더 써도 된다 — 대부분 이름표 둘레는 비어 있다.
    for (var sz = want; sz > design + .05; sz = sz * .93) {
      final tp = lay(sz, maxW * (sz / design).clamp(1.0, 1.2));
      if (tp.computeLineMetrics().length <= lines) return tp;
    }
    return base;
  }

  /// [paint] 동안만 배율을 알려 준다(그리기는 한 번에 끝나므로 안전).
  static void paintAt(double scale, void Function() paint) {
    final keep = _scale;
    _scale = scale;
    try {
      paint();
    } finally {
      _scale = keep;
    }
  }
}

/// 설계 글자 [design], 축소 배율 [scale] → 화면에서 [ElemFigureLabels.minPx] 이상이 되는 설계 글자 크기.
double elemFigureLabelSize(double design, double scale) {
  if (scale <= 0 || design * scale >= ElemFigureLabels.minPx) return design;
  final want = ElemFigureLabels.minPx / scale;
  final cap = design * ElemFigureLabels.maxBoost;
  return want < cap ? want : cap;
}

/// 그림 안 단추 · 글 상자를 화면에서 덜 작아지게 키우는 배율(설계 칸 단위, 1 ~ [ElemFigureLabels.maxBoost]).
double elemFigureWidgetBoost(double scale) {
  if (scale <= 0 || scale >= .8) return 1;
  final b = .8 / scale;
  return b > ElemFigureLabels.maxBoost ? ElemFigureLabels.maxBoost : b;
}

/// 설계 칸([design]) 그림판: 칸에 맞게 비율대로 줄이거나 늘리고, 줄어든 배율을 그리기에 알린다.
/// [overlay] 는 설계 칸 좌표의 위젯(단추 등). [boostOverlay] 면 작은 화면에서 단추를 조금 키운다.
class ElemFigureStage extends StatelessWidget {
  const ElemFigureStage({super.key, required this.painter, this.overlay, this.design = const Size(400, 260), this.boostOverlay = true});

  final CustomPainter painter;
  final Widget? overlay;
  final Size design;
  final bool boostOverlay;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final sx = c.hasBoundedWidth ? c.maxWidth / design.width : 1.0;
        final sy = c.hasBoundedHeight ? c.maxHeight / design.height : 1.0;
        final scale = sx < sy ? sx : sy;
        Widget? ov = overlay;
        final boost = boostOverlay ? elemFigureWidgetBoost(scale) : 1.0;
        if (ov != null && boost > 1) {
          ov = ElemFigureBoost(boost: boost, child: ov);
        }
        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: design.width,
            height: design.height,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _ScaledPainter(painter, scale))),
              ?ov,
            ]),
          ),
        );
      });
}

/// 그림 안 단추 위젯이 키움 배율을 읽는 곳. [ElemFigureBoost.of] 는 기본 1.
class ElemFigureBoost extends InheritedWidget {
  const ElemFigureBoost({super.key, required this.boost, required super.child});
  final double boost;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ElemFigureBoost>()?.boost ?? 1;

  @override
  bool updateShouldNotify(ElemFigureBoost old) => old.boost != boost;
}

class _ScaledPainter extends CustomPainter {
  _ScaledPainter(this.inner, this.scale);
  final CustomPainter inner;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) => ElemFigureLabels.paintAt(scale, () => inner.paint(canvas, size));

  @override
  bool shouldRepaint(covariant _ScaledPainter old) => old.scale != scale || old.inner.runtimeType != inner.runtimeType || inner.shouldRepaint(old.inner);
}

/// 칸 모양에 따라 두 설계 중 하나로 그리는 그림판(2026-12-05, 연관 지도용).
///
/// 가로 폰에서 글씨를 키우면(800 × 360 · 130 %) 그림 칸이 아주 낮고 넓어져, 400 × 260 설계는 높이에 맞춰
/// 반 넘게 줄고 이름표가 작아졌다. 칸의 가로 ÷ 세로가 [wideAspect] 이상이면 [wideDesign](낮고 넓은 설계)으로
/// 바꿔 그려서, 같은 칸에서 더 크게 보이게 한다. [painter] 는 `wide` 를 받아 그 설계 좌표로 그린다.
class ElemFigureStageAdaptive extends StatelessWidget {
  const ElemFigureStageAdaptive({
    super.key,
    required this.painter,
    this.design = const Size(400, 260),
    this.wideDesign = const Size(640, 220),
    this.wideAspect = 2.2,
  });

  final CustomPainter Function(bool wide) painter;
  final Size design;
  final Size wideDesign;
  final double wideAspect;

  /// 칸 [box] 에서 넓은 설계를 쓸지.
  static bool isWide(Size box, {double wideAspect = 2.2}) => box.height > 0 && box.width.isFinite && box.height.isFinite && box.width / box.height >= wideAspect;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final wide = c.hasBoundedWidth && c.hasBoundedHeight && isWide(Size(c.maxWidth, c.maxHeight), wideAspect: wideAspect);
        return ElemFigureStage(painter: painter(wide), design: wide ? wideDesign : design);
      });
}
