typedef DirectReadingSpeak = Future<void> Function(String text);
typedef DirectReadingPause = Future<void> Function(Duration duration);

/// 직독직해 덩어리를 영어 → 뜻 순서로 끝없이 순환 재생한다.
///
/// [shouldContinue]가 false가 되면 현재 발화가 끝난 직후 안전하게 멈춘다.
Future<void> repeatDirectReadingChunks({
  required List<Map<String, dynamic>> items,
  required bool Function() shouldContinue,
  required DirectReadingSpeak speakEnglish,
  required DirectReadingSpeak speakKorean,
  required String Function(String text) normalizeText,
  DirectReadingPause pause = Future<void>.delayed,
}) async {
  if (items.isEmpty) return;

  while (shouldContinue()) {
    for (final item in items) {
      if (!shouldContinue()) return;

      final english = normalizeText((item['chunk'] ?? '').toString());
      final meaning = normalizeText((item['translation'] ?? '').toString());

      if (english.isNotEmpty) {
        await speakEnglish(english);
      }
      if (!shouldContinue()) return;

      if (meaning.isNotEmpty) {
        await pause(const Duration(milliseconds: 250));
        if (!shouldContinue()) return;
        await speakKorean(meaning);
      }
      if (!shouldContinue()) return;

      await pause(const Duration(milliseconds: 350));
    }

    if (!shouldContinue()) return;
    await pause(const Duration(milliseconds: 700));
  }
}
