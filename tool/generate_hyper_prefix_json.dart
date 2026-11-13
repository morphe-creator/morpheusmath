// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 hyper- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 hyper- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'hyper-',
      'meaning_ko': '과도하게, 초-, 넘어서',
      'note_ko':
          "hyper-는 'over / excessive / beyond'의 뜻으로, "
          'link→hyperlink(넘어 연결), active→hyperactive(지나치게 활동적인), '
          'sensitive→hypersensitive(지나치게 민감한)처럼 정도가 지나치거나 한계를 넘음을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_hyper',
        'grade': 'middle',
        'name_ko': 'hyper- 접두어',
        'name_en': 'Prefix hyper-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_hyper_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} hyper- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {'hyperventilate'};

const _nouns = {
  'hyperlink',
  'hyperbole',
  'hypertext',
  'hypermarket',
  'hypertension',
  'hyperfocus',
  'hyperthermia',
  'hyperinflation',
  'hypercube',
  'hypernova',
  'hyperdrive',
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
    'hyperlink',
    '하이퍼링크, 초연결',
    priority: 3,
    structureKo: 'hyper(넘어) + link(연결) = 넘어서 연결 = 하이퍼링크',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '넘어, 초-'},
      {'form': 'link', 'role': 'root', 'meaning_ko': '연결'},
    ],
    syns: [('web link', '웹 링크'), ('clickable link', '클릭 링크')],
    ants: [('plain text', '일반 텍스트')],
    ex: 'Click the hyperlink to open the science article.',
    exampleKo: '하이퍼링크를 클릭해 과학 기사를 여세요.',
  ),
  _g(
    'hyperactive',
    '과잉 행동의, 지나치게 활동적인',
    priority: 3,
    structureKo: 'hyper(지나치게) + active(활동적인) = 지나치게 활동적인',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'active', 'role': 'root', 'meaning_ko': '활동적인'},
    ],
    syns: [('overactive', '과활동적인'), ('restless', '들뜬')],
    ants: [('calm', '차분한'), ('inactive', '비활성의')],
    ex: 'The hyperactive puppy ran around the yard all morning.',
    exampleKo: '그 과잉 활동적인 강아지는 아침 내내 마당을 뛰어다녔다.',
  ),
  _g(
    'hyperbole',
    '과장법, 과장',
    priority: 3,
    structureKo: 'hyper(넘어) + bole(던지다, 말하다) = 넘치게 말함 = 과장',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '넘어, 과도하게'},
      {'form': 'bole', 'role': 'root', 'meaning_ko': '던지다, 말하다'},
    ],
    syns: [('exaggeration', '과장'), ('overstatement', '지나친 표현')],
    ants: [('understatement', '절제된 표현'), ('literal truth', '문자 그대로의 진실')],
    ex: 'Saying I ate a million cookies is pure hyperbole.',
    exampleKo: '쿠키를 백만 개 먹었다는 말은 순전한 과장이다.',
  ),
  _g(
    'hypersensitive',
    '과민한, 지나치게 민감한',
    priority: 3,
    structureKo: 'hyper(지나치게) + sensitive(민감한) = 지나치게 민감한',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'sensitive', 'role': 'root', 'meaning_ko': '민감한'},
    ],
    syns: [('overly sensitive', '지나치게 예민한'), ('touchy', '예민한')],
    ants: [('thick-skinned', '둔감한'), ('calm', '차분한')],
    ex: 'He is hypersensitive to loud noises in the cafeteria.',
    exampleKo: '그는 급식실 큰 소리에 과민하게 반응한다.',
  ),
  _g(
    'hypertext',
    '하이퍼텍스트',
    priority: 3,
    structureKo: 'hyper(넘어) + text(글) = 연결된 글 = 하이퍼텍스트',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '넘어, 초-'},
      {'form': 'text', 'role': 'root', 'meaning_ko': '글, 텍스트'},
    ],
    syns: [('linked text', '연결된 텍스트'), ('web text', '웹 텍스트')],
    ants: [('printed page only', '인쇄 페이지만')],
    ex: 'Early websites used simple hypertext with blue links.',
    exampleKo: '초기 웹사이트는 파란 링크가 있는 단순 하이퍼텍스트를 썼다.',
  ),
  _g(
    'hypermarket',
    '대형 할인마트, 하이퍼마켓',
    priority: 3,
    structureKo: 'hyper(초대형) + market(시장) = 아주 큰 마트',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '초-, 넘어서 큰'},
      {'form': 'market', 'role': 'root', 'meaning_ko': '시장, 마트'},
    ],
    syns: [('superstore', '대형 매장'), ('megastore', '메가스토어')],
    ants: [('corner shop', '동네 가게')],
    ex: 'We bought snacks at a huge hypermarket outside town.',
    exampleKo: '우리는 시밖 대형 할인마트에서 간식을 샀다.',
  ),
  _g(
    'hypertension',
    '고혈압',
    priority: 2,
    structureKo: 'hyper(높은) + tension(긴장, 압력) = 혈압이 높음 = 고혈압',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '높은, 과도한'},
      {'form': 'tension', 'role': 'root', 'meaning_ko': '긴장, 압력'},
    ],
    syns: [('high blood pressure', '높은 혈압')],
    ants: [('hypotension', '저혈압')],
    ex: 'Doctors monitor hypertension with regular checkups.',
    exampleKo: '의사들은 정기 검진으로 고혈압을 관리한다.',
  ),
  _g(
    'hyperventilate',
    '과호흡하다',
    priority: 2,
    structureKo: 'hyper(과도하게) + ventilate(숨쉬다) = 지나치게 숨을 쉬다',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '과도하게'},
      {'form': 'ventilate', 'role': 'root', 'meaning_ko': '환기하다, 숨쉬다'},
    ],
    syns: [('breathe too fast', '너무 빨리 숨쉬다'), ('overbreathe', '과호흡하다')],
    ants: [('breathe calmly', '차분히 숨쉬다')],
    ex: 'Nervous runners sometimes hyperventilate before a race.',
    exampleKo: '긴장한 주자들은 경주 전에 과호흡하기도 한다.',
  ),
  _g(
    'hypercritical',
    '지나치게 비판적인, 세심한',
    priority: 2,
    structureKo: 'hyper(지나치게) + critical(비판적인) = 지나치게 비판적인',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'critical', 'role': 'root', 'meaning_ko': '비판적인'},
    ],
    syns: [('overly critical', '지나치게 까다로운'), ('nitpicking', '트집 잡는')],
    ants: [('lenient', '관대한'), ('praising', '칭찬하는')],
    ex: 'A hypercritical editor marked every tiny spelling mistake.',
    exampleKo: '지나치게 비판적인 편집자는 작은 철자 실수마다 표시했다.',
  ),
  _g(
    'hyperaware',
    '과도하게 의식하는, 극도로 민감한',
    priority: 2,
    structureKo: 'hyper(지나치게) + aware(알아채는) = 지나치게 의식하는',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'aware', 'role': 'root', 'meaning_ko': '알아채는'},
    ],
    syns: [('very alert', '매우 경계하는'), ('overly conscious', '지나치게 의식하는')],
    ants: [('unaware', '모르는'), ('careless', '부주의한')],
    ex: 'She felt hyperaware of every eye in the quiet room.',
    exampleKo: '그녀는 조용한 방 안의 모든 시선을 과도하게 의식했다.',
  ),
  _g(
    'hyperfocus',
    '과도한 집중, 몰입',
    priority: 2,
    structureKo: 'hyper(지나치게) + focus(집중) = 지나친 집중',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'focus', 'role': 'root', 'meaning_ko': '집중'},
    ],
    syns: [('deep focus', '깊은 집중'), ('intense concentration', '강한 집중')],
    ants: [('distraction', '산만함')],
    ex: 'Video games can trigger hyperfocus for hours.',
    exampleKo: '비디오 게임은 몇 시간 동안 과도한 집중을 일으킬 수 있다.',
  ),
  _g(
    'hypermodern',
    '초현대적인, 하이퍼모던',
    priority: 2,
    structureKo: 'hyper(넘어) + modern(현대의) = 현대를 넘어선',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '넘어, 초-'},
      {'form': 'modern', 'role': 'root', 'meaning_ko': '현대의'},
    ],
    syns: [('ultra-modern', '초현대적'), ('cutting-edge', '최첨단')],
    ants: [('old-fashioned', '구식의')],
    ex: 'The museum shows hypermodern glass architecture.',
    exampleKo: '그 박물관은 초현대적 유리 건축을 전시한다.',
  ),
  _g(
    'hyperthermia',
    '고체온증, 과열',
    priority: 1,
    structureKo: 'hyper(높은) + therm(열) + ia = 체온이 너무 높음',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '높은, 과도한'},
      {'form': 'therm', 'role': 'root', 'meaning_ko': '열'},
      {'form': 'ia', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('overheating', '과열'), ('high body heat', '높은 체온')],
    ants: [('hypothermia', '저체온증')],
    ex: 'Athletes risk hyperthermia on very hot summer days.',
    exampleKo: '운동선수들은 여름 더위에 고체온증 위험이 있다.',
  ),
  _g(
    'hyperinflation',
    '초인플레이션, 극심한 물가 상승',
    priority: 1,
    structureKo: 'hyper(지나친) + inflation(인플레이션) = 극심한 물가 상승',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '지나친'},
      {'form': 'inflation', 'role': 'root', 'meaning_ko': '인플레이션'},
    ],
    syns: [('runaway prices', '통제 불가 물가'), ('extreme inflation', '극단적 인플레이션')],
    ants: [('deflation', '디플레이션'), ('stable prices', '안정된 물가')],
    ex: 'History class studied hyperinflation in the 1920s.',
    exampleKo: '역사 수업에서 1920년대 초인플레이션을 공부했다.',
  ),
  _g(
    'hyperbolic',
    '쌍곡선의 / 과장된',
    priority: 1,
    structureKo: 'hyper(넘어) + bol(던지다) + ic = 넘치게 던지는 = 과장된',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'bol', 'role': 'root', 'meaning_ko': '던지다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('exaggerated', '과장된'), ('curved math shape', '쌍곡선 모양')],
    ants: [('literal', '문자 그대로의'), ('linear', '직선의')],
    ex: 'His hyperbolic promise amazed the whole team.',
    exampleKo: '그의 과장된 약속은 팀 전체를 놀라게 했다.',
  ),
  _g(
    'hypercube',
    '초정육면체, 하이퍼큐브',
    priority: 1,
    structureKo: 'hyper(초-) + cube(정육면체) = 차원을 넘은 정육면체',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '초-, 넘어서'},
      {'form': 'cube', 'role': 'root', 'meaning_ko': '정육면체'},
    ],
    syns: [('4D cube model', '4차원 큐브 모델'), ('math solid', '수학 입체')],
    ants: [('square', '정사각형')],
    ex: 'The math club built a paper model of a hypercube.',
    exampleKo: '수학 동아리는 종이로 하이퍼큐브 모형을 만들었다.',
  ),
  _g(
    'hypernova',
    '하이퍼노바, 초신성 폭발',
    priority: 1,
    structureKo: 'hyper(초-) + nova(새별) = 일반 초신성보다 강한 폭발',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '초-, 넘어서'},
      {'form': 'nova', 'role': 'root', 'meaning_ko': '새별, 폭발'},
    ],
    syns: [('supernova burst', '초신성 폭발'), ('stellar explosion', '별 폭발')],
    ants: [('stable star', '안정한 별')],
    ex: 'A hypernova can outshine an entire galaxy briefly.',
    exampleKo: '하이퍼노바는 잠시 은하 전체보다 밝게 빛날 수 있다.',
  ),
  _g(
    'hyperdrive',
    '하이퍼드라이브, 초광속 추진(상상 과학)',
    priority: 1,
    structureKo: 'hyper(초-) + drive(추진) = 초고속 추진 장치',
    parts: [
      {'form': 'hyper', 'role': 'prefix', 'meaning_ko': '초-'},
      {'form': 'drive', 'role': 'root', 'meaning_ko': '추진, 구동'},
    ],
    syns: [('faster-than-light engine', '초광속 엔진'), ('warp drive', '워프 추진')],
    ants: [('normal engine', '일반 엔진')],
    ex: 'The spaceship jumped to hyperdrive and left the planet.',
    exampleKo: '우주선은 하이퍼드라이브로 점프해 그 행성을 떠났다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'hyperlink': _ClozeCfg(
    blank: 'hyperlink',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperlink'},
  ),
  'hyperactive': _ClozeCfg(
    blank: 'hyperactive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperactive'},
  ),
  'hyperbole': _ClozeCfg(
    blank: 'hyperbole',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperbole'},
  ),
  'hypersensitive': _ClozeCfg(
    blank: 'hypersensitive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypersensitive'},
  ),
  'hypertext': _ClozeCfg(
    blank: 'hypertext',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypertext'},
  ),
  'hypermarket': _ClozeCfg(
    blank: 'hypermarket',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'hypermarket'},
  ),
  'hypertension': _ClozeCfg(
    blank: 'hypertension',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypertension'},
  ),
  'hyperventilate': _ClozeCfg(
    blank: 'hyperventilate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'hyperventilates', 'past': 'hyperventilated'},
  ),
  'hypercritical': _ClozeCfg(
    blank: 'hypercritical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypercritical'},
  ),
  'hyperaware': _ClozeCfg(
    blank: 'hyperaware',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperaware'},
  ),
  'hyperfocus': _ClozeCfg(
    blank: 'hyperfocus',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperfocus'},
  ),
  'hypermodern': _ClozeCfg(
    blank: 'hypermodern',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypermodern'},
  ),
  'hyperthermia': _ClozeCfg(
    blank: 'hyperthermia',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperthermia'},
  ),
  'hyperinflation': _ClozeCfg(
    blank: 'hyperinflation',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'hyperinflation'},
  ),
  'hyperbolic': _ClozeCfg(
    blank: 'hyperbolic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperbolic'},
  ),
  'hypercube': _ClozeCfg(
    blank: 'hypercube',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypercube'},
  ),
  'hypernova': _ClozeCfg(
    blank: 'hypernova',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypernova'},
  ),
  'hyperdrive': _ClozeCfg(
    blank: 'hyperdrive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hyperdrive'},
  ),
};