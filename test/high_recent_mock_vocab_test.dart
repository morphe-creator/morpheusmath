import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('최근 2년 고등 모의고사 어휘 목록은 학년별 회차와 중복을 보장한다', () {
    final file = File('assets/words/high_recent_mock_2025_2026.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final themes = (data['themes'] as List).cast<Map<String, dynamic>>();

    expect(themes.length, greaterThanOrEqualTo(10));
    expect(themes.map((theme) => theme['id']).toSet().length, themes.length);

    final grades = <String, int>{};
    var totalWords = 0;
    for (final theme in themes) {
      final id = theme['id'] as String;
      expect(id, matches(RegExp(r'^H[123]\.RECENT\.(2025|2026)\.\d{2}$')));
      final words = (theme['words'] as List).cast<Map<String, dynamic>>();
      expect(words.length, greaterThanOrEqualTo(8));
      final english = words.map((word) => (word['en'] as String).toLowerCase());
      expect(english.toSet().length, english.length);
      grades.update(
        id.substring(0, 2),
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      totalWords += words.length;
    }

    expect(grades['H1'], greaterThanOrEqualTo(5));
    expect(grades['H2'], greaterThanOrEqualTo(4));
    expect(grades['H3'], greaterThanOrEqualTo(1));
    expect(totalWords, greaterThanOrEqualTo(500));
  });

  test('고3 2026년 9월 모의평가 어휘는 전 범위를 충분히 다룬다', () {
    final file = File('assets/words/high_recent_mock_2025_2026.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final themes = (data['themes'] as List).cast<Map<String, dynamic>>();
    final theme = themes.singleWhere(
      (item) => item['id'] == 'H3.RECENT.2026.09',
    );
    final words = (theme['words'] as List).cast<Map<String, dynamic>>();
    final byEnglish = <String, Map<String, dynamic>>{
      for (final word in words) (word['en'] as String).toLowerCase(): word,
    };
    final normalizedKorean = words
        .map((word) => (word['ko'] as String).trim().toLowerCase())
        .toSet();

    expect(theme['source_url'], contains('ebsi.co.kr'));
    expect(theme['subtitle_ko'], contains('18~45번'));
    expect(words.length, greaterThanOrEqualTo(250));
    expect(byEnglish.length, words.length);
    expect(
      normalizedKorean.length,
      words.length,
      reason: '같은 한국어 뜻이 둘 이상의 영단어 정답으로 겹치면 안 된다.',
    );

    const representativeVocabulary = <String>{
      'graduation ceremony',
      'lifelong learning',
      'autocomplete',
      'hold a mirror up to',
      'preconception',
      'flexitarian',
      'honorary academy award',
      'empathy',
      'keep in check',
      'sense of orientation',
      'at the expense of',
      'atlantic salmon',
      'biodiversity',
      'footcandle',
      'yield to',
      'have something in common',
    };
    expect(byEnglish.keys, containsAll(representativeVocabulary));

    const invalidTokens = <String>{
      'jane whittmore',
      'steve carter',
      'newstar',
      'rcq',
    };
    expect(byEnglish.keys.where(invalidTokens.contains), isEmpty);

    for (final word in words) {
      final english = (word['en'] as String).trim();
      final korean = (word['ko'] as String).trim();
      expect(english, isNotEmpty);
      expect(korean, isNotEmpty, reason: english);
      expect(english.endsWith('('), isFalse, reason: english);
      expect(RegExp(r'\s\d+$').hasMatch(english), isFalse, reason: english);
      expect(english.contains('~'), isFalse, reason: english);
      expect(english.contains('...'), isFalse, reason: english);
      expect(word['priority'], 1, reason: english);
    }
  });
}
