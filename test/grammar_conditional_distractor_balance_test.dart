import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';

void main() {
  test('D-53·53B·53C는 고정 오답 세트로만 풀 수 없다', () {
    final emptyIds = <String>[];
    for (final levelId in const <String>[
      'E-GR-D-53-P',
      'E-GR-D-53B-P',
      'E-GR-D-53C-P',
    ]) {
      final bank = practiceBankFor(levelId);
      final signatures = <String, int>{};
      for (final item in bank) {
        final signature = item.distractors.join('|');
        signatures.update(signature, (count) => count + 1, ifAbsent: () => 1);
        expect(
          signature,
          isNot(anyOf('will|rains|am', 'will|am|rains')),
          reason: item.id,
        );
        if (item.distractors.isEmpty) emptyIds.add(item.id);
      }

      final mostRepeated = signatures.values.reduce((a, b) => a > b ? a : b);
      expect(
        mostRepeated / bank.length,
        lessThanOrEqualTo(0.35),
        reason: '$levelId: $signatures',
      );
    }
    expect(emptyIds, isEmpty, reason: 'empty distractors: $emptyIds');
  });
}
