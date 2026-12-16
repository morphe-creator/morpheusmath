import 'dart:io';
import '../../../lib/templates/practice_txt/practice_txt.dart';
void main() {
  final input = File('docs/social_concept_drafts/tht01_review_20261213/THT-01.practice.txt').readAsStringSync();
  final bank = parsePracticeTxt(input, expectedUnit: 'THT-01', unitPattern: RegExp(r'^THT-[0-9]{2}$'));
  for (final s in PracticeStage.values) {
    print('${s.name}: ${bank.statementPool(s).length} statements, ${bank.pool(s).length} choices');
  }
  print('practice parsed');
}
