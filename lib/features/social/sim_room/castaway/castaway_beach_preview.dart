import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';

import 'package:flutter/material.dart';

import 'castaway_engine.dart';
import 'castaway_script.dart';
import 'elia_beach_sprite.dart';

/// A separate traversal preview. It does not change episode progress or saves.
class CastawayBeachPreview extends StatefulWidget {
  const CastawayBeachPreview({super.key, required this.script});
  final Map<String, CastawayScene> script;

  @override
  State<CastawayBeachPreview> createState() => _CastawayBeachPreviewState();
}

class _CastawayBeachPreviewState extends State<CastawayBeachPreview>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final CastawayEngine _engine;
  late final Ticker _ticker = createTicker(_tick);
  late final CastawayBeachMotion _motion = CastawayBeachMotion(
    _engine.position,
  );
  final _repaint = ValueNotifier(0);
  Duration? _lastFrame;
  var _input = (x: 0.0, y: 0.0);
  int? _pointer;
  bool _reduced = false;
  bool _paused = false;
  EliaBeachSprite? _elia;
  bool _useElia = false;
  bool _loadingElia = false;
  ui.Image? _terrain;
  bool _useTerrain = false;
  bool _loadingTerrain = false;
  static const _terrainAsset =
      'assets/images/social_sim/castaway/beach-terrain.webp';
  bool _bagChecked = false;
  bool _shelterSet = false;
  double _zoom = 1;
  String _notice = '모래밭의 가방 가까이 가 보세요.';
  static const _bag = (x: 5.5, y: 3.5);
  static const _creek = (x: 8.3, y: 3.5);
  static const _stones = {(x: 3, y: 2), (x: 4, y: 2), (x: 7, y: 4)};
  static const _scales = [0.75, 1.0, 1.25];
  static const _trees = {(x: 1, y: 5), (x: 6, y: 2), (x: 8, y: 5)};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _engine = CastawayEngine(
      CastawayMap(
        width: 10,
        height: 7,
        ground: CastawayShore.dry,
        blocked: {
          ..._stones,
          ..._trees,
          for (var x = 0; x < 10; x++) (x: x, y: 0),
        },
        hotspots: const [
          CastawayHotspot('beach-bag', 'bag', _bag),
          CastawayHotspot('creek-shelter', 'creek', _creek),
        ],
      ),
      (x: 2.5, y: 3.5),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_paused || (_reduced && _pointer == null)) {
      _ticker.stop();
      _lastFrame = null;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _paused = state != AppLifecycleState.resumed;
    if (_paused) {
      _stop();
      _ticker.stop();
      _lastFrame = null;
    } else if (!_reduced && !_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final prior = _lastFrame;
    _lastFrame = elapsed;
    if (prior == null) return;
    final dt = math.min((elapsed - prior).inMicroseconds / 1e6, .05);
    _advance(_input.x, _input.y, dt);
  }

  void _advance(double x, double y, double dt) {
    final before = _engine.position;
    _engine.advance(x, y, dt);
    _motion.advance(
      before,
      _engine.position,
      dt,
      reduced: _reduced,
      canPlace: _engine.map.canStand,
    );
    _repaint.value++;
  }

  void _move(int pointer, double x, double y) {
    if (_paused || _pointer != null) return;
    _pointer = pointer;
    _input = (x: x, y: y);
    _advance(x, y, .016);
    if (!_ticker.isActive) _ticker.start();
  }

  void _stop([int? pointer]) {
    if (pointer != null && pointer != _pointer) return;
    _pointer = null;
    _input = (x: 0, y: 0);
    _advance(0, 0, .016);
    if (_reduced) {
      _ticker.stop();
      _lastFrame = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _repaint.dispose();
    _elia?.dispose();
    _terrain?.dispose();
    super.dispose();
  }

  Future<void> _switchTerrain(bool on) async {
    if (!on || _terrain != null) {
      setState(() => _useTerrain = on);
      return;
    }
    final bundle = DefaultAssetBundle.of(context);
    setState(() => _loadingTerrain = true);
    try {
      final data = await bundle.load(_terrainAsset);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        if (!mounted) {
          image.dispose();
          return;
        }
        setState(() {
          _terrain = image;
          _useTerrain = true;
          _loadingTerrain = false;
        });
      } finally {
        codec.dispose();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingTerrain = false;
        _notice = '새 풍경을 불러오지 못했어요. 기본 풍경으로 이동할 수 있어요.';
      });
    }
  }

  Future<void> _switchSprite(bool on) async {
    if (!on || _elia != null) {
      setState(() => _useElia = on);
      return;
    }
    if (_loadingElia) return;
    final bundle = DefaultAssetBundle.of(context);
    setState(() => _loadingElia = true);
    try {
      final sprite = await EliaBeachSprite.load(bundle);
      if (!mounted) {
        sprite.dispose();
        return;
      }
      setState(() {
        _elia = sprite;
        _useElia = true;
        _loadingElia = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingElia = false;
        _notice = '엘리아 원화를 불러오지 못했어요. 기본 아바타로 이동할 수 있어요.';
      });
    }
  }

  Future<void> _interact() async {
    _stop();
    final id = _engine.interact(
      available: (scene) => scene != 'creek' || _bagChecked,
    );
    final scene = widget.script[id];
    if (scene == null) {
      _engine.closeScene(completed: false);
      setState(() => _notice = '지금은 열 수 있는 물건이 없어요.');
      return;
    }
    final completed = await showDialog<bool>(
      context: context,
      builder: (context) => _BeachDialogue(
        scene: scene,
        finalLabel: id == 'creek'
            ? (scene.choices['A'] ?? '쉼터로 정한다')
            : '가방 확인 마치기',
      ),
    );
    if (!mounted) return;
    _engine.closeScene(completed: completed == true);
    setState(() {
      if (completed != true) {
        _notice = id == 'creek' ? '공터는 다시 살펴볼 수 있어요.' : '가방 가까이에서 다시 열 수 있어요.';
      } else if (id == 'bag') {
        _bagChecked = true;
        _notice = '가방 확인 완료. 오른쪽의 물소리를 따라 공터로 가 보세요.';
      } else if (id == 'creek') {
        _shelterSet = true;
        _notice = '첫 쉼터를 정했어요. 이제 돌아올 곳이 생겼어요.';
      }
    });
  }

  Widget _arrow(String key, String symbol, String label, double x, double y) {
    return SizedBox(
      width: 43,
      height: 43,
      child: Listener(
        key: ValueKey('castaway-beach-$key'),
        onPointerDown: (event) => _move(event.pointer, x, y),
        onPointerUp: (event) => _stop(event.pointer),
        onPointerCancel: (event) => _stop(event.pointer),
        child: Semantics(
          label: label,
          button: true,
          onTap: () {
            _advance(x, y, .1);
            _stop();
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xffe1eff0),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Text(symbol, style: const TextStyle(fontSize: 22)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('해변 이동 · 개발 미리보기')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Text('새벽 해변 · 발자국이 남는 모래밭'),
                const SizedBox(height: 6),
                AspectRatio(
                  aspectRatio: 2.25,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: RepaintBoundary(
                      key: const ValueKey('castaway-beach-scene'),
                      child: CustomPaint(
                        painter: _BeachPainter(
                          redraw: _repaint,
                          engine: _engine,
                          motion: _motion,
                          reduced: _reduced,
                          elia: _useElia ? _elia : null,
                          terrain: _useTerrain ? _terrain : null,
                          zoom: _zoom,
                          creekVisible: _bagChecked,
                          shelterSet: _shelterSet,
                          bagChecked: _bagChecked,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(_notice, key: const ValueKey('castaway-beach-notice')),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      key: const ValueKey('castaway-elia-sprite'),
                      label: Text(_loadingElia ? '엘리아 불러오는 중' : '엘리아 원화'),
                      selected: _useElia,
                      onSelected: _loadingElia ? null : _switchSprite,
                    ),
                    FilterChip(
                      key: const ValueKey('castaway-beach-art'),
                      label: Text(_loadingTerrain ? '풍경 불러오는 중' : '그림 풍경'),
                      selected: _useTerrain,
                      onSelected: _loadingTerrain ? null : _switchTerrain,
                    ),
                    for (var i = 0; i < _scales.length; i++)
                      ChoiceChip(
                        key: ValueKey('castaway-zoom-$i'),
                        label: Text(['멀리', '기본', '가까이'][i]),
                        selected: _zoom == _scales[i],
                        onSelected: (_) => setState(() => _zoom = _scales[i]),
                      ),
                  ],
                ),
                Wrap(
                  spacing: 18,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _arrow('nw', '↖', '왼쪽 위', -1, -1),
                            _arrow('n', '↑', '위', 0, -1),
                            _arrow('ne', '↗', '오른쪽 위', 1, -1),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _arrow('w', '←', '왼쪽', -1, 0),
                            const SizedBox(width: 43, height: 43),
                            _arrow('e', '→', '오른쪽', 1, 0),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _arrow('sw', '↙', '왼쪽 아래', -1, 1),
                            _arrow('s', '↓', '아래', 0, 1),
                            _arrow('se', '↘', '오른쪽 아래', 1, 1),
                          ],
                        ),
                      ],
                    ),
                    FilledButton(
                      key: const ValueKey('castaway-beach-interact'),
                      onPressed: _interact,
                      child: const Text('살펴보기'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BeachDialogue extends StatefulWidget {
  const _BeachDialogue({required this.scene, required this.finalLabel});
  final CastawayScene scene;
  final String finalLabel;

  @override
  State<_BeachDialogue> createState() => _BeachDialogueState();
}

class _BeachDialogueState extends State<_BeachDialogue> {
  var _line = 0;

  @override
  Widget build(BuildContext context) {
    final line = widget.scene.lines[_line];
    final last = _line == widget.scene.lines.length - 1;
    return AlertDialog(
      title: Text(widget.scene.title),
      content: Text('${line.speaker}\n${line.text}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('닫기'),
        ),
        FilledButton(
          key: const ValueKey('castaway-beach-dialogue-next'),
          onPressed: () =>
              last ? Navigator.pop(context, true) : setState(() => _line++),
          child: Text(last ? widget.finalLabel : '다음'),
        ),
      ],
    );
  }
}

class _BeachPainter extends CustomPainter {
  _BeachPainter({
    required Listenable redraw,
    required this.engine,
    required this.motion,
    required this.reduced,
    required this.zoom,
    required this.creekVisible,
    required this.shelterSet,
    required this.bagChecked,
    required this.elia,
    required this.terrain,
  }) : super(repaint: redraw);
  final EliaBeachSprite? elia;
  final ui.Image? terrain;
  final CastawayEngine engine;
  final CastawayBeachMotion motion;
  final double zoom;
  final bool creekVisible, shelterSet, reduced, bagChecked;

  @override
  void paint(Canvas canvas, Size size) {
    final point = engine.position;
    final paint = Paint();
    final sx = size.width / 10 * zoom;
    final sy = size.height / 7 * zoom;
    Offset at(double x, double y) => Offset(
      size.width / 2 + (x - (zoom > 1 ? point.x : 5)) * sx,
      size.height / 2 + (y - (zoom > 1 ? point.y : 3.5)) * sy,
    );

    final cycle = reduced ? 0.0 : motion.age / 9;
    final waterPanel = Offset.zero & size;
    canvas.drawRect(
      waterPanel,
      paint
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff418aa3), Color(0xffa9e4ce), Color(0xffa8d4bf)],
          stops: [0, .28, 1],
        ).createShader(waterPanel),
    );
    paint.shader = null;
    if (terrain == null) {
      double shore(double x) => CastawayShore.beachY(x);
      Path coast(double margin, {bool fill = false}) {
        final p = Path();
        for (var i = -10; i <= 110; i++) {
          final x = i * .1;
          final y = shore(x) + margin;
          final spot = at(x, y);
          if (i == -10) {
            p.moveTo(spot.dx, spot.dy);
          } else {
            p.lineTo(spot.dx, spot.dy);
          }
        }
        if (fill) {
          final br = at(11, 8), bl = at(-1, 8);
          p
            ..lineTo(br.dx, br.dy)
            ..lineTo(bl.dx, bl.dy)
            ..close();
        }
        return p;
      }

      final beach = coast(.0, fill: true);
      canvas.drawPath(
        beach,
        paint
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
            colors: [Color(0xffdcb78c), Color(0xfff8e5b4), Color(0xffb7c894)],
            stops: [0, .46, 1],
          ).createShader(waterPanel),
      );
      paint.shader = null;
      final tide = .052 * castawayBreeze(cycle, phase: .8);
      for (final (offset, width, color) in [
        (.14, .105, const Color(0x487b927c)),
        (.054 + tide, .145, const Color(0x9bd6f5e1)),
        (.035 + tide, .040, const Color(0xf4fff8df)),
        (-.22 + tide * 2, .027, const Color(0x95cff8df)),
        (-.44 - tide, .020, const Color(0x65e7ffe8)),
      ]) {
        canvas.drawPath(
          coast(offset),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = sy * width
            ..color = color,
        );
      }
      for (var i = 0; i < 56; i++) {
        final x = ((17 * i + 9) % 101) / 10;
        final y = 1.6 + ((31 * i) % 49) / 10;
        canvas.drawOval(
          Rect.fromCenter(
            center: at(x, y),
            width: sx * (.04 + (i % 4) * .012),
            height: sy * .025,
          ),
          paint
            ..color = i.isEven
                ? const Color(0x547e7358)
                : const Color(0x94fff8d9),
        );
      }
    }
    if (terrain case final art?) {
      final surface = Rect.fromPoints(at(0, 0), at(10, 7));
      canvas.drawImageRect(
        art,
        Rect.fromLTWH(0, 0, art.width.toDouble(), art.height.toDouble()),
        surface,
        paint..filterQuality = FilterQuality.medium,
      );
      canvas.save();
      canvas.clipRect(surface);
      // Curling edge overlays follow the trace on the painted shore, not the
      // vertical height of the camera. The line never moves collision.
      for (var lane = 0; lane < 3; lane++) {
        final wave = Path();
        final offset =
            lane * .095 + .03 * castawayBreeze(cycle, phase: lane * .7);
        for (var i = 0; i <= 80; i++) {
          final x = i / 8;
          final y =
              CastawayShore.beachY(x) -
              .035 -
              offset +
              .021 * math.sin(x * 2.9 + cycle * math.pi * 2);
          final p = at(x, y);
          if (i == 0) {
            wave.moveTo(p.dx, p.dy);
          } else {
            wave.lineTo(p.dx, p.dy);
          }
        }
        canvas.drawPath(
          wave,
          Paint()
            ..color = const Color(0xfffffff0).withAlpha(82 - lane * 22)
            ..strokeWidth = sy * (.018 - lane * .003)
            ..style = PaintingStyle.stroke,
        );
      }
      final glimmer = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = sy * .012;
      for (var i = 0; i < 24; i++) {
        final y = 5.96 - ((motion.age * (reduced ? 0 : .63) + i * .29) % 4.85);
        final offset = math.sin(i * 2.7) * .145;
        final x = CastawayShore.creekX(y) + offset;
        final dest = y - .062 - (i % 3) * .018;
        final alpha =
            48 + (54 * (1 + math.sin(i * 4.21 + cycle * math.pi * 2))).round();
        canvas.drawLine(
          at(x, y),
          at(CastawayShore.creekX(dest) + offset, dest),
          glimmer..color = const Color(0xfffff8dd).withAlpha(alpha),
        );
      }
      canvas.restore();
    }

    for (final step in motion.steps) {
      final ttl = (1 - (motion.age - step.born) / 3.2).clamp(0.0, 1.0);
      final color = const Color(0xff76644e).withAlpha((110 * ttl).round());
      final mark = at(step.point.x, step.point.y);
      canvas.drawOval(
        Rect.fromCenter(center: mark, width: sx * .077, height: sy * .095),
        paint..color = color,
      );
    }

    if (creekVisible) {
      if (terrain == null) {
        final edge = Path()..moveTo(at(9.7, 1.0).dx, at(9.7, 1.0).dy);
        for (final p in [at(9.2, 2.7), at(9.7, 4.4), at(9.35, 7)]) {
          edge.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          edge,
          Paint()
            ..color = const Color(0xff65a9b2)
            ..style = PaintingStyle.stroke
            ..strokeWidth = sx * .3,
        );
      }
      final place = at(
        _CastawayBeachPreviewState._creek.x,
        _CastawayBeachPreviewState._creek.y,
      );
      canvas.drawCircle(
        place,
        sy * .22,
        paint
          ..color = shelterSet
              ? const Color(0xff2f715c)
              : const Color(0xffbf782d),
      );
      if (shelterSet) {
        canvas.drawRect(
          Rect.fromCenter(center: place, width: sx * .13, height: sy * .2),
          paint..color = const Color(0xfffbf6db),
        );
      }
    }

    void tree(({int x, int y}) cell) {
      final root = at(cell.x + .5, cell.y + .7);
      final stem = sy * .87;
      final drift =
          sx * .083 * castawayBreeze(cycle, phase: cell.x * .63 + cell.y * .27);
      final crown = root.translate(drift, -stem);
      canvas.drawOval(
        Rect.fromCenter(
          center: root.translate(sx * .13, 0),
          width: sx * .57,
          height: sy * .20,
        ),
        paint..color = const Color(0x40616747),
      );
      final trunk = Path()
        ..moveTo(root.dx, root.dy)
        ..quadraticBezierTo(root.dx, root.dy - stem * .45, crown.dx, crown.dy);
      final bark = Paint()
        ..color = const Color(0xff7d5e49)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = sx * .048;
      canvas.drawPath(trunk, bark);

      // Each cluster is layered from shaded foliage to the small sunlit tips.
      for (var i = 0; i < 26; i++) {
        final angle = i * 2.399963;
        final spread = math.sqrt((i + .5) / 26);
        final dx = math.cos(angle) * spread * sx * .31;
        final dy = math.sin(angle) * spread * sy * .30;
        final center = crown.translate(dx, dy);
        final w = sx * (.17 + (i % 5) * .018);
        final h = sy * (.22 + (i % 3) * .045);
        final bounds = Rect.fromCenter(center: center, width: w, height: h);
        canvas.drawOval(
          bounds,
          paint
            ..color = [
              const Color(0xff4d8065),
              const Color(0xff659b71),
              const Color(0xff57906e),
              const Color(0xff76a777),
              const Color(0xff95b880),
            ][i % 5],
        );
        if (i % 3 == 0) {
          canvas.drawOval(
            Rect.fromCenter(
              center: center.translate(-w * .16, -h * .17),
              width: w * .35,
              height: h * .16,
            ),
            paint..color = const Color(0x70d6df9a),
          );
        }
      }
    }

    for (final c in _CastawayBeachPreviewState._trees.where(
      (c) => c.y + .7 < point.y,
    )) {
      tree(c);
    }

    void rock(({int x, int y}) cell) {
      final center = at(cell.x + .5, cell.y + .7);
      final w = sx * .58;
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(0, sy * .065),
          width: w * 1.19,
          height: sy * .28,
        ),
        paint..color = const Color(0x426d6657),
      );

      final top = center.translate(0, -sy * .25);
      final shape = Path()
        ..moveTo(center.dx - w * .49, center.dy)
        ..lineTo(center.dx - w * .56, center.dy - sy * .13)
        ..lineTo(top.dx - w * .34, top.dy - sy * .12)
        ..lineTo(top.dx + w * .12, top.dy - sy * .17)
        ..lineTo(top.dx + w * .45, top.dy - sy * .03)
        ..lineTo(center.dx + w * .53, center.dy + sy * .04)
        ..quadraticBezierTo(
          center.dx,
          center.dy + sy * .15,
          center.dx - w * .49,
          center.dy,
        )
        ..close();
      canvas.drawPath(shape, paint..color = const Color(0xff83938d));
      final facet = Path()
        ..moveTo(center.dx - w * .56, center.dy - sy * .13)
        ..lineTo(top.dx - w * .34, top.dy - sy * .12)
        ..lineTo(top.dx + w * .12, top.dy - sy * .17)
        ..lineTo(top.dx + w * .29, top.dy + sy * .04)
        ..lineTo(center.dx - w * .03, center.dy - sy * .12)
        ..close();
      canvas.drawPath(facet, paint..color = const Color(0xffabb2a1));
      final edge = Path()
        ..moveTo(top.dx + w * .29, top.dy + sy * .04)
        ..lineTo(top.dx + w * .45, top.dy - sy * .03)
        ..lineTo(center.dx + w * .53, center.dy + sy * .04)
        ..lineTo(center.dx + w * .16, center.dy + sy * .072)
        ..close();
      canvas.drawPath(edge, paint..color = const Color(0xff6a8481));
    }

    for (final cell in _CastawayBeachPreviewState._stones.where(
      (c) => c.y + .7 < point.y,
    )) {
      rock(cell);
    }
    final bag = at(
      _CastawayBeachPreviewState._bag.x,
      _CastawayBeachPreviewState._bag.y,
    );

    if (!bagChecked) {
      final glow = reduced ? .25 : .24 + .08 * math.sin(motion.age * 3);
      final ring = Rect.fromCenter(
        center: bag,
        width: sx * .59,
        height: sy * .32,
      );
      canvas.drawOval(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = sy * .026
          ..color = const Color(0xff986928).withAlpha((255 * glow).round()),
      );
    }
    final handle = Path()
      ..moveTo(bag.dx - sx * .065, bag.dy - sy * .18)
      ..quadraticBezierTo(
        bag.dx,
        bag.dy - sy * .36,
        bag.dx + sx * .065,
        bag.dy - sy * .18,
      );
    canvas.drawPath(
      handle,
      Paint()
        ..color = const Color(0xff603c2c)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sx * .018,
    );
    for (final (dy, h, color) in [
      (-.04, .35, const Color(0xff8f5136)),
      (-.17, .18, const Color(0xffb26b46)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: bag.translate(0, dy * sy),
            width: sx * .35,
            height: sy * h,
          ),
          Radius.circular(sy * .065),
        ),
        paint..color = color,
      );
    }
    canvas.drawCircle(
      bag.translate(0, -sy * .09),
      sy * .030,
      paint..color = const Color(0xffebbf77),
    );

    final feet = at(point.x, point.y);
    final u = sy.clamp(10.0, 42.0).toDouble();
    final lift = math.max(motion.leftFoot.lift, motion.rightFoot.lift);
    final bob = reduced ? 0.0 : -.44 * u * lift;
    final pivot = feet.translate(0, bob);
    final side = math.cos(motion.heading);
    final faceVisibility = ((math.sin(motion.heading) + .81) / .68).clamp(
      0.0,
      1.0,
    );
    void oval(Offset center, double w, double h, Color color) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: u * w, height: u * h),
        paint..color = color,
      );
    }

    final birdShadow = at(motion.companion.x, motion.companion.y);
    final bird = birdShadow.translate(
      0,
      -u * (.73 + (reduced ? 0 : .11 * math.sin(motion.age * 6))),
    );
    oval(birdShadow, .31, .12, const Color(0x3770614b));
    final flap = reduced ? 0.0 : .15 * math.sin(motion.wingPhase);
    oval(bird.translate(-u * .19, u * flap), .31, .13, const Color(0xffcde1dc));
    oval(bird.translate(u * .19, u * flap), .31, .13, const Color(0xffcde1dc));
    oval(bird, .38, .40, const Color(0xfffbf6e4));
    oval(
      bird.translate(-u * .073, -u * .035),
      .052,
      .084,
      const Color(0xff204353),
    );
    oval(
      bird.translate(u * .073, -u * .035),
      .052,
      .084,
      const Color(0xff204353),
    );
    final beak = Path()
      ..moveTo(bird.dx - u * .052, bird.dy + u * .025)
      ..lineTo(bird.dx + u * .052, bird.dy + u * .025)
      ..lineTo(bird.dx, bird.dy + u * .10)
      ..close();
    canvas.drawPath(beak, paint..color = const Color(0xffd39645));

    oval(feet, .63, .22, const Color(0x4570614b));
    if (elia case final sprite?) {
      final index = EliaBeachSprite.frameAt(
        motion.travel,
        !reduced && engine.moving,
        stopping: reduced ? 1 : motion.stillTime,
      );
      final left = switch (engine.facing) {
        CastawayFacing.west ||
        CastawayFacing.northWest ||
        CastawayFacing.southWest => true,
        CastawayFacing.north || CastawayFacing.south => side < 0,
        _ => false,
      };
      sprite.paint(canvas, feet, u * 2.02, index, left: left);
    } else {
      for (final foot in [motion.leftFoot, motion.rightFoot]) {
        final ankle = at(
          foot.point.x,
          foot.point.y,
        ).translate(0, -u * foot.lift);
        canvas.drawLine(
          pivot.translate(0, -u * .22),
          ankle,
          Paint()
            ..color = const Color(0xff304952)
            ..strokeWidth = u * .073
            ..strokeCap = StrokeCap.round,
        );
        oval(ankle, .19, .115, const Color(0xff273b46));
      }

      oval(pivot.translate(0, -u * .30), .54, .60, const Color(0xff376675));
      oval(
        pivot.translate(-u * .04, -u * .34),
        .30,
        .43,
        const Color(0xff5c9297),
      );
      final neck = pivot.translate(-side * u * .11, -u * .53);
      final wind = reduced ? 0.0 : .12 * castawayBreeze(cycle, phase: 1.9);
      final silk = (motion.ribbon * .72 + wind) * u;
      final silkDrop = motion.ribbonY * .25 * u;
      final ribbon = Path()
        ..moveTo(neck.dx, neck.dy)
        ..cubicTo(
          neck.dx + silk * .35,
          neck.dy + u * .04,
          neck.dx + silk * .71,
          neck.dy + u * .27,
          neck.dx + silk,
          neck.dy + u * .24 + silkDrop,
        )
        ..quadraticBezierTo(
          neck.dx + silk * .65,
          neck.dy + u * .40,
          neck.dx + silk * .39,
          neck.dy + u * .22,
        )
        ..quadraticBezierTo(
          neck.dx - u * .06,
          neck.dy + u * .15,
          neck.dx,
          neck.dy,
        )
        ..close();
      canvas.drawPath(ribbon, paint..color = const Color(0xff5dbfc9));
      oval(pivot.translate(0, -u * .70), .65, .52, const Color(0xff483f46));
      if (faceVisibility > .01) {
        oval(
          pivot.translate(side * u * .055, -u * .66),
          .49,
          .38,
          const Color(0xffffdab5).withAlpha((faceVisibility * 255).round()),
        );
        oval(
          pivot.translate(side * u * .15, -u * .67),
          .052,
          .086,
          const Color(0xff253e4e).withAlpha((faceVisibility * 255).round()),
        );
      }
      oval(
        pivot.translate(-side * u * .08, -u * .84),
        .48,
        .31,
        const Color(0xff54474a),
      );
      oval(
        pivot.translate(-side * u * .14, -u * .87),
        .25,
        .10,
        const Color(0xff8a6962),
      );
    }

    for (final cell in _CastawayBeachPreviewState._stones.where(
      (c) => c.y + .7 >= point.y,
    )) {
      rock(cell);
    }
    for (final c in _CastawayBeachPreviewState._trees.where(
      (c) => c.y + .7 >= point.y,
    )) {
      tree(c);
    }
  }

  @override
  bool shouldRepaint(covariant _BeachPainter old) =>
      old.elia != elia ||
      old.terrain != terrain ||
      old.engine != engine ||
      old.reduced != reduced ||
      old.zoom != zoom ||
      old.creekVisible != creekVisible ||
      old.shelterSet != shelterSet ||
      old.bagChecked != bagChecked;
}
