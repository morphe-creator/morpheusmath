// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ship 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ship 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ship',
      'meaning_ko': '관계·자격·지위 명사',
      'note_ko':
          "-ship은 명사·형용사 어근 뒤에 붙어 '관계·자격·지위·기술'을 나타내는 추상 명사를 만듭니다. "
          'friend→friendship(우정), leader→leadership(지도력), member→membership(회원 자격)처럼 '
          '사람·사물 사이의 관계나 어떤 지위·자격을 구체적인 명사로 바꿀 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ship',
        'grade': 'middle',
        'name_ko': '-ship 접미어',
        'name_en': 'Suffix -ship',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ship_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ship suffix groups to $path');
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
    'friendship',
    '우정',
    priority: 3,
    structureKo: 'friend(친구) + ship(관계) = 우정',
    parts: [
      {'form': 'friend', 'role': 'root', 'meaning_ko': '친구'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('bond', '유대'), ('companionship', '교제')],
    ants: [('enmity', '적대')],
    ex: 'Their friendship grew stronger after they worked on the project together.',
    exampleKo: '그들은 함께 프로젝트를 하면서 우정이 더 깊어졌다.',
  ),
  _g(
    'leadership',
    '리더십, 지도력',
    priority: 3,
    structureKo: 'leader(지도자) + ship(지위) = 지도력',
    parts: [
      {'form': 'leader', 'role': 'root', 'meaning_ko': '지도자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('guidance', '안내'), ('direction', '지휘')],
    ants: [('followership', '추종')],
    ex: 'Strong leadership helped the club finish the fundraiser on time.',
    exampleKo: '강한 리더십이 동아리가 모금 행사를 제때 끝내는 데 도움이 되었다.',
  ),
  _g(
    'membership',
    '회원 자격, 회원 신분',
    priority: 3,
    structureKo: 'member(회원) + ship(자격) = 회원 자격',
    parts: [
      {'form': 'member', 'role': 'root', 'meaning_ko': '회원'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('enrollment', '가입'), ('affiliation', '소속')],
    ants: [('expulsion', '제명')],
    ex: 'She renewed her membership at the public library last week.',
    exampleKo: '그녀는 지난주에 공공 도서관 회원 자격을 갱신했다.',
  ),
  _g(
    'partnership',
    '파트너십, 동업 관계',
    priority: 3,
    structureKo: 'partner(동료) + ship(관계) = 동업 관계',
    parts: [
      {'form': 'partner', 'role': 'root', 'meaning_ko': '동료·파트너'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('alliance', '동맹'), ('collaboration', '협력')],
    ants: [('rivalry', '경쟁')],
    ex: 'The bakery formed a partnership with a local coffee shop.',
    exampleKo: '그 베이커리는 지역 커피숍과 파트너십을 맺었다.',
  ),
  _g(
    'scholarship',
    '장학금',
    priority: 3,
    structureKo: 'scholar(학자) + ship(자격) = 장학금',
    parts: [
      {'form': 'scholar', 'role': 'root', 'meaning_ko': '학자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('grant', '장학 지원금'), ('fellowship', '연구 장학')],
    ants: [('expense', '비용')],
    ex: 'He won a scholarship that paid for his first year of college.',
    exampleKo: '그는 대학 1학년 등록금을 내 주는 장학금을 받았다.',
  ),
  _g(
    'citizenship',
    '시민권, 시민 신분',
    priority: 3,
    structureKo: 'citizen(시민) + ship(지위) = 시민권',
    parts: [
      {'form': 'citizen', 'role': 'root', 'meaning_ko': '시민'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('nationality', '국적'), ('nativity', '출생지')],
    ants: [('statelessness', '무국적')],
    ex: 'Voting is one important duty of citizenship in a democracy.',
    exampleKo: '투표는 민주주의에서 시민권의 중요한 의무 중 하나이다.',
  ),
  _g(
    'relationship',
    '관계',
    priority: 2,
    structureKo: 'relation(관련) + ship(관계) = 관계',
    parts: [
      {'form': 'relation', 'role': 'root', 'meaning_ko': '관련'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('connection', '연결'), ('bond', '유대')],
    ants: [('estrangement', '소원')],
    ex: 'Open communication improved their relationship at work.',
    exampleKo: '솔직한 대화가 직장에서 그들의 관계를 개선했다.',
  ),
  _g(
    'ownership',
    '소유권',
    priority: 2,
    structureKo: 'owner(소유자) + ship(지위) = 소유권',
    parts: [
      {'form': 'owner', 'role': 'root', 'meaning_ko': '소유자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('possession', '소유'), ('title', '소유권')],
    ants: [('rental', '임대')],
    ex: 'Proof of ownership was required before the bike could be registered.',
    exampleKo: '자전거를 등록하려면 소유권 증명이 필요했다.',
  ),
  _g(
    'hardship',
    '고난, 어려움',
    priority: 2,
    structureKo: 'hard(어려운) + ship(상태) = 고난',
    parts: [
      {'form': 'hard', 'role': 'root', 'meaning_ko': '어려운'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('difficulty', '곤란'), ('adversity', '역경')],
    ants: [('comfort', '안락')],
    ex: 'The family faced hardship when the factory closed suddenly.',
    exampleKo: '공장이 갑자기 문을 닫자 그 가족은 고난을 겪었다.',
  ),
  _g(
    'championship',
    '챔피언십, 우승',
    priority: 2,
    structureKo: 'champion(우승자) + ship(지위) = 챔피언십',
    parts: [
      {'form': 'champion', 'role': 'root', 'meaning_ko': '우승자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('title', '우승'), ('trophy', '트로피')],
    ants: [('defeat', '패배')],
    ex: 'The team celebrated winning the regional championship last night.',
    exampleKo: '그 팀은 어젯밤 지역 챔피언십 우승을 축하했다.',
  ),
  _g(
    'fellowship',
    '동료 관계, 연구 장학',
    priority: 2,
    structureKo: 'fellow(동료) + ship(관계) = 동료 관계',
    parts: [
      {'form': 'fellow', 'role': 'root', 'meaning_ko': '동료'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('camaraderie', '동료애'), ('companionship', '교제')],
    ants: [('isolation', '고립')],
    ex: 'Graduate students valued the fellowship they found in the lab.',
    exampleKo: '대학원생들은 연구실에서 얻은 동료 관계를 소중히 여겼다.',
  ),
  _g(
    'companionship',
    '동행, 교제',
    priority: 2,
    structureKo: 'companion(동반자) + ship(관계) = 교제',
    parts: [
      {'form': 'companion', 'role': 'root', 'meaning_ko': '동반자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('company', '동행'), ('friendship', '우정')],
    ants: [('loneliness', '외로움')],
    ex: 'The dog offered companionship to the elderly man living alone.',
    exampleKo: '그 개는 혼자 사는 노인에게 동행을 해 주었다.',
  ),
  _g(
    'workmanship',
    '솜씨, 장인 정신',
    priority: 1,
    structureKo: 'workman(장인) + ship(기술) = 솜씨',
    parts: [
      {'form': 'workman', 'role': 'root', 'meaning_ko': '장인'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('craftsmanship', '장인 정신'), ('skill', '기술')],
    ants: [('sloppiness', '대충함')],
    ex: 'Visitors admired the fine workmanship on the wooden chair.',
    exampleKo: '방문객들은 나무 의자의 정교한 솜씨를 감탄했다.',
  ),
  _g(
    'sponsorship',
    '후원, 스폰서십',
    priority: 1,
    structureKo: 'sponsor(후원자) + ship(지위) = 후원',
    parts: [
      {'form': 'sponsor', 'role': 'root', 'meaning_ko': '후원자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('backing', '지원'), ('patronage', '후원')],
    ants: [('withdrawal', '철회')],
    ex: 'Corporate sponsorship helped fund the school science fair.',
    exampleKo: '기업 후원이 학교 과학 박람회 자금을 마련하는 데 도움이 되었다.',
  ),
  _g(
    'dictatorship',
    '독재, 독재 정권',
    priority: 1,
    structureKo: 'dictator(독재자) + ship(지위) = 독재',
    parts: [
      {'form': 'dictator', 'role': 'root', 'meaning_ko': '독재자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('tyranny', '폭정'), ('autocracy', '독재 정치')],
    ants: [('democracy', '민주주의')],
    ex: 'The novel describes life under a harsh dictatorship in the 1970s.',
    exampleKo: '그 소설은 1970년대 가혹한 독재 정권 아래의 삶을 묘사한다.',
  ),
  _g(
    'internship',
    '인턴십, 실습',
    priority: 1,
    structureKo: 'intern(인턴) + ship(자격) = 인턴십',
    parts: [
      {'form': 'intern', 'role': 'root', 'meaning_ko': '인턴'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('training', '연수'), ('apprenticeship', '도제 실습')],
    ants: [('employment', '고용')],
    ex: 'Her summer internship at the hospital taught her basic patient care.',
    exampleKo: '병원에서의 여름 인턴십이 기본적인 환자 돌봄을 가르쳐 주었다.',
  ),
  _g(
    'authorship',
    '저작, 집필',
    priority: 1,
    structureKo: 'author(저자) + ship(지위) = 저작',
    parts: [
      {'form': 'author', 'role': 'root', 'meaning_ko': '저자'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('writing', '집필'), ('composition', '저작')],
    ants: [('plagiarism', '표절')],
    ex: 'The library confirmed authorship of the rare manuscript.',
    exampleKo: '도서관은 그 희귀 원고의 저작을 확인했다.',
  ),
  _g(
    'kinship',
    '친족 관계, 혈연',
    priority: 1,
    structureKo: 'kin(친척) + ship(관계) = 친족 관계',
    parts: [
      {'form': 'kin', 'role': 'root', 'meaning_ko': '친척'},
      {'form': 'ship', 'role': 'suffix', 'meaning_ko': '관계·자격'},
    ],
    syns: [('lineage', '혈통'), ('relation', '친족')],
    ants: [('stranger', '낯선 사람')],
    ex: 'DNA tests revealed a surprising kinship between the two families.',
    exampleKo: 'DNA 검사가 두 가족 사이의 놀라운 친족 관계를 밝혀 냈다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'friendship': _ClozeCfg(
    blank: 'friendship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'friendship'},
  ),
  'leadership': _ClozeCfg(
    blank: 'leadership',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'leadership'},
  ),
  'membership': _ClozeCfg(
    blank: 'membership',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'membership'},
  ),
  'partnership': _ClozeCfg(
    blank: 'partnership',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'partnership'},
  ),
  'scholarship': _ClozeCfg(
    blank: 'scholarship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'scholarship'},
  ),
  'citizenship': _ClozeCfg(
    blank: 'citizenship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'citizenship'},
  ),
  'relationship': _ClozeCfg(
    blank: 'relationship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'relationship'},
  ),
  'ownership': _ClozeCfg(
    blank: 'ownership',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'ownership'},
  ),
  'hardship': _ClozeCfg(
    blank: 'hardship',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hardship'},
  ),
  'championship': _ClozeCfg(
    blank: 'championship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'championship'},
  ),
  'fellowship': _ClozeCfg(
    blank: 'fellowship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fellowship'},
  ),
  'companionship': _ClozeCfg(
    blank: 'companionship',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'companionship'},
  ),
  'workmanship': _ClozeCfg(
    blank: 'workmanship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'workmanship'},
  ),
  'sponsorship': _ClozeCfg(
    blank: 'sponsorship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sponsorship'},
  ),
  'dictatorship': _ClozeCfg(
    blank: 'dictatorship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dictatorship'},
  ),
  'internship': _ClozeCfg(
    blank: 'internship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'internship'},
  ),
  'authorship': _ClozeCfg(
    blank: 'authorship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'authorship'},
  ),
  'kinship': _ClozeCfg(
    blank: 'kinship',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'kinship'},
  ),
};