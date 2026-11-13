// ignore_for_file: avoid_print
// dart run tool/audit_elementary_review.dart
import 'dart:convert';
import 'dart:io';

void main() {
  const path = 'assets/words/elementary_words.json';
  final raw = File(path).readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final themes = json['themes'] as List;

  var total = 0;
  var withExample = 0;
  var withExampleKo = 0;
  final koDupInTheme = <String>[];
  final longKo = <String>[];
  final smallPools = <String>[];
  final globalEn = <String, List<String>>{};

  print('=== Elementary Content Review ===\n');

  for (final t in themes) {
    final m = t as Map<String, dynamic>;
    final id = m['id'] as String;
    final words = m['words'] as List;
    total += words.length;

    final uniqueEn = <String>{};
    final koSeen = <String, String>{};

    for (final w in words) {
      final wm = w as Map<String, dynamic>;
      final en = wm['en'] as String;
      final ko = wm['ko'] as String;
      final key = en.toLowerCase();

      uniqueEn.add(key);
      globalEn.putIfAbsent(key, () => []).add(id);

      if (koSeen.containsKey(ko)) {
        koDupInTheme.add('$id: "$ko" ← ${koSeen[ko]} & $en');
      } else {
        koSeen[ko] = en;
      }

      if (ko.length > 12) longKo.add('$id: $en → $ko (${ko.length})');

      if (wm['example_en'] != null) withExample++;
      if (wm['example_ko'] != null) withExampleKo++;
    }

    if (uniqueEn.length < 4) {
      smallPools.add('$id: unique en=${uniqueEn.length} (MC 오답 부족)');
    }
  }

  final crossDup = globalEn.entries.where((e) => e.value.length > 1).length;

  print('Themes: ${themes.length}');
  print('Total words: $total');
  print('example_en: $withExample/$total');
  print('example_ko: $withExampleKo/$total');
  print('Cross-theme en duplicates: $crossDup (허용)');
  print('');

  if (koDupInTheme.isNotEmpty) {
    print('--- 같은 테마 내 한글 뜻 중복 (${koDupInTheme.length}) ---');
    for (final line in koDupInTheme.take(15)) {
      print('  WARN $line');
    }
    if (koDupInTheme.length > 15) {
      print('  ... +${koDupInTheme.length - 15}');
    }
    print('');
  }

  if (longKo.isNotEmpty) {
    print('--- 긴 한글 뜻 (>12자, ${longKo.length}) ---');
    for (final line in longKo.take(10)) {
      print('  INFO $line');
    }
    print('');
  }

  if (smallPools.isNotEmpty) {
    print('--- MC 오답 풀 주의 ---');
    for (final line in smallPools) {
      print('  WARN $line');
    }
    print('');
  }

  print('--- 남은 콘텐츠 갭 (ABR·교과 참고) ---');
  const gaps = [
    'doctor', 'nurse', 'picture', 'name', 'sport', 'game', 'music',
    'today', 'tomorrow', 'yesterday', 'eleven', 'twelve', 'twenty',
    'dad', 'mom', 'son', 'daughter', 'these', 'those',
  ];
  final allEn = globalEn.keys.toSet();
  final missing = gaps.where((g) => !allEn.contains(g)).toList();
  print('  미포함 기초어 ${missing.length}개: ${missing.join(', ')}');
  print('');
  print('--- P2 잔여 (선택) ---');
  print('  · 예문 수동 품질 검수 (자동 템플릿 → 핵심어 override 확대)');
  print('  · 고빈도 기초어 위 갭 목록 보강 시 테마당 20개 한도 내 교체');
}