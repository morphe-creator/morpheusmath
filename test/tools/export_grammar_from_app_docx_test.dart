import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

/// 앱 Dart(theoryPagesFor + practiceBankFor)에서 Word를 만드는 시험 스크립트.
/// 이 경로만 학습자료 스타일(표지 띠·머리말·쪽번호·저작권)을 씁니다.
///
/// 기존 applied_manuscripts / 개념정리_수정본은 건드리지 않습니다.
/// 기본 출력: docs/english_grammar/_generated_from_app_20261111
///
/// 실행 (프로젝트 루트):
///   flutter test test/tools/export_grammar_from_app_docx_test.dart
///
/// 다른 단원 (이론 ID, family ID, 또는 제목 접두 31-1 / 85-1):
///   $env:GRAMMAR_EXPORT_IDS = "E-GR-B-15B-T,E-GR-D-57B-T"
///   $env:GRAMMAR_EXPORT_DIR  = "C:\경로\docs\english_grammar\_generated_from_app_20261111"
///   flutter test test/tools/export_grammar_from_app_docx_test.dart
///
/// 정답 위치는 앱 화면과 같은 theoryPagesFor 재배치를 따릅니다.
void main() {
  test('앱 Dart 내용으로 지정 단원 Word·JSON을 새 폴더에 쓴다', () async {
    final idsRaw = Platform.environment['GRAMMAR_EXPORT_IDS']?.trim();
    final keys = (idsRaw == null || idsRaw.isEmpty)
        ? const ['E-GR-B-15B-T', 'E-GR-D-57B-T']
        : idsRaw
            .split(RegExp(r'[,;]+'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();

    final override = Platform.environment['GRAMMAR_EXPORT_DIR']?.trim();
    final out = Directory(
      (override != null && override.isNotEmpty)
          ? override
          : '${Directory.current.path}${Platform.pathSeparator}docs'
              '${Platform.pathSeparator}english_grammar'
              '${Platform.pathSeparator}_generated_from_app_20261111',
    );
    if (!out.existsSync()) {
      out.createSync(recursive: true);
    }

    final written = <String>[];
    for (final key in keys) {
      final cover = _resolveCover(key);
      final practice = GrammarWorksheetExporter.practiceOfFamily(cover.familyId);
      final pages = cover.isTheory
          ? theoryPagesFor(cover.id)
          : const <GrammarTheoryPage>[];
      final items = practice == null
          ? const <GrammarPracticeItem>[]
          : practiceBankFor(practice.id);

      final bytes = GrammarWorksheetExporter.buildDocxBytes(
        cover: cover,
        theoryPages: pages,
        practiceItems: items,
        includeConcept: true,
        includePractice: true,
        includeAnswers: true,
        styled: true,
      );
      final docxName = GrammarWorksheetExporter.unitFileName(
        cover: cover,
        includeConcept: true,
        includePractice: true,
      );
      final docx = File('${out.path}${Platform.pathSeparator}$docxName');
      _writeNewOrAlongside(docx, bytes);
      expect(docx.existsSync() || _alongside(docx).existsSync(), isTrue);
      final liveDocx = docx.existsSync() ? docx : _alongside(docx);
      expect(liveDocx.lengthSync(), greaterThan(1000));

      final payload = _unitJson(
        cover: cover,
        pages: pages,
        practice: items,
      );
      final jsonName =
          '${GrammarWorksheetExporter.safeFileStem(cover.titleKo)}.json';
      final jsonFile = File('${out.path}${Platform.pathSeparator}$jsonName');
      jsonFile.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(payload),
      );
      written.add('${liveDocx.uri.pathSegments.last}  (${cover.id})');
      written.add('${jsonFile.uri.pathSegments.last}');
    }

    final readme = File('${out.path}${Platform.pathSeparator}README.md');
    readme.writeAsStringSync(_readmeText(out.path, written));

    expect(written, isNotEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));
}

GrammarLevel _resolveCover(String raw) {
  final key = raw.trim();
  final byId = GrammarWorksheetExporter.levelById(key);
  if (byId != null) {
    return GrammarWorksheetExporter.theoryOfFamily(byId.familyId) ?? byId;
  }
  final byFamily = GrammarWorksheetExporter.levelById('$key-T');
  if (byFamily != null) return byFamily;

  final covers = GrammarWorksheetExporter.allTheoryCovers();
  final exact = covers
      .where((l) => l.titleKo == key || l.familyId == key)
      .toList();
  if (exact.length == 1) return exact.single;
  final prefixed = covers
      .where((l) => l.titleKo == key || l.titleKo.startsWith('$key '))
      .toList();
  if (prefixed.length == 1) return prefixed.single;
  throw StateError(
    '단원을 찾지 못했습니다: "$key". '
    '이론 레벨 ID(E-GR-B-15B-T), family ID(E-GR-B-15B), 또는 제목 접두(31-1)를 쓰세요.',
  );
}

File _alongside(File file) => File('${file.path}.from_app_20261111');

void _writeNewOrAlongside(File file, List<int> bytes) {
  if (!file.existsSync()) {
    file.writeAsBytesSync(bytes);
    return;
  }
  // 이 시험 폴더의 같은 이름 파일이 이미 있으면 덮어쓰지 않고 옆 파일로 남긴다.
  _alongside(file).writeAsBytesSync(bytes);
}

Map<String, Object?> _unitJson({
  required GrammarLevel cover,
  required List<GrammarTheoryPage> pages,
  required List<GrammarPracticeItem> practice,
}) {
  return {
    'id': cover.id,
    'familyId': cover.familyId,
    'titleKo': cover.titleKo,
    'subtitleKo': cover.subtitleKo,
    'goalKo': cover.goalKo,
    'source':
        'theoryPagesFor + practiceBankFor (앱 표시와 같은 정답 위치 재배치)',
    'pages': [
      for (final page in pages)
        {
          'title': page.title,
          'paragraphs': page.paragraphs,
          'tables': [
            for (final table in page.tables)
              {
                'caption': table.caption,
                'headers': table.headers,
                'rows': table.rows,
                'afterParagraphIndex': table.afterParagraphIndex,
              },
          ],
          'steps': [
            for (final block in page.steps)
              {
                'steps': block.steps,
                'afterParagraphIndex': block.afterParagraphIndex,
              },
          ],
          'miniChecks': [
            for (final q in page.miniChecks)
              {
                'id': q.id,
                'prompt': q.prompt,
                'sentence': q.sentence,
                'options': q.options,
                'correctIndex': q.correctIndex,
                'correctLabel': q.correctLabel,
                'explanation': q.explanation,
                'isOxQuiz': q.isOxQuiz,
              },
          ],
        },
    ],
    'glossary': [
      for (final entry in glossaryFor(cover.id))
        {'term': entry.term, 'definition': entry.definition},
    ],
    'practice': [
      for (final item in practice)
        {
          'id': item.id,
          'kind': item.kind.name,
          'prompt': item.prompt,
          'sentence': item.sentence,
          'koreanGloss': item.koreanGloss,
          'correctWords': item.correctWords,
          'distractors': item.distractors,
          'explanation': item.explanation,
        },
    ],
  };
}

String _readmeText(String outPath, List<String> written) {
  final files = written.map((w) => '- $w').join('\n');
  final escaped = outPath.replaceAll(r'\', r'\\');
  return [
    '# 앱 Dart 내용으로 만든 Word (시험, 2026-11-11)',
    '',
    '이 폴더는 앱의 `GrammarWorksheetExporter.buildDocxBytes`가',
    '`theoryPagesFor`와 `practiceBankFor` 내용을 그대로 넣어 만든 시험 출력입니다.',
    '',
    '- 기존 `docs/english_grammar/applied_manuscripts` 나 다른 Word는 덮어쓰지 않습니다.',
    '- 정답 위치는 앱 화면과 같습니다(객관식 재배치, OX는 고정).',
    '- 단원 조회는 unitIndex가 아니라 레벨/family ID를 씁니다. 31과 31-1, 85와 85-1이 가려지지 않습니다.',
    '',
    '## 실행 방법',
    '',
    '프로젝트 루트에서 (Flutter test만 사용):',
    '',
    '```powershell',
    'flutter test test/tools/export_grammar_from_app_docx_test.dart',
    '```',
    '',
    '기본 대상은 31-1 조동사2(`E-GR-B-15B-T`)와 85-1 화법(`E-GR-D-57B-T`)입니다.',
    '',
    '다른 단원:',
    '',
    '```powershell',
    '\$env:GRAMMAR_EXPORT_IDS = "E-GR-D-57-T,85-1,31-1"',
    '\$env:GRAMMAR_EXPORT_DIR  = "' + escaped + '"',
    'flutter test test/tools/export_grammar_from_app_docx_test.dart',
    '```',
    '',
    '`GRAMMAR_EXPORT_IDS`에는 이론 레벨 ID, family ID, 또는 제목 접두(`31-1`)를 쉼표로 넣을 수 있습니다.',
    '',
    '이미 같은 이름 Word가 있으면 덮어쓰지 않고 `.from_app_20261111` 옆 파일로 저장합니다.',
    '',
    '## 이번 실행에서 만든 파일',
    '',
    files,
    '',
  ].join('\n');
}

