// 신규 학습소 계열마다 1개 단원씩 Word · PDF 실제 추출 (임시 폴더 families/) — 8계열
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

/// (계열 번호 · 이름, 어댑터 id, 단원 고르기, 문서 종류들)
final picks = <(String, String, int, List<WorksheetDocType>)>[
  ('F1_초등사회v2', 'elem_social', 4, [WorksheetDocType.summary]),
  ('F2_중등사회v2', 'mid_social_v2', 0, [WorksheetDocType.summary]),
  ('F3_고등통합사회', 'high_social_core', 0, [WorksheetDocType.summary, WorksheetDocType.explanation]),
  ('F4_고등한국사지리', 'high_social_hist_geo', 0, [WorksheetDocType.summary]),
  ('F5_고등세계사', 'high_social_world_hist', 0, [WorksheetDocType.summary]),
  ('F6_고등선택과학', 'high_elective_sci', 0, [WorksheetDocType.summary]),
  ('F7_역학과에너지v2', 'high_mech_energy_v2', 0, [WorksheetDocType.summary]),
  ('F8_중등과학v2', 'mid_sci_v2', 2, [WorksheetDocType.summary]),
];

void main() {
  testWidgets('계열별 샘플', (tester) async {
    await tester.runAsync(loadAppFonts);
    final fonts = pdfFonts();
    final raster = OffscreenFigureRasterizer();
    final dir = outDir('families');
    final index = <String>['family\tunit\tbadge\ttitle\tdoc\tproblems\tdocx\tpdf'];
    for (final (name, adapterId, idx, docs) in picks) {
      final a = registry.adapters.firstWhere((a) => a.id == adapterId);
      final u = a.units[idx.clamp(0, a.units.length - 1)];
      final cap = WorksheetCapacity.of(u);
      final counts = cap.split(cap.maxTotal < 10 ? cap.maxTotal : 10);
      for (final dt in docs) {
        final base = '${name}_${u.badge.replaceAll(RegExp(r'[\s()/]+'), '')}_${dt.label}_개념+문제';
        for (final f in WorksheetFormat.values) {
          final req = WorksheetRequest(unit: u, docType: dt, format: f, counts: counts, seed: 3);
          final bytes = await tester.runAsync(() => WorksheetExporter.render(req, fonts: fonts, rasterizer: raster));
          File('${dir.path}/$base.${f.ext}').writeAsBytesSync(bytes!);
        }
        index.add([name, u.id, u.badge, u.title, dt.label, counts.values.fold<int>(0, (x, y) => x + y), '$base.docx', '$base.pdf'].join('\t'));
      }
    }
    File('${dir.path}/index.tsv').writeAsStringSync('${index.join('\n')}\n');
  });
}
