import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled expansion has unique IDs, valid paths and progressive words',
    () async {
      final catalog = await SecondLanguageRepository().loadCatalog();
      expect(catalog.kanaUnits.where((u) => u.isReady).length, 24);
      expect(
        catalog.kanaUnits
            .where((u) => u.isReady)
            .fold<int>(0, (n, u) => n + u.characters.length),
        125,
      );
      expect(catalog.kanjiUnits.where((u) => u.isReady).length, 32);
      expect(catalog.vocabUnits.where((u) => u.isReady).length, 22);
      final practice = catalog.jlptTracks.where((t) => t.isReady);
      expect(practice.length, 18);
      expect(practice.map((t) => t.level).toSet().toList(), [
        'N5',
        'N4',
        'N3',
        'N2',
        'N1',
      ]);
      expect(practice.first.id, 'jlpt_n5');
      expect(practice.fold<int>(0, (n, t) => n + t.questions.length), 229);

      final ids = <String>{};
      final allQuestionIds = <String>{};
      final kanaGlyphs = <KanaScript, Set<String>>{};
      final kanjiGlyphs = <String>{};

      void id(String value) {
        expect(value, isNotEmpty);
        expect(ids.add(value), isTrue, reason: 'duplicate $value');
      }

      void strokes(Iterable<StrokeGuide> guides, String glyph) {
        expect(guides, isNotEmpty, reason: glyph);
        for (final stroke in guides) {
          expect(stroke.points.length, greaterThanOrEqualTo(2), reason: glyph);
          for (final point in stroke.points) {
            expect(point.dx, inInclusiveRange(0.0, 1.0), reason: glyph);
            expect(point.dy, inInclusiveRange(0.0, 1.0), reason: glyph);
          }
        }
      }

      void questions(List<ReadingQuizItem> items) {
        for (final item in items) {
          expect(item.id, isNotEmpty);
          expect(allQuestionIds.add(item.id), isTrue, reason: item.id);
          expect(item.choices.toSet().length, 4, reason: item.id);
          expect(item.choices.length, 4, reason: item.id);
          expect(item.correctIndex, inInclusiveRange(0, 3), reason: item.id);
          expect(item.explanation.trim(), isNotEmpty, reason: item.id);
        }
      }

      for (final unit in catalog.kanaUnits.where((u) => u.isReady)) {
        id(unit.id);
        final seen = kanaGlyphs.putIfAbsent(unit.script, () => <String>{});
        for (final character in unit.characters) {
          id(character.id);
          expect(character.rowId, unit.id);
          expect(seen.add(character.char), isTrue, reason: character.char);
          expect(character.mnemonic, isNotEmpty, reason: character.char);
          strokes(character.strokes, character.char);
        }
        // A small kana appearing inside the unit's taught combination is eligible
        // wherever that whole combination appears. Standalone marks must appear
        // as their own taught glyph before examples use them.
        final permitted = seen.toList()
          ..sort((a, b) => b.length.compareTo(a.length));
        for (final w in [
          ...unit.reviewWords,
          for (final c in unit.characters) ...c.examples,
        ]) {
          var rest = w.word;
          while (rest.isNotEmpty) {
            final token = permitted.where(rest.startsWith).firstOrNull;
            expect(token, isNotNull, reason: '${unit.id}: ${w.word} → $rest');
            rest = rest.substring(token!.length);
          }
        }
        questions(unit.questions);
        final boss = SecondLanguageRepository.buildKanaBossQuiz(unit);
        if (unit.reviewWords.length >= 4) {
          expect(boss, isNotEmpty, reason: unit.id);
          questions(boss);
        }
      }
      for (final unit in catalog.kanjiUnits.where((u) => u.isReady)) {
        id(unit.id);
        expect(unit.entries.length, 5, reason: unit.id);
        for (final entry in unit.entries) {
          id(entry.id);
          expect(kanjiGlyphs.add(entry.char), isTrue, reason: entry.char);
          expect(entry.koreanHunEum, isNotEmpty, reason: entry.char);
          expect(entry.radical, isNotEmpty, reason: entry.char);
          expect(
            entry.onyomi.isNotEmpty || entry.kunyomi.isNotEmpty,
            isTrue,
            reason: entry.char,
          );
          expect(entry.japaneseExamples, isNotEmpty, reason: entry.char);
          strokes(entry.strokes, entry.char);
        }
      }
      for (final unit in catalog.vocabUnits.where((u) => u.isReady)) {
        id(unit.id);
        expect(unit.words, isNotEmpty, reason: unit.id);
        if (unit.id.startsWith('school_')) {
          expect(
            unit.questions.length,
            greaterThanOrEqualTo(8),
            reason: unit.id,
          );
          expect(unit.words.length, inInclusiveRange(8, 10), reason: unit.id);
          expect(
            unit.conceptCards.length,
            inInclusiveRange(3, 5),
            reason: unit.id,
          );
        }
        questions(unit.questions);
      }
      for (final track in catalog.jlptTracks.where((t) => t.isReady)) {
        id(track.id);
        expect(track.questions, isNotEmpty, reason: track.id);
        for (final item in track.questions.where((i) => i.isListening)) {
          expect(item.ttsText?.trim(), isNotEmpty, reason: item.id);
          expect(item.prompt.contains(item.ttsText!), isFalse, reason: item.id);
        }
        questions(track.questions);
      }
    },
  );

  test(
    'authored and generated answer slots are balanced and not cyclic',
    () async {
      final catalog = await SecondLanguageRepository().loadCatalog();
      final authored = [
        for (final unit in catalog.kanaUnits) unit.questions,
        for (final unit in catalog.vocabUnits) unit.questions,
        for (final track in catalog.jlptTracks) track.questions,
      ];
      final counts = List<int>.filled(4, 0);
      var authoredCount = 0;
      for (final set in authored) {
        _expectNoRotation(set);
        for (final q in set) {
          counts[q.correctIndex]++;
          authoredCount++;
        }
      }
      expect(authoredCount, 415);
      expect(
        counts.reduce((a, b) => a > b ? a : b) -
            counts.reduce((a, b) => a < b ? a : b),
        lessThanOrEqualTo(2),
      );
      for (final set in [
        for (final u in catalog.kanaUnits)
          SecondLanguageRepository.buildKanaQuiz(u),
        for (final u in catalog.kanaUnits)
          SecondLanguageRepository.buildKanaBossQuiz(u),
        for (final u in catalog.kanjiUnits)
          SecondLanguageRepository.buildKanjiQuiz(u),
      ]) {
        _expectNoRotation(set);
        if (set.isEmpty) continue;
        final perSize = <int, List<int>>{};
        for (final q in set) {
          final slots = perSize.putIfAbsent(
            q.choices.length,
            () => List.filled(q.choices.length, 0),
          );
          slots[q.correctIndex]++;
        }
        for (final slots in perSize.values) {
          slots.sort();
          expect(slots.last - slots.first, lessThanOrEqualTo(1));
        }
      }
      final numbers = catalog.vocabUnits.where(
        (unit) => RegExp(r'^vocab_numbers_[2-5]$').hasMatch(unit.id),
      );
      expect(numbers.length, 4);
      for (final unit in numbers) {
        expect(unit.questions.length, 5, reason: unit.id);
        expect(
          unit.questions.where((q) => q.isListening).length,
          2,
          reason: unit.id,
        );
      }
      expect(catalog.kanaUnits.expand((u) => u.comparisonCards).length, 10);
    },
  );
}

void _expectNoRotation(List<ReadingQuizItem> set) {
  // Reject any four successive four-choice questions that march through
  // all answer positions in the same direction (e.g. 1,2,3,4 or 3,2,1,4).
  for (var i = 0; i + 3 < set.length; i++) {
    final window = set.sublist(i, i + 4);
    if (window.any((q) => q.choices.length != 4)) continue;
    final first = window.first.correctIndex;
    for (final step in [1, 3]) {
      expect(
        List.generate(4, (p) => (first + p * step) % 4),
        isNot(window.map((q) => q.correctIndex).toList()),
        reason: window.map((q) => q.id).join(', '),
      );
    }
  }
}
