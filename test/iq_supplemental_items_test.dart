import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_item_bank.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_supplemental_items.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_appear.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_question_view.dart';

String _visible(IqGlyph glyph) => iqGlyphAppearKey(glyph);

void main() {
  test('48 distinct authored scenario-variants all enter the active bank', () {
    final all = IqSupplementalItems.all;
    expect(all.length, 48);
    expect(all.map((e) => e.id).toSet().length, 48);
    expect(all.map((e) => e.puzzleKey).toSet().length, 48);
    final counts = IqItemBank.countsTable();
    final total = counts.values.reduce((a, b) => a + b);
    // ignore: avoid_print
    print(
      'Revised active IQ bank: $total; by type: ${IqItemBank.sourceCounts()}',
    );
    for (final item in all) {
      expect(item.choices.length, 4);
      expect(iqHasDuplicateChoices(item), isFalse, reason: item.id);
      expect(
        IqItemBank.itemsFor(
          item.typeId,
          item.difficulty,
        ).any((e) => e.id == item.id),
        isTrue,
        reason: item.id,
      );
      expect(counts['${item.typeId}-${item.difficulty}'], 44);
      for (var i = 0; i < 4; i++) {
        final moved = item.withAnswerAt(i);
        expect(moved.answerIndex, i);
        expect(
          iqChoiceAppearKeys(moved)[i],
          iqChoiceAppearKeys(item)[item.answerIndex],
        );
      }
    }
  });
  test('solve all supplements from printed cues and displayed precedents', () {
    for (final item in IqSupplementalItems.all) {
      final d = item.difficulty;
      final v = item.visual?.cells;
      final keys = iqChoiceAppearKeys(item);
      if (item.typeId == 'number_rule') {
        final pairs = RegExp(
          r'\((\d+), (\d+)\) → (\d+|□)',
        ).allMatches(item.stem).toList();
        expect(pairs.length, 3);
        for (final pair in pairs) {
          final a = int.parse(pair[1]!);
          final b = int.parse(pair[2]!);
          final expected = switch (d) {
            6 => (a - 1) * b + a,
            7 => a * a - b * b,
            _ => a * (a + b) - b * b,
          };
          if (pair[3] == '□') {
            expect(
              item.choices.where((x) => x == '$expected').length,
              1,
              reason: item.id,
            );
            expect(
              item.choices[item.answerIndex],
              '$expected',
              reason: item.id,
            );
          } else {
            expect(int.parse(pair[3]!), expected, reason: item.id);
          }
        }
      } else if (item.typeId == 'matrix') {
        for (var row = 0; row < 3; row++) {
          final left = v![row * 3]!, mid = v[row * 3 + 1]!;
          final dotCount = [left, mid].where((g) => g.mark != 0).length;
          final expected = IqGlyph(
            shape: d == 8 && left.mark == 0 ? mid.shape : left.shape,
            fill: d == 8 && mid.mark != 0 ? left.fill : mid.fill,
            mark:
                (d == 6
                    ? dotCount >= 1
                    : d == 7
                    ? dotCount == 1
                    : dotCount == 2)
                ? 1
                : 0,
          );
          final actual = row < 2
              ? v[row * 3 + 2]!
              : item.choiceVisuals![item.answerIndex]!.cells.single!;
          expect(_visible(actual), _visible(expected), reason: item.id);
        }
      } else if (item.typeId == 'series') {
        final odd = [v![0]!, v[2]!, v[4]!];
        final firstTurn = (odd[1].turns - odd[0].turns) % 4;
        final secondTurn = (odd[2].turns - odd[1].turns) % 4;
        if (d < 8) {
          expect(firstTurn, secondTurn, reason: item.id);
        } else {
          expect([firstTurn, secondTurn], [1, 2], reason: item.id);
        }
        final next = IqGlyph(
          shape: odd.last.shape,
          fill: odd.last.fill,
          turns: (odd.last.turns + firstTurn) % 4,
          mark: odd[1].mark,
        );
        expect(
          _visible(item.choiceVisuals![item.answerIndex]!.cells.single!),
          _visible(next),
          reason: item.id,
        );
      } else {
        // Enumerate transformations and retain only those fitting both examples.
        final predicted = <String>{};
        for (var rotation = 0; rotation < 4; rotation++) {
          for (final mirror in [false, true]) {
            for (final flipDot in [false, true]) {
              IqGlyph apply(IqGlyph g) => IqGlyph(
                shape: g.shape,
                fill: g.fill,
                turns: (g.turns + rotation) % 4,
                mirrored: mirror,
                mark: flipDot ? 1 - g.mark : g.mark,
              );
              if (_visible(apply(v![0]!)) == _visible(v[1]!) &&
                  _visible(apply(v[2]!)) == _visible(v[3]!)) {
                predicted.add(_visible(apply(v[4]!)));
              }
            }
          }
        }
        expect(predicted, {
          _visible(item.choiceVisuals![item.answerIndex]!.cells.single!),
        }, reason: item.id);
      }
      expect(keys.toSet().length, 4, reason: item.id);
    }
  });
  testWidgets(
    'new longest stem and 7-cell board fit in landscape and portrait',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final matrix = IqSupplementalItems.all.firstWhere(
        (x) => x.typeId == 'matrix' && x.difficulty == 8,
      );
      final series = IqSupplementalItems.all.firstWhere(
        (x) => x.typeId == 'series' && x.difficulty == 8,
      );
      for (final size in [
        const Size(1024, 480),
        const Size(760, 360),
        const Size(390, 800),
      ]) {
        await tester.binding.setSurfaceSize(size);
        for (final item in [matrix, series]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: IqQuestionView(item: item, onPick: (_) {}),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final key in [
            'iq-question-stem',
            'iq-choice-0',
            'iq-choice-3',
          ]) {
            final rect = tester.getRect(find.byKey(ValueKey(key)));
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.bottom, lessThanOrEqualTo(size.height));
          }
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
