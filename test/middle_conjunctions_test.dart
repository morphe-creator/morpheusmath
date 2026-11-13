import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_problem_guidelines.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

/// 중등 접속사 단어장 구조·적절성 검토
void main() {
  late Map<String, dynamic> root;
  late List<Map<String, dynamic>> themes;

  setUpAll(() {
    final file = File('assets/words/middle_conjunctions.json');
    expect(file.existsSync(), isTrue, reason: 'middle_conjunctions.json missing');
    root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    themes = (root['themes'] as List).cast<Map<String, dynamic>>();
  });

  test('4 themes: coordinating / time-condition / reason-concession / conjunctive adverb', () {
    expect(themes.length, 4);
    expect(
      themes.map((t) => t['id']).toList(),
      [
        WordProblemGuidelines.conjunctionCoordinatingThemeId,
        WordProblemGuidelines.conjunctionTimeConditionThemeId,
        WordProblemGuidelines.conjunctionReasonConcessionThemeId,
        WordProblemGuidelines.conjunctiveAdverbThemeId,
      ],
    );
    for (final t in themes) {
      expect(t['grade'], 'middle');
      expect(t['quiz_type'], 'cloze_handwriting');
      final isAdv = t['id'] == WordProblemGuidelines.conjunctiveAdverbThemeId;
      expect(t['pos'], isAdv ? 'adverb' : 'conjunction');
      expect(t['default_pos'], isAdv ? 'adverb' : 'conjunction');
    }
  });

  test('each theme has matching words + groups with cloze blanks', () {
    for (final t in themes) {
      final words = (t['words'] as List).cast<Map<String, dynamic>>();
      final groups = (t['groups'] as List).cast<Map<String, dynamic>>();
      expect(words.length, groups.length, reason: t['id'] as String);
      expect(words.length, greaterThanOrEqualTo(8), reason: t['id'] as String);
      final isAdv =
          t['id'] == WordProblemGuidelines.conjunctiveAdverbThemeId;

      final wordEns = words.map((w) => (w['en'] as String).toLowerCase()).toSet();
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
        expect(
          cloze.agreement.wordClass,
          isAdv ? 'adverb' : 'conjunction',
          reason: en,
        );

        // blank_form (case-insensitive) must fit the full example when inserted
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

  test('priority is 1–3 and pos is conjunction or adverb', () {
    for (final t in themes) {
      final isAdv =
          t['id'] == WordProblemGuidelines.conjunctiveAdverbThemeId;
      for (final w in (t['words'] as List).cast<Map<String, dynamic>>()) {
        expect(w['pos'], isAdv ? 'adverb' : 'conjunction');
        final p = w['priority'] as int;
        expect(p, inInclusiveRange(1, 3), reason: w['en'] as String);
      }
    }
  });

  test('core middle-school conjunctions are covered', () {
    final all = <String>{};
    for (final t in themes) {
      for (final g in (t['groups'] as List).cast<Map<String, dynamic>>()) {
        final ess = g['essential'] as Map<String, dynamic>;
        all.add((ess['en'] as String).toLowerCase());
      }
    }
    // 핵심 등위·종속 + 접속부사
    for (final must in [
      'and',
      'but',
      'or',
      'so',
      'because',
      'if',
      'when',
      'while',
      'before',
      'after',
      'until',
      'although',
      'unless',
      'whether',
      'however',
      'therefore',
      'moreover',
      'nevertheless',
      'otherwise',
      'instead',
    ]) {
      expect(all.contains(must), isTrue, reason: 'missing $must');
    }
  });

  test('conjunctive adverb theme uses semicolon + comma pattern', () {
    final adv = themes.firstWhere(
      (t) => t['id'] == WordProblemGuidelines.conjunctiveAdverbThemeId,
    );
    final groups = (adv['groups'] as List).cast<Map<String, dynamic>>();
    expect(groups.length, greaterThanOrEqualTo(12));
    for (final g in groups) {
      final cloze = g['cloze'] as Map<String, dynamic>;
      final sentence = cloze['sentence'] as String;
      final blank = cloze['blank_form'] as String;
      expect(sentence.contains('_____'), isTrue, reason: blank);
      // 접속부사 전형적인 "; _____, " 패턴
      expect(
        sentence.contains('; _____,'),
        isTrue,
        reason: blank,
      );
      final agr = cloze['agreement'] as Map<String, dynamic>;
      expect(agr['word_class'], 'adverb');
      expect(agr['usage'], 'conjunctive');
    }
  });

  test('구어 표현은 푼 뒤 해석 노트에 있고, 드문 비유 예문은 없다', () {
    final conj = themes.where((t) => t['pos'] == 'conjunction').toList();
    final blob = jsonEncode(conj).toLowerCase();
    for (final banned in [
      'water balloons',
      'philosophers',
      'like company',
      'raised eyebrows',
      'secret handshake',
      'startled rabbits',
      'history will remember',
      'monday won',
      'laughed back',
      'will sulk',
      'science fair',
    ]) {
      expect(blob.contains(banned), isFalse, reason: banned);
    }

    String noteFor(String en) {
      for (final t in conj) {
        for (final g in (t['groups'] as List).cast<Map<String, dynamic>>()) {
          final ess = g['essential'] as Map<String, dynamic>;
          if ((ess['en'] as String).toLowerCase() == en) {
            return (g['colloquial_ko'] as String? ?? '').trim();
          }
        }
      }
      fail('missing conjunction $en');
    }

    expect(noteFor('yet'), contains('못 들은 척'));
    expect(noteFor('so'), contains('끊기'));
    expect(noteFor('when'), contains('한눈'));
    expect(noteFor('while'), contains('충전'));
    expect(noteFor('once'), contains('쿠키'));
    expect(noteFor('whenever'), contains('체육'));
    expect(noteFor('as soon as'), contains('안도'));
    expect(noteFor('since'), contains('떨어'));
    expect(noteFor('whether'), contains('세계 정복'));
    expect(noteFor('so that'), contains('알아듣'));
    expect(noteFor('because'), isEmpty);
    expect(noteFor('for'), isEmpty);

    for (final t in conj) {
      final words = (t['words'] as List).cast<Map<String, dynamic>>();
      final byEn = {
        for (final w in words) (w['en'] as String).toLowerCase(): w,
      };
      for (final g in (t['groups'] as List).cast<Map<String, dynamic>>()) {
        final en = ((g['essential'] as Map)['en'] as String).toLowerCase();
        final word = byEn[en]!;
        final main = g['mainExample'] as String;
        expect(
          (word['example_en'] as String).toLowerCase(),
          main.toLowerCase(),
          reason: en,
        );
        expect(word['example_ko'], g['example_ko'], reason: en);
        final cloze = g['cloze'] as Map<String, dynamic>;
        expect(cloze['example_ko'], g['example_ko'], reason: en);
      }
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
        themePos: 'conjunction',
      );
      expect(theme.isClozeHandwriting, isTrue);
      expect(theme.groups.every((g) => g.cloze != null), isTrue);
    }
  });
}
