import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/services/english_docx_builder.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_manuscripts.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english_grammar/services/docx_copyright_footer.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:path_provider/path_provider.dart';

/// 문법학습소 교실용 Word (.docx) 내보내기.
///
/// 시험 2단 배치가 아니라 개념 + 쓰기 연습 + 뒤쪽 정답·해설.
class GrammarWorksheetExporter {
  GrammarWorksheetExporter._();

  static const footerText = DocxCopyrightFooter.line;

  /// 새 생성기(학습자료 스타일) 머리말·꼬리말·저작권. 기존 footerText는 그대로 둡니다.
  static const learningHeaderText =
      '모페스쿨 문법학습소 · 모페스쿨에서 작성한 학습 자료';
  static String get learningFooterText => MorpheClosingNotice.copyrightLine();
  static String learningCopyrightBlock({String? unitTitle}) =>
      MorpheClosingNotice.englishGrammar(unitTitle: unitTitle).blockText;

  static const highlightPattern = r'<<([^>]+)>>';

  static GrammarLevel? levelById(String id) {
    for (final level in grammarBasicUnit1Levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static GrammarLevel? theoryOfUnit(int unitIndex) {
    for (final level in grammarBasicUnit1Levels) {
      if (level.unitIndex == unitIndex && level.isTheory) return level;
    }
    return null;
  }

  static GrammarLevel? practiceOfUnit(int unitIndex) {
    for (final level in grammarBasicUnit1Levels) {
      if (level.unitIndex == unitIndex && level.isPractice) return level;
    }
    return null;
  }

  static GrammarLevel? theoryOfFamily(String familyId) =>
      levelById('$familyId-T');

  static GrammarLevel? practiceOfFamily(String familyId) =>
      levelById('$familyId-P');

  static List<GrammarLevel> allTheoryCovers() => grammarBasicUnit1Levels
      .where((level) => level.isTheory)
      .toList(growable: false);

  static List<GrammarLevel> theoryCoversForCycle(int cycle) => allTheoryCovers()
      .where((level) => cycleOfUnit(level.unitIndex) == cycle)
      .toList(growable: false);

  /// 핵심 0–31 · 수식어구 32–42 · 심화 43–89
  static int cycleOfUnit(int unitIndex) {
    if (unitIndex >= 43) return 3;
    if (unitIndex >= 32) return 2;
    return 1;
  }

  static List<int> unitIndexesForCycle(int cycle) {
    final seen = <int>{};
    final out = <int>[];
    for (final level in grammarBasicUnit1Levels) {
      if (cycleOfUnit(level.unitIndex) != cycle) continue;
      if (seen.add(level.unitIndex)) out.add(level.unitIndex);
    }
    return out;
  }

  static List<int> allUnitIndexes() {
    final seen = <int>{};
    final out = <int>[];
    for (final level in grammarBasicUnit1Levels) {
      if (seen.add(level.unitIndex)) out.add(level.unitIndex);
    }
    return out;
  }

  static String safeFileStem(String raw) {
    return raw
        .replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  /// 앱·스크립트 공통: 바이트만 만든다 (path_provider 불필요).
  static List<int> buildDocxBytes({
    required GrammarLevel cover,
    List<GrammarTheoryPage> theoryPages = const [],
    List<GrammarPracticeItem> practiceItems = const [],
    bool includeConcept = true,
    bool includePractice = true,
    bool includeAnswers = true,
    String? packTitle,
    String? miniCheckWriteHint,
    bool styled = false,
  }) {
    if (styled) {
      return _buildStyledDocxBytes(
        cover: cover,
        theoryPages: theoryPages,
        practiceItems: practiceItems,
        includeConcept: includeConcept,
        includePractice: includePractice,
        includeAnswers: includeAnswers,
        packTitle: packTitle,
        miniCheckWriteHint: miniCheckWriteHint,
      );
    }
    final doc = EnglishDocxBuilder(
      title: packTitle ?? cover.titleKo,
      footer: footerText,
    );

    final title = packTitle ?? cover.titleKo;
    doc.heading1(title);
    if (cover.subtitleKo.trim().isNotEmpty) {
      doc.paragraph(cover.subtitleKo, bold: true, size: 22);
    }
    if (cover.goalKo.trim().isNotEmpty) {
      doc.heading3('학습 목표');
      doc.paragraph(cover.goalKo);
    }
    doc.blank();

    final practiceOnly = !includeConcept && includePractice;
    if (practiceOnly) {
      // 영작 연습지만 양단(종이 절약). 개념 Word는 1단 유지.
      doc.beginTwoColumnBody();
    }

    final miniCollected = <({String pageTitle, GrammarMcProblem q})>[];

    if (includeConcept && theoryPages.isNotEmpty) {
      doc.heading1('개념정리');
      for (final page in balanceGrammarTheoryPagesForDisplay(theoryPages)) {
        doc.heading2(page.title);
        for (var i = 0; i < page.paragraphs.length; i++) {
          _writeTheoryParagraph(doc, page.paragraphs[i]);
          final why = page.whyForParagraph(i);
          if (why != null) {
            doc.boxedAside('Why?  ${why.title}', why.body);
          }
          for (final table in page.tablesAfter(i)) {
            _writeTheoryTable(doc, table);
          }
          for (final block in page.stepsAfter(i)) {
            doc.paragraph('판단 순서: ${block.steps.join(' → ')}');
          }
        }
        for (final table in page.trailingTables) {
          _writeTheoryTable(doc, table);
        }
        for (final block in page.trailingSteps) {
          doc.paragraph('판단 순서: ${block.steps.join(' → ')}');
        }
        for (final q in page.miniChecks) {
          miniCollected.add((pageTitle: page.title, q: q));
        }
      }
    }

    final glossary = glossaryFor(cover.id);
    if (includeConcept && glossary.isNotEmpty) {
      doc.heading1('용어정리');
      for (final entry in glossary) {
        doc.paragraph(entry.term, bold: true);
        doc.paragraph(entry.definition);
      }
    }

    if (includeConcept && miniCollected.isNotEmpty) {
      doc.heading1('개념확인');
      doc.paragraph('개념을 읽고 한 줄로 확인해 보세요. 정답은 뒤쪽 「정답·해설」에 있습니다.');
      for (var i = 0; i < miniCollected.length; i++) {
        final item = miniCollected[i];
        final q = item.q;
        doc.heading3('${i + 1}. ${item.pageTitle}');
        doc.paragraph(q.prompt);
        if (q.sentence.trim().isNotEmpty) {
          doc.paragraph(q.sentence, bold: true);
        }
        if (q.isOxQuiz) {
          doc.paragraph('①  O    ②  X');
          doc.paragraph('알맞은 번호를 고르세요.');
        } else {
          for (var oi = 0; oi < q.options.length; oi++) {
            final mark = oi < GrammarMcProblem.optionLabels.length
                ? GrammarMcProblem.optionLabels[oi]
                : '${oi + 1}';
            doc.paragraph('$mark  ${q.options[oi]}');
          }
          doc.paragraph(miniCheckWriteHint ?? '알맞은 번호를 고르세요.');
        }
        doc.writeLines(count: 1);
      }
    }

    if (includePractice && practiceItems.isNotEmpty) {
      doc.heading1('영작 연습');
      doc.paragraph(
        '앱 연습 문제의 풀이·뜻을 바탕으로 영어 문장을 직접 쓰세요. '
        '양단(2열) 배치 · 정답·해설은 뒤쪽. (출처: ${DocxCopyrightFooter.line})',
      );
      for (var i = 0; i < practiceItems.length; i++) {
        _writePracticePrompt(doc, i + 1, practiceItems[i]);
      }
    }

    if (includeAnswers) {
      doc.pageBreak();
      doc.heading1('정답 · 해설');
      if (miniCollected.isNotEmpty) {
        doc.heading2('개념확인');
        for (var i = 0; i < miniCollected.length; i++) {
          final q = miniCollected[i].q;
          doc.heading3('${i + 1}. ${miniCollected[i].pageTitle}');
          if (q.isOxQuiz) {
            doc.paragraph('정답: ${q.correctLabel}');
          } else {
            doc.paragraph('정답: ${q.options[q.correctIndex]}');
          }
          final explain = q.explanation.trim();
          if (explain.isNotEmpty) {
            doc.paragraph(expandBeginnerWhy(explain));
          }
        }
      }
      if (includePractice && practiceItems.isNotEmpty) {
        doc.heading2('연습');
        for (var i = 0; i < practiceItems.length; i++) {
          _writePracticeAnswer(doc, i + 1, practiceItems[i]);
        }
      }
    }

    doc.writeClosingNotice(
      MorpheClosingNotice.englishGrammar(unitTitle: title),
    );
    return doc.toBytes();
  }

  static ({String badge, String heading}) _splitCoverTitle(String titleKo) {
    final match = RegExp(r'^(\d+[A-Za-z]?(?:-\d+[A-Za-z]?)?)\s+(.+)$')
        .firstMatch(titleKo.trim());
    if (match != null) {
      return (badge: match.group(1)!, heading: match.group(2)!);
    }
    return (badge: '', heading: titleKo);
  }

  /// 새 생성기 전용 학습자료 스타일. [buildDocxBytes]의 기본(styled: false)은 기존과 같습니다.
  static List<int> _buildStyledDocxBytes({
    required GrammarLevel cover,
    List<GrammarTheoryPage> theoryPages = const [],
    List<GrammarPracticeItem> practiceItems = const [],
    bool includeConcept = true,
    bool includePractice = true,
    bool includeAnswers = true,
    String? packTitle,
    String? miniCheckWriteHint,
  }) {
    final doc = EnglishDocxBuilder(
      title: packTitle ?? cover.titleKo,
      footer: learningFooterText,
      header: learningHeaderText,
      footerShowPageNumber: true,
      omitBodyFooterCredit: true,
    );

    final title = packTitle ?? cover.titleKo;
    final parts = _splitCoverTitle(title);
    doc.coverBand(
      badge: parts.badge.isEmpty ? '문법' : parts.badge,
      title: parts.heading,
      subtitle: cover.subtitleKo.trim(),
    );
    if (cover.goalKo.trim().isNotEmpty) {
      doc.accentHeading3('학습 목표');
      doc.paragraph(cover.goalKo);
    }
    doc.blank();

    final practiceOnly = !includeConcept && includePractice;
    if (practiceOnly) {
      doc.beginTwoColumnBody();
    }

    final miniCollected = <({String pageTitle, GrammarMcProblem q})>[];

    if (includeConcept && theoryPages.isNotEmpty) {
      doc.accentHeading1('개념정리');
      for (final page in balanceGrammarTheoryPagesForDisplay(theoryPages)) {
        doc.accentHeading2(page.title);
        for (var i = 0; i < page.paragraphs.length; i++) {
          _writeStyledTheoryParagraph(doc, page.paragraphs[i]);
          final why = page.whyForParagraph(i);
          if (why != null) {
            doc.boxedAside('Why?  ${why.title}', why.body);
          }
          for (final table in page.tablesAfter(i)) {
            _writeTheoryTable(doc, table);
          }
          for (final block in page.stepsAfter(i)) {
            doc.paragraph('판단 순서: ${block.steps.join(' → ')}');
          }
        }
        for (final table in page.trailingTables) {
          _writeTheoryTable(doc, table);
        }
        for (final block in page.trailingSteps) {
          doc.paragraph('판단 순서: ${block.steps.join(' → ')}');
        }
        for (final q in page.miniChecks) {
          miniCollected.add((pageTitle: page.title, q: q));
        }
      }
    }

    final glossary = glossaryFor(cover.id);
    if (includeConcept && glossary.isNotEmpty) {
      doc.accentHeading1('용어정리');
      for (final entry in glossary) {
        doc.paragraph(entry.term, bold: true);
        doc.paragraph(entry.definition);
      }
    }

    if (includeConcept && miniCollected.isNotEmpty) {
      doc.accentHeading1('개념확인');
      doc.paragraph('개념을 읽고 한 줄로 확인해 보세요. 정답은 뒤쪽 「정답·해설」에 있습니다.');
      for (var i = 0; i < miniCollected.length; i++) {
        final item = miniCollected[i];
        final q = item.q;
        doc.accentHeading3('${i + 1}. ${item.pageTitle}');
        doc.paragraph(q.prompt);
        if (q.sentence.trim().isNotEmpty) {
          doc.paragraph(q.sentence, bold: true);
        }
        if (q.isOxQuiz) {
          doc.paragraph('①  O    ②  X');
          doc.paragraph('알맞은 번호를 고르세요.');
        } else {
          for (var oi = 0; oi < q.options.length; oi++) {
            final mark = oi < GrammarMcProblem.optionLabels.length
                ? GrammarMcProblem.optionLabels[oi]
                : '${oi + 1}';
            doc.paragraph('$mark  ${q.options[oi]}');
          }
          doc.paragraph(miniCheckWriteHint ?? '알맞은 번호를 고르세요.');
        }
        doc.writeLines(count: 1);
      }
    }

    if (includePractice && practiceItems.isNotEmpty) {
      doc.accentHeading1('영작 연습');
      doc.paragraph(
        '앱 연습 문제의 풀이·뜻을 바탕으로 영어 문장을 직접 쓰세요. 정답·해설은 뒤쪽에 있습니다.',
      );
      for (var i = 0; i < practiceItems.length; i++) {
        _writePracticePrompt(doc, i + 1, practiceItems[i]);
      }
    }

    if (includeAnswers) {
      doc.pageBreak();
      doc.accentHeading1('정답 · 해설');
      if (miniCollected.isNotEmpty) {
        doc.accentHeading2('개념확인');
        doc.beginAnswerTable();
        for (var i = 0; i < miniCollected.length; i++) {
          final q = miniCollected[i].q;
          final answer = q.isOxQuiz
              ? q.correctLabel
              : q.options[q.correctIndex];
          final explain = q.explanation.trim();
          doc.answerTableRow(
            '${i + 1}',
            answer,
            explain.isEmpty ? '' : expandBeginnerWhy(explain),
            alt: i.isOdd,
          );
        }
        doc.endAnswerTable();
      }
      if (includePractice && practiceItems.isNotEmpty) {
        doc.accentHeading2('연습');
        doc.beginAnswerTable();
        for (var i = 0; i < practiceItems.length; i++) {
          final item = practiceItems[i];
          final answer = item.isBuild
              ? item.acceptedAnswersLabel().replaceAll('\n', ' / ')
              : (item.options.isNotEmpty &&
                      item.correctIndex >= 0 &&
                      item.correctIndex < item.options.length
                  ? item.options[item.correctIndex]
                  : item.acceptedAnswersLabel().replaceAll('\n', ' / '));
          final explain = item.explanation.trim();
          doc.answerTableRow(
            '${i + 1}',
            answer,
            explain.isEmpty ? '' : expandBeginnerWhy(explain),
            alt: i.isOdd,
          );
        }
        doc.endAnswerTable();
      }
    }

    doc.blank();
    doc.writeClosingNotice(
      MorpheClosingNotice.englishGrammar(unitTitle: title),
    );
    return doc.toBytes();
  }

  static void _writeStyledTheoryParagraph(EnglishDocxBuilder doc, String raw) {
    final dual = DualPaneText.tryParse(raw);
    if (dual != null) {
      doc.twoColumn(left: dual.left, right: dual.right);
      return;
    }
    for (final line in raw.split('\n')) {
      if (line.trim().isEmpty) {
        doc.blank();
        continue;
      }
      if (line.trim().startsWith('한 줄 정리')) {
        doc.keyPointBox(line);
        continue;
      }
      doc.paragraphRuns(_highlightRuns(line));
    }
  }


  static void _writeTheoryTable(
    EnglishDocxBuilder doc,
    GrammarTheoryTable table,
  ) {
    final lines = <String>[];
    if (table.caption.isNotEmpty) lines.add(table.caption);
    if (table.headers.isNotEmpty) lines.add(table.headers.join('  ·  '));
    for (final row in table.rows) {
      lines.add(row.join('  ·  '));
    }
    doc.boxedAside('비교', lines.join('\n'));
  }

  static void _writeTheoryParagraph(EnglishDocxBuilder doc, String raw) {
    final dual = DualPaneText.tryParse(raw);
    if (dual != null) {
      doc.twoColumn(left: dual.left, right: dual.right);
      return;
    }
    for (final line in raw.split('\n')) {
      if (line.trim().isEmpty) {
        doc.blank();
        continue;
      }
      doc.paragraphRuns(_highlightRuns(line));
    }
  }

  static List<DocxTextRun> _highlightRuns(String text) {
    final re = RegExp(highlightPattern);
    final runs = <DocxTextRun>[];
    var last = 0;
    for (final match in re.allMatches(text)) {
      if (match.start > last) {
        runs.add(DocxTextRun(text.substring(last, match.start)));
      }
      final inner = match.group(1) ?? '';
      if (inner.isNotEmpty) {
        runs.add(DocxTextRun(inner, bold: true, underline: true));
      }
      last = match.end;
    }
    if (last < text.length) {
      runs.add(DocxTextRun(text.substring(last)));
    }
    if (runs.isEmpty) {
      runs.add(DocxTextRun(text));
    }
    return runs;
  }

  static void _writePracticePrompt(
    EnglishDocxBuilder doc,
    int number,
    GrammarPracticeItem item,
  ) {
    final kind = item.isBuild ? item.typeLabel : '쓰기';
    doc.heading3('$number. [$kind]');
    if (item.prompt.trim().isNotEmpty) {
      doc.paragraph(item.prompt);
    }
    if (item.hasKoreanGloss) {
      doc.paragraph('한글 뜻: ${item.koreanGloss.trim()}', bold: true);
    }
    if (item.sentence.trim().isNotEmpty) {
      doc.paragraph(item.sentence);
    }
    if (item.kind == GrammarPracticeKind.complete &&
        item.correctWords.isNotEmpty) {
      doc.paragraph('빈칸을 채워 문장을 완성하세요.');
    } else if (item.kind == GrammarPracticeKind.interpret) {
      doc.paragraph('문장이 가리키는 뜻을 한 줄로 쓰세요.');
    } else {
      doc.paragraph('영어 문장을 쓰세요.');
    }
    doc.writeLines(count: 1);
  }

  static void _writePracticeAnswer(
    EnglishDocxBuilder doc,
    int number,
    GrammarPracticeItem item,
  ) {
    doc.heading3('$number.');
    if (item.isBuild) {
      doc.paragraph(
        '정답: ${item.acceptedAnswersLabel().replaceAll('\n', ' / ')}',
        bold: true,
      );
    } else if (item.options.isNotEmpty &&
        item.correctIndex >= 0 &&
        item.correctIndex < item.options.length) {
      doc.paragraph('정답: ${item.options[item.correctIndex]}', bold: true);
    }
    final explain = item.explanation.trim();
    if (explain.isNotEmpty) {
      doc.paragraph(expandBeginnerWhy(explain));
    }
  }

  static ({
    GrammarLevel cover,
    List<GrammarTheoryPage> theory,
    List<GrammarPracticeItem> practice,
  })
  resolveUnit(String levelId) {
    final tapped = levelById(levelId) ?? grammarBasicUnit1Levels.first;
    final family = tapped.familyId;
    final theoryLevel = theoryOfFamily(family);
    final practiceLevel = practiceOfFamily(family);
    final cover = theoryLevel ?? practiceLevel ?? tapped;
    final theory = theoryLevel == null
        ? const <GrammarTheoryPage>[]
        : theoryPagesFor(theoryLevel.id);
    final practice = practiceLevel == null
        ? const <GrammarPracticeItem>[]
        : practiceBankFor(practiceLevel.id);
    return (cover: cover, theory: theory, practice: practice);
  }

  static String unitFileName({
    required GrammarLevel cover,
    required bool includeConcept,
    required bool includePractice,
  }) {
    final stem = safeFileStem(cover.titleKo);
    if (includeConcept && includePractice) {
      return '문법학습소_${stem}_개념+연습.docx';
    }
    if (includeConcept) return '문법학습소_${stem}_개념정리.docx';
    return '문법학습소_${stem}_영작연습.docx';
  }

  static String appliedManuscriptFileName(GrammarLevel cover) =>
      '${safeFileStem(cover.titleKo)}.docx';

  static Future<Uint8List> _loadAssetBytes(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return data.buffer.asUint8List();
    } catch (e) {
      throw StateError(
        '개념정리 Word 원고를 앱에서 찾지 못했습니다 ($assetPath). '
        'pubspec.yaml assets 에 docs/english_grammar/applied_manuscripts/ 가 있는지 확인하세요. ($e)',
      );
    }
  }

  static Future<Directory> _saveDir({
    required bool saveToDevice,
    Directory? outputDirectory,
  }) async {
    if (outputDirectory != null) return outputDirectory;
    if (saveToDevice) {
      return MathWorksheetExporter.preferredSaveDirectory();
    }
    return getApplicationDocumentsDirectory();
  }

  static Future<File> exportUnit({
    required String levelId,
    bool includeConcept = true,
    bool includePractice = true,
    bool includeAnswers = true,
    bool saveToDevice = true,
    Directory? outputDirectory,
    String? fileName,
    bool useAppliedManuscript = true,
  }) async {
    final resolved = resolveUnit(levelId);
    final dir = await _saveDir(
      saveToDevice: saveToDevice,
      outputDirectory: outputDirectory,
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    List<int> bytes;
    var name = fileName;
    final assetPath = useAppliedManuscript
        ? grammarManuscriptAssetPath(resolved.cover.id)
        : null;
    if (assetPath != null) {
      bytes = DocxCopyrightFooter.stamp(await _loadAssetBytes(assetPath));
      name ??= appliedManuscriptFileName(resolved.cover);
    } else {
      bytes = buildDocxBytes(
        cover: resolved.cover,
        theoryPages: resolved.theory,
        practiceItems: resolved.practice,
        includeConcept: includeConcept,
        includePractice: includePractice,
        includeAnswers: includeAnswers,
        packTitle: (!includeConcept && includePractice)
            ? '${resolved.cover.titleKo} · 영작 연습'
            : null,
      );
      name ??= unitFileName(
        cover: resolved.cover,
        includeConcept: includeConcept,
        includePractice: includePractice,
      );
    }
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(bytes);
    return file;
  }

  static List<int> buildCycleDocxBytes({
    required int cycle,
    bool includeConcept = true,
    bool includePractice = true,
    bool includeAnswers = true,
  }) {
    final covers = theoryCoversForCycle(cycle);
    if (covers.isEmpty) {
      throw ArgumentError('구간 $cycle 에 단원이 없습니다.');
    }
    final names = const {1: '핵심', 2: '수식어구', 3: '심화'};
    final first = covers.first;
    final cover = GrammarLevel(
      id: 'E-GR-CYCLE-$cycle',
      unitIndex: first.unitIndex,
      kind: GrammarNodeKind.theory,
      titleKo: '${names[cycle] ?? '구간 $cycle'} 묶음',
      subtitleKo: cycle == 1
          ? '문장의 핵심 — 주어·동사·형식·시제·수동·조동사'
          : cycle == 2
          ? '수식어구 — 분사·동명사·to부정사'
          : '심화 — 사역·지각·접속사·관계대명사',
      goalKo: '${names[cycle] ?? '구간'} 단원의 개념과 작문 연습을 한 권으로 읽습니다.',
    );

    final doc = EnglishDocxBuilder(title: cover.titleKo, footer: footerText);
    doc.heading1(cover.titleKo);
    doc.paragraph(cover.subtitleKo, bold: true, size: 22);
    doc.paragraph(cover.goalKo);
    doc.paragraph('문법학습소 · 각 단원은 개념 → 개념확인 → 작문 → (뒤쪽) 정답 순입니다.');
    doc.blank();

    for (final theoryLevel in covers) {
      final practiceLevel = practiceOfFamily(theoryLevel.familyId);
      final unitCover = theoryLevel;
      final theory = theoryPagesFor(theoryLevel.id);
      final practice = practiceLevel == null
          ? const <GrammarPracticeItem>[]
          : practiceBankFor(practiceLevel.id);

      doc.pageBreak();
      _appendUnitInto(
        doc,
        unitCover,
        theory,
        practice,
        includeConcept: includeConcept,
        includePractice: includePractice,
        includeAnswers: includeAnswers,
      );
    }
    doc.writeClosingNotice(
      MorpheClosingNotice.englishGrammar(unitTitle: cover.titleKo),
    );
    return doc.toBytes();
  }

  static void _appendUnitInto(
    EnglishDocxBuilder doc,
    GrammarLevel cover,
    List<GrammarTheoryPage> theoryPages,
    List<GrammarPracticeItem> practiceItems, {
    required bool includeConcept,
    required bool includePractice,
    required bool includeAnswers,
  }) {
    doc.heading1(cover.titleKo);
    if (cover.subtitleKo.trim().isNotEmpty) {
      doc.paragraph(cover.subtitleKo, bold: true);
    }
    if (cover.goalKo.trim().isNotEmpty) {
      doc.paragraph('목표: ${cover.goalKo}');
    }

    final miniCollected = <({String pageTitle, GrammarMcProblem q})>[];

    if (includeConcept && theoryPages.isNotEmpty) {
      doc.heading2('개념정리');
      for (final page in balanceGrammarTheoryPagesForDisplay(theoryPages)) {
        doc.heading3(page.title);
        for (var i = 0; i < page.paragraphs.length; i++) {
          _writeTheoryParagraph(doc, page.paragraphs[i]);
          final why = page.whyForParagraph(i);
          if (why != null) {
            doc.boxedAside('Why?  ${why.title}', why.body);
          }
          for (final table in page.tablesAfter(i)) {
            _writeTheoryTable(doc, table);
          }
          for (final block in page.stepsAfter(i)) {
            doc.paragraph('판단 순서: ${block.steps.join(' → ')}');
          }
        }
        for (final table in page.trailingTables) {
          _writeTheoryTable(doc, table);
        }
        for (final block in page.trailingSteps) {
          doc.paragraph('판단 순서: ${block.steps.join(' → ')}');
        }
        for (final q in page.miniChecks) {
          miniCollected.add((pageTitle: page.title, q: q));
        }
      }
    }

    if (includeConcept && miniCollected.isNotEmpty) {
      doc.heading2('개념확인');
      for (var i = 0; i < miniCollected.length; i++) {
        final q = miniCollected[i].q;
        doc.paragraph('${i + 1}. ${q.prompt}');
        if (q.sentence.trim().isNotEmpty) {
          doc.paragraph(q.sentence, bold: true);
        }
        if (q.isOxQuiz) {
          doc.paragraph('①  O    ②  X');
        } else {
          for (var oi = 0; oi < q.options.length; oi++) {
            final mark = oi < GrammarMcProblem.optionLabels.length
                ? GrammarMcProblem.optionLabels[oi]
                : '${oi + 1}';
            doc.paragraph('$mark  ${q.options[oi]}');
          }
        }
        doc.writeLines(count: 1);
      }
    }

    if (includePractice && practiceItems.isNotEmpty) {
      doc.heading2('연습 (작문)');
      for (var i = 0; i < practiceItems.length; i++) {
        _writePracticePrompt(doc, i + 1, practiceItems[i]);
      }
    }

    if (includeAnswers) {
      doc.heading2('정답 · 해설');
      if (miniCollected.isNotEmpty) {
        doc.heading3('개념확인');
        for (var i = 0; i < miniCollected.length; i++) {
          final q = miniCollected[i].q;
          final answer = q.isOxQuiz
              ? q.correctLabel
              : q.options[q.correctIndex];
          doc.paragraph('${i + 1}. $answer');
          if (q.explanation.trim().isNotEmpty) {
            doc.paragraph(expandBeginnerWhy(q.explanation.trim()));
          }
        }
      }
      if (includePractice && practiceItems.isNotEmpty) {
        doc.heading3('연습');
        for (var i = 0; i < practiceItems.length; i++) {
          _writePracticeAnswer(doc, i + 1, practiceItems[i]);
        }
      }
    }
  }

  static Future<({List<int> bytes, String name})> _unitDocx({
    required GrammarLevel cover,
    bool includeConcept = true,
    bool includePractice = true,
    bool includeAnswers = true,
    bool useAppliedManuscript = true,
  }) async {
    final assetPath = useAppliedManuscript
        ? grammarManuscriptAssetPath(cover.id)
        : null;
    if (assetPath != null) {
      return (
        bytes: DocxCopyrightFooter.stamp(await _loadAssetBytes(assetPath)),
        name: appliedManuscriptFileName(cover),
      );
    }
    final practiceLevel = practiceOfFamily(cover.familyId);
    return (
      bytes: buildDocxBytes(
        cover: cover,
        theoryPages: theoryPagesFor(cover.id),
        practiceItems: practiceLevel == null
            ? const []
            : practiceBankFor(practiceLevel.id),
        includeConcept: includeConcept,
        includePractice: includePractice,
        includeAnswers: includeAnswers,
      ),
      name: unitFileName(
        cover: cover,
        includeConcept: includeConcept,
        includePractice: includePractice,
      ),
    );
  }

  static Future<File> exportCycle({
    required int cycle,
    bool includeConcept = true,
    bool includePractice = true,
    bool includeAnswers = true,
    bool saveToDevice = true,
    Directory? outputDirectory,
    bool asZip = true,
    bool useAppliedManuscript = true,
  }) async {
    if (cycle < 1 || cycle > 3) {
      throw ArgumentError('cycle must be 1, 2, or 3');
    }
    final dir = await _saveDir(
      saveToDevice: saveToDevice,
      outputDirectory: outputDirectory,
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final cycleLabel = const {1: '핵심', 2: '수식어구', 3: '심화'}[cycle] ?? '구간$cycle';
    final packLabel = useAppliedManuscript ? '반영원고' : '개념+연습';

    if (!asZip) {
      final bytes = buildCycleDocxBytes(
        cycle: cycle,
        includeConcept: includeConcept,
        includePractice: includePractice,
        includeAnswers: includeAnswers,
      );
      final file = File(
        '${dir.path}${Platform.pathSeparator}문법학습소_${cycleLabel}_$packLabel.docx',
      );
      await file.writeAsBytes(bytes);
      return file;
    }

    final archive = Archive();
    for (final theoryLevel in theoryCoversForCycle(cycle)) {
      final pack = await _unitDocx(
        cover: theoryLevel,
        includeConcept: includeConcept,
        includePractice: includePractice,
        includeAnswers: includeAnswers,
        useAppliedManuscript: useAppliedManuscript,
      );
      archive.addFile(ArchiveFile(pack.name, pack.bytes.length, pack.bytes));
    }
    final zipBytes = ZipEncoder().encode(archive)!;
    final file = File(
      '${dir.path}${Platform.pathSeparator}문법학습소_${cycleLabel}_$packLabel.zip',
    );
    await file.writeAsBytes(zipBytes);
    return file;
  }

  /// 전 단원 zip (docs 폴더 생성용).
  static Future<File> exportAllUnitsZip({
    required Directory outputDirectory,
    String fileName = '문법학습소_전과정_개념+연습.zip',
  }) async {
    if (!await outputDirectory.exists()) {
      await outputDirectory.create(recursive: true);
    }
    final archive = Archive();
    for (final theoryLevel in allTheoryCovers()) {
      final practiceLevel = practiceOfFamily(theoryLevel.familyId);
      final cover = theoryLevel;
      final bytes = buildDocxBytes(
        cover: cover,
        theoryPages: theoryPagesFor(theoryLevel.id),
        practiceItems: practiceLevel == null
            ? const []
            : practiceBankFor(practiceLevel.id),
      );
      archive.addFile(
        ArchiveFile(
          unitFileName(
            cover: cover,
            includeConcept: true,
            includePractice: true,
          ),
          bytes.length,
          bytes,
        ),
      );
    }
    final zipBytes = ZipEncoder().encode(archive)!;
    final file = File(
      '${outputDirectory.path}${Platform.pathSeparator}$fileName',
    );
    await file.writeAsBytes(zipBytes);
    return file;
  }
}
