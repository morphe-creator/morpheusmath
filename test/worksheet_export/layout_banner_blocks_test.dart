// 2026-12-14: 3안 헤드 배너 · 개념 1단 → 문제 2단 → QR 배너 1단 · 대화 장면 · 확인 물음 · 키프레임 · 고등 소단원
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show FontLoader;
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';

import 'support.dart';

Future<MaterialImage> _png(int w, int h, int color) async {
  final rec = ui.PictureRecorder();
  ui.Canvas(rec).drawRect(ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), ui.Paint()..color = ui.Color(color));
  final pic = rec.endRecording();
  final img = await pic.toImage(w, h);
  final data = (await img.toByteData(format: ui.ImageByteFormat.png))!;
  img.dispose();
  pic.dispose();
  return MaterialImage(Uint8List.fromList(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)), w, h);
}

String _doc(List<int> bytes) => utf8.decode(ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content as List<int>);

List<int> _sectionCols(String xml) => [
      for (final s in RegExp(r'<w:sectPr\b.*?</w:sectPr>', dotAll: true).allMatches(xml))
        int.parse(RegExp(r'<w:cols\b[^>]*w:num="(\d+)"').firstMatch(s[0]!)?.group(1) ?? '1'),
    ];

const _course = WorksheetCourse(id: 'test/blocks', label: '통합과학', gradeLabel: '고1', themeColor: 0xFF2F6FDE);

WorksheetUnitSpec _blockUnit(MaterialImage img, {int bigTurns = 4}) => WorksheetUnitSpec(
      id: 'test-blocks',
      badge: '통과-07',
      title: '전자기 유도',
      subtitle: '자석과 코일로 전류가 생기는 까닭을 설명할 수 있다.',
      course: _course,
      summary: const [ConceptHeading('요약'), ConceptParagraph('요약 문단')],
      explanation: [
        const ConceptHeading('개념 · 전자기 유도'),
        ConceptScene(figure: img, caption: '코일 속으로 자석을 넣는 장면', turns: [
          for (var i = 0; i < bigTurns; i++) (i.isEven ? DialogueSpeaker.horong : DialogueSpeaker.student, '자석을 코일에 넣으면 검류계 바늘이 움직여요. ($i)'),
        ]),
        ConceptQuestion('자석을 더 빨리 넣으면 유도 전류의 세기는 어떻게 될까요?',
            choices: const ['약해진다', '그대로다', '세진다'], answerIndex: 2, reaction: const ['맞아요! 자기 선속이 빨리 변할수록 유도 전류가 세져요.'], lead: '검류계 바늘의 크기를 보세요.'),
        ConceptFigureStrip([
          FigureStripCut(figure: img, label: '① 자석 멀리'),
          FigureStripCut(figure: img, label: '② 자석 접근'),
          const FigureStripCut(label: '③ 자석 정지', detail: '바늘 0 · 전류 없음'),
        ], title: '실험 · 자석과 코일'),
      ],
      sources: [
        FixedProblemSource(kind: WorksheetProblemKind.practice, label: '실전', problems: [
          for (var i = 0; i < 6; i++)
            WorksheetProblem(kind: WorksheetProblemKind.practice, stem: '문항 $i: 코일의 감은 수가 $i배가 되면?', choices: const ['1', '2', '3', '4', '5'], answerIndex: i % 5, explanation: const ['해설']),
        ]),
      ],
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fonts = pdfFonts();

  test('3안 헤드 배너: Word = 네이비 카드 · 골드 브랜드 태그 · 연회색 기입 줄', () async {
    final u = registry.unitById('통사1-08')!;
    final req = WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, counts: WorksheetCapacity.of(u).split(8), seed: 3);
    final xml = _doc(await WorksheetExporter.render(req));
    final head = xml.substring(0, xml.indexOf('</w:tbl>'));
    expect(head, contains('MORPHEUS SCHOOL'));
    expect(head, contains('w:fill="051B45"'));
    expect(head, contains('w:fill="1E3A5F"'));
    expect(head, contains('D8B86A'));
    expect(head, contains('w:fill="F2F5F9"'));
    expect(head, contains('학습 단원'));
    expect(head, contains(u.title));
    expect(head, isNot(contains('w:color="B45309"')));
  });

  test('Word 구역: 개념 1단 → 문제 2단(space 420 · 세로선) → QR 배너 1단 전체 폭', () async {
    final banner = await _png(1907, 762, 0xFFDCE8FF);
    for (final answers in [true, false]) {
      final u = registry.unitById('통사1-08')!;
      final req = WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, counts: WorksheetCapacity.of(u).split(8), seed: 3, includeAnswers: answers);
      final xml = _doc(await WorksheetExporter.render(req, closingBanner: banner));
      final cols = _sectionCols(xml);
      expect(cols.first, 1, reason: '개념정리 1단');
      expect(cols, contains(2), reason: '문제 2단');
      expect(cols.last, 1, reason: '마지막 QR 배너 1단');
      for (final t in RegExp(r'<w:cols\b[^>]*w:num="2"[^>]*/>').allMatches(xml)) {
        expect(t[0], contains('w:space="420"'));
        expect(t[0], contains('w:sep="1"'));
      }
      final qr = xml.indexOf('모페스쿨 앱 다운로드 안내 QR');
      expect(qr, greaterThan(xml.lastIndexOf('w:num="2"')), reason: '배너는 2단 구역 뒤 (마지막 1단 구역)');
      final cx = int.parse(RegExp(r'<wp:extent cx="(\d+)"').allMatches(xml).last[1]!);
      expect(cx, 10206 * 635, reason: '배너 = 본문 전체 폭');
    }
  });

  testWidgets('대화 장면 · 확인 물음 · 키프레임: Word · PDF (학생용 · 정답 포함 · 긴 장면)', (tester) async {
    await tester.runAsync(() async {
      final img = await _png(640, 400, 0xFF9CC3F5);
      final banner = await _png(1907, 762, 0xFFDCE8FF);
      for (final big in [4, 90]) {
        final u = _blockUnit(img, bigTurns: big);
        for (final answers in [true, false]) {
          final req = WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, counts: const {WorksheetProblemKind.practice: 6}, seed: 1, includeAnswers: answers);
          final xml = _doc(await WorksheetExporter.render(req, closingBanner: banner));
          expect(xml, contains('확인 물음'));
          expect(xml, contains('자석을 더 빨리 넣으면'));
          expect(xml, contains('① 자석 멀리'));
          expect(xml, contains('③ 자석 정지'));
          expect(xml, contains(kFigureStripNote));
          expect(xml, contains('호롱이'));
          expect(xml, isNot(contains('은설')));
          expect(xml, isNot(contains('흑설')));
          if (answers) {
            expect(xml, contains('세진다'));
            expect(xml, contains('자기 선속이 빨리 변할수록'));
          } else {
            expect(xml, contains('내 답'));
            expect(xml, isNot(contains('자기 선속이 빨리 변할수록')));
          }
          expect(_sectionCols(xml).first, 1);
          expect(_sectionCols(xml), contains(2));

          final pdf = await WorksheetExporter.render(
            WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, format: WorksheetFormat.pdf, counts: req.counts, seed: 1, includeAnswers: answers),
            fonts: fonts,
            closingBanner: banner,
          );
          expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
          expect(pdf.length, greaterThan(20000));
        }
      }
    });
  });

  test('PDF: 3안 헤드 배너 + 개념(1단) + 문제(2단) + QR 배너 — 실제 단원 조합 예외 없음', () async {
    final banner = await _png(1907, 762, 0xFFDCE8FF);
    for (final id in ['통사1-08', 'mid_sci_v2_u03', '역학-02']) {
      final u = registry.unitById(id)!;
      for (final comp in WorksheetComposition.values) {
        final pdf = await WorksheetExporter.render(
          WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, composition: comp, format: WorksheetFormat.pdf, counts: WorksheetCapacity.of(u).split(10), seed: 2),
          fonts: fonts,
          closingBanner: banner,
        );
        expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-', reason: '$id ${comp.label}');
      }
    }
  });

  test('중등 과학: 개념 그림 장면 · 확인 물음 · 실험 키프레임으로 옮긴다', () {
    final units = registry.allUnits.where((u) => u.id.startsWith('mid_sci_v2')).toList();
    expect(units, isNotEmpty);
    expect(units.any((u) => u.explanation.any((b) => b is ConceptQuestion)), isTrue);
    expect(units.any((u) => u.explanation.any((b) => b is ConceptScene)), isTrue);
    final strips = [for (final u in units) ...u.explanation.whereType<ConceptFigureStrip>()];
    for (final s in strips) {
      expect(s.cuts.length, inInclusiveRange(1, 3));
    }
  });

  for (final id in [
    WorksheetAdapterIds.highSocialCore,
    WorksheetAdapterIds.highSocialHistGeo,
    WorksheetAdapterIds.highSocialWorldHist,
    WorksheetAdapterIds.highElectiveSci,
    WorksheetAdapterIds.highMechEnergy,
  ]) {
    test('$id: 소단원(Step) 목록 · 소단원만 고르면 그 문항 · 개념만', () {
      final groups = worksheetRangeGroups(id);
      expect(groups, isNotEmpty);
      final units = [for (final g in groups) ...g.units];
      expect(units.every((u) => u.topics.isNotEmpty), isTrue);
      final u = units.firstWhere((u) => u.topics.length >= 2, orElse: () => units.first);
      final keep = u.topics.first;
      final r = WorksheetRange.build(WorksheetRangeSelection([u], topics: {u.id: {keep}}));
      final full = WorksheetRange.build(WorksheetRangeSelection([u]));
      final ps = r.pick(r.capacity.split(r.capacity.maxTotal), seed: 1);
      for (final p in ps) {
        expect(p.topic == null || p.topic == keep, isTrue, reason: p.sourceLabel);
      }
      if (u.topics.length >= 2) {
        expect(r.capacity.maxTotal, lessThanOrEqualTo(full.capacity.maxTotal), reason: u.id);
        expect(r.spec.explanation.length, lessThan(full.spec.explanation.length), reason: u.id);
      }
    });
  }

  testWidgets('WORKSHEET_PDF_SAMPLES: 중등·고등 과학·사회 테스트 PDF 4종 (개념 1단 + 문제 2단 + QR 배너)', (tester) async {
    if (Platform.environment['WORKSHEET_PDF_SAMPLES'] != '1') return;
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(() async {
      final loader = FontLoader('Roboto');
      for (final f in ['Regular', 'Bold']) {
        loader.addFont(Future.value(ByteData.view(File('assets/fonts/worksheet/GothicA1-$f.ttf').readAsBytesSync().buffer)));
      }
      await loader.load();
    });
    final outPath = Platform.environment['WORKSHEET_PDF_OUT'] ?? r'C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\2026-12-14';
    final outDirectory = Directory(outPath)..createSync(recursive: true);
    final bannerBytes = File('assets/images/worksheet_promo_banner.png').readAsBytesSync();
    final promo = MaterialImage(bannerBytes, 1907, 762);
    final raster = OffscreenFigureRasterizer();
    final samples = <(String, String)>[
      (WorksheetAdapterIds.midSciV2, '테스트_중등과학_학습지_v2.pdf'),
      (WorksheetAdapterIds.highElectiveSci, '테스트_고등과학_학습지_v2.pdf'),
      (WorksheetAdapterIds.midSocialV2, '테스트_중등사회_학습지_v2.pdf'),
      (WorksheetAdapterIds.highSocialCore, '테스트_고등사회_학습지_v2.pdf'),
    ];
    for (final (adapterId, fileName) in samples) {
      final groups = worksheetRangeGroups(adapterId);
      WorksheetRange? best;
      String? bestTopic;
      WorksheetUnitSpec? bestUnit;
      var bestScore = -1;
      for (final g in groups) {
        for (final u in g.units) {
          for (final topic in (u.topics.isEmpty ? <String?>[null] : u.topics.cast<String?>())) {
            final sel = WorksheetRangeSelection([u], topics: topic == null ? null : {u.id: {topic}});
            final r = WorksheetRange.build(sel);
            if (r.capacity.maxTotal < 6) continue;
            final ex = r.spec.explanation;
            final scenes = ex.whereType<ConceptScene>().length;
            final strips = ex.whereType<ConceptFigureStrip>().length;
            final qs = ex.whereType<ConceptQuestion>().length;
            final dlg = ex.whereType<ConceptDialogue>().length;
            final score = (scenes > 0 ? 10 : 0) + (strips > 0 ? 10 : 0) + (qs > 0 ? 5 : 0) + scenes + strips + qs + dlg;
            if (score > bestScore && ex.length < 60) {
              bestScore = score;
              best = r;
              bestTopic = topic;
              bestUnit = u;
            }
          }
        }
      }
      expect(best, isNotNull, reason: adapterId);
      final range = best!;
      final counts = range.initialCounts(8);
      final req = WorksheetRequest(
        unit: range.spec,
        docType: WorksheetDocType.explanation,
        composition: WorksheetComposition.conceptAndProblems,
        format: WorksheetFormat.pdf,
        counts: counts,
        seed: 14,
        includeAnswers: true,
      );
      final problems = range.pick(req.counts, seed: req.seed);
      final bytes = await tester.runAsync(() => WorksheetExporter.render(req, fonts: pdfFonts(), problems: problems, rasterizer: raster, closingBanner: promo));
      File('${outDirectory.path}/$fileName').writeAsBytesSync(bytes!);
      final ex = range.spec.explanation;
      // ignore: avoid_print
      print('PDF_SAMPLE $fileName adapter=$adapterId course=${bestUnit!.course.label}/${bestUnit.course.gradeLabel} unit=${bestUnit.id} ${bestUnit.badge} ${bestUnit.title} topic=$bestTopic '
          'problems=${problems.length} blocks=${ex.length} scene=${ex.whereType<ConceptScene>().length} strip=${ex.whereType<ConceptFigureStrip>().length} '
          'question=${ex.whereType<ConceptQuestion>().length} dialogue=${ex.whereType<ConceptDialogue>().length} bytes=${bytes.length}');
    }
  });
}
