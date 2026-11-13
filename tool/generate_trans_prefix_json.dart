// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 trans- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': _posFor(ess['en'] as String),
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 trans- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'trans-',
      'meaning_ko': '가로질러, 넘어서 / 옮기다, 바꾸다',
      'note_ko':
          "trans-는 'across / through / beyond'의 뜻으로, "
          'port→transport(나르다), late→translate(옮겨 말하다)처럼 '
          '한쪽에서 다른 쪽으로 넘어가거나 옮겨지는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_trans',
        'grade': 'middle',
        'name_ko': 'trans- 접두어',
        'name_en': 'Prefix trans-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_trans_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} trans- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'transport',
  'translate',
  'transform',
  'transfer',
  'transmit',
  'transplant',
  'transcend',
  'transpose',
  'transgress',
  'transcribe',
};

const _nouns = {'transaction', 'transit', 'transition'};

Map<String, dynamic> _attachCloze(Map<String, dynamic> g) {
  final ess = (g['essential'] as Map).cast<String, dynamic>();
  final en = ess['en'] as String;
  final ex = g['mainExample'] as String;
  final cfg = _clozeFor[en]!;
  final blank = cfg.blank;
  final sentence = ex.replaceAll(RegExp('\\b$blank\\b'), '_____');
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
  required String structureKo,
  required List<Map<String, String>> parts,
  required List<(String, String)> syns,
  required List<(String, String)> ants,
  required String ex,
  required String exampleKo,
}) {
  return {
    'essential': {'en': en, 'ko': ko},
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
    'transport',
    '운송하다, 수송하다 / 교통수단',
    structureKo: 'trans(가로질러) + port(나르다) = 가로질러 나르다 = 운송하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '가로질러, 넘어'},
      {'form': 'port', 'role': 'root', 'meaning_ko': '나르다'},
    ],
    syns: [('carry', '나르다'), ('ship', '배송하다'), ('move', '이동시키다')],
    ants: [('keep', '보관하다'), ('store', '저장하다')],
    ex: 'Trucks transport fresh food to the city every morning.',
    exampleKo: '트럭은 매일 아침 신선한 식품을 도시로 운송한다.',
  ),
  _g(
    'translate',
    '번역하다, 옮기다',
    structureKo: 'trans(넘어) + late(나르다, 옮기다) = (말을) 넘겨 옮기다 = 번역하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'late', 'role': 'root', 'meaning_ko': '나르다, 옮기다'},
    ],
    syns: [('interpret', '해석하다'), ('convert', '변환하다')],
    ants: [('mistranslate', '잘못 번역하다'), ('ignore', '무시하다')],
    ex: 'Can you translate this Korean sentence into English?',
    exampleKo: '이 한국어 문장을 영어로 번역할 수 있니?',
  ),
  _g(
    'transform',
    '변형시키다, 바꾸다',
    structureKo: 'trans(넘어) + form(형태) = 형태를 바꾸다 = 변형시키다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어, 바꿈'},
      {'form': 'form', 'role': 'root', 'meaning_ko': '형태'},
    ],
    syns: [('change', '바꾸다'), ('convert', '전환하다'), ('reshape', '모양을 바꾸다')],
    ants: [('preserve', '보존하다'), ('keep', '유지하다')],
    ex: 'Heat can transform ice into water.',
    exampleKo: '열은 얼음을 물로 변형시킬 수 있다.',
  ),
  _g(
    'transfer',
    '옮기다, 전학하다, 이전하다',
    structureKo: 'trans(넘어) + fer(나르다) = 넘겨 나르다 = 옮기다, 이전하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'fer', 'role': 'root', 'meaning_ko': '나르다'},
    ],
    syns: [('move', '옮기다'), ('shift', '이동하다'), ('relocate', '이전하다')],
    ants: [('keep', '유지하다'), ('retain', '보유하다')],
    ex: 'She will transfer to another school next semester.',
    exampleKo: '그녀는 다음 학기에 다른 학교로 전학할 것이다.',
  ),
  _g(
    'transaction',
    '거래, 처리',
    structureKo: 'trans(넘어) + action(행동) = 넘어가는 처리 = 거래',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어, 처리'},
      {'form': 'act', 'role': 'root', 'meaning_ko': '행동하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '행위, 결과'},
    ],
    syns: [('deal', '거래'), ('exchange', '교환'), ('payment', '지불')],
    ants: [('gift', '선물'), ('donation', '기부')],
    ex: 'The online transaction was completed in seconds.',
    exampleKo: '온라인 거래는 몇 초 만에 완료되었다.',
  ),
  _g(
    'transparent',
    '투명한, 속이 비치는',
    structureKo: 'trans(통과) + parent(나타내다) = 빛이 통과해 보이다 = 투명한',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '통과하여'},
      {'form': 'par', 'role': 'root', 'meaning_ko': '나타내다, 보이다'},
      {'form': 'ent', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('clear', '맑은'), ('see-through', '속이 보이는')],
    ants: [('opaque', '불투명한'), ('cloudy', '흐린')],
    ex: 'The bottle is made of transparent plastic.',
    exampleKo: '그 병은 투명한 플라스틱으로 만들어졌다.',
  ),
  _g(
    'transmit',
    '전송하다, 전달하다',
    structureKo: 'trans(넘어) + mit(보내다) = 넘겨 보내다 = 전송하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'mit', 'role': 'root', 'meaning_ko': '보내다'},
    ],
    syns: [('send', '보내다'), ('broadcast', '방송하다'), ('relay', '전달하다')],
    ants: [('receive', '받다'), ('block', '차단하다')],
    ex: 'Satellites transmit weather data to scientists.',
    exampleKo: '위성은 기상 데이터를 과학자들에게 전송한다.',
  ),
  _g(
    'transplant',
    '이식하다, 옮겨 심다',
    structureKo: 'trans(옮겨) + plant(심다) = 옮겨 심다 = 이식하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '옮겨'},
      {'form': 'plant', 'role': 'root', 'meaning_ko': '심다'},
    ],
    syns: [('relocate', '옮기다'), ('graft', '접목하다')],
    ants: [('remove', '제거하다'), ('uproot', '뿌리뽑다')],
    ex: 'Gardeners transplant seedlings into larger pots.',
    exampleKo: '정원사들은 묘목을 더 큰 화분으로 옮겨 심는다.',
  ),
  _g(
    'transatlantic',
    '대서양을 가로지르는',
    structureKo: 'trans(가로질러) + atlantic(대서양) = 대서양을 가로지르는',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '가로질러'},
      {'form': 'atlantic', 'role': 'root', 'meaning_ko': '대서양'},
    ],
    syns: [('cross-Atlantic', '대서양 횡단의')],
    ants: [('domestic', '국내의'), ('local', '지역의')],
    ex: 'A transatlantic cable connects Europe and North America.',
    exampleKo: '대서양 횡단 케이블이 유럽과 북미를 연결한다.',
  ),
  _g(
    'transcend',
    '뛰어넘다, 초월하다',
    structureKo: 'trans(넘어) + scend(오르다) = 넘어 올라가다 = 초월하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'scend', 'role': 'root', 'meaning_ko': '오르다'},
    ],
    syns: [('surpass', '뛰어넘다'), ('exceed', '초과하다'), ('go beyond', '넘어서다')],
    ants: [('fall short', '미치지 못하다'), ('limit', '제한하다')],
    ex: 'Great art can transcend language barriers.',
    exampleKo: '위대한 예술은 언어 장벽을 초월할 수 있다.',
  ),
  _g(
    'transcontinental',
    '대륙 횡단의',
    structureKo: 'trans(가로질러) + continental(대륙의) = 대륙을 가로지르는',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '가로질러'},
      {'form': 'continental', 'role': 'root', 'meaning_ko': '대륙의'},
    ],
    syns: [('cross-continental', '대륙 횡단의')],
    ants: [('regional', '지역의'), ('local', '지역의')],
    ex: 'They took a transcontinental train across the country.',
    exampleKo: '그들은 나라를 가로지르는 대륙 횡단 열차를 탔다.',
  ),
  _g(
    'transit',
    '통과, 운송 / 대중교통',
    structureKo: 'trans(넘어) + it(가다) = 넘어가는 것 = 통과, 운송',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'it', 'role': 'root', 'meaning_ko': '가다'},
    ],
    syns: [('passage', '통과'), ('transport', '운송'), ('commute', '통근')],
    ants: [('stay', '머무름'), ('stop', '정지')],
    ex: 'Use public transit to reduce traffic in the city.',
    exampleKo: '도시의 교통 혼잡을 줄이려면 대중교통을 이용하세요.',
  ),
  _g(
    'transition',
    '전환, 이행, 변화 과정',
    structureKo: 'trans(넘어) + ition(가는 것) = 넘어가는 과정 = 전환',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'it', 'role': 'root', 'meaning_ko': '가다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '과정, 상태'},
    ],
    syns: [('change', '변화'), ('shift', '이동'), ('passage', '이행')],
    ants: [('stability', '안정'), ('continuity', '연속성')],
    ex: 'The transition from summer to fall brings cooler air.',
    exampleKo: '여름에서 가을로의 전환은 더 서늘한 공기를 가져온다.',
  ),
  _g(
    'transpose',
    '위치를 바꾸다, 전치하다',
    structureKo: 'trans(넘어) + pose(놓다) = 넘겨 놓다 = 위치를 바꾸다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어, 바꿈'},
      {'form': 'pose', 'role': 'root', 'meaning_ko': '놓다'},
    ],
    syns: [('rearrange', '재배열하다'), ('switch', '바꾸다')],
    ants: [('keep order', '순서 유지')],
    ex: 'In music class we learned to transpose a simple melody.',
    exampleKo: '음악 시간에 우리는 간단한 멜로디를 전조하는 법을 배웠다.',
  ),
  _g(
    'translucent',
    '반투명한',
    structureKo: 'trans(통과) + lucent(빛나다) = 빛이 통과하는 = 반투명한',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '통과하여'},
      {'form': 'luc', 'role': 'root', 'meaning_ko': '빛'},
      {'form': 'ent', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('semi-transparent', '반투명한'), ('cloudy clear', '뿌옇게 비치는')],
    ants: [('opaque', '불투명한'), ('transparent', '완전히 투명한')],
    ex: 'The translucent curtain softens the afternoon sunlight.',
    exampleKo: '반투명 커튼이 오후 햇빛을 부드럽게 만든다.',
  ),
  _g(
    'transverse',
    '가로의, 횡단의',
    structureKo: 'trans(가로질러) + verse(돌다, 가다) = 가로로 지나가는 = 가로의',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '가로질러'},
      {'form': 'verse', 'role': 'root', 'meaning_ko': '돌다, 가다'},
    ],
    syns: [('crosswise', '가로로'), ('horizontal', '수평의')],
    ants: [('longitudinal', '세로의'), ('vertical', '수직의')],
    ex: 'Draw a transverse line across the rectangle.',
    exampleKo: '직사각형 가로지르는 선을 그으세요.',
  ),
  _g(
    'transgress',
    '(규칙·법을) 위반하다',
    structureKo: 'trans(넘어) + gress(가다) = (경계를) 넘어가다 = 위반하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'gress', 'role': 'root', 'meaning_ko': '가다'},
    ],
    syns: [('violate', '위반하다'), ('break', '어기다'), ('offend', '위배하다')],
    ants: [('obey', '따르다'), ('follow', '준수하다'), ('comply', '순응하다')],
    ex: 'Do not transgress the school safety rules.',
    exampleKo: '학교 안전 규칙을 위반하지 마라.',
  ),
  _g(
    'transcribe',
    '받아 적다, 전사하다',
    structureKo: 'trans(넘어) + scribe(쓰다) = (말을 글로) 옮겨 쓰다 = 전사하다',
    parts: [
      {'form': 'trans', 'role': 'prefix', 'meaning_ko': '옮겨'},
      {'form': 'scribe', 'role': 'root', 'meaning_ko': '쓰다'},
    ],
    syns: [('write down', '적다'), ('record', '기록하다'), ('copy', '옮겨 적다')],
    ants: [('improvise', '즉흥하다'), ('ignore', '무시하다')],
    ex: 'Please transcribe the interview notes into a clean report.',
    exampleKo: '인터뷰 메모를 깔끔한 보고서로 받아 적어 주세요.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'transport': _ClozeCfg(
    blank: 'transport',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'transports', 'past': 'transported'},
  ),
  'translate': _ClozeCfg(
    blank: 'translate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'translates', 'past': 'translated'},
  ),
  'transform': _ClozeCfg(
    blank: 'transform',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'transforms', 'past': 'transformed'},
  ),
  'transfer': _ClozeCfg(
    blank: 'transfer',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'transfers', 'past': 'transferred'},
  ),
  'transaction': _ClozeCfg(
    blank: 'transaction',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'transaction'},
  ),
  'transparent': _ClozeCfg(
    blank: 'transparent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'transparent'},
  ),
  'transmit': _ClozeCfg(
    blank: 'transmit',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'transmits', 'past': 'transmitted'},
  ),
  'transplant': _ClozeCfg(
    blank: 'transplant',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'transplants', 'past': 'transplanted'},
  ),
  'transatlantic': _ClozeCfg(
    blank: 'transatlantic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'transatlantic'},
  ),
  'transcend': _ClozeCfg(
    blank: 'transcend',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'transcends', 'past': 'transcended'},
  ),
  'transcontinental': _ClozeCfg(
    blank: 'transcontinental',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'transcontinental'},
  ),
  'transit': _ClozeCfg(
    blank: 'transit',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'transit'},
  ),
  'transition': _ClozeCfg(
    blank: 'transition',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'transition'},
  ),
  'transpose': _ClozeCfg(
    blank: 'transpose',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'transposes', 'past': 'transposed'},
  ),
  'translucent': _ClozeCfg(
    blank: 'translucent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'translucent'},
  ),
  'transverse': _ClozeCfg(
    blank: 'transverse',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'transverse'},
  ),
  'transgress': _ClozeCfg(
    blank: 'transgress',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'transgresses', 'past': 'transgressed'},
  ),
  'transcribe': _ClozeCfg(
    blank: 'transcribe',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'transcribes', 'past': 'transcribed'},
  ),
};