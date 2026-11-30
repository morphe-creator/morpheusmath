import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_memory.dart';

void main() {
  test('국어사 암기 문항은 정확한 선택지와 문항별 해설을 제공한다', () {
    final pack = KoreanGrammarMemory.forTopic('KG-HS-01')!;
    final creation = pack.quizzes.firstWhere(
      (item) => item.question.contains('창제와 반포'),
    );

    expect(creation.choices, contains('1443년 창제 · 1446년 반포'));
    expect(creation.choices[creation.correctIndex], '1443년 창제 · 1446년 반포');
    expect(creation.why, contains('1443년'));
    expect(creation.why, contains('1446년'));
    expect(creation.why, isNot(contains('자료를 보지 않고')));
  });
}
