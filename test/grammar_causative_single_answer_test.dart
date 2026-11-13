import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

String _causativeFamily(String token) {
  return switch (token.toLowerCase()) {
    'make' || 'makes' || 'made' || 'making' => 'make',
    'let' || 'lets' || 'letting' => 'let',
    'have' || 'has' || 'had' || 'having' => 'have',
    'get' || 'gets' || 'got' || 'getting' => 'get',
    'force' || 'forces' || 'forced' || 'forcing' => 'force',
    'allow' || 'allows' || 'allowed' || 'allowing' => 'allow',
    'help' || 'helps' || 'helped' || 'helping' => 'help',
    _ => '',
  };
}

void main() {
  const auditedIds = <String>{
    'd46-w11',
    'd47-w1',
    'd47-w2',
    'd47-w3',
    'd47-w4',
    'd47-w5',
    'd47-w6',
    'd47-w7',
    'd47-w8',
    'd47-w9',
    'd47-w10',
    'd47-w11',
    'd47-w12',
    'd47-w15',
    'd47-w16',
    'd47-w17',
    'd47-w18',
    'd47-w19',
    'd47-w20',
    'd47-w21',
    'd47-w22',
    'd47-w24',
    'd47-w25',
    'd47-w26',
    'd47-w27',
    'd47-w29',
    'd47-w30',
    'd48-w1',
    'd48b-w1',
    'd48b-w2',
    'd48b-w3',
    'd48b-w14',
    'd48b-w26',
  };

  test('감사 대상 사역동사 작문은 경쟁 사역동사를 오답 카드로 주지 않는다', () {
    final items = <String, GrammarPracticeItem>{};
    for (final levelId in const <String>[
      'E-GR-D-46-P',
      'E-GR-D-47-P',
      'E-GR-D-48-P',
      'E-GR-D-48B-P',
    ]) {
      for (final item in practiceBankFor(levelId)) {
        if (auditedIds.contains(item.id)) items[item.id] = item;
      }
    }

    expect(items.keys.toSet(), auditedIds);
    for (final entry in items.entries) {
      final item = entry.value;
      final correctFamilies = item.correctWords
          .map(_causativeFamily)
          .where((family) => family.isNotEmpty)
          .toSet();
      final competing = item.distractors
          .map(_causativeFamily)
          .where(
            (family) => family.isNotEmpty && !correctFamilies.contains(family),
          )
          .toList(growable: false);
      expect(competing, isEmpty, reason: entry.key);
    }
  });
}
