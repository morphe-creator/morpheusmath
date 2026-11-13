// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() {
  final suffixFiles = Directory('assets/words')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('_suffix.json'))
      .toList();
  final prefixFiles = Directory('assets/words')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('_prefix.json'))
      .toList();

  final suffixWords = <String, String>{};
  final prefixWords = <String, String>{};
  final suffixDup = <String, List<String>>{};

  for (final f in suffixFiles) {
    final id = _themeId(f);
    for (final en in _words(f)) {
      suffixDup.putIfAbsent(en, () => []).add(id);
      suffixWords[en] = id;
    }
  }
  for (final f in prefixFiles) {
    final id = _themeId(f);
    for (final en in _words(f)) {
      prefixWords[en] = id;
    }
  }

  print('=== 접미어 감사 ===');
  print('접미어 테마: ${suffixFiles.length}개, 단어: ${suffixWords.length}');

  final intraDup = suffixDup.entries.where((e) => e.value.length > 1).toList();
  print('\n접미어 테마 간 중복: ${intraDup.isEmpty ? "없음" : intraDup.length}');
  for (final d in intraDup) {
    print('  ${d.key}: ${d.value.join(", ")}');
  }

  final cross = <String>[];
  for (final e in suffixWords.entries) {
    if (prefixWords.containsKey(e.key)) {
      cross.add('${e.key}: suffix=${e.value}, prefix=${prefixWords[e.key]}');
    }
  }
  print('\n접두어·접미어 교차 중복: ${cross.isEmpty ? "없음" : cross.length}');
  for (final c in cross.take(30)) {
    print('  $c');
  }
  if (cross.length > 30) print('  ... 외 ${cross.length - 30}건');

  print('\n테마별 단어 수:');
  final byTheme = <String, int>{};
  for (final e in suffixWords.entries) {
    byTheme[e.value] = (byTheme[e.value] ?? 0) + 1;
  }
  for (final id in byTheme.keys.toList()..sort()) {
    print('  $id: ${byTheme[id]}');
  }
}

String _themeId(File f) {
  final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  return (json['themes'] as List).first['id'] as String;
}

List<String> _words(File f) {
  final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  final words = (json['themes'] as List).first['words'] as List;
  return words.map((w) => (w as Map)['en'] as String).toList();
}