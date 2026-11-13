import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// S등급 시간대별 문제 예시 2개씩 덤프 → docs/s_time_problem_examples.json
void main() {
  test('export 2 problem examples per sGradeSeconds bucket', () {
    final gen = MathProblemGenerator();
    final byS = <String, List<SkillLevelDefinition>>{};
    for (final l in allSkillLevels) {
      if (!l.implemented) continue;
      final key = l.sGradeSeconds.toStringAsFixed(1);
      byS.putIfAbsent(key, () => []).add(l);
    }

    final buckets = byS.keys.toList()
      ..sort((a, b) => double.parse(a).compareTo(double.parse(b)));

    final outBuckets = <Map<String, dynamic>>[];

    for (final key in buckets) {
      final levels = byS[key]!;
      // diversify by series prefix
      final picked = <SkillLevelDefinition>[];
      final seenSeries = <String>{};
      for (final l in levels) {
        final series = l.advancedOf ?? l.id;
        if (seenSeries.contains(series) && picked.isNotEmpty) continue;
        seenSeries.add(series);
        picked.add(l);
        if (picked.length >= 6) break;
      }
      // try generate until we have 2 good examples
      final examples = <Map<String, dynamic>>[];
      for (final l in picked) {
        if (examples.length >= 2) break;
        try {
          final ps = gen.generate(l.id, 4);
          if (ps.isEmpty) continue;
          final p = ps.first;
          final q = p.question.trim();
          final a = p.answer.trim();
          if (q.isEmpty || a.isEmpty) continue;
          // skip huge questions
          final qShort = q.length > 280 ? '${q.substring(0, 280)}…' : q;
          examples.add({
            'levelId': l.id,
            'titleKo': l.titleKo.replaceAll('\n', ' '),
            'grade': l.gradeBand.name,
            'sGradeSeconds': l.sGradeSeconds,
            'question': qShort,
            'answer': a.length > 80 ? '${a.substring(0, 80)}…' : a,
          });
        } catch (_) {
          continue;
        }
      }
      // if only 1 series worked, try more from same bucket
      if (examples.length < 2) {
        for (final l in levels) {
          if (examples.length >= 2) break;
          if (examples.any((e) => e['levelId'] == l.id)) continue;
          try {
            final ps = gen.generate(l.id, 3);
            if (ps.isEmpty) continue;
            final p = ps.first;
            final q = p.question.trim();
            if (q.isEmpty) continue;
            final qShort = q.length > 280 ? '${q.substring(0, 280)}…' : q;
            examples.add({
              'levelId': l.id,
              'titleKo': l.titleKo.replaceAll('\n', ' '),
              'grade': l.gradeBand.name,
              'sGradeSeconds': l.sGradeSeconds,
              'question': qShort,
              'answer': p.answer.trim().length > 80
                  ? '${p.answer.trim().substring(0, 80)}…'
                  : p.answer.trim(),
            });
          } catch (_) {
            continue;
          }
        }
      }

      outBuckets.add({
        'sGradeSeconds': double.parse(key),
        'levelCount': levels.length,
        'examples': examples,
      });
    }

    final path = 'docs/s_time_problem_examples.json';
    File(path).writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'exportedAt': DateTime.now().toIso8601String(),
        'bucketCount': outBuckets.length,
        'buckets': outBuckets,
      }),
    );
    // ignore: avoid_print
    print('Wrote $path buckets=${outBuckets.length}');
    final with2 = outBuckets
        .where((b) => (b['examples'] as List).length >= 2)
        .length;
    expect(with2, greaterThan(10));
  });
}
