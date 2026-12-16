import 'dart:io';

import '../lib/templates/practice_txt/practice_txt.dart';

void verify(bool condition, String detail) {
  if (!condition) throw StateError(detail);
}

void main() {
  final unitPattern = RegExp(r'^WHI-[0-9]{2}$');
  const canonical = 'docs/social_electives_addie_review_20261212/WHI';
  const runtime = 'assets/social/electives_2022';
  var total = 0;
  for (var number = 1; number <= 13; number++) {
    final id = 'WHI-${number.toString().padLeft(2, '0')}';
    final canonicalTxt = File('$canonical/$id.practice.txt').readAsStringSync();
    final runtimeTxt = File('$runtime/$id.practice.txt').readAsStringSync();
    verify(canonicalTxt == runtimeTxt, '$id mismatch');
    final bank = parsePracticeTxt(
      runtimeTxt,
      expectedUnit: id,
      unitPattern: unitPattern,
    );
    total += bank.questions.length + bank.statements.length;
    if (id != 'WHI-04') continue;
    verify(bank.statementPool(PracticeStage.ox).length == 30, 'OX count');
    verify(bank.statementPool(PracticeStage.evidence).length == 14, 'evidence count');
    verify(bank.pool(PracticeStage.practicalOne).length == 11, 'practical 1 count');
    verify(bank.pool(PracticeStage.practicalTwo).length == 11, 'practical 2 count');

    final evidence = List.of(bank.statementPool(PracticeStage.evidence, sourceId: 'S5'));
    verify(evidence.length == 2 && evidence.first.id == 'D13' &&
        evidence.first.truth && evidence.last.id == 'D14' &&
        !evidence.last.truth, 'evidence stage, source, keys');
    final wrong = evidence.last;
    verify(wrong.text.replaceFirst(wrong.errorPhrase!, wrong.correction!)
        .contains('도자기를 생산한 장소를 확인하는 데'), 'D14 restoration');
    verify(bank.sources['S5']?.rows.length == 5, 'historical card rows');
    final real1 = bank.pool(PracticeStage.practicalOne).singleWhere((q) => q.id == 'P11');
    final real2 = bank.pool(PracticeStage.practicalTwo).singleWhere((q) => q.id == 'R11');
    verify(real1.sourceId == 'S5' && real1.answer == '4' &&
        real1.options[3].contains('다에서 배에 싣는'), 'P11 source and key');
    verify(real2.sourceId == 'R7' && real2.answer == '2' &&
        real2.options[1].contains('U 도착은 확인되지 않는다'), 'R11 source and key');
    verify(bank.sources['R7']?.rows.map((r) => r.first).join('|') ==
        '구간|Q→M|M→T|T→U', 'R7 port and inland route table');
    verify(bank.sources['R7']!.title.contains('가상'), 'R7 hypothetical label');
    verify(!bank.pool(PracticeStage.practicalOne).any((q) => q.sourceId == 'R7'),
        'R7 reserved for independent application');
  }
  verify(total == 810, 'expected 810 WHI items, got $total');
  stdout.writeln('WHI-04 D13/D14, P11, R11 passed; 13 units, 810 questions, canonical/runtime match.');
}
