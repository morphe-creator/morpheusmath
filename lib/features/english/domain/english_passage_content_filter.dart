import 'package:morpheusmath/core/services/passage_text_normalize.dart';

/// 사진 OCR 결과나 예전 저장 데이터에서 영어 독해 본문이 아닌 시험 문제 영역을 걷어낸다.
///
/// AI 추출 지시가 1차 방어이고, 이 필터는 문제 생성·정리요약 요청 직전의 2차 방어다.
abstract final class EnglishPassageContentFilter {
  static final _choicePrefix = RegExp(
    r'^\s*(?:[①②③④⑤⑥⑦⑧⑨⑩]|\(?[1-5A-Ea-e]\)?[.)])\s+',
  );
  static final _answerOrExplanation = RegExp(
    r'^\s*(?:정답|답|해설|풀이|오답|해답|answer|explanation|solution)\s*[:：]',
    caseSensitive: false,
  );
  static final _koreanExamStem = RegExp(
    r'(다음|윗글|위 글|주어진 글|밑줄 친|빈칸|글의 내용|글의 제목|글의 주제|글의 요지|일치하지|일치하는|알맞은 것|적절한 것|고르시오|답하시오|문항)',
  );
  static final _englishExamStem = RegExp(
    r'^(?:which of the following|according to (?:the|this) (?:passage|text)|what is the (?:main idea|best title|purpose|topic)|choose the (?:best|correct)|the underlined (?:word|part|sentence)|which statement is (?:not )?true|where should the (?:given )?sentence)',
    caseSensitive: false,
  );
  static final _inlineQuestionTail = RegExp(
    r'\s+(?:[①②③④⑤]|정답\s*[:：]|해설\s*[:：]|풀이\s*[:：])',
    caseSensitive: false,
  );

  static bool _looksLikeQuestionMaterial(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return true;
    if (_choicePrefix.hasMatch(text) ||
        _answerOrExplanation.hasMatch(text) ||
        _englishExamStem.hasMatch(text)) {
      return true;
    }
    final hasKorean = RegExp(r'[가-힣]').hasMatch(text);
    if (hasKorean && _koreanExamStem.hasMatch(text)) return true;
    // 영어 본문이 전혀 없는 한국어 안내·쪽 번호는 AI 입력에서 제외한다.
    if (!RegExp(r'[A-Za-z]').hasMatch(text)) return true;
    return false;
  }

  static String _cleanSegment(String raw) {
    var text = PassageTextNormalize.normalize(raw)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty) return '';
    final tail = _inlineQuestionTail.firstMatch(text);
    if (tail != null) text = text.substring(0, tail.start).trim();
    if (_looksLikeQuestionMaterial(text)) return '';
    return text;
  }

  /// 문장 목록에서 문제 발문·보기·정답·해설을 제외한다.
  static List<String> cleanSentences(Iterable<String> sentences) {
    final out = <String>[];
    for (final sentence in sentences) {
      for (final line in sentence.split(RegExp(r'[\r\n]+'))) {
        final cleaned = _cleanSegment(line);
        if (cleaned.isNotEmpty) out.add(cleaned);
      }
    }
    return out;
  }

  /// AI에 전달할 흐르는 영어 본문. 문장 경계 표시는 AI 입력에 필요하지 않다.
  static String cleanText(
    String raw, {
    bool keepSentenceMarkers = false,
  }) {
    final marked = raw.split(RegExp(r'(?<!:)//'));
    final parts = cleanSentences(marked);
    final separator = keepSentenceMarkers ? ' // ' : ' ';
    return parts.join(separator).replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
