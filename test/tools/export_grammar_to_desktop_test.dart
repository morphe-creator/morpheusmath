import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

/// 현재 앱 트랙으로 문법학습소 Word를 단원 폴더별로 씁니다.
/// 기본 출력: docs/english_grammar/_current_export
/// 덮어쓰기: $env:CONCEPT_EXPORT_DIR = 절대경로
void main() {
  test('문법학습소 현재 개정본 Word를 단원 폴더에 쓴다', () async {
    final override = Platform.environment['CONCEPT_EXPORT_DIR']?.trim();
    final root = Directory(
      (override != null && override.isNotEmpty)
          ? override
          : '${Directory.current.path}${Platform.pathSeparator}docs'
              '${Platform.pathSeparator}english_grammar'
              '${Platform.pathSeparator}_current_export',
    );
    if (!root.existsSync()) {
      root.createSync(recursive: true);
    }

    String cycleFolder(int unit) {
      switch (GrammarWorksheetExporter.cycleOfUnit(unit)) {
        case 3:
          return '심화';
        case 2:
          return '수식어구';
        default:
          return '핵심';
      }
    }

    final lines = <String>[
      '영어문법학습소 · 현재 앱 개정본 Word',
      '',
      '각 단원 폴더에 개념정리 + 연습 + 정답·해설 Word 1개.',
      '핵심 0–31 · 수식어구 32–42 · 심화 43–89',
      '',
    ];

    var count = 0;
    for (final theory in GrammarWorksheetExporter.allTheoryCovers()) {
      final practice = GrammarWorksheetExporter.practiceOfFamily(theory.familyId);
      final cover = theory;

      final folderName = GrammarWorksheetExporter.safeFileStem(cover.titleKo);
      final dir = Directory(
        '${root.path}${Platform.pathSeparator}${cycleFolder(cover.unitIndex)}'
        '${Platform.pathSeparator}$folderName',
      );
      dir.createSync(recursive: true);

      final bytes = GrammarWorksheetExporter.buildDocxBytes(
        cover: cover,
        theoryPages: theoryPagesFor(theory.id),
        practiceItems: practice == null ? const [] : practiceBankFor(practice.id),
      );
      final name = GrammarWorksheetExporter.unitFileName(
        cover: cover,
        includeConcept: true,
        includePractice: true,
      );
      File('${dir.path}${Platform.pathSeparator}$name').writeAsBytesSync(bytes);
      lines.add('${cycleFolder(cover.unitIndex)}\\$folderName\\$name');
      count += 1;
    }

    lines.insert(4, '단원 수: $count');
    lines.insert(5, '');
    File('${root.path}${Platform.pathSeparator}00_목록.txt')
        .writeAsStringSync(lines.join('\n'));

    expect(count, greaterThan(20));
    expect(
      Directory(
        '${root.path}${Platform.pathSeparator}핵심',
      ).existsSync(),
      isTrue,
    );
  }, timeout: const Timeout(Duration(minutes: 8)));
}
