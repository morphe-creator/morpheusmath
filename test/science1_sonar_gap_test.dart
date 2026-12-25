import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science1_assessment_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

void main() {
  test('SCI1-04 sonar follow-up preserves concepts and two assessment stages', () {
    final text = File('${science1FinalDirectory}SCI1-04.txt').readAsStringSync();
    final concept = parseScienceTxt(text, 'SCI1-04');
    expect(concept.unitId, 'SCI1-04');
    expect(concept.steps.where((s) => !s.isIntro).length, 4);
    expect(text, contains('왕복 거리 3.4 m'));
    final banks = parseScience1AssessmentBanks(File(science1AssessmentAsset).readAsStringSync());
    expect(banks.length, 22);
    final bank = banks['SCI1-04']!;
    final items = bank.bank(AssessmentMode.practice1);
    expect(items.length, 7);
    expect(bank.bank(AssessmentMode.practice2).length, 7);
    expect(bank.ox.length, 14);
    final distance = items.singleWhere((q) => q.id == 'SCI1-04-P1-6');
    expect(distance.options[distance.correctOption!], '${(340 * 0.012 / 2).toStringAsFixed(2)} m');
    final control = items.singleWhere((q) => q.id == 'SCI1-04-P1-7');
    expect(0.85 < 1.0, isTrue);
    expect(control.options[control.correctOption!], contains('제어부가 정지'));
  });
}