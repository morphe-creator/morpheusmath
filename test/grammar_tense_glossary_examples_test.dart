import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';

void main() {
  test('시제 용어정리의 핵심 항목은 구체적인 영문 예문을 함께 보여 준다', () {
    final expected = <String, List<String>>{
      'E-GR-B-08B-T': ['I am reading now.', 'I know the answer.'],
      'E-GR-B-10-T': ['The phone is ringing. I will answer it.', 'The train leaves at 8:30 tomorrow.'],
      'E-GR-B-10B-T': ['I will be studying at ten.', 'I will know the result tomorrow.'],
      'E-GR-B-11-T': ['I study every day.', 'This time tomorrow, we will be flying to Jeju.'],
      'E-GR-B-11B-T': ['I have finished my homework.', 'I have lived here for five years.'],
      'E-GR-B-11C-T': ['Mina had left before I arrived.', 'By the time I arrived, the class had started.'],
      'E-GR-B-11D-T': ['I will have finished the work by Friday.', 'By the time you arrive, we will have eaten dinner.'],
    };

    for (final entry in expected.entries) {
      final definitions = glossaryFor(entry.key).map((item) => item.definition).join('\n');
      for (final example in entry.value) {
        expect(definitions, contains(example), reason: entry.key);
      }
    }
  });

  test('현재진행 용어정리는 단순현재·상태동사·일시적 기간을 구체적으로 구분한다', () {
    final entries = glossaryFor('E-GR-B-08B-T');
    final definitions = entries.map((item) => item.definition).join('\n');

    expect(definitions, contains('She walks to school every day.'));
    expect(definitions, contains('I know the answer.'));
    expect(definitions, contains('I am staying at a hotel this week.'));
  });
}
