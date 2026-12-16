import 'dart:io';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

/// 학습지 PDF 글꼴: 앱에 번들한 학습지 전용 GothicA1 (assets/fonts/worksheet).
const _pdfFonts = 'assets/fonts/worksheet';

/// 그림 래스터화 시험용 글꼴 (기존 시험 고정물)
const _fixtureFonts = 'test/fixtures/mid_sci_v2_fonts';

WorksheetFonts pdfFonts() => WorksheetFonts(
      regular: ByteData.view(File('$_pdfFonts/GothicA1-Regular.ttf').readAsBytesSync().buffer),
      bold: ByteData.view(File('$_pdfFonts/GothicA1-Bold.ttf').readAsBytesSync().buffer),
      hanja: ByteData.view(File('$_pdfFonts/NotoSansKR-Hanja-Regular.ttf').readAsBytesSync().buffer),
    );

Future<void> _font(String family, List<String> paths) async {
  final l = FontLoader(family);
  for (final p in paths) {
    final f = File(p);
    if (f.existsSync()) l.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
  }
  await l.load();
}

/// flutter SDK 의 MaterialIcons (없으면 건너뜀)
String? _materialIcons() {
  final roots = <String>[
    if (Platform.environment['FLUTTER_ROOT'] != null) Platform.environment['FLUTTER_ROOT']!,
  ];
  var d = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    roots.add(d.path);
    d = d.parent;
  }
  for (final r in roots) {
    for (final rel in ['bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf', 'material_fonts/MaterialIcons-Regular.otf']) {
      final f = File('$r/$rel');
      if (f.existsSync()) return f.path;
    }
  }
  return null;
}

/// 그림 래스터화용 글꼴 (콘텐츠 템플릿과 같은 family 이름 'K' · 'MI')
Future<void> loadAppFonts() async {
  const f = _fixtureFonts;
  await _font('K', ['$f/GothicA1-Regular.ttf', '$f/GothicA1-Medium.ttf', '$f/GothicA1-Bold.ttf', '$f/GothicA1-ExtraBold.ttf']);
  await _font('MI', ['$f/NotoSerif-Italic.ttf']);
  // 그림 글꼴 — 앱과 같은 번들 GothicA1 (family: pubspec 의 ElemKoK · 코드 안 'GothicA1' · 테마 기본 'Roboto')
  // 글꼴 지정이 빠진 글자가 flutter test 기본 글꼴(Ahem)의 검은 네모(■)로 나오지 않게 한다.
  final gothic = [
    '$_pdfFonts/GothicA1-Regular.ttf',
    'assets/fonts/elem_ko/GothicA1-Medium.ttf',
    '$_pdfFonts/GothicA1-Bold.ttf',
    'assets/fonts/elem_ko/GothicA1-ExtraBold.ttf',
  ];
  for (final family in ['ElemKoK', 'GothicA1', 'Roboto', 'Noto Sans KR']) {
    await _font(family, gothic);
  }
  final icons = _materialIcons();
  if (icons != null) await _font('MaterialIcons', [icons]);
}

final registry = WorksheetRegistry.standard();

/// 시험 산출물은 시스템 임시 폴더에만 쓴다(프로젝트 폴더를 더럽히지 않음).
Directory outDir(String name) => Directory('${Directory.systemTemp.path}/morpheus_worksheet_test/$name')..createSync(recursive: true);
