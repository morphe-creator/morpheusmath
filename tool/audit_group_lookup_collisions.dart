// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// essential 단어가 앞선 그룹의 syn/ant에 먼저 등장하는 충돌 감사
/// (구 groupFor 버그로 잘못된 유의어·반의어가 표시되던 케이스)
void main() {
  final files = Directory('assets/words')
      .listSync()
      .whereType<File>()
      .map((f) => f.path.replaceAll('\\', '/'))
      .where((p) => p.contains('middle_') && p.endsWith('.json'))
      .toList()
    ..sort();

  final shadowed = <String>[];
  final duplicateEssentials = <String, List<String>>{};
  final globalEssential = <String, String>{};

  for (final path in files) {
    final root = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final themes = (root['themes'] as List? ?? []).cast<Map<String, dynamic>>();
    for (final theme in themes) {
      final themeId = theme['id'] as String;
      final themeKo = theme['name_ko'] as String? ?? themeId;
      final groups = (theme['groups'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (groups.isEmpty) continue;

      final earlierRefs = <String, ({String role, String owner})>{};

      for (final g in groups) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        final essential = (ess['en'] as String).toLowerCase();

        final globalKey = '$themeId::$essential';
        duplicateEssentials.putIfAbsent(essential, () => []).add(themeId);

        final prevGlobal = globalEssential[essential];
        if (prevGlobal != null && prevGlobal != themeId) {
          shadowed.add(
            '[전역 essential 중복] $essential — $prevGlobal vs $themeId',
          );
        }
        globalEssential[essential] = themeId;

        if (earlierRefs.containsKey(essential)) {
          final ref = earlierRefs[essential]!;
          shadowed.add(
            '[$themeKo] $essential — essential 그룹보다 앞선 '
            '${ref.owner} 그룹 ${ref.role}에 먼저 등장 (comfort 유형)',
          );
        }

        for (final s in (g['synonyms'] as List? ?? [])) {
          final en = ((s as Map)['en'] as String).toLowerCase();
          earlierRefs.putIfAbsent(en, () => (role: '유의어', owner: essential));
        }
        for (final a in (g['antonyms'] as List? ?? [])) {
          final en = ((a as Map)['en'] as String).toLowerCase();
          earlierRefs.putIfAbsent(en, () => (role: '반의어', owner: essential));
        }
      }
    }
  }

  final crossTheme = duplicateEssentials.entries
      .where((e) => e.value.toSet().length > 1)
      .map((e) => '${e.key}: ${e.value.join(', ')}')
      .toList();

  final out = StringBuffer()
    ..writeln('=== 그룹 조회 충돌 감사 ===')
    ..writeln('essential-shadowed (comfort 유형): ${shadowed.length}')
    ..writeln('전역 essential 중복 테마: ${crossTheme.length}')
    ..writeln();

  if (shadowed.isNotEmpty) {
    out.writeln('-- essential-shadowed --');
    for (final line in shadowed) {
      out.writeln('  - $line');
    }
    out.writeln();
  }

  if (crossTheme.isNotEmpty) {
    out.writeln('-- 전역 essential 중복 (테마별 groupFor 사용 권장) --');
    for (final line in crossTheme.take(40)) {
      out.writeln('  - $line');
    }
    if (crossTheme.length > 40) {
      out.writeln('  ... 외 ${crossTheme.length - 40}건');
    }
  }

  final reportPath = 'tool/_group_lookup_collision_audit.txt';
  File(reportPath).writeAsStringSync(out.toString());
  print(out);
  print('Wrote $reportPath');
}