import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/word_grading_policy.dart';

void main() {
  test('nevertheless와 nonetheless는 주관식에서 상호 대체 정답이다', () {
    expect(
      WordGradingPolicy.subjectiveAlternativesFor('nevertheless'),
      contains('nonetheless'),
    );
    expect(
      WordGradingPolicy.subjectiveAlternativesFor('nonetheless'),
      contains('nevertheless'),
    );
  });

  test('일반 동의어는 자동으로 대체 정답이 되지 않는다', () {
    expect(WordGradingPolicy.subjectiveAlternativesFor('however'), isEmpty);
    expect(WordGradingPolicy.subjectiveAlternativesFor('moreover'), isEmpty);
  });
}
