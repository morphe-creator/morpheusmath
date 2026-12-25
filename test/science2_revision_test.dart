import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';

const unit = 'SCI2-01';

Map<String, Object?> bank() => {
  'unit': unit,
  'ox': [
    for (var i = 1; i <= 6; i++)
      {
        'id': '$unit-OX-0$i',
        'statement': '진술 $i',
        'answer': i.isOdd ? 'O' : 'X',
        'explanation': '근거 $i',
      },
  ],
  'questions': [
    for (final (type, count) in [('D', 2), ('P1-', 5), ('P2-', 5)])
      for (var i = 1; i <= count; i++)
        {
          'id':
              '$unit-$type'
              '0$i',
          'question': '실제 자료에서 필요한 정보는? $i',
          'answer_index': i,
          'explanation': '해설 $i',
          'options': [
            for (var n = 1; n <= 5; n++) {'text': '보기 $n', 'feedback': '반응 $n'},
          ],
          if (type == 'D')
            'stimulus': {
              'type': 'table',
              'columns': ['관측', '수치'],
              'rows': [
                ['A', 5],
              ],
            },
        },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('separates four pools, preserves answers, explanations and tables', () {
    final result = parseScience2Assessment(jsonEncode(bank()), unit);
    expect(
      [
        result.ox.length,
        result.evidence.length,
        result.first.length,
        result.second.length,
      ],
      [6, 2, 5, 5],
    );
    expect(result.ox[1].isTrue, isFalse);
    expect(result.ox[1].wholeStatementOx, isTrue);
    expect(result.first.last.correctOption, 4);
    expect(result.first.last.optionFeedback[4], '반응 5');
    expect(result.evidence.first.material, isNotNull);
    expect(
      finalScienceSummaryPath('SCI2-08'),
      endsWith('sci2_final/SCI2-08_summary.txt'),
    );
    expect(
      finalScienceInfographicPath('SCI2-08'),
      endsWith('sci2_final/SCI2-08_summary.webp'),
    );
  });
  test('rejects wrong unit, duplicate IDs and malformed rows', () {
    expect(
      () => parseScience2Assessment(jsonEncode(bank()), 'SCI2-09'),
      throwsFormatException,
    );
    final invalid = bank();
    final qs = invalid['questions'] as List;
    qs[1] = qs.first;
    expect(
      () => parseScience2Assessment(jsonEncode(invalid), unit),
      throwsFormatException,
    );
  });
  test('rejects extra segments between unit and question ID suffix', () {
    for (final bogus in ['$unit-extra-OX-01', '$unit-extra-D01',
      '$unit-extra-P1-01', '$unit-extra-P2-01']) {
      final invalid = bank();
      final pool = bogus.endsWith('OX-01')
          ? invalid['ox'] as List
          : invalid['questions'] as List;
      final suffix = bogus.substring(bogus.indexOf('-extra') + 6);
      final entry = pool.firstWhere((q) => (q['id'] as String).endsWith(suffix)) as Map;
      entry['id'] = bogus;
      expect(() => parseScience2Assessment(jsonEncode(invalid), unit),
          throwsFormatException, reason: bogus);
    }
  });
  test('SCI2 option shuffle remaps answer and feedback, retaining original item', () async {
    final positions = <int>{};
    for (final id in ['SCI2-05', 'SCI2-08']) {
      final parsed = await loadScience2Assessment(rootBundle, id);
      expect(shuffledScience2Options(parsed.ox.first, Random(0)), same(parsed.ox.first));
      for (final item in [...parsed.evidence, ...parsed.first, ...parsed.second]) {
        for (var seed = 0; seed < 20; seed++) {
          final display = shuffledScience2Options(item, Random(seed));
          expect(display.id, item.id);
          expect(display.canonicalSource, same(item));
          expect(display.options.toSet(), item.options.toSet());
          expect(display.options[display.correctOption!], item.options[item.correctOption!]);
          for (var i = 0; i < display.options.length; i++) {
            final canonical = item.options.indexOf(display.options[i]);
            expect(display.optionFeedback[i], item.optionFeedback[canonical]);
          }
          positions.add(display.correctOption!);
        }
      }
    }
    expect(positions, hasLength(5));
  });
  test('expanded approved banks reject truncated or duplicate items', () async {
    for (final id in ['SCI2-05', 'SCI2-08']) {
      final raw = await rootBundle.loadString(
        '$science2FinalDirectory${id}_assessment.json',
      );
      final data = jsonDecode(raw) as Map;
      final original = parseScience2Assessment(raw, id);
      expect(original.evidence, hasLength(4));
      expect(original.first, hasLength(6));
      expect(original.second, hasLength(6));
      expect(original.evidence.last.material, isNotNull);
      final questions = data['questions'] as List;
      final saved = questions.removeLast();
      expect(() => parseScience2Assessment(jsonEncode(data), id),
          throwsFormatException);
      questions.add(saved);
      questions.add(questions.last);
      expect(() => parseScience2Assessment(jsonEncode(data), id),
          throwsFormatException);
      questions.removeLast();
      final last = questions.last as Map;
      final oldKey = last['answer_index'];
      last['answer_index'] = 6;
      expect(() => parseScience2Assessment(jsonEncode(data), id),
          throwsFormatException);
      last['answer_index'] = oldKey;
      final ox = data['ox'] as List;
      final firstOx = ox.first as Map;
      firstOx['answer'] = firstOx['answer'] == 'O' ? 'X' : 'O';
      expect(() => parseScience2Assessment(jsonEncode(data), id),
          throwsFormatException);
    }
  });

  final hasPackage = File(
    '${science2FinalDirectory}SCI2-19_assessment.json',
  ).existsSync();
  test(
    'every bundled revised SCI2 manuscript, WebP and assessment loads through app',
    () async {
      final list = await loadScienceTxtCatalog(rootBundle);
      final lessons = list.plans
          .where((p) => p.unitId.startsWith('SCI2-'))
          .toList();
      expect(lessons, hasLength(19));
      for (final p in lessons) {
        expect(
          list.finalSummaries.contains(p.unitId),
          isTrue,
          reason: p.unitId,
        );
        expect(
          list.finalInfographics.contains(p.unitId),
          isTrue,
          reason: p.unitId,
        );
        expect(
          list.science2Assessments.contains(p.unitId),
          isTrue,
          reason: p.unitId,
        );
        final assets = await loadScience2Assessment(rootBundle, p.unitId);
        expect(
          [
            assets.ox.length,
            assets.evidence.length,
            assets.first.length,
            assets.second.length,
          ],
          ['SCI2-05', 'SCI2-08'].contains(p.unitId)
              ? [6, 4, 6, 6]
              : [6, 2, 5, 5],
          reason: p.unitId,
        );
        final imageData = await rootBundle.load(
          finalScienceInfographicPath(p.unitId),
        );
        final codec = await ui.instantiateImageCodec(
          imageData.buffer.asUint8List(
            imageData.offsetInBytes,
            imageData.lengthInBytes,
          ),
          targetWidth: 90,
        );
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 90, reason: p.unitId);
        expect(frame.image.height, 90, reason: p.unitId);
        frame.image.dispose();
        codec.dispose();
      }
    },
    skip: hasPackage ? false : 'Awaiting the revised SCI2 asset archive.',
  );
}
