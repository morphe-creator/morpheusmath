import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/services/docx_omml.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_answer_key.dart';
import 'package:path_provider/path_provider.dart';

/// 연산 훈련 시험지 .docx 내보내기 (테스트).
///
/// 학교 시험지 스타일: **가운데 세로선** + **좌·우 2단**에 문제 배치.
///
/// 실제 Word 다단([w:cols]) 흐름을 사용하므로 문항 길이가 달라도
/// 왼쪽 단을 아래까지 채운 뒤 오른쪽 단, 다음 페이지 왼쪽 단 순으로 이어진다.
/// 각 문항은 나뉘지 않는 한 행짜리 블록으로 묶어 단/페이지 경계에서
/// 문제 본문과 답안 공간이 갈라지지 않게 한다.
class MathWorksheetExporter {
  MathWorksheetExporter._();

  /// 한 페이지·한 열에 넣는 문항 수 (좌·우 각 이 개수 → 페이지당 최대 2×)
  /// 도형·긴 객관식 등 기본 밀도.
  static const int problemsPerColumn = 3;

  /// 중간 밀도 (짧은 문장·도형 없음)
  static const int problemsPerColumnMedium = 6;

  /// 고밀도 (단순 사칙 `3 + 5 =` 등 — 페이지당 문항 수 확보)
  static const int problemsPerColumnCompact = 10;

  /// 한 문제 페이지의 최대 문항 수 (기본 밀도 기준)
  static int get problemsPerPage => problemsPerColumn * 2;

  /// 문항 특성에 따른 페이지당 최대 문항 수 (좌+우)
  static int problemsPerPageFor(List<MathProblem> problems) =>
      _perColumnFor(problems, hasFigures: false) * 2;

  /// 기기 저장에 쓰기 좋은 폴더.
  /// 우선순위: 다운로드 → (Android) 공용 Download → 앱 documents/worksheets
  static Future<Directory> preferredSaveDirectory() async {
    try {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) {
        if (!await downloads.exists()) {
          await downloads.create(recursive: true);
        }
        return downloads;
      }
    } catch (_) {}

    // Android 등: 공용 Download 경로 시도
    if (Platform.isAndroid) {
      final candidates = ['/storage/emulated/0/Download', '/sdcard/Download'];
      for (final path in candidates) {
        try {
          final d = Directory(path);
          if (await d.exists()) return d;
        } catch (_) {}
      }
    }

    final docs = await getApplicationDocumentsDirectory();
    final sub = Directory('${docs.path}${Platform.pathSeparator}worksheets');
    if (!await sub.exists()) {
      await sub.create(recursive: true);
    }
    return sub;
  }

  /// [problems] 를 좌·우 2단 시험지로 저장.
  /// 페이지마다 왼쪽 1..k · 오른쪽 k+1..2k 순 (전체 반반 분할이 아님).
  /// [figureImages]: 문항 0-based 인덱스 → PNG 바이트 (앱 도형 캡처)
  /// [saveToDevice]: true면 다운로드/worksheets 등 기기 폴더에 저장.
  static Future<File> export({
    required SkillLevelDefinition level,
    required List<MathProblem> problems,
    String? fileName,
    bool includeAnswerKey = true,
    bool includeConcept = false,
    String locale = 'ko',
    Directory? outputDirectory,
    bool saveToDevice = true,
    Map<int, Uint8List>? figureImages,
  }) async {
    final title = level.titleForLocale(locale);
    final safeBase = title
        .replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    final conceptPages = includeConcept
        ? MathTheoryPagesCatalog.pagesFor(level.id)
        : const <String>[];
    final safeFileName = fileName ??
        (conceptPages.isNotEmpty
            ? '${safeBase}_${problems.length}문항_개념+문항_시험지.docx'
            : '${safeBase}_${problems.length}문항_시험지.docx');

    final zipBytes = buildDocxBytes(
      level: level,
      problems: problems,
      includeAnswerKey: includeAnswerKey,
      includeConcept: includeConcept,
      locale: locale,
      figureImages: figureImages,
    );
    final dir =
        outputDirectory ??
        (saveToDevice
            ? await preferredSaveDirectory()
            : await getApplicationDocumentsDirectory());
    final file = File('${dir.path}${Platform.pathSeparator}$safeFileName');
    await file.writeAsBytes(zipBytes);
    return file;
  }

  /// 테스트·미리보기용: 파일 없이 docx 바이트만 생성
  ///
  /// [figureImages] 키 = 전체 문항 리스트의 0-based 인덱스.
  static List<int> buildDocxBytes({
    required SkillLevelDefinition level,
    required List<MathProblem> problems,
    bool includeAnswerKey = true,
    bool includeConcept = false,
    String locale = 'ko',
    Map<int, Uint8List>? figureImages,
  }) {
    if (problems.isEmpty) {
      throw ArgumentError('problems must not be empty');
    }

    final figures = figureImages ?? const <int, Uint8List>{};
    // 안정적인 rId: 인덱스 오름차순
    final figKeys = figures.keys.toList()..sort();
    final figRIdByIndex = <int, String>{};
    for (var i = 0; i < figKeys.length; i++) {
      figRIdByIndex[figKeys[i]] = 'rIdFig${i + 1}';
    }

    final title = level.titleForLocale(locale);
    final conceptPages = includeConcept
        ? MathTheoryPagesCatalog.pagesFor(level.id)
        : const <String>[];
    final documentXml = _buildDocumentXml(
      title: title,
      levelId: level.id,
      elementary: level.gradeBand == GradeBand.elementary,
      problems: problems,
      includeAnswerKey: includeAnswerKey,
      conceptPages: conceptPages,
      figureRIds: figRIdByIndex,
    );
    final headerXml = _buildHeaderXml(
      title: title,
      count: problems.length,
      includeConcept: conceptPages.isNotEmpty,
    );
    final footerXml = _buildFooterXml();

    final contentTypes = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln(
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
      )
      ..writeln(
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
      )
      ..writeln('<Default Extension="xml" ContentType="application/xml"/>')
      ..writeln('<Default Extension="png" ContentType="image/png"/>')
      ..writeln(
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>',
      )
      ..writeln(
        '<Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>',
      )
      ..writeln(
        '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>',
      )
      ..writeln('</Types>');

    final docRels = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln(
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      )
      ..writeln(
        '<Relationship Id="rIdHeader" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>',
      )
      ..writeln(
        '<Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>',
      );
    for (var i = 0; i < figKeys.length; i++) {
      final rId = figRIdByIndex[figKeys[i]]!;
      final name = 'media/fig_${figKeys[i] + 1}.png';
      docRels.writeln(
        '<Relationship Id="$rId" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" '
        'Target="$name"/>',
      );
    }
    docRels.writeln('</Relationships>');

    final archive = Archive();
    archive.addFile(
      ArchiveFile('[Content_Types].xml', 0, _utf8(contentTypes.toString())),
    );
    archive.addFile(
      ArchiveFile(
        '_rels/.rels',
        0,
        _utf8('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>'''),
      ),
    );
    archive.addFile(
      ArchiveFile('word/_rels/document.xml.rels', 0, _utf8(docRels.toString())),
    );
    archive.addFile(ArchiveFile('word/document.xml', 0, _utf8(documentXml)));
    archive.addFile(ArchiveFile('word/header1.xml', 0, _utf8(headerXml)));
    archive.addFile(ArchiveFile('word/footer1.xml', 0, _utf8(footerXml)));

    for (final idx in figKeys) {
      final bytes = figures[idx]!;
      final name = 'word/media/fig_${idx + 1}.png';
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    return ZipEncoder().encode(archive)!;
  }

  static String _buildDocumentXml({
    required String title,
    required String levelId,
    required bool elementary,
    required List<MathProblem> problems,
    required bool includeAnswerKey,
    required List<String> conceptPages,
    required Map<int, String> figureRIds,
  }) {
    final n = problems.length;

    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.writeln(
      '<w:document '
      'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
      'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" '
      'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
      'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
      'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">',
    );
    buf.writeln('<w:body>');

    // 개념은 전폭(1단). 문제 2단 흐름과 섞지 않는다.
    if (conceptPages.isNotEmpty) {
      buf.writeln(_pPlain('$title 개념정리', bold: true));
      buf.writeln(_pPlain('($levelId)'));
      buf.writeln(_emptyP());
      for (final page in conceptPages) {
        buf.write(_conceptPageXml(page));
        buf.writeln(_emptyP());
      }
      buf.writeln(_pageBreak());
    }

    // 본문 제목 (헤더와 별도) — 1페이지 상단
    buf.writeln(_pBold('수학 연산 시험지'));
    buf.writeln(_pPlain('$title  ($levelId)  ·  총 $n문항'));
    buf.writeln(_p('이름 ______________  반 ____  번 ____'));
    if (figureRIds.isNotEmpty) {
      buf.writeln(
        _p(
          '※ 도형/그래프: 앱 화면과 동일한 그림(캡처) · '
          '캡처 실패 문항은 문자 스케치',
        ),
      );
    }
    buf.writeln(_emptyP());

    // 제목은 전체 폭, 문제부터 실제 Word 2단 섹션으로 전환한다.
    // Word가 남은 세로 공간을 계산하므로 문항 길이가 달라도 빈칸이 고르게 채워진다.
    buf.writeln(_startContinuousTwoColumnSection());
    final perColumn = _perColumnFor(
      problems,
      hasFigures: figureRIds.isNotEmpty,
    );
    final compact = perColumn >= problemsPerColumnCompact;
    buf.write(
      _flowingTwoColumnProblemsXml(
        problems: problems,
        figureRIds: figureRIds,
        compactLayout: compact,
      ),
    );

    if (includeAnswerKey) {
      // 문제 끝 → 다음 페이지에 정답·해설
      buf.writeln(_pageBreak());
      buf.writeln(_pBold('【정답 및 해설】 (교사·검수용 · 문제 다음 페이지)'));
      buf.writeln(_pPlain('$title  ·  $levelId  ·  총 $n문항'));
      buf.writeln(_emptyP());

      if (elementary && WorksheetAnswerKey.usesCompactAnswerKey(levelId)) {
        buf.write(
          _lowerElementaryAnswerKeyXml(
            levelId: levelId,
            problems: problems,
          ),
        );
      } else {
        buf.write(
          _standardAnswerKeyXml(
            problems: problems,
            elementary: elementary,
            figureRIds: figureRIds,
          ),
        );
      }
    }

    buf.writeln(MorpheClosingNotice.math(
      elementary: elementary,
      levelId: levelId,
      unitTitle: title,
    ).bodyTableXml());

    // 마지막 섹션(문제와 풀이)은 실제 2단. 가운데 구분선을 Word가 그린다.
    buf.writeln('''
<w:sectPr>
  <w:type w:val="continuous"/>
  <w:pgSz w:w="11906" w:h="16838"/>
  <w:pgMar w:top="720" w:right="720" w:bottom="720" w:left="720" w:header="500" w:footer="500" w:gutter="0"/>
  <w:cols w:num="2" w:space="360" w:sep="1"/>
  <w:headerReference r:id="rIdHeader" w:type="default"/>
  <w:footerReference r:id="rIdFooter" w:type="default"/>
</w:sectPr>''');

    buf.writeln('</w:body>');
    buf.writeln('</w:document>');
    return buf.toString();
  }

  /// 기본 정답지: 정답 일람(한 줄 6개) + 문항별 해설.
  /// 2단 해설 표식은 〔요점〕·〔풀이〕로 풀고, 초등은 【쉽게 따라하기】를 뺀다.
  static String _standardAnswerKeyXml({
    required List<MathProblem> problems,
    required bool elementary,
    required Map<int, String> figureRIds,
  }) {
    final n = problems.length;
    final buf = StringBuffer();
    buf.writeln(_pBold('■ 정답 일람'));
    final answers = <String>[];
    for (var i = 0; i < n; i++) {
      answers.add('${i + 1}. ${_plainAnswer(problems[i])}');
    }
    const perLine = 6;
    for (var i = 0; i < answers.length; i += perLine) {
      final end = (i + perLine < answers.length) ? i + perLine : answers.length;
      buf.writeln(_p(answers.sublist(i, end).join('   ')));
    }
    buf.writeln(_emptyP());
    buf.writeln(_pBold('■ 문항별 해설'));
    buf.writeln(_emptyP());

    for (var i = 0; i < n; i++) {
      final p = problems[i];
      buf.writeln(_pBoldKeepNext('${i + 1}. 정답: ${_plainAnswer(p)}'));
      final lines = WorksheetAnswerKey.explanationLines(
        p.explanation,
        elementary: elementary,
      );
      if (lines.isNotEmpty) {
        for (final t in lines) {
          if (t.isEmpty) {
            buf.writeln(_emptyP());
          } else if (t == WorksheetAnswerKey.keyPointsLabel ||
              t == WorksheetAnswerKey.detailLabel) {
            buf.writeln(_pBold(t));
          } else {
            buf.writeln(_p(t));
          }
        }
      } else {
        buf.writeln(_p('(해설 없음)'));
      }
      if (p.geometryExtras != null || p.functionExtras != null) {
        final hasImg = figureRIds.containsKey(i);
        buf.writeln(
          _p(
            hasImg
                ? '※ 문제 쪽 도형/그래프 = 앱 화면 캡처 이미지'
                : '※ 도형/그래프: 문자 스케치(캡처 없음) · 앱 화면 참고',
          ),
        );
      }
      buf.writeln(_emptyP());
    }
    return buf.toString();
  }

  /// 3학년 이하·4~6학년 규칙 초등 레벨: 정답 일람 5열 표 + 필요한 문항만 한 줄 풀이.
  static String _lowerElementaryAnswerKeyXml({
    required String levelId,
    required List<MathProblem> problems,
  }) {
    final buf = StringBuffer();
    buf.writeln(_pBold('■ 정답 일람'));
    buf.writeln(
      _answerGridTable([
        for (var i = 0; i < problems.length; i++)
          '${i + 1}. ${WorksheetAnswerKey.displayAnswer(levelId, _plainAnswer(problems[i]))}',
      ]),
    );
    buf.writeln(_emptyP());

    final entries = [
      for (final p in problems) WorksheetAnswerKey.classify(levelId, p),
    ];
    final hasNotes = entries.any(
      (e) => e.kind != WorksheetAnswerKind.answerOnly,
    );
    if (!hasNotes) {
      buf.writeln(_p('※ 단순 계산 문항이라 정답만 싣습니다.'));
      return buf.toString();
    }
    final allNotes = entries.every(
      (e) => e.kind != WorksheetAnswerKind.answerOnly,
    );
    buf.writeln(
      _pBold(allNotes ? '■ 문항별 풀이' : '■ 틀리기 쉬운 문항 풀이 (나머지는 정답만)'),
    );
    for (var i = 0; i < problems.length; i++) {
      final e = entries[i];
      switch (e.kind) {
        case WorksheetAnswerKind.answerOnly:
          break;
        case WorksheetAnswerKind.hint:
          for (var j = 0; j < e.lines.length; j++) {
            buf.writeln(_pAnswerNote(j == 0 ? '${i + 1}. ${e.lines[j]}' : e.lines[j]));
          }
        case WorksheetAnswerKind.original:
          final answer = WorksheetAnswerKey.displayAnswer(
            levelId,
            _plainAnswer(problems[i]),
          );
          buf.writeln(_pBoldKeepNext('${i + 1}. 정답: $answer'));
          for (final line in e.lines) {
            buf.writeln(_pAnswerNote(line));
          }
      }
    }
    return buf.toString();
  }

  /// 정답 일람 5열 표 (2단 한 칸 폭).
  static String _answerGridTable(List<String> cells, {int columns = 5}) {
    const totalW = 4800;
    final colW = totalW ~/ columns;
    final buf = StringBuffer()
      ..writeln('<w:tbl>')
      ..writeln('<w:tblPr>')
      ..writeln('<w:tblW w:w="$totalW" w:type="dxa"/>')
      ..writeln('''<w:tblBorders>
  <w:top w:val="single" w:sz="4" w:space="0" w:color="BBBBBB"/>
  <w:left w:val="single" w:sz="4" w:space="0" w:color="BBBBBB"/>
  <w:bottom w:val="single" w:sz="4" w:space="0" w:color="BBBBBB"/>
  <w:right w:val="single" w:sz="4" w:space="0" w:color="BBBBBB"/>
  <w:insideH w:val="single" w:sz="4" w:space="0" w:color="DDDDDD"/>
  <w:insideV w:val="single" w:sz="4" w:space="0" w:color="DDDDDD"/>
</w:tblBorders>''')
      ..writeln('<w:tblLayout w:type="fixed"/>')
      ..writeln('</w:tblPr>')
      ..write('<w:tblGrid>');
    for (var c = 0; c < columns; c++) {
      buf.write('<w:gridCol w:w="$colW"/>');
    }
    buf.writeln('</w:tblGrid>');
    for (var i = 0; i < cells.length; i += columns) {
      buf.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
      for (var c = 0; c < columns; c++) {
        final idx = i + c;
        final text = idx < cells.length ? cells[idx] : '';
        buf.write(
          '<w:tc><w:tcPr><w:tcW w:w="$colW" w:type="dxa"/>'
          '<w:tcMar><w:top w:w="20" w:type="dxa"/><w:left w:w="50" w:type="dxa"/>'
          '<w:bottom w:w="20" w:type="dxa"/><w:right w:w="30" w:type="dxa"/></w:tcMar>'
          '</w:tcPr>',
        );
        buf.write(
          text.isEmpty
              ? '<w:p/>'
              : DocxOmml.paragraph(
                  text,
                  sz: 18,
                  extraPPr: '<w:spacing w:after="0" w:line="240" w:lineRule="auto"/>',
                ),
        );
        buf.write('</w:tc>');
      }
      buf.writeln('</w:tr>');
    }
    buf.writeln('</w:tbl>');
    return buf.toString();
  }

  /// 정답지 한 줄 풀이 (조금 촘촘하게).
  static String _pAnswerNote(String text) => DocxOmml.paragraph(
        text,
        sz: 19,
        extraPPr: '<w:spacing w:after="40" w:line="252" w:lineRule="auto"/>',
      );

  static String _pageBreak() => '<w:p><w:r><w:br w:type="page"/></w:r></w:p>';

  /// 제목 아래에서 같은 페이지의 실제 2단 섹션을 시작한다.
  /// 이 문단의 sectPr은 앞쪽(제목) 1단 섹션을 닫고, 뒤쪽 본문은 문서 끝의
  /// 2단 sectPr 설정을 사용한다.
  static String _startContinuousTwoColumnSection() => '''
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:type w:val="continuous"/>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="720" w:right="720" w:bottom="720" w:left="720" w:header="500" w:footer="500" w:gutter="0"/>
      <w:cols w:num="1"/>
      <w:headerReference r:id="rIdHeader" w:type="default"/>
      <w:footerReference r:id="rIdFooter" w:type="default"/>
    </w:sectPr>
  </w:pPr>
</w:p>''';

  /// 문항 목록 밀도에 따른 한 열 문항 수.
  ///
  /// - 도형/그래프 있음 → 3 (기본)
  /// - 짧은 객관식·문장형 → 6
  /// - 단순 사칙(한 줄 `a + b =`) 다수 → 10 (페이지당 최대 20)
  static int _perColumnFor(
    List<MathProblem> problems, {
    required bool hasFigures,
  }) {
    if (problems.isEmpty) return problemsPerColumn;
    if (hasFigures) return problemsPerColumn;
    if (problems.any(
      (p) => p.geometryExtras != null || p.functionExtras != null,
    )) {
      return problemsPerColumn;
    }

    // 객관식(보기 줄)은 공간 많이 씀 → 기본 밀도 유지
    final hasChoices = problems.any(
      (p) => _questionLines(p.question).any(_isChoiceLine),
    );
    if (hasChoices) return problemsPerColumn;

    final compactN = problems.where(_isCompactArithmeticProblem).length;
    if (compactN >= (problems.length * 0.75).ceil()) {
      return problemsPerColumnCompact;
    }

    final avgLen =
        problems
            .map((p) => p.question.replaceAll(RegExp(r'\s+'), '').length)
            .fold<int>(0, (a, b) => a + b) /
        problems.length;

    // 짧은 주관식 문장 (도형 없음)
    if (avgLen <= 48) {
      return problemsPerColumnMedium;
    }
    return problemsPerColumn;
  }

  /// 단순 사칙·한 줄 식 (페이지 고밀도 배치 대상)
  static bool _isCompactArithmeticProblem(MathProblem p) {
    if (p.geometryExtras != null || p.functionExtras != null) return false;
    final lines = _questionLines(p.question);
    if (lines.isEmpty || lines.length > 2) return false;
    if (lines.any(_isChoiceLine)) return false;
    final stem = lines.join(' ').trim();
    if (stem.length > 36) return false;
    // 3 + 5 =  /  12×3=  /  100-7=
    if (RegExp(
      r'^[\d\s.,+\-×xX*÷/=?()]+$',
    ).hasMatch(stem.replaceAll(' ', ''))) {
      return true;
    }
    // 가로 레이아웃 짧은 식
    if (p.horizontalLayout && stem.length <= 28) return true;
    return false;
  }

  /// 실제 Word 다단 흐름에 문항을 순서대로 넣는다.
  ///
  /// 문항 수로 페이지를 미리 자르지 않는다. Word가 각 문항의 렌더링 높이를
  /// 기준으로 왼쪽 단 → 오른쪽 단 → 다음 페이지 순으로 자동 배치한다.
  static String _flowingTwoColumnProblemsXml({
    required List<MathProblem> problems,
    required Map<int, String> figureRIds,
    bool compactLayout = false,
  }) {
    final buf = StringBuffer();
    for (var i = 0; i < problems.length; i++) {
      final content = _columnProblemsXml(
        [problems[i]],
        startIndex: i + 1,
        absoluteStart: i,
        figureRIds: figureRIds,
        compactLayout: compactLayout,
      );
      buf.writeln(_problemBlockTable(content));
    }
    return buf.toString();
  }

  /// 한 문항을 단/페이지 경계에서 쪼개지지 않는 고정 폭 블록으로 만든다.
  static String _problemBlockTable(String content) =>
      '''
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="4800" w:type="dxa"/>
    <w:tblInd w:w="0" w:type="dxa"/>
    <w:tblBorders>
      <w:top w:val="nil"/><w:left w:val="nil"/>
      <w:bottom w:val="nil"/><w:right w:val="nil"/>
      <w:insideH w:val="nil"/><w:insideV w:val="nil"/>
    </w:tblBorders>
    <w:tblLayout w:type="fixed"/>
  </w:tblPr>
  <w:tblGrid><w:gridCol w:w="4800"/></w:tblGrid>
  <w:tr>
    <w:trPr><w:cantSplit/></w:trPr>
    <w:tc>
      <w:tcPr>
        <w:tcW w:w="4800" w:type="dxa"/>
        <w:tcMar>
          <w:top w:w="20" w:type="dxa"/><w:left w:w="40" w:type="dxa"/>
          <w:bottom w:w="20" w:type="dxa"/><w:right w:w="80" w:type="dxa"/>
        </w:tcMar>
      </w:tcPr>
      $content
    </w:tc>
  </w:tr>
</w:tbl>''';

  /// 한 열의 문제 블록 XML (여러 문단)
  ///
  /// [absoluteStart]: 전체 문제 리스트에서의 시작 0-based 인덱스
  /// [figureRIds]: 전체 0-based 인덱스 → rId
  ///
  /// 문제 본문과 보기(1. 2. 3. 4.)는 **줄바꿈 → 별도 문단**으로 구분한다.
  static String _columnProblemsXml(
    List<MathProblem> problems, {
    required int startIndex,
    required int absoluteStart,
    required Map<int, String> figureRIds,
    bool compactLayout = false,
  }) {
    final buf = StringBuffer();
    for (var i = 0; i < problems.length; i++) {
      final num = startIndex + i;
      final absIdx = absoluteStart + i;
      final p = problems[i];
      final lines = _questionLines(p.question);
      final tight = compactLayout || _isCompactArithmeticProblem(p);
      // 번호 + 문항 본문 / 보기 — 각 줄을 별도 문단
      if (lines.isEmpty) {
        buf.write(_pInTable('$num.', tight: tight));
      } else {
        var stemDone = false;
        for (var li = 0; li < lines.length; li++) {
          final line = lines[li];
          final isOption = _isChoiceLine(line);
          if (li == 0 && !isOption) {
            buf.write(_pInTable('$num. $line', tight: tight));
            stemDone = true;
          } else if (li == 0 && isOption) {
            // 보기만 있는 드문 경우
            buf.write(_pInTable('$num.', tight: tight));
            buf.write(_pInTableChoice(line));
            stemDone = true;
          } else if (isOption) {
            // 본문 다음에 보기가 처음 나오면 한 줄 간격
            if (stemDone && li > 0 && !_isChoiceLine(lines[li - 1])) {
              buf.write(_pInTableSpacer());
            }
            buf.write(_pInTableChoice(line));
          } else {
            // 본문 추가 줄 (소제목·조건 등)
            final prefix = (li == 0) ? '$num. ' : '';
            buf.write(_pInTable('$prefix$line', tight: tight));
            stemDone = true;
          }
        }
      }
      // 도형/그래프: 캡처 PNG 우선, 없으면 문자 스케치
      if (p.geometryExtras != null || p.functionExtras != null) {
        final rId = figureRIds[absIdx];
        if (rId != null) {
          buf.write(_figureImageXml(rId: rId, docPrId: absIdx + 1));
        } else {
          buf.write(_figureBoxXml(p));
        }
      }
      // 풀이 여백 — 단순 연산은 한 줄만, 일반은 밑줄 칸
      if (tight) {
        buf.write(_pInTable('        (          )', tight: true));
      } else {
        buf.write(_pInTable(''));
        buf.write(_pInTable('________________'));
        buf.write(_pInTable(''));
      }
    }
    if (problems.isEmpty) {
      buf.write(_pInTable(''));
    }
    return buf.toString();
  }

  /// 문항 텍스트를 비어 있지 않은 줄 목록으로 (보기·본문 줄바꿈 유지)
  static List<String> _questionLines(String q) {
    return q
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }

  /// 4지선다 보기 줄: "1. …", "2. …" 등 (문항 번호 "12. 문제"와 구분)
  /// 보기 번호는 보통 1~4(드물게 5) 한 자리.
  static final RegExp _choiceLineRe = RegExp(r'^[1-5]\.\s+\S');

  static bool _isChoiceLine(String line) => _choiceLineRe.hasMatch(line.trim());

  /// 앱 캡처 PNG 삽입 (2열 칸 폭에 맞춤)
  ///
  /// 논리 300×188 @ 표시 약 2.35" × 1.47"
  static String _figureImageXml({required String rId, required int docPrId}) {
    // 1 inch = 914400 EMU
    const cx = 2148840; // ~2.35"
    const cy = 1346208; // ~1.47" (300:188)
    final name = 'Figure$docPrId';
    return '''
<w:p>
  <w:pPr><w:spacing w:before="40" w:after="40"/></w:pPr>
  <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="$cx" cy="$cy"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="$docPrId" name="$name"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="0" name="$name.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="$rId"/>
                <a:stretch><a:fillRect/></a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="$cx" cy="$cy"/>
                </a:xfrm>
                <a:prstGeom prst="rect"><a:avLst/></a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
  </w:r>
</w:p>
<w:p><w:pPr><w:spacing w:after="60"/></w:pPr></w:p>''';
  }

  /// 인쇄용 도형 자리 — 캡처 실패 시 문자 스케치 폴백
  static String _figureBoxXml(MathProblem p) {
    final lines = _figureSchematicLines(p);
    final title = _figureTitle(p);
    final buf = StringBuffer();
    // 테두리 있는 1칸 표 = 도형 자리(앱 화면과 같은 역할의 자리 확보)
    buf.writeln('<w:tbl>');
    buf.writeln('<w:tblPr>');
    buf.writeln('<w:tblW w:w="4800" w:type="dxa"/>');
    buf.writeln('''
    <w:tblBorders>
      <w:top w:val="single" w:sz="8" w:space="0" w:color="666666"/>
      <w:left w:val="single" w:sz="8" w:space="0" w:color="666666"/>
      <w:bottom w:val="single" w:sz="8" w:space="0" w:color="666666"/>
      <w:right w:val="single" w:sz="8" w:space="0" w:color="666666"/>
      <w:insideH w:val="nil"/>
      <w:insideV w:val="nil"/>
    </w:tblBorders>''');
    buf.writeln('<w:tblLayout w:type="fixed"/>');
    buf.writeln('</w:tblPr>');
    buf.writeln('<w:tblGrid><w:gridCol w:w="4800"/></w:tblGrid>');
    buf.writeln('<w:tr><w:tc>');
    buf.writeln(
      '<w:tcPr><w:tcW w:w="4800" w:type="dxa"/>'
      '<w:shd w:val="clear" w:color="auto" w:fill="F7F7F7"/>'
      '<w:tcMar>'
      '<w:top w:w="60" w:type="dxa"/><w:left w:w="80" w:type="dxa"/>'
      '<w:bottom w:w="60" w:type="dxa"/><w:right w:w="80" w:type="dxa"/>'
      '</w:tcMar></w:tcPr>',
    );
    buf.write(_pInTableSmall('〔$title · 문자 스케치〕'));
    for (final line in lines) {
      buf.write(_pInTableMono(line));
    }
    buf.writeln('</w:tc></w:tr></w:tbl>');
    buf.write(_pInTable('')); // 표 아래 간격
    return buf.toString();
  }

  static String _figureTitle(MathProblem p) {
    final g = p.geometryExtras;
    if (g != null) {
      return switch (g.kind) {
        GeometryDiagramKind.verticalAngles => '도형 · 맞꼭지각',
        GeometryDiagramKind.linearPairAngles => '도형 · 평각(인접각)',
        GeometryDiagramKind.segmentDistance => '도형 · 선분 길이',
        GeometryDiagramKind.lineSegment => '도형 · 선분·반직선·직선',
        GeometryDiagramKind.numberLineDistance => '도형 · 수직선 거리',
        GeometryDiagramKind.numberLineInternalDivision => '도형 · 수직선 내분점',
        GeometryDiagramKind.parallelAngles => '도형 · 평행선과 각',
        GeometryDiagramKind.pointLinePlane => '도형 · 점·직선·평면',
        GeometryDiagramKind.rectangularPrism => '도형 · 직육면체',
        GeometryDiagramKind.tetrahedron => '도형 · 사면체',
        GeometryDiagramKind.triangleCongruence => '도형 · 삼각형 합동',
        GeometryDiagramKind.circumcenterProof => '도형 · 외심',
        GeometryDiagramKind.incenter => '도형 · 내심',
        GeometryDiagramKind.middleQuadrilateral => '도형 · 사각형',
        GeometryDiagramKind.middleCircleProperty => '도형 · 원',
        GeometryDiagramKind.middleSolid => '도형 · 입체',
        GeometryDiagramKind.rationalLimitGraph => '그래프 · 유리함수 극한',
        GeometryDiagramKind.trigSinGraph => '그래프 · 삼각함수',
        GeometryDiagramKind.generalAngle => '도형 · 일반각·단위원',
        GeometryDiagramKind.coordinateDivision => '도형 · 좌표 내분·외분',
        GeometryDiagramKind.vennDiagram => '도형 · 벤다이어그램',
        _ => '도형·그래프',
      };
    }
    if (p.functionExtras != null) return '그래프 · 함수';
    return '도형·그래프';
  }

  /// 앱 도형 자리에 대응하는 인쇄용 문자 스케치
  static List<String> _figureSchematicLines(MathProblem p) {
    final g = p.geometryExtras;
    if (g == null) {
      return const [
        '  (함수/그래프는 앱 화면 참고)',
        '  y',
        '  │    ╭─╮',
        '  │   ╱   ╲',
        '  └──●────── x',
      ];
    }

    final angles = g.markedAngles;
    final labels = g.labels;

    switch (g.kind) {
      case GeometryDiagramKind.verticalAngles:
        final e1 = angles.isNotEmpty ? angles[0] : 'α';
        final e2 = angles.length > 1 ? angles[1] : 'γ';
        final l = labels.isNotEmpty ? labels[0] : 'l';
        final m = labels.length > 1 ? labels[1] : 'm';
        return [
          '        $l',
          '       ╱  ╲',
          '      ╱    ╲  $m',
          '  $e1 ╳  (맞꼭지)',
          '      ╲    ╱',
          '       ╲  ╱',
          '        $e2',
          '        O',
          '  ※ 표시된 두 각 = 맞꼭지각 (크기 같음)',
        ];

      case GeometryDiagramKind.linearPairAngles:
        final e1 = angles.isNotEmpty ? angles[0] : 'α';
        final e2 = angles.length > 1 ? angles[1] : 'β';
        return [
          '           ╱ m',
          '          ╱',
          '  ──────●──────  l',
          '    $e1  O  $e2',
          '  ※ 인접각 합 = 180° (평각)',
        ];

      case GeometryDiagramKind.segmentDistance:
        if (labels.contains('twoSegments')) {
          final ab = angles.isNotEmpty ? angles[0] : 'AB';
          final cd = angles.length > 1 ? angles[1] : 'CD';
          return [
            '  A●────────●B',
            '      $ab',
            '',
            '  C●────────●D',
            '      $cd',
            '  ※ AB = CD',
          ];
        }
        // collinear / ratio A–B–C
        final ab = angles.isNotEmpty ? angles[0] : 'AB';
        final bc = angles.length > 1 ? angles[1] : 'BC';
        final ac = angles.length > 2 ? 'AC=${angles[2]}' : null;
        final ratio = labels.contains('ratio') && labels.length >= 3
            ? 'AB:BC = ${labels[1]}:${labels[2]}'
            : null;
        return [
          '  A●────●────●C',
          '       B',
          '    $ab    $bc',
          if (ac != null) '  ($ac)',
          if (ratio != null) '  $ratio',
        ];

      case GeometryDiagramKind.lineSegment:
        final mode = labels.isNotEmpty ? labels.first : 'segment';
        return switch (mode) {
          'ray' => ['  A●────●B────────→', '  (반직선 AB)'],
          'line' => ['  ←──────●────●──────→', '         A    B', '  (직선 AB)'],
          _ => ['  A●────────────●B', '  (선분 AB)'],
        };

      case GeometryDiagramKind.numberLineDistance:
        final a = labels.isNotEmpty ? labels[0] : 'a';
        final b = labels.length > 1 ? labels[1] : 'b';
        return [
          '  ───●─────────●───→',
          '     A($a)      B($b)',
          '  AB = |B−A|',
        ];

      case GeometryDiagramKind.numberLineInternalDivision:
        final s = g.markedSides;
        final a = s.isNotEmpty ? s[0] : 'a';
        final b = s.length > 1 ? s[1] : 'b';
        final m = s.length > 2 ? s[2] : 'm';
        final n = s.length > 3 ? s[3] : 'n';
        final p = s.length > 4 ? s[4] : 'P';
        return [
          '  ───●────●────●───→',
          '     A($a) P($p) B($b)',
          '  AP:PB = $m:$n (내분)',
        ];

      case GeometryDiagramKind.parallelAngles:
        final a1 = angles.isNotEmpty ? angles[0] : 'α';
        final a2 = angles.length > 1 ? angles[1] : 'β';
        return [
          '  ════════ l',
          '     ╱ $a1',
          '    ╱ t',
          '  ════════ m',
          '     ╱ $a2',
          '  (평행선과 동위·엇각 등)',
        ];

      case GeometryDiagramKind.pointLinePlane:
        return [
          '      ╱────────╲  α',
          '     ╱    ●P    ╲',
          '    ╱─────l─────╲',
          '  (평면 α 위의 점·직선)',
        ];

      case GeometryDiagramKind.rectangularPrism:
        return [
          '      E─────F',
          '     ╱│    ╱│',
          '    A─────B │',
          '    │ H───│─G',
          '    │╱    │╱',
          '    D─────C',
          '  (직육면체)',
        ];

      case GeometryDiagramKind.tetrahedron:
        return [
          '       A',
          '      ╱|╲',
          '     ╱ | ╲',
          '    B──|──C',
          '     ╲ | ╱',
          '      ╲|╱',
          '       D',
          '  (사면체)',
        ];

      case GeometryDiagramKind.triangleCongruence:
      case GeometryDiagramKind.rightTriangleCongruence:
      case GeometryDiagramKind.isoscelesTriangle:
        return ['      A', '     ╱ ╲', '    ╱   ╲', '   B─────C', '  (삼각형)'];

      case GeometryDiagramKind.coordinateDivision:
        return [
          '  y',
          '  │    ●P',
          '  │   ╱',
          '  │  ●  (내분·중점 등)',
          '  │ ╱',
          '  ●──────── x',
          '  A',
        ];

      case GeometryDiagramKind.rationalLimitGraph:
      case GeometryDiagramKind.trigSinGraph:
        return [
          '  y',
          '  │   ╭──╮',
          '  │  ╱    ╲___',
          '  └──●──────── x',
          '  (그래프: 앱 화면 참고)',
        ];

      default:
        final kindName = g.kind.name;
        final extra = <String>[
          if (labels.isNotEmpty) '  라벨: ${labels.take(4).join(', ')}',
          if (angles.isNotEmpty) '  각·길이: ${angles.take(4).join(', ')}',
        ];
        return [
          '  ┌──────────────┐',
          '  │  ($kindName)  │',
          '  │  도형 자리    │',
          '  └──────────────┘',
          ...extra,
          '  ※ 상세 도형은 앱 화면 참고',
        ];
    }
  }

  static String _pInTableSmall(String text) {
    return '<w:p>'
        '<w:pPr><w:spacing w:after="20" w:line="220" w:lineRule="auto"/></w:pPr>'
        '<w:r><w:rPr><w:sz w:val="16"/><w:color w:val="555555"/><w:b/></w:rPr>'
        '<w:t xml:space="preserve">${_esc(text)}</w:t></w:r></w:p>';
  }

  /// 고정폭 느낌의 문자 도형 줄
  static String _pInTableMono(String text) {
    return '<w:p>'
        '<w:pPr><w:spacing w:after="0" w:line="200" w:lineRule="auto"/></w:pPr>'
        '<w:r><w:rPr><w:sz w:val="15"/><w:rFonts w:ascii="Consolas" w:hAnsi="Consolas" w:eastAsia="Malgun Gothic"/></w:rPr>'
        '<w:t xml:space="preserve">${_esc(text)}</w:t></w:r></w:p>';
  }

  static String _buildHeaderXml({
    required String title,
    required int count,
    bool includeConcept = false,
  }) {
    final head = includeConcept
        ? '모페 학습훈련소 · 연산 · $title ($count문항 · 개념+문항)'
        : '모페 학습훈련소 · 연산 · $title ($count문항)';
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:hdr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:r><w:rPr><w:b/><w:sz w:val="18"/></w:rPr><w:t>${_esc(head)}</w:t></w:r>
  </w:p>
</w:hdr>''';
  }

  /// 개념 한 장: DualPane이면 요점/설명 2열 표, 아니면 전폭 문단.
  static String _conceptPageXml(String raw) {
    final chat = TheoryChatPage.tryParse(raw);
    if (chat != null) {
      return _conceptFullWidthXml(_prepareConceptText(chat.toPlainText()));
    }
    final dual = DualPaneText.tryParse(raw);
    if (dual != null) {
      return _conceptDualPaneTable(
        _prepareConceptText(dual.left),
        _prepareConceptText(dual.right),
      );
    }
    return _conceptFullWidthXml(_prepareConceptText(raw));
  }

  static String _prepareConceptText(String raw) {
    final hadDiagram = TheoryDiagramMarker.pattern.hasMatch(raw);
    final prose = raw.replaceAll(TheoryDiagramMarker.pattern, '').trim();
    if (prose.isEmpty) {
      return hadDiagram ? '그림은 앱에서' : '';
    }
    if (hadDiagram) {
      return '$prose\n\n(그림은 앱에서)';
    }
    return prose;
  }

  static String _conceptFullWidthXml(String text) {
    if (text.isEmpty) return _p('그림은 앱에서');
    final buf = StringBuffer();
    for (final line in text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n')) {
      final t = line.trimRight();
      if (t.trim().isEmpty) {
        buf.writeln(_emptyP());
      } else {
        buf.writeln(_p(t));
      }
    }
    return buf.toString();
  }

  static String _conceptDualPaneTable(String left, String right) {
    final l = left.isEmpty ? '—' : left;
    final r = right.isEmpty ? '—' : right;
    return '''
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="10400" w:type="dxa"/>
    <w:tblBorders>
      <w:top w:val="single" w:sz="4" w:space="0" w:color="AAAAAA"/>
      <w:left w:val="single" w:sz="4" w:space="0" w:color="AAAAAA"/>
      <w:bottom w:val="single" w:sz="4" w:space="0" w:color="AAAAAA"/>
      <w:right w:val="single" w:sz="4" w:space="0" w:color="AAAAAA"/>
      <w:insideH w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
      <w:insideV w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
    </w:tblBorders>
    <w:tblLayout w:type="fixed"/>
  </w:tblPr>
  <w:tblGrid><w:gridCol w:w="3800"/><w:gridCol w:w="6600"/></w:tblGrid>
  <w:tr>
    <w:tc>
      <w:tcPr><w:tcW w:w="3800" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="F3F3F3"/></w:tcPr>
      ${_pBold('요점')}
    </w:tc>
    <w:tc>
      <w:tcPr><w:tcW w:w="6600" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="F3F3F3"/></w:tcPr>
      ${_pBold('설명')}
    </w:tc>
  </w:tr>
  <w:tr>
    <w:tc>
      <w:tcPr><w:tcW w:w="3800" w:type="dxa"/>
        <w:tcMar>
          <w:top w:w="60" w:type="dxa"/><w:left w:w="80" w:type="dxa"/>
          <w:bottom w:w="60" w:type="dxa"/><w:right w:w="80" w:type="dxa"/>
        </w:tcMar>
      </w:tcPr>
      ${_conceptCellXml(l)}
    </w:tc>
    <w:tc>
      <w:tcPr><w:tcW w:w="6600" w:type="dxa"/>
        <w:tcMar>
          <w:top w:w="60" w:type="dxa"/><w:left w:w="80" w:type="dxa"/>
          <w:bottom w:w="60" w:type="dxa"/><w:right w:w="80" w:type="dxa"/>
        </w:tcMar>
      </w:tcPr>
      ${_conceptCellXml(r)}
    </w:tc>
  </w:tr>
</w:tbl>''';
  }

  static String _conceptCellXml(String text) {
    final buf = StringBuffer();
    final lines = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
    var wrote = false;
    for (final line in lines) {
      final t = line.trimRight();
      if (t.trim().isEmpty) {
        buf.writeln(_emptyP());
      } else {
        buf.writeln(_p(t));
      }
      wrote = true;
    }
    if (!wrote) buf.writeln(_p('—'));
    return buf.toString();
  }

  static String _buildFooterXml() {
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr><w:jc w:val="center"/></w:pPr>
    <w:r><w:fldSimple w:instr=" PAGE "/></w:r>
    <w:r><w:t> / </w:t></w:r>
    <w:r><w:fldSimple w:instr=" NUMPAGES "/></w:r>
  </w:p>
</w:ftr>''';
  }

  static String _plainAnswer(MathProblem p) {
    var a = p.answer.trim();
    if (a.startsWith('syn:')) {
      a = a.substring(4).replaceAll(',', ', ');
    }
    return a;
  }

  static String _p(String text) => DocxOmml.paragraph(text);

  static String _pBold(String text) => DocxOmml.paragraph(text, bold: true);

  /// 제목·레벨ID 줄. 기하 선분 변환(E-FM → 윗줄)을 타지 않는다.
  static String _pPlain(String text, {bool bold = false}) {
    final b = bold ? '<w:b/>' : '';
    return '<w:p><w:r><w:rPr>$b</w:rPr>'
        '<w:t xml:space="preserve">${_esc(text)}</w:t></w:r></w:p>';
  }

  /// 해설 제목과 바로 다음 풀이 문단이 단/페이지 경계에서 떨어지지 않게 한다.
  static String _pBoldKeepNext(String text) => DocxOmml.paragraph(
        text,
        bold: true,
        extraPPr: '<w:keepNext/><w:spacing w:before="80" w:after="30"/>',
      );

  static String _emptyP() => '<w:p/>';

  /// 표 안 문단 — 조금 작은 글씨
  /// [tight]: 단순 사칙 고밀도 페이지용 (줄 간격·여백 축소)
  static String _pInTable(String text, {bool tight = false}) {
    if (text.isEmpty) {
      final after = tight ? 12 : 60;
      return '<w:p><w:pPr><w:spacing w:after="$after"/></w:pPr></w:p>';
    }
    final after = tight ? 16 : 40;
    final line = tight ? 200 : 240;
    final sz = tight ? 17 : 18;
    return DocxOmml.paragraph(
      text,
      sz: sz,
      extraPPr:
          '<w:spacing w:after="$after" w:line="$line" w:lineRule="auto"/>',
    );
  }

  /// 보기 줄 — 살짝 들여쓰기 + 본문과 구분
  static String _pInTableChoice(String text) {
    return DocxOmml.paragraph(
      text,
      sz: 18,
      extraPPr: '<w:ind w:left="120"/>'
          '<w:spacing w:before="20" w:after="20" w:line="240" w:lineRule="auto"/>',
    );
  }

  /// 본문 ↔ 보기 사이 짧은 간격
  static String _pInTableSpacer() =>
      '<w:p><w:pPr><w:spacing w:before="40" w:after="20"/></w:pPr></w:p>';

  static String _esc(String s) {
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static List<int> _utf8(String s) => utf8.encode(s);
}
