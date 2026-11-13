import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/middle_grammar_theme_utils.dart';
import 'package:morpheusmath/features/word_training/domain/middle_time_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('timeThemeExampleLabel maps middle_time theme', () {
    expect(timeThemeExampleLabel(middleTimeThemeId), '시간 예문');
    expect(grammarThemeExampleLabel(middleTimeThemeId), '시간 예문');
  });

  test('middle_time theme includes core time vocabulary', () async {
    final raw = await rootBundle.loadString('assets/words/middle_words.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final themes = (json['themes'] as List).cast<Map<String, dynamic>>();
    final theme = themes.firstWhere((t) => t['id'] == middleTimeThemeId);
    final words = (theme['words'] as List).cast<Map<String, dynamic>>();
    final enSet = words.map((w) => (w['en'] as String).toLowerCase()).toSet();

    expect(words.length, greaterThanOrEqualTo(50));
    for (final required in [
      'today',
      'yesterday',
      'tomorrow',
      'month',
      'year',
      'week',
      'january',
      'december',
      'monday',
      'sunday',
    ]) {
      expect(enSet, contains(required));
    }

    for (final word in words) {
      expect((word['example_en'] as String).trim(), isNotEmpty);
      expect((word['example_ko'] as String).trim(), isNotEmpty);
    }
  });
}