// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

void main() {
  final path = 'assets/words/elementary_words.json';
  final root =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  final sourceThemes = (root['themes'] as List).cast<Map<String, dynamic>>();
  final themes = <Map<String, dynamic>>[];
  final seenIds = <String>{};

  for (final theme in sourceThemes) {
    if (theme['grade'] == 'high') continue;
    if ((theme['id'] as String).startsWith('middle_required_review_')) {
      continue;
    }
    final converted = _convertTheme(theme);
    final id = converted['id'] as String;
    if (!seenIds.add(id)) continue;
    themes.add(converted);
  }

  themes.addAll(_reviewThemes(themes));

  File(path).writeAsStringSync(
    const JsonEncoder.withIndent(
      '  ',
    ).convert({'description': '교육청 중등 필수 영단어 테마형 단어장', 'themes': themes}),
  );

  final total = themes.fold<int>(
    0,
    (sum, theme) => sum + (theme['words'] as List).length,
  );
  print('generated ${themes.length} middle themes / $total words');
}

List<Map<String, dynamic>> _reviewThemes(List<Map<String, dynamic>> themes) {
  final unique = <String, Map<String, dynamic>>{};
  for (final theme in themes) {
    for (final word in (theme['words'] as List).cast<Map<String, dynamic>>()) {
      unique.putIfAbsent(
        (word['en'] as String).toLowerCase(),
        () => {'en': word['en'], 'ko': word['ko']},
      );
    }
  }
  final words = unique.values.toList();
  const chunkSize = 40;
  return [
    for (var i = 0; i < 4 && i * chunkSize < words.length; i++)
      {
        'id': 'middle_required_review_${(i + 1).toString().padLeft(2, '0')}',
        'grade': 'middle',
        'name_ko': '중등 필수 · 핵심 복습 ${i + 1}',
        'name_en': 'Middle Essential · Core Review ${i + 1}',
        'words': words.skip(i * chunkSize).take(chunkSize).toList(),
      },
  ];
}

Map<String, dynamic> _convertTheme(Map<String, dynamic> theme) {
  final rawId = theme['id'] as String;
  final words = (theme['words'] as List).cast<Map<String, dynamic>>();
  final convertedId = _themeId(rawId);
  final (nameKo, nameEn) = _themeNames(theme);
  return {
    'id': convertedId,
    'grade': 'middle',
    'name_ko': nameKo,
    'name_en': nameEn,
    'words': words.map((word) => {'en': word['en'], 'ko': word['ko']}).toList(),
  };
}

String _themeId(String rawId) {
  if (rawId.startsWith('middle_required_')) return rawId;
  if (rawId.startsWith('abr_day_')) {
    return rawId.replaceFirst('abr_day_', 'middle_required_set_');
  }
  if (rawId.startsWith('abr_')) {
    return rawId.replaceFirst('abr_', 'middle_required_core_');
  }
  if (rawId.startsWith('middle_')) {
    return rawId.replaceFirst('middle_', 'middle_required_');
  }
  return 'middle_required_$rawId';
}

(String, String) _themeNames(Map<String, dynamic> theme) {
  final rawId = theme['id'] as String;
  final rawKo = theme['name_ko'] as String;
  final rawEn = theme['name_en'] as String;

  if (rawKo.startsWith('중등 필수')) {
    return (rawKo, rawEn);
  }

  if (rawId.startsWith('abr_day_')) {
    final day = RegExp(r'(\d+)$').firstMatch(rawId)?.group(1) ?? '';
    return ('중등 필수 실전 $day', 'Middle Essential Practice $day');
  }

  final ko = rawKo
      .replaceFirst(RegExp(r'^ABR\s*·\s*'), '')
      .replaceFirst(RegExp(r'^ABR\s+'), '');
  final en = rawEn
      .replaceFirst(RegExp(r'^ABR\s*·\s*'), '')
      .replaceFirst(RegExp(r'^ABR\s+'), '');
  return ('중등 필수 · $ko', 'Middle Essential · $en');
}
