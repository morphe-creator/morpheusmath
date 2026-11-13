import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';

/// 배경(cover) → 캐릭터(하단 contain) → 액자(overlay). 종횡비 2:3.
class ProfileComposer extends StatelessWidget {
  const ProfileComposer({
    super.key,
    required this.characterPath,
    required this.backgroundPath,
    required this.framePath,
    this.borderRadius,
  });

  /// null이면 캐릭터를 그리지 않는다(로비에서 기본 얼굴로 대신 채우지 않기 위함).
  final String? characterPath;
  final String backgroundPath;
  final String framePath;
  final BorderRadius? borderRadius;

  static const aspectRatio = 2 / 3;

  factory ProfileComposer.fromIds({
    Key? key,
    String? characterId,
    required String backgroundId,
    required String frameId,
    BorderRadius? borderRadius,
    bool showCharacter = true,
  }) {
    final c = showCharacter && characterId != null
        ? ProfileCatalog.characterById(characterId)
        : null;
    final b = ProfileCatalog.backgroundById(backgroundId) ??
        ProfileCatalog.backgrounds.first;
    final f =
        ProfileCatalog.frameById(frameId) ?? ProfileCatalog.frames.first;
    return ProfileComposer(
      key: key,
      characterPath: c?.assetPath,
      backgroundPath: b.assetPath,
      framePath: f.assetPath,
      borderRadius: borderRadius,
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            backgroundPath,
            key: ValueKey('profile-bg-$backgroundPath'),
            fit: BoxFit.cover,
            gaplessPlayback: false,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Color(0xFF2A3A55)),
          ),
          if (characterPath != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                characterPath!,
                key: ValueKey('profile-char-$characterPath'),
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                gaplessPlayback: false,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          Image.asset(
            framePath,
            key: ValueKey('profile-frame-$framePath'),
            fit: BoxFit.fill,
            gaplessPlayback: false,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }
}

/// [ProfileComposer] 를 PNG 바이트로 렌더.
class ProfileComposerExporter {
  ProfileComposerExporter._();

  static Future<Uint8List?> capture(
    GlobalKey repaintKey, {
    double pixelRatio = 3,
  }) async {
    final boundary =
        repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bd = await image.toByteData(format: ui.ImageByteFormat.png);
    return bd?.buffer.asUint8List();
  }
}
