// 2026-12-14 (fix2): 학습지 품질 결함 5종 회귀 시험
//  1) 그림 글꼴 지정(검은 네모 방지)  2) PDF 한자 보조 글꼴(? 방지)  3) 개념 장면 좌우 배치 · 같은 그림 합치기
//  4) 문항 자기완결성 · 무관 오답 보기 미혼입  5) 머리 배너 학습 단원 · 빠른 정답표 빈칸
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/exam_choice_extras.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/self_contained.dart';
import 'package:morpheusmath/features/worksheet_export/src/pdf/pdf_text.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:pdf/pdf.dart';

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

const _course = WorksheetCourse(id: 'test/fix2', label: '통합과학', gradeLabel: '고1', themeColor: 0xFF2F6FDE);

WorksheetUnitSpec _unit(List<ConceptBlock> blocks, {String title = '전자기 유도', List<ProblemSource> sources = const []}) => WorksheetUnitSpec(
      id: 'test-fix2',
      badge: '통과-07',
      title: title,
      subtitle: '목표 한 줄',
      course: _course,
      summary: const [ConceptHeading('요약'), ConceptParagraph('요약 문단')],
      explanation: blocks,
      sources: sources,
    );

List<(DialogueSpeaker, String)> _turns(int n) => [for (var i = 0; i < n; i++) (DialogueSpeaker.horong, '호롱이 설명 문장 $i — 자석을 코일에 넣으면 검류계 바늘이 움직여요.')];

Future<int> _pdfPages(WorksheetUnitSpec u) async {
  final req = WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, composition: WorksheetComposition.conceptOnly, format: WorksheetFormat.pdf, counts: const {}, seed: 1, includeAnswers: false);
  final bytes = await WorksheetExporter.render(req, fonts: pdfFonts());
  return RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes, allowInvalid: true)).length;
}

void main() {
  test('1) 그림 글꼴: 학습지 번들 GothicA1 family(ElemKoK)를 pubspec 에 선언하고 그림에 명시한다', () {
    expect(kWorksheetFigureFont, 'ElemKoK');
    final pub = File('pubspec.yaml').readAsStringSync();
    expect(pub, contains('family: ElemKoK'));
    expect(pub, contains('assets/fonts/worksheet/GothicA1-Regular.ttf'));
    expect(pub, contains('family: WorksheetHanja'));
    expect(pub, contains('assets/fonts/worksheet/NotoSansKR-Hanja-Regular.ttf'));
  });

  testWidgets('1) 그림 속 · ? ① 글자가 검은 네모(■)로 나오지 않는다', (tester) async {
    await tester.runAsync(loadAppFonts);
    final raster = OffscreenFigureRasterizer(logicalWidth: 400);
    // 글꼴 미지정 Text 로 가운데점 · 물음표를 그린 그림
    final fig = MaterialFigure('fix2-glyph', () => const Center(child: Text('말의 뜻은? · ①', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.black))), aspect: 4);
    final img = (await tester.runAsync(() => raster.rasterize(fig)))!;
    final decoded = await tester.runAsync(() async {
      final c = await ui.instantiateImageCodec(img.png);
      final f = await c.getNextFrame();
      final d = (await f.image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      return (f.image.width, f.image.height, d.buffer.asUint8List());
    });
    final (w, h, px) = decoded!;
    // 검은 네모(Ahem)는 글자 높이만큼 꽉 찬 덩어리 → 어두운 픽셀 비율이 매우 높다. 정상 글자는 획이라 비율이 낮다.
    var dark = 0;
    var minX = w, maxX = 0, minY = h, maxY = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = (y * w + x) * 4;
        if (px[i] < 90 && px[i + 3] > 200) {
          dark++;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }
    expect(dark, greaterThan(200), reason: '글자가 그려져야 한다');
    final box = (maxX - minX + 1) * (maxY - minY + 1);
    expect(dark / box, lessThan(.45), reason: '획이 아니라 꽉 찬 네모면 검은 네모(Ahem) — 비율 ${dark / box}');
  });

  group('2) PDF 한자', () {
    test('보조 글꼴이 있으면 한자는 ? 로 바뀌지 않고, 없으면 ? 로 바뀐다', () {
      final f = pdfFonts();
      final doc = PdfDocument();
      final withHanja = PdfFontPair(PdfTtfFont(doc, f.regular), PdfTtfFont(doc, f.bold), hanjaFactory: () => PdfTtfFont(doc, f.hanja!));
      expect(withHanja.safe('기술(記述) 윤리학, 인(仁)과 사단의 확충'), '기술(記述) 윤리학, 인(仁)과 사단의 확충');
      expect(withHanja.safe('愛敬', bold: true), '愛敬');
      final without = PdfFontPair(PdfTtfFont(doc, f.regular), PdfTtfFont(doc, f.bold));
      expect(without.safe('기술(記述)'), contains('?'));
    });

    test('앱 콘텐츠에 쓰인 한자는 모두 보조 글꼴에 있다 (없으면 학습지에서 ? 가 된다)', () {
      final f = pdfFonts();
      final doc = PdfDocument();
      final pair = PdfFontPair(PdfTtfFont(doc, f.regular), PdfTtfFont(doc, f.bold), hanjaFactory: () => PdfTtfFont(doc, f.hanja!));
      final used = <String>{};
      void scan(String s) {
        for (final r in s.runes) {
          if (PdfFontPair.isCjk(r) && r != 0x3000) used.add(String.fromCharCode(r));
        }
      }

      for (final u in registry.allUnits) {
        for (final b in [...u.summary, ...u.explanation]) {
          switch (b) {
            case ConceptHeading(:final text):
              scan(text);
            case ConceptParagraph(:final text):
              scan(text);
            case ConceptBullets(:final items):
              items.forEach(scan);
            case ConceptTable(:final rows):
              for (final r in rows) {
                r.forEach(scan);
              }
            case ConceptTermCards(:final terms, :final tips):
              for (final t in terms) {
                scan(t.$1);
                scan(t.$2);
              }
              tips.forEach(scan);
            case ConceptDialogue(:final turns):
              for (final t in turns) {
                scan(t.$2);
              }
            case ConceptScene(:final turns):
              for (final t in turns) {
                scan(t.$2);
              }
            case ConceptKeyBox(:final lines):
              lines.forEach(scan);
            case ConceptQuestion(:final ask, :final choices, :final reaction):
              scan(ask);
              choices.forEach(scan);
              reaction.forEach(scan);
            default:
              break;
          }
        }
        for (final s in u.sources.whereType<FixedProblemSource>()) {
          for (final p in s.problems) {
            scan(p.stem);
            p.choices.forEach(scan);
            p.explanation.forEach(scan);
          }
        }
      }
      expect(used, isNotEmpty);
      final missing = [for (final c in used) if (pair.safe(c).contains('?')) c];
      // ignore: avoid_print
      print('HANJA used=${used.length} missing=$missing');
      expect(missing, isEmpty, reason: '보조 글꼴에 없는 한자: $missing');
    });

    test('한자가 든 학습지 PDF 를 만들어도 오류 없이 만들어진다 (보조 글꼴 포함)', () async {
      final u = _unit([const ConceptHeading('개념 · 윤리'), const ConceptParagraph('기술(記述) 윤리학과 인(仁)을 비교해요.')]);
      expect(await _pdfPages(u), 1);
    });
  });

  group('3) 개념 장면 좌우 나란히', () {
    test('같은 그림이 이어지는 장면은 그림 한 번 · 대화 이어 붙이기로 합친다', () async {
      final a = await _png(320, 200, 0xFF3366CC);
      final b = await _png(320, 200, 0xFFCC6633);
      final merged = WorksheetStyle.mergeScenes([
        ConceptScene(figure: a, turns: _turns(2)),
        ConceptScene(figure: a, turns: _turns(3)),
        ConceptScene(figure: b, turns: _turns(1)),
        const ConceptScene(turns: [(DialogueSpeaker.horong, '그림 없는 장면')]),
      ]);
      expect(merged.length, 3);
      expect((merged[0] as ConceptScene).turns.length, 5);
      expect((merged[2] as ConceptScene).figure, isNull);
      // 바이트가 같은 서로 다른 인스턴스도 같은 그림으로 본다
      final a2 = MaterialImage(Uint8List.fromList(a.png), a.pxWidth, a.pxHeight);
      expect(WorksheetStyle.sameFigure(a, a2), isTrue);
      expect(WorksheetStyle.sameFigure(a, b), isFalse);
    });

    test('Word: 그림 칸(약 38%)과 대사 칸(약 62%)을 나란히 둔 2칸 표', () async {
      final img = await _png(640, 400, 0xFF3366CC);
      final u = _unit([ConceptScene(figure: img, turns: _turns(3), caption: '코일과 자석')]);
      final req = WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, composition: WorksheetComposition.conceptOnly, format: WorksheetFormat.docx, counts: const {}, seed: 1, includeAnswers: false);
      final bytes = await WorksheetExporter.render(req);
      final xml = utf8.decode(ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content as List<int>);
      const textW = WorksheetDocxWriter.textW;
      final left = (textW * .38).round();
      final right = textW - left;
      expect(xml, contains('<w:gridCol w:w="$left"/><w:gridCol w:w="$right"/>'));
      // 그림은 왼쪽 칸 안, 대사는 오른쪽 칸 안의 표
      final fromScene = xml.substring(xml.indexOf('<w:gridCol w:w="$left"/>'));
      final drawing = fromScene.indexOf('<w:drawing>');
      final dialogueName = fromScene.indexOf('호롱이');
      final rightCell = fromScene.indexOf('<w:tcW w:w="$right"');
      expect(drawing, inInclusiveRange(0, rightCell));
      expect(rightCell, lessThan(dialogueName));
    });

    test('PDF: 장면이 여러 개여도 나란히 놓으면 쪽 수가 적다', () async {
      final blocks = <ConceptBlock>[];
      for (var i = 0; i < 6; i++) {
        blocks.add(ConceptScene(figure: await _png(640, 400, 0xFF3366CC + i * 0x101), turns: _turns(3)));
      }
      final u = _unit(blocks);
      // 위쪽 큰 그림 + 아래 대사 배치면 한 장면이 약 230pt 라 6장면이 2쪽을 넘는다. 나란히면 장면당 약 130pt → 1쪽 남짓.
      expect(await _pdfPages(u), lessThanOrEqualTo(2));
    });
  });

  group('4) 문항 자기완결성 · 무관 오답', () {
    WorksheetProblem p(String stem, {List<ProblemMaterial> m = const [], String? gid}) =>
        WorksheetProblem(kind: WorksheetProblemKind.conceptCheck, stem: stem, materials: m, choices: const ['가', '나', '다'], answerIndex: 0, groupId: gid);

    test('다른 Step · 앞쪽 그림을 가리키는데 자료가 없는 문항은 걸러 낸다', () {
      expect(needsMissingMaterial(p('Step 2의 그래프처럼 두 대륙 사이가 해마다 벌어지는 곳은 어떤 경계일까요?')), isTrue);
      expect(needsMissingMaterial(p('그림의 절벽에서 가장 먼저 쌓인 층은 어디일까요?')), isTrue);
      expect(needsMissingMaterial(p('위 그림에서 A의 이름은?')), isTrue);
      expect(needsMissingMaterial(p('앞의 그래프를 보면 기울기는?')), isTrue);
      expect(needsMissingMaterial(p('표에서 외핵의 두께는 어떻게 구할까요?')), isTrue);
    });

    test('자료가 붙었거나 묶음 문항이거나 독립 문항이면 남긴다', () {
      expect(needsMissingMaterial(p('그래프에서 기울기는?', m: const [MaterialTable([['a', 'b']])])), isFalse);
      expect(needsMissingMaterial(p('그래프에서 기울기는?', gid: 'g1')), isFalse);
      expect(needsMissingMaterial(p('지권의 네 층 가운데 유일하게 액체인 층은 어디일까요?')), isFalse);
      expect(needsMissingMaterial(p('발표에서 가장 중요한 것은?')), isFalse);
    });

    test('등록된 모든 단원: 자료를 가리키면서 자료가 없는 고정 문항이 남아 있지 않다', () {
      var kept = 0;
      for (final u in registry.allUnits) {
        for (final s in u.sources.whereType<FixedProblemSource>()) {
          for (final q in s.problems) {
            kept++;
            expect(needsMissingMaterial(q), isFalse, reason: '${u.id} · ${q.stem}');
          }
        }
      }
      expect(kept, greaterThan(100));
      final sci9 = registry.allUnits.firstWhere((u) => u.id.startsWith('mid_sci_v2') && u.title.contains('지권의 변화'));
      final stems = [for (final s in sci9.sources.whereType<FixedProblemSource>()) for (final q in s.problems) q.stem];
      expect(stems.any((t) => t.startsWith('Step 2의 그래프처럼')), isFalse);
      expect(sci9.notes.any((n) => n.contains('자료 없이는 풀 수 없는 문항')), isTrue);
    });

    test('개념 파트 확인 물음도 그림 없이 다른 화면을 가리키는 것은 남아 있지 않다', () {
      for (final u in registry.allUnits) {
        for (final ty in [WorksheetDocType.summary, WorksheetDocType.explanation]) {
          for (final b in u.conceptFor(ty)) {
            if (b is ConceptQuestion && b.figure == null) {
              expect(kExternalRefPattern.hasMatch(b.ask), isFalse, reason: '${u.id} · ${b.ask}');
            }
          }
        }
      }
    });

    test('3지선다 개념 확인 문항에 다른 문항의 보기가 5지선다 채우기로 섞이지 않는다', () {
      final sci9 = registry.allUnits.firstWhere((u) => u.id.startsWith('mid_sci_v2') && u.title.contains('지권의 변화'));
      final qs = [for (final s in sci9.sources.whereType<FixedProblemSource>()) for (final q in s.problems) q];
      final egg = qs.firstWhere((q) => q.stem.contains('삶은 달걀에 비유하면'));
      expect(egg.choices, isNot(contains('땅속 깊은 곳에서 천천히 식어서')));
      expect(egg.choices, isNot(contains('열과 압력을 받아 변해서')));
      final liquid = qs.firstWhere((q) => q.stem.contains('유일하게'));
      expect(liquid.choices, isNot(contains('열과 압력을 받아 변해서')));
      // 원래 보기 수 그대로 (3지 · 4지)
      expect(egg.choices.length, 3);
      expect(liquid.choices.length, 4);
    });

    test('validExamExtras: 같은 단원 다른 문항의 보기 · 모양이 다른 보기는 쓰지 않는다', () {
      // 수 보기: 같은 단위 수만
      expect(validExamExtras(99, 'x', const ['10 km', '20 km'], const ['30 km', '약 5 m', '긴 문장 보기']), ['30 km']);
      // 글 보기: 길이가 크게 다른 보기 제외
      expect(validExamExtras(99, 'x', const ['지각', '맨틀', '핵'], const ['땅속 깊은 곳에서 천천히 식어서', '외핵']), ['외핵']);
      // 같은 단원(9) 다른 문항(네 층 질문)의 보기인 '외핵'은 이 문항의 오답으로 붙이지 않는다
      expect(validExamExtras(9, 'x', const ['지각', '맨틀', '핵'], const ['외핵']), isEmpty);
      // 정답 · 원래 보기와 같은 것 제외
      expect(validExamExtras(99, 'x', const ['지각', '맨틀', '핵'], const ['핵', '내핵']), ['내핵']);
    });
  });

  group('5) 머리 배너 · 빠른 정답표', () {
    test('빠른 정답표 내용 칸: 길어도 비우지 않고 줄여서 보인다', () {
      expect(WorksheetStyle.shortAnswer('핵'), '핵');
      expect(WorksheetStyle.shortAnswer('5100 − 2900 으로 빼요'), '5100 − 2900 으로 빼요');
      final long = WorksheetStyle.shortAnswer('마그마가 지표 근처에서 빨리 식어서 결정이 아주 작아요');
      expect(long, isNotEmpty);
      expect(long.endsWith('…'), isTrue);
    });

    test('아주 긴 단원명도 PDF 머리 배너가 오류 없이 만들어진다 (한 줄 맞춤 · … 처리)', () async {
      final u = _unit(const [ConceptHeading('개념 · 긴 제목'), ConceptParagraph('본문')], title: '현대 생활과 실천 윤리 · 윤리학의 갈래와 동서양 윤리의 접근 방법 및 비교 (섞어서 · 쉬움 · 보통 · 어려움)');
      expect(await _pdfPages(u), 1);
    });
  });
}
