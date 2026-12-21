import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';

import '../model/problem_group.dart';
import '../model/worksheet_model.dart';
import '../model/worksheet_request.dart';
import '../render_rules.dart';
import 'pdf_text.dart';

/// 공용 학습지 PDF 작성기 — Word 작성기와 같은 T-160 품질 기준 · 같은 레이아웃 잠금.
///
/// - 머리 상자 → 파트 띠 → 개념정리(1단) → 새 쪽 문제 풀이(좌우 2단, 가운데 세로선, 문항 단위로 안 나뉨) → 서술형(1단 답안 줄)
///   → 새 쪽 정답 및 해설(빠른 정답표 1단 + 문항별 해설 2단)
/// - 쪽 아래 테마 선 + "과목 · 단원 학습지  n / N"
/// - 글꼴은 TTF 바이트로 받는다 (GothicA1 — 콘텐츠 패키지가 이미 번들, ①·Ⅰ·π·− 모두 포함)
class WorksheetPdfWriter {
  WorksheetPdfWriter._();

  static Future<Uint8List> build(
    WorksheetRequest req, {
    required ByteData regularFont,
    required ByteData boldFont,
    ByteData? hanjaFont,
    List<WorksheetProblem>? problems,
    MaterialImage? closingBanner,
  }) async {
    final probs = req.composition.hasProblems ? (problems ?? ProblemPicker.pick(req.unit, req.counts, seed: req.seed)) : const <WorksheetProblem>[];
    final doc = PdfDocument(compress: true);
    PdfInfo(doc, title: '${req.unit.badge} ${req.unit.title}', author: '모페스쿨', creator: 'unified_worksheet_exporter');
    final fonts = PdfFontPair(PdfTtfFont(doc, regularFont), PdfTtfFont(doc, boldFont), hanjaFactory: hanjaFont == null ? null : () => PdfTtfFont(doc, hanjaFont));
    final flow = _Flow(doc, fonts, req, closingBanner);
    _Layout(flow, req, fonts).run(probs);
    flow.finish();
    return doc.save();
  }
}

// ───────────────────────── 흐름(쪽 · 단) ─────────────────────────
abstract class _Box {
  double get h;
  void paint(PdfCanvas c, double x, double y);
}

class _Flow {
  _Flow(this.doc, this.fonts, this.req, this.closingBanner) {
    _newPage();
  }
  final PdfDocument doc;
  final PdfFontPair fonts;
  final WorksheetRequest req;
  final MaterialImage? closingBanner;

  // Word 와 같은 쪽 여백: 좌우 15mm · 위 13mm · 아래 12mm(+쪽 아래 글) · 단 사이 18pt
  static const pageW = 595.28, pageH = 841.89, mx = 42.52, top = 36.85, bottom = 841.89 - 52.0, gap = 18.0;
  static const textW = pageW - mx * 2;
  static const colW = (textW - gap) / 2;

  final pages = <PdfCanvas>[];
  late PdfCanvas c;
  double y = top;
  int cols = 1, col = 0;
  double colTop = top;

  /// 쪽마다 2단 세로선 구간 (쪽 번호 → [(시작 y, 끝 y)])
  final seps = <int, List<List<double>>>{};

  void _newPage() {
    _closeSep();
    final page = PdfPage(doc, pageFormat: PdfPageFormat.a4);
    c = PdfCanvas(page.getGraphics(), pageH);
    pages.add(c);
    y = top;
    colTop = top;
    col = 0;
    if (cols == 2) _openSep(top);
  }

  double _colMaxY = top;

  void _openSep(double from) {
    seps.putIfAbsent(pages.length - 1, () => []).add([from, from]);
    _colMaxY = from;
  }

  void _closeSep() {
    final l = seps[pages.length - 1];
    if (l != null && l.isNotEmpty) l.last[1] = col == 1 ? bottom : _colMaxY;
  }

  void newPage() => _newPage();

  double get x => cols == 1 ? mx : mx + col * (colW + gap);
  double get width => cols == 1 ? textW : colW;

  void setColumns(int n) {
    if (n == cols) return;
    if (cols == 2) {
      // 2단 → 1단: 두 단 중 더 아래에서 이어 간다
      final l = seps[pages.length - 1];
      final end = col == 1 ? (_colMaxY > y ? _colMaxY : y) : y;
      if (l != null && l.isNotEmpty) l.last[1] = end;
      y = end + 4;
    }
    cols = n;
    col = 0;
    colTop = y;
    if (n == 2) _openSep(y);
  }

  /// 상자 하나를 놓는다. 남은 칸에 안 들어가면 다음 단 → 다음 쪽.
  void place(_Box b, {double after = 0}) {
    if (y + b.h > bottom && y > colTop + 1) {
      if (cols == 2 && col == 0) {
        _colMaxY = y;
        col = 1;
        y = colTop;
      } else {
        _newPage();
      }
    }
    b.paint(c, x, y);
    y += b.h + after;
    if (cols == 2 && col == 0 && y > _colMaxY) _colMaxY = y;
  }

  /// 2단 묶음: 앞쪽은 차례로 채우고, 마지막 쪽은 Word 처럼 두 단 높이를 고르게 나눈다.
  void placeColumns(List<(_Box, double)> items) {
    setColumns(2);
    var i = 0;
    while (i < items.length) {
      if (col == 0 && _fitsHere(items, i)) {
        _balance(items, i);
        break;
      }
      place(items[i].$1, after: items[i].$2);
      i++;
    }
    setColumns(1);
  }

  /// items[i..] 가 이 쪽 남은 두 단에 다 들어가는가
  bool _fitsHere(List<(_Box, double)> items, int i) {
    var yy = y, cc = col;
    for (var k = i; k < items.length; k++) {
      final h = items[k].$1.h;
      if (yy + h > bottom && yy > colTop + 1) {
        if (cc == 1) return false;
        cc = 1;
        yy = colTop;
        if (yy + h > bottom) return false;
      }
      yy += h + items[k].$2;
    }
    return true;
  }

  void _balance(List<(_Box, double)> items, int i) {
    final n = items.length;
    double sum(int a, int b) {
      var t = 0.0;
      for (var k = a; k < b; k++) {
        t += items[k].$1.h + items[k].$2;
      }
      return t;
    }

    var best = n;
    var bestH = double.infinity;
    for (var k = i; k <= n; k++) {
      final e0 = y + sum(i, k), e1 = colTop + sum(k, n);
      final fit0 = k == i || e0 - items[k - 1].$2 <= bottom + .01;
      final fit1 = k == n || e1 - items[n - 1].$2 <= bottom + .01;
      if (!fit0 || !fit1) continue;
      final m = e0 > e1 ? e0 : e1;
      if (m < bestH - .01 || ((m - bestH).abs() <= .01 && best == i && k > i)) {
        bestH = m;
        best = k;
      }
    }
    for (var k = i; k < best; k++) {
      items[k].$1.paint(c, x, y);
      y += items[k].$1.h + items[k].$2;
    }
    _colMaxY = y;
    if (best < n) {
      col = 1;
      y = colTop;
      for (var k = best; k < n; k++) {
        items[k].$1.paint(c, x, y);
        y += items[k].$1.h + items[k].$2;
      }
    }
  }

  /// 남은 높이가 [need] 보다 작으면 다음 단/쪽으로 (묶음 머리가 홀로 남지 않게)
  void ensure(double need) {
    if (y + need > bottom && y > colTop + 1) place(_FnBox(bottom - y + 1, (c, x, y) {}));
  }

  void space(double h) => y += h;

  void _paintClosingNotice() {
    setColumns(1);
    if (closingBanner case final banner?) {
      final width = textW * (banner.aspect < 2 ? 0.7 : 1.0);
      final height = width / banner.aspect;
      if (y + height + 8 > bottom) _newPage();
      final image = PdfImage.file(doc, bytes: banner.png);
      c.g.drawImage(image, (pageW - width) / 2, pageH - bottom, width, height);
      return;
    }
    final notice = MorpheClosingNotice.forCourseId(
      req.unit.course.id,
      unitTitle: '${req.unit.badge} ${req.unit.title}'.trim(),
    );
    final theme = req.unit.themeColor;
    final brand = TextBlock.layout(
      MorpheClosingNotice.brandMark,
      fonts,
      textW,
      style: TextStyleP(size: 8, bold: true, color: theme, lineGap: 1.3),
      align: 'center',
    );
    final promo = TextBlock.layout(
      MorpheClosingNotice.promoLine,
      fonts,
      textW,
      style: TextStyleP(size: 7.5, color: WorksheetColors.muted, lineGap: 1.3),
      align: 'center',
    );
    final path = TextBlock.layout(
      notice.pathLine,
      fonts,
      textW,
      style: TextStyleP(size: 7, color: WorksheetColors.muted, lineGap: 1.3),
      align: 'center',
    );
    const gap = 3.0;
    const pad = 6.0;
    final h = pad + brand.height + gap + promo.height + gap + path.height;
    if (y + h > bottom) {
      _newPage();
    }
    // 마지막 쪽 내용 영역 하단에 붙인다 (쪽 번호 줄 위).
    final topY = (bottom - h >= y) ? bottom - h : y;
    final p = pages.last;
    p.line(mx, topY, mx + textW, topY, theme, width: .5);
    var yy = topY + pad;
    brand.paint(p, mx, yy);
    yy += brand.height + gap;
    promo.paint(p, mx, yy);
    yy += promo.height + gap;
    path.paint(p, mx, yy);
  }

  void finish() {
    _closeSep();
    _paintClosingNotice();
    final u = req.unit;
    final label = WorksheetStyle.footerLabel(u.course.gradeLabel, u.course.label, u.badge, u.title);
    final n = pages.length;
    for (var i = 0; i < n; i++) {
      final p = pages[i];
      final foot = fonts.safe('$label    ${i + 1} / $n');
      final fy = pageH - 36.0;
      p.line(mx, fy, pageW - mx, fy, u.themeColor, width: .6);
      fonts.draw(p, 7.5, foot, (pageW - fonts.width(foot, 7.5)) / 2, fy + 11, WorksheetColors.muted);
      for (final s in seps[i] ?? const <List<double>>[]) {
        if (s[1] - s[0] > 4) p.line(pageW / 2, s[0], pageW / 2, s[1], WorksheetColors.divider, width: .6);
      }
    }
  }
}

class _FnBox extends _Box {
  _FnBox(this.h, this.fn);
  @override
  final double h;
  final void Function(PdfCanvas c, double x, double y) fn;
  @override
  void paint(PdfCanvas c, double x, double y) => fn(c, x, y);
}

/// 세로로 쌓인 상자 묶음 (문항 하나 = 나뉘지 않는 묶음)
class _Stack extends _Box {
  _Stack(this.items);
  final List<(_Box, double)> items; // (상자, 아래 여백)
  @override
  double get h => items.fold(0.0, (a, e) => a + e.$1.h + e.$2);
  @override
  void paint(PdfCanvas c, double x, double y) {
    var yy = y;
    for (final (b, gap) in items) {
      b.paint(c, x, yy);
      yy += b.h + gap;
    }
  }
}

// ───────────────────────── 레이아웃 ─────────────────────────
class _Layout {
  _Layout(this.flow, this.req, this.f);
  final _Flow flow;
  final WorksheetRequest req;
  final PdfFontPair f;

  int get theme => req.unit.themeColor;
  int get rule => WorksheetColors.rule(theme);
  static const ink = WorksheetColors.ink;
  static const muted = WorksheetColors.muted;
  static const soft = WorksheetColors.softFill;
  static const lg = 1.38;

  _Box text(String s, double width, {double size = 9.5, bool bold = false, int color = ink, String align = 'left', double indent = 0, double lineGap = lg}) {
    final tb = TextBlock.layout(s, f, width - indent, style: TextStyleP(size: size, bold: bold, color: color, lineGap: lineGap), align: align);
    return _FnBox(tb.height, (c, x, y) => tb.paint(c, x + indent, y));
  }

  /// 여러 색 조각 한 문단
  _Box spans(List<(String, TextStyleP)> parts, double width, {String align = 'left', double indent = 0, double lineGap = lg}) {
    final base = parts.last.$2;
    final tb = TextBlock.layoutSpans(parts, f, width - indent, style: TextStyleP(size: base.size, color: base.color, lineGap: lineGap), align: align);
    return _FnBox(tb.height, (c, x, y) => tb.paint(c, x + indent, y));
  }

  /// 글머리 + 매달린 들여쓰기
  _Box hangText(String mark, String s, double width, {double size = 9, int color = ink, double hang = 14, double left = 0, bool markBold = true, int? markColor, double lineGap = lg}) {
    final tb = TextBlock.layout(s, f, width - left - hang, style: TextStyleP(size: size, color: color, lineGap: lineGap));
    final mb = TextBlock.layout(mark, f, hang + 20, style: TextStyleP(size: size, bold: markBold, color: markColor ?? color, lineGap: lineGap));
    return _FnBox(tb.height, (c, x, y) {
      mb.paint(c, x + left, y);
      tb.paint(c, x + left + hang, y);
    });
  }

  TextStyleP st(double size, {bool bold = false, int? color}) => TextStyleP(size: size, bold: bold, color: color ?? ink, lineGap: lg);

  void run(List<WorksheetProblem> probs) {
    _header(probs.length);
    var part = 1;
    if (req.composition.hasConcept) {
      flow.space(4);
      _partBar('파트 ${part++}', WorksheetStyle.conceptPart(req.docType == WorksheetDocType.summary));
      flow.space(3);
      var no = 0;
      for (final b in WorksheetStyle.mergeScenes(req.unit.conceptFor(req.docType))) {
        if (b is ConceptHeading && b.level <= 1) no++;
        _concept(b, no);
      }
    }
    if (req.composition.hasProblems && probs.isNotEmpty) {
      final choice = [for (final p in probs) if (p.isChoice) p];
      final essays = [for (final p in probs) if (!p.isChoice) p];
      final byKind = <int, int>{};
      for (final p in probs) {
        byKind[p.kind.index] = (byKind[p.kind.index] ?? 0) + 1;
      }
      if (req.composition.hasConcept) {
        flow.newPage();
      } else {
        flow.space(4);
      }
      _partBar('파트 ${part++}', WorksheetStyle.problemPart);
      flow.place(text(WorksheetStyle.extractionLine(byKind), _Flow.textW, size: 8, color: muted), after: 3);
      var no = 0, letter = 0;
      if (choice.isNotEmpty) {
        flow.setColumns(2);
        final boxes = <(_Box, double)>[];
        WorksheetProblemKind? cur;
        for (var i = 0; i < choice.length; i++) {
          final p = choice[i];
          no++;
          _Box? head;
          if (p.kind != cur) {
            cur = p.kind;
            head = _groupHead(letter++, p.kind.index, choice.where((q) => q.kind == cur).length, false, flow.width);
          }
          final showMats = p.groupId == null || p.groupId!.isEmpty;
          var box = _problem(no, showMats ? p : p.withMaterials(const []), head);
          if (ProblemGroup.isLead(choice, i)) {
            final r = ProblemGroup.rangeOf(choice, i)!;
            box = _Stack([(_sharedBanner(r.$1, r.$2, r.$3, p, flow.width), 2), (box, 2)]);
          }
          final numberedFigures = p.materials.whereType<MaterialImage>()
              .where((image) => _numberedOption.hasMatch(image.caption ?? ''))
              .length;
          if (showMats && numberedFigures >= 4 &&
              box.h > _Flow.bottom - _Flow.top) {
            boxes.addAll(_splitImageProblem(no, p, head));
          } else {
            boxes.add((box, 2));
          }
        }
        flow.placeColumns(boxes);
      }
      if (essays.isNotEmpty) {
        final head = _groupHead(letter++, WorksheetProblemKind.essay.index, essays.length, true, _Flow.textW);
        for (final (i, p) in essays.indexed) {
          no++;
          final e = _essay(no, p);
          // 묶음 머리는 첫 서술형과 한 덩어리 (쪽 끝에 머리만 남지 않게)
          flow.place(i == 0 ? _Stack([(head, 2), (e, 0)]) : e, after: 8);
        }
      }
      if (req.includeAnswers) {
        final numbered = [...choice, ...essays];
        flow.newPage();
        _partBar('파트 $part', WorksheetStyle.answerPart);
        flow.space(6);
        flow.place(text('빠른 정답표', _Flow.textW, size: 10.5, bold: true), after: 3);
        for (final t in _quickTables(numbered)) {
          flow.place(t, after: 4);
        }
        flow.space(6);
        flow.place(text('문항별 핵심 해설', _Flow.textW, size: 10.5, bold: true), after: 2);
        flow.setColumns(2);
        flow.placeColumns([for (var i = 0; i < numbered.length; i++) (_answer(i + 1, numbered[i]), 2.0)]);
      }
    }
  }

  // ── 3안 헤드 배너 (딥 네이비 → 슬레이트 블루 그라데이션 라운드 카드 + 소프트 골드 + 연회색 기입 줄) ──
  static const _hNavy = 0xFF051B45, _hSlate = 0xFF1E3A5F, _hSlate2 = 0xFF2B5B84, _hGold = 0xFFD8B86A, _hGoldDeep = 0xFFC9A24D;
  static const _hStrip = 0xFFF2F5F9, _hSub = 0xFFC9D6E8, _hDeco = 0xFF2F4E78;

  static int _mix(int a, int b, double t) {
    int ch(int s) => (((a >> s) & 0xFF) + (((b >> s) & 0xFF) - ((a >> s) & 0xFF)) * t).round().clamp(0, 255);
    return 0xFF000000 | (ch(16) << 16) | (ch(8) << 8) | ch(0);
  }

  void _header(int n) {
    final u = req.unit;
    const w = _Flow.textW;
    const padX = 16.0, padTop = 12.0, padBottom = 11.0, stripH = 22.0, radius = 7.0;
    final kind = req.examPaper ? '학생용 시험지' : '${req.docType.label} 학습지';
    final info = [if (!req.examPaper) req.composition.label, if (req.composition.hasProblems) '$n문항'].join('  ·  ');
    final goal = u.subtitle.trim();
    final pillText = WorksheetStyle.courseTitle(u.course.gradeLabel, u.course.label);

    // 위쪽 줄: 브랜드 태그 + 과목 필 배지
    const brand = 'MORPHEUS SCHOOL  ·  모페스쿨';
    final brandBox = text(brand, w * .5, size: 7.5, bold: true, color: _hGold);
    final brandW = f.width(f.safe(brand, bold: true), 7.5, bold: true);
    final pill = text(pillText, w * .4, size: 7.5, bold: true, color: 0xFFFFFFFF);
    final pillW = f.width(f.safe(pillText, bold: true), 7.5, bold: true) + 14;
    final kindBox = text('${u.badge}  ·  $kind', w * .4 - padX, size: 7.5, color: _hSub, align: 'right');
    // 제목 줄: 큰 흰 제목 — 골드 대시 — 구성
    // 제목 줄: 큰 흰 제목 — 골드 대시 — 구성. 한 줄에 다 안 들어가면 구성은 다음 줄로 (— 가 줄 끝에 홀로 남지 않게)
    final titleAvail = w * .82 - padX;
    final titleW = f.width(f.safe(u.title, bold: true), 17, bold: true);
    final infoW = info.isEmpty ? 0.0 : f.width('   —  ', 11, bold: true) + f.width(f.safe(info), 10.5);
    final infoInline = info.isNotEmpty && titleW + infoW <= titleAvail - 4;
    final title = spans([
      (u.title, TextStyleP(size: 17, bold: true, color: 0xFFFFFFFF, lineGap: 1.25)),
      if (infoInline) ('   —  ', TextStyleP(size: 11, bold: true, color: _hGold, lineGap: 1.25)),
      if (infoInline) (info, TextStyleP(size: 10.5, color: 0xFFEAF0F7, lineGap: 1.25)),
    ], titleAvail, lineGap: 1.25);
    final infoBox = info.isNotEmpty && !infoInline ? text(info, titleAvail, size: 10.5, color: 0xFFEAF0F7) : null;
    final sub = goal.isEmpty
        ? text('모페스쿨 개념·문제 학습지', w - padX * 2, size: 8, color: _hSub)
        : spans([(req.examPaper ? '시험 안내  ' : '학습 목표  ', TextStyleP(size: 8, bold: true, color: _hGold, lineGap: 1.3)), (goal, TextStyleP(size: 8, color: _hSub, lineGap: 1.3))], w - padX * 2);
    final topRow = (brandBox.h > pill.h ? brandBox.h : pill.h) + 3;
    final cardH = padTop + topRow + 6 + title.h + 4 + (infoBox == null ? 0 : infoBox.h + 2) + sub.h + padBottom;
    final h = cardH + stripH;

    // 기입 줄
    final lbl = [for (final s in const ['이름', '날짜', '학습 단원']) text(s, 60, size: 8.5, bold: true, color: _hNavy)];
    // 학습 단원: 이름 · 날짜 칸을 조금 줄여 단원명 자리를 넓히고, 그래도 길면 글자를 줄이고 마지막에 … 로 한 줄에 맞춘다.
    final nameSeg = w * .24;
    final unitAvail = w - padX * 2 - nameSeg * 2 - 48;
    final unitFull = '${u.badge} ${u.title}'.trim();
    var unitSize = 8.5;
    var unitStr = f.safe(unitFull);
    while (f.width(unitStr, unitSize) > unitAvail && unitSize > 6.5) {
      unitSize -= .5;
    }
    if (f.width(unitStr, unitSize) > unitAvail) {
      final cs = unitStr.runes.toList();
      while (cs.length > 1 && f.width('${String.fromCharCodes(cs)}…', unitSize) > unitAvail) {
        cs.removeLast();
      }
      unitStr = '${String.fromCharCodes(cs).trimRight()}…';
    }
    final unitText = text(unitStr, unitAvail + 12, size: unitSize, color: muted);

    flow.place(_FnBox(h, (c, x, y) {
      final g = c.g;
      // 카드 바깥 그림자 대신 아주 옅은 테두리
      g.saveContext();
      g.drawRRect(x, c.pageH - y - h, w, h, radius, radius);
      g.clipPath();
      // 그라데이션 (왼쪽 딥 네이비 → 오른쪽 슬레이트 블루): 세로 띠를 촘촘히
      const steps = 64;
      for (var i = 0; i < steps; i++) {
        final t = i / (steps - 1);
        final col = t < .55 ? _mix(_hNavy, _hSlate, t / .55) : _mix(_hSlate, _hSlate2, (t - .55) / .45);
        c.fillRect(x + w * i / steps, y, w / steps + .8, cardH, col);
      }
      // 장식: 오른쪽 큰 원 + 골드 고리 + 점 무늬
      g.setFillColor(PdfColor.fromInt(_hDeco));
      g.drawEllipse(x + w * .86, c.pageH - (y + cardH * .9), cardH * .95, cardH * .95);
      g.fillPath();
      g.setStrokeColor(PdfColor.fromInt(_hGoldDeep));
      g.setLineWidth(.5);
      g.drawEllipse(x + w * .79, c.pageH - (y + cardH * .32), cardH * .36, cardH * .36);
      g.strokePath();
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 6; k++) {
          c.fillRect(x + w * .58 + k * 9, y + 10 + r * 9, .9, .9, 0xFF3C5A82);
        }
      }
      // 아래 연회색 기입 줄
      c.fillRect(x, y + cardH, w, stripH, _hStrip);
      g.restoreContext();
      // 골드 구분선 · 카드 테두리
      c.line(x, y + cardH, x + w, y + cardH, _hGold, width: 1.2);
      g.setStrokeColor(PdfColor.fromInt(0xFFD5DDE8));
      g.setLineWidth(.6);
      g.drawRRect(x, c.pageH - y - h, w, h, radius, radius);
      g.strokePath();

      // 글자
      var yy = y + padTop;
      brandBox.paint(c, x + padX, yy + 1.5);
      final px0 = x + padX + brandW + 10;
      g.setStrokeColor(PdfColor.fromInt(_hGold));
      g.setLineWidth(.7);
      g.drawRRect(px0, c.pageH - (yy + topRow), pillW, topRow, topRow / 2, topRow / 2);
      g.strokePath();
      pill.paint(c, px0 + 7, yy + 1.5);
      kindBox.paint(c, x + w * .6, yy + 1.5);
      yy += topRow + 6;
      title.paint(c, x + padX, yy);
      yy += title.h + 4;
      if (infoBox != null) {
        infoBox.paint(c, x + padX, yy - 2);
        yy += infoBox.h + 2;
      }
      sub.paint(c, x + padX, yy);

      final sy = y + cardH + (stripH - lbl[0].h) / 2;
      final seg = nameSeg;
      for (var i = 0; i < 2; i++) {
        final sx = x + padX + seg * i;
        lbl[i].paint(c, sx, sy);
        c.line(sx + 30, y + cardH + stripH - 6, sx + seg - 18, y + cardH + stripH - 6, 0xFF9AA8BC, width: .5);
      }
      final ux = x + padX + seg * 2;
      lbl[2].paint(c, ux, sy);
      unitText.paint(c, ux + 48, sy + (lbl[2].h - unitText.h) / 2);
    }), after: 6);
  }

  void _partBar(String code, String title) {
    const w = _Flow.textW;
    const c0 = 51.0, h = 18.0;
    final a = text(code, c0, size: 9, bold: true, color: 0xFFFFFFFF, align: 'center');
    final b = text(title, w - c0 - 10, size: 11, bold: true);
    flow.place(_FnBox(h, (c, x, y) {
      c.fillRect(x, y, c0, h, theme);
      c.fillRect(x + c0, y, w - c0, h, soft);
      c.strokeRect(x, y, w, h, theme, width: .9);
      a.paint(c, x, y + (h - a.h) / 2);
      b.paint(c, x + c0 + 7, y + (h - b.h) / 2);
    }), after: 3);
  }

  // ── 개념 블록 (1단) ──
  void _concept(ConceptBlock b, int no) {
    final w = flow.width;
    switch (b) {
      case ConceptHeading(:final text, :final level):
        final t = level <= 1
            ? this.text('$no.  ${WorksheetStyle.sectionTitle(text)}', w, size: 11, bold: true)
            : this.text(text, w, size: 9.5, bold: true, color: theme);
        flow.ensure(t.h + 40);
        flow.space(level <= 1 ? 8 : 4);
        flow.place(t, after: level <= 1 ? 3 : 1.5);
      case ConceptParagraph(:final text):
        flow.place(this.text(text, w), after: 3);
      case ConceptBullets(:final items, :final numbered):
        for (var i = 0; i < items.length; i++) {
          final it = items[i].trim();
          final hasMark = RegExp(r'^[①-⑳]').hasMatch(it);
          final mark = numbered ? (hasMark ? it.substring(0, 1) : circled(i + 1)) : '▶';
          flow.place(hangText(mark, numbered && hasMark ? it.substring(1).trimLeft() : it, w, size: 9.5, left: 4, hang: 15, markColor: theme), after: 1.5);
        }
        flow.space(2);
      case ConceptTable(:final rows, :final caption, :final colFlex):
        final rs = _tableRows(rows, w, colFlex: colFlex, size: 8.5);
        for (var i = 0; i < rs.length; i++) {
          flow.place(rs[i]);
        }
        if (caption != null) {
          flow.place(text('〈표〉 $caption', w, size: 7.5, color: muted, align: 'right'), after: 4);
        } else {
          flow.space(3);
        }
      case ConceptTermCards(:final terms, :final tips):
        if (terms.isNotEmpty) {
          flow.ensure(40);
          flow.space(4);
          flow.place(text('핵심 용어', w, size: 9.5, bold: true, color: theme), after: 2);
          final half = w / 2;
          for (var i = 0; i < terms.length; i += 2) {
            final cells = [
              for (var k = 0; k < 2; k++)
                if (i + k < terms.length)
                  _Stack([(text(terms[i + k].$1, half - 11, size: 9, bold: true, color: theme), .5), (text(terms[i + k].$2, half - 11, size: 8.5), 0)])
                else
                  null,
            ];
            final h = cells.fold<double>(0, (a, s) => s != null && s.h > a ? s.h : a) + 6;
            final first = i == 0, last = i + 2 >= terms.length;
            flow.place(_FnBox(h, (c, x, y) {
              for (var k = 0; k < 2; k++) {
                c.fillRect(x + k * half, y, half, h, 0xFFFFFFFF);
                cells[k]?.paint(c, x + k * half + 5.5, y + 3);
              }
              c.line(x + half, y, x + half, y + h, rule, width: .5);
              c.line(x, y + h, x + w, y + h, last ? theme : rule, width: last ? .6 : .5);
              if (first) c.line(x, y, x + w, y, theme, width: .6);
              c.line(x, y, x, y + h, theme, width: .6);
              c.line(x + w, y, x + w, y + h, theme, width: .6);
            }));
          }
          flow.space(4);
        }
        if (tips.isNotEmpty) flow.place(_keyBox(tips, w, title: '기억 요령'), after: 4);
      case ConceptKeyBox(:final lines, :final title):
        flow.place(_keyBox(lines, w, title: title), after: 4);
      case ConceptFigure(:final figure):
        if (figure is MaterialImage) flow.place(_indent(_image(figure, w * .6), w * .2), after: 4);
      case ConceptDialogue(:final turns):
        for (var i = 0; i < turns.length; i++) {
          final (s, t) = turns[i];
          flow.place(_dialogueRow(s, t, w, first: i == 0));
        }
        flow.space(4);
      case ConceptScene():
        _scene(b, w);
      case ConceptQuestion():
        _question(b, w);
      case ConceptFigureStrip():
        _strip(b, w);
    }
  }

  /// 삽화 + 대화 한 장면. 그림이 있으면 앱 화면처럼 왼쪽 그림(약 38%) · 오른쪽 호롱이 대사(약 62%)를 나란히 놓는다.
  /// 그림이 없으면 1단 전체 폭 대화, 한 쪽보다 크면 위아래로 쌓는 예전 배치로 놓는다.
  void _scene(ConceptScene sc, double w) {
    final figure = sc.figure, turns = sc.turns, caption = sc.caption;
    final capText = (caption ?? '').isNotEmpty && !(figure is MaterialImage && figure.caption != null) ? caption! : null;
    if (figure is MaterialImage && turns.isNotEmpty) {
      const gapX = 10.0;
      final leftW = w * .38, rightW = w - leftW - gapX;
      final rows = [for (var i = 0; i < turns.length; i++) _dialogueRow(turns[i].$1, turns[i].$2, rightW, first: i == 0)];
      final rightH = rows.fold<double>(0, (a, r) => a + r.h);
      final maxH = (rightH < 110 ? 110 : (rightH > 200 ? 200 : rightH)).toDouble();
      final fw = _fitW(figure, leftW, maxH);
      final img = _image(figure, fw);
      final cap = capText == null ? null : text(capText, leftW, size: 7.5, color: muted, align: 'center');
      final leftH = img.h + (cap == null ? 0 : cap.h + 2);
      final h = leftH > rightH ? leftH : rightH;
      if (h <= _pageUsable) {
        flow.place(_FnBox(h, (c, x, y) {
          img.paint(c, x + (leftW - fw) / 2, y);
          cap?.paint(c, x, y + img.h + 2);
          var yy = y;
          for (final r in rows) {
            r.paint(c, x + leftW + gapX, yy);
            yy += r.h;
          }
        }), after: 5);
        return;
      }
    }
    final items = <(_Box, double)>[];
    if (figure is MaterialImage) {
      final iw = _fitW(figure, w * .62, 230);
      items.add((_indent(_image(figure, iw), (w - iw) / 2), 2));
      if (capText != null) items.add((text(capText, w, size: 7.5, color: muted, align: 'center'), 3));
    }
    for (var i = 0; i < turns.length; i++) {
      items.add((_dialogueRow(turns[i].$1, turns[i].$2, w, first: i == 0), 0));
    }
    if (items.isNotEmpty) _placeGroup(items, after: 5);
  }

  /// 쪽 하나에 들어가는 최대 높이 (넘으면 묶음을 풀어 차례로 놓는다 → 넘침 없음)
  static const _pageUsable = _Flow.bottom - _Flow.top - 6;

  /// 한 덩어리로 놓되, 쪽보다 크면 상자별로 나눠 놓는다.
  void _placeGroup(List<(_Box, double)> items, {double after = 4}) {
    final s = _Stack(items);
    if (s.h <= _pageUsable) {
      flow.place(s, after: after);
    } else {
      for (final (b, g) in items) {
        flow.place(b, after: g);
      }
      flow.space(after);
    }
  }

  /// 그림 너비: [maxW] 이하이면서 높이가 [maxH] 를 넘지 않게
  static double _fitW(MaterialImage img, double maxW, double maxH) {
    final byH = maxH * img.aspect;
    return byH < maxW ? byH : maxW;
  }

  _Box _dialogueRow(DialogueSpeaker s, String t, double w, {bool first = false}) {
    const who = 50.0;
    final horong = s == DialogueSpeaker.horong;
    final body = text(t, w - who - 9, size: 9);
    final name = text(horong ? '호롱이' : '나', who, size: 8.5, bold: true, color: horong ? theme : muted, align: 'center');
    final h = body.h + 6;
    return _FnBox(h, (c, x, y) {
      c.fillRect(x, y, who, h, horong ? soft : 0xFFFFFFFF);
      name.paint(c, x, y + (h - name.h) / 2);
      body.paint(c, x + who + 4.5, y + 3);
      c.strokeRect(x, y, who, h, rule, width: first ? .5 : .4);
      c.strokeRect(x + who, y, w - who, h, rule, width: .4);
    });
  }

  /// 확인 물음: 흰 바탕 · 테마 테두리 · 왼쪽 굵은 선 상자 (학생용 = 답 칸, 정답 포함 = 정답 + 호롱이 반응)
  void _question(ConceptQuestion q, double w) {
    final iw = w - 16;
    final items = <(_Box, double)>[
      if ((q.lead ?? '').isNotEmpty) (spans([('호롱이  ', st(8.5, bold: true, color: theme)), (q.lead!, st(9))], iw), 2),
      (spans([('확인 물음  ', st(9, bold: true, color: theme)), (q.ask, st(9.5, bold: true))], iw), 2.5),
    ];
    final fig = q.figure;
    if (fig is MaterialImage) {
      final fw = _fitW(fig, iw * .6, 180);
      items.add((_indent(_image(fig, fw), (iw - fw) / 2), 2.5));
    }
    if (q.choices.isNotEmpty) {
      if (WorksheetStyle.choicesInline(q.choices)) {
        final parts = <(String, TextStyleP)>[];
        for (var i = 0; i < q.choices.length; i++) {
          parts.add(('${i > 0 ? '      ' : ''}${circled(i + 1)} ', st(9, bold: true, color: theme)));
          parts.add((q.choices[i], st(9)));
        }
        items.add((spans(parts, iw, indent: 8), 2));
      } else {
        for (final (i, ch) in q.choices.indexed) {
          items.add((hangText(circled(i + 1), ch, iw, size: 9, left: 8, hang: 14, markColor: theme), .8));
        }
      }
    }
    if (req.includeAnswers && q.hasAnswer) {
      items.add((spans([('정답  ', st(8.5, bold: true, color: WorksheetColors.answer)), (q.answerLabel, st(8.5, bold: true))], iw), 1.5));
      for (var i = 0; i < q.reaction.length; i++) {
        items.add((i == 0 ? spans([('호롱이  ', st(8.5, bold: true, color: theme)), (q.reaction[i], st(8.5))], iw) : text(q.reaction[i], iw, size: 8.5, indent: 34), .8));
      }
    } else {
      items.add((_FnBox(18, (c, x, y) {
        final t = text('내 답', 40, size: 8.5, bold: true, color: muted);
        t.paint(c, x, y + 4);
        c.line(x + 30, y + 15, x + iw * .7, y + 15, 0xFF9AA8BC, width: .5);
      }), 0));
    }
    final s = _Stack(items);
    final h = s.h + 10;
    if (h > _pageUsable) {
      _placeGroup(items, after: 5);
      return;
    }
    flow.place(_FnBox(h, (c, x, y) {
      c.fillRect(x, y, w, h, 0xFFFFFFFF);
      c.strokeRect(x, y, w, h, theme, width: .6);
      c.fillRect(x, y, 2.2, h, theme);
      s.paint(c, x + 10, y + 5);
    }), after: 5);
  }

  /// 키프레임 2~3컷 가로 한 줄 (칸마다 그림 또는 설명 글 + 단계 캡션) + 안내
  void _strip(ConceptFigureStrip s, double w) {
    final cuts = s.cuts.where((c) => c.figure is MaterialImage || (c.detail ?? '').isNotEmpty || c.label.isNotEmpty).toList();
    if (cuts.isEmpty) return;
    final items = <(_Box, double)>[
      if ((s.title ?? '').isNotEmpty) (text(s.title!, w, size: 9.5, bold: true, color: theme), 2.5),
    ];
    const gap = 8.0;
    for (var k = 0; k < cuts.length; k += 3) {
      final row = cuts.sublist(k, k + 3 > cuts.length ? cuts.length : k + 3);
      final n = row.length;
      final cw = (w - gap * (n - 1)) / n;
      final inner = cw - 8;
      final bodies = <_Box?>[];
      final labels = <_Box>[];
      for (final c in row) {
        final fig = c.figure;
        if (fig is MaterialImage) {
          final iw = _fitW(fig, inner, 130);
          bodies.add(_indent(_image(fig, iw), (inner - iw) / 2));
        } else if ((c.detail ?? '').isNotEmpty) {
          bodies.add(text(c.detail!, inner, size: 8.5, align: 'center'));
        } else {
          bodies.add(null);
        }
        labels.add(text(c.label, inner, size: 7.5, bold: true, align: 'center'));
      }
      var bodyH = 0.0, labH = 0.0;
      for (var i = 0; i < n; i++) {
        final bh = bodies[i]?.h ?? 0;
        if (bh > bodyH) bodyH = bh;
        if (labels[i].h > labH) labH = labels[i].h;
      }
      final rowH = bodyH + labH + 12;
      items.add((_FnBox(rowH, (c, x, y) {
        for (var i = 0; i < n; i++) {
          final cx = x + i * (cw + gap);
          c.fillRect(cx, y, cw, rowH, 0xFFFFFFFF);
          c.strokeRect(cx, y, cw, rowH, rule, width: .5);
          final bb = bodies[i];
          if (bb != null) bb.paint(c, cx + 4, y + 4 + (bodyH - bb.h) / 2);
          c.line(cx + 6, y + rowH - labH - 5, cx + cw - 6, y + rowH - labH - 5, rule, width: .35);
          labels[i].paint(c, cx + 4, y + rowH - labH - 3);
        }
      }), 3));
    }
    if ((s.note ?? '').isNotEmpty) items.add((text('▶ ${s.note!}', w, size: 7.5, color: muted, align: 'right'), 0));
    _placeGroup(items, after: 6);
  }

  /// 핵심 상자: 흰 바탕 · 테마 테두리 · 왼쪽 굵은 테마 선
  _Box _keyBox(List<String> lines, double w, {String? title}) {
    final items = <(_Box, double)>[
      if (title != null) (text(title, w - 16, size: 9, bold: true, color: theme), 1),
      for (final l in lines) (text(l, w - 16, size: 9), .5),
    ];
    final s = _Stack(items);
    final h = s.h + 6;
    return _FnBox(h, (c, x, y) {
      c.fillRect(x, y, w, h, 0xFFFFFFFF);
      c.strokeRect(x, y, w, h, theme, width: .6);
      c.fillRect(x, y, 2.2, h, theme);
      s.paint(c, x + 9, y + 3);
    });
  }

  /// 표 → 행 상자들 (흰 바탕 · #F8FAFC 헤더 · 테마 테두리 · 열별 정렬 · 첫 열 굵게)
  List<_Box> _tableRows(List<List<String>> rows0, double width, {List<int>? colFlex, double size = 8.5}) {
    final rows = TableRules.dropBlankHeader(rows0);
    if (rows.isEmpty) return const [];
    final n = rows.fold<int>(0, (a, r) => r.length > a ? r.length : a);
    final weights = TableRules.columnWeights(rows, colFlex: colFlex);
    final sum = weights.fold<double>(0, (a, b) => a + b);
    final ws = [for (final x in weights) width * x / sum];
    final aligns = TableRules.columnAligns(rows);
    const pad = 4.0;
    final out = <_Box>[];
    for (var r = 0; r < rows.length; r++) {
      final head = r == 0;
      final cells = [
        for (var c = 0; c < n; c++)
          TextBlock.layout(c < rows[r].length ? rows[r][c] : '', f, ws[c] - pad * 2,
              style: TextStyleP(size: size, bold: head || (c == 0 && n > 1), color: ink, lineGap: 1.3), align: head || aligns[c] == CellAlign.center ? 'center' : 'left'),
      ];
      final h = cells.fold<double>(0, (a, t) => t.height > a ? t.height : a) + 3.2;
      final last = r == rows.length - 1;
      out.add(_FnBox(h, (cv, x, y) {
        var xx = x;
        for (var c = 0; c < n; c++) {
          cv.fillRect(xx, y, ws[c], h, head ? soft : 0xFFFFFFFF);
          cells[c].paint(cv, xx + pad, y + (h - cells[c].height) / 2);
          if (c > 0) cv.line(xx, y, xx, y + h, theme, width: .35);
          xx += ws[c];
        }
        cv.line(x, y, x + width, y, theme, width: head ? .6 : .35);
        cv.line(x, y, x, y + h, theme, width: .6);
        cv.line(x + width, y, x + width, y + h, theme, width: .6);
        if (last) cv.line(x, y + h, x + width, y + h, theme, width: .6);
      }));
    }
    return out;
  }

  // ── 문항 (2단) ──
  _Box _sharedBanner(int from, int to, String lead, WorksheetProblem p, double w) {
    return _Stack([
      (text(ProblemGroup.banner(from, to, lead), w, size: 9, bold: true, color: theme), 2),
      for (final m in p.materials) (_material(m, w - 4), 2),
    ]);
  }

  _Box _groupHead(int letter, int kindIndex, int n, bool essay, double w) {
    final (h, sub) = WorksheetStyle.groupHead(letter, kindIndex, n, essay);
    final t = spans([(h, st(9.5, bold: true, color: theme)), ('   $sub', st(8, color: muted))], w);
    return _FnBox(t.h + 5, (c, x, y) => t.paint(c, x, y + 4));
  }

  static const _hang = 19.0;

  _Box _stem(int no, String stem, double w) {
    final nb = text('$no.', _hang + 6, size: 10, bold: true, color: theme);
    final tb = text(stem, w - _hang, size: 9.5);
    return _FnBox(tb.h, (c, x, y) {
      nb.paint(c, x, y);
      tb.paint(c, x + _hang, y);
    });
  }

  _Box _problem(int no, WorksheetProblem p, _Box? head) {
    final w = flow.width;
    final inner = w - 4;
    final items = <(_Box, double)>[
      if (head != null) (head, 1),
      (_stem(no, p.stem, w), 2.5),
      for (final m in p.materials) (_material(m, inner), 2.5),
    ];
    if (WorksheetStyle.choicesInline(p.choices)) {
      final parts = <(String, TextStyleP)>[];
      for (var i = 0; i < p.choices.length; i++) {
        parts.add(('${i > 0 ? '      ' : ''}${circled(i + 1)} ', st(9, bold: true, color: theme)));
        parts.add((p.choices[i], st(9)));
      }
      items.add((spans(parts, w, indent: _hang), 1));
    } else {
      for (final (i, ch) in p.choices.indexed) {
        items.add((hangText(circled(i + 1), ch, w, size: 9, left: _hang - 2, hang: 14, markColor: theme), .8));
      }
    }
    final s = _Stack(items);
    final h = s.h + 7;
    return _FnBox(h, (c, x, y) {
      s.paint(c, x, y + 2.5);
      c.line(x, y + h, x + w, y + h, rule, width: .5);
    });
  }

  static final _numberedOption = RegExp(r'^[1-9][0-9]*번 보기$');

  // Exception to keeping a question together: oversized sets of diagram
  // choices must be able to continue in the next column/page at full scale.
  List<(_Box, double)> _splitImageProblem(
    int no, WorksheetProblem p, _Box? head,
  ) {
    final w = flow.width;
    final opener = <(_Box, double)>[
      if (head != null) (head, 1),
      (_stem(no, p.stem, w), 2.5),
    ];
    final out = <(_Box, double)>[];
    var opened = false;
    for (final m in p.materials) {
      if (m is MaterialImage && _numberedOption.hasMatch(m.caption ?? '')) {
        if (!opened) {
          out.add((_Stack(opener), 2.5));
          opened = true;
        }
        final labeled = MaterialImage(m.png, m.pxWidth, m.pxHeight,
            caption: '${no}번 문항 · ${m.caption}');
        out.add((_material(labeled, w - 4), 3));
      } else if (!opened) {
        opener.add((_material(m, w - 4), 2.5));
      } else {
        out.add((_material(m, w - 4), 2.5));
      }
    }
    out.add((_Stack([
      (text('${no}번 문항 · 선택지', w, size: 8, bold: true, color: theme), 2),
      for (final (i, ch) in p.choices.indexed)
        (hangText(circled(i + 1), ch, w, size: 9, left: _hang - 2,
            hang: 14, markColor: theme), .8),
      (_FnBox(5, (c, x, y) => c.line(x, y + 5, x + w, y + 5, rule, width: .5)), 2),
    ]), 2));
    return out;
  }

  _Box _essay(int no, WorksheetProblem p) {
    const w = _Flow.textW;
    const lineH = 24.0;
    final items = <(_Box, double)>[
      (_stem(no, p.stem, w), 3),
      for (final m in p.materials) (_material(m, w * .7), 3),
    ];
    final s = _Stack(items);
    final h = s.h + lineH * 4 + 4;
    return _FnBox(h, (c, x, y) {
      s.paint(c, x, y + 2);
      for (var i = 1; i <= 4; i++) {
        final ly = y + s.h + 2 + lineH * i;
        c.line(x + 5, ly, x + w - 5, ly, i == 4 ? theme : rule, width: i == 4 ? .7 : .5);
      }
    });
  }

  _Box _indent(_Box b, double dx) => _FnBox(b.h, (c, x, y) => b.paint(c, x + dx, y));

  final _imgCache = <MaterialImage, PdfImage>{};

  _Box _image(MaterialImage img, double w) {
    final pi = _imgCache[img] ??= PdfImage.file(flow.doc, bytes: img.png);
    final h = w / img.aspect;
    final cap = img.caption == null ? null : text('〈그림〉 ${img.caption!}', w, size: 7.5, color: muted, align: 'right');
    return _FnBox(h + (cap == null ? 0 : cap.h + 1), (c, x, y) {
      c.g.drawImage(pi, x, c.pageH - y - h, w, h);
      cap?.paint(c, x, y + h + 1);
    });
  }

  _Box _material(ProblemMaterial m, double w) {
    switch (m) {
      case MaterialImage():
        return _indent(_image(m, w * .82), w * .09); // 문항 속 그림은 단 너비의 82% · 가운데
      case MaterialFigure():
        return _FnBox(0, (c, x, y) {});
      case MaterialTable(:final rows, :final caption):
        final rs = _tableRows(rows, w, size: 8);
        return _Stack([for (final r in rs) (r, 0), if (caption != null) (text('〈$caption〉', w, size: 7.5, color: muted, align: 'right'), 0) else (_FnBox(1, (c, x, y) {}), 0)]);
      case MaterialPassage(:final entries, :final title):
        return _Stack([
          if (title != null) (text('[자료]  $title', w, size: 8, bold: true, color: theme), 1),
          for (final (l, t) in entries) (l.isEmpty ? text(t, w, size: 8.5) : spans([('$l  ', st(8.5, bold: true, color: theme)), (t, st(8.5))], w), 1),
        ]);
      case final MaterialBogi bogi:
        final s = _Stack([
          (text('<${bogi.title}>', w - 10, size: 8, bold: true, color: theme, align: 'center'), 1),
          for (var i = 0; i < bogi.items.length; i++) (hangText('${bogi.labelAt(i)}.', bogi.items[i], w - 10, size: 8.5, hang: 13), 1),
        ]);
        return _FnBox(s.h + 6, (c, x, y) {
          c.strokeRect(x, y, w, s.h + 6, rule, width: .6);
          s.paint(c, x + 5, y + 3);
        });
    }
  }

  // ── 정답 및 해설 ──
  List<_Box> _quickTables(List<WorksheetProblem> probs) {
    const per = 10;
    const w = _Flow.textW;
    const labW = 45.0;
    const cw = (w - labW) / per;
    final out = <_Box>[];
    for (var k = 0; k < probs.length; k += per) {
      final slice = [for (var i = k; i < k + per && i < probs.length; i++) i];
      final rowsText = [
        ['구분', for (final i in slice) '${i + 1}'],
        ['정답', for (final i in slice) probs[i].isChoice ? circled(probs[i].answerIndex! + 1) : '서술형'],
        ['내용', for (final i in slice) probs[i].isChoice ? WorksheetStyle.shortAnswer(probs[i].choices[probs[i].answerIndex!]) : '채점 기준'],
      ];
      final blocks = [
        for (var r = 0; r < 3; r++)
          [
            for (var j = 0; j <= slice.length; j++)
              TextBlock.layout(j < rowsText[r].length ? rowsText[r][j] : '', f, (j == 0 ? labW : cw) - 4,
                  style: TextStyleP(size: r == 0 || j == 0 ? 8 : 7.5, bold: r == 0 || j == 0, lineGap: 1.25), align: 'center'),
          ],
      ];
      final hs = [for (final row in blocks) row.fold<double>(0, (a, t) => t.height > a ? t.height : a) + 3];
      final total = hs.fold<double>(0, (a, b) => a + b);
      out.add(_FnBox(total, (c, x, y) {
        var yy = y;
        for (var r = 0; r < 3; r++) {
          var xx = x;
          for (var j = 0; j <= slice.length; j++) {
            final cwj = j == 0 ? labW : cw;
            c.fillRect(xx, yy, cwj, hs[r], r == 0 || j == 0 ? soft : 0xFFFFFFFF);
            final t = blocks[r][j];
            t.paint(c, xx + 2, yy + (hs[r] - t.height) / 2);
            c.strokeRect(xx, yy, cwj, hs[r], theme, width: .4);
            xx += cwj;
          }
          yy += hs[r];
        }
        c.strokeRect(x, y, labW + cw * slice.length, total, theme, width: .7);
      }));
    }
    return out;
  }

  _Box _answer(int no, WorksheetProblem p) {
    final w = flow.width;
    final head = spans([('$no.  ', st(9.5, bold: true, color: theme)), (p.isChoice ? '정답  ${p.answerLabel}' : '서술형', st(9, bold: true, color: theme))], w);
    final trap = _trapText(p.trap);
    final items = <(_Box, double)>[
      (head, 1),
      if (!p.isChoice && (p.answerText ?? '').isNotEmpty) ...[(text('모범 답안 요지', w, size: 8.5, bold: true), 0), (text(p.answerText!, w, size: 8.5), 1)],
      for (final e in p.explanation) (text(e, w, size: 8.5), .5),
      if (trap != null) (spans([('함정  ', st(8.5, bold: true, color: theme)), (trap, st(8.5))], w), .5),
    ];
    final s = _Stack(items);
    final h = s.h + 6;
    return _FnBox(h, (c, x, y) {
      s.paint(c, x, y + 2);
      c.line(x, y + h, x + w, y + h, rule, width: .4);
    });
  }

  static String? _trapText(String? t) => WorksheetStyle.trapBody(t);
}
