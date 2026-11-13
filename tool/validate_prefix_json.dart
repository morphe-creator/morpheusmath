// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 접두어 JSON 구조·우선순위·cloze 검증
void main(List<String> args) {
  final paths = args.isEmpty
      ? [
          'assets/words/middle_meta_prefix.json',
          'assets/words/middle_counter_prefix.json',
          'assets/words/middle_circum_prefix.json',
        ]
      : args;

  var failed = false;
  for (final path in paths) {
    failed = _validateFile(path) || failed;
  }
  if (failed) {
    exit(1);
  }
  print('All ${paths.length} prefix JSON files passed validation.');
}

bool _validateFile(String path) {
  var failed = false;
  final raw = File(path).readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final themes = json['themes'] as List;
  if (themes.length != 1) {
    print('FAIL $path: expected 1 theme, got ${themes.length}');
    return true;
  }
  final theme = themes.first as Map<String, dynamic>;
  final id = theme['id'] as String;
  final words = theme['words'] as List;
  final groups = theme['groups'] as List;

  if (words.length != 18) {
    print('FAIL $id: words.length=${words.length}, expected 18');
    failed = true;
  }
  if (groups.length != 18) {
    print('FAIL $id: groups.length=${groups.length}, expected 18');
    failed = true;
  }

  final pri = <int, int>{1: 0, 2: 0, 3: 0};
  for (var i = 0; i < words.length; i++) {
    final w = words[i] as Map<String, dynamic>;
    final g = groups[i] as Map<String, dynamic>;
    final ess = (g['essential'] as Map).cast<String, dynamic>();

    final en = w['en'] as String;
    if (ess['en'] != en) {
      print('FAIL $id[$i]: words.en=$en != essential.en=${ess['en']}');
      failed = true;
    }
    if (w['ko'] != ess['ko']) {
      print('FAIL $id[$i] $en: words.ko != essential.ko');
      failed = true;
    }
    final p = w['priority'] as int? ?? ess['priority'] as int?;
    if (p == null || p < 1 || p > 3) {
      print('FAIL $id[$i] $en: invalid priority $p');
      failed = true;
    } else {
      pri[p] = (pri[p] ?? 0) + 1;
    }

    for (final field in ['mainExample', 'example_ko']) {
      if (g[field] == null || (g[field] as String).isEmpty) {
        print('FAIL $id[$i] $en: missing $field in group');
        failed = true;
      }
    }
    if (w['example_en'] != g['mainExample']) {
      print('FAIL $id[$i] $en: example_en mismatch');
      failed = true;
    }

    final morpheme = g['morpheme'] as Map<String, dynamic>?;
    if (morpheme == null ||
        morpheme['structure_ko'] == null ||
        (morpheme['parts'] as List?)?.isEmpty != false) {
      print('FAIL $id[$i] $en: incomplete morpheme');
      failed = true;
    }

    for (final listName in ['synonyms', 'antonyms']) {
      final list = g[listName] as List?;
      if (list == null || list.isEmpty) {
        print('FAIL $id[$i] $en: empty $listName');
        failed = true;
        continue;
      }
      for (final item in list) {
        final m = item as Map;
        if (m['en'] == null || m['ko'] == null) {
          print('FAIL $id[$i] $en: $listName item missing en/ko');
          failed = true;
        }
      }
    }

    final cloze = (g['cloze'] as Map).cast<String, dynamic>();
    final sentence = cloze['sentence'] as String;
    if (!sentence.contains('_____')) {
      print('FAIL $id[$i] $en: cloze sentence has no blank');
      failed = true;
    }
    final blank = cloze['blank_form'] as String;
    final mainEx = g['mainExample'] as String;
    if (!mainEx.contains(blank) &&
        !mainEx.toLowerCase().contains(blank.toLowerCase())) {
      print('FAIL $id[$i] $en: blank_form "$blank" not in mainExample');
      failed = true;
    }
  }

  for (final star in [1, 2, 3]) {
    if (pri[star] != 6) {
      print('FAIL $id: priority $star count=${pri[star]}, expected 6');
      failed = true;
    }
  }

  if (!failed) {
    print('OK $id — 18 words, priority 6/6/6, structure valid');
  }
  return failed;
}