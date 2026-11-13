// ignore_for_file: avoid_print
// dart run tool/audit_elementary_content.dart
import 'dart:convert';
import 'dart:io';

const _validPos = {
  'noun',
  'verb',
  'adjective',
  'adverb',
  'pronoun',
  'preposition',
  'conjunction',
};

const _posExpectSubtitle = {'noun', 'verb', 'adjective', 'adverb'};

void main() {
  const path = 'assets/words/elementary_words.json';
  final failed = auditElementaryJson(path);
  if (failed) exit(1);
  print('OK: $path passed elementary content audit.');
}

bool auditElementaryJson(String path) {
  var failed = false;
  final raw = File(path).readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final themes = json['themes'] as List;

  final globalEn = <String, List<String>>{};
  var totalWords = 0;

  for (final t in themes) {
    final m = t as Map<String, dynamic>;
    final id = m['id'] as String;
    if (m['grade'] != 'elementary') {
      print('ERROR $id: grade must be elementary');
      failed = true;
      continue;
    }

    final pos = m['pos'] as String?;
    if (pos == null || !_validPos.contains(pos)) {
      print('ERROR $id: missing or invalid pos');
      failed = true;
    }

    if (_posExpectSubtitle.contains(pos)) {
      final sub = m['subtitle_ko'] as String?;
      if (sub == null || sub.trim().isEmpty) {
        print('WARN $id: subtitle_ko recommended for $pos');
      }
    }

    final words = m['words'] as List? ?? [];
    if (words.isEmpty || words.length > 20) {
      print('ERROR $id: word count ${words.length} (must be 1..20)');
      failed = true;
    }
    totalWords += words.length;

    final seenInTheme = <String>{};
    for (final w in words) {
      final wm = w as Map<String, dynamic>;
      final en = wm['en'] as String? ?? '';
      final ko = wm['ko'] as String? ?? '';
      final wpos = wm['pos'] as String?;

      if (en.trim().isEmpty) {
        print('ERROR $id: empty en');
        failed = true;
      }
      if (ko.trim().isEmpty) {
        print('ERROR $id: empty ko for $en');
        failed = true;
      }
      if (ko.length > 15) {
        print('WARN $id: long ko (${ko.length}) $en → $ko');
      }
      if (wpos != pos) {
        print('ERROR $id: $en pos=$wpos expected $pos');
        failed = true;
      }

      final key = en.toLowerCase();
      if (seenInTheme.contains(key)) {
        print('ERROR $id: duplicate en in theme: $en');
        failed = true;
      }
      seenInTheme.add(key);
      globalEn.putIfAbsent(key, () => []).add(id);
    }
  }

  final crossDups =
      globalEn.entries.where((e) => e.value.length > 1).toList()..sort(
            (a, b) => b.value.length.compareTo(a.value.length),
          );

  print('---');
  print('Themes: ${themes.length}');
  print('Total words: $totalWords');
  print('Cross-theme en duplicates (allowed): ${crossDups.length}');
  for (final e in crossDups.take(10)) {
    print('  INFO ${e.key}: ${e.value.join(', ')}');
  }
  if (crossDups.length > 10) {
    print('  ... and ${crossDups.length - 10} more');
  }

  return failed;
}