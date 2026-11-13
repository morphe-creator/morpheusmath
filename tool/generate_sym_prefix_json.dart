// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 sym-/syn- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 sym-/syn- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'sym- / syn-',
      'meaning_ko': '함께, 같이 / 같은',
      'note_ko':
          "sym-/syn-는 'together / same'의 뜻으로, "
          'onym→synonym(같은 이름), pathy→sympathy(함께 느끼다), thesis→synthesis(함께 놓아 만듦)처럼 '
          '같거나 함께 이루는 의미를 나타냅니다. '
          'b, m, p 앞에서는 sym-으로, 그 외에는 syn-으로 형태가 바뀝니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_sym',
        'grade': 'middle',
        'name_ko': 'sym-/syn- 접두어',
        'name_en': 'Prefix sym- / syn-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_sym_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} sym-/syn- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'synchronize',
  'synthesize',
};

const _nouns = {
  'synonym',
  'symphony',
  'sympathy',
  'syndrome',
  'synthesis',
  'symposium',
  'symmetry',
  'synergy',
  'synapse',
  'synopsis',
  'synagogue',
  'syntax',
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
    'synonym',
    '동의어',
    structureKo: 'syn(같이) + onym(이름) = 같은 이름 = 동의어',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '같이, 같은'},
      {'form': 'onym', 'role': 'root', 'meaning_ko': '이름'},
    ],
    syns: [('equivalent', '동등어'), ('alternative word', '대체어')],
    ants: [('antonym', '반의어'), ('opposite', '반대어')],
    ex: 'The word happy has the synonym joyful.',
    exampleKo: 'happy라는 단어에는 동의어 joyful이 있다.',
  ),
  _g(
    'symphony',
    '교향곡',
    structureKo: 'sym(함께) + phony(소리) = 함께 울리는 소리 = 교향곡',
    parts: [
      {'form': 'sym', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'phony', 'role': 'root', 'meaning_ko': '소리'},
    ],
    syns: [('orchestral work', '관현악곡'), ('concert piece', '협주곡')],
    ants: [('solo', '독주'), ('silence', '침묵')],
    ex: 'The orchestra played a Beethoven symphony.',
    exampleKo: '오케스트라가 베토벤 교향곡을 연주했다.',
  ),
  _g(
    'sympathy',
    '동정, 공감',
    structureKo: 'sym(함께) + pathy(느끼다) = 함께 느끼다 = 동정',
    parts: [
      {'form': 'sym', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'pathy', 'role': 'root', 'meaning_ko': '느끼다'},
    ],
    syns: [('compassion', '연민'), ('empathy', '공감')],
    ants: [('indifference', '무관심'), ('cruelty', '잔인함')],
    ex: 'She expressed sympathy for the injured player.',
    exampleKo: '그녀는 부상당한 선수에게 동정을 표했다.',
  ),
  _g(
    'syndrome',
    '증후군, 증상군',
    structureKo: 'syn(함께) + drome(달리다) = 함께 나타나는 증상 = 증후군',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'drome', 'role': 'root', 'meaning_ko': '달리다, 나타나다'},
    ],
    syns: [('condition', '질환'), ('disorder', '장애')],
    ants: [('health', '건강'), ('wellness', '웰빙')],
    ex: 'Doctors studied the rare genetic syndrome.',
    exampleKo: '의사들은 희귀 유전 증후군을 연구했다.',
  ),
  _g(
    'synthesis',
    '종합, 합성',
    structureKo: 'syn(함께) + thesis(놓다) = 함께 놓아 만듦 = 종합',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'thesis', 'role': 'root', 'meaning_ko': '놓다, 배치하다'},
    ],
    syns: [('combination', '결합'), ('integration', '통합')],
    ants: [('analysis', '분석'), ('breakdown', '분해')],
    ex: 'The essay is a synthesis of several research papers.',
    exampleKo: '그 에세이는 여러 연구 논문의 종합이다.',
  ),
  _g(
    'symposium',
    '심포지엄, 학술 토론회',
    structureKo: 'sym(함께) + posium(앉다) = 함께 앉아 토론 = 심포지엄',
    parts: [
      {'form': 'sym', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'posium', 'role': 'root', 'meaning_ko': '앉다, 모이다'},
    ],
    syns: [('conference', '학회'), ('forum', '토론회')],
    ants: [('soliloquy', '독백'), ('isolation', '고립')],
    ex: 'Scientists attended a symposium on climate change.',
    exampleKo: '과학자들은 기후 변화 심포지엄에 참석했다.',
  ),
  _g(
    'symmetry',
    '대칭',
    structureKo: 'sym(같이) + metry(측정) = 같이 측정되는 = 대칭',
    parts: [
      {'form': 'sym', 'role': 'prefix', 'meaning_ko': '같이, 함께'},
      {'form': 'metry', 'role': 'root', 'meaning_ko': '측정'},
    ],
    syns: [('balance', '균형'), ('proportion', '비례')],
    ants: [('asymmetry', '비대칭'), ('imbalance', '불균형')],
    ex: 'The butterfly wings show perfect symmetry.',
    exampleKo: '나비 날개는 완벽한 대칭을 보여 준다.',
  ),
  _g(
    'synergy',
    '시너지, 상승 효과',
    structureKo: 'syn(함께) + ergy(일) = 함께 일함 = 시너지',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'ergy', 'role': 'root', 'meaning_ko': '일, 에너지'},
    ],
    syns: [('cooperation', '협력'), ('combined effect', '결합 효과')],
    ants: [('conflict', '갈등'), ('interference', '방해')],
    ex: 'Good teamwork creates synergy in a project.',
    exampleKo: '좋은 팀워크는 프로젝트에서 시너지를 만든다.',
  ),
  _g(
    'synapse',
    '시냅스, 신경 접합',
    structureKo: 'syn(함께) + apse(연결) = 함께 연결되는 지점 = 시냅스',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'apse', 'role': 'root', 'meaning_ko': '연결, 접합'},
    ],
    syns: [('junction', '접합부'), ('connection', '연결')],
    ants: [('gap', '간격'), ('disconnection', '단절')],
    ex: 'A synapse passes signals between brain cells.',
    exampleKo: '시냅스는 뇌 세포 사이에 신호를 전달한다.',
  ),
  _g(
    'synopsis',
    '요약, 개요',
    structureKo: 'syn(함께) + opsis(보다) = 함께 본 것 = 요약',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'opsis', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('summary', '요약'), ('outline', '개요')],
    ants: [('full text', '전문'), ('detail', '세부 내용')],
    ex: 'Read the synopsis before watching the movie.',
    exampleKo: '영화를 보기 전에 줄거리 요약을 읽으세요.',
  ),
  _g(
    'synagogue',
    '회당, 유대교 예배당',
    structureKo: 'syn(함께) + agogue(모으다) = 함께 모이는 곳 = 회당',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'agogue', 'role': 'root', 'meaning_ko': '모으다, 이끌다'},
    ],
    syns: [('temple', '예배당'), ('house of worship', '예배 장소')],
    ants: [('abandonment', '유기'), ('seclusion', '고립')],
    ex: 'The family visited the historic synagogue downtown.',
    exampleKo: '그 가족은 시내의 역사적인 회당을 방문했다.',
  ),
  _g(
    'syntax',
    '문법, 구문',
    structureKo: 'syn(함께) + tax(배열) = 함께 배열 = 문법',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'tax', 'role': 'root', 'meaning_ko': '배열, 질서'},
    ],
    syns: [('grammar', '문법'), ('sentence structure', '문장 구조')],
    ants: [('chaos', '혼란'), ('disorder', '무질서')],
    ex: 'English syntax rules explain word order in sentences.',
    exampleKo: '영어 문법 규칙은 문장 속 어순을 설명한다.',
  ),
  _g(
    'synchronize',
    '동기화하다, 시간을 맞추다',
    structureKo: 'syn(함께) + chron(시간) + ize = 시간을 같게 하다 = 동기화하다',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께, 같이'},
      {'form': 'chron', 'role': 'root', 'meaning_ko': '시간'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('coordinate', '조율하다'), ('align', '맞추다')],
    ants: [('desynchronize', '비동기화하다'), ('disrupt', '어긋나게 하다')],
    ex: 'Athletes synchronize their watches before the race.',
    exampleKo: '선수들은 경기 전에 시계를 동기화한다.',
  ),
  _g(
    'synthesize',
    '합성하다, 종합하다',
    structureKo: 'syn(함께) + thesis(놓다) + ize = 합쳐 만들다 = 합성하다',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'thesis', 'role': 'root', 'meaning_ko': '놓다, 배치하다'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('combine', '결합하다'), ('produce', '생산하다')],
    ants: [('analyze', '분석하다'), ('separate', '분리하다')],
    ex: 'Chemists synthesize new compounds in the lab.',
    exampleKo: '화학자들은 실험실에서 새 화합물을 합성한다.',
  ),
  _g(
    'synthetic',
    '합성의, 인조의',
    structureKo: 'syn(함께) + thet(놓다) + ic = 합성된 = 합성의',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'thet', 'role': 'root', 'meaning_ko': '놓다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('artificial', '인공의'), ('man-made', '인조의')],
    ants: [('natural', '자연의'), ('organic', '유기농의')],
    ex: 'The jacket is made of synthetic fabric.',
    exampleKo: '그 재킷은 합성 섬유로 만들어졌다.',
  ),
  _g(
    'symmetrical',
    '대칭적인, 균형 잡힌',
    structureKo: 'sym(같이) + metr(측정) + ical = 대칭적인',
    parts: [
      {'form': 'sym', 'role': 'prefix', 'meaning_ko': '같이, 함께'},
      {'form': 'metr', 'role': 'root', 'meaning_ko': '측정'},
      {'form': 'ical', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('balanced', '균형 잡힌'), ('even', '고른')],
    ants: [('asymmetrical', '비대칭적인'), ('lopsided', '한쪽으로 치우친')],
    ex: 'The garden has a symmetrical design.',
    exampleKo: '그 정원은 대칭적인 디자인을 갖고 있다.',
  ),
  _g(
    'synonymous',
    '동의어의, 같은 뜻의',
    structureKo: 'syn(같이) + onym(이름) + ous = 같은 뜻의 = 동의어의',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '같이, 같은'},
      {'form': 'onym', 'role': 'root', 'meaning_ko': '이름'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('equivalent', '동등한'), ('interchangeable', '바꿔 쓸 수 있는')],
    ants: [('opposite', '반대의'), ('contradictory', '모순되는')],
    ex: 'In this context, cheap is synonymous with low quality.',
    exampleKo: '이 맥락에서 cheap는 low quality와 같은 뜻이다.',
  ),
  _g(
    'synergistic',
    '시너지를 내는, 상승 효과의',
    structureKo: 'syn(함께) + erg(일) + istic = 시너지를 내는',
    parts: [
      {'form': 'syn', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'erg', 'role': 'root', 'meaning_ko': '일, 에너지'},
      {'form': 'istic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('cooperative', '협력적인'), ('combined', '결합된')],
    ants: [('antagonistic', '대립하는'), ('conflicting', '상충하는')],
    ex: 'The two drugs have a synergistic effect.',
    exampleKo: '두 약은 시너지 효과를 낸다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'synonym': _ClozeCfg(
    blank: 'synonym',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synonym'},
  ),
  'symphony': _ClozeCfg(
    blank: 'symphony',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'symphony'},
  ),
  'sympathy': _ClozeCfg(
    blank: 'sympathy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sympathy'},
  ),
  'syndrome': _ClozeCfg(
    blank: 'syndrome',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'syndrome'},
  ),
  'synthesis': _ClozeCfg(
    blank: 'synthesis',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synthesis'},
  ),
  'symposium': _ClozeCfg(
    blank: 'symposium',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'symposium'},
  ),
  'symmetry': _ClozeCfg(
    blank: 'symmetry',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'symmetry'},
  ),
  'synergy': _ClozeCfg(
    blank: 'synergy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synergy'},
  ),
  'synapse': _ClozeCfg(
    blank: 'synapse',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synapse'},
  ),
  'synopsis': _ClozeCfg(
    blank: 'synopsis',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'synopsis'},
  ),
  'synagogue': _ClozeCfg(
    blank: 'synagogue',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synagogue'},
  ),
  'syntax': _ClozeCfg(
    blank: 'syntax',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'syntax'},
  ),
  'synchronize': _ClozeCfg(
    blank: 'synchronize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'synchronizes', 'past': 'synchronized'},
  ),
  'synthesize': _ClozeCfg(
    blank: 'synthesize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'synthesizes', 'past': 'synthesized'},
  ),
  'synthetic': _ClozeCfg(
    blank: 'synthetic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synthetic'},
  ),
  'symmetrical': _ClozeCfg(
    blank: 'symmetrical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'symmetrical'},
  ),
  'synonymous': _ClozeCfg(
    blank: 'synonymous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synonymous'},
  ),
  'synergistic': _ClozeCfg(
    blank: 'synergistic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'synergistic'},
  ),
};