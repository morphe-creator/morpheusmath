// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ure 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'noun',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -ure 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ure',
      'meaning_ko': '행위·결과·상태',
      'note_ko':
          "-ure는 라틴어 어근 뒤에 붙어 행위·결과·상태를 나타내는 명사를 만듭니다. "
          'press→pressure(압력), cult→culture(문화), struct→structure(구조)처럼 '
          '동사·형용사 어근에서 추상적 결과나 상태를 나타내는 명사를 만들 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ure',
        'grade': 'middle',
        'name_ko': '-ure 접미어',
        'name_en': 'Suffix -ure',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ure_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ure suffix groups to $path');
}

Map<String, dynamic> _attachCloze(Map<String, dynamic> g) {
  final ess = (g['essential'] as Map).cast<String, dynamic>();
  final en = ess['en'] as String;
  final ex = g['mainExample'] as String;
  final cfg = _clozeFor[en]!;
  final blank = cfg.blank;
  final sentence = ex.replaceAll(RegExp('\\b$blank\\b', caseSensitive: false), '_____');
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
    'nature',
    '자연',
    priority: 3,
    structureKo: 'nat(태어나다) + ure(결과·상태) = 자연',
    parts: [
      {'form': 'nat', 'role': 'root', 'meaning_ko': '태어나다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과·상태'},
    ],
    syns: [('world', '세계'), ('environment', '환경')],
    ants: [('artifice', '인공')],
    ex: 'Nature walks help students learn names of local plants.',
    exampleKo: '자연 산책은 학생들이 지역 식물 이름을 배우는 데 도움이 된다.',
  ),
  _g(
    'culture',
    '문화',
    priority: 3,
    structureKo: 'cult(재배하다) + ure(행위·결과) = 문화',
    parts: [
      {'form': 'cult', 'role': 'root', 'meaning_ko': '재배하다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('society', '사회'), ('tradition', '전통')],
    ants: [('barbarism', '미개')],
    ex: 'School culture values kindness, teamwork, and honest effort.',
    exampleKo: '학교 문화는 친절, 팀워크, 성실한 노력을 중시한다.',
  ),
  _g(
    'picture',
    '그림',
    priority: 3,
    structureKo: 'pict(그리다) + ure(결과) = 그림',
    parts: [
      {'form': 'pict', 'role': 'root', 'meaning_ko': '그리다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('image', '이미지'), ('photo', '사진')],
    ants: [('reality', '현실')],
    ex: 'She drew a picture of the mountain behind our town.',
    exampleKo: '그녀는 우리 마을 뒤 산의 그림을 그렸다.',
  ),
  _g(
    'future',
    '미래',
    priority: 3,
    structureKo: 'futur(앞으로) + ure(상태) = 미래',
    parts: [
      {'form': 'futur', 'role': 'root', 'meaning_ko': '앞으로'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('tomorrow', '내일'), ('prospect', '전망')],
    ants: [('past', '과거')],
    ex: 'Planning for the future starts with setting clear goals.',
    exampleKo: '미래를 계획하는 것은 명확한 목표를 세우는 것에서 시작한다.',
  ),
  _g(
    'structure',
    '구조',
    priority: 3,
    structureKo: 'struct(쌓다) + ure(결과) = 구조',
    parts: [
      {'form': 'struct', 'role': 'root', 'meaning_ko': '쌓다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('framework', '골격'), ('form', '형태')],
    ants: [('chaos', '혼란')],
    ex: 'The bridge structure was tested before it opened to traffic.',
    exampleKo: '교량 구조는 교통이 개통되기 전에 시험되었다.',
  ),
  _g(
    'pressure',
    '압력',
    priority: 3,
    structureKo: 'press(누르다) + ure(결과) = 압력',
    parts: [
      {'form': 'press', 'role': 'root', 'meaning_ko': '누르다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('stress', '스트레스'), ('force', '힘')],
    ants: [('ease', '안락')],
    ex: 'Peer pressure can make it hard to say no sometimes.',
    exampleKo: '또래 압력은 때로 거절하기 어렵게 만들 수 있다.',
  ),
  _g(
    'pleasure',
    '기쁨',
    priority: 2,
    structureKo: 'pleas(기쁘게 하다) + ure(결과) = 기쁨',
    parts: [
      {'form': 'pleas', 'role': 'root', 'meaning_ko': '기쁘게 하다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('joy', '기쁨'), ('delight', '즐거움')],
    ants: [('pain', '고통')],
    ex: 'It is a pleasure to welcome new students to our club.',
    exampleKo: '새 학생들을 우리 동아리에 환영하는 것은 기쁜 일이다.',
  ),
  _g(
    'measure',
    '측정',
    priority: 2,
    structureKo: 'meas(재다) + ure(행위·결과) = 측정',
    parts: [
      {'form': 'meas', 'role': 'root', 'meaning_ko': '재다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('amount', '양'), ('step', '조치')],
    ants: [('guess', '추측')],
    ex: 'Nurses measure temperature before giving basic first aid.',
    exampleKo: '간호사는 기본 응급처치를 하기 전에 체온을 측정한다.',
  ),
  _g(
    'mixture',
    '혼합물',
    priority: 2,
    structureKo: 'mix(섞다) + ure(결과) = 혼합물',
    parts: [
      {'form': 'mix', 'role': 'root', 'meaning_ko': '섞다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('blend', '혼합'), ('compound', '화합물')],
    ants: [('purity', '순수')],
    ex: 'A mixture of sand and soil filled the classroom plant pots.',
    exampleKo: '모래와 흙의 혼합물이 교실 화분을 채웠다.',
  ),
  _g(
    'failure',
    '실패',
    priority: 2,
    structureKo: 'fail(실패하다) + ure(결과) = 실패',
    parts: [
      {'form': 'fail', 'role': 'root', 'meaning_ko': '실패하다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('defeat', '패배'), ('collapse', '붕괴')],
    ants: [('success', '성공')],
    ex: 'Failure in one test does not define your whole ability.',
    exampleKo: '한 번의 시험 실패가 당신의 전체 능력을 규정하지 않는다.',
  ),
  _g(
    'exposure',
    '노출',
    priority: 2,
    structureKo: 'expos(드러내다) + ure(행위·결과) = 노출',
    parts: [
      {'form': 'expos', 'role': 'root', 'meaning_ko': '드러내다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('disclosure', '공개'), ('contact', '접촉')],
    ants: [('shelter', '피난')],
    ex: 'Sun exposure increased after the long outdoor field trip.',
    exampleKo: '긴 야외 현장 학습 후 햇빛 노출이 늘었다.',
  ),
  _g(
    'closure',
    '폐쇄',
    priority: 2,
    structureKo: 'clos(닫다) + ure(행위·결과) = 폐쇄',
    parts: [
      {'form': 'clos', 'role': 'root', 'meaning_ko': '닫다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('shutdown', '중단'), ('ending', '종료')],
    ants: [('opening', '개방')],
    ex: 'Road closure diverted buses around the construction zone.',
    exampleKo: '도로 폐쇄로 버스가 공사 구역을 우회했다.',
  ),
  _g(
    'sculpture',
    '조각',
    priority: 1,
    structureKo: 'sculpt(조각하다) + ure(결과) = 조각',
    parts: [
      {'form': 'sculpt', 'role': 'root', 'meaning_ko': '조각하다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('statue', '조상'), ('carving', '조각품')],
    ants: [('painting', '그림')],
    ex: 'The sculpture garden displays works by young local artists.',
    exampleKo: '조각 정원은 지역 젊은 예술가들의 작품을 전시한다.',
  ),
  _g(
    'texture',
    '질감',
    priority: 1,
    structureKo: 'text(짜다) + ure(결과) = 질감',
    parts: [
      {'form': 'text', 'role': 'root', 'meaning_ko': '짜다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('feel', '느낌'), ('surface', '표면')],
    ants: [('smoothness', '매끄러움')],
    ex: 'The fabric texture felt rough compared with soft cotton.',
    exampleKo: '그 천의 질감은 부드러운 면과 비교해 거칠게 느껴졌다.',
  ),
  _g(
    'fracture',
    '골절',
    priority: 1,
    structureKo: 'fract(부수다) + ure(결과) = 골절',
    parts: [
      {'form': 'fract', 'role': 'root', 'meaning_ko': '부수다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '결과'},
    ],
    syns: [('break', '파손'), ('crack', '균열')],
    ants: [('wholeness', '온전함')],
    ex: 'The doctor checked the wrist fracture with a small X-ray.',
    exampleKo: '의사는 작은 X-ray로 손목 골절을 확인했다.',
  ),
  _g(
    'moisture',
    '습기',
    priority: 1,
    structureKo: 'moist(촉촉한) + ure(상태) = 습기',
    parts: [
      {'form': 'moist', 'role': 'root', 'meaning_ko': '촉촉한'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('dampness', '눅눅함'), ('humidity', '습도')],
    ants: [('dryness', '건조')],
    ex: 'Moisture in the soil helps seeds sprout during spring rains.',
    exampleKo: '흙 속 습기는 봄비 동안 씨앗이 싹트는 데 도움이 된다.',
  ),
  _g(
    'departure',
    '출발',
    priority: 1,
    structureKo: 'depart(떠나다) + ure(행위·결과) = 출발',
    parts: [
      {'form': 'depart', 'role': 'root', 'meaning_ko': '떠나다'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('leaving', '떠남'), ('exit', '퇴장')],
    ants: [('arrival', '도착')],
    ex: 'The departure gate filled with families saying quick goodbyes.',
    exampleKo: '출발 게이트는 짧은 작별 인사를 나누는 가족들로 가득했다.',
  ),
  _g(
    'adventure',
    '모험',
    priority: 1,
    structureKo: 'advent(도래) + ure(행위·결과) = 모험',
    parts: [
      {'form': 'advent', 'role': 'root', 'meaning_ko': '도래, 도착'},
      {'form': 'ure', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('journey', '여정'), ('quest', '탐험')],
    ants: [('routine', '일상')],
    ex: 'The camping trip became an adventure none of us will forget.',
    exampleKo: '캠핑 여행은 우리 누구도 잊지 못할 모험이 되었다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'nature': _ClozeCfg(
    blank: 'nature',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nature'},
  ),
  'culture': _ClozeCfg(
    blank: 'culture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'culture'},
  ),
  'picture': _ClozeCfg(
    blank: 'picture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'picture'},
  ),
  'future': _ClozeCfg(
    blank: 'future',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'future'},
  ),
  'structure': _ClozeCfg(
    blank: 'structure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'structure'},
  ),
  'pressure': _ClozeCfg(
    blank: 'pressure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pressure'},
  ),
  'pleasure': _ClozeCfg(
    blank: 'pleasure',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pleasure'},
  ),
  'measure': _ClozeCfg(
    blank: 'measure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'measure'},
  ),
  'mixture': _ClozeCfg(
    blank: 'mixture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mixture'},
  ),
  'failure': _ClozeCfg(
    blank: 'failure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'failure'},
  ),
  'exposure': _ClozeCfg(
    blank: 'exposure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'exposure'},
  ),
  'closure': _ClozeCfg(
    blank: 'closure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'closure'},
  ),
  'sculpture': _ClozeCfg(
    blank: 'sculpture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sculpture'},
  ),
  'texture': _ClozeCfg(
    blank: 'texture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'texture'},
  ),
  'fracture': _ClozeCfg(
    blank: 'fracture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fracture'},
  ),
  'moisture': _ClozeCfg(
    blank: 'moisture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'moisture'},
  ),
  'departure': _ClozeCfg(
    blank: 'departure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'departure'},
  ),
  'adventure': _ClozeCfg(
    blank: 'adventure',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'adventure'},
  ),
};