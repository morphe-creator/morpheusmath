// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 유의어·반의어 적합성 종합 감사 (감정·접두어·접미어 rich groups)
void main() {
  final files = Directory('assets/words')
      .listSync()
      .whereType<File>()
      .map((f) => f.path.replaceAll('\\', '/'))
      .where((p) => p.contains('middle_') && p.endsWith('.json'))
      .toList()
    ..sort();

  final advancedSynPatterns = [
    RegExp(r'ology$'),
    RegExp(r'ography$'),
    RegExp(r'ification$'),
    RegExp(r'ization$'),
    RegExp(r'^(supplementary|legitimate|commemoration|illegible|perpetual|oblivion)$'),
  ];

  var groupCount = 0;
  var synCount = 0;
  var antCount = 0;
  final issues = <String>[];

  for (final path in files) {
    final root = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final themes = (root['themes'] as List? ?? []).cast<Map<String, dynamic>>();
    for (final theme in themes) {
      final themeId = theme['id'] as String;
      final themeKo = theme['name_ko'] as String? ?? themeId;
      final groups = (theme['groups'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (groups.isEmpty) continue;

      for (final g in groups) {
        groupCount++;
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        final en = (ess['en'] as String).toLowerCase();
        final p = ess['priority'] as int? ?? 3;
        final syns = (g['synonyms'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        final ants = (g['antonyms'] as List?)?.cast<Map<String, dynamic>>() ?? [];

        if (syns.isEmpty) {
          issues.add('[$themeKo] $en: 유의어 없음');
        }
        if (ants.isEmpty) {
          issues.add('[$themeKo] $en: 반의어 없음');
        }

        final synEns = <String>{};
        final antEns = <String>{};

        for (final s in syns) {
          synCount++;
          final synEn = (s['en'] as String?)?.trim() ?? '';
          final synKo = (s['ko'] as String?)?.trim() ?? '';
          _checkEntry(
            issues,
            themeKo: themeKo,
            essential: en,
            priority: p,
            kind: '유의어',
            entryEn: synEn,
            entryKo: synKo,
            advancedPatterns: advancedSynPatterns,
          );
          if (synEn.isNotEmpty) synEns.add(synEn.toLowerCase());
        }

        for (final a in ants) {
          antCount++;
          final antEn = (a['en'] as String?)?.trim() ?? '';
          final antKo = (a['ko'] as String?)?.trim() ?? '';
          _checkEntry(
            issues,
            themeKo: themeKo,
            essential: en,
            priority: p,
            kind: '반의어',
            entryEn: antEn,
            entryKo: antKo,
            advancedPatterns: const [],
          );
          if (antEn.isNotEmpty) antEns.add(antEn.toLowerCase());
        }

        for (final overlap in synEns.intersection(antEns)) {
          issues.add('[$themeKo] $en: 유의어·반의어 중복 "$overlap"');
        }
        if (synEns.contains(en)) {
          issues.add('[$themeKo] $en: 유의어에 기본단어 포함');
        }
        if (antEns.contains(en)) {
          issues.add('[$themeKo] $en: 반의어에 기본단어 포함');
        }
      }
    }
  }

  final phraseIssues = issues.where((i) => i.contains('구(phrase)')).length;
  final difficultyIssues =
      issues.where((i) => i.contains('난이도 과')).length;
  final structuralIssues = issues.length - phraseIssues - difficultyIssues;

  final buf = StringBuffer()
    ..writeln('=== 유의어·반의어 적합성 감사 ===')
    ..writeln('Rich groups: $groupCount')
    ..writeln('Synonym entries: $synCount')
    ..writeln('Antonym entries: $antCount')
    ..writeln('Issues: ${issues.length} (구=${phraseIssues}, 난이도=$difficultyIssues, 기타=$structuralIssues)')
    ..writeln();
  if (issues.isEmpty) {
    buf.writeln('OK — 구조·중복·난이도 휴리스틱 이슈 없음');
  } else {
    for (final i in issues) {
      buf.writeln('  - $i');
    }
  }

  final out = 'tool/_syn_ant_suitability_audit.txt';
  File(out).writeAsStringSync(buf.toString());
  print(buf);
  print('Wrote $out');
}

void _checkEntry(
  List<String> issues, {
  required String themeKo,
  required String essential,
  required int priority,
  required String kind,
  required String entryEn,
  required String entryKo,
  required List<RegExp> advancedPatterns,
}) {
  if (entryEn.isEmpty || entryKo.isEmpty) {
    issues.add('[$themeKo] $essential: $kind en/ko 누락');
    return;
  }
  if (entryEn.toLowerCase() == essential) {
    issues.add('[$themeKo] $essential: $kind "$entryEn" 기본단어와 동일');
  }
  if (entryEn.contains(' ')) {
    issues.add('[$themeKo] $essential: $kind "$entryEn" 구(phrase)');
  }
  // 한글 1음절 허용 (예: 적, 해). 영문 뜻만 짧으면 제외.
  if (entryKo.runes.length < 2 && entryKo.contains(RegExp(r'[a-zA-Z]'))) {
    issues.add('[$themeKo] $essential: $kind "$entryEn" 뜻 누락/영문');
  }
  if (kind == '유의어' && priority >= 2) {
    for (final pat in advancedPatterns) {
      if (pat.hasMatch(entryEn)) {
        issues.add(
          '[$themeKo] $essential (★$priority): $kind "$entryEn" 난이도 과高',
        );
      }
    }
  }
}