// 요약 · 설명 × 개념만 · 개념+문제 · 문제만 = 6 조합 × Word · PDF
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

/// document.xml 한 장 (xml 패키지 없이 정규식으로 검사 — 앱 의존성 추가 없음)
class DocXml {
  DocXml(this.raw);
  final String raw;

  /// 문단 글자만 이어 붙인 것
  String get innerText => RegExp(r'<w:t(?: [^>]*)?>([^<]*)</w:t>').allMatches(raw).map((m) => m[1]).join();

  /// `w:cols` 태그들 (속성 문자열)
  List<String> get colsTags => [for (final m in RegExp(r'<w:cols\b([^>]*)/?>').allMatches(raw)) m[1]!];

  int count(String tag) => RegExp('<$tag\\b').allMatches(raw).length;
}

/// 섹션(sectPr)들 → 단 수 목록 (문서 차례)
List<int> sectionCols(DocXml d) => [
      for (final s in RegExp(r'<w:sectPr\b.*?</w:sectPr>', dotAll: true).allMatches(d.raw))
        int.parse(RegExp(r'<w:cols\b[^>]*w:num="(\d+)"').firstMatch(s[0]!)?.group(1) ?? '1'),
    ];

/// 모든 부분이 잘 닫힌 XML 인지(여는/닫는 태그 짝) 가볍게 확인
void _wellFormed(String xml, String name) {
  final stack = <String>[];
  for (final m in RegExp(r'<(/?)([A-Za-z_][\w:.-]*)[^>]*?(/?)>').allMatches(xml)) {
    if (m[0]!.startsWith('<?')) continue;
    final close = m[1] == '/', self = m[3] == '/', tag = m[2]!;
    if (self) continue;
    if (close) {
      expect(stack.isNotEmpty && stack.last == tag, isTrue, reason: '$name: </$tag>');
      stack.removeLast();
    } else {
      stack.add(tag);
    }
  }
  expect(stack, isEmpty, reason: '$name 닫히지 않은 태그');
}

DocXml docXml(List<int> bytes) {
  final z = ZipDecoder().decodeBytes(bytes);
  for (final name in ['[Content_Types].xml', '_rels/.rels', 'word/document.xml', 'word/styles.xml', 'word/footer1.xml', 'word/_rels/document.xml.rels']) {
    final f = z.findFile(name);
    expect(f, isNotNull, reason: name);
    _wellFormed(utf8.decode(f!.content as List<int>), name);
  }
  return DocXml(utf8.decode(z.findFile('word/document.xml')!.content as List<int>));
}

void main() {
  final fonts = pdfFonts();
  final units = ['통사1-08', '중사1-01', '한사1-01', '역학-02', '화학1-03', 'mid_sci_v2_u03', 'g3-soc-1'];

  for (final id in units) {
    for (final dt in WorksheetDocType.values) {
      for (final comp in WorksheetComposition.values) {
        test('$id · ${dt.label} · ${comp.label}', () async {
          final u = registry.unitById(id)!;
          final cap = WorksheetCapacity.of(u);
          final req = WorksheetRequest(unit: u, docType: dt, composition: comp, counts: cap.split(8), seed: 5);
          final probs = comp.hasProblems ? ProblemPicker.pick(u, req.counts, seed: 5) : const <WorksheetProblem>[];
          if (comp.hasProblems) expect(probs.length, 8);

          // Word
          final docx = await WorksheetExporter.render(req, fonts: fonts, problems: probs);
          final d = docXml(docx);
          final cols = sectionCols(d);
          final text = d.innerText;
          if (comp.hasConcept) {
            expect(cols.first, 1, reason: '개념 파트는 1단');
            expect(text, contains(dt == WorksheetDocType.summary ? '개념정리' : '개념 설명'));
          }
          if (comp.hasProblems) {
            expect(cols, contains(2), reason: '문제 파트는 좌우 2단');
            final two = d.colsTags.where((c) => c.contains('w:num="2"'));
            expect(two.every((c) => c.contains('w:sep="1"')), isTrue, reason: '가운데 세로선');
            expect(text, contains('문제 풀이'));
            expect(text, contains('정답 및 해설'));
            // 문항 하나 = 나뉘지 않는 표 (객관식 수 + 서술형 수 이상)
            expect(d.count('w:cantSplit'), greaterThanOrEqualTo(probs.length));
          } else {
            expect(cols.every((c) => c == 1), isTrue, reason: '개념만은 1단만');
            // 하단 안내 문구에도 '문제 풀이'가 있어, 본문만 검사한다.
            final body = text.replaceAll(
              RegExp(r'모페스쿨 앱에서 만든 학습지예요.*?공부할 수 있어요.'),
              '',
            );
            expect(body, isNot(contains('문제 풀이')));
          }
          expect(text, isNot(contains('√(')), reason: '맨 √ 대신 근호 수식');
          expect(text, contains(MorpheClosingNotice.brandMark));
          expect(text, contains('모페스쿨 앱에서 만든 학습지예요'));
          expect(text, contains('더 많이 공부할 수 있어요'));
          expect(text, contains('이 자료 다시 보기:'));

          // PDF
          final pdf = await WorksheetExporter.render(WorksheetRequest(unit: u, docType: dt, composition: comp, format: WorksheetFormat.pdf, counts: req.counts, seed: 5), fonts: fonts, problems: probs);
          expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
          expect(pdf.length, greaterThan(20000));
        });
      }
    }
  }

  test('최대 50문항 (통사1-08 · 문제만): 중복 없이 50개 · Word · PDF', () async {
    final u = registry.unitById('통사1-08')!;
    final cap = WorksheetCapacity.of(u);
    expect(cap.maxTotal, 50);
    final counts = cap.split(50);
    final probs = ProblemPicker.pick(u, counts, seed: 1);
    expect(probs.length, 50);
    expect(probs.map((p) => p.dedupeKey).toSet().length, 50);
    // 50 을 넘겨 달라고 해도 50
    expect(ProblemPicker.pick(u, {for (final k in WorksheetProblemKind.values) k: 50}, seed: 1).length, 50);
    final req = WorksheetRequest(unit: u, composition: WorksheetComposition.problemsOnly, counts: counts, seed: 1);
    final d = docXml(await WorksheetExporter.render(req, problems: probs));
    expect(sectionCols(d), contains(2));
    final pdf = await WorksheetExporter.render(WorksheetRequest(unit: u, composition: WorksheetComposition.problemsOnly, format: WorksheetFormat.pdf, counts: counts, seed: 1), fonts: fonts, problems: probs);
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('같은 seed = 같은 학습지, 다른 seed = 다른 변형', () {
    final u = registry.unitById('통사1-08')!;
    final c = WorksheetCapacity.of(u).split(20);
    final a = ProblemPicker.pick(u, c, seed: 7).map((p) => p.dedupeKey).toList();
    final b = ProblemPicker.pick(u, c, seed: 7).map((p) => p.dedupeKey).toList();
    final x = ProblemPicker.pick(u, c, seed: 8).map((p) => p.dedupeKey).toList();
    expect(a, b);
    expect(a, isNot(x));
  });

  test('모든 단원: 개념+문제 Word 생성 (빈 개념 · 깨진 XML 없음)', () async {
    for (final u in registry.allUnits) {
      expect(u.summary, isNotEmpty, reason: '${u.id} 요약');
      expect(u.explanation, isNotEmpty, reason: '${u.id} 설명');
      final req = WorksheetRequest(unit: u, counts: WorksheetCapacity.of(u).split(6));
      docXml(await WorksheetExporter.render(req));
    }
  });
}
