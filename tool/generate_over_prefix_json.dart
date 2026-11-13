// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 over- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 over- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'over-',
      'meaning_ko': '넘어서, 지나치게, 과도하게 / 위에',
      'note_ko':
          "over-는 'too much / above / across'의 뜻으로, "
          '정도가 지나치거나(overwork), 위로 넘어가거나(overcome) 넘치는(overflow) 의미를 만듭니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_over',
        'grade': 'middle',
        'name_ko': 'over- 접두어',
        'name_en': 'Prefix over-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_over_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} over- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_adverbs.contains(en)) return 'adverb';
  return 'adjective';
}

const _verbs = {
  'overcome',
  'overlook',
  'overwork',
  'overload',
  'overreact',
  'overhear',
  'overflow',
  'overestimate',
  'oversleep',
  'overuse',
  'overeat',
  'overpay',
  'overtake',
};

const _adverbs = {'overnight'};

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
    'overcome',
    '극복하다, 이겨내다',
    structureKo: 'over(넘어) + come(오다) = 넘어서 오다 = (어려움을) 극복하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'come', 'role': 'root', 'meaning_ko': '오다'},
    ],
    syns: [('defeat', '이기다'), ('conquer', '정복하다'), ('beat', '이기다')],
    ants: [('surrender', '항복하다'), ('fail', '실패하다'), ('yield', '굴복하다')],
    ex: 'She overcame her fear of speaking in public.',
    exampleKo: '그녀는 대중 앞에서 말하는 두려움을 극복했다.',
  ),
  _g(
    'overlook',
    '간과하다, 놓치다',
    structureKo: 'over(위에서) + look(보다) = 위에서 내려다보다 → (세부를) 간과하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '위에, 넘어'},
      {'form': 'look', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('miss', '놓치다'), ('ignore', '무시하다'), ('neglect', '소홀히 하다')],
    ants: [('notice', '알아채다'), ('observe', '관찰하다'), ('check', '확인하다')],
    ex: 'I overlooked a small mistake on the last page.',
    exampleKo: '나는 마지막 페이지의 작은 실수를 간과했다.',
  ),
  _g(
    'overnight',
    '하룻밤 사이에, 밤새',
    structureKo: 'over(지나는) + night(밤) = 밤을 넘어 = 하룻밤 사이에',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '넘어, 동안'},
      {'form': 'night', 'role': 'root', 'meaning_ko': '밤'},
    ],
    syns: [('all night', '밤새'), ('by morning', '아침까지')],
    ants: [('gradually', '점차'), ('long-term', '장기간')],
    ex: 'The snow melted overnight after the warm wind.',
    exampleKo: '따뜻한 바람 뒤 눈은 하룻밤 사이에 녹았다.',
  ),
  _g(
    'overseas',
    '해외의, 해외로',
    structureKo: 'over(건너) + seas(바다들) = 바다를 건너 = 해외의',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '건너, 넘어'},
      {'form': 'sea', 'role': 'root', 'meaning_ko': '바다'},
    ],
    syns: [('abroad', '해외에'), ('foreign', '외국의'), ('international', '국제의')],
    ants: [('domestic', '국내의'), ('local', '지역의'), ('home', '국내의')],
    ex: 'My uncle works for an overseas company in Singapore.',
    exampleKo: '삼촌은 싱가포르의 해외 기업에서 일한다.',
  ),
  _g(
    'overweight',
    '과체중의',
    structureKo: 'over(지나치게) + weight(무게) = 무게가 지나친 = 과체중의',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'weight', 'role': 'root', 'meaning_ko': '무게'},
    ],
    syns: [('too heavy', '너무 무거운'), ('obese', '비만의')],
    ants: [('underweight', '저체중의'), ('light', '가벼운'), ('fit', '건강한')],
    ex: 'The airline said our suitcase was overweight.',
    exampleKo: '항공사는 우리 여행 가방이 과중이라고 말했다.',
  ),
  _g(
    'overwork',
    '과로하다, 지나치게 일하다',
    structureKo: 'over(지나치게) + work(일하다) = 지나치게 일하다 = 과로하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'work', 'role': 'root', 'meaning_ko': '일하다'},
    ],
    syns: [('exhaust oneself', '지치게 일하다'), ('strain', '무리하다')],
    ants: [('rest', '쉬다'), ('relax', '쉬다'), ('take it easy', '느긋히 하다')],
    ex: 'Do not overwork yourself before the exam week.',
    exampleKo: '시험 주 전에 자신을 과로하지 마라.',
  ),
  _g(
    'overload',
    '과부하를 주다, 너무 많이 싣다',
    structureKo: 'over(지나치게) + load(싣다) = 지나치게 싣다 = 과부하를 주다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'load', 'role': 'root', 'meaning_ko': '싣다, 짐'},
    ],
    syns: [('overburden', '부담을 지나치게 주다'), ('fill too much', '너무 채우다')],
    ants: [('unload', '내리다'), ('lighten', '가볍게 하다'), ('reduce', '줄이다')],
    ex: 'Too many apps can overload your phone memory.',
    exampleKo: '앱이 너무 많으면 휴대폰 메모리에 과부하가 걸릴 수 있다.',
  ),
  _g(
    'overreact',
    '과잉 반응하다',
    structureKo: 'over(지나치게) + react(반응하다) = 지나치게 반응하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'react', 'role': 'root', 'meaning_ko': '반응하다'},
    ],
    syns: [('exaggerate', '과장하다'), ('blow up', '과민 반응하다')],
    ants: [('stay calm', '침착하다'), ('underreact', '반응이 약하다'), ('ignore', '무시하다')],
    ex: 'Try not to overreact to a small mistake.',
    exampleKo: '작은 실수에 과잉 반응하지 않도록 하세요.',
  ),
  _g(
    'overhear',
    '우연히 듣다, 엿듣다',
    structureKo: 'over(넘어) + hear(듣다) = (의도치 않게) 넘어 들리다 = 우연히 듣다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '넘어, 가로질러'},
      {'form': 'hear', 'role': 'root', 'meaning_ko': '듣다'},
    ],
    syns: [('eavesdrop', '엿듣다'), ('catch', '들리다')],
    ants: [('miss', '놓치다'), ('ignore', '무시하다')],
    ex: 'I overheard their plan while waiting in the hall.',
    exampleKo: '나는 홀에서 기다리는 동안 그들의 계획을 우연히 들었다.',
  ),
  _g(
    'overflow',
    '넘치다, 범람하다',
    structureKo: 'over(넘어) + flow(흐르다) = 넘쳐 흐르다 = 넘치다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'flow', 'role': 'root', 'meaning_ko': '흐르다'},
    ],
    syns: [('spill over', '넘쳐 흐르다'), ('flood', '범람하다')],
    ants: [('empty', '비우다'), ('drain', '빼내다'), ('contain', '담다')],
    ex: 'Water began to overflow from the bathtub.',
    exampleKo: '욕조에서 물이 넘치기 시작했다.',
  ),
  _g(
    'overestimate',
    '과대평가하다',
    structureKo: 'over(지나치게) + estimate(평가하다) = 지나치게 평가하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'estimate', 'role': 'root', 'meaning_ko': '평가하다, 추정하다'},
    ],
    syns: [('exaggerate', '과장하다'), ('overrate', '과대평가하다')],
    ants: [('underestimate', '과소평가하다'), ('underrate', '평가를 낮추다')],
    ex: 'We overestimated how long the project would take.',
    exampleKo: '우리는 그 프로젝트에 걸릴 시간을 과대평가했다.',
  ),
  _g(
    'overconfident',
    '지나친 자신감의, 자만하는',
    structureKo: 'over(지나치게) + confident(자신 있는) = 지나치게 자신 있는',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'confident', 'role': 'root', 'meaning_ko': '자신 있는'},
    ],
    syns: [('arrogant', '거만한'), ('cocky', '건방진'), ('too sure', '지나치게 확신하는')],
    ants: [('humble', '겸손한'), ('cautious', '신중한'), ('insecure', '자신 없는')],
    ex: 'He was overconfident and did not study enough.',
    exampleKo: '그는 지나친 자신감 때문에 충분히 공부하지 않았다.',
  ),
  _g(
    'overcrowded',
    '과밀한, 너무 붐비는',
    structureKo: 'over(지나치게) + crowded(붐비는) = 지나치게 붐비는 = 과밀한',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'crowd', 'role': 'root', 'meaning_ko': '군중'},
      {'form': 'ed', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('packed', '꽉 찬'), ('jammed', '붐비는'), ('full', '가득한')],
    ants: [('empty', '비어 있는'), ('spacious', '넓은'), ('quiet', '한적한')],
    ex: 'The subway was overcrowded during rush hour.',
    exampleKo: '출퇴근 시간에 지하철은 매우 붐볐다.',
  ),
  _g(
    'oversleep',
    '늦잠 자다',
    structureKo: 'over(지나치게) + sleep(자다) = 지나치게 자다 = 늦잠 자다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'sleep', 'role': 'root', 'meaning_ko': '자다'},
    ],
    syns: [('sleep in', '늦게까지 자다'), ('wake up late', '늦게 일어나다')],
    ants: [('wake early', '일찍 일어나다'), ('get up on time', '제시간에 일어나다')],
    ex: 'I overslept and missed the first school bus.',
    exampleKo: '나는 늦잠을 자서 첫 학교 버스를 놓쳤다.',
  ),
  _g(
    'overuse',
    '과용하다, 지나치게 사용하다',
    structureKo: 'over(지나치게) + use(사용하다) = 지나치게 사용하다 = 과용하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'use', 'role': 'root', 'meaning_ko': '사용하다'},
    ],
    syns: [('abuse', '남용하다'), ('overdo', '지나치게 하다')],
    ants: [('use sparingly', '아껴 쓰다'), ('conserve', '절약하다')],
    ex: 'Do not overuse your eyes on bright screens at night.',
    exampleKo: '밤에 밝은 화면으로 눈을 과용하지 마라.',
  ),
  _g(
    'overeat',
    '과식하다',
    structureKo: 'over(지나치게) + eat(먹다) = 지나치게 먹다 = 과식하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'eat', 'role': 'root', 'meaning_ko': '먹다'},
    ],
    syns: [('eat too much', '너무 많이 먹다'), ('binge', '폭식하다')],
    ants: [('undereat', '적게 먹다'), ('diet', '식이 조절하다')],
    ex: 'It is easy to overeat at a birthday party.',
    exampleKo: '생일 파티에서 과식하기 쉽다.',
  ),
  _g(
    'overpay',
    '과다 지불하다',
    structureKo: 'over(지나치게) + pay(지불하다) = 지나치게 지불하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'pay', 'role': 'root', 'meaning_ko': '지불하다'},
    ],
    syns: [('pay too much', '너무 많이 내다')],
    ants: [('underpay', '적게 지불하다'), ('save', '절약하다')],
    ex: 'Tourists sometimes overpay for souvenirs.',
    exampleKo: '관광객들은 때때로 기념품에 과다 지불한다.',
  ),
  _g(
    'overtake',
    '따라잡아 지나가다, 추월하다',
    structureKo: 'over(넘어) + take(잡다, 가져가다) = 넘어서 잡다 = 추월하다',
    parts: [
      {'form': 'over', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'take', 'role': 'root', 'meaning_ko': '잡다, 가져가다'},
    ],
    syns: [('pass', '지나가다'), ('outrun', '따라잡다'), ('catch up', '따라잡다')],
    ants: [('fall behind', '뒤처지다'), ('lag', '지연되다'), ('follow', '따르다')],
    ex: 'The blue car overtook us on the highway.',
    exampleKo: '파란 차가 고속도로에서 우리를 추월했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'overcome': _ClozeCfg(
    blank: 'overcame',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overcomes', 'past': 'overcame'},
  ),
  'overlook': _ClozeCfg(
    blank: 'overlooked',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overlooks', 'past': 'overlooked'},
  ),
  'overnight': _ClozeCfg(
    blank: 'overnight',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'overnight'},
  ),
  'overseas': _ClozeCfg(
    blank: 'overseas',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'overseas'},
  ),
  'overweight': _ClozeCfg(
    blank: 'overweight',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'overweight'},
  ),
  'overwork': _ClozeCfg(
    blank: 'overwork',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overworks', 'past': 'overworked'},
  ),
  'overload': _ClozeCfg(
    blank: 'overload',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overloads', 'past': 'overloaded'},
  ),
  'overreact': _ClozeCfg(
    blank: 'overreact',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overreacts', 'past': 'overreacted'},
  ),
  'overhear': _ClozeCfg(
    blank: 'overheard',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overhears', 'past': 'overheard'},
  ),
  'overflow': _ClozeCfg(
    blank: 'overflow',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overflows', 'past': 'overflowed'},
  ),
  'overestimate': _ClozeCfg(
    blank: 'overestimated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'overestimates', 'past': 'overestimated'},
  ),
  'overconfident': _ClozeCfg(
    blank: 'overconfident',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'overconfident'},
  ),
  'overcrowded': _ClozeCfg(
    blank: 'overcrowded',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'overcrowded'},
  ),
  'oversleep': _ClozeCfg(
    blank: 'overslept',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'oversleeps', 'past': 'overslept'},
  ),
  'overuse': _ClozeCfg(
    blank: 'overuse',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overuses', 'past': 'overused'},
  ),
  'overeat': _ClozeCfg(
    blank: 'overeat',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overeats', 'past': 'overate'},
  ),
  'overpay': _ClozeCfg(
    blank: 'overpay',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'overpays', 'past': 'overpaid'},
  ),
  'overtake': _ClozeCfg(
    blank: 'overtook',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'overtakes', 'past': 'overtook'},
  ),
};