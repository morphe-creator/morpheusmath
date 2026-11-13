import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_221.dart';

void main() {
  test('강화도 조약 연습은 기존 6문항에 조문 해석 2문항을 더 둔다', () {
    final raw = HistoryPracticeH1221.forTopic('HST1-221-02');
    final shown = HistoryPractice.forTopic('HST1-221-02');
    expect(raw.length, 8);
    expect(shown.length, 8);
    expect(shown.map((e) => e.id), raw.map((e) => e.id));
  });

  test('제4·5·7관 문항은 개항·측량을 국권 침탈로 읽고 조선 전기 삼포와 섞지 않는다', () {
    final item = HistoryPracticeH1221.forTopic(
      'HST1-221-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expect(item.question.contains('제4관'), isTrue);
    expect(item.question.contains('제5관'), isTrue);
    expect(item.question.contains('제7관'), isTrue);
    expect(item.question.contains('우리역사넷'), isFalse);
    expect(item.question.contains('사료'), isFalse);
    expect(item.choices[item.correctIndex], contains('주권을 침해'));
    expect(
      item.choices.any((c) => c.contains('제포') && c.contains('염포')),
      isTrue,
    );
    expect(item.choices[item.correctIndex].contains('제포'), isFalse);
    expect(item.whyPoints, isNotNull);
    expect(item.whyPoints!, contains('삼포'));
  });

  test('제1·7·10관 문항은 자주 명분과 측량·영사 재판의 실제를 한 해석으로 묶는다', () {
    final item = HistoryPracticeH1221.forTopic(
      'HST1-221-02',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expect(item.question.contains('제1관'), isTrue);
    expect(item.question.contains('제7관'), isTrue);
    expect(item.question.contains('제10관'), isTrue);
    expect(item.choices[item.correctIndex], contains('종주권'));
    expect(item.choices[item.correctIndex], contains('주권을 실제로 침해'));
    expect(
      item.choices.any((c) => c.contains('거중 조정')),
      isTrue,
    );
    expect(item.choices[item.correctIndex].contains('거중 조정'), isFalse);
  });
}
