import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/direct_reading_repeat_player.dart';

void main() {
  test('직독직해 덩어리를 영어와 뜻 순서로 반복 재생한다', () async {
    var playing = true;
    final spoken = <String>[];
    final items = <Map<String, dynamic>>[
      {'chunk': 'First chunk', 'translation': '첫 덩어리'},
      {'chunk': 'Second chunk', 'translation': '둘째 덩어리'},
    ];

    await repeatDirectReadingChunks(
      items: items,
      shouldContinue: () => playing,
      speakEnglish: (text) async => spoken.add('en:$text'),
      speakKorean: (text) async {
        spoken.add('ko:$text');
        if (spoken.length == 8) playing = false;
      },
      normalizeText: (text) => text,
      pause: (_) async {},
    );

    expect(spoken, [
      'en:First chunk',
      'ko:첫 덩어리',
      'en:Second chunk',
      'ko:둘째 덩어리',
      'en:First chunk',
      'ko:첫 덩어리',
      'en:Second chunk',
      'ko:둘째 덩어리',
    ]);
  });

  test('반복정지를 누르면 다음 뜻이나 덩어리를 읽지 않는다', () async {
    var playing = true;
    final spoken = <String>[];

    await repeatDirectReadingChunks(
      items: const [
        {'chunk': 'Only English', 'translation': '읽으면 안 되는 뜻'},
        {'chunk': 'Next chunk', 'translation': '다음 뜻'},
      ],
      shouldContinue: () => playing,
      speakEnglish: (text) async {
        spoken.add('en:$text');
        playing = false;
      },
      speakKorean: (text) async => spoken.add('ko:$text'),
      normalizeText: (text) => text,
      pause: (_) async {},
    );

    expect(spoken, ['en:Only English']);
  });
}
