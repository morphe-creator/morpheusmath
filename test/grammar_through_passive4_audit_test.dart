import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

void main() {
  final through = grammarBasicUnit1Levels
      .where((level) => level.unitIndex <= 30)
      .toList(growable: false);

  test('수동태4까지 맵 ID·unitIndex가 겹치지 않는다', () {
    final ids = <String>{};
    for (final level in through) {
      expect(ids.add(level.id), isTrue, reason: 'duplicate id ${level.id}');
    }
    final theoryByUnit = <int, String>{};
    for (final level in through.where((level) => level.isTheory)) {
      if (level.isBranch) continue;
      final prev = theoryByUnit[level.unitIndex];
      expect(
        prev,
        isNull,
        reason: 'unit ${level.unitIndex} theory ${level.id} overlaps $prev',
      );
      theoryByUnit[level.unitIndex] = level.id;
    }
  });

  test('수동태4까지 이론 페이지와 작문 샘플이 비지 않는다', () {
    final emptyTheory = <String>[];
    final emptyPractice = <String>[];
    for (final level in through) {
      if (level.isTheory) {
        if (theoryPagesFor(level.id).isEmpty) emptyTheory.add(level.id);
      } else {
        if (samplePracticeFor(level.id).isEmpty) emptyPractice.add(level.id);
      }
    }
    expect(emptyTheory, isEmpty, reason: 'empty theory: $emptyTheory');
    expect(emptyPractice, isEmpty, reason: 'empty practice: $emptyPractice');
  });

  test('수동태4까지 개념확인·작문 문항의 정답 인덱스와 단어가 유효하다', () {
    final badMc = <String>[];
    final badCompose = <String>[];
    final overlap = <String>[];
    final seenIds = <String>{};

    void checkMc(String owner, GrammarMcProblem q) {
      expect(seenIds.add('$owner ${q.id}'), isTrue, reason: 'duplicate mc ${q.id} in $owner');
      if (q.options.length < 2) {
        badMc.add('$owner ${q.id} options=${q.options.length}');
      }
      if (q.correctIndex < 0 || q.correctIndex >= q.options.length) {
        badMc.add('$owner ${q.id} correctIndex=${q.correctIndex}');
      }
      if (q.options.toSet().length != q.options.length) {
        badMc.add('$owner ${q.id} duplicate options');
      }
    }

    for (final level in through) {
      if (level.isTheory) {
        for (final page in theoryPagesFor(level.id)) {
          for (final q in page.miniChecks) {
            checkMc('${level.id}/${page.title}', q);
          }
        }
      } else {
        final bank = practiceBankFor(level.id);
        expect(bank, isNotEmpty, reason: level.id);
        for (final item in bank) {
          expect(
            seenIds.add('${level.id}:${item.id}'),
            isTrue,
            reason: 'duplicate practice ${item.id}',
          );
          if (item.isBuild) {
            if (item.correctWords.isEmpty) {
              badCompose.add('${level.id} ${item.id} empty correctWords');
            }
            if (item.correctWords.any((w) => w.trim().isEmpty)) {
              badCompose.add('${level.id} ${item.id} blank token');
            }
            final passive = level.id.contains('-B-13-') ||
                level.id.contains('-B-14-') ||
                level.id.contains('-B-14B-') ||
                level.id.contains('-B-14C-') ||
                level.id.contains('-B-14D-') ||
                level.id.contains('-B-14E-');
            if (passive) {
              final correct = item.correctWords.toSet();
              final dup = item.distractors.where(correct.contains).toList();
              if (dup.isNotEmpty) {
                overlap.add('${level.id} ${item.id} overlap $dup');
              }
            }
          } else if (item.kind == GrammarPracticeKind.interpret) {
            if (item.options.length < 2 ||
                item.correctIndex < 0 ||
                item.correctIndex >= item.options.length) {
              badMc.add('${level.id} ${item.id} interpret index');
            }
          }
        }
      }
    }

    expect(badMc, isEmpty, reason: badMc.join('\n'));
    expect(badCompose, isEmpty, reason: badCompose.join('\n'));
    expect(overlap, isEmpty, reason: overlap.join('\n'));
  });

  test('구간은 핵심·수식어구·심화 세 덩어리다', () {
    expect(GrammarWorksheetExporter.cycleOfUnit(31), 1);
    expect(GrammarWorksheetExporter.cycleOfUnit(32), 2);
    expect(GrammarWorksheetExporter.cycleOfUnit(42), 2);
    expect(GrammarWorksheetExporter.cycleOfUnit(43), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(64), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(65), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(66), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(67), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(68), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(71), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(72), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(73), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(74), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(75), 3);
    expect(GrammarWorksheetExporter.cycleOfUnit(76), 3);
  });
}
