import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_ai_json_utils.dart';

void main() {
  test('설명과 markdown code fence 뒤의 JSON 객체를 회수한다', () {
    final value = EnglishAiJsonUtils.object(
      '결과입니다.\n```json\n{"questions":[{"question":"q","options":["a"]}]}\n```',
    );

    expect(value?['questions'], isA<List>());
    expect(
      EnglishAiJsonUtils.mapList(value?['questions']).single['question'],
      'q',
    );
  });

  test('문자열 안의 중괄호 때문에 JSON 끝을 잘못 자르지 않는다', () {
    final value = EnglishAiJsonUtils.object(
      '앞 설명 {무시}\n{"overallSummary":"A {model} explains the idea."}',
    );

    expect(value?['overallSummary'], 'A {model} explains the idea.');
  });

  test('배열 안의 비 Map 항목을 안전하게 제외한다', () {
    final items = EnglishAiJsonUtils.mapList([
      {'word': 'clear'},
      'bad item',
      {'word': 'plain'},
    ]);

    expect(items.map((e) => e['word']), ['clear', 'plain']);
  });
}
