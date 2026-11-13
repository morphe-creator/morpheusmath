// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 inter- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 inter- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'inter-',
      'meaning_ko': '사이, 서로, 상호',
      'note_ko':
          "inter-는 'between / among / mutual'의 뜻으로, "
          'national→international(국가들 사이), act→interact(서로 행동하다)처럼 '
          '둘 이상이 사이에서 일어나거나 서로에게 영향을 주는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_inter',
        'grade': 'middle',
        'name_ko': 'inter- 접두어',
        'name_en': 'Prefix inter-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_inter_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} inter- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'interact',
  'interchange',
  'interconnect',
  'intersect',
  'intervene',
  'intercept',
};

const _nouns = {
  'internet',
  'intermission',
  'interview',
  'intercom',
  'interlude',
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
    'international',
    '국제적인',
    structureKo: 'inter(사이) + national(국가의) = 국가들 사이의 = 국제적인',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'national', 'role': 'root', 'meaning_ko': '국가의'},
    ],
    syns: [('global', '세계적인'), ('worldwide', '전 세계의'), ('foreign', '외국의')],
    ants: [('domestic', '국내의'), ('local', '지역의'), ('national', '국가의')],
    ex: 'Our school joined an international science competition.',
    exampleKo: '우리 학교는 국제 과학 대회에 참가했다.',
  ),
  _g(
    'internet',
    '인터넷',
    structureKo: 'inter(서로) + net(망) = 서로 연결된 망 = 인터넷',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로, 상호'},
      {'form': 'net', 'role': 'root', 'meaning_ko': '망'},
    ],
    syns: [('web', '웹'), ('online network', '온라인 망')],
    ants: [('offline', '오프라인'), ('disconnected', '연결 끊김')],
    ex: 'Students use the internet to research homework topics.',
    exampleKo: '학생들은 숙제 주제를 조사하기 위해 인터넷을 사용한다.',
  ),
  _g(
    'interact',
    '상호작용하다, 서로 영향을 주다',
    structureKo: 'inter(서로) + act(행동하다) = 서로 행동하다 = 상호작용하다',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'act', 'role': 'root', 'meaning_ko': '행동하다'},
    ],
    syns: [('communicate', '소통하다'), ('engage', '관여하다'), ('cooperate', '협력하다')],
    ants: [('ignore', '무시하다'), ('avoid', '피하다'), ('isolate', '고립시키다')],
    ex: 'Dolphins interact with each other using sounds.',
    exampleKo: '돌고래는 소리를 사용해 서로 상호작용한다.',
  ),
  _g(
    'interchange',
    '교환하다 / 환승, 교차로',
    structureKo: 'inter(서로) + change(바꾸다) = 서로 바꾸다 = 교환하다',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'change', 'role': 'root', 'meaning_ko': '바꾸다'},
    ],
    syns: [('exchange', '교환하다'), ('swap', '바꾸다'), ('transfer', '이동하다')],
    ants: [('keep', '유지하다'), ('hold', '보유하다')],
    ex: 'We interchange ideas during group discussions.',
    exampleKo: '우리는 모둠 토론 중에 생각을 교환한다.',
  ),
  _g(
    'intercity',
    '도시 간의, 시외의',
    structureKo: 'inter(사이) + city(도시) = 도시들 사이의 = 시외의',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'city', 'role': 'root', 'meaning_ko': '도시'},
    ],
    syns: [('between cities', '도시 간'), ('long-distance', '장거리의')],
    ants: [('local', '지역의'), ('inner-city', '도심의')],
    ex: 'The intercity bus connects Seoul and Busan.',
    exampleKo: '시외 버스는 서울과 부산을 연결한다.',
  ),
  _g(
    'intermission',
    '막간, 휴식 시간',
    structureKo: 'inter(사이) + mission(보냄, 진행) = 진행 사이 = 막간',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'mission', 'role': 'root', 'meaning_ko': '보냄, 진행'},
    ],
    syns: [('break', '휴식'), ('interval', '간격'), ('pause', '중단')],
    ants: [('continuous show', '연속 공연')],
    ex: 'We bought snacks during the intermission at the theater.',
    exampleKo: '우리는 극장 막간에 간식을 샀다.',
  ),
  _g(
    'interrelated',
    '상호 관련된, 서로 연관된',
    structureKo: 'inter(서로) + related(관련된) = 서로 관련된',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'late', 'role': 'root', 'meaning_ko': '연결하다'},
      {'form': 'ed', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('connected', '연결된'), ('linked', '연관된'), ('related', '관련된')],
    ants: [('unrelated', '무관한'), ('separate', '별개의')],
    ex: 'Weather and crop growth are interrelated factors.',
    exampleKo: '날씨와 작물 성장은 서로 관련된 요인이다.',
  ),
  _g(
    'interdependent',
    '상호 의존하는',
    structureKo: 'inter(서로) + dependent(의존하는) = 서로 의존하는',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'depend', 'role': 'root', 'meaning_ko': '의존하다'},
      {'form': 'ent', 'role': 'suffix', 'meaning_ko': '~하는'},
    ],
    syns: [('mutually reliant', '상호 의존'), ('connected', '연결된')],
    ants: [('independent', '독립적인'), ('self-sufficient', '자급자족하는')],
    ex: 'Plants and bees are interdependent in nature.',
    exampleKo: '식물과 벌은 자연에서 상호 의존한다.',
  ),
  _g(
    'interconnect',
    '서로 연결하다',
    structureKo: 'inter(서로) + connect(연결하다) = 서로 연결하다',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'connect', 'role': 'root', 'meaning_ko': '연결하다'},
    ],
    syns: [('link', '연결하다'), ('join', '잇다'), ('network', '망으로 묶다')],
    ants: [('disconnect', '연결을 끊다'), ('separate', '분리하다')],
    ex: 'Fiber cables interconnect cities across the country.',
    exampleKo: '광케이블은 전국 도시들을 서로 연결한다.',
  ),
  _g(
    'interpersonal',
    '대인 관계의, 사람 사이의',
    structureKo: 'inter(사이) + personal(개인의) = 사람들 사이의 = 대인 관계의',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'personal', 'role': 'root', 'meaning_ko': '개인의, 사람의'},
    ],
    syns: [('social', '사회적인'), ('between people', '사람 사이의')],
    ants: [('private', '사적인'), ('solitary', '고독한')],
    ex: 'Good interpersonal skills help you work in a team.',
    exampleKo: '좋은 대인 관계 능력은 팀에서 일하는 데 도움이 된다.',
  ),
  _g(
    'intersect',
    '교차하다, 교차점에서 만나다',
    structureKo: 'inter(사이) + sect(자르다) = 사이를 가로지르다 = 교차하다',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'sect', 'role': 'root', 'meaning_ko': '자르다'},
    ],
    syns: [('cross', '가로지르다'), ('meet', '만나다')],
    ants: [('parallel', '평행하다'), ('separate', '갈라지다')],
    ex: 'The two roads intersect near the school gate.',
    exampleKo: '두 도로는 학교 정문 근처에서 교차한다.',
  ),
  _g(
    'intervene',
    '개입하다, 중재하다',
    structureKo: 'inter(사이) + vene(오다) = 사이에 들어오다 = 개입하다',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'vene', 'role': 'root', 'meaning_ko': '오다'},
    ],
    syns: [('step in', '끼어들다'), ('mediate', '중재하다'), ('interfere', '개입하다')],
    ants: [('ignore', '무시하다'), ('stay out', '관여하지 않다')],
    ex: 'The teacher had to intervene when the argument grew loud.',
    exampleKo: '말다툼이 커지자 선생님이 개입해야 했다.',
  ),
  _g(
    'interview',
    '면접, 인터뷰 / 면접하다',
    structureKo: 'inter(서로) + view(보다) = 서로 보고 묻다 = 면접, 인터뷰',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'view', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('meeting', '면담'), ('conversation', '대화'), ('questioning', '질문')],
    ants: [('monologue', '독백'), ('ignore', '무시')],
    ex: 'She had an interview for the school newspaper club.',
    exampleKo: '그녀는 교내 신문 동아리 면접을 봤다.',
  ),
  _g(
    'intermediate',
    '중급의, 중간의',
    structureKo: 'inter(사이) + mediate(중간) = 중간에 있는 = 중급의',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'medi', 'role': 'root', 'meaning_ko': '중간'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('middle-level', '중급의'), ('in-between', '중간의')],
    ants: [('beginner', '초급의'), ('advanced', '고급의')],
    ex: 'This textbook is for intermediate English learners.',
    exampleKo: '이 교재는 중급 영어 학습자를 위한 것이다.',
  ),
  _g(
    'intercontinental',
    '대륙 간의',
    structureKo: 'inter(사이) + continental(대륙의) = 대륙들 사이의',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'continental', 'role': 'root', 'meaning_ko': '대륙의'},
    ],
    syns: [('cross-continental', '대륙 횡단의'), ('global', '세계적인')],
    ants: [('domestic', '국내의'), ('local', '지역의')],
    ex: 'The intercontinental flight took more than twelve hours.',
    exampleKo: '대륙 간 비행은 12시간 이상 걸렸다.',
  ),
  _g(
    'intercom',
    '인터폰, 내부 통신기',
    structureKo: 'inter(서로) + com(말하다) = 서로 말하는 장치 = 인터폰',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '서로'},
      {'form': 'com', 'role': 'root', 'meaning_ko': '말하다'},
    ],
    syns: [('speaker system', '방송 장치'), ('PA system', '공중 방송')],
    ants: [('phone', '전화'), ('silence', '침묵')],
    ex: 'The principal spoke to all classrooms through the intercom.',
    exampleKo: '교장 선생님은 인터폰으로 모든 교실에 말씀하셨다.',
  ),
  _g(
    'interlude',
    '막간, 삽입, 간주',
    structureKo: 'inter(사이) + lude(놀다, 연주하다) = 사이에 끼운 것 = 막간',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'lude', 'role': 'root', 'meaning_ko': '놀다, 연주하다'},
    ],
    syns: [('break', '휴식'), ('pause', '중단'), ('interval', '간격')],
    ants: [('main act', '본 공연')],
    ex: 'A short piano interlude came between the two songs.',
    exampleKo: '두 노래 사이에 짧은 피아노 간주가 있었다.',
  ),
  _g(
    'intercept',
    '가로채다, 차단하다',
    structureKo: 'inter(사이) + cept(잡다) = 사이에서 잡다 = 가로채다',
    parts: [
      {'form': 'inter', 'role': 'prefix', 'meaning_ko': '사이'},
      {'form': 'cept', 'role': 'root', 'meaning_ko': '잡다'},
    ],
    syns: [('catch', '잡다'), ('block', '막다'), ('stop', '멈추다')],
    ants: [('allow through', '통과시키다'), ('miss', '놓치다')],
    ex: 'The defender intercepted the pass before the goal.',
    exampleKo: '수비수는 골대 앞에서 패스를 가로챘다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'international': _ClozeCfg(
    blank: 'international',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'international'},
  ),
  'internet': _ClozeCfg(
    blank: 'internet',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'internet'},
  ),
  'interact': _ClozeCfg(
    blank: 'interact',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'interacts', 'past': 'interacted'},
  ),
  'interchange': _ClozeCfg(
    blank: 'interchange',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'interchanges', 'past': 'interchanged'},
  ),
  'intercity': _ClozeCfg(
    blank: 'intercity',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'intercity'},
  ),
  'intermission': _ClozeCfg(
    blank: 'intermission',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'intermission'},
  ),
  'interrelated': _ClozeCfg(
    blank: 'interrelated',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'interrelated'},
  ),
  'interdependent': _ClozeCfg(
    blank: 'interdependent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'interdependent'},
  ),
  'interconnect': _ClozeCfg(
    blank: 'interconnect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'interconnects', 'past': 'interconnected'},
  ),
  'interpersonal': _ClozeCfg(
    blank: 'interpersonal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'interpersonal'},
  ),
  'intersect': _ClozeCfg(
    blank: 'intersect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'intersects', 'past': 'intersected'},
  ),
  'intervene': _ClozeCfg(
    blank: 'intervene',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'intervenes', 'past': 'intervened'},
  ),
  'interview': _ClozeCfg(
    blank: 'interview',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'interview'},
  ),
  'intermediate': _ClozeCfg(
    blank: 'intermediate',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'intermediate'},
  ),
  'intercontinental': _ClozeCfg(
    blank: 'intercontinental',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'intercontinental'},
  ),
  'intercom': _ClozeCfg(
    blank: 'intercom',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'intercom'},
  ),
  'interlude': _ClozeCfg(
    blank: 'interlude',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'interlude'},
  ),
  'intercept': _ClozeCfg(
    blank: 'intercepted',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'intercepts', 'past': 'intercepted'},
  ),
};