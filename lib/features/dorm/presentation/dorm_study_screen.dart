import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_journal_widgets.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_study_copy.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

class DormStudyScreen extends StatefulWidget {
  const DormStudyScreen({super.key, this.clock});

  /// Injectable clock for tests. Defaults to [DateTime.now].
  final DateTime Function()? clock;

  static const imageSize = Size(1536, 1024);

  static const eunseolHit = Rect.fromLTRB(0.04, 0.28, 0.48, 0.98);
  static const heukseolHit = Rect.fromLTRB(0.52, 0.28, 0.96, 0.98);

  @override
  State<DormStudyScreen> createState() => _DormStudyScreenState();
}

class _DormStudyScreenState extends State<DormStudyScreen> {
  static const _bubbleMs = 3500;

  DateTime _now() => widget.clock?.call() ?? DateTime.now();

  String? _eunseolLine;
  String? _heukseolLine;
  var _eunseolShown = false;
  var _heukseolShown = false;
  var _eunseolTap = 0;
  var _heukseolTap = 0;
  Timer? _eunseolTimer;
  Timer? _heukseolTimer;

  @override
  void dispose() {
    _eunseolTimer?.cancel();
    _heukseolTimer?.cancel();
    super.dispose();
  }

  void _speak(DormStudyMate mate) {
    final day = isDormStudyDay(_now());
    final lines = dormStudyLinesFor(mate, isDay: day);
    if (lines.isEmpty) return;
    final isEun = mate == DormStudyMate.eunseol;
    final tap = isEun ? _eunseolTap : _heukseolTap;
    final line = nextDormStudyLine(lines, tap);
    setState(() {
      if (isEun) {
        _eunseolLine = line;
        _eunseolShown = true;
        _eunseolTap = tap + 1;
      } else {
        _heukseolLine = line;
        _heukseolShown = true;
        _heukseolTap = tap + 1;
      }
    });
    final timer = Timer(const Duration(milliseconds: _bubbleMs), () {
      if (!mounted) return;
      setState(() {
        if (isEun) {
          _eunseolShown = false;
        } else {
          _heukseolShown = false;
        }
      });
    });
    if (isEun) {
      _eunseolTimer?.cancel();
      _eunseolTimer = timer;
    } else {
      _heukseolTimer?.cancel();
      _heukseolTimer = timer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = contentSizeOf(context);
    final titleSize = responsiveScaled(context, phone: 18, tablet: 24);
    final bg = dormStudyBgAsset(_now());

    return Scaffold(
      backgroundColor: DormPalette.wood,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image(
              image: AssetImage(bg),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: DormStudyScreen.imageSize,
              );
              return Stack(
                children: [
                  _MateHotspot(
                    painted: painted,
                    hitN: DormStudyScreen.eunseolHit,
                    label: dormStudyMateLabel(DormStudyMate.eunseol),
                    onTap: () => _speak(DormStudyMate.eunseol),
                  ),
                  _MateHotspot(
                    painted: painted,
                    hitN: DormStudyScreen.heukseolHit,
                    label: dormStudyMateLabel(DormStudyMate.heukseol),
                    onTap: () => _speak(DormStudyMate.heukseol),
                  ),
                  if (_eunseolLine != null)
                    _SpeechBubbleLayer(
                      painted: painted,
                      hitN: DormStudyScreen.eunseolHit,
                      text: _eunseolLine!,
                      visible: _eunseolShown,
                    ),
                  if (_heukseolLine != null)
                    _SpeechBubbleLayer(
                      painted: painted,
                      hitN: DormStudyScreen.heukseolHit,
                      text: _heukseolLine!,
                      visible: _heukseolShown,
                    ),
                ],
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: content.width * 0.012,
                  top: content.height * 0.012,
                ),
                child: DormNavChip(
                  label: '복도',
                  icon: Icons.meeting_room_outlined,
                  onTap: () => context.go(AppRoutes.lobbyDorm),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '은설·흑설의 방',
                  style: TextStyle(
                    color: DormPalette.cream,
                    fontWeight: FontWeight.w800,
                    fontSize: titleSize,
                    shadows: const [
                      Shadow(color: Color(0x99000000), blurRadius: 6),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MateHotspot extends StatelessWidget {
  const _MateHotspot({
    required this.painted,
    required this.hitN,
    required this.label,
    required this.onTap,
  });

  final Rect painted;
  final Rect hitN;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hit = _mapRect(painted, hitN);
    return Positioned.fromRect(
      rect: hit,
      child: HubTapObject(
        haptic: HubHapticKind.selection,
        onTap: onTap,
        child: Semantics(
          button: true,
          label: label,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _SpeechBubbleLayer extends StatelessWidget {
  const _SpeechBubbleLayer({
    required this.painted,
    required this.hitN,
    required this.text,
    required this.visible,
  });

  final Rect painted;
  final Rect hitN;
  final String text;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final hit = _mapRect(painted, hitN);
    final width = hit.width * 0.88;
    final left = hit.left + (hit.width - width) / 2;
    // Tail sits just above the character's head (top of tap zone).
    return Positioned(
      left: left,
      width: width,
      top: hit.top - 8,
      child: IgnorePointer(
        child: FractionalTranslation(
          translation: const Offset(0, -1),
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            child: _SpeechBubble(text: text),
          ),
        ),
      ),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: DormPalette.cream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DormPalette.gold, width: 1.4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: DormPalette.wood,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ),
        CustomPaint(
          size: const Size(16, 9),
          painter: _BubbleTailPainter(),
        ),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.2, 0)
      ..lineTo(size.width * 0.5, size.height)
      ..lineTo(size.width * 0.8, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = DormPalette.cream,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = DormPalette.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Rect _mapRect(Rect painted, Rect normalized) {
  return Rect.fromLTRB(
    painted.left + painted.width * normalized.left,
    painted.top + painted.height * normalized.top,
    painted.left + painted.width * normalized.right,
    painted.top + painted.height * normalized.bottom,
  );
}
