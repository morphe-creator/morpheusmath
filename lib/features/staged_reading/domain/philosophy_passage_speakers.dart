/// 철학 1~2단계 본문을 해설·남자아이·여자아이 목소리로 나누는 규칙.
///
/// 원문 데이터에는 화자 칸이 없다. 본문 글자는 바꾸지 않고, 따옴표(“ ”)와
/// 앞뒤 말하기 표현으로만 나눈다. 확신할 수 없으면 해설 목소리로 둔다.
library;

import 'package:morpheusmath/core/tts/speaker_voice_presets.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

/// 왼쪽 따옴표 U+201C.
const String kPhilosophyLeftQuote = '\u201C';

/// 오른쪽 따옴표 U+201D.
const String kPhilosophyRightQuote = '\u201D';

/// 읽어 줄 때의 목소리 종류.
enum PhilosophySpeakerVoice { narrator, boy, girl }

/// 등장인물 이름으로 고른 성별. 표에 없거나 역할을 알 수 없으면 해설.
///
/// 남자아이로 둔 이름: 민수, 현우, 하준, 준호, 도윤, 서준, 지호, 태오, 유찬, 민재.
/// 여자아이로 둔 이름: 서아, 수빈, 다은, 하은, 수아, 유나, 소라, 민지, 예지, 하린, 민아, 세아, 다현, 세린.
/// 해설로 둔 이름·역할: 지우, 지민(성별을 단정하지 않음), 동생, 엄마, 선생님(체육·사서·담임 포함), 아이들, 친구, 친구들.
const Map<String, PhilosophySpeakerVoice> kPhilosophyCharacterVoices = {
  '민수': PhilosophySpeakerVoice.boy,
  '현우': PhilosophySpeakerVoice.boy,
  '하준': PhilosophySpeakerVoice.boy,
  '준호': PhilosophySpeakerVoice.boy,
  '도윤': PhilosophySpeakerVoice.boy,
  '서준': PhilosophySpeakerVoice.boy,
  '지호': PhilosophySpeakerVoice.boy,
  '태오': PhilosophySpeakerVoice.boy,
  '유찬': PhilosophySpeakerVoice.boy,
  '민재': PhilosophySpeakerVoice.boy,
  '서아': PhilosophySpeakerVoice.girl,
  '수빈': PhilosophySpeakerVoice.girl,
  '다은': PhilosophySpeakerVoice.girl,
  '하은': PhilosophySpeakerVoice.girl,
  '수아': PhilosophySpeakerVoice.girl,
  '유나': PhilosophySpeakerVoice.girl,
  '소라': PhilosophySpeakerVoice.girl,
  '민지': PhilosophySpeakerVoice.girl,
  '예지': PhilosophySpeakerVoice.girl,
  '하린': PhilosophySpeakerVoice.girl,
  '민아': PhilosophySpeakerVoice.girl,
  '세아': PhilosophySpeakerVoice.girl,
  '다현': PhilosophySpeakerVoice.girl,
  '세린': PhilosophySpeakerVoice.girl,
};

/// 등장하지만 아이 성별로 읽지 않는 이름·역할.
const Set<String> kPhilosophyNarratorNames = {
  '지우',
  '지민',
  '동생',
  '엄마',
  '선생님',
  '체육 선생님',
  '사서 선생님',
  '담임 선생님',
  '아이들',
  '몇몇 아이들',
  '친구들',
  '친구',
};

/// 본문(`story`) 또는 해설(`explain`)의 한 토막.
class PhilosophySpokenSpan {
  const PhilosophySpokenSpan({
    required this.source,
    required this.paragraphIndex,
    required this.start,
    required this.end,
    required this.voice,
    required this.speakText,
    this.characterName,
  });

  /// `story` 또는 `explain`.
  final String source;
  final int paragraphIndex;

  /// 해당 문단 문자열 안의 시작 위치. 강조에 쓰고, 본문 글자는 바꾸지 않는다.
  final int start;
  final int end;
  final PhilosophySpeakerVoice voice;
  final String speakText;
  final String? characterName;

  SpeakerVoicePreset get preset => switch (voice) {
    PhilosophySpeakerVoice.narrator => SpeakerVoicePresets.narrator,
    PhilosophySpeakerVoice.boy => SpeakerVoicePresets.youngBoy,
    PhilosophySpeakerVoice.girl => SpeakerVoicePresets.studentFemale,
  };

  bool covers(String source, int paragraphIndex, int start, int end) =>
      this.source == source &&
      this.paragraphIndex == paragraphIndex &&
      this.start == start &&
      this.end == end;
}

/// 1~3단계 일반 단원에서는 본문 읽어주기를 지원한다.
bool usesPhilosophyPassageSpeech(StagedReadingUnit unit) =>
    StagedReadingField.byId(unit.field) != null &&
    (unit.stage == 1 || unit.stage == 2 || unit.stage == 3) &&
    !unit.isExam;

/// [name]이 표에 있으면 그 목소리, 없거나 역할이면 해설.
PhilosophySpeakerVoice philosophyVoiceForName(String? name) {
  if (name == null || name.isEmpty) return PhilosophySpeakerVoice.narrator;
  return kPhilosophyCharacterVoices[name] ?? PhilosophySpeakerVoice.narrator;
}

/// 본문을 문단·문장 순으로 나누고, 그다음 해설을 해설 목소리로 이어 붙인다.
List<PhilosophySpokenSpan> philosophySpokenSpans(StagedReadingUnit unit) {
  return [
    ..._parseSection('story', unit.storyParagraphs),
    ..._parseSection('explain', unit.explainParagraphs, forceNarrator: true),
  ];
}

final List<String> _knownNames = [
  ...kPhilosophyNarratorNames,
  ...kPhilosophyCharacterVoices.keys,
]..sort((a, b) => b.length.compareTo(a.length));

const _subjectParticles = ['는', '은', '가', '이', '도', '만'];
const _obliqueParticles = [
  '에게',
  '한테',
  '을',
  '를',
  '의',
  '와',
  '과',
  '랑',
  '께',
  '보다',
  '처럼',
];

final _speechAfter = RegExp(
  r'^(?:라고|이라고)?\s*(말했어요|말했고|물었어요|물었고|대답했어요|대답했고|'
  r'했어요|했고|하고|생각했어요|생각했고|이야기했어요|이야기했고|'
  r'말하는|말한|불렀어요|불렀고)',
);

final _speechBefore = RegExp(r'(말했어요|물었어요|대답했어요|이야기했어요|속삭였어요|외쳤어요)\s*\.?\s*$');

final _mentionNoun = RegExp(r'^(?:라|이라)는\s*(약속|규칙|글|말|이름|별명)');
final _mentionCalled = RegExp(r'^(?:라고|이라고)\s*(불렀|부르는|적힌|적혀)');

class _Quote {
  const _Quote(this.start, this.end);
  final int start;
  final int end;
}

class _NameHit {
  const _NameHit(this.kind, this.name);
  final String kind;
  final String name;
}

class _Sentence {
  const _Sentence(this.start, this.end, this.text);
  final int start;
  final int end;
  final String text;
}

List<PhilosophySpokenSpan> _parseSection(
  String source,
  List<String> paragraphs, {
  bool forceNarrator = false,
}) {
  final spans = <PhilosophySpokenSpan>[];
  String? inheritName;
  var prevLast = '';
  for (var pi = 0; pi < paragraphs.length; pi++) {
    final para = paragraphs[pi];
    if (para.trim().isEmpty) continue;
    if (forceNarrator) {
      for (final sent in _splitSentences(para)) {
        final speak = _speakText(sent.text);
        if (speak.isEmpty) continue;
        spans.add(
          PhilosophySpokenSpan(
            source: source,
            paragraphIndex: pi,
            start: sent.start,
            end: sent.end,
            voice: PhilosophySpeakerVoice.narrator,
            speakText: speak,
          ),
        );
      }
      continue;
    }
    var prevSent = prevLast;
    final sents = _splitSentences(para);
    for (final sent in sents) {
      final quotes = _quotesIn(sent.text);
      if (quotes.isEmpty) {
        final speak = _speakText(sent.text);
        if (speak.isNotEmpty) {
          spans.add(
            PhilosophySpokenSpan(
              source: source,
              paragraphIndex: pi,
              start: sent.start,
              end: sent.end,
              voice: PhilosophySpeakerVoice.narrator,
              speakText: speak,
            ),
          );
        }
        prevSent = sent.text;
        continue;
      }
      final speechQuotes = <_Quote>[];
      for (final q in quotes) {
        if (_isMention(_inner(sent.text, q), _after(sent.text, q))) continue;
        speechQuotes.add(q);
      }
      if (speechQuotes.isEmpty) {
        final speak = _speakText(sent.text);
        if (speak.isNotEmpty) {
          spans.add(
            PhilosophySpokenSpan(
              source: source,
              paragraphIndex: pi,
              start: sent.start,
              end: sent.end,
              voice: PhilosophySpeakerVoice.narrator,
              speakText: speak,
            ),
          );
        }
        prevSent = sent.text;
        continue;
      }
      var cursor = 0;
      for (final q in speechQuotes) {
        if (q.start > cursor) {
          final pre = sent.text.substring(cursor, q.start);
          final speak = _speakText(pre);
          if (speak.isNotEmpty) {
            spans.add(
              PhilosophySpokenSpan(
                source: source,
                paragraphIndex: pi,
                start: sent.start + cursor,
                end: sent.start + q.start,
                voice: PhilosophySpeakerVoice.narrator,
                speakText: speak,
              ),
            );
          }
        }
        final name = _resolveSpeaker(
          sentence: sent.text,
          quote: q,
          after: _after(sent.text, q),
          prevSent: prevSent,
          inheritName: inheritName,
        );
        final voice = philosophyVoiceForName(name);
        final inner = _inner(sent.text, q);
        final speak = _speakText(inner);
        if (speak.isNotEmpty) {
          spans.add(
            PhilosophySpokenSpan(
              source: source,
              paragraphIndex: pi,
              start: sent.start + q.start,
              end: sent.start + q.end,
              voice: voice,
              speakText: speak,
              characterName: name,
            ),
          );
        }
        if (name != null && name.isNotEmpty) inheritName = name;
        cursor = q.end;
      }
      if (cursor < sent.text.length) {
        final rest = sent.text.substring(cursor);
        final speak = _speakText(rest);
        if (speak.isNotEmpty) {
          spans.add(
            PhilosophySpokenSpan(
              source: source,
              paragraphIndex: pi,
              start: sent.start + cursor,
              end: sent.end,
              voice: PhilosophySpeakerVoice.narrator,
              speakText: speak,
            ),
          );
        }
      }
      prevSent = sent.text;
    }
    prevLast = prevSent;
  }
  return spans;
}

String _inner(String text, _Quote q) {
  if (q.end - q.start >= 2 &&
      text.startsWith(kPhilosophyLeftQuote, q.start) &&
      text.startsWith(kPhilosophyRightQuote, q.end - 1)) {
    return text.substring(q.start + 1, q.end - 1);
  }
  return text.substring(q.start, q.end);
}

String _after(String text, _Quote q) =>
    q.end >= text.length ? '' : text.substring(q.end);

String _speakText(String raw) {
  return raw
      .replaceAll(kPhilosophyLeftQuote, '')
      .replaceAll(kPhilosophyRightQuote, '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

List<_Sentence> _splitSentences(String text) {
  final sents = <_Sentence>[];
  final buf = StringBuffer();
  var start = 0;
  var inQuote = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    buf.write(ch);
    if (ch == kPhilosophyLeftQuote) {
      inQuote = true;
    } else if (ch == kPhilosophyRightQuote) {
      inQuote = false;
    } else if (!inQuote && (ch == '.' || ch == '!' || ch == '?')) {
      var end = i + 1;
      while (end < text.length && (text[end] == ' ' || text[end] == '\t')) {
        buf.write(text[end]);
        end++;
      }
      sents.add(_Sentence(start, end, buf.toString()));
      buf.clear();
      start = end;
      i = end - 1;
    }
  }
  if (buf.toString().trim().isNotEmpty) {
    sents.add(_Sentence(start, text.length, buf.toString()));
  }
  return sents;
}

List<_Quote> _quotesIn(String text) {
  final out = <_Quote>[];
  var i = 0;
  while (true) {
    final a = text.indexOf(kPhilosophyLeftQuote, i);
    if (a < 0) break;
    final b = text.indexOf(kPhilosophyRightQuote, a + 1);
    if (b < 0) break;
    out.add(_Quote(a, b + 1));
    i = b + 1;
  }
  return out;
}

bool _isMention(String inner, String after) {
  final tail = after.trimLeft();
  if (_mentionNoun.hasMatch(tail)) return true;
  if (_mentionCalled.hasMatch(tail)) {
    final compact = inner.trim();
    if (compact.contains(RegExp(r'[.!? ]')) ||
        compact.contains('요') ||
        compact.endsWith('다') ||
        compact.endsWith('줘')) {
      return false;
    }
    return compact.length <= 8;
  }
  return false;
}

bool _isSpeechAfter(String after) => _speechAfter.hasMatch(after.trimLeft());

List<_NameHit> _nameHits(String text) {
  final hits = <_NameHit>[];
  var i = 0;
  while (i < text.length) {
    _NameHit? found;
    for (final name in _knownNames) {
      if (i + name.length > text.length) continue;
      if (text.substring(i, i + name.length) != name) continue;
      final rest = text.substring(i + name.length);
      var kind = 'bare';
      if (_startsWithAny(rest, _obliqueParticles)) {
        kind = 'oblique';
      } else if (rest.startsWith('이') &&
          rest.length > 1 &&
          _startsWithAny(rest.substring(1), const ['는', '가', '도', '만'])) {
        kind = 'subject';
      } else if (_startsWithAny(rest, _subjectParticles)) {
        kind = 'subject';
      }
      found = _NameHit(kind, name);
      break;
    }
    if (found != null) {
      hits.add(found);
      i += found.name.length;
    } else {
      i++;
    }
  }
  return hits;
}

bool _startsWithAny(String text, List<String> prefixes) {
  for (final p in prefixes) {
    if (text.startsWith(p)) return true;
  }
  return false;
}

String? _lastSubject(String text) {
  String? name;
  for (final hit in _nameHits(text)) {
    if (hit.kind == 'subject') name = hit.name;
  }
  return name;
}

String? _uniqueChildSubject(String text) {
  final names = <String>[];
  for (final hit in _nameHits(text)) {
    if (hit.kind != 'subject') continue;
    if (!kPhilosophyCharacterVoices.containsKey(hit.name)) continue;
    if (!names.contains(hit.name)) names.add(hit.name);
  }
  return names.length == 1 ? names.first : null;
}

bool _quoteStartsSentence(String sentence, _Quote quote) {
  return sentence.substring(0, quote.start).trim().isEmpty;
}

String? _resolveSpeaker({
  required String sentence,
  required _Quote quote,
  required String after,
  required String prevSent,
  required String? inheritName,
}) {
  final inner = _inner(sentence, quote);
  if (_isMention(inner, after)) return null;
  if (_isSpeechAfter(after)) {
    return _lastSubject(sentence.substring(0, quote.start)) ??
        _lastSubject(prevSent) ??
        inheritName;
  }
  if (_quoteStartsSentence(sentence, quote)) {
    if (prevSent.isNotEmpty && _speechBefore.hasMatch(prevSent.trim())) {
      return _lastSubject(prevSent) ?? inheritName;
    }
    return _uniqueChildSubject(prevSent);
  }
  final before = sentence.substring(0, quote.start);
  if (_speechBefore.hasMatch(before.trim())) {
    return _lastSubject(before) ?? inheritName;
  }
  return null;
}
