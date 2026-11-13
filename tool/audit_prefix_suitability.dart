// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'prefix_priority_data.dart';

/// 접두어 단어장 적합성·일관성 종합 감사
void main() {
  final dir = Directory('assets/words');
  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.contains('middle_') && f.path.endsWith('_prefix.json'))
      .map((f) => f.path.replaceAll('\\', '/'))
      .toList()
    ..sort();

  print('=== 접두어 단어장 적합성 감사 ===');
  print('파일 수: ${files.length}\n');

  final allWords = <String, List<String>>{}; // en -> theme ids
  final themeSummaries = <String, _ThemeAudit>{};
  var structuralFails = 0;
  var priorityDataMismatches = 0;
  var missingPriorityInJson = 0;
  var prefixFormIssues = 0;
  var morphemePrefixIssues = 0;
  var shortExampleIssues = 0;
  var koMismatchIssues = 0;

  // ★3에 다소 어려울 수 있는 패턴 (휴리스틱)
  final hardPatterns = [
    RegExp(r'ology$'),
    RegExp(r'ography$'),
    RegExp(r'ification$'),
    RegExp(r'ization$'),
    RegExp(r'molecular'),
    RegExp(r'aggregate'),
    RegExp(r'metastasis'),
    RegExp(r'metonymy'),
  ];

  final star3MaybeHard = <String>[];

  for (final path in files) {
    final raw = File(path).readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final theme = (json['themes'] as List).first as Map<String, dynamic>;
    final id = theme['id'] as String;
    final prefixIntro = (json['prefix_intro'] as Map?)?.cast<String, dynamic>();
    final prefixForm =
        (prefixIntro?['form'] as String?)?.replaceAll(RegExp(r'[/].*'), '').trim() ??
            _guessPrefixFromId(id);

    final words = theme['words'] as List;
    final groups = theme['groups'] as List;
    final pri = <int, int>{1: 0, 2: 0, 3: 0};
    final issues = <String>[];

    if (words.length != 18 || groups.length != 18) {
      structuralFails++;
      issues.add('단어 수 ${words.length}, groups ${groups.length} (기대 18)');
    }

    final expectedPri = kThemeWordPriorities[id];
    if (expectedPri == null) {
      issues.add('prefix_priority_data.dart에 테마 매핑 없음');
    } else if (expectedPri.length != 18) {
      issues.add('priority_data 단어 수 ${expectedPri.length} (기대 18)');
    }

    for (var i = 0; i < words.length; i++) {
      final w = words[i] as Map<String, dynamic>;
      final g = groups[i] as Map<String, dynamic>;
      final ess = (g['essential'] as Map).cast<String, dynamic>();
      final en = w['en'] as String;
      final p = w['priority'] as int? ?? ess['priority'] as int?;

      allWords.putIfAbsent(en, () => []).add(id);

      if (p == null) {
        missingPriorityInJson++;
        issues.add('$en: JSON에 priority 없음');
      } else {
        pri[p] = (pri[p] ?? 0) + 1;
        if (expectedPri != null && expectedPri[en] != p) {
          priorityDataMismatches++;
          issues.add(
            '$en: JSON priority=$p, data=${expectedPri[en]}',
          );
        }
        if (p == 3) {
          for (final pat in hardPatterns) {
            if (pat.hasMatch(en)) {
              star3MaybeHard.add('$id → $en');
            }
          }
        }
      }

      if (ess['en'] != en) {
        structuralFails++;
        issues.add('$en: essential.en 불일치');
      }

      // 접두어 형태 검사 (sym/syn, en/em 등 변형 허용)
      if (!_wordMatchesPrefix(en, prefixForm, id)) {
        prefixFormIssues++;
        issues.add('$en: 접두어 "$prefixForm" 형태 불일치');
      }

      final morpheme = (g['morpheme'] as Map).cast<String, dynamic>();
      final parts = (morpheme['parts'] as List).cast<Map>();
      if (parts.isNotEmpty) {
        final first = (parts.first['form'] as String).toLowerCase();
        if (!_partMatchesPrefix(first, prefixForm, id)) {
          morphemePrefixIssues++;
          issues.add('$en: morpheme 첫 part "$first" ≠ 접두어');
        }
      }

      final ex = g['mainExample'] as String? ?? '';
      if (ex.length < 20) {
        shortExampleIssues++;
        issues.add('$en: 예문 짧음 (${ex.length}자)');
      }

      final exKo = g['example_ko'] as String? ?? '';
      if (exKo.isEmpty) {
        koMismatchIssues++;
        issues.add('$en: example_ko 없음');
      }

      final syns = g['synonyms'] as List? ?? [];
      final ants = g['antonyms'] as List? ?? [];
      if (syns.isEmpty || ants.isEmpty) {
        structuralFails++;
        issues.add('$en: 유의어/반의어 누락');
      }
      for (final item in [...syns, ...ants]) {
        final m = item as Map;
        if ((m['en'] as String?)?.isEmpty != false ||
            (m['ko'] as String?)?.isEmpty != false) {
          structuralFails++;
          issues.add('$en: syn/ant en/ko 누락');
        }
      }

      final cloze = g['cloze'] as Map?;
      if (cloze == null) {
        structuralFails++;
        issues.add('$en: cloze 없음');
      } else {
        final blank = cloze['blank_form'] as String;
        final mainEx = g['mainExample'] as String;
        if (!mainEx.contains(blank) &&
            !mainEx.toLowerCase().contains(blank.toLowerCase())) {
          structuralFails++;
          issues.add('$en: cloze blank "$blank" not in example');
        }
      }
    }

    for (final star in [1, 2, 3]) {
      if (pri[star] != 6) {
        structuralFails++;
        issues.add('priority $star = ${pri[star]} (기대 6)');
      }
    }

    themeSummaries[id] = _ThemeAudit(
      path: path,
      prefix: prefixForm,
      wordCount: words.length,
      issues: issues,
    );
  }

  // 중복 단어
  final duplicates =
      allWords.entries.where((e) => e.value.length > 1).toList()..sort((a, b) => a.key.compareTo(b.key));

  // priority_data에만 있고 JSON에 없는 단어
  final dataOrphans = <String>[];
  for (final entry in kThemeWordPriorities.entries) {
    if (!entry.key.startsWith('middle_prefix_')) continue;
    if (!themeSummaries.containsKey(entry.key)) {
      dataOrphans.add('${entry.key}: JSON 파일 없음');
    }
  }

  // JSON에만 있고 data에 없는 테마
  for (final id in themeSummaries.keys) {
    if (!kThemeWordPriorities.containsKey(id)) {
      dataOrphans.add('$id: priority_data 없음');
    }
  }

  print('--- 1. 구조·일관성 요약 ---');
  print('테마 수: ${files.length}');
  print('총 단어 수: ${allWords.length} (중복 제외)');
  print('구조 이슈 테마: ${themeSummaries.values.where((t) => t.issues.isNotEmpty).length}');
  print('JSON priority 누락: $missingPriorityInJson건');
  print('priority_data 불일치: $priorityDataMismatches건');
  print('접두어 형태 불일치: $prefixFormIssues건');
  print('morpheme 접두어 불일치: $morphemePrefixIssues건');
  print('짧은 예문: $shortExampleIssues건');
  print('');

  print('--- 2. 테마별 이슈 (있는 경우만) ---');
  var anyThemeIssue = false;
  for (final t in themeSummaries.values) {
    if (t.issues.isEmpty) continue;
    anyThemeIssue = true;
    print('\n[${t.path}] prefix=${t.prefix}');
    for (final issue in t.issues.take(8)) {
      print('  - $issue');
    }
    if (t.issues.length > 8) {
      print('  ... 외 ${t.issues.length - 8}건');
    }
  }
  if (!anyThemeIssue) {
    print('(없음 — 전 테마 구조·priority·morpheme 통과)');
  }

  print('\n--- 3. 테마 간 중복 단어 ---');
  if (duplicates.isEmpty) {
    print('(없음)');
  } else {
    for (final d in duplicates) {
      print('  ${d.key}: ${d.value.join(', ')}');
    }
  }

  print('\n--- 4. priority_data ↔ JSON 테마 매핑 ---');
  if (dataOrphans.isEmpty) {
    print('(불일치 없음)');
  } else {
    for (final o in dataOrphans) {
      print('  - $o');
    }
  }

  print('\n--- 5. ★3(중등) 난이도 주의 후보 (휴리스틱) ---');
  if (star3MaybeHard.isEmpty) {
    print('(패턴 매칭 없음)');
  } else {
    for (final w in star3MaybeHard) {
      print('  - $w');
    }
  }

  // 접두어 의미 겹침 쌍 (수동 정의)
  print('\n--- 6. 의미 겹침 테마 쌍 (수동 점검 권장) ---');
  const overlapPairs = [
    ('middle_prefix_anti', 'middle_prefix_counter', '반대·대항'),
    ('middle_prefix_un', 'middle_prefix_dis', '부정'),
    ('middle_prefix_in', 'middle_prefix_un', '부정 (in-/un-)'),
    ('middle_prefix_com', 'middle_prefix_co', '함께'),
    ('middle_prefix_con', 'middle_prefix_co', '함께'),
    ('middle_prefix_macro', 'middle_prefix_micro', '크기 대비'),
    ('middle_prefix_hyper', 'middle_prefix_hypo', '과다/부족'),
    ('middle_prefix_mono', 'middle_prefix_poly', '수량 대비'),
    ('middle_prefix_super', 'middle_prefix_hyper', '초과·넘음'),
    ('middle_prefix_sub', 'middle_prefix_under', '아래·부족'),
    ('middle_prefix_inter', 'middle_prefix_trans', '사이·넘어'),
    ('middle_prefix_pre', 'middle_prefix_fore', '앞·미리'),
    ('middle_prefix_post', 'middle_prefix_after', '뒤 (post만 해당)'),
  ];
  for (final pair in overlapPairs) {
    if (pair.$3 == '뒤 (post만 해당)') continue;
    final a = themeSummaries[pair.$1];
    final b = themeSummaries[pair.$2];
    if (a == null || b == null) continue;
    print('  ${pair.$1} ↔ ${pair.$2}: ${pair.$3}');
  }

  print('\n--- 7. 테마별 ★3 단어 목록 (중등 적합성 육안 검토용) ---');
  for (final path in files) {
    final raw = File(path).readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final theme = (json['themes'] as List).first as Map<String, dynamic>;
    final id = theme['id'] as String;
    final words = theme['words'] as List;
    final star3 = words
        .cast<Map<String, dynamic>>()
        .where((w) => (w['priority'] as int?) == 3)
        .map((w) => w['en'] as String)
        .toList();
    print('  $id: ${star3.join(', ')}');
  }

  print('\n=== 감사 완료 ===');
}

String _guessPrefixFromId(String id) {
  final core = id.replaceFirst('middle_prefix_', '');
  return '$core-';
}

bool _wordMatchesPrefix(String word, String prefixForm, String themeId) {
  final w = word.toLowerCase();
  final variants = _prefixVariants(prefixForm, themeId);
  return variants.any((v) => w.startsWith(v.replaceAll('-', '')));
}

bool _partMatchesPrefix(String part, String prefixForm, String themeId) {
  final variants = _prefixVariants(prefixForm, themeId)
      .map((v) => v.replaceAll('-', '').toLowerCase())
      .toList();
  return variants.any((v) => part == v || part.startsWith(v) || v.startsWith(part));
}

List<String> _prefixVariants(String prefixForm, String themeId) {
  final base = prefixForm.replaceAll(RegExp(r'\s.*'), '');
  switch (themeId) {
    case 'middle_prefix_sym':
      return ['sym-', 'syn-', 'sym', 'syn'];
    case 'middle_prefix_en':
      return ['en-', 'em-', 'en', 'em'];
    case 'middle_prefix_in':
      return ['in-', 'im-', 'il-', 'ir-', 'in', 'im', 'il', 'ir'];
    case 'middle_prefix_com':
    case 'middle_prefix_con':
      return [
        base,
        base.replaceAll('-', ''),
        'com',
        'con',
        'col',
        'cor',
        'co',
      ];
    case 'middle_prefix_co':
      return ['co-', 'co', 'col', 'con', 'com', 'cor'];
    default:
      return [base, base.replaceAll('-', '')];
  }
}

class _ThemeAudit {
  _ThemeAudit({
    required this.path,
    required this.prefix,
    required this.wordCount,
    required this.issues,
  });

  final String path;
  final String prefix;
  final int wordCount;
  final List<String> issues;
}