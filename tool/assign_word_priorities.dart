// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'prefix_priority_data.dart';
import 'suffix_priority_data.dart';

/// JSON 단어장에 priority(3/2/1) 필드를 주입 — words[] 및 groups[].essential
void main() {
  final files = <String>[
    ...Directory('assets/words')
        .listSync()
        .whereType<File>()
        .map((f) => f.path.replaceAll('\\', '/'))
        .where((p) => p.contains('middle_') && p.endsWith('.json')),
  ]..sort();

  var patchedWords = 0;
  for (final path in files) {
    final raw = File(path).readAsStringSync();
    final root = jsonDecode(raw) as Map<String, dynamic>;
    final themes = (root['themes'] as List? ?? []).cast<Map<String, dynamic>>();
    if (themes.isEmpty) continue;

    for (final theme in themes) {
      final themeId = theme['id'] as String;
      final map = kThemeWordPriorities[themeId] ??
          kSuffixThemeWordPriorities[themeId];
      if (map == null) {
        print('SKIP $path — no priority map for $themeId');
        continue;
      }

      final words = (theme['words'] as List? ?? []).cast<Map<String, dynamic>>();
      for (final w in words) {
        final en = (w['en'] as String).toLowerCase();
        final p = map[en];
        if (p == null) {
          throw StateError('Missing priority for $en in $themeId ($path)');
        }
        w['priority'] = p;
        patchedWords++;
      }

      final groups = (theme['groups'] as List? ?? []).cast<Map<String, dynamic>>();
      for (final g in groups) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        final en = (ess['en'] as String).toLowerCase();
        final p = map[en];
        if (p == null) {
          throw StateError('Missing priority for group $en in $themeId ($path)');
        }
        ess['priority'] = p;
      }
    }

    File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(root));
    print('Patched $path');
  }

  print('Done — $patchedWords word entries updated.');
}