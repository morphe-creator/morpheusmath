import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_441.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_441.dart';

const _marks = ['①', '②', '③', '④'];

void main() {
  test('중등 한국사 연습은 화면을 열 때마다 보기를 새로 섞고 정답 인덱스는 맞는다', () {
    final source = HistoryPracticeH2441.forTopic('HST2-441-01');
    expect(source, isNotEmpty);
    final positions = <int>{};
    for (var round = 0; round < 40; round++) {
      final shown = HistoryPractice.forLevelIdShuffled('HST2-441-01-P');
      expect(shown.length, source.length);
      for (var i = 0; i < source.length; i++) {
        final base = source[i];
        final item = shown[i];
        expect(item.id, base.id);
        expect(item.choices.toSet(), base.choices.toSet());
        expect(item.choices[item.correctIndex], base.choices[base.correctIndex]);
        final match = RegExp('정답은 (①|②|③|④)').firstMatch(item.why);
        if (match != null) {
          expect(match.group(1), _marks[item.correctIndex]);
        }
        if (i == 0) positions.add(item.correctIndex);
      }
    }
    expect(positions.length, greaterThan(1));
  });

  test('중등 한국사 암기 퀴즈도 섞은 뒤 정답이 같은 보기를 가리킨다', () {
    final source = HistoryMemoryH2441.forTopic('HST2-441-01')!.quizzes;
    final positions = <int>{};
    for (var round = 0; round < 40; round++) {
      final shown = HistoryMemory.forTopicShuffled('HST2-441-01')!.quizzes;
      expect(shown.length, source.length);
      for (var i = 0; i < source.length; i++) {
        expect(
          shown[i].choices[shown[i].correctIndex],
          source[i].choices[source[i].correctIndex],
        );
      }
      positions.add(shown.first.correctIndex);
    }
    expect(positions.length, greaterThan(1));
  });
}