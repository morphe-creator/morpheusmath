import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';

void main() {
  for (final id in ['THM-04','THM-05','THM-06','THH-01','THH-02','THH-03']) {
    test('$id common lesson format, 3 checks and 2 recap items', () {
      final original = File('docs/tech_home_pilot/batch_01/$id.txt').readAsStringSync();
      final raw = original.replaceFirst(RegExp(r'^@[^ ]+ .*$', multiLine: true),
        '@'+String.fromCharCodes([44368,44284])+' '+String.fromCharCodes([49324,54924]));
      final converted = convertSocialConceptTxt(raw, knownUnitIds: {id});
      expect(converted.ok, isTrue, reason: converted.issues.join('\n'));
      final lessons = ElemConceptMarkdown.parseDocument(converted.converted);
      expect(lessons.single.unitId, id);
      expect(lessons.single.plan, isNotNull);
      expect(converted.prompts, 3);
      expect(converted.figures, 3);
      expect(converted.recapItems, 2);
    });
  }
}