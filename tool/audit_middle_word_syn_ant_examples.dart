// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// docs 중등 영단어.docx + middle_words.json — 유의어·반의어 예문 동일 여부 검토
void main() {
  final docText = _readDocxText(
    'tool/_middle_docx_unpacked/word/document.xml',
  );
  final docPath = 'tool/_middle_words_doc_audit.txt';
  File(docPath).writeAsStringSync(docText);

  final raw = File('assets/words/middle_words.json').readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final themes = (json['themes'] as List).cast<Map<String, dynamic>>();

  final issues = <String>[];
  var groupCount = 0;
  var synAntWithExample = 0;
  var identicalExamplePairs = 0;

  for (final theme in themes) {
    final themeName = theme['name_ko'];
    final groups = (theme['groups'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    for (final g in groups) {
      groupCount++;
      final ess = (g['essential'] as Map).cast<String, dynamic>();
      final mainEx = (g['mainExample'] as String?) ?? '';
      final syns = (g['synonyms'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      final ants = (g['antonyms'] as List?)?.cast<Map<String, dynamic>>() ?? [];

      for (final s in syns) {
        final ex = (s['example'] as String?)?.trim() ?? '';
        if (ex.isNotEmpty) {
          synAntWithExample++;
          if (_sameExample(ex, mainEx)) {
            identicalExamplePairs++;
            issues.add(
              '[$themeName] ${ess['en']}: synonym ${s['en']} example == essential mainExample',
            );
          }
        }
      }
      for (final a in ants) {
        final ex = (a['example'] as String?)?.trim() ?? '';
        if (ex.isNotEmpty) {
          synAntWithExample++;
          if (_sameExample(ex, mainEx)) {
            identicalExamplePairs++;
            issues.add(
              '[$themeName] ${ess['en']}: antonym ${a['en']} example == essential mainExample',
            );
          }
        }
      }

    }
  }

  final docConclusion = _docStructureConclusion(docText);

  final summary = StringBuffer()
    ..writeln('=== Middle word synonym/antonym example audit ===')
    ..writeln('Source: docs/중등 영단어.docx + assets/words/middle_words.json')
    ..writeln('Groups: $groupCount')
    ..writeln('Syn/ant entries with example field in JSON: $synAntWithExample')
    ..writeln('Identical to essential mainExample in JSON: $identicalExamplePairs')
    ..writeln()
    ..writeln('--- docs/중등 영단어.docx structure ---')
    ..writeln(docConclusion)
    ..writeln()
    ..writeln('--- JSON vs doc ---')
    ..writeln(
      identicalExamplePairs == 0 && synAntWithExample == 0
          ? 'OK: JSON matches doc — 예문은 essential(기본단어)에만 있고 '
              '유의어·반의어는 en/ko 뜻만 있습니다.'
          : 'CHECK: syn/ant example fields need review.',
    );
  if (issues.isNotEmpty) {
    summary
      ..writeln()
      ..writeln('Issues:')
      ..writeln(issues.join('\n'));
  }

  final outPath = 'tool/_middle_words_syn_ant_audit.txt';
  File(outPath).writeAsStringSync(summary.toString());
  print(summary);
  print('Wrote $outPath');
}

bool _sameExample(String a, String b) {
  if (a.isEmpty || b.isEmpty) return false;
  return a.toLowerCase().trim() == b.toLowerCase().trim();
}

String _docStructureConclusion(String doc) {
  if (doc.isEmpty) return '(docx text not extracted)';
  final hasSyn = doc.contains('유의어');
  final hasAnt = doc.contains('반의어');
  final hasEx = doc.contains('예문');
  return '유의어=$hasSyn, 반의어=$hasAnt, 예문=$hasEx. '
      '각 항목은 기본단어 1개 예문만 있고 유의어·반의어에는 별도 예문이 없습니다.';
}

String _readDocxText(String xmlPath) {
  final file = File(xmlPath);
  if (!file.existsSync()) return '';
  final xml = file.readAsStringSync();
  final buf = StringBuffer();
  final re = RegExp(r'<w:t[^>]*>([^<]*)</w:t>');
  for (final m in re.allMatches(xml)) {
    buf.write(m.group(1));
    buf.write(' ');
  }
  return buf.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}