// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 fore- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 fore- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'fore-',
      'meaning_ko': '앞, 미리 / 앞서',
      'note_ko':
          "fore-는 'before / in front / ahead'의 뜻으로, "
          'cast→forecast(미리 던져 말하다), head→forehead(앞머리), see→foresee(미리 보다)처럼 '
          '시간·공간상 앞이거나 미리 하는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_fore',
        'grade': 'middle',
        'name_ko': 'fore- 접두어',
        'name_en': 'Prefix fore-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_fore_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} fore- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'forecast',
  'foresee',
  'foretell',
  'forewarn',
  'foreshadow',
  'forestall',
};

const _nouns = {
  'forehead',
  'foresight',
  'forefather',
  'foreground',
  'forefinger',
  'forecourt',
  'forehand',
  'forensics',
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
    'forecast',
    '예보하다 / 예보',
    structureKo: 'fore(미리) + cast(던지다, 말하다) = 미리 말하다 = 예보하다',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'cast', 'role': 'root', 'meaning_ko': '던지다, 말하다'},
    ],
    syns: [('predict', '예측하다'), ('project', '전망하다')],
    ants: [('recall', '회상하다'), ('report past', '과거 보고')],
    ex: 'Meteorologists forecast rain for the weekend.',
    exampleKo: '기상학자들은 주말에 비가 올 것이라고 예보했다.',
  ),
  _g(
    'foresee',
    '예견하다, 미리 알다',
    structureKo: 'fore(미리) + see(보다) = 미리 보다 = 예견하다',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'see', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('anticipate', '예상하다'), ('predict', '예측하다'), ('expect', '예상하다')],
    ants: [('overlook', '간과하다'), ('ignore', '무시하다')],
    ex: 'Few people could foresee the rapid growth of the internet.',
    exampleKo: '인터넷의 급속한 성장을 예견할 수 있는 사람은 거의 없었다.',
  ),
  _g(
    'foretell',
    '예언하다, 예고하다',
    structureKo: 'fore(미리) + tell(말하다) = 미리 말하다 = 예언하다',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'tell', 'role': 'root', 'meaning_ko': '말하다'},
    ],
    syns: [('predict', '예측하다'), ('prophesy', '예언하다')],
    ants: [('deny', '부인하다'), ('hide future', '미래 숨기다')],
    ex: 'Old legends foretell a hero who saves the village.',
    exampleKo: '오래된 전설은 마을을 구하는 영웅을 예언한다.',
  ),
  _g(
    'forewarn',
    '미리 경고하다',
    structureKo: 'fore(미리) + warn(경고하다) = 미리 경고하다',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'warn', 'role': 'root', 'meaning_ko': '경고하다'},
    ],
    syns: [('alert', '알리다'), ('caution', '주의 주다'), ('notify early', '미리 알리다')],
    ants: [('surprise', '놀라게 하다'), ('hide danger', '위험 숨기다')],
    ex: 'Signs forewarn hikers about steep cliffs ahead.',
    exampleKo: '표지판이 등산객들에게 앞의 가파른 절벽을 미리 경고한다.',
  ),
  _g(
    'foreshadow',
    '전조가 되다, 암시하다',
    structureKo: 'fore(미리) + shadow(그림자) = 미리 그림자를 비추다 = 전조가 되다',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'shadow', 'role': 'root', 'meaning_ko': '그림자'},
    ],
    syns: [('hint', '암시하다'), ('suggest', '나타내다'), ('signal', '징후를 보이다')],
    ants: [('hide', '숨기다'), ('conceal', '감추다')],
    ex: 'Dark clouds foreshadow a sudden summer storm.',
    exampleKo: '먹구름은 갑작스러운 여름 폭풍의 전조가 된다.',
  ),
  _g(
    'forestall',
    '미리 막다, 선수치다',
    structureKo: 'fore(앞서) + stall(멈추게 하다) = 앞서 막다 = 미리 막다',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞서, 미리'},
      {'form': 'stall', 'role': 'root', 'meaning_ko': '멈추게 하다'},
    ],
    syns: [('prevent', '막다'), ('preempt', '선제하다'), ('block early', '미리 차단하다')],
    ants: [('allow', '허락하다'), ('encourage', '조장하다')],
    ex: 'Extra staff forestall long lines at the ticket booth.',
    exampleKo: '추가 직원이 매표소의 긴 줄을 미리 막아 준다.',
  ),
  _g(
    'forehead',
    '이마',
    structureKo: 'fore(앞) + head(머리) = 앞머리 = 이마',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'head', 'role': 'root', 'meaning_ko': '머리'},
    ],
    syns: [('brow', '이마')],
    ants: [('back of head', '뒤통수')],
    ex: 'He wiped sweat from his forehead after the race.',
    exampleKo: '그는 경주 후 이마의 땀을 닦았다.',
  ),
  _g(
    'foresight',
    '선견지명, 미리 내다보는 힘',
    structureKo: 'fore(미리) + sight(보다) = 미리 보는 힘 = 선견지명',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'sight', 'role': 'root', 'meaning_ko': '보다, 시야'},
    ],
    syns: [('planning ahead', '미리 계획'), ('vision', '통찰')],
    ants: [('hindsight', '뒤늦은 깨달음'), ('shortsightedness', '근시안')],
    ex: 'Saving money early shows good financial foresight.',
    exampleKo: '일찍 저축하는 것은 좋은 재정적 선견지명을 보여 준다.',
  ),
  _g(
    'forefather',
    '조상, 선조',
    structureKo: 'fore(앞선) + father(아버지) = 앞선 세대 아버지 = 조상',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞선, 이전'},
      {'form': 'father', 'role': 'root', 'meaning_ko': '아버지'},
    ],
    syns: [('ancestor', '조상'), ('forebear', '선조')],
    ants: [('descendant', '후손'), ('offspring', '자손')],
    ex: 'The museum honors the forefathers of the local town.',
    exampleKo: '박물관은 지역 마을의 조상들을 기린다.',
  ),
  _g(
    'foreground',
    '전경, 앞쪽',
    structureKo: 'fore(앞) + ground(땅) = 앞쪽 = 전경',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'ground', 'role': 'root', 'meaning_ko': '땅, 바닥'},
    ],
    syns: [('front', '앞쪽'), ('forefront', '최전방')],
    ants: [('background', '배경'), ('distance', '원경')],
    ex: 'Place the main subject in the foreground of the photo.',
    exampleKo: '사진에서 주요 피사체를 전경에 배치하세요.',
  ),
  _g(
    'forefinger',
    '검지',
    structureKo: 'fore(앞) + finger(손가락) = 앞손가락 = 검지',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'finger', 'role': 'root', 'meaning_ko': '손가락'},
    ],
    syns: [('index finger', '검지')],
    ants: [('pinky', '새끼손가락'), ('thumb', '엄지')],
    ex: 'Point with your forefinger, not with chopsticks.',
    exampleKo: '젓가락이 아니라 검지로 가리키세요.',
  ),
  _g(
    'forecourt',
    '안마당, 앞뜰',
    structureKo: 'fore(앞) + court(뜰) = 앞뜰 = 안마당',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'court', 'role': 'root', 'meaning_ko': '뜰'},
    ],
    syns: [('front yard', '앞마당'), ('entrance area', '입구 공간')],
    ants: [('backyard', '뒷마당'), ('interior', '내부')],
    ex: 'Buses wait in the forecourt of the railway station.',
    exampleKo: '버스들이 기차역 안마당에서 대기한다.',
  ),
  _g(
    'forehand',
    '포핸드(테니스 등 앞손 스트로크)',
    structureKo: 'fore(앞) + hand(손) = 앞손 = 포핸드',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'hand', 'role': 'root', 'meaning_ko': '손'},
    ],
    syns: [('front-hand stroke', '앞손 스트로크')],
    ants: [('backhand', '백핸드')],
    ex: 'She improved her forehand during tennis practice.',
    exampleKo: '그녀는 테니스 연습 중 포핸드를 향상시켰다.',
  ),
  _g(
    'forensics',
    '법의학, 과학 수사',
    structureKo: 'fore(앞) +nsics(법정) = 법정 앞 증거 과학 = 법의학',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '법정 앞, 공개'},
      {'form': 'nsic', 'role': 'root', 'meaning_ko': '법정, 논쟁'},
    ],
    syns: [('crime science', '범죄 과학'), ('scientific investigation', '과학 수사')],
    ants: [('guesswork', '추측')],
    ex: 'Forensics helped identify the cause of the fire.',
    exampleKo: '법의학이 화재 원인 규명에 도움이 되었다.',
  ),
  _g(
    'foremost',
    '최고의, 맨 앞의',
    structureKo: 'fore(앞) + most(가장) = 가장 앞의 = 최고의',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'most', 'role': 'root', 'meaning_ko': '가장'},
    ],
    syns: [('leading', '선도적인'), ('primary', '주요한'), ('top', '최고의')],
    ants: [('least', '가장 덜한'), ('last', '마지막의')],
    ex: 'Safety is our foremost concern on school trips.',
    exampleKo: '안전은 학교 수학여행에서 우리의 최우선 관심사이다.',
  ),
  _g(
    'foregone',
    '이미 지나간, 예정된',
    structureKo: 'fore(미리) + gone(지나간) = 미리 정해진 = 예정된',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'gone', 'role': 'root', 'meaning_ko': '지나간'},
    ],
    syns: [('predetermined', '예정된'), ('inevitable', '불가피한')],
    ants: [('uncertain', '불확실한'), ('unexpected', '뜻밖의')],
    ex: 'Winning felt like a foregone conclusion after the first half.',
    exampleKo: '전반전 후 승리는 예정된 결말처럼 느껴졌다.',
  ),
  _g(
    'forensic',
    '법의학의, 과학 수사의',
    structureKo: 'fore(법정 앞) +nsic(법정) + ic = 법의학의',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '법정 앞'},
      {'form': 'nsic', 'role': 'root', 'meaning_ko': '법정, 논쟁'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('scientific legal', '과학 법률의'), ('investigative', '수사의')],
    ants: [('unscientific', '비과학적인')],
    ex: 'Forensic evidence linked the suspect to the scene.',
    exampleKo: '법의학적 증거가 용의자를 현장과 연결했다.',
  ),
  _g(
    'foreboding',
    '불길한 예감 / 불길한',
    structureKo: 'fore(미리) + bode(징조) + ing = 미리 나타나는 징조 = 불길한 예감',
    parts: [
      {'form': 'fore', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'bode', 'role': 'root', 'meaning_ko': '징조, 예고하다'},
      {'form': 'ing', 'role': 'suffix', 'meaning_ko': '~하는, ~감'},
    ],
    syns: [('omen', '징조'), ('bad feeling', '불길한 느낌'), ('dread', '두려움')],
    ants: [('hope', '희망'), ('confidence', '확신')],
    ex: 'A sudden silence gave her a sense of foreboding.',
    exampleKo: '갑작스러운 침묵이 그녀에게 불길한 예감을 주었다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'forecast': _ClozeCfg(
    blank: 'forecast',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'forecasts', 'past': 'forecast'},
  ),
  'foresee': _ClozeCfg(
    blank: 'foresee',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'foresees', 'past': 'foresaw'},
  ),
  'foretell': _ClozeCfg(
    blank: 'foretell',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'foretells', 'past': 'foretold'},
  ),
  'forewarn': _ClozeCfg(
    blank: 'forewarn',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'forewarns', 'past': 'forewarned'},
  ),
  'foreshadow': _ClozeCfg(
    blank: 'foreshadow',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'foreshadows', 'past': 'foreshadowed'},
  ),
  'forestall': _ClozeCfg(
    blank: 'forestall',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'forestalls', 'past': 'forestalled'},
  ),
  'forehead': _ClozeCfg(
    blank: 'forehead',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'forehead'},
  ),
  'foresight': _ClozeCfg(
    blank: 'foresight',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'foresight'},
  ),
  'forefather': _ClozeCfg(
    blank: 'forefathers',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'forefather'},
  ),
  'foreground': _ClozeCfg(
    blank: 'foreground',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'foreground'},
  ),
  'forefinger': _ClozeCfg(
    blank: 'forefinger',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'forefinger'},
  ),
  'forecourt': _ClozeCfg(
    blank: 'forecourt',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'forecourt'},
  ),
  'forehand': _ClozeCfg(
    blank: 'forehand',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'forehand'},
  ),
  'forensics': _ClozeCfg(
    blank: 'Forensics',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'forensics'},
  ),
  'foremost': _ClozeCfg(
    blank: 'foremost',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'foremost'},
  ),
  'foregone': _ClozeCfg(
    blank: 'foregone',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'foregone'},
  ),
  'forensic': _ClozeCfg(
    blank: 'Forensic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'forensic'},
  ),
  'foreboding': _ClozeCfg(
    blank: 'foreboding',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'foreboding'},
  ),
};