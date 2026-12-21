/// 초등·중등 학습소 공용 필기: 획 목록, 되돌리기/다시하기, 투명 겹침, 개념 화면 토글.
///
/// 연습장(종이)과 그림·개념 위(투명)는 같은 획 모델을 쓰되, 목록은 서로 따로 둔다.
/// 지우개는 흰 자국을 남기지 않고 획만 지운다. 전체 지우기도 되돌리기로 복구할 수 있다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_pen_menu.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemInkStroke {
  ElemInkStroke({
    required List<Offset> points,
    required this.eraser,
    this.pen = StudyPen.black,
  }) : points = List<Offset>.from(points);

  final List<Offset> points;
  final bool eraser;
  final StudyPen pen;

  ElemInkStroke copy() =>
      ElemInkStroke(points: points, eraser: eraser, pen: pen);
}

/// 한 장의 필기(연습장 또는 그림 위 또는 한 Step의 개념 판).
class ElemInkController extends ChangeNotifier {
  var _strokes = <ElemInkStroke>[];
  final _undo = <List<ElemInkStroke>>[];
  final _redo = <List<ElemInkStroke>>[];
  ElemInkStroke? _current;
  var eraser = false;
  var _pen = StudyPen.black;
  StudyPen get pen => _pen;

  void selectPen(StudyPen value) {
    if (_pen == value && !eraser) return;
    _pen = value;
    eraser = false;
    notifyListeners();
  }

  List<ElemInkStroke> get strokes => _strokes;
  int get strokeCount => _strokes.length;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  bool get hasInk => _strokes.isNotEmpty;

  List<ElemInkStroke> _clone(List<ElemInkStroke> src) => [
    for (final s in src) s.copy(),
  ];

  void setEraser(bool value) {
    if (eraser == value) return;
    eraser = value;
    notifyListeners();
  }

  void beginStroke(Offset point) {
    _current = ElemInkStroke(points: [point], eraser: eraser, pen: _pen);
    _strokes = [..._strokes, _current!];
    notifyListeners();
  }

  void appendPoint(Offset point) {
    _current?.points.add(point);
    notifyListeners();
  }

  void endStroke() {
    if (_current == null) return;
    _undo.add(_clone(_strokes.sublist(0, _strokes.length - 1)));
    _redo.clear();
    _current = null;
    notifyListeners();
  }

  void clear() {
    if (_strokes.isEmpty && _current == null) return;
    _undo.add(_clone(_strokes));
    _redo.clear();
    _strokes = [];
    _current = null;
    notifyListeners();
  }

  void undo() {
    if (_undo.isEmpty) return;
    _redo.add(_clone(_strokes));
    _strokes = _undo.removeLast();
    _current = null;
    notifyListeners();
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(_clone(_strokes));
    _strokes = _redo.removeLast();
    _current = null;
    notifyListeners();
  }

  /// 문항·그림이 바뀔 때. 되돌리기 목록도 비워서 이전 문항의 획이 되살아나지 않게 한다.
  void reset() {
    _strokes = [];
    _undo.clear();
    _redo.clear();
    _current = null;
    eraser = false;
    notifyListeners();
  }
}

ButtonStyle elemInkToolStyle({required bool active}) => ButtonStyle(
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  ),
  minimumSize: const WidgetStatePropertyAll(Size(36, 32)),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.compact,
  backgroundColor: WidgetStatePropertyAll(
    active ? EyChrome.seal : EyChrome.paperDeep,
  ),
  foregroundColor: WidgetStatePropertyAll(
    active ? EyChrome.scheme.onPrimary : EyChrome.ink,
  ),
);

/// 펜·지우개·되돌리기·다시하기·지우기.
class ElemInkToolbar extends StatelessWidget {
  const ElemInkToolbar({
    super.key,
    required this.controller,
    this.enabled = true,
    this.leading = const [],
  });

  final ElemInkController controller;
  final bool enabled;
  final List<Widget> leading;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 360 ||
                MediaQuery.textScalerOf(context).scale(14) > 17;
            Widget tool(
              String key,
              String label,
              IconData icon,
              VoidCallback? action, {
              bool active = false,
            }) {
              if (compact) {
                return IconButton(
                  key: ValueKey(key),
                  tooltip: label,
                  constraints: const BoxConstraints.tightFor(
                    width: 31,
                    height: 36,
                  ),
                  padding: EdgeInsets.zero,
                  color: active ? EyChrome.seal : EyChrome.ink,
                  onPressed: action,
                  icon: Icon(icon, size: 18),
                );
              }
              return TextButton(
                key: ValueKey(key),
                style: elemInkToolStyle(active: active),
                onPressed: action,
                child: Text(label),
              );
            }

            return Wrap(
              spacing: compact ? 3 : 6,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...leading,
                StudyPenMenu(
                  key: const ValueKey('elem-scratch-pen'),
                  value: controller.pen,
                  isPenActive: !controller.eraser,
                  enabled: enabled,
                  onChanged: controller.selectPen,
                ),
                tool(
                  'elem-scratch-eraser',
                  '지우개',
                  Icons.auto_fix_normal_rounded,
                  enabled ? () => controller.setEraser(true) : null,
                  active: controller.eraser,
                ),
                tool(
                  'elem-scratch-undo',
                  '되돌리기',
                  Icons.undo_rounded,
                  enabled && controller.canUndo ? controller.undo : null,
                ),
                tool(
                  'elem-scratch-redo',
                  '다시하기',
                  Icons.redo_rounded,
                  enabled && controller.canRedo ? controller.redo : null,
                ),
                tool(
                  'elem-scratch-clear',
                  '지우기',
                  Icons.delete_sweep_rounded,
                  enabled && controller.hasInk ? controller.clear : null,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class ElemInkPainter extends CustomPainter {
  ElemInkPainter({
    required this.strokes,
    required this.paper,
    this.scrollOffset = 0,
  });

  final List<ElemInkStroke> strokes;
  final bool paper;
  final double scrollOffset;

  @override
  void paint(Canvas canvas, Size size) {
    if (paper) {
      final bg = Paint()..color = const Color(0xFFFFFBF3);
      canvas.drawRect(Offset.zero & size, bg);
      final line = Paint()
        ..color = EyChrome.line.withValues(alpha: 0.45)
        ..strokeWidth = 1;
      for (var y = 28.0; y < size.height; y += 28) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      }
    }
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, -scrollOffset);
    canvas.saveLayer(null, Paint());
    final pen = Paint()
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final erase = Paint()
      ..color = const Color(0x00000000)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..blendMode = BlendMode.clear;
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      pen.color = stroke.pen == StudyPen.black ? EyChrome.ink : stroke.pen.ink;
      if (stroke.points.length == 1) {
        final p = stroke.points.first;
        canvas.drawCircle(
          p,
          stroke.eraser ? 8 : 1.3,
          stroke.eraser ? erase : pen,
        );
        continue;
      }
      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final p in stroke.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, stroke.eraser ? erase : pen);
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ElemInkPainter oldDelegate) => true;
}

/// 필기 칸. [paper] 이면 연습장 줄무늬, 아니면 투명해서 그림·글 위에 겹친다.
class ElemInkSurface extends StatelessWidget {
  const ElemInkSurface({
    super.key,
    required this.controller,
    this.enabled = true,
    this.paper = true,
    this.scrollOffset = 0,
    this.surfaceKey,
  });

  final ElemInkController controller;
  final bool enabled;
  final bool paper;
  final double scrollOffset;
  final Key? surfaceKey;

  Offset _point(Offset local) => local + Offset(0, scrollOffset);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final canvas = CustomPaint(
          painter: ElemInkPainter(
            strokes: controller.strokes,
            paper: paper,
            scrollOffset: scrollOffset,
          ),
          child: const SizedBox.expand(),
        );
        if (!enabled) {
          return IgnorePointer(key: surfaceKey, child: canvas);
        }
        return GestureDetector(
          key: surfaceKey,
          behavior: HitTestBehavior.opaque,
          onPanStart: (d) => controller.beginStroke(_point(d.localPosition)),
          onPanUpdate: (d) => controller.appendPoint(_point(d.localPosition)),
          onPanEnd: (_) => controller.endStroke(),
          onPanCancel: controller.endStroke,
          child: canvas,
        );
      },
    );
  }
}

/// 개념 화면에서 Step마다 필기를 붙이고, 필기 켜기/끄기를 함께 둔다.
class ElemInkSession extends ChangeNotifier {
  var drawing = false;
  ElemInkController? _controller;

  ElemInkController get controller => _controller ??= ElemInkController();

  void bind(ElemInkController next, {bool notify = true}) {
    if (identical(_controller, next)) return;
    _controller = next;
    if (notify) notifyListeners();
  }

  void setDrawing(bool value) {
    if (drawing == value) return;
    drawing = value;
    notifyListeners();
  }

  void toggle() => setDrawing(!drawing);
}

class ElemInkScope extends InheritedNotifier<ElemInkSession> {
  const ElemInkScope({
    super.key,
    required ElemInkSession session,
    this.toolbarAction,
    required super.child,
  }) : super(notifier: session);

  final Widget? toolbarAction;

  static Widget? toolbarActionOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ElemInkScope>()?.toolbarAction;

  static ElemInkSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ElemInkScope>()?.notifier;
}

/// 왼쪽 개념 판·연습 문항의 그림 위에 필기 층을 겹친다.
///
/// 범위가 있으면 그 세션의 켜기/끄기와 Step 필기를 쓰고, 없으면 [controller] 또는
/// 자체 필기장을 쓴다. 범위도 컨트롤러도 없고 [standalone] 도 아니면 그냥 [child] 만 보여 준다.
/// 필기를 끈 동안은 스크롤·탭·확대가 그대로 동작하고, 획은 보이며 스크롤과 함께 움직인다.
class ElemInkLayer extends StatefulWidget {
  const ElemInkLayer({
    super.key,
    required this.child,
    this.controller,
    this.standalone = false,
    this.showToggle = true,
    this.enabled = true,
  });

  final Widget child;
  final ElemInkController? controller;
  final bool standalone;
  final bool showToggle;
  final bool enabled;

  @override
  State<ElemInkLayer> createState() => _ElemInkLayerState();
}

class _ElemInkLayerState extends State<ElemInkLayer> {
  double _scroll = 0;
  ElemInkController? _owned;
  var _localDrawing = false;

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  ElemInkController _controller(ElemInkSession? session) {
    if (widget.controller != null) return widget.controller!;
    if (session != null) return session.controller;
    return _owned ??= ElemInkController();
  }

  bool _drawing(ElemInkSession? session) {
    if (session != null) return session.drawing;
    return _localDrawing;
  }

  void _toggle(ElemInkSession? session) {
    if (session != null) {
      session.toggle();
      return;
    }
    setState(() => _localDrawing = !_localDrawing);
  }

  @override
  Widget build(BuildContext context) {
    final session = ElemInkScope.maybeOf(context);
    final toolbarAction = widget.showToggle ? ElemInkScope.toolbarActionOf(context) : null;
    if (session == null && widget.controller == null && !widget.standalone) {
      return widget.child;
    }
    final listenable = session ?? _controller(session);
    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final ink = _controller(session);
        final drawing = _drawing(session);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showToggle)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    TextButton(
                      key: const ValueKey('elem-ink-toggle'),
                      style: elemInkToolStyle(active: drawing),
                      onPressed: widget.enabled ? () => _toggle(session) : null,
                      child: Text(drawing ? '필기 끄기' : '필기'),
                    ),
                    if (toolbarAction case final action?) ...[
                      const SizedBox(width: 6),
                      action,
                    ],
                    if (drawing) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElemInkToolbar(
                          controller: ink,
                          enabled: widget.enabled,
                        ),
                      ),
                    ] else
                      const Spacer(),
                  ],
                ),
              ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.axis != Axis.vertical || n.depth != 0)
                    return false;
                  final px = n.metrics.pixels;
                  if (px != _scroll) setState(() => _scroll = px);
                  return false;
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    widget.child,
                    ElemInkSurface(
                      controller: ink,
                      enabled: widget.enabled && drawing,
                      paper: false,
                      scrollOffset: _scroll,
                      surfaceKey: const ValueKey('elem-concept-ink'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
