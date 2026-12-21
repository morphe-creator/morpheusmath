import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('국어 어휘 예문 적용 현황을 점검한다', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final hiddenLegacy = entries
        .where((entry) => entry.displayExample == null)
        .length;
    final fallback = entries
        .where((entry) => entry.exampleSentence.contains('이 글에서는'))
        .toList(growable: false);
    final definitionStyle = entries
        .where((entry) => entry.exampleSentence.contains('뜻이다'))
        .toList(growable: false);
    final practical = entries
        .where((entry) => entry.exampleSentence.contains('책이나 대화에서'))
        .toList(growable: false);
    final homonymFallback = entries
        .where((entry) => entry.exampleSentence.startsWith('문장에서'))
        .toList(growable: false);

    // 출력은 예문 보완 대상을 선별하기 위한 점검 자료다.
    // ignore: avoid_print
    print(
      '어휘 ${entries.length}개 · 기본 fallback ${fallback.length}개 · '
      '정의형 생성 예문 ${definitionStyle.length}개 · '
      '반복 안내형 ${practical.length}개 · '
      '동음이의어 fallback ${homonymFallback.length}개 · 대표 예문 표시 제외 ${hiddenLegacy}개',
    );
    expect(entries, isNotEmpty);
    expect(fallback, isEmpty);
    expect(
      entries.every((entry) => entry.exampleSentence.trim().isNotEmpty),
      isTrue,
    );
  });
}
