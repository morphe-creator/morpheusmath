// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 anti- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 anti- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'anti-',
      'meaning_ko': '반대, 대항 / 방지 / 앞서(일부)',
      'note_ko':
          "anti-는 주로 'against / opposite / prevention'의 뜻입니다. "
          'social→antisocial(사회에 반대), virus→antivirus(바이러스 방지)처럼 '
          '맞서거나 막는 의미가 많습니다. '
          'anticipate(앞서 잡다), anticlockwise(시계 반대)처럼 「앞서·반대 방향」 뜻도 있습니다. '
          'antenna·antique처럼 anti- 접두어가 아닌 단어는 포함하지 않습니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_anti',
        'grade': 'middle',
        'name_ko': 'anti- 접두어',
        'name_en': 'Prefix anti-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_anti_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} anti- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {'anticipate', 'antagonize'};

const _nouns = {
  'antibiotic',
  'antidote',
  'antibody',
  'antibacterial',
  'antipollution',
  'antivirus',
  'antipathy',
  'antithesis',
  'antagonist',
  'antifreeze',
  'antimatter',
  'antiparticle',
  'antipode',
};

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
    'antibiotic',
    '항생제',
    structureKo: 'anti(대항) + bio(생명) + tic = 생명체에 대항하는 = 항생제',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항, 방지'},
      {'form': 'bio', 'role': 'root', 'meaning_ko': '생명'},
      {'form': 'tic', 'role': 'suffix', 'meaning_ko': '~제, ~적인'},
    ],
    syns: [('medicine', '약'), ('drug', '약물')],
    ants: [('bacteria', '세균'), ('infection', '감염')],
    ex: 'The doctor prescribed an antibiotic for the infection.',
    exampleKo: '의사는 감염에 항생제를 처방했다.',
  ),
  _g(
    'antidote',
    '해독제',
    structureKo: 'anti(대항) + dote(주다) = 독에 대항해 주는 것 = 해독제',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항'},
      {'form': 'dote', 'role': 'root', 'meaning_ko': '주다'},
    ],
    syns: [('remedy', '치료제'), ('cure', '치료법')],
    ants: [('poison', '독'), ('venom', '독액')],
    ex: 'They kept an antidote ready in the lab.',
    exampleKo: '그들은 실험실에 해독제를 준비해 두었다.',
  ),
  _g(
    'antibody',
    '항체',
    structureKo: 'anti(대항) + body(몸) = 몸이 만든 대항 물질 = 항체',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항'},
      {'form': 'body', 'role': 'root', 'meaning_ko': '몸, 물질'},
    ],
    syns: [('defense protein', '방어 단백질'), ('immune response', '면역 반응')],
    ants: [('antigen', '항원'), ('virus', '바이러스')],
    ex: 'Your body produces antibodies after a vaccine.',
    exampleKo: '몸은 백신 접종 후 항체를 생성한다.',
  ),
  _g(
    'antisocial',
    '반사회적인',
    structureKo: 'anti(반대) + social(사회의) = 사회에 반대하는 = 반사회적인',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'social', 'role': 'root', 'meaning_ko': '사회의'},
    ],
    syns: [('unfriendly', '불친절한'), ('hostile', '적대적인')],
    ants: [('friendly', '친근한'), ('sociable', '사교적인')],
    ex: 'Antisocial behavior can hurt classroom trust.',
    exampleKo: '반사회적 행동은 교실의 신뢰를 해칠 수 있다.',
  ),
  _g(
    'anticlockwise',
    '시계 반대 방향의',
    structureKo: 'anti(반대) + clockwise(시계 방향) = 시계 반대 = 반시계 방향',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'clockwise', 'role': 'root', 'meaning_ko': '시계 방향'},
    ],
    syns: [('counterclockwise', '반시계 방향')],
    ants: [('clockwise', '시계 방향')],
    ex: 'Turn the knob anticlockwise to open the lid.',
    exampleKo: '뚜껑을 열려면 손잡이를 시계 반대 방향으로 돌리세요.',
  ),
  _g(
    'antibacterial',
    '항균의, 세균을 막는',
    structureKo: 'anti(대항) + bacterial(세균의) = 세균에 맞서는 = 항균의',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항, 방지'},
      {'form': 'bacterial', 'role': 'root', 'meaning_ko': '세균의'},
    ],
    syns: [('germ-fighting', '균을 막는'), ('disinfecting', '살균하는')],
    ants: [('germ-friendly', '세균 친화적'), ('infected', '감염된')],
    ex: 'Use antibacterial soap before treating a small cut.',
    exampleKo: '작은 상처를 치료하기 전에 항균 비누를 사용하세요.',
  ),
  _g(
    'antipollution',
    '오염 방지의, 대기 오염에 맞서는',
    structureKo: 'anti(대항) + pollution(오염) = 오염에 맞서는 = 오염 방지의',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항, 방지'},
      {'form': 'pollution', 'role': 'root', 'meaning_ko': '오염'},
    ],
    syns: [('eco-friendly policy', '친환경 정책'), ('clean-air effort', '대기 정화 노력')],
    ants: [('polluting', '오염시키는'), ('harmful smoke', '유해 연기')],
    ex: 'Students joined an antipollution campaign near the river.',
    exampleKo: '학생들은 강가 오염 방지 캠페인에 참여했다.',
  ),
  _g(
    'anticipate',
    '예상하다, 기대하다',
    structureKo: 'anti(앞서) + cip(잡다) + ate = 앞서 잡다 = 예상하다',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '앞서'},
      {'form': 'cip', 'role': 'root', 'meaning_ko': '잡다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '하다'},
    ],
    syns: [('expect', '기대하다'), ('foresee', '예견하다'), ('predict', '예측하다')],
    ants: [('ignore', '무시하다'), ('overlook', '간과하다')],
    ex: 'We anticipate heavy traffic before the holiday.',
    exampleKo: '우리는 연휴 전 교통 체증을 예상한다.',
  ),
  _g(
    'antivirus',
    '바이러스 백신(프로그램)',
    structureKo: 'anti(대항) + virus(바이러스) = 바이러스에 대항 = 백신',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항, 방지'},
      {'form': 'virus', 'role': 'root', 'meaning_ko': '바이러스'},
    ],
    syns: [('security software', '보안 프로그램'), ('protection', '보호')],
    ants: [('malware', '악성 코드'), ('virus', '바이러스')],
    ex: 'Install antivirus software to protect your laptop.',
    exampleKo: '노트북을 보호하려면 백신 프로그램을 설치하세요.',
  ),
  _g(
    'antipathy',
    '반감, 혐오',
    structureKo: 'anti(반대) + pathy(감정) = 반대 감정 = 반감',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'pathy', 'role': 'root', 'meaning_ko': '감정'},
    ],
    syns: [('dislike', '싫어함'), ('hostility', '적대감'), ('aversion', '혐오')],
    ants: [('liking', '호감'), ('affection', '애정'), ('sympathy', '동정')],
    ex: 'He felt antipathy toward unfair rules.',
    exampleKo: '그는 불공정한 규칙에 반감을 느꼈다.',
  ),
  _g(
    'antiseptic',
    '소독의, 방부의',
    structureKo: 'anti(방지) + sept(썩다) + ic = 썩음을 막는 = 소독의',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '방지'},
      {'form': 'sept', 'role': 'root', 'meaning_ko': '썩다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('disinfectant', '소독제'), ('sterile', '무균의')],
    ants: [('dirty', '더러운'), ('infected', '감염된')],
    ex: 'Clean the cut with antiseptic liquid.',
    exampleKo: '상처를 소독 액체로 깨끗이 씻으세요.',
  ),
  _g(
    'antithesis',
    '정반대, 대조',
    structureKo: 'anti(반대) + thesis(놓다) = 반대로 놓은 것 = 정반대',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'thesis', 'role': 'root', 'meaning_ko': '놓다, 주장'},
    ],
    syns: [('opposite', '반대'), ('contrast', '대조')],
    ants: [('thesis', '주장'), ('agreement', '일치')],
    ex: 'Silence was the antithesis of the noisy parade.',
    exampleKo: '침묵은 시끄러운 퍼레이드의 정반대였다.',
  ),
  _g(
    'antagonist',
    '적대자, 반대 역할',
    structureKo: 'anti(대항) + agon(싸움) + ist = 싸움에 맞서는 사람 = 적대자',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항'},
      {'form': 'agon', 'role': 'root', 'meaning_ko': '싸움'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('enemy', '적'), ('opponent', '상대'), ('rival', '경쟁자')],
    ants: [('protagonist', '주인공'), ('ally', '동맹'), ('friend', '친구')],
    ex: 'The antagonist in the story tricks the hero.',
    exampleKo: '이야기의 적대자는 영웅을 속인다.',
  ),
  _g(
    'antifreeze',
    '부동액',
    structureKo: 'anti(방지) + freeze(얼다) = 얼음을 막는 = 부동액',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '방지'},
      {'form': 'freeze', 'role': 'root', 'meaning_ko': '얼다'},
    ],
    syns: [('coolant', '냉각수')],
    ants: [('ice', '얼음'), ('freezing', '결빙')],
    ex: 'Add antifreeze before driving in winter.',
    exampleKo: '겨울에 운전하기 전에 부동액을 넣으세요.',
  ),
  _g(
    'antimatter',
    '반물질',
    structureKo: 'anti(반대) + matter(물질) = 반대 물질 = 반물질',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'matter', 'role': 'root', 'meaning_ko': '물질'},
    ],
    syns: [('opposite matter', '반대 물질')],
    ants: [('matter', '물질'), ('normal particle', '일반 입자')],
    ex: 'Scientists study antimatter in advanced physics labs.',
    exampleKo: '과학자들은 고급 물리 실험실에서 반물질을 연구한다.',
  ),
  _g(
    'antiparticle',
    '반입자',
    structureKo: 'anti(반대) + particle(입자) = 반대 입자 = 반입자',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'particle', 'role': 'root', 'meaning_ko': '입자'},
    ],
    syns: [('opposite particle', '반대 입자')],
    ants: [('particle', '입자')],
    ex: 'Each particle may have a matching antiparticle.',
    exampleKo: '각 입자는 짝이 되는 반입자를 가질 수 있다.',
  ),
  _g(
    'antagonize',
    '적대감을 불러일으키다',
    structureKo: 'anti(대항) + agon(싸움) + ize = 싸움을 일으키다 = 적대감을 불러일으키다',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '대항'},
      {'form': 'agon', 'role': 'root', 'meaning_ko': '싸움'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '만들다, 하다'},
    ],
    syns: [('provoke', '자극하다'), ('annoy', '짜증나게 하다'), ('oppose', '반대하다')],
    ants: [('please', '기쁘게 하다'), ('calm', '진정시키다')],
    ex: 'Rude comments antagonize people in online chats.',
    exampleKo: '무례한 댓글은 온라인 채팅에서 사람들의 적대감을 불러일으킨다.',
  ),
  _g(
    'antipode',
    '정반대편, 대척점',
    structureKo: 'anti(반대) + pode(발) = 반대편 발밑 = 정반대편',
    parts: [
      {'form': 'anti', 'role': 'prefix', 'meaning_ko': '반대'},
      {'form': 'pode', 'role': 'root', 'meaning_ko': '발, 발밑'},
    ],
    syns: [('opposite point', '정반대편'), ('counterpart', '대응물')],
    ants: [('same place', '같은 곳'), ('neighbor', '이웃')],
    ex: 'Australia is often called the antipode of Europe.',
    exampleKo: '호주는 종종 유럽의 정반대편이라 불린다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'antibiotic': _ClozeCfg(
    blank: 'antibiotic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antibiotic'},
  ),
  'antidote': _ClozeCfg(
    blank: 'antidote',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antidote'},
  ),
  'antibody': _ClozeCfg(
    blank: 'antibodies',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'antibody'},
  ),
  'antisocial': _ClozeCfg(
    blank: 'Antisocial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antisocial'},
  ),
  'anticlockwise': _ClozeCfg(
    blank: 'anticlockwise',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'anticlockwise'},
  ),
  'antibacterial': _ClozeCfg(
    blank: 'antibacterial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'antibacterial'},
  ),
  'antipollution': _ClozeCfg(
    blank: 'antipollution',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'antipollution'},
  ),
  'anticipate': _ClozeCfg(
    blank: 'anticipate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'anticipates', 'past': 'anticipated'},
  ),
  'antivirus': _ClozeCfg(
    blank: 'antivirus',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'antivirus'},
  ),
  'antipathy': _ClozeCfg(
    blank: 'antipathy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antipathy'},
  ),
  'antiseptic': _ClozeCfg(
    blank: 'antiseptic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'antiseptic'},
  ),
  'antithesis': _ClozeCfg(
    blank: 'antithesis',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antithesis'},
  ),
  'antagonist': _ClozeCfg(
    blank: 'antagonist',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antagonist'},
  ),
  'antifreeze': _ClozeCfg(
    blank: 'antifreeze',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'antifreeze'},
  ),
  'antimatter': _ClozeCfg(
    blank: 'antimatter',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'antimatter'},
  ),
  'antiparticle': _ClozeCfg(
    blank: 'antiparticle',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antiparticle'},
  ),
  'antagonize': _ClozeCfg(
    blank: 'antagonize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'antagonizes', 'past': 'antagonized'},
  ),
  'antipode': _ClozeCfg(
    blank: 'antipode',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antipode'},
  ),
};