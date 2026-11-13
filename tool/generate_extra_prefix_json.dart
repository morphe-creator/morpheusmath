// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 extra- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 extra- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'extra-',
      'meaning_ko': '넘어서는, 추가의, 밖의',
      'note_ko':
          "extra-는 라틴어 extra(밖, 넘어서)에서 왔으며 'beyond / in addition'의 뜻으로, "
          'ordinary→extraordinary(보통을 넘는), curricular→extracurricular(교과 밖의), '
          'terrestrial→extraterrestrial(지구 밖의)처럼 범위를 넘거나 더해짐을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_extra',
        'grade': 'middle',
        'name_ko': 'extra- 접두어',
        'name_en': 'Prefix extra-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_extra_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} extra- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'extrapolation',
  'extradition',
  'extras',
  'extranet',
  'extrusion',
  'extraterrestrial',
  'extravaganza',
  'extra',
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
    'extraordinary',
    '비범한, 놀라운',
    structureKo: 'extra(넘어서) + ordinary(보통의) = 보통을 넘는 = 비범한',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'ordinary', 'role': 'root', 'meaning_ko': '보통의'},
    ],
    syns: [('remarkable', '놀라운'), ('exceptional', '예외적인')],
    ants: [('ordinary', '보통의'), ('common', '흔한')],
    ex: 'She showed extraordinary courage during the rescue.',
    exampleKo: '그녀는 구조 작업 중 비범한 용기를 보였다.',
  ),
  _g(
    'extracurricular',
    '과외의, 정규 교과 밖의',
    structureKo: 'extra(밖) + curricular(교과의) = 교과 밖의 = 과외의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖, 추가'},
      {'form': 'curricular', 'role': 'root', 'meaning_ko': '교과의'},
    ],
    syns: [('after-school', '방과 후'), ('non-class', '수업 외')],
    ants: [('in-class', '수업 중'), ('required course', '필수 과목')],
    ex: 'He joined an extracurricular robotics club after school.',
    exampleKo: '그는 방과 후 과외 로봇 동아리에 들었다.',
  ),
  _g(
    'extraterrestrial',
    '외계의 / 외계인',
    structureKo: 'extra(밖) + terrestrial(지구의) = 지구 밖의 = 외계의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'terrestrial', 'role': 'root', 'meaning_ko': '지구의, 땅의'},
    ],
    syns: [('alien', '외계 생명체'), ('from space', '우주에서 온')],
    ants: [('earthly', '지구의'), ('human', '인간의')],
    ex: 'The movie imagines friendly extraterrestrial visitors.',
    exampleKo: '그 영화는 우호적인 외계 방문자를 상상한다.',
  ),
  _g(
    'extraneous',
    '불필요한, 관련 없는',
    structureKo: 'extra(밖) + neous(있는) = 밖에 떨어진 = 관련 없는',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'neous', 'role': 'root', 'meaning_ko': '있는, 속한'},
    ],
    syns: [('irrelevant', '관련 없는'), ('unnecessary', '불필요한')],
    ants: [('essential', '필수적인'), ('relevant', '관련 있는')],
    ex: 'Remove extraneous details from your essay draft.',
    exampleKo: '에세이 초안에서 불필요한 세부 내용을 빼세요.',
  ),
  _g(
    'extrinsic',
    '외적인, 외부에서 오는',
    structureKo: 'extra(밖) + intrinsic(내재)의 반대 = 외부에서 오는',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'insic', 'role': 'root', 'meaning_ko': '안쪽(대비)'},
    ],
    syns: [('external', '외부의'), ('outside factor', '외부 요인')],
    ants: [('intrinsic', '내재적인'), ('internal', '내부의')],
    ex: 'Extrinsic rewards like prizes can motivate short-term effort.',
    exampleKo: '상품 같은 외적 보상은 단기 노력을 이끌 수 있다.',
  ),
  _g(
    'extrasensory',
    '초감각의',
    structureKo: 'extra(넘어서) + sensory(감각의) = 감각을 넘는 = 초감각의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'sensory', 'role': 'root', 'meaning_ko': '감각의'},
    ],
    syns: [('beyond senses', '감각 너머'), ('psychic-like', '초능력 같은')],
    ants: [('sensory only', '감각만의'), ('physical', '물리적인')],
    ex: 'The story mentions extrasensory perception in quiet dreams.',
    exampleKo: '그 이야기는 고요한 꿈속 초감각 지각을 언급한다.',
  ),
  _g(
    'extralegal',
    '법 밖의, 법적 절차를 벗어난',
    structureKo: 'extra(밖) + legal(법의) = 법 밖의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'legal', 'role': 'root', 'meaning_ko': '법의'},
    ],
    syns: [('outside law', '법 외'), ('unofficial force', '비공식 힘')],
    ants: [('legal', '합법적인'), ('lawful', '법에 맞는')],
    ex: 'Historians debated extralegal actions during the crisis.',
    exampleKo: '역사가들은 위기 때 법 밖 조치를 논쟁했다.',
  ),
  _g(
    'extramarital',
    '혼외의, 결혼 밖의',
    structureKo: 'extra(밖) + marital(결혼의) = 결혼 밖의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'marital', 'role': 'root', 'meaning_ko': '결혼의'},
    ],
    syns: [('outside marriage', '혼외'), ('affair-related', '불륜 관련')],
    ants: [('marital', '혼인의'), ('faithful', '충실한')],
    ex: 'The article discussed trust after extramarital conflict.',
    exampleKo: '그 기사는 혼외 갈등 이후 신뢰에 대해 다뤘다.',
  ),
  _g(
    'extracellular',
    '세포 밖의',
    structureKo: 'extra(밖) + cellular(세포의) = 세포 밖의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'cellular', 'role': 'root', 'meaning_ko': '세포의'},
    ],
    syns: [('outside cell', '세포 외부'), ('intercellular space', '세포 간 공간')],
    ants: [('intracellular', '세포 내의'), ('inside cell', '세포 안')],
    ex: 'Water moves through extracellular spaces between cells.',
    exampleKo: '물은 세포 사이의 세포 밖 공간을 통해 이동한다.',
  ),
  _g(
    'extracorporeal',
    '체외의, 몸 밖의',
    structureKo: 'extra(밖) + corporeal(몸의) = 몸 밖의 = 체외의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'corporeal', 'role': 'root', 'meaning_ko': '몸의, 육체의'},
    ],
    syns: [('outside body', '몸 밖'), ('external treatment', '외부 치료')],
    ants: [('internal', '내부의'), ('in-body', '체내의')],
    ex: 'Doctors used extracorporeal circulation during heart surgery.',
    exampleKo: '의사들은 심장 수술 중 체외 순환을 사용했다.',
  ),
  _g(
    'extrapolation',
    '외삽, 추론(데이터를 넘어 확장)',
    structureKo: 'extra(넘어서) + polation(밀어 내다) = 범위를 넘어 확장 = 외삽',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'polation', 'role': 'root', 'meaning_ko': '밀어 내다, 확장'},
    ],
    syns: [('projection', '추정'), ('extension', '확장')],
    ants: [('interpolation', '내삽'), ('direct measure', '직접 측정')],
    ex: 'The chart uses extrapolation to predict next year sales.',
    exampleKo: '그 차트는 외삽으로 내년 매출을 예측한다.',
  ),
  _g(
    'extradition',
    '범죄인 인도(타국으로 송환)',
    structureKo: 'extra(밖) + dition(넘겨줌) = 나라 밖으로 넘겨줌 = 인도',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'dition', 'role': 'root', 'meaning_ko': '넘겨줌, 인도'},
    ],
    syns: [('handover of suspect', '용의자 인도'), ('legal transfer', '법적 이송')],
    ants: [('asylum grant', '망명 허가'), ('domestic trial', '국내 재판')],
    ex: 'The court approved extradition of the suspect to Canada.',
    exampleKo: '법원은 용의자의 캐나다 인도를 승인했다.',
  ),
  _g(
    'extras',
    '엑스트라, 보조 출연자',
    structureKo: 'extra(추가) + s = 추가로 등장하는 사람 = 엑스트라',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '추가'},
      {'form': 's', 'role': 'suffix', 'meaning_ko': '복수'},
    ],
    syns: [('background actors', '배경 배우'), ('bit players', '단역')],
    ants: [('lead actors', '주연'), ('stars', '스타')],
    ex: 'Dozens of extras filled the stadium scene in the film.',
    exampleKo: '수십 명의 엑스트라가 영화 경기장 장면을 채웠다.',
  ),
  _g(
    'extranet',
    '익스트라넷(제한된 외부 네트워크)',
    structureKo: 'extra(밖) + net(망) = 조직 밖 파트너용 망 = 익스트라넷',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'net', 'role': 'root', 'meaning_ko': '망, 네트워크'},
    ],
    syns: [('partner portal', '파트너 포털'), ('private external web', '외부 전용 웹')],
    ants: [('public internet', '공개 인터넷'), ('intranet only', '인트라넷만')],
    ex: 'Suppliers log into the company extranet to track orders.',
    exampleKo: '공급업체는 주문을 확인하려고 회사 익스트라넷에 로그인한다.',
  ),
  _g(
    'extrusion',
    '압출(밖으로 밀어 내어 만듦)',
    structureKo: 'extra(밖) + fusion(밀다) = 밖으로 밀어 내는 가공 = 압출',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'fusion', 'role': 'root', 'meaning_ko': '밀다, 흐르게 하다'},
    ],
    syns: [('pressing out', '밀어 내기'), ('molding process', '성형 공정')],
    ants: [('intrusion', '침입'), ('compression only', '압축만')],
    ex: 'Plastic pipes are made by heated extrusion through a die.',
    exampleKo: '플라스틱 파이프는 가열 압출로 금형을 통과해 만든다.',
  ),
  _g(
    'extravaganza',
    '화려한 대규모 쇼, 장대한 행사',
    structureKo: 'extra(넘어서) + vaganza(나아감) = 보통을 넘는 쇼 = 대규모 행사',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'vaganza', 'role': 'root', 'meaning_ko': '행진, 쇼'},
    ],
    syns: [('spectacular show', '화려한 공연'), ('grand event', '장대한 행사')],
    ants: [('simple gathering', '소박한 모임'), ('quiet meeting', '조용한 모임')],
    ex: 'The holiday extravaganza featured lights, music, and dancers.',
    exampleKo: '연말 대형 쇼에는 조명, 음악, 무용수가 함께했다.',
  ),
  _g(
    'extra',
    '추가분, 여분 / 추가의',
    structureKo: 'extra(넘어서, 추가) = 기본에 더해지는 것',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '추가, 넘어서'},
    ],
    syns: [('add-on', '추가 항목'), ('bonus', '보너스')],
    ants: [('basic only', '기본만'), ('shortage', '부족')],
    ex: 'We paid a small extra for faster shipping.',
    exampleKo: '우리는 더 빠른 배송을 위해 작은 추가 요금을 냈다.',
  ),
  _g(
    'extrajudicial',
    '사법 절차 밖의, 법원 밖의',
    structureKo: 'extra(밖) + judicial(사법의) = 사법 절차 밖의',
    parts: [
      {'form': 'extra', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'judicial', 'role': 'root', 'meaning_ko': '사법의'},
    ],
    syns: [('outside court', '법원 밖'), ('non-trial', '재판 외')],
    ants: [('judicial', '사법의'), ('in court', '법정 내')],
    ex: 'The report examined extrajudicial settlements in rural towns.',
    exampleKo: '그 보고서는 시골 마을의 사법 절차 밖 합의를 조사했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'extraordinary': _ClozeCfg(
    blank: 'extraordinary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extraordinary'},
  ),
  'extracurricular': _ClozeCfg(
    blank: 'extracurricular',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extracurricular'},
  ),
  'extraterrestrial': _ClozeCfg(
    blank: 'extraterrestrial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'extraterrestrial'},
  ),
  'extraneous': _ClozeCfg(
    blank: 'extraneous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'extraneous'},
  ),
  'extrinsic': _ClozeCfg(
    blank: 'Extrinsic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'extrinsic'},
  ),
  'extrasensory': _ClozeCfg(
    blank: 'extrasensory',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extrasensory'},
  ),
  'extralegal': _ClozeCfg(
    blank: 'extralegal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'extralegal'},
  ),
  'extramarital': _ClozeCfg(
    blank: 'extramarital',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extramarital'},
  ),
  'extracellular': _ClozeCfg(
    blank: 'extracellular',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'extracellular'},
  ),
  'extracorporeal': _ClozeCfg(
    blank: 'extracorporeal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extracorporeal'},
  ),
  'extrapolation': _ClozeCfg(
    blank: 'extrapolation',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extrapolation'},
  ),
  'extradition': _ClozeCfg(
    blank: 'extradition',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extradition'},
  ),
  'extras': _ClozeCfg(
    blank: 'extras',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'extras'},
  ),
  'extranet': _ClozeCfg(
    blank: 'extranet',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extranet'},
  ),
  'extrusion': _ClozeCfg(
    blank: 'extrusion',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extrusion'},
  ),
  'extravaganza': _ClozeCfg(
    blank: 'extravaganza',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'extravaganza'},
  ),
  'extra': _ClozeCfg(
    blank: 'extra',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'extra'},
  ),
  'extrajudicial': _ClozeCfg(
    blank: 'extrajudicial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'extrajudicial'},
  ),
};