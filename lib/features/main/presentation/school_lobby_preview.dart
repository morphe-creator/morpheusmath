import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool canPreviewSchoolLobby(
  SharedPreferences prefs, {
  bool releaseMode = kReleaseMode,
}) => !releaseMode && AdminConfig.isAdminFromPrefs(prefs);

class SchoolLobbyPreviewEntry extends StatelessWidget {
  const SchoolLobbyPreviewEntry({
    super.key,
    required this.prefs,
    required this.onOpen,
  });

  final SharedPreferences prefs;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (!canPreviewSchoolLobby(prefs)) return const SizedBox.shrink();
    return FilledButton.icon(
      key: const ValueKey('preview-lobby-entry'),
      onPressed: onOpen,
      style: FilledButton.styleFrom(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 13),
      ),
      icon: const Icon(Icons.science_outlined, size: 19),
      label: const Text('새 로비 미리보기'),
    );
  }
}

enum SchoolLobbyDestination {
  math('수학', AppRoutes.classroomMath),
  korean('국어', AppRoutes.classroomKorean),
  english('영어', AppRoutes.classroomEnglish),
  floor2('2층', AppRoutes.lobbyFloor2),
  floor3('3층', AppRoutes.lobbyFloor3),
  floor4('4층', AppRoutes.lobbyFloor4),
  floor5('5층', AppRoutes.lobbyFloor5);

  const SchoolLobbyDestination(this.label, this.path);
  final String label;
  final String path;
  bool get isClassroom => index < 3;
}

class SchoolLobbyPreview extends StatefulWidget {
  const SchoolLobbyPreview({super.key, required this.isAllowed});

  final bool Function() isAllowed;

  static const backgroundAsset = 'assets/image/intro/preview_school_lobby.png';
  static const owlAsset = 'assets/image/intro/preview_school_horong.png';

  @override
  State<SchoolLobbyPreview> createState() => _SchoolLobbyPreviewState();
}

const _navy = Color(0xff294c52);
const _cream = Color(0xfffff3df);
const _roomRects = [
  Rect.fromLTRB(.220, .310, .385, .804),
  Rect.fromLTRB(.445, .310, .608, .804),
  Rect.fromLTRB(.670, .310, .831, .804),
];
const _roomSigns = [
  Rect.fromLTRB(.246, .228, .364, .300),
  Rect.fromLTRB(.468, .228, .589, .300),
  Rect.fromLTRB(.685, .228, .804, .300),
];
const _roomColors = [Color(0xff347875), Color(0xffad452d), Color(0xffffc64d)];

class _SchoolLobbyPreviewState extends State<SchoolLobbyPreview>
    with TickerProviderStateMixin {
  late final AnimationController _walk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  )..addStatusListener(_walkStatus);
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4300),
  );
  SchoolLobbyDestination? _pending;
  bool _exitStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disable =
        MediaQuery.disableAnimationsOf(context) || !widget.isAllowed();
    if (disable) {
      _idle.stop();
      _idle.value = 0;
      if (_pending != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pending != null && !_exitStarted) {
            _walk.stop();
            _leave(_pending!);
          }
        });
      }
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  void _walkStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _pending != null) {
      _leave(_pending!);
    }
  }

  void _leave(SchoolLobbyDestination destination) {
    if (!mounted || _exitStarted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _exitStarted = true;
    Navigator.of(context).pop(widget.isAllowed() ? destination : null);
  }

  void _choose(SchoolLobbyDestination destination) {
    if (!widget.isAllowed() || _pending != null || _exitStarted) return;
    HapticFeedback.selectionClick();
    if (!destination.isClassroom || MediaQuery.disableAnimationsOf(context)) {
      _leave(destination);
      return;
    }
    setState(() => _pending = destination);
    _walk.forward(from: 0);
  }

  @override
  void dispose() {
    _walk.dispose();
    _idle.dispose();
    super.dispose();
  }

  Widget _roomButton(int i, {bool overlay = false}) {
    final room = SchoolLobbyDestination.values[i];
    return Semantics(
      button: true,
      enabled: _pending == null,
      label: '${room.label} 학습실',
      excludeSemantics: true,
      child: SizedBox.expand(
        child: TextButton(
          key: ValueKey(
            'preview-lobby-${overlay ? 'door' : 'room'}-${room.name}',
          ),
          onPressed: _pending == null ? () => _choose(room) : null,
          style: TextButton.styleFrom(
            backgroundColor: overlay ? Colors.transparent : _roomColors[i],
            foregroundColor: i == 2 ? _navy : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: overlay
              ? const SizedBox.shrink()
              : FittedBox(fit: BoxFit.scaleDown, child: Text(room.label)),
        ),
      ),
    );
  }

  Widget _floorButton(int floor) {
    if (floor == 1) {
      return const Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '1층 · 현재',
            style: TextStyle(color: _navy, fontWeight: FontWeight.w800),
          ),
        ),
      );
    }
    final destination = SchoolLobbyDestination.values[floor + 1];
    return FilledButton(
      key: ValueKey('preview-lobby-floor-$floor'),
      onPressed: _pending == null ? () => _choose(destination) : null,
      style: FilledButton.styleFrom(
        backgroundColor: _cream,
        foregroundColor: _navy,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(destination.label)),
    );
  }

  Widget _floorControls({required bool vertical}) {
    final controls = [
      for (var i = 1; i <= 5; i++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: SizedBox.expand(
              child: i == 1
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xffc3e3f5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: _floorButton(i),
                    )
                  : _floorButton(i),
            ),
          ),
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: vertical ? Column(children: controls) : Row(children: controls),
      ),
    );
  }

  Widget _scene(Size size, {required bool verticalFloors}) {
    Rect scale(Rect r) => Rect.fromLTRB(
      r.left * size.width,
      r.top * size.height,
      r.right * size.width,
      r.bottom * size.height,
    );
    return ClipRect(
      key: const ValueKey('preview-lobby-scene'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Image(
            image: AssetImage(SchoolLobbyPreview.backgroundAsset),
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
          for (var i = 0; i < 3; i++) ...[
            Positioned.fromRect(
              rect: scale(_roomSigns[i]),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _pending == SchoolLobbyDestination.values[i]
                      ? _roomColors[i].withValues(alpha: .92)
                      : _roomColors[i],
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        SchoolLobbyDestination.values[i].label,
                        style: TextStyle(
                          color: i == 2 ? _navy : Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: scale(_roomRects[i]),
              child: ExcludeSemantics(
                excluding: !verticalFloors && size.width < 440,
                child: _roomButton(i, overlay: true),
              ),
            ),
          ],
          if (verticalFloors)
            Positioned.fromRect(
              rect: scale(const Rect.fromLTRB(.875, .223, .984, .772)),
              child: _floorControls(vertical: true),
            ),
          AnimatedBuilder(
            animation: Listenable.merge([_walk, _idle]),
            builder: (context, _) {
              final t = _pending == null ? 0.0 : _walk.value;
              const start = Offset(.157, .888);
              final finish = _pending == null
                  ? start
                  : Offset(_roomRects[_pending!.index].center.dx + .012, .804);
              final move = Curves.easeInOutCubic.transform(
                (t / .90).clamp(0.0, 1.0).toDouble(),
              );
              final foot = Offset.lerp(start, finish, move)!;
              final cycles = t * 4;
              final bounce = math.pow(math.sin(math.pi * cycles), 2).toDouble();
              final vanish = ((t - .83) / .17).clamp(0.0, 1.0).toDouble();
              final owlSize =
                  math.min(size.width * .151, size.height * .272) *
                  (1 - .22 * move - .10 * vanish);
              final blink = _idle.value > .953 && _idle.value < .985;
              return Positioned(
                left: foot.dx * size.width - owlSize / 2,
                top:
                    foot.dy * size.height -
                    owlSize * .895 -
                    bounce * size.height * .028,
                width: owlSize,
                height: owlSize,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 1 - vanish,
                    child: Transform.rotate(
                      angle: math.sin(2 * math.pi * cycles) * .13,
                      alignment: Alignment.bottomCenter,
                      child: Stack(
                        key: const ValueKey('preview-lobby-moving-horong'),
                        fit: StackFit.expand,
                        children: [
                          const Image(
                            image: AssetImage(SchoolLobbyPreview.owlAsset),
                            fit: BoxFit.fill,
                            excludeFromSemantics: true,
                          ),
                          if (blink)
                            const CustomPaint(
                              key: ValueKey('preview-lobby-horong-blink'),
                              painter: _OwlEyelids(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isAllowed()) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('개발자 빌드에서만 볼 수 있어요.')),
      );
    }
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        toolbarHeight: 48,
        backgroundColor: _cream,
        foregroundColor: _navy,
        title: const Text('새 로비 미리보기'),
        titleTextStyle: const TextStyle(
          color: _navy,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 910 && box.maxHeight >= 515;
            final compactLandscape =
                !wide &&
                box.maxWidth >= 545 &&
                box.maxHeight >= 255 &&
                box.maxWidth > box.maxHeight * 1.45;
            const imageRatio = 16 / 9;
            final w = math.min(
              box.maxWidth - (compactLandscape ? 108 : 0),
              (box.maxHeight - (wide || compactLandscape ? 0 : 116))
                      .clamp(0.0, double.infinity)
                      .toDouble() *
                  imageRatio,
            );
            final size = Size(w, w / imageRatio);
            final scene = SizedBox.fromSize(
              size: size,
              child: _scene(size, verticalFloors: wide),
            );
            if (wide) return Center(child: scene);
            if (compactLandscape) {
              return Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    scene,
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 96,
                      height: math.min(box.maxHeight, 302),
                      child: _floorControls(vertical: true),
                    ),
                  ],
                ),
              );
            }
            return Center(
              child: SizedBox(
                width: w,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    scene,
                    SizedBox(
                      height: 50,
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: _roomButton(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 60,
                      child: _floorControls(vertical: false),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OwlEyelids extends CustomPainter {
  const _OwlEyelids();

  @override
  void paint(Canvas canvas, Size size) {
    final cover = Paint()..color = const Color(0xffffe9cc);
    final stroke = Paint()
      ..color = const Color(0xff46302c)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .012
      ..strokeCap = StrokeCap.round;
    for (final (point, span) in const [
      (Offset(.470, .364), .110),
      (Offset(.669, .337), .090),
    ]) {
      final x = point.dx * size.width;
      final y = point.dy * size.height;
      final w = size.width;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: w * span,
          height: w * .105,
        ),
        cover,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - w * span * .42, y)
          ..quadraticBezierTo(x, y + w * .055, x + w * .055, y),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OwlEyelids oldDelegate) => false;
}
