// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 meta- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': _posFor(ess['en'] as String),
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 meta- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'meta-',
      'meaning_ko': '넘어서, 변화, ~에 대하여',
      'note_ko':
          "meta-는 그리스어 meta(넘어서, 변화, ~에 대하여)에서 왔습니다. "
          'phor→metaphor(은유, 한 가지를 다른 것에 빗댐), data→metadata(데이터에 대한 정보), '
          'morph→metamorphosis(형태가 바뀜)처럼 원래 대상을 넘어선·변화·반성적 의미를 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_meta',
        'grade': 'middle',
        'name_ko': 'meta- 접두어',
        'name_en': 'Prefix meta-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_meta_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} meta- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'metaphor',
  'metadata',
  'metabolism',
  'metamorphosis',
  'metaverse',
  'metacognition',
  'metaphysics',
  'metafiction',
  'metagame',
  'metastasis',
  'metonymy',
  'metalinguistics',
  'metathesis',
  'metastructure',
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
    'metaphor',
    '은유, 비유',
    priority: 3,
    structureKo: 'meta(넘어서) + phor(나르다) = 다른 것에 빗대어 나르는 말 = 은유',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서, 다른 것에'},
      {'form': 'phor', 'role': 'root', 'meaning_ko': '나르다, 옮기다'},
    ],
    syns: [('figure of speech', '비유법'), ('comparison', '비유')],
    ants: [('literal meaning', '문자 그대로의 뜻')],
    ex: 'The poem uses a metaphor comparing life to a journey.',
    exampleKo: '그 시는 인생을 여행에 비유하는 은유를 쓴다.',
  ),
  _g(
    'metadata',
    '메타데이터, 부가 정보',
    priority: 3,
    structureKo: 'meta(에 대하여) + data(데이터) = 데이터에 대한 정보',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '~에 대하여'},
      {'form': 'data', 'role': 'root', 'meaning_ko': '데이터'},
    ],
    syns: [('descriptive data', '설명 데이터'), ('tag information', '태그 정보')],
    ants: [('raw content', '원본 내용')],
    ex: 'Photo metadata shows when and where the picture was taken.',
    exampleKo: '사진 메타데이터는 언제 어디서 찍혔는지 보여 준다.',
  ),
  _g(
    'metabolism',
    '신진대사',
    priority: 3,
    structureKo: 'meta(변화) + bol(던지다) + ism = 몸 안 물질이 바뀌는 과정',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '변화'},
      {'form': 'bol', 'role': 'root', 'meaning_ko': '던지다, 변화시키다'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '과정·상태'},
    ],
    syns: [('body chemistry', '신체 화학 작용'), ('energy conversion', '에너지 전환')],
    ants: [('inactivity', '비활동')],
    ex: 'Exercise can speed up your metabolism after meals.',
    exampleKo: '운동은 식사 후 신진대사를 빠르게 할 수 있다.',
  ),
  _g(
    'metamorphosis',
    '변태, 변형',
    priority: 3,
    structureKo: 'meta(변화) + morph(형태) + osis = 형태가 완전히 바뀜',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '변화'},
      {'form': 'morph', 'role': 'root', 'meaning_ko': '형태'},
      {'form': 'osis', 'role': 'suffix', 'meaning_ko': '과정'},
    ],
    syns: [('transformation', '변형'), ('change of form', '형태의 변화')],
    ants: [('stagnation', '정체')],
    ex: 'A caterpillar undergoes metamorphosis to become a butterfly.',
    exampleKo: '애벌레는 나비가 되기 위해 변태를 겪는다.',
  ),
  _g(
    'metaverse',
    '메타버스, 가상 세계',
    priority: 3,
    structureKo: 'meta(넘어서) + verse(세계) = 현실을 넘어선 가상 세계',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'verse', 'role': 'root', 'meaning_ko': '세계, 우주'},
    ],
    syns: [('virtual world', '가상 세계'), ('digital space', '디지털 공간')],
    ants: [('physical world', '현실 세계')],
    ex: 'Students met friends in a school metaverse project.',
    exampleKo: '학생들은 학교 메타버스 프로젝트에서 친구들을 만났다.',
  ),
  _g(
    'metaphorical',
    '은유적인, 비유적인',
    priority: 3,
    structureKo: 'meta(넘어서) + phor(나르다) + ical = 은유로 표현하는',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'phor', 'role': 'root', 'meaning_ko': '나르다'},
      {'form': 'ical', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('figurative', '비유적인'), ('symbolic', '상징적인')],
    ants: [('literal', '문자 그대로의')],
    ex: 'Calling someone a shining star is metaphorical praise.',
    exampleKo: '누군가를 빛나는 별이라 부르는 것은 은유적인 칭찬이다.',
  ),
  _g(
    'metacognition',
    '메타인지, 자기 인식적 사고',
    priority: 2,
    structureKo: 'meta(넘어서) + cognition(인지) = 생각에 대해 생각함',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서, ~에 대하여'},
      {'form': 'cognition', 'role': 'root', 'meaning_ko': '인지, 인식'},
    ],
    syns: [('thinking about thinking', '생각에 대한 생각'), ('self-awareness in learning', '학습 중 자기 인식')],
    ants: [('mindless habit', '무의식적 습관')],
    ex: 'Metacognition helps students check if they truly understand.',
    exampleKo: '메타인지는 학생이 진짜 이해했는지 점검하게 돕는다.',
  ),
  _g(
    'metaphysics',
    '형이상학',
    priority: 2,
    structureKo: 'meta(넘어서) + physics(자연) = 물리를 넘어선 근본 원리',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'physics', 'role': 'root', 'meaning_ko': '자연, 물리'},
    ],
    syns: [('philosophy of reality', '실재에 대한 철학'), ('abstract theory', '추상 이론')],
    ants: [('empirical science', '경험 과학')],
    ex: 'The book chapter introduces basic ideas in metaphysics.',
    exampleKo: '그 책 장은 형이상학의 기본 개념을 소개한다.',
  ),
  _g(
    'metafiction',
    '메타픽션, 소설 속 소설',
    priority: 2,
    structureKo: 'meta(넘어서) + fiction(허구) = 허구에 대해 말하는 허구',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서, ~에 대하여'},
      {'form': 'fiction', 'role': 'root', 'meaning_ko': '허구, 소설'},
    ],
    syns: [('self-aware story', '자기 인식적 이야기'), ('story about stories', '이야기에 대한 이야기')],
    ants: [('straightforward realism', '단순 사실주의')],
    ex: 'The novel uses metafiction by talking to the reader directly.',
    exampleKo: '그 소설은 독자에게 직접 말하며 메타픽션을 쓴다.',
  ),
  _g(
    'metalinguistic',
    '메타언어의, 언어에 대한',
    priority: 2,
    structureKo: 'meta(에 대하여) + linguistic(언어의) = 언어 자체에 대한',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '~에 대하여'},
      {'form': 'linguistic', 'role': 'root', 'meaning_ko': '언어의'},
    ],
    syns: [('about language', '언어에 관한'), ('language-focused', '언어 중심의')],
    ants: [('content-only', '내용만의')],
    ex: 'A metalinguistic comment explains how a word is used.',
    exampleKo: '메타언어적 발언은 단어가 어떻게 쓰이는지 설명한다.',
  ),
  _g(
    'metagame',
    '메타게임, 게임 밖 전략',
    priority: 2,
    structureKo: 'meta(넘어서) + game(게임) = 게임 자체를 넘어선 전략',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'game', 'role': 'root', 'meaning_ko': '게임'},
    ],
    syns: [('outside-game strategy', '게임 밖 전략'), ('trend analysis', '유행 분석')],
    ants: [('in-game action only', '게임 안 행동만')],
    ex: 'Players study the metagame to pick strong team choices.',
    exampleKo: '선수들은 강한 팀을 고르기 위해 메타게임을 분석한다.',
  ),
  _g(
    'metamorphic',
    '변성의, 변형된',
    priority: 2,
    structureKo: 'meta(변화) + morph(형태) + ic = 형태가 바뀐',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '변화'},
      {'form': 'morph', 'role': 'root', 'meaning_ko': '형태'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('changed in form', '형태가 바뀐'), ('transformed rock', '변성암')],
    ants: [('unchanged', '변하지 않은')],
    ex: 'Heat and pressure create metamorphic rock underground.',
    exampleKo: '열과 압력이 지하에서 변성암을 만든다.',
  ),
  _g(
    'metastasis',
    '전이(암의 퍼짐)',
    priority: 1,
    structureKo: 'meta(변화·이동) + stasis(멈춤) = 병이 다른 곳으로 옮겨 감',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '변화, 이동'},
      {'form': 'stasis', 'role': 'root', 'meaning_ko': '멈춤, 상태'},
    ],
    syns: [('spread of disease', '질병의 퍼짐'), ('secondary growth', '이차 성장')],
    ants: [('localized tumor', '국소 종양')],
    ex: 'Doctors watch for metastasis after cancer treatment.',
    exampleKo: '의사들은 암 치료 후 전이를 주의 깊게 살핀다.',
  ),
  _g(
    'metonymy',
    '환유, 대표어로 대체',
    priority: 1,
    structureKo: 'meta(변화) + onym(이름) + y = 이름을 바꿔 부르는 표현',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '변화'},
      {'form': 'onym', 'role': 'root', 'meaning_ko': '이름'},
      {'form': 'y', 'role': 'suffix', 'meaning_ko': '표현법'},
    ],
    syns: [('name substitution', '이름 대체'), ('related-term reference', '관련어 지칭')],
    ants: [('direct naming', '직접 명명')],
    ex: 'Saying the White House decided is metonymy for the president.',
    exampleKo: '백악관이 결정했다고 말하는 것은 대통령을 가리키는 환유이다.',
  ),
  _g(
    'metalinguistics',
    '메타언어학',
    priority: 1,
    structureKo: 'meta(에 대하여) + linguistics(언어학) = 언어를 연구하는 학문',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '~에 대하여'},
      {'form': 'linguistics', 'role': 'root', 'meaning_ko': '언어학'},
    ],
    syns: [('language study', '언어 연구'), ('analysis of speech', '말 분석')],
    ants: [('pure content study', '순수 내용 연구')],
    ex: 'Metalinguistics explores how people talk about language rules.',
    exampleKo: '메타언어학은 사람들이 언어 규칙을 어떻게 말하는지 탐구한다.',
  ),
  _g(
    'metathesis',
    '위치 바꿈, 음운·원소 교환',
    priority: 1,
    structureKo: 'meta(변화) + thesis(놓다) = 순서를 바꿔 놓음',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '변화'},
      {'form': 'thesis', 'role': 'root', 'meaning_ko': '놓다, 배치'},
    ],
    syns: [('transposition', '위치 교환'), ('reordering', '순서 변경')],
    ants: [('fixed order', '고정된 순서')],
    ex: 'Metathesis can swap sounds, as in ask becoming aks in speech.',
    exampleKo: '위치 바꿈은 말할 때 ask가 aks처럼 소리가 바뀌는 현상이다.',
  ),
  _g(
    'metastructure',
    '메타구조, 상위 구조',
    priority: 1,
    structureKo: 'meta(넘어서) + structure(구조) = 구조 위의 구조',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'structure', 'role': 'root', 'meaning_ko': '구조'},
    ],
    syns: [('overarching framework', '상위 틀'), ('higher-level pattern', '상위 패턴')],
    ants: [('surface detail', '표면 세부')],
    ex: 'The essay reveals a metastructure linking each chapter theme.',
    exampleKo: '그 에세이는 각 장의 주제를 잇는 메타구조를 드러낸다.',
  ),
  _g(
    'metacognitive',
    '메타인지의',
    priority: 1,
    structureKo: 'meta(넘어서) + cognitive(인지의) = 인지에 대해 생각하는',
    parts: [
      {'form': 'meta', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'cognitive', 'role': 'root', 'meaning_ko': '인지의'},
    ],
    syns: [('self-reflective thinking', '자기 성찰적 사고'), ('aware of learning', '학습을 인식하는')],
    ants: [('unreflective', '성찰 없는')],
    ex: 'Metacognitive skills include planning and reviewing your study.',
    exampleKo: '메타인지 능력에는 공부를 계획하고 점검하는 것이 포함된다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'metaphor': _ClozeCfg(
    blank: 'metaphor',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metaphor'},
  ),
  'metadata': _ClozeCfg(
    blank: 'metadata',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metadata'},
  ),
  'metabolism': _ClozeCfg(
    blank: 'metabolism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'metabolism'},
  ),
  'metamorphosis': _ClozeCfg(
    blank: 'metamorphosis',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metamorphosis'},
  ),
  'metaverse': _ClozeCfg(
    blank: 'metaverse',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'metaverse'},
  ),
  'metaphorical': _ClozeCfg(
    blank: 'metaphorical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metaphorical'},
  ),
  'metacognition': _ClozeCfg(
    blank: 'Metacognition',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metacognition'},
  ),
  'metaphysics': _ClozeCfg(
    blank: 'metaphysics',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metaphysics'},
  ),
  'metafiction': _ClozeCfg(
    blank: 'metafiction',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metafiction'},
  ),
  'metalinguistic': _ClozeCfg(
    blank: 'metalinguistic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metalinguistic'},
  ),
  'metagame': _ClozeCfg(
    blank: 'metagame',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'metagame'},
  ),
  'metamorphic': _ClozeCfg(
    blank: 'metamorphic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metamorphic'},
  ),
  'metastasis': _ClozeCfg(
    blank: 'metastasis',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metastasis'},
  ),
  'metonymy': _ClozeCfg(
    blank: 'metonymy',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metonymy'},
  ),
  'metalinguistics': _ClozeCfg(
    blank: 'Metalinguistics',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metalinguistics'},
  ),
  'metathesis': _ClozeCfg(
    blank: 'Metathesis',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metathesis'},
  ),
  'metastructure': _ClozeCfg(
    blank: 'metastructure',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metastructure'},
  ),
  'metacognitive': _ClozeCfg(
    blank: 'Metacognitive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'metacognitive'},
  ),
};