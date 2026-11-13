// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 micro- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 micro- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'micro-',
      'meaning_ko': '아주 작은, 미세한',
      'note_ko':
          "micro-는 'small / tiny'의 뜻으로, "
          'scope→microscope(작은 것을 보는), phone→microphone(작은 소리), chip→microchip(아주 작은 칩)처럼 '
          '크기가 매우 작은 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_micro',
        'grade': 'middle',
        'name_ko': 'micro- 접두어',
        'name_en': 'Prefix micro-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_micro_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} micro- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'microscope',
  'microphone',
  'microchip',
  'microorganism',
  'microbe',
  'microwave',
  'microfiber',
  'micrometer',
  'microsecond',
  'microclimate',
  'microplastics',
  'microfossil',
  'microsurgery',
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
    'microscope',
    '현미경',
    structureKo: 'micro(작은) + scope(보다) = 작은 것을 보는 기구 = 현미경',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'scope', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('magnifier tool', '확대 기구'), ('lab instrument', '실험 기구')],
    ants: [('telescope', '망원경'), ('naked eye', '육안')],
    ex: 'We used a microscope to study plant cells.',
    exampleKo: '우리는 식물 세포를 관찰하기 위해 현미경을 사용했다.',
  ),
  _g(
    'microphone',
    '마이크, 마이크로폰',
    structureKo: 'micro(작은) + phone(소리) = 작은 소리를 받는 = 마이크',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'phone', 'role': 'root', 'meaning_ko': '소리'},
    ],
    syns: [('mic', '마이크'), ('audio input', '음성 입력')],
    ants: [('speaker', '스피커'), ('silence', '침묵')],
    ex: 'Speak clearly into the microphone during the recording.',
    exampleKo: '녹음할 때 마이크에 대고 분명하게 말하세요.',
  ),
  _g(
    'microchip',
    '마이크로칩, 소형 반도체 칩',
    structureKo: 'micro(작은) + chip(조각) = 아주 작은 칩 = 마이크로칩',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'chip', 'role': 'root', 'meaning_ko': '조각, 칩'},
    ],
    syns: [('processor chip', '처리 칩'), ('integrated circuit', '집적 회로')],
    ants: [('large board', '큰 기판')],
    ex: 'A tiny microchip controls the smartwatch functions.',
    exampleKo: '작은 마이크로칩이 스마트워치 기능을 제어한다.',
  ),
  _g(
    'microorganism',
    '미생물',
    structureKo: 'micro(작은) + organism(생물) = 아주 작은 생물 = 미생물',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'organism', 'role': 'root', 'meaning_ko': '생물'},
    ],
    syns: [('microbe', '미생물'), ('germ', '세균')],
    ants: [('large animal', '큰 동물'), ('plant', '식물')],
    ex: 'Some microorganisms help soil stay healthy.',
    exampleKo: '일부 미생물은 토양을 건강하게 유지하는 데 도움이 된다.',
  ),
  _g(
    'microbe',
    '미생물, 미세 생물',
    structureKo: 'micro(작은) + be(생물) = 작은 생물 = 미생물',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'be', 'role': 'root', 'meaning_ko': '생물, 존재'},
    ],
    syns: [('bacterium', '세균'), ('germ', '균')],
    ants: [('macrobe', '큰 생물')],
    ex: 'Wash your hands to remove harmful microbes.',
    exampleKo: '손을 씻어 해로운 미생물을 제거하세요.',
  ),
  _g(
    'microwave',
    '마이크로파 / 전자레인지',
    structureKo: 'micro(작은) + wave(파동) = 짧은 파동 = 마이크로파',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'wave', 'role': 'root', 'meaning_ko': '파동'},
    ],
    syns: [('oven', '전자레인지'), ('radio wave band', '전파 대역')],
    ants: [('radio wave', '라디오파'), ('visible light', '가시광선')],
    ex: 'Heat the soup in the microwave for two minutes.',
    exampleKo: '전자레인지에서 수프를 2분간 데우세요.',
  ),
  _g(
    'microfiber',
    '초미세 섬유',
    structureKo: 'micro(작은) + fiber(섬유) = 아주 가는 섬유',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'fiber', 'role': 'root', 'meaning_ko': '섬유'},
    ],
    syns: [('fine cloth', '고운 천'), ('synthetic fiber', '합성 섬유')],
    ants: [('coarse fiber', '거친 섬유'), ('cotton rope', '면 밧줄')],
    ex: 'Microfiber cloths clean screens without scratches.',
    exampleKo: '초미세 섬유 천은 화면을 긁지 않고 닦아 준다.',
  ),
  _g(
    'micrometer',
    '마이크로미터(백만분의 1미터)',
    structureKo: 'micro(작은) + meter(미터) = 백만분의 1미터',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'meter', 'role': 'root', 'meaning_ko': '미터'},
    ],
    syns: [('micron', '미크론'), ('tiny unit', '아주 작은 단위')],
    ants: [('kilometer', '킬로미터'), ('meter', '미터')],
    ex: 'A human hair is about 70 micrometers wide.',
    exampleKo: '사람 머리카락 너비는 약 70마이크로미터이다.',
  ),
  _g(
    'microsecond',
    '마이크로초(백만분의 1초)',
    structureKo: 'micro(작은) + second(초) = 백만분의 1초',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'second', 'role': 'root', 'meaning_ko': '초'},
    ],
    syns: [('tiny time unit', '아주 짧은 시간')],
    ants: [('second', '초'), ('minute', '분')],
    ex: 'The camera shutter opens for only a few microseconds.',
    exampleKo: '카메라 셔터는 몇 마이크로초 동안만 열린다.',
  ),
  _g(
    'microclimate',
    '국지 기후, 소규모 기후',
    structureKo: 'micro(작은) + climate(기후) = 작은 범위의 기후',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'climate', 'role': 'root', 'meaning_ko': '기후'},
    ],
    syns: [('local climate', '지역 기후'), ('small environment', '소규모 환경')],
    ants: [('global climate', '전 지구 기후')],
    ex: 'The valley has a warm microclimate in winter.',
    exampleKo: '그 계곡은 겨울에 따뜻한 국지 기후를 갖는다.',
  ),
  _g(
    'microplastics',
    '미세 플라스틱',
    structureKo: 'micro(작은) + plastics(플라스틱) = 아주 작은 플라스틱 조각',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'plastics', 'role': 'root', 'meaning_ko': '플라스틱'},
    ],
    syns: [('tiny plastic bits', '작은 플라스틱 조각'), ('plastic particles', '플라스틱 입자')],
    ants: [('large debris', '큰 쓰레기')],
    ex: 'Volunteers collected microplastics from the beach sand.',
    exampleKo: '자원봉사자들이 해변 모래에서 미세 플라스틱을 수거했다.',
  ),
  _g(
    'microfossil',
    '미화석',
    structureKo: 'micro(작은) + fossil(화석) = 아주 작은 화석',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'fossil', 'role': 'root', 'meaning_ko': '화석'},
    ],
    syns: [('tiny fossil', '작은 화석')],
    ants: [('dinosaur bone', '공룡 뼈')],
    ex: 'Scientists study microfossils to learn about ancient seas.',
    exampleKo: '과학자들은 고대 바다에 대해 알기 위해 미화석을 연구한다.',
  ),
  _g(
    'microsurgery',
    '미세 수술',
    structureKo: 'micro(작은) + surgery(수술) = 아주 작은 규모의 수술',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은, 미세한'},
      {'form': 'surgery', 'role': 'root', 'meaning_ko': '수술'},
    ],
    syns: [('precision surgery', '정밀 수술')],
    ants: [('major surgery', '대수술')],
    ex: 'Microsurgery can repair very small blood vessels.',
    exampleKo: '미세 수술은 아주 작은 혈관을 복구할 수 있다.',
  ),
  _g(
    'microscopic',
    '현미경으로 보이는, 아주 작은',
    structureKo: 'micro(작은) + scopic(보는) + ic = 현미경으로 보이는',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'scopic', 'role': 'root', 'meaning_ko': '보는'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('tiny', '아주 작은'), ('invisible to eye', '눈에 안 보이는')],
    ants: [('visible', '보이는'), ('large', '큰')],
    ex: 'Dust contains microscopic particles we cannot see.',
    exampleKo: '먼지에는 우리가 볼 수 없는 미세한 입자가 들어 있다.',
  ),
  _g(
    'microbial',
    '미생물의',
    structureKo: 'micro(작은) + bi(생명) + al = 미생물의',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'bi', 'role': 'root', 'meaning_ko': '생명'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('germ-related', '세균 관련'), ('bacterial', '세균의')],
    ants: [('viral only', '바이러스만의')],
    ex: 'Microbial growth increases in warm, wet food.',
    exampleKo: '미생물 증식은 따뜻하고 습한 음식에서 늘어난다.',
  ),
  _g(
    'microeconomic',
    '미시경제의',
    structureKo: 'micro(작은) + economic(경제의) = 작은 단위 경제 = 미시경제의',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'economic', 'role': 'root', 'meaning_ko': '경제의'},
    ],
    syns: [('local economy', '지역 경제'), ('individual market', '개별 시장')],
    ants: [('macroeconomic', '거시경제의')],
    ex: 'Our class discussed microeconomic choices of households.',
    exampleKo: '우리 반은 가계의 미시경제적 선택을 논의했다.',
  ),
  _g(
    'microsurgical',
    '미세 수술의',
    structureKo: 'micro(미세한) + surgical(수술의) = 미세 수술의',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '미세한'},
      {'form': 'surgical', 'role': 'root', 'meaning_ko': '수술의'},
    ],
    syns: [('precision medical', '정밀 의료의')],
    ants: [('general surgery', '일반 수술의')],
    ex: 'Microsurgical tools require steady hands.',
    exampleKo: '미세 수술 도구는 흔들리지 않는 손이 필요하다.',
  ),
  _g(
    'microscale',
    '미세 규모의, 아주 작은 규모의',
    structureKo: 'micro(작은) + scale(규모) = 아주 작은 규모의',
    parts: [
      {'form': 'micro', 'role': 'prefix', 'meaning_ko': '작은'},
      {'form': 'scale', 'role': 'root', 'meaning_ko': '규모'},
    ],
    syns: [('tiny scale', '미세 규모'), ('miniature level', '소형 수준')],
    ants: [('large scale', '대규모'), ('macroscale', '거시 규모')],
    ex: 'Engineers design sensors at the microscale.',
    exampleKo: '엔지니어들은 미세 규모로 센서를 설계한다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'microscope': _ClozeCfg(
    blank: 'microscope',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'microscope'},
  ),
  'microphone': _ClozeCfg(
    blank: 'microphone',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'microphone'},
  ),
  'microchip': _ClozeCfg(
    blank: 'microchip',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'microchip'},
  ),
  'microorganism': _ClozeCfg(
    blank: 'microorganisms',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microorganism'},
  ),
  'microbe': _ClozeCfg(
    blank: 'microbes',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'microbe'},
  ),
  'microwave': _ClozeCfg(
    blank: 'microwave',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'microwave'},
  ),
  'microfiber': _ClozeCfg(
    blank: 'Microfiber',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microfiber'},
  ),
  'micrometer': _ClozeCfg(
    blank: 'micrometers',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'micrometer'},
  ),
  'microsecond': _ClozeCfg(
    blank: 'microseconds',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microsecond'},
  ),
  'microclimate': _ClozeCfg(
    blank: 'microclimate',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'microclimate'},
  ),
  'microplastics': _ClozeCfg(
    blank: 'microplastics',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microplastics'},
  ),
  'microfossil': _ClozeCfg(
    blank: 'microfossils',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microfossil'},
  ),
  'microsurgery': _ClozeCfg(
    blank: 'Microsurgery',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'microsurgery'},
  ),
  'microscopic': _ClozeCfg(
    blank: 'microscopic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microscopic'},
  ),
  'microbial': _ClozeCfg(
    blank: 'Microbial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'microbial'},
  ),
  'microeconomic': _ClozeCfg(
    blank: 'microeconomic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'microeconomic'},
  ),
  'microsurgical': _ClozeCfg(
    blank: 'Microsurgical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microsurgical'},
  ),
  'microscale': _ClozeCfg(
    blank: 'microscale',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'microscale'},
  ),
};