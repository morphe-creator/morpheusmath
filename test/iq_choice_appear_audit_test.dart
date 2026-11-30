import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/data/generators/iq_generators.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_curated_items.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_item_bank.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_appear.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';

const _sweepSeeds = 1000;

class _DupStats {
  int items = 0;
  int dups = 0;
  int hidden = 0;
  final byType = <String, int>{};
  final byTypeLevel = <String, int>{};
  final hiddenByType = <String, int>{};
  final samples = <String>[];

  void add(IqItem item, {String source = ''}) {
    items++;
    if (iqHasDuplicateChoices(item)) {
      dups++;
      byType[item.typeId] = (byType[item.typeId] ?? 0) + 1;
      final k = '${item.typeId}-${item.difficulty}';
      byTypeLevel[k] = (byTypeLevel[k] ?? 0) + 1;
      if (samples.length < 12) {
        samples.add(
          '$source ${item.id} ${item.typeId} L${item.difficulty} '
          'ans=${item.answerIndex} keys=${iqChoiceAppearKeys(item)}',
        );
      }
    }
    if (iqHasHiddenAttributeCollision(item)) {
      hidden++;
      hiddenByType[item.typeId] = (hiddenByType[item.typeId] ?? 0) + 1;
    }
  }

  String report(String title) {
    final buf = StringBuffer();
    buf.writeln(title);
    buf.writeln('items=$items dups=$dups hiddenCollisions=$hidden');
    for (final type in IqItemTypes.all) {
      final lv = [
        for (var l = 1; l <= 5; l++) byTypeLevel['${type.id}-$l'] ?? 0,
      ];
      buf.writeln(
        '  ${type.id}\t${type.labelKo}\t${byType[type.id] ?? 0}\t'
        'L=${lv.join(",")}\thidden=${hiddenByType[type.id] ?? 0}',
      );
    }
    for (final s in samples) {
      buf.writeln('  SAMPLE $s');
    }
    return buf.toString();
  }
}

String _bankTable() {
  final buf = StringBuffer();
  buf.writeln('AFTER_BANK_COUNTS type x level (curated + generated)');
  buf.writeln('type\tL1c\tL1g\tL2c\tL2g\tL3c\tL3g\tL4c\tL4g\tL5c\tL5g\tcurated\tgenerated\ttotal');
  var tC = 0, tG = 0;
  for (final type in IqItemTypes.all) {
    final cells = <int>[];
    var cSum = 0, gSum = 0;
    for (var level = 1; level <= IqSessionPlan.levels; level++) {
      final total = IqItemBank.count(type.id, level);
      final curated = IqItemBank.curatedCount(type.id, level);
      final generated = total - curated;
      cells.addAll([curated, generated]);
      cSum += curated;
      gSum += generated;
    }
    tC += cSum;
    tG += gSum;
    buf.writeln('${type.id}\t${cells.join('\t')}\t$cSum\t$gSum\t${cSum + gSum}');
  }
  buf.writeln('ALL\t-\t-\t-\t-\t-\t-\t-\t-\t-\t-\t$tC\t$tG\t${tC + tG}');
  return buf.toString();
}

void main() {
  test('원·정사각형·마름모는 회전이 화면에 안 보인다', () {
    final c0 = IqGlyph(shape: 'circle', fill: 1, turns: 0);
    final c1 = IqGlyph(shape: 'circle', fill: 1, turns: 1);
    expect(iqGlyphLooksSame(c0, c1), isTrue);
    expect(
      iqGlyphLooksSame(
        IqGlyph(shape: 'square', fill: 0, turns: 0),
        IqGlyph(shape: 'square', fill: 0, turns: 3, mirrored: true),
      ),
      isTrue,
    );
    expect(
      iqGlyphLooksSame(
        IqGlyph(shape: 'diamond', fill: 2, turns: 0),
        IqGlyph(shape: 'diamond', fill: 2, turns: 1),
      ),
      isTrue,
    );
    expect(
      iqGlyphLooksSame(
        IqGlyph(shape: 'circle', fill: 1),
        IqGlyph(shape: 'circle', fill: 2),
      ),
      isFalse,
    );
  });

  test('세모·화살의 대칭 방향은 거울이 안 보이고, 엘블록은 보인다', () {
    final up = IqGlyph(shape: 'triangle', fill: 0, turns: 0);
    final upMirror = IqGlyph(shape: 'triangle', fill: 0, turns: 0, mirrored: true);
    expect(iqGlyphLooksSame(up, upMirror), isTrue);
    final right = IqGlyph(shape: 'arrow', fill: 0, turns: 1);
    final rightMirror = IqGlyph(shape: 'arrow', fill: 0, turns: 1, mirrored: true);
    final left = IqGlyph(shape: 'arrow', fill: 0, turns: 3);
    expect(iqGlyphLooksSame(right, rightMirror), isTrue);
    expect(iqGlyphLooksSame(rightMirror, left), isFalse);
    expect(iqGlyphLooksSame(right, left), isFalse);
    final l = IqGlyph(shape: 'lblock', fill: 0, turns: 0);
    final lFlip = IqGlyph(shape: 'lblock', fill: 0, turns: 0, mirrored: true);
    expect(iqGlyphLooksSame(l, lFlip), isFalse);
  });

  test('은행과 생성기 전수에서 같은 보기 문항이 없다', () {
    IqItemBank.resetCache();
    final bankStats = _DupStats();
    for (final type in IqItemTypes.all) {
      for (var level = 1; level <= IqSessionPlan.levels; level++) {
        for (final item in IqItemBank.itemsFor(type.id, level)) {
          bankStats.add(item, source: 'bank');
        }
      }
    }
    // ignore: avoid_print
    print(bankStats.report('AFTER_BANK'));
    // ignore: avoid_print
    print(_bankTable());

    final sweep = _DupStats();
    for (final item in IqCuratedItems.all()) {
      sweep.add(item, source: 'curated');
    }
    for (final gen in iqAllGenerators) {
      for (var level = 1; level <= 5; level++) {
        for (var seed = 1; seed <= _sweepSeeds; seed++) {
          sweep.add(
            gen.generate(seed: seed, difficulty: level),
            source: 'gen',
          );
        }
      }
    }
    // ignore: avoid_print
    print(sweep.report('AFTER_SWEEP curated+generators seeds=1..$_sweepSeeds x 5 levels'));

    expect(bankStats.dups, 0, reason: bankStats.report('AFTER_BANK'));
    expect(sweep.dups, 0, reason: sweep.report('AFTER_SWEEP'));
    for (final type in IqItemTypes.all) {
      for (var level = 1; level <= IqSessionPlan.levels; level++) {
        expect(
          IqItemBank.count(type.id, level),
          greaterThanOrEqualTo(30),
          reason: '${type.id} L$level',
        );
      }
    }
  });
}
