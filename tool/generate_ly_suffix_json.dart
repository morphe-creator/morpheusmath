// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ly 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'adverb',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -ly 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ly',
      'meaning_ko': '～하게, ~한 방식으로 (부사형)',
      'note_ko':
          "-ly는 형용사·명사에 붙어 부사를 만드는 접미어입니다. "
          'quick→quickly(빠르게), careful→carefully(조심스럽게)처럼 '
          '「어떤 방식으로」 동작·상태를 꾸밉니다. '
          'real→really(정말로), final→finally(마침내)처럼 뜻이 조금 달라지는 경우도 있습니다. '
          'friendly·lonely처럼 -ly로 끝나지만 접미어가 아닌 형용사는 포함하지 않습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ly',
        'grade': 'middle',
        'name_ko': '-ly 접미어',
        'name_en': 'Suffix -ly',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adverb',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ly_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ly suffix groups to $path');
}

Map<String, dynamic> _attachCloze(Map<String, dynamic> g) {
  final ess = (g['essential'] as Map).cast<String, dynamic>();
  final en = ess['en'] as String;
  final ex = g['mainExample'] as String;
  final cfg = _clozeFor[en]!;
  final blank = cfg.blank;
  final sentence = ex.replaceAll(RegExp('\\b$blank\\b', caseSensitive: false), '_____');
  return {
    ...g,
    'difference': '',
    'cloze': {
      'sentence': sentence.contains('_____') ? sentence : '$sentence _____',
      'blank_form': blank,
      'example_ko': g['example_ko'],
      'agreement': cfg.agreement,
      'verb_forms': {'base': en, ...cfg.extraForms},
    },
  };
}

class _ClozeCfg {
  const _ClozeCfg({
    required this.blank,
    required this.agreement,
    this.extraForms = const {},
  });

  final String blank;
  final Map<String, dynamic> agreement;
  final Map<String, String> extraForms;
}

Map<String, dynamic> _g(
  String en,
  String ko, {
  required int priority,
  required String structureKo,
  required List<Map<String, String>> parts,
  required List<(String, String)> syns,
  required List<(String, String)> ants,
  required String ex,
  required String exampleKo,
}) {
  return {
    'essential': {'en': en, 'ko': ko, 'priority': priority},
    'morpheme': {
      'structure_ko': structureKo,
      'parts': parts,
    },
    'mainExample': ex,
    'example_ko': exampleKo,
    'synonyms': [for (final s in syns) {'en': s.$1, 'ko': s.$2}],
    'antonyms': [for (final a in ants) {'en': a.$1, 'ko': a.$2}],
  };
}

final _groups = <Map<String, dynamic>>[
  _g(
    'quickly',
    '빠르게',
    priority: 3,
    structureKo: 'quick(빠른) + ly(～하게) = 빠르게',
    parts: [
      {'form': 'quick', 'role': 'root', 'meaning_ko': '빠른'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('rapidly', '빠르게'), ('fast', '빨리')],
    ants: [('slowly', '천천히')],
    ex: 'She quickly finished her homework before dinner.',
    exampleKo: '그녀는 저녁 전에 숙제를 빠르게 끝냈다.',
  ),
  _g(
    'slowly',
    '천천히',
    priority: 3,
    structureKo: 'slow(느린) + ly(～하게) = 천천히',
    parts: [
      {'form': 'slow', 'role': 'root', 'meaning_ko': '느린'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('gradually', '점차'), ('leisurely', '여유 있게')],
    ants: [('quickly', '빠르게'), ('rapidly', '신속하게')],
    ex: 'The old man walked slowly across the street.',
    exampleKo: '그 노인은 길을 천천히 건넜다.',
  ),
  _g(
    'carefully',
    '조심스럽게, 신중하게',
    priority: 3,
    structureKo: 'careful(조심하는) + ly(～하게) = 조심스럽게',
    parts: [
      {'form': 'careful', 'role': 'root', 'meaning_ko': '조심하는'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('cautiously', '신중하게'), ('gingerly', '조심스럽게')],
    ants: [('carelessly', '부주의하게')],
    ex: 'Carry the glass vase carefully into the kitchen.',
    exampleKo: '유리 화병을 조심스럽게 부엌으로 옮겨라.',
  ),
  _g(
    'suddenly',
    '갑자기',
    priority: 3,
    structureKo: 'sudden(갑작스러운) + ly(～하게) = 갑자기',
    parts: [
      {'form': 'sudden', 'role': 'root', 'meaning_ko': '갑작스러운'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('abruptly', '갑작스레'), ('instantly', '즉시')],
    ants: [('gradually', '점차'), ('slowly', '천천히')],
    ex: 'The lights went out suddenly during the storm.',
    exampleKo: '폭풍 중에 불이 갑자기 꺼졌다.',
  ),
  _g(
    'really',
    '정말로, 진짜로',
    priority: 3,
    structureKo: 'real(진짜의) + ly(～하게) = 정말로',
    parts: [
      {'form': 'real', 'role': 'root', 'meaning_ko': '진짜의'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('truly', '진정으로'), ('actually', '실제로')],
    ants: [('falsely', '거짓으로'), ('supposedly', '겉으로는')],
    ex: 'I really enjoyed the school science fair.',
    exampleKo: '나는 학교 과학 박람회를 정말 즐겼다.',
  ),
  _g(
    'finally',
    '마침내, 드디어',
    priority: 3,
    structureKo: 'final(마지막의) + ly(～하게) = 마침내',
    parts: [
      {'form': 'final', 'role': 'root', 'meaning_ko': '마지막의'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('eventually', '결국'), ('ultimately', '궁극적으로')],
    ants: [('initially', '처음에'), ('first', '먼저')],
    ex: 'We finally reached the top of the mountain.',
    exampleKo: '우리는 마침내 산 정상에 도착했다.',
  ),
  _g(
    'fortunately',
    '다행히',
    priority: 2,
    structureKo: 'fortunate(운이 좋은) + ly(～하게) = 다행히',
    parts: [
      {'form': 'fortunate', 'role': 'root', 'meaning_ko': '운이 좋은'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('luckily', '운 좋게'), ('happily', '다행히')],
    ants: [('unfortunately', '불행히도'), ('sadly', '슬프게도')],
    ex: 'Fortunately, no one was hurt in the small fire.',
    exampleKo: '다행히 작은 화재에서 다친 사람은 없었다.',
  ),
  _g(
    'probably',
    '아마, ~일 것이다',
    priority: 2,
    structureKo: 'probable(그럴듯한) + ly(～하게) = 아마',
    parts: [
      {'form': 'probable', 'role': 'root', 'meaning_ko': '그럴듯한'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('likely', '아마'), ('perhaps', '아마도')],
    ants: [('certainly', '확실히'), ('definitely', '분명히')],
    ex: 'It will probably rain this afternoon.',
    exampleKo: '오늘 오후에는 아마 비가 올 것이다.',
  ),
  _g(
    'immediately',
    '즉시, 곧바로',
    priority: 2,
    structureKo: 'immediate(즉각적인) + ly(～하게) = 즉시',
    parts: [
      {'form': 'immediate', 'role': 'root', 'meaning_ko': '즉각적인'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('instantly', '즉시'), ('promptly', '즉각')],
    ants: [('later', '나중에'), ('eventually', '결국')],
    ex: 'Call a doctor immediately if you feel dizzy.',
    exampleKo: '어지러우면 즉시 의사에게 연락하라.',
  ),
  _g(
    'gradually',
    '점차, 서서히',
    priority: 2,
    structureKo: 'gradual(점진적인) + ly(～하게) = 점차',
    parts: [
      {'form': 'gradual', 'role': 'root', 'meaning_ko': '점진적인'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('slowly', '천천히'), ('steadily', '차츰')],
    ants: [('suddenly', '갑자기'), ('abruptly', '갑작스레')],
    ex: 'The sky gradually turned orange at sunset.',
    exampleKo: '해질녘 하늘이 점차 주황색으로 변했다.',
  ),
  _g(
    'extremely',
    '극도로, 매우',
    priority: 2,
    structureKo: 'extreme(극단적인) + ly(～하게) = 극도로',
    parts: [
      {'form': 'extreme', 'role': 'root', 'meaning_ko': '극단적인'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('very', '매우'), ('highly', '매우')],
    ants: [('slightly', '약간'), ('mildly', '가볍게')],
    ex: 'The test was extremely difficult for most students.',
    exampleKo: '그 시험은 대부분 학생에게 극도로 어려웠다.',
  ),
  _g(
    'absolutely',
    '절대적으로, 완전히',
    priority: 2,
    structureKo: 'absolute(절대적인) + ly(～하게) = 절대적으로',
    parts: [
      {'form': 'absolute', 'role': 'root', 'meaning_ko': '절대적인'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('completely', '완전히'), ('totally', '전적으로')],
    ants: [('partially', '부분적으로'), ('somewhat', '다소')],
    ex: 'You must absolutely follow the lab safety rules.',
    exampleKo: '실험실 안전 규칙은 절대적으로 따라야 한다.',
  ),
  _g(
    'consequently',
    '그 결과, 따라서',
    priority: 1,
    structureKo: 'consequent(뒤따르는) + ly(～하게) = 그 결과',
    parts: [
      {'form': 'consequent', 'role': 'root', 'meaning_ko': '뒤따르는'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('therefore', '따라서'), ('thus', '그래서')],
    ants: [('however', '그러나'), ('nevertheless', '그럼에도')],
    ex: 'He missed the bus and consequently arrived late.',
    exampleKo: '그는 버스를 놓쳐 그 결과 늦게 도착했다.',
  ),
  _g(
    'inadvertently',
    '무심코, 실수로',
    priority: 1,
    structureKo: 'inadvertent(고의가 아닌) + ly(～하게) = 실수로',
    parts: [
      {'form': 'inadvertent', 'role': 'root', 'meaning_ko': '고의가 아닌'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('accidentally', '우연히'), ('unintentionally', '의도치 않게')],
    ants: [('deliberately', '일부러'), ('intentionally', '의도적으로')],
    ex: 'She inadvertently left her notebook in the library.',
    exampleKo: '그녀는 무심코 공부 노트를 도서관에 두고 왔다.',
  ),
  _g(
    'ostensibly',
    '겉보기에는, 표면상',
    priority: 1,
    structureKo: 'ostensible(겉보기의) + ly(～하게) = 겉보기에는',
    parts: [
      {'form': 'ostensible', 'role': 'root', 'meaning_ko': '겉보기의'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('apparently', '겉보기에'), ('seemingly', '듯한')],
    ants: [('actually', '실제로'), ('genuinely', '진심으로')],
    ex: 'The meeting was ostensibly about budget cuts.',
    exampleKo: '그 회의는 겉보기에는 예산 삭감에 관한 것이었다.',
  ),
  _g(
    'unequivocally',
    '명확하게, 분명하게',
    priority: 1,
    structureKo: 'unequivocal(명확한) + ly(～하게) = 명확하게',
    parts: [
      {'form': 'unequivocal', 'role': 'root', 'meaning_ko': '명확한'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('clearly', '분명히'), ('unambiguously', '애매함 없이')],
    ants: [('vaguely', '모호하게'), ('ambiguously', '애매하게')],
    ex: 'The judge spoke unequivocally about the new rule.',
    exampleKo: '판사는 새 규칙에 대해 명확하게 말했다.',
  ),
  _g(
    'sporadically',
    '산발적으로, 때때로',
    priority: 1,
    structureKo: 'sporadic(산발적인) + ly(～하게) = 산발적으로',
    parts: [
      {'form': 'sporadic', 'role': 'root', 'meaning_ko': '산발적인'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('occasionally', '가끔'), ('irregularly', '불규칙하게')],
    ants: [('regularly', '규칙적으로'), ('constantly', '끊임없이')],
    ex: 'Emails arrived sporadically during the network outage.',
    exampleKo: '네트워크 장애 동안 이메일이 산발적으로 도착했다.',
  ),
  _g(
    'simultaneously',
    '동시에',
    priority: 1,
    structureKo: 'simultaneous(동시의) + ly(～하게) = 동시에',
    parts: [
      {'form': 'simultaneous', 'role': 'root', 'meaning_ko': '동시의'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '～하게'},
    ],
    syns: [('concurrently', '병행하여'), ('together', '함께')],
    ants: [('sequentially', '차례로'), ('serially', '순차적으로')],
    ex: 'Two teams worked simultaneously on different experiments.',
    exampleKo: '두 팀이 서로 다른 실험을 동시에 진행했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'quickly': _ClozeCfg(
    blank: 'quickly',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'quickly'},
  ),
  'slowly': _ClozeCfg(
    blank: 'slowly',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'slowly'},
  ),
  'carefully': _ClozeCfg(
    blank: 'carefully',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'carefully'},
  ),
  'suddenly': _ClozeCfg(
    blank: 'suddenly',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'suddenly'},
  ),
  'really': _ClozeCfg(
    blank: 'really',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'really'},
  ),
  'finally': _ClozeCfg(
    blank: 'finally',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'finally'},
  ),
  'fortunately': _ClozeCfg(
    blank: 'fortunately',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fortunately'},
  ),
  'probably': _ClozeCfg(
    blank: 'probably',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'probably'},
  ),
  'immediately': _ClozeCfg(
    blank: 'immediately',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'immediately'},
  ),
  'gradually': _ClozeCfg(
    blank: 'gradually',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'gradually'},
  ),
  'extremely': _ClozeCfg(
    blank: 'extremely',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extremely'},
  ),
  'absolutely': _ClozeCfg(
    blank: 'absolutely',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'absolutely'},
  ),
  'consequently': _ClozeCfg(
    blank: 'consequently',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'consequently'},
  ),
  'inadvertently': _ClozeCfg(
    blank: 'inadvertently',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inadvertently'},
  ),
  'ostensibly': _ClozeCfg(
    blank: 'ostensibly',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'ostensibly'},
  ),
  'unequivocally': _ClozeCfg(
    blank: 'unequivocally',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unequivocally'},
  ),
  'sporadically': _ClozeCfg(
    blank: 'sporadically',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'sporadically'},
  ),
  'simultaneously': _ClozeCfg(
    blank: 'simultaneously',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'simultaneously'},
  ),
};