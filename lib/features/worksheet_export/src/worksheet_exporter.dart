import 'dart:typed_data';

import 'docx/worksheet_docx_writer.dart';
import 'figure_rasterizer.dart';
import 'model/worksheet_model.dart';
import 'model/worksheet_request.dart';
import 'pdf/worksheet_pdf_writer.dart';

/// PDF 글꼴 (TTF). 앱: 콘텐츠 패키지가 번들한 GothicA1 (`fonts/GothicA1-{Regular,Bold}.ttf`) 을 rootBundle 로 읽어 넘긴다.
class WorksheetFonts {
  const WorksheetFonts({required this.regular, required this.bold, this.hanja});
  final ByteData regular, bold;

  /// 한자(CJK) 보조 글꼴 TTF (번들 NotoSansKR 한자 부분집합). 본문 글꼴에 없는 한자를 이 글꼴로 그린다. 없으면 한자는 ? 로 바뀐다.
  final ByteData? hanja;
}

/// 공용 학습지 진입점: 요청 하나 → 파일 바이트 (Word 또는 PDF). 두 포맷은 같은 문항 묶음을 쓴다.
class WorksheetExporter {
  WorksheetExporter._();

  /// [rasterizer] 가 있으면 그래프 등 그림 자료를 PNG 로 넣는다 (앱: [OffscreenFigureRasterizer]).
  static Future<Uint8List> render(
    WorksheetRequest req, {
    WorksheetFonts? fonts,
    List<WorksheetProblem>? problems,
    WorksheetFigureRasterizer? rasterizer,
    MaterialImage? closingBanner,
  }) async {
    var probs = req.composition.hasProblems
        ? (problems ?? ProblemPicker.pick(req.unit, req.counts, seed: req.seed))
        : const <WorksheetProblem>[];
    if (WorksheetFigureResolver.needs(req, probs)) {
      final (r2, p2) = await WorksheetFigureResolver.resolve(
        req,
        probs,
        rasterizer,
      );
      req = r2;
      probs = p2;
    }
    switch (req.format) {
      case WorksheetFormat.docx:
        return WorksheetDocxWriter.build(
          req,
          problems: probs,
          closingBanner: closingBanner,
        );
      case WorksheetFormat.pdf:
        if (fonts == null)
          throw ArgumentError('PDF 는 글꼴(WorksheetFonts)이 필요합니다.');
        return WorksheetPdfWriter.build(
          req,
          regularFont: fonts.regular,
          boldFont: fonts.bold,
          hanjaFont: fonts.hanja,
          problems: probs,
          closingBanner: closingBanner,
        );
    }
  }
}
