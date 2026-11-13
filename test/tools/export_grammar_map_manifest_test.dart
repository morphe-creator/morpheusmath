import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

void main() {
  test('앱 문법 맵 기준표를 CSV와 MD로 내보낸다', () {
    final covers = GrammarWorksheetExporter.allTheoryCovers();
    expect(covers.length, 91);

    final rows = <Map<String, Object>>[];
    for (final level in covers) {
      final match = RegExp(r'^(\S+)\s+(.+)$').firstMatch(level.titleKo.trim());
      expect(match, isNotNull, reason: level.id);
      rows.add({
        'familyId': level.familyId,
        'displayNumber': match!.group(1)!,
        'title': match.group(2)!,
        'unitIndex': level.unitIndex,
      });
    }

    final root = Directory.current.path;
    final dir = Directory('$root/docs/english_grammar');
    final csv = StringBuffer('familyId,displayNumber,title,unitIndex\n');
    for (final row in rows) {
      String cell(Object value) => '"${value.toString().replaceAll('"', '""')}"';
      csv.writeln([
        cell(row['familyId']!),
        cell(row['displayNumber']!),
        cell(row['title']!),
        row['unitIndex'],
      ].join(','));
    }
    File('${dir.path}/grammar_app_map_manifest.csv')
        .writeAsStringSync(csv.toString(), encoding: utf8);

    final md = StringBuffer()
      ..writeln('# 영어 문법 앱 맵 기준표')
      ..writeln()
      ..writeln('앱의 `GrammarWorksheetExporter.allTheoryCovers()`를 단일 기준으로 생성했다.')
      ..writeln('레벨 ID는 변경하지 않고 표시 번호와 제목만 원고·카탈로그에 동기화한다.')
      ..writeln()
      ..writeln('| familyId | 표시 번호 | 제목 | unitIndex |')
      ..writeln('|---|---:|---|---:|');
    for (final row in rows) {
      md.writeln(
        '| ${row['familyId']} | ${row['displayNumber']} | ${row['title']} | ${row['unitIndex']} |',
      );
    }
    File('${dir.path}/grammar_app_map_manifest.md')
        .writeAsStringSync(md.toString(), encoding: utf8);
  });
}
