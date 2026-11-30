import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_problem_guidelines.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

/// 중등 전치사 단어장 구조·적절성 검토
void main() {
  late Map<String, dynamic> root;
  late List<Map<String, dynamic>> themes;

  setUpAll(() {
    final file = File('assets/words/middle_prepositions.json');
    expect(file.existsSync(), isTrue, reason: 'middle_prepositions.json missing');
    root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    themes = (root['themes'] as List).cast<Map<String, dynamic>>();
  });

  test('3 themes: place / movement / time-relation', () {
    expect(themes.length, 3);
    expect(
      themes.map((t) => t['id']).toList(),
      [
        WordProblemGuidelines.prepositionPlaceThemeId,
        WordProblemGuidelines.prepositionMovementThemeId,
        WordProblemGuidelines.prepositionTimeRelationThemeId,
      ],
    );
    for (final t in themes) {
      expect(t['grade'], 'middle');
      expect(t['quiz_type'], 'cloze_handwriting');
      expect(t['pos'], 'preposition');
      expect(t['default_pos'], 'preposition');
    }
  });

  test('each theme has matching words + groups with cloze blanks', () {
    for (final t in themes) {
      final words = (t['words'] as List).cast<Map<String, dynamic>>();
      final groups = (t['groups'] as List).cast<Map<String, dynamic>>();
      expect(words.length, groups.length, reason: t['id'] as String);
      expect(words.length, greaterThanOrEqualTo(8), reason: t['id'] as String);

      final wordEns =
          words.map((w) => (w['en'] as String).toLowerCase()).toSet();
      for (final g in groups) {
        final ess = g['essential'] as Map<String, dynamic>;
        final en = ess['en'] as String;
        expect(wordEns.contains(en.toLowerCase()), isTrue, reason: en);

        final cloze = WordClozeData.fromJson(
          (g['cloze'] as Map).cast<String, dynamic>(),
        );
        expect(cloze.sentence.contains('_____'), isTrue, reason: en);
        expect(cloze.blankForm.trim().isNotEmpty, isTrue, reason: en);
        expect(cloze.exampleKo.trim().isNotEmpty, isTrue, reason: en);
        expect(cloze.agreement.wordClass, 'preposition');

        final filled = cloze.sentence.replaceFirst('_____', cloze.blankForm);
        final main = g['mainExample'] as String;
        expect(
          filled.toLowerCase(),
          main.toLowerCase(),
          reason: '${t['id']}: $en\nfilled=$filled\nmain=$main',
        );
      }
    }
  });

  test('priority is 1–3 and pos is preposition', () {
    for (final t in themes) {
      for (final w in (t['words'] as List).cast<Map<String, dynamic>>()) {
        expect(w['pos'], 'preposition');
        final p = w['priority'] as int;
        expect(p, inInclusiveRange(1, 3), reason: w['en'] as String);
      }
    }
  });

  test('core middle-school prepositions are covered', () {
    final all = <String>{};
    for (final t in themes) {
      for (final g in (t['groups'] as List).cast<Map<String, dynamic>>()) {
        final ess = g['essential'] as Map<String, dynamic>;
        all.add((ess['en'] as String).toLowerCase());
      }
    }
    for (final must in [
      'in',
      'on',
      'at',
      'under',
      'between',
      'among',
      'to',
      'from',
      'into',
      'through',
      'across',
      'for',
      'during',
      'until',
      'by',
      'with',
      'without',
      'about',
      'of',
      'despite',
    ]) {
      expect(all.contains(must), isTrue, reason: 'missing $must');
    }
  });

  test('parsed as WordTheme with cloze groups', () {
    for (final t in themes) {
      final groups = (t['groups'] as List).map((gg) {
        final g = gg as Map<String, dynamic>;
        final ess = g['essential'] as Map<String, dynamic>;
        return WordGroup(
          essentialEn: ess['en'] as String,
          essentialKo: ess['ko'] as String,
          synonyms: const [],
          antonyms: const [],
          mainExample: g['mainExample'] as String? ?? '',
          difference: g['difference'] as String? ?? '',
          exampleKo: g['example_ko'] as String?,
          cloze: WordClozeData.fromJson(
            (g['cloze'] as Map).cast<String, dynamic>(),
          ),
        );
      }).toList();

      final theme = WordTheme(
        id: t['id'] as String,
        gradeBand: GradeBand.middle,
        nameKo: t['name_ko'] as String,
        nameEn: t['name_en'] as String,
        words: const [],
        groups: groups,
        quizType: WordQuizType.clozeHandwriting,
        subtitleKo: t['subtitle_ko'] as String?,
        themePos: 'preposition',
      );
      expect(theme.isClozeHandwriting, isTrue);
      expect(theme.groups.every((g) => g.cloze != null), isTrue);
    }
  });

  test('file concept intro explains preposition vs adverb', () {
    expect(root['concept_intro'], isA<Map>());
    final intro = (root['concept_intro'] as Map).cast<String, dynamic>();
    expect(intro['form'] as String, contains('전치사'));
    expect(intro['note_ko'] as String, contains('부사'));
    expect(intro['note_ko'] as String, contains('명사'));
  });

  test('about and around glosses stay prepositional', () {
    for (final t in themes) {
      for (final w in (t['words'] as List).cast<Map<String, dynamic>>()) {
        final en = (w['en'] as String).toLowerCase();
        final ko = w['ko'] as String;
        if (en == 'about') {
          expect(ko, isNot(contains('대략')), reason: 'about adverb sense mixed');
        }
        if (en == 'around') {
          expect(ko, isNot(contains('여기저기')), reason: 'around adverb sense mixed');
        }
      }
    }
  });
}
