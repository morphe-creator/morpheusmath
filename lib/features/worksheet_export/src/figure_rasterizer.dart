import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:morpheusmath/features/science/mid_sci_v2/common.dart' as mid_sci_common;
import 'package:morpheusmath/features/social/high_v2/common.dart' as social_common;
import 'package:morpheusmath/templates/node_v2/node_common.dart' as node_common;

import 'model/worksheet_model.dart';
import 'model/worksheet_request.dart';

/// 그림 글자 글꼴 — pubspec 의 학습지 번들 GothicA1 family 이름(ElemKoK). 한글 · 영문 · 숫자 · 기호(· ? ① 등)를 모두 갖고 있다.
/// 지정하지 않으면 flutter test 의 기본 글꼴(Ahem)이 글자를 검은 네모(■)로 그린다.
const kWorksheetFigureFont = 'ElemKoK';

/// 같은 글꼴을 쓰는 보조 목록 (앱 화면과 같은 순서)
const kWorksheetFigureFontFallback = [kWorksheetFigureFont, 'Roboto', 'Noto Sans KR', 'sans-serif'];

/// 그림 자료 → PNG. 앱 화면의 자료 카드 위젯을 화면 밖에서 그대로 그려 학습지에 넣는다.
abstract class WorksheetFigureRasterizer {
  Future<MaterialImage> rasterize(MaterialFigure f);
}

/// 화면 밖 렌더 트리로 위젯을 그려 PNG 를 만든다 (앱 · flutter test 공용).
/// flutter test 에서는 `tester.runAsync` 안에서 부른다.
class OffscreenFigureRasterizer implements WorksheetFigureRasterizer {
  OffscreenFigureRasterizer({this.logicalWidth = 640, this.pixelRatio = 2.0, this.wrap});

  final double logicalWidth;
  final double pixelRatio;

  /// 앱 테마 · 글꼴을 입히는 감싸기 (예: 콘텐츠 패키지의 Theme). 없으면 흰 바탕 Material.
  final Widget Function(Widget child)? wrap;

  final _cache = <String, MaterialImage>{};

  @override
  Future<MaterialImage> rasterize(MaterialFigure f) async {
    final hit = _cache[f.key];
    if (hit != null) return hit;
    if (f.key.startsWith(kAssetFigurePrefix)) {
      final asset = await _asset(f);
      if (asset != null) return _cache[f.key] = asset;
    }
    final size = Size(logicalWidth, logicalWidth / f.aspect);
    // 템플릿 글자 전역(gFont)이 비어 있으면(null) flutter test 에서 Ahem 으로 떨어져 ■ 가 된다 → 그리는 동안만 번들 글꼴을 지정
    final restore = wrap == null ? _useFigureFontGlobals() : null;
    final Uint8List png;
    try {
      png = await _render(f.build(), size);
    } finally {
      restore?.call();
    }
    final img = MaterialImage(png, (size.width * pixelRatio).round(), (size.height * pixelRatio).round(), caption: f.caption);
    return _cache[f.key] = img;
  }

  /// 세 템플릿 패키지(중등과학 v2 · 고등 v2 사회/과학 · node_v2)의 글꼴 전역을 [kWorksheetFigureFont] 로 바꾸고, 되돌리는 함수를 준다.
  /// (MT · TextPainter 는 gFont 가 null 이면 상위 글꼴을 이어받지 않고 기본 글꼴로 그린다)
  static void Function() _useFigureFontGlobals() {
    final a = mid_sci_common.gFont, b = social_common.gFont, c = node_common.gFont;
    final fa = mid_sci_common.gFontFallback, fb = social_common.gFontFallback, fc = node_common.gFontFallback;
    mid_sci_common.gFont = social_common.gFont = node_common.gFont = kWorksheetFigureFont;
    mid_sci_common.gFontFallback = social_common.gFontFallback = node_common.gFontFallback = kWorksheetFigureFontFallback;
    return () {
      mid_sci_common.gFont = a;
      social_common.gFont = b;
      node_common.gFont = c;
      mid_sci_common.gFontFallback = fa;
      social_common.gFontFallback = fb;
      node_common.gFontFallback = fc;
    };
  }

  /// 앱 그림 파일(webp · png) → PNG. 큰 원본은 가로 [assetMaxWidth] px 로 줄인다 (흰 바탕 인쇄용).
  static const assetMaxWidth = 1100;

  Future<MaterialImage?> _asset(MaterialFigure f) async {
    try {
      final data = await rootBundle.load(f.key.substring(kAssetFigurePrefix.length));
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final probe = await ui.instantiateImageCodec(bytes);
      final first = await probe.getNextFrame();
      final w0 = first.image.width;
      first.image.dispose();
      probe.dispose();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: w0 > assetMaxWidth ? assetMaxWidth : null);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      final out = png == null ? null : MaterialImage(png.buffer.asUint8List(), img.width, img.height, caption: f.caption);
      img.dispose();
      codec.dispose();
      return out;
    } catch (_) {
      return null;
    }
  }

  /// 그림 안 모든 글자(Text · DefaultTextStyle · 테마 글자 모양)에 [kWorksheetFigureFont] 를 입힌다.
  static Widget _withFigureFont(Widget child) => Builder(
        builder: (context) {
          final t = Theme.of(context);
          return Theme(
            data: t.copyWith(
              textTheme: t.textTheme.apply(fontFamily: kWorksheetFigureFont, fontFamilyFallback: kWorksheetFigureFontFallback),
              primaryTextTheme: t.primaryTextTheme.apply(fontFamily: kWorksheetFigureFont, fontFamilyFallback: kWorksheetFigureFontFallback),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontFamily: kWorksheetFigureFont, fontFamilyFallback: kWorksheetFigureFontFallback),
              child: child,
            ),
          );
        },
      );

  Future<Uint8List> _render(Widget widget, Size size) async {
    final boundary = RenderRepaintBoundary();
    final view = ui.PlatformDispatcher.instance.implicitView ?? ui.PlatformDispatcher.instance.views.first;
    final renderView = RenderView(
      view: view,
      child: RenderPositionedBox(alignment: Alignment.center, child: boundary),
      configuration: ViewConfiguration(logicalConstraints: BoxConstraints.tight(size), physicalConstraints: BoxConstraints.tight(size * pixelRatio), devicePixelRatio: pixelRatio),
    );
    final pipeline = PipelineOwner()..rootNode = renderView;
    renderView.prepareInitialFrame();
    final build = BuildOwner(focusManager: FocusManager());
    Widget child = Material(color: Colors.white, child: SizedBox.fromSize(size: size, child: widget));
    child = wrap != null ? wrap!(child) : _withFigureFont(child);
    final root = RenderObjectToWidgetAdapter<RenderBox>(
      container: boundary,
      child: MediaQuery(
        data: MediaQueryData(size: size, devicePixelRatio: pixelRatio),
        child: Directionality(textDirection: TextDirection.ltr, child: child),
      ),
    ).attachToRenderTree(build);
    build.buildScope(root);
    build.finalizeTree();
    pipeline.flushLayout();
    pipeline.flushCompositingBits();
    pipeline.flushPaint();
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }
}

/// 앱 그림 파일을 그대로 넣는 그림 키 머리 (예: `asset:assets/images/sci_u03_01.webp`)
const kAssetFigurePrefix = 'asset:';

/// 앱 그림 파일 → 학습지 그림 (래스터라이저가 파일을 PNG 로 바꾼다. 실패하면 [build] 위젯을 그린다)
MaterialFigure assetFigure(String assetPath, {double aspect = 16 / 10, String? caption}) =>
    MaterialFigure('$kAssetFigurePrefix$assetPath', () => Image.asset(assetPath, fit: BoxFit.contain), aspect: aspect, caption: caption);

/// 요청 · 문항의 그림 자료를 모두 PNG 로 바꾼다.
class WorksheetFigureResolver {
  static bool _blockNeeds(ConceptBlock b) => switch (b) {
        ConceptFigure(:final figure) => figure is MaterialFigure,
        ConceptScene(:final figure) => figure is MaterialFigure,
        ConceptQuestion(:final figure) => figure is MaterialFigure,
        ConceptFigureStrip(:final cuts) => cuts.any((c) => c.figure is MaterialFigure),
        _ => false,
      };

  static bool needs(WorksheetRequest req, List<WorksheetProblem> probs) =>
      probs.any((p) => p.hasFigure) || (req.composition.hasConcept && req.unit.conceptFor(req.docType).any(_blockNeeds));

  static Future<(WorksheetRequest, List<WorksheetProblem>)> resolve(WorksheetRequest req, List<WorksheetProblem> probs, WorksheetFigureRasterizer? r) async {
    Future<ProblemMaterial?> conv(ProblemMaterial m) async {
      if (m is! MaterialFigure) return m;
      if (r == null) return null; // 래스터라이저가 없으면 그림을 뺀다 (문항 글 · 보기는 남김)
      return r.rasterize(m);
    }

    /// 개념 파트 그림: 실패해도 학습지는 만든다 (그림만 빠짐)
    Future<ProblemMaterial?> convSafe(ProblemMaterial? m) async {
      if (m == null) return null;
      try {
        return await conv(m);
      } catch (_) {
        return null;
      }
    }

    final outProbs = <WorksheetProblem>[];
    for (final p in probs) {
      if (!p.hasFigure) {
        outProbs.add(p);
        continue;
      }
      final ms = <ProblemMaterial>[];
      for (final m in p.materials) {
        final c = await conv(m);
        if (c != null) ms.add(c);
      }
      outProbs.add(p.withMaterials(ms));
    }
    var outReq = req;
    if (req.composition.hasConcept) {
      final blocks = <ConceptBlock>[];
      var changed = false;
      for (final b in req.unit.conceptFor(req.docType)) {
        if (!_blockNeeds(b)) {
          blocks.add(b);
          continue;
        }
        changed = true;
        switch (b) {
          case ConceptFigure(:final figure):
            final c = await (r == null ? conv(figure) : convSafe(figure));
            if (c != null) {
              blocks.add(ConceptFigure(c));
            } else if (figure is MaterialFigure && (figure.altText ?? '').isNotEmpty) {
              blocks.add(ConceptParagraph(figure.altText!));
            }
          case ConceptScene():
            blocks.add(b.withFigure(await convSafe(b.figure)));
          case ConceptQuestion():
            blocks.add(b.withFigure(await convSafe(b.figure)));
          case ConceptFigureStrip(:final cuts, :final title, :final note):
            blocks.add(ConceptFigureStrip([for (final c in cuts) c.withFigure(await convSafe(c.figure))], title: title, note: note));
          default:
            blocks.add(b);
        }
      }
      if (changed) {
        outReq = WorksheetRequest(
          unit: req.unit.withConcept(req.docType, blocks),
          docType: req.docType,
          composition: req.composition,
          format: req.format,
          counts: req.counts,
          seed: req.seed,
          includeAnswers: req.includeAnswers,
          examPaper: req.examPaper,
        );
      }
    }
    return (outReq, outProbs);
  }
}
