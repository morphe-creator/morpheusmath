/// 신규 콘텐츠 공용 학습지(Word · PDF) 만들기 — 앱 연결부 (2026-12-04 PC 이식).
///
/// 단원 화면의 「학습지」 버튼 → [openWorksheetExport]
///   → 설정 시트(요약/설명 × 개념만/개념+문제/문제만, 문항 수 자동 상한 최대 50)
///   → [WorksheetExporter.render] → [MathWorksheetExporter.preferredSaveDirectory] 에 저장
///   → [showDocumentSavedDialog] (공유 · 인쇄).
/// 학생은 PDF 만, 선생님 구독은 Word 도 ([allowedContentExts] 와 같은 규칙).
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/content_download/content_download_flow.dart';
import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

/// 어댑터 id (registry 의 각 어댑터 id 와 같다)
abstract final class WorksheetAdapterIds {
  static const highSocialCore = 'high_social_core';
  static const highSocialHistGeo = 'high_social_hist_geo';
  static const highSocialWorldHist = 'high_social_world_hist';
  static const highElectiveSci = 'high_elective_sci';
  static const highMechEnergy = 'high_mech_energy_v2';
  static const midSciV2 = 'mid_sci_v2';
  static const midSocialV2 = 'mid_social_v2';
  static const elemSocial = 'elem_social';

  /// 고등 사회 v2 과목(SubjArea.name) → 어댑터
  static String highSocialFor(String areaName) => switch (areaName) {
        'korhist' || 'korgeo' || 'worldgeo' => highSocialHistGeo,
        'eastasia' || 'worldhist' => highSocialWorldHist,
        _ => highSocialCore,
      };

  /// 고등 선택과학 v2 과목(SciArea.name) → 어댑터
  static String highSciFor(String areaName) => areaName == 'mechanics' ? highMechEnergy : highElectiveSci;
}

/// 레지스트리 · 글꼴 캐시. 어댑터는 처음 쓸 때 한 번만 단원을 만든다.
class WorksheetExportHub {
  WorksheetExportHub._();

  static final WorksheetRegistry registry = WorksheetRegistry.standard();

  /// PDF 글꼴 (번들 GothicA1, 학습지 전용 — 앱 글꼴은 바꾸지 않는다)
  static const fontRegularAsset = 'assets/fonts/worksheet/GothicA1-Regular.ttf';
  static const fontBoldAsset = 'assets/fonts/worksheet/GothicA1-Bold.ttf';

  /// 한자(CJK) 보조 글꼴 — 본문 글꼴에 없는 한자(例: 記述, 仁)가 ? 로 바뀌지 않게 PDF 에 함께 쓴다 (Noto Sans KR 한자 부분집합, OFL)
  static const fontHanjaAsset = 'assets/fonts/worksheet/NotoSansKR-Hanja-Regular.ttf';

  static WorksheetFonts? _fonts;

  static Future<WorksheetFonts> fonts() async {
    final cached = _fonts;
    if (cached != null) return cached;
    ByteData? hanja;
    try {
      hanja = await rootBundle.load(fontHanjaAsset);
    } catch (_) {
      hanja = null; // 보조 글꼴이 없으면 한자만 ? 로 바뀐다 (학습지는 그대로 만든다)
    }
    return _fonts = WorksheetFonts(regular: await rootBundle.load(fontRegularAsset), bold: await rootBundle.load(fontBoldAsset), hanja: hanja);
  }

  /// 마지막 쪽 모페스쿨 QR 홍보 배너 (2026-12-13). 에셋이 없거나 읽기 실패면 null → 배너 없이 안내 문구만.
  static const closingBannerAsset = 'assets/images/worksheet_promo_banner.png';
  static const closingBannerWidthPx = 1907;
  static const closingBannerHeightPx = 762;

  static MaterialImage? _closingBanner;
  static bool _closingBannerTried = false;

  static Future<MaterialImage?> closingBanner() async {
    if (_closingBannerTried) return _closingBanner;
    _closingBannerTried = true;
    try {
      final data = await rootBundle.load(closingBannerAsset);
      _closingBanner = MaterialImage(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        closingBannerWidthPx,
        closingBannerHeightPx,
      );
    } catch (_) {
      _closingBanner = null;
    }
    return _closingBanner;
  }

  /// [adapterId] 어댑터 안에서만 단원을 찾는다(다른 과목 단원은 만들지 않음).
  static WorksheetUnitSpec? unitOf(String adapterId, String unitId) {
    for (final a in registry.adapters) {
      if (a.id != adapterId) continue;
      for (final u in a.units) {
        if (u.id == unitId) return u;
      }
    }
    return null;
  }
}

/// 학생 PDF · 선생님 PDF + Word
List<WorksheetFormat> worksheetFormatsFor({required bool teacher}) => [
      for (final e in allowedContentExts(isTeacher: teacher))
        for (final f in WorksheetFormat.values)
          if (f.ext == e) f,
    ];

/// 단원 학습지 만들기 전체 흐름. 취소 · 실패는 안내만 하고 조용히 끝난다.
Future<void> openWorksheetExport(BuildContext context, WidgetRef ref, {required String adapterId, required String unitId}) async {
  final unit = WorksheetExportHub.unitOf(adapterId, unitId);
  if (unit == null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text('이 단원은 아직 학습지를 만들 수 없어요.')),
    );
    return;
  }
  await openWorksheetExportForUnit(context, ref, unit: unit);
}

/// Bundled TXT subjects already hold the parsed unit, so no registry lookup is needed.
Future<void> openWorksheetExportForUnit(
  BuildContext context, WidgetRef ref, {required WorksheetUnitSpec unit}
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  void snack(String m) => messenger?.showSnackBar(SnackBar(content: Text(m)));


  bool teacher;
  try {
    teacher = contentDownloadIsTeacher(ref);
  } catch (_) {
    teacher = false;
  }
  if (!context.mounted) return;
  final req = await showWorksheetExportOptionsSheet(context, unit, allowedFormats: worksheetFormatsFor(teacher: teacher));
  if (req == null || !context.mounted) return;

  final nav = Navigator.of(context, rootNavigator: true);
  var busyOpen = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28, vertical: 22),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.6)),
              SizedBox(width: 16),
              Text('학습지를 만들고 있어요…', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      ),
    ),
  ).whenComplete(() => busyOpen = false);

  void closeBusy() {
    if (busyOpen && nav.mounted) {
      busyOpen = false;
      nav.pop();
    }
  }

  try {
    // 진행 표시가 먼저 그려지도록 한 프레임 양보
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final fonts = req.format == WorksheetFormat.pdf ? await WorksheetExportHub.fonts() : null;
    final banner = await WorksheetExportHub.closingBanner();
    final bytes = await WorksheetExporter.render(req, fonts: fonts, rasterizer: OffscreenFigureRasterizer(), closingBanner: banner);
    final dir = await MathWorksheetExporter.preferredSaveDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}${req.fileName}');
    await file.writeAsBytes(bytes, flush: true);
    closeBusy();
    if (!context.mounted) return;
    await showDocumentSavedDialog(
      context: context,
      filePath: file.path,
      shareText: '모페스쿨 학습지 · ${unit.badge} ${unit.title}',
      shareSubject: '모페스쿨 학습지',
      bullets: [
        '${req.docType.label} · ${req.composition.label}${req.composition.hasProblems ? ' · ${req.total}문항' : ''}',
        '${req.format.label} 파일',
      ],
    );
  } catch (e) {
    closeBusy();
    snack('학습지 만들기 실패: $e');
  }
}
