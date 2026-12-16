import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  final lessons =
      Directory('docs/tech_home_pilot')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => RegExp(r'(?:^|[\\/])TH[MH]-[0-9]{2}\.txt$').hasMatch(f.path),
          )
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  test('두 교실 대기 목록은 중등 31차시, 고등 17차시이며 중복·빠진 번호가 없다', () {
    final ids = lessons
        .map((f) => f.uri.pathSegments.last.split('.').first)
        .toList();
    expect(ids.length, 48);
    for (final (prefix, count) in [('THM', 31), ('THH', 17)]) {
      final matches = ids.where((s) => s.startsWith(prefix)).toSet();
      expect(matches, {
        for (var i = 1; i <= count; i++)
          '$prefix-${i.toString().padLeft(2, '0')}',
      });
    }
  });
  for (final f in lessons) {
    final id = f.uri.pathSegments.last.split('.').first;
    test('$id 대화·정리·자료·평가', () {
      final raw = f.readAsStringSync().replaceFirst('@교과 기술·가정', '@교과 사회');
      final converted = convertSocialConceptTxt(
        raw,
        knownUnitIds: {id},
        assetExists: (p) => File(p).existsSync(),
      );
      expect(converted.ok, isTrue, reason: converted.issues.join(' / '));
      final plan = ElemConceptMarkdown.parseDocument(
        splitConceptRecap(converted.converted).body,
      ).single.plan;
      expect(plan?.unitId, id);
      expect(converted.prompts, 3);
      expect(converted.figures, 3);
      expect(converted.recapItems, greaterThanOrEqualTo(2));
      final path =
          f.parent.uri.pathSegments.where((s) => s.isNotEmpty).last ==
              'batch_03_high'
          ? '${f.parent.path}/practice_v2/$id.practice.txt'
          : '${f.parent.path}/$id.practice.txt';
      final bank = parsePracticeTxt(
        File(path).readAsStringSync(),
        expectedUnit: id,
        imageExists: (p) => File(p).existsSync(),
      );
      for (final round in [0, 1, 4]) {
        final draw = bank.draw(PracticeStage.ox, 10, round: round);
        expect(draw.length, 10);
        expect(draw.map((q) => q.id).toSet().length, 10);
        expect(draw.where((q) => q.truth).length, 5);
      }
      for (final stage in PracticeStage.values.skip(1)) {
        final pool = bank.pool(stage);
        expect(pool, isNotEmpty, reason: stage.name);
        for (final q in pool) {
          expect(q.options.toSet().length, q.options.length);
          expect(q.answerIndex, isNotNull);
          expect(q.explanation.trim(), isNotEmpty);
        }
      }
    });
  }
}
