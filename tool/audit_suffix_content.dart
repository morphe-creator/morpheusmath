// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'suffix_priority_data.dart';

/// 접미어 단어장 — 단어·예문·유의어·난이도 적합성 종합 감사
void main() {
  final files = Directory('assets/words')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.contains('middle_') && f.path.endsWith('_suffix.json'))
      .map((f) => f.path.replaceAll('\\', '/'))
      .toList()
    ..sort();

  print('=== 접미어 단어장 적합성 감사 ===');
  print('파일 수: ${files.length}\n');

  final allWords = <String, List<String>>{};
  final prefixWords = <String, String>{};
  for (final f in Directory('assets/words').listSync().whereType<File>()) {
    if (!f.path.endsWith('_prefix.json')) continue;
    final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final id = (j['themes'] as List).first['id'] as String;
    for (final w in (j['themes'] as List).first['words'] as List) {
      prefixWords[(w as Map)['en'] as String] = id;
    }
  }

  // ★3에 다소 어려울 수 있는 패턴 (휴리스틱)
  final hardPatterns = [
    (RegExp(r'ification$'), '복합 접미어'),
    (RegExp(r'ization$'), '복합 접미어'),
    (RegExp(r'ologist$'), '전문직'),
    (RegExp(r'ography$'), '학문명'),
    (RegExp(r'aceous$'), '희귀 형용사'),
    (RegExp(r'itious$'), '고급 형용사'),
    (RegExp(r'itious|itious'), '고급'),
    (RegExp(r'^(incomprehensible|indispensable|perceptible|susceptible|convertible)$'), '고급 ★1급'),
    (RegExp(r'^(characteristic|contemporary|documentary|evolutionary|veterinarian)$'), '철자·길이'),
    (RegExp(r'^(metastasis|aggregate|metonymy)$'), '고난도'),
  ];

  final star3MaybeHard = <String>[];
  final synIssues = <String>[];
  final antIssues = <String>[];
  final exampleIssues = <String>[];
  final morphemeIssues = <String>[];
  final suffixFormIssues = <String>[];
  final difficultyIssues = <String>[];
  final structuralIssues = <String>[];

  // 전체 단어 빈도 (유의어가 더 어려운지 비교용)
  final allEssential = <String, int>{}; // en -> priority (최소값)

  for (final path in files) {
    final json = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final theme = (json['themes'] as List).first as Map<String, dynamic>;
    final id = theme['id'] as String;
    final suffixKey = kSuffixThemeKeys[id];
    for (final w in theme['words'] as List) {
      final en = (w as Map)['en'] as String;
      final p = w['priority'] as int;
      allEssential[en] = allEssential.containsKey(en)
          ? (allEssential[en]! < p ? allEssential[en]! : p)
          : p;
    }
  }

  // 유의어가 essential보다 어려워 보이는 패턴
  final advancedSynPatterns = [
    RegExp(r'ology$'),
    RegExp(r'ography$'),
    RegExp(r'ification$'),
    RegExp(r'ization$'),
    RegExp(r'^(legitimate|supplementary|commemoration|illegible|perpetual)$'),
  ];

  for (final path in files) {
    final json = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final theme = (json['themes'] as List).first as Map<String, dynamic>;
    final id = theme['id'] as String;
    final suffixKey = kSuffixThemeKeys[id] ?? '?';
    final words = theme['words'] as List;
    final groups = theme['groups'] as List;
    final expectedPri = kSuffixThemeWordPriorities[id];

    if (words.length != 18 || groups.length != 18) {
      structuralIssues.add('$id: 단어/groups 수 불일치');
    }

    for (var i = 0; i < words.length; i++) {
      final w = words[i] as Map<String, dynamic>;
      final g = groups[i] as Map<String, dynamic>;
      final ess = (g['essential'] as Map).cast<String, dynamic>();
      final en = ess['en'] as String;
      final p = w['priority'] as int? ?? ess['priority'] as int?;

      allWords.putIfAbsent(en, () => []).add(id);

      if (p == 3) {
        for (final (pat, reason) in hardPatterns) {
          if (pat.hasMatch(en)) {
            star3MaybeHard.add('$id → $en ($reason)');
          }
        }
      }

      if (suffixKey != null && suffixKey != '?' && !_endsWithSuffix(en, suffixKey)) {
        suffixFormIssues.add('$id → $en: 접미어 $suffixKey 불일치');
      }

      final parts = (g['morpheme'] as Map)['parts'] as List;
      if (parts.isEmpty || (parts.last as Map)['role'] != 'suffix') {
        morphemeIssues.add('$id → $en: morpheme suffix 누락');
      } else {
        final suf = ((parts.last as Map)['form'] as String).toLowerCase();
        if (!_suffixPartMatches(suf, suffixKey)) {
          morphemeIssues.add('$id → $en: morpheme suffix "$suf" ≠ $suffixKey');
        }
      }

      final ex = g['mainExample'] as String? ?? '';
      if (ex.length < 25) {
        exampleIssues.add('$id → $en: 예문 짧음 (${ex.length}자) "$ex"');
      }
      if (!ex.toLowerCase().contains(en.toLowerCase()) &&
          !_surfaceInExample(ex, en, g['cloze'] as Map?)) {
        exampleIssues.add('$id → $en: 예문에 단어/활용형 없음');
      }

      final syns = (g['synonyms'] as List?)?.cast<Map>() ?? [];
      final ants = (g['antonyms'] as List?)?.cast<Map>() ?? [];
      if (syns.isEmpty) synIssues.add('$id → $en: 유의어 없음');
      if (ants.isEmpty) antIssues.add('$id → $en: 반의어 없음');

      for (final s in syns) {
        final synEn = (s['en'] as String?)?.trim() ?? '';
        final synKo = (s['ko'] as String?)?.trim() ?? '';
        if (synEn.isEmpty || synKo.isEmpty) {
          synIssues.add('$id → $en: 유의어 en/ko 누락');
          continue;
        }
        if (synEn.toLowerCase() == en.toLowerCase()) {
          synIssues.add('$id → $en: 유의어 "$synEn" 동일어');
        }
        if (synEn.contains(' ')) {
          synIssues.add('$id → $en: 유의어 "$synEn" 구(phrase) — 중등 단어장 부적합');
        }
        if (p != null && p >= 2) {
          for (final pat in advancedSynPatterns) {
            if (pat.hasMatch(synEn)) {
              synIssues.add(
                '$id → $en (★$p): 유의어 "$synEn" 가 essential보다 어려워 보임',
              );
            }
          }
        }
        // 유의어가 다른 테마 ★1인데 essential이 ★3
        final synPri = allEssential[synEn];
        if (p == 3 && synPri == 1 && synEn.length > en.length + 3) {
          synIssues.add(
            '$id → $en (★3): 유의어 "$synEn" (★1·긴 철자) 난이도 역전',
          );
        }
      }

      for (final a in ants) {
        final antEn = (a['en'] as String?)?.trim() ?? '';
        final antKo = (a['ko'] as String?)?.trim() ?? '';
        if (antEn.isEmpty || antKo.isEmpty) {
          antIssues.add('$id → $en: 반의어 en/ko 누락');
          continue;
        }
        if (antEn.toLowerCase() == en.toLowerCase()) {
          antIssues.add('$id → $en: 반의어 "$antEn" 동일어');
        }
        if (antEn.contains(' ')) {
          antIssues.add('$id → $en: 반의어 "$antEn" 구(phrase)');
        }
      }

      // ★3 단어 길이·철자 난이도
      if (p == 3 && en.length >= 12) {
        difficultyIssues.add('$id → $en (★3): 철자 ${en.length}자 — ★2~1 권장');
      }
      if (p == 3 && en.length >= 10 && suffixKey == 'ian') {
        difficultyIssues.add('$id → $en (★3): -ian 전문직 ★2~1 권장');
      }
    }
  }

  final intraDup = allWords.entries.where((e) => e.value.length > 1).toList();
  final crossDup = <String>[];
  for (final e in allWords.entries) {
    if (prefixWords.containsKey(e.key)) {
      crossDup.add('${e.key}: suffix=${e.value.join(",")}, prefix=${prefixWords[e.key]}');
    }
  }

  void printSection(String title, List<String> items, {int limit = 40}) {
    print('\n--- $title (${items.length}건) ---');
    if (items.isEmpty) {
      print('(없음)');
      return;
    }
    for (final item in items.take(limit)) {
      print('  - $item');
    }
    if (items.length > limit) print('  ... 외 ${items.length - limit}건');
  }

  print('--- 0. 요약 ---');
  print('테마: ${files.length}개, 단어: ${allWords.length}개');
  print('구조 이슈: ${structuralIssues.length}');
  print('접미어 형태: ${suffixFormIssues.length}');
  print('morpheme: ${morphemeIssues.length}');
  print('예문: ${exampleIssues.length}');
  print('유의어: ${synIssues.length}');
  print('반의어: ${antIssues.length}');
  print('난이도(★3): ${star3MaybeHard.length + difficultyIssues.length}');

  printSection('1. 구조 이슈', structuralIssues);
  printSection('2. 접미어 형태 불일치', suffixFormIssues);
  printSection('3. morpheme suffix 불일치', morphemeIssues);
  printSection('4. 예문 이슈', exampleIssues);
  printSection('5. 유의어 적합성', synIssues);
  printSection('6. 반의어 적합성', antIssues);
  printSection('7. ★3 난이도 주의 (패턴)', star3MaybeHard);
  printSection('8. ★3 난이도 주의 (철자·길이)', difficultyIssues);

  print('\n--- 9. 테마 간 중복 ---');
  if (intraDup.isEmpty) {
    print('(없음)');
  } else {
    for (final d in intraDup) {
      print('  - ${d.key}: ${d.value.join(", ")}');
    }
  }

  print('\n--- 10. 접두어·접미어 교차 중복 ---');
  if (crossDup.isEmpty) {
    print('(없음)');
  } else {
    for (final c in crossDup) {
      print('  - $c');
    }
  }

  print('\n--- 11. 테마별 ★3 단어 (육안 검토용) ---');
  for (final path in files) {
    final json = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final theme = (json['themes'] as List).first as Map<String, dynamic>;
    final id = theme['id'] as String;
    final star3 = (theme['words'] as List)
        .cast<Map<String, dynamic>>()
        .where((w) => w['priority'] == 3)
        .map((w) => w['en'] as String)
        .join(', ');
    print('  $id: $star3');
  }

  // 테마별 수동 점검 권장 쌍
  print('\n--- 12. 의미·형태 겹침 테마 (수동 점검) ---');
  const overlapNotes = [
    ('middle_suffix_er', 'middle_suffix_ist', '직업·행위자'),
    ('middle_suffix_er', 'middle_suffix_ian', '직업·전문가'),
    ('middle_suffix_ist', 'middle_suffix_ian', '직업 접미어'),
    ('middle_suffix_ity', 'middle_suffix_ness', '추상명사'),
    ('middle_suffix_ment', 'middle_suffix_tion', '행위·결과 명사'),
    ('middle_suffix_able', 'middle_suffix_ive', '형용사화'),
    ('middle_suffix_al', 'middle_suffix_ic', '형용사 ~의'),
    ('middle_suffix_ize', 'middle_suffix_ate', '동사화'),
    ('middle_suffix_en', 'middle_suffix_ate', '동사화'),
    ('middle_suffix_ful', 'middle_suffix_ous', '형용사 ~가득한'),
    ('middle_suffix_ance', 'middle_suffix_ment', '명사화'),
  ];
  for (final note in overlapNotes) {
    print('  ${note.$1} ↔ ${note.$2}: ${note.$3}');
  }

  print('\n=== 감사 완료 ===');
}

bool _surfaceInExample(String ex, String en, Map? cloze) {
  if (cloze == null) return false;
  final blank = cloze['blank_form'] as String?;
  if (blank != null && ex.toLowerCase().contains(blank.toLowerCase())) return true;
  return false;
}

bool _suffixPartMatches(String part, String? suffixKey) {
  if (suffixKey == null) return true;
  switch (suffixKey) {
    case 'er':
      return part == 'er' || part == 'or';
    case 'tion':
      return part == 'tion' || part == 'sion';
    case 'able':
      return part == 'able' || part == 'ible';
    case 'ity':
      return part == 'ity' || part == 'ty';
    case 'ance':
      return part == 'ance' || part == 'ence';
    case 'ize':
      return part == 'ize' || part == 'ise' || part == 'yze' || part == 'yse';
    case 'ic':
      return part == 'ic' || part == 'ical' || part == 'istic';
    case 'ary':
      return part == 'ary' || part == 'ory';
    default:
      return part == suffixKey || part.endsWith(suffixKey);
  }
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