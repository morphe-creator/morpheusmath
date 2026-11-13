import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';

/// 대결실은 단원 개념 화면·앞 문항 없이 문항만 보여 주므로,
/// 발문이 단원·파일·앞 맥락에 기대면 안 된다.
final _dependentStem = RegExp(
  r'이 단원|단원의 내용|앞에서 배운|개념정리에서|앞 문제|'
  r'다음 파일|넘길 내용|넘길 장치|단원 다음|단원을 관통|'
  r'[1-6]단원',
);

void main() {
  test('국어 문법 연습 발문이 단원·파일 맥락에만 기대지 않는다', () {
    final offenders = <String>[];
    for (final level in KoreanGrammarForest.allLevels) {
      if (!level.id.endsWith('-P')) continue;
      for (final item in KoreanGrammarPractice.forLevelId(level.id)) {
        if (_dependentStem.hasMatch(item.question)) {
          offenders.add('${item.id}: ${item.question}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('대결실 국어 문법 풀에도 맥락 의존 발문이 없다', () {
    final offenders = <String>[];
    for (final level in KoreanGrammarForest.allLevels) {
      if (!level.id.endsWith('-P')) continue;
      for (final item in DuelQuestionFactory.koreanItemsFor(level.id)) {
        if (_dependentStem.hasMatch(item.question)) {
          offenders.add('${item.id}: ${item.question}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}