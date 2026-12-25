import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_112.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_112.dart';
void main() {
  test('한국사1 연표·인과 신규 4문항의 정답/오답 및 개념 연결', () {
    final a = HistoryPracticeH1112.forTopic('HST1-112-02');
    final b = HistoryPracticeH1112.forTopic('HST1-112-03');
    expect(a.length, 8);
    expect(b.length, 8);
    final q = [...a.skip(6), ...b.skip(6)];
    expect(q.map((e) => e.correctIndex), [1, 2, 3, 0]);
    expect(q.map((e)=>e.id).toSet().length,4);
    for (final e in q) {
      expect(e.choices.toSet().length,4);
      expect(e.wrongReasons!.length,4);
      expect(e.wrongReasons![e.correctIndex],isNull);
      expect(e.whyPoints,isNotEmpty);
      expect(e.why,isNotEmpty);
    }
    expect(a[6].choices[a[6].correctIndex],contains('무령왕'));
    expect(a[7].choices[a[7].correctIndex],contains('대립'));
    expect(b[6].choices[b[6].correctIndex],contains('금관가야'));
    expect(b[7].choices[b[7].correctIndex],contains('중앙 집권'));
    expect(HistoryPagesH1112.forTopic('HST1-112-02').any((p)=>p.story.contains('475년(웅진 천도)')),isTrue);
    expect(HistoryPagesH1112.forTopic('HST1-112-03').any((p)=>p.story.contains('중앙 집권 국가로 통합')),isTrue);
  });
}
