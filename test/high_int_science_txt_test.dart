import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';

void main() {
  test('all authored science TXT are buildable by the production parser', () {
    final files = Directory(scienceTxtDirectory)
        .listSync()
        .whereType<File>()
        .where((f) => RegExp(r'SCI[12]-\d\d\.txt$').hasMatch(f.path))
        .toList();
    expect(files, hasLength(44));
    final invalid = <String>[];
    final plans = <String>{};
    var prompts = 0;
    for (final file in files) {
      final id = file.uri.pathSegments.last.split('.').first;
      try {
        final plan = parseScienceTxt(file.readAsStringSync(), id);
        expect(plans.add(plan.unitId), isTrue);
        for (final step in plan.steps) {
          prompts += step.beats.where((beat) => beat.prompt != null).length;
        }
      } catch (error) {
        invalid.add('$id: $error');
      }
    }
    expect(invalid, isEmpty);
    expect(prompts, 196);
  });

  test(
    'catalog validates course headers and retains 87 distinct design anchors',
    () {
      final source = File(
        '${scienceTxtDirectory}SCI2-08.txt',
      ).readAsStringSync();
      expect(() => parseScienceTxt(source, 'SCI1-08'), throwsFormatException);
      final bindings = parseScienceExperiments(
        File(
          '${scienceTxtDirectory}step_bindings.proposal.json',
        ).readAsStringSync(),
      );
      expect(bindings, hasLength(87));
      expect(
        bindings,
        contains((
          unit: 'SCI2-08',
          step: 6,
          title: '기준 N을 이용한 계산 심화',
          model: 'chem.neutralization',
        )),
      );
    },
  );
}
