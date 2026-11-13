import 'package:flutter/material.dart';

/// Shared room-nameplate label for floor lobby door plaques (floors 1-3).
///
/// Typography is driven by the painted lobby image height so letter size
/// stays consistent across floors even when plaque rects differ slightly.
/// IgnorePointer / hit targets stay on the caller ([HubTapObject]).
class LobbyDoorPlaqueLabel extends StatelessWidget {
  const LobbyDoorPlaqueLabel({
    super.key,
    required this.label,
    required this.color,
    required this.paintedHeight,
  });

  final String label;
  final Color color;

  /// Mapped painted lobby image rect height in logical px.
  final double paintedHeight;

  /// Base size from lobby image height; long labels scale down via FittedBox.
  static double fontSizeFor(double paintedHeight) =>
      (paintedHeight * 0.022).clamp(11.0, 16.0);

  @override
  Widget build(BuildContext context) {
    final fontSize = fontSizeFor(paintedHeight);
    final lightInk = color.computeLuminance() > 0.5;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: constraints.maxWidth * 0.08,
            vertical: constraints.maxHeight * 0.12,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                height: 1,
                shadows: lightInk
                    ? const [
                        Shadow(color: Color(0x66000000), blurRadius: 2),
                      ]
                    : const [
                        Shadow(color: Color(0x66FFFFFF), blurRadius: 2),
                      ],
              ),
            ),
          ),
        );
      },
    );
  }
}