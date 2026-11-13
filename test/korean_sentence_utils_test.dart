import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/domain/korean_prompts.dart';

void main() {
  test('비문학 문단은 빈 줄 없이 한 줄 바꿈으로 이어진다', () {
    const raw = '첫째 문단입니다.\r\n\r\n둘째 문단입니다.\n\n\n셋째 문단입니다.';

    expect(
      KoreanSentenceUtils.joinParagraphs(raw),
      '첫째 문단입니다.\n둘째 문단입니다.\n셋째 문단입니다.',
    );
  });

  test('비문학 축출 프롬프트는 문단 사이 빈 줄을 요구하지 않는다', () {
    final prompt = KoreanPrompts.extractionPrompt(KoreanPassageKind.nonfiction);

    expect(prompt, contains('single newline'));
    expect(prompt, contains('Do not insert a blank line'));
    expect(prompt, isNot(contains('Use paragraph breaks')));
  });
}
