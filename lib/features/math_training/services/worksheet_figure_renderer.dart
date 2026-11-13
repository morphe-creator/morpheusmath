import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

/// 시험지용 도형 이미지 렌더러.
///
/// 앱과 동일한 [GeometryDiagramPanel] 을 오프스크린에 그려 PNG 로 캡처합니다.
/// Word 내보내기 시 [MathWorksheetExporter] 에 넘깁니다.
class WorksheetFigureRenderer {
  WorksheetFigureRenderer._();

  /// 논리 픽셀 크기 (2열 시험지 칸에 맞춤)
  static const Size defaultLogicalSize = Size(300, 188);

  /// 캡처 배율 (선명도)
  static const double defaultPixelRatio = 2.0;

  /// 앱 칠판에 가까운 배경
  static const Color captureBackground = Color(0xFF1A2332);

  /// [problems] 중 geometryExtras 가 있는 문항만 렌더.
  /// 키 = 전체 리스트 0-based 인덱스.
  static Future<Map<int, Uint8List>> renderAll(
    BuildContext context,
    List<MathProblem> problems, {
    void Function(int done, int total)? onProgress,
    Size logicalSize = defaultLogicalSize,
    double pixelRatio = defaultPixelRatio,
  }) async {
    final indices = <int>[];
    for (var i = 0; i < problems.length; i++) {
      if (problems[i].geometryExtras != null) indices.add(i);
    }
    final out = <int, Uint8List>{};
    if (indices.isEmpty) {
      onProgress?.call(0, 0);
      return out;
    }

    for (var n = 0; n < indices.length; n++) {
      if (!context.mounted) break;
      final i = indices[n];
      final extras = problems[i].geometryExtras!;
      final png = await renderGeometry(
        context,
        extras,
        logicalSize: logicalSize,
        pixelRatio: pixelRatio,
      );
      if (png != null && png.isNotEmpty) {
        out[i] = png;
      }
      onProgress?.call(n + 1, indices.length);
    }
    return out;
  }

  /// 단일 도형 extras → PNG 바이트.
  static Future<Uint8List?> renderGeometry(
    BuildContext context,
    GeometryDiagramExtras extras, {
    Size logicalSize = defaultLogicalSize,
    double pixelRatio = defaultPixelRatio,
  }) async {
    if (!context.mounted) return null;

    OverlayState? overlay;
    try {
      overlay = Overlay.of(context, rootOverlay: true);
    } catch (_) {
      return null;
    }

    final boundaryKey = GlobalKey();
    final entry = OverlayEntry(
      builder: (ctx) {
        // 화면 밖 — 레이아웃은 수행, 사용자에게는 안 보임
        return Positioned(
          left: -logicalSize.width - 80,
          top: 0,
          child: IgnorePointer(
            child: Material(
              color: captureBackground,
              elevation: 0,
              child: SizedBox(
                width: logicalSize.width,
                height: logicalSize.height,
                child: MediaQuery(
                  data: MediaQueryData(
                    size: logicalSize,
                    devicePixelRatio: pixelRatio,
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: RepaintBoundary(
                      key: boundaryKey,
                      child: ColoredBox(
                        color: captureBackground,
                        child: GeometryDiagramPanel(
                          extras: extras,
                          expand: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    try {
      // 레이아웃·페인트 완료 대기
      await Future<void>.delayed(Duration.zero);
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 32));
      await WidgetsBinding.instance.endOfFrame;

      final boundary = boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: pixelRatio);
      try {
        final bd = await image.toByteData(format: ui.ImageByteFormat.png);
        return bd?.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } catch (e, st) {
      debugPrint('WorksheetFigureRenderer.renderGeometry failed: $e\n$st');
      return null;
    } finally {
      entry.remove();
    }
  }
}
