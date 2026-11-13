// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 circum- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 circum- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'circum-',
      'meaning_ko': '둘레, 주위, 에워싸다',
      'note_ko':
          "circum-는 라틴어 circum(둘레, 주위)에서 왔습니다. "
          'ference→circumference(둘레 길이), spect→circumspect(주위를 살피는), '
          'navigate→circumnavigate(둘레를 돌아 항해)처럼 주변·에워쌈·둘러싼 의미를 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_circum',
        'grade': 'middle',
        'name_ko': 'circum- 접두어',
        'name_en': 'Prefix circum-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_circum_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} circum- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'circumnavigate',
  'circumvent',
  'circumscribe',
  'circumambulate',
};

const _nouns = {
  'circumference',
  'circumstance',
  'circumflex',
  'circumlocution',
  'circumnavigation',
  'circumjacent',
  'circumvallate',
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
    'circumference',
    '둘레, 원주',
    priority: 3,
    structureKo: 'circum(둘레) + ference(나르다) = 가장자리를 따라 나른 길이',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레, 주위'},
      {'form': 'ference', 'role': 'root', 'meaning_ko': '나르다, 운반'},
    ],
    syns: [('perimeter', '둘레'), ('outer length', '외곽 길이')],
    ants: [('diameter', '지름'), ('radius', '반지름')],
    ex: 'Students measured the circumference of a large pizza pan.',
    exampleKo: '학생들은 큰 피자 팬의 둘레를 잰다.',
  ),
  _g(
    'circumstance',
    '상황, 환경',
    priority: 3,
    structureKo: 'circum(둘러싼) + stance(서 있음) = 주위에 펼쳐진 상황',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘러싼'},
      {'form': 'stance', 'role': 'root', 'meaning_ko': '서 있음, 상태'},
    ],
    syns: [('situation', '상황'), ('condition', '조건')],
    ants: [('certainty', '확실함')],
    ex: 'Under the circumstance, we postponed the outdoor concert.',
    exampleKo: '그 상황에서 우리는 야외 콘서트를 연기했다.',
  ),
  _g(
    'circumnavigate',
    '일주하다, 둘레를 돌아 항해하다',
    priority: 3,
    structureKo: 'circum(둘레) + navigate(항해하다) = 둘레를 돌아 이동',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'navigate', 'role': 'root', 'meaning_ko': '항해하다, 길을 찾다'},
    ],
    syns: [('sail around', '둘레를 항해하다'), ('go around', '돌아가다')],
    ants: [('cross directly', '직접 가로지르다')],
    ex: 'Magellan tried to circumnavigate the globe by ship.',
    exampleKo: '마젤란은 배로 지구를 일주하려 했다.',
  ),
  _g(
    'circumvent',
    '우회하다, 피하다',
    priority: 3,
    structureKo: 'circum(둘레) + vent(오다) = 정면 대신 둘레로 돌아감',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'vent', 'role': 'root', 'meaning_ko': '오다, 가다'},
    ],
    syns: [('bypass', '우회하다'), ('avoid', '피하다')],
    ants: [('confront', '직면하다')],
    ex: 'They circumvented the closed road by taking a forest path.',
    exampleKo: '그들은 숲길로 가서 막힌 도로를 우회했다.',
  ),
  _g(
    'circumscribe',
    '제한하다, 둘러 그리다',
    priority: 3,
    structureKo: 'circum(둘레) + scribe(그리다) = 둘레에 선을 그어 한정',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'scribe', 'role': 'root', 'meaning_ko': '그리다, 쓰다'},
    ],
    syns: [('limit', '제한하다'), ('draw a boundary', '경계를 그리다')],
    ants: [('expand', '확장하다')],
    ex: 'School rules circumscribe phone use during class hours.',
    exampleKo: '학교 규칙은 수업 시간 휴대폰 사용을 제한한다.',
  ),
  _g(
    'circumspect',
    '신중한, 주변을 살피는',
    priority: 3,
    structureKo: 'circum(주위) + spect(보다) = 주위를 잘 살피는',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '주위'},
      {'form': 'spect', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('cautious', '조심스러운'), ('careful', '신중한')],
    ants: [('reckless', '무모한')],
    ex: 'A circumspect driver slows down near icy corners.',
    exampleKo: '신중한 운전자는 얼음 낀 모퉁이에서 속도를 줄인다.',
  ),
  _g(
    'circumstantial',
    '정황상의, 간접적인',
    priority: 2,
    structureKo: 'circum(둘러싼) + stantial(상황의) = 주변 정황에 따른',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘러싼'},
      {'form': 'stantial', 'role': 'root', 'meaning_ko': '상황의, 서 있는'},
    ],
    syns: [('indirect', '간접적인'), ('based on context', '맥락에 따른')],
    ants: [('direct', '직접적인')],
    ex: 'The detective found only circumstantial evidence at first.',
    exampleKo: '형사는 처음에 정황상 증거만 찾았다.',
  ),
  _g(
    'circumflex',
    '곡음 부호(^), 굴곡음',
    priority: 2,
    structureKo: 'circum(둘레) + flex(구부리다) = 소리를 둘러 구부린 표기',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'flex', 'role': 'root', 'meaning_ko': '구부리다'},
    ],
    syns: [('accent mark', '악센트 기호'), ('bent vowel sign', '굽은 모음 표시')],
    ants: [('plain vowel', '단순 모음')],
    ex: 'French uses a circumflex over some vowel letters.',
    exampleKo: '프랑스어는 일부 모음 글자 위에 곡음 부호를 쓴다.',
  ),
  _g(
    'circumlocution',
    '완곡어법, 돌려 말하기',
    priority: 2,
    structureKo: 'circum(둘레) + locution(말하기) = 둘러 말함',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'locution', 'role': 'root', 'meaning_ko': '말하기, 표현'},
    ],
    syns: [('roundabout speech', '돌려 말하기'), ('indirect wording', '간접 표현')],
    ants: [('straight talk', '직설')],
    ex: 'His circumlocution hid the simple answer for minutes.',
    exampleKo: '그의 완곡어법은 간단한 답을 몇 분 동안 숨겼다.',
  ),
  _g(
    'circumambulate',
    '둘레를 돌다, 우회하다',
    priority: 2,
    structureKo: 'circum(둘레) + ambulate(걷다) = 둘레를 걸어 돎',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'ambulate', 'role': 'root', 'meaning_ko': '걷다'},
    ],
    syns: [('walk around', '둘레를 걷다'), ('circle on foot', '발로 돌다')],
    ants: [('walk through', '가로지르다')],
    ex: 'Pilgrims circumambulate the sacred stone each morning.',
    exampleKo: '순례자들은 매일 아침 성스러운 돌 주위를 돈다.',
  ),
  _g(
    'circumnavigation',
    '일주 항해, 둘레 항해',
    priority: 2,
    structureKo: 'circum(둘레) + navigation(항해) = 둘레를 도는 항해',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'navigation', 'role': 'root', 'meaning_ko': '항해'},
    ],
    syns: [('global voyage', '세계 일주'), ('sailing around', '둘레 항해')],
    ants: [('short crossing', '짧은 횡단')],
    ex: 'The museum display tells the story of circumnavigation.',
    exampleKo: '박물관 전시는 일주 항해의 이야기를 들려 준다.',
  ),
  _g(
    'circumferential',
    '둘레의, 원주 방향의',
    priority: 2,
    structureKo: 'circum(둘레) + ferential(나르는) = 둘레를 따라가는',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'ferential', 'role': 'root', 'meaning_ko': '나르는, 운반하는'},
    ],
    syns: [('peripheral', '주변의'), ('around the edge', '가장자리의')],
    ants: [('central', '중심의')],
    ex: 'Engineers checked circumferential cracks on the pipe.',
    exampleKo: '엔지니어들은 파이프의 둘레 방향 균열을 점검했다.',
  ),
  _g(
    'circumjacent',
    '인접한 둘레의, 둘러싼',
    priority: 1,
    structureKo: 'circum(둘러싼) + jacent(누운) = 주위에 인접한',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘러싼'},
      {'form': 'jacent', 'role': 'root', 'meaning_ko': '누운, 인접한'},
    ],
    syns: [('surrounding', '둘러싼'), ('neighboring', '이웃한')],
    ants: [('distant', '먼')],
    ex: 'Circumjacent hills blocked the view of the valley.',
    exampleKo: '인접한 언덕들이 계곡의 전망을 가렸다.',
  ),
  _g(
    'circumambient',
    '둘러싼, 주위의(공기·환경)',
    priority: 1,
    structureKo: 'circum(둘레) + ambient(둘러싼) = 사방을 에워싼',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'ambient', 'role': 'root', 'meaning_ko': '둘러싼, 주변의'},
    ],
    syns: [('surrounding air', '주위 공기'), ('enveloping', '에워싸는')],
    ants: [('isolated', '고립된')],
    ex: 'Circumambient fog made the lighthouse beam look soft.',
    exampleKo: '둘러싼 안개가 등대 불빛을 부드럽게 보이게 했다.',
  ),
  _g(
    'circumplanetary',
    '행성 주위의',
    priority: 1,
    structureKo: 'circum(둘레) + planetary(행성의) = 행성을 둘러싼',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'planetary', 'role': 'root', 'meaning_ko': '행성의'},
    ],
    syns: [('orbiting a planet', '행성을 도는'), ('planet-surrounding', '행성 주변')],
    ants: [('interstellar', '성간의')],
    ex: 'Scientists study circumplanetary dust near young planets.',
    exampleKo: '과학자들은 어린 행성 근처의 행성 주위 먼지를 연구한다.',
  ),
  _g(
    'circumstellar',
    '항성 주위의',
    priority: 1,
    structureKo: 'circum(둘레) + stellar(별의) = 별을 둘러싼',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'stellar', 'role': 'root', 'meaning_ko': '별의, 항성의'},
    ],
    syns: [('around a star', '별 주위의'), ('star-orbiting', '별을 도는')],
    ants: [('galactic core', '은하 중심')],
    ex: 'The telescope detected a circumstellar disk of gas.',
    exampleKo: '망원경은 항성 주위 가스 원반을 포착했다.',
  ),
  _g(
    'circumterrestrial',
    '지구 주위의',
    priority: 1,
    structureKo: 'circum(둘레) + terrestrial(지구의) = 지구를 둘러싼',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'terrestrial', 'role': 'root', 'meaning_ko': '지구의'},
    ],
    syns: [('Earth-orbiting', '지구 궤도의'), ('around our planet', '지구 주위')],
    ants: [('lunar', '달의')],
    ex: 'Satellites form a circumterrestrial network for weather data.',
    exampleKo: '위성들은 날씨 데이터를 위한 지구 주위 네트워크를 이룬다.',
  ),
  _g(
    'circumvallate',
    '성벽으로 둘러싸다, 둘레에 벽을 쌓다',
    priority: 1,
    structureKo: 'circum(둘레) + vallate(벽으로) = 둘레에 성벽을 쌓음',
    parts: [
      {'form': 'circum', 'role': 'prefix', 'meaning_ko': '둘레'},
      {'form': 'vallate', 'role': 'root', 'meaning_ko': '벽으로 둘러싸다'},
    ],
    syns: [('surround with walls', '벽으로 둘러싸다'), ('besiege with ramparts', '성벽으로 포위하다')],
    ants: [('leave open', '열어 두다')],
    ex: 'Ancient armies circumvallate a town to cut off supplies.',
    exampleKo: '고대 군대는 보급을 끊기 위해 마을을 성벽으로 둘러쌌다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'circumference': _ClozeCfg(
    blank: 'circumference',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumference'},
  ),
  'circumstance': _ClozeCfg(
    blank: 'circumstance',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'circumstance'},
  ),
  'circumnavigate': _ClozeCfg(
    blank: 'circumnavigate',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumnavigated'},
  ),
  'circumvent': _ClozeCfg(
    blank: 'circumvented',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'circumvented'},
  ),
  'circumscribe': _ClozeCfg(
    blank: 'circumscribe',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'circumscribed'},
  ),
  'circumspect': _ClozeCfg(
    blank: 'circumspect',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumspect'},
  ),
  'circumstantial': _ClozeCfg(
    blank: 'circumstantial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumstantial'},
  ),
  'circumflex': _ClozeCfg(
    blank: 'circumflex',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumflex'},
  ),
  'circumlocution': _ClozeCfg(
    blank: 'circumlocution',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumlocution'},
  ),
  'circumambulate': _ClozeCfg(
    blank: 'circumambulate',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'circumambulated'},
  ),
  'circumnavigation': _ClozeCfg(
    blank: 'circumnavigation',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumnavigation'},
  ),
  'circumferential': _ClozeCfg(
    blank: 'circumferential',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'circumferential'},
  ),
  'circumjacent': _ClozeCfg(
    blank: 'Circumjacent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'circumjacent'},
  ),
  'circumambient': _ClozeCfg(
    blank: 'Circumambient',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumambient'},
  ),
  'circumplanetary': _ClozeCfg(
    blank: 'circumplanetary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumplanetary'},
  ),
  'circumstellar': _ClozeCfg(
    blank: 'circumstellar',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumstellar'},
  ),
  'circumterrestrial': _ClozeCfg(
    blank: 'circumterrestrial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'circumterrestrial'},
  ),
  'circumvallate': _ClozeCfg(
    blank: 'circumvallate',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'circumvallated'},
  ),
};