// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'suffix_priority_data.dart';

/// 접미어 JSON 구조·우선순위·cloze·접미어 형태 검증
void main(List<String> args) {
  final paths = args.isEmpty
      ? Directory('assets/words')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('middle_') && f.path.endsWith('_suffix.json'))
          .map((f) => f.path.replaceAll('\\', '/'))
          .toList()
      : args;

  paths.sort();
  var failed = false;
  for (final path in paths) {
    failed = _validateFile(path) || failed;
  }
  if (failed) exit(1);
  print('All ${paths.length} suffix JSON file(s) passed validation.');
}

bool _validateFile(String path) {
  var failed = false;
  final raw = File(path).readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final themes = json['themes'] as List;
  if (themes.length != 1) {
    print('FAIL $path: expected 1 theme');
    return true;
  }
  final theme = themes.first as Map<String, dynamic>;
  final id = theme['id'] as String;
  final suffixKey = kSuffixThemeKeys[id];
  if (suffixKey == null) {
    print('FAIL $id: unknown theme in suffix_priority_data');
    return true;
  }
  if (json['suffix_intro'] == null) {
    print('FAIL $id: missing suffix_intro');
    failed = true;
  }

  final words = theme['words'] as List;
  final groups = theme['groups'] as List;
  if (words.length != 18 || groups.length != 18) {
    print('FAIL $id: words=${words.length} groups=${groups.length}');
    failed = true;
  }

  final pri = <int, int>{1: 0, 2: 0, 3: 0};
  final expected = kSuffixThemeWordPriorities[id];

  for (var i = 0; i < words.length; i++) {
    final w = words[i] as Map<String, dynamic>;
    final g = groups[i] as Map<String, dynamic>;
    final ess = (g['essential'] as Map).cast<String, dynamic>();
    final en = ess['en'] as String;

    if (w['en'] != en || w['ko'] != ess['ko']) {
      print('FAIL $id[$i] $en: words/essential mismatch');
      failed = true;
    }
    final p = w['priority'] as int? ?? ess['priority'] as int?;
    if (p == null || p < 1 || p > 3) {
      print('FAIL $id[$i] $en: invalid priority');
      failed = true;
    } else {
      pri[p] = (pri[p] ?? 0) + 1;
      if (expected?[en] != p) {
        print('FAIL $id[$i] $en: priority $p != data ${expected?[en]}');
        failed = true;
      }
    }

    if (!_endsWithSuffix(en, suffixKey)) {
      print('FAIL $id[$i] $en: does not match suffix $suffixKey');
      failed = true;
    }

    final parts = (g['morpheme'] as Map)['parts'] as List;
    if (parts.isEmpty || (parts.last as Map)['role'] != 'suffix') {
      print('FAIL $id[$i] $en: morpheme must end with suffix part');
      failed = true;
    }

    for (final listName in ['synonyms', 'antonyms']) {
      final list = g[listName] as List?;
      if (list == null || list.isEmpty) {
        print('FAIL $id[$i] $en: empty $listName');
        failed = true;
      }
    }

    if (w['example_en'] != g['mainExample']) {
      print('FAIL $id[$i] $en: example_en mismatch');
      failed = true;
    }

    final cloze = g['cloze'] as Map?;
    if (cloze == null || !(cloze['sentence'] as String).contains('_____')) {
      print('FAIL $id[$i] $en: cloze blank missing');
      failed = true;
    } else {
      final blank = cloze['blank_form'] as String;
      final ex = g['mainExample'] as String;
      if (!ex.contains(blank) && !ex.toLowerCase().contains(blank.toLowerCase())) {
        print('FAIL $id[$i] $en: blank "$blank" not in example');
        failed = true;
      }
    }
  }

  for (final star in [1, 2, 3]) {
    if (pri[star] != 6) {
      print('FAIL $id: priority $star = ${pri[star]} (expected 6)');
      failed = true;
    }
  }

  if (!failed) print('OK $id — 18 words, 6/6/6, suffix form valid');
  return failed;
}

bool _endsWithSuffix(String word, String suffixKey) {
  final w = word.toLowerCase();
  switch (suffixKey) {
    case 'er':
      return w.endsWith('er') || w.endsWith('or');
    case 'ee':
      return w.endsWith('ee');
    case 'tion':
      return w.endsWith('tion') || w.endsWith('sion');
    case 'ness':
      return w.endsWith('ness');
    case 'ment':
      return w.endsWith('ment');
    case 'able':
      return w.endsWith('able') || w.endsWith('ible');
    case 'ful':
      return w.endsWith('ful');
    case 'less':
      return w.endsWith('less');
    case 'ly':
      return w.endsWith('ly');
    case 'ist':
      return w.endsWith('ist');
    case 'ity':
      return w.endsWith('ity') || w.endsWith('ty');
    case 'ive':
      return RegExp(r'(ive|ative|itive|ective|uctive|essive|usive|asive)$')
          .hasMatch(w);
    case 'ous':
      return w.endsWith('ous');
    case 'al':
      return w.endsWith('al');
    case 'ance':
      return w.endsWith('ance') || w.endsWith('ence');
    case 'ize':
      return w.endsWith('ize') ||
          w.endsWith('ise') ||
          w.endsWith('yze') ||
          w.endsWith('yse');
    case 'en':
      return w.endsWith('en') && w != 'en';
    case 'ship':
      return w.endsWith('ship');
    case 'hood':
      return w.endsWith('hood');
    case 'ian':
      return w.endsWith('ian');
    case 'ic':
      return w.endsWith('ic') ||
          w.endsWith('ical') ||
          w.endsWith('istic');
    case 'ary':
      return w.endsWith('ary') || w.endsWith('ory');
    case 'ate':
      return w.endsWith('ate') && w != 'ate';
    case 'ism':
      return w.endsWith('ism');
    case 'ward':
      return w.endsWith('ward') &&
          w != 'awkward' &&
          w != 'reward' &&
          w != 'coward';
    case 'dom':
      return w.endsWith('dom');
    case 'age':
      return w.endsWith('age');
    case 'ure':
      return w.endsWith('ure');
    default:
      return false;
  }
}