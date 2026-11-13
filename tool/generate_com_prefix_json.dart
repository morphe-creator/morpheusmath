// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 com- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 com- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'com-',
      'meaning_ko': '함께, 같이 / 완전히',
      'note_ko':
          "com-는 'together / with' 또는 'completely'의 뜻으로, "
          'bine→combine(함께 묶다), munic→communicate(함께 나누다), pare→compare(나란히 비교하다)처럼 '
          '여럿이 함께 하거나 하나로 모이는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_com',
        'grade': 'middle',
        'name_ko': 'com- 접두어',
        'name_en': 'Prefix com-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_com_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} com- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'combine',
  'communicate',
  'compare',
  'compete',
  'complete',
  'compose',
  'compress',
  'connect',
  'contain',
  'contribute',
};

const _nouns = {'comfort', 'command', 'community', 'company', 'comment'};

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
    'combine',
    '결합하다, 합치다',
    structureKo: 'com(함께) + bine(묶다) = 함께 묶다 = 결합하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'bine', 'role': 'root', 'meaning_ko': '묶다'},
    ],
    syns: [('mix', '섞다'), ('join', '합치다'), ('merge', '병합하다')],
    ants: [('separate', '분리하다'), ('split', '나누다')],
    ex: 'Farmers combine milk and fruit to make smoothies.',
    exampleKo: '농부들은 우유와 과일을 결합해 스무디를 만든다.',
  ),
  _g(
    'communicate',
    '의사소통하다, 전달하다',
    structureKo: 'com(함께) + munic(나누다) + ate = 함께 나누다 = 의사소통하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'munic', 'role': 'root', 'meaning_ko': '나누다, 공유하다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '하다'},
    ],
    syns: [('talk', '이야기하다'), ('share', '나누다'), ('express', '표현하다')],
    ants: [('hide', '숨기다'), ('ignore', '무시하다')],
    ex: 'Good teams communicate clearly during group projects.',
    exampleKo: '좋은 팀은 모둠 과제 중에 분명하게 의사소통한다.',
  ),
  _g(
    'compare',
    '비교하다',
    structureKo: 'com(함께) + pare(나란히) = 나란히 놓다 = 비교하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께, 나란히'},
      {'form': 'pare', 'role': 'root', 'meaning_ko': '나란히 놓다'},
    ],
    syns: [('contrast', '대조하다'), ('match', '맞추어 보다'), ('weigh', '저울질하다')],
    ants: [('ignore differences', '차이 무시')],
    ex: 'Compare the two charts before you answer.',
    exampleKo: '답하기 전에 두 도표를 비교하세요.',
  ),
  _g(
    'compete',
    '경쟁하다',
    structureKo: 'com(함께) + pete(달려가다) = 함께 달리다 = 경쟁하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'pete', 'role': 'root', 'meaning_ko': '달려가다, 추구하다'},
    ],
    syns: [('rival', '경쟁하다'), ('contest', '겨루다'), ('race', '달리다')],
    ants: [('cooperate', '협력하다'), ('share', '나누다')],
    ex: 'Athletes compete for medals at the summer games.',
    exampleKo: '선수들은 하계 대회에서 메달을 놓고 경쟁한다.',
  ),
  _g(
    'complete',
    '완성하다, 완료하다',
    structureKo: 'com(완전히) + plete(채우다) = 완전히 채우다 = 완성하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'plete', 'role': 'root', 'meaning_ko': '채우다'},
    ],
    syns: [('finish', '끝내다'), ('accomplish', '완수하다'), ('fulfill', '이행하다')],
    ants: [('start', '시작하다'), ('leave unfinished', '미완성으로 두다')],
    ex: 'Please complete the form by Friday.',
    exampleKo: '금요일까지 양식을 완성해 주세요.',
  ),
  _g(
    'compose',
    '구성하다, 작곡하다, 작성하다',
    structureKo: 'com(함께) + pose(놓다) = 함께 놓아 짜다 = 구성하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'pose', 'role': 'root', 'meaning_ko': '놓다'},
    ],
    syns: [('create', '만들다'), ('write', '쓰다'), ('arrange', '배열하다')],
    ants: [('destroy', '파괴하다'), ('scatter', '흩뜨리다')],
    ex: 'She will compose a short song for the school concert.',
    exampleKo: '그녀는 학교 콘서트를 위해 짧은 노래를 작곡할 것이다.',
  ),
  _g(
    'compress',
    '압축하다, 눌러 넣다',
    structureKo: 'com(세게, 함께) + press(누르다) = 세게 눌러 = 압축하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '세게, 함께'},
      {'form': 'press', 'role': 'root', 'meaning_ko': '누르다'},
    ],
    syns: [('squeeze', '짜다'), ('compact', '압축하다'), ('shrink', '줄이다')],
    ants: [('expand', '확장하다'), ('stretch', '늘리다')],
    ex: 'You can compress large files to save storage space.',
    exampleKo: '저장 공간을 아끼려면 큰 파일을 압축할 수 있다.',
  ),
  _g(
    'connect',
    '연결하다',
    structureKo: 'com(함께) + nect(묶다) = 함께 묶다 = 연결하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'nect', 'role': 'root', 'meaning_ko': '묶다'},
    ],
    syns: [('link', '연결하다'), ('join', '잇다'), ('attach', '붙이다')],
    ants: [('disconnect', '연결 끊다'), ('separate', '분리하다')],
    ex: 'This cable connects the printer to the laptop.',
    exampleKo: '이 케이블은 프린터와 노트북을 연결한다.',
  ),
  _g(
    'contain',
    '포함하다, 담다',
    structureKo: 'com(안에) + tain(잡다) = 안에 잡아 담다 = 포함하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '안에, 함께'},
      {'form': 'tain', 'role': 'root', 'meaning_ko': '잡다, 유지하다'},
    ],
    syns: [('hold', '담다'), ('include', '포함하다'), ('store', '보관하다')],
    ants: [('exclude', '제외하다'), ('release', '내놓다')],
    ex: 'The box contains old photos and letters.',
    exampleKo: '그 상자에는 오래된 사진과 편지가 들어 있다.',
  ),
  _g(
    'contribute',
    '기여하다, 공헌하다',
    structureKo: 'com(함께) + tribute(바치다) = 함께 바치다 = 기여하다',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'tribute', 'role': 'root', 'meaning_ko': '바치다, 기여하다'},
    ],
    syns: [('donate', '기부하다'), ('give', '주다'), ('add', '더하다')],
    ants: [('withhold', '주지 않다'), ('take', '가져가다')],
    ex: 'Many students contribute ideas to the school festival.',
    exampleKo: '많은 학생들이 학교 축제에 아이디어를 기여한다.',
  ),
  _g(
    'comfort',
    '편안함, 위로',
    structureKo: 'com(강하게) + fort(강하다) = 힘을 주다 = 편안함, 위로',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '강하게, 함께'},
      {'form': 'fort', 'role': 'root', 'meaning_ko': '강하다'},
    ],
    syns: [('ease', '편안'), ('relief', '안도'), ('coziness', '아늑함')],
    ants: [('discomfort', '불편'), ('pain', '고통'), ('distress', '괴로움')],
    ex: 'Warm tea brings comfort on cold winter days.',
    exampleKo: '따뜻한 차는 추운 겨울날 편안함을 준다.',
  ),
  _g(
    'command',
    '명령, 지휘',
    structureKo: 'com(완전히) + mand(명령하다) = 명령',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '완전히, 강하게'},
      {'form': 'mand', 'role': 'root', 'meaning_ko': '명령하다'},
    ],
    syns: [('order', '명령'), ('instruction', '지시'), ('direction', '지휘')],
    ants: [('request', '요청'), ('suggestion', '제안')],
    ex: 'The captain gave a clear command to the crew.',
    exampleKo: '선장은 승무원에게 분명한 명령을 내렸다.',
  ),
  _g(
    'community',
    '공동체, 지역 사회',
    structureKo: 'com(함께) + muni(공공의) + ty = 함께 사는 곳 = 공동체',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'muni', 'role': 'root', 'meaning_ko': '공공의, 함께하는'},
      {'form': 'ty', 'role': 'suffix', 'meaning_ko': '집단, 상태'},
    ],
    syns: [('society', '사회'), ('neighborhood', '동네'), ('group', '집단')],
    ants: [('individual', '개인'), ('isolation', '고립')],
    ex: 'Our community cleaned the park on Saturday morning.',
    exampleKo: '우리 공동체는 토요일 아침에 공원을 청소했다.',
  ),
  _g(
    'company',
    '회사 / 함께하는 사람',
    structureKo: 'com(함께) + pan(빵) + y = 함께 빵 먹는 사람 = 동료, 회사',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'pan', 'role': 'root', 'meaning_ko': '빵(함께 먹다)'},
      {'form': 'y', 'role': 'suffix', 'meaning_ko': '집단'},
    ],
    syns: [('firm', '회사'), ('business', '사업체'), ('companion', '동료')],
    ants: [('rival', '경쟁자'), ('stranger', '낯선 사람')],
    ex: 'She started a small tech company last year.',
    exampleKo: '그녀는 작년에 작은 기술 회사를 시작했다.',
  ),
  _g(
    'comment',
    '의견, 논평',
    structureKo: 'com(함께) + ment(생각) = 함께 생각하다 = 의견, 논평',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'ment', 'role': 'root', 'meaning_ko': '생각, 마음'},
    ],
    syns: [('remark', '발언'), ('note', '메모'), ('opinion', '의견')],
    ants: [('silence', '침묵'), ('ignore', '무시')],
    ex: 'Leave a kind comment on her blog post.',
    exampleKo: '그녀의 블로그 글에 친절한 댓글을 남기세요.',
  ),
  _g(
    'common',
    '공통의, 흔한',
    structureKo: 'com(함께) + mon(공유하다) = 함께 쓰는 = 공통의, 흔한',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'mon', 'role': 'root', 'meaning_ko': '공유하다, 경고하다'},
    ],
    syns: [('usual', '흔한'), ('ordinary', '보통의'), ('shared', '공유된')],
    ants: [('rare', '드문'), ('unusual', '특이한'), ('unique', '독특한')],
    ex: 'Rain is common in this region during July.',
    exampleKo: '이 지역에서는 7월에 비가 흔하다.',
  ),
  _g(
    'comfortable',
    '편안한',
    structureKo: 'com(강하게) + fort(강하다) + able = 편안한',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '강하게'},
      {'form': 'fort', 'role': 'root', 'meaning_ko': '강하다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는, ~한'},
    ],
    syns: [('cozy', '아늑한'), ('relaxed', '편안한'), ('easy', '쉬운')],
    ants: [('uncomfortable', '불편한'), ('painful', '아픈'), ('harsh', '거친')],
    ex: 'These chairs are very comfortable for long study sessions.',
    exampleKo: '이 의자들은 오래 공부할 때 매우 편안하다.',
  ),
  _g(
    'complex',
    '복잡한',
    structureKo: 'com(함께) + plex(접다) = 함께 접힌 = 복잡한',
    parts: [
      {'form': 'com', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'plex', 'role': 'root', 'meaning_ko': '접다, 엮다'},
    ],
    syns: [('complicated', '복잡한'), ('intricate', '얽힌'), ('difficult', '어려운')],
    ants: [('simple', '단순한'), ('easy', '쉬운'), ('plain', '단순한')],
    ex: 'The puzzle has a complex design with many layers.',
    exampleKo: '그 퍼즐은 여러 겹이 있는 복잡한 디자인을 갖고 있다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'combine': _ClozeCfg(
    blank: 'combine',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'combines', 'past': 'combined'},
  ),
  'communicate': _ClozeCfg(
    blank: 'communicate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'communicates', 'past': 'communicated'},
  ),
  'compare': _ClozeCfg(
    blank: 'Compare',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'compares', 'past': 'compared'},
  ),
  'compete': _ClozeCfg(
    blank: 'compete',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'competes', 'past': 'competed'},
  ),
  'complete': _ClozeCfg(
    blank: 'complete',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'completes', 'past': 'completed'},
  ),
  'compose': _ClozeCfg(
    blank: 'compose',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'composes', 'past': 'composed'},
  ),
  'compress': _ClozeCfg(
    blank: 'compress',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'compresses', 'past': 'compressed'},
  ),
  'connect': _ClozeCfg(
    blank: 'connects',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'connects', 'past': 'connected'},
  ),
  'contain': _ClozeCfg(
    blank: 'contains',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'contains', 'past': 'contained'},
  ),
  'contribute': _ClozeCfg(
    blank: 'contribute',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'contributes', 'past': 'contributed'},
  ),
  'comfort': _ClozeCfg(
    blank: 'comfort',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'comfort'},
  ),
  'command': _ClozeCfg(
    blank: 'command',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'command'},
  ),
  'community': _ClozeCfg(
    blank: 'community',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'community'},
  ),
  'company': _ClozeCfg(
    blank: 'company',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'company'},
  ),
  'comment': _ClozeCfg(
    blank: 'comment',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'comment'},
  ),
  'common': _ClozeCfg(
    blank: 'common',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'common'},
  ),
  'comfortable': _ClozeCfg(
    blank: 'comfortable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'comfortable'},
  ),
  'complex': _ClozeCfg(
    blank: 'complex',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'complex'},
  ),
};