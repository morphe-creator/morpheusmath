/// 지문·OCR·AI 추출 텍스트의 불필요한 줄넘김을 정리합니다.
class PassageTextNormalize {
  PassageTextNormalize._();

  /// 단락 내 wrap 줄바꿈을 공백으로 이어 붙이고, 문단 구분만 유지합니다.
  static String normalize(String raw) {
    var text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
    if (text.isEmpty) return text;

    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');
    text = text.replaceAll(RegExp(r'\n[ \t]+'), '\n');
    text = text.replaceAll(RegExp(r'[ \t]+\n'), '\n');

    final paragraphChunks = text.split(RegExp(r'\n{2,}'));
    final paragraphs = <String>[];

    for (final chunk in paragraphChunks) {
      final lines = chunk
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
      if (lines.isEmpty) continue;

      final buffer = StringBuffer();
      for (final line in lines) {
        if (buffer.isEmpty) {
          buffer.write(line);
          continue;
        }
        final previous = buffer.toString();
        if (_shouldJoinWrappedLines(previous, line)) {
          if (previous.endsWith('-')) {
            buffer
              ..clear()
              ..write(previous.substring(0, previous.length - 1))
              ..write(line);
          } else {
            buffer.write(' ');
            buffer.write(line);
          }
        } else {
          buffer.write('\n');
          buffer.write(line);
        }
      }

      final paragraph = buffer
          .toString()
          .replaceAll(RegExp(r'[ \t]+'), ' ')
          .replaceAll(RegExp(r'\s+([,.;:!?])'), r'$1')
          .trim();
      if (paragraph.isNotEmpty) paragraphs.add(paragraph);
    }

    return paragraphs.join('\n\n');
  }

  static bool _shouldJoinWrappedLines(String previousLine, String nextLine) {
    if (previousLine.isEmpty || nextLine.isEmpty) return false;

    final prev = previousLine.trimRight();
    final next = nextLine.trimLeft();

    if (prev.endsWith('-')) return true;
    if (RegExp(r'^[a-z(]').hasMatch(next)) return true;
    if (RegExp(r'^[,;:\-–—]').hasMatch(next)) return true;
    if (next.startsWith('"') && !prev.endsWith('"')) return true;
    if (!RegExp(r'''[.!?](?:["'\)\]]*)?$''').hasMatch(prev)) return true;

    return false;
  }
}