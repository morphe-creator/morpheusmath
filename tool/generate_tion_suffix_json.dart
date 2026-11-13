// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -tion/-sion 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -tion/-sion 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-tion / -sion',
      'meaning_ko': '명사화 (행위·과정·상태)',
      'note_ko':
          "-tion/-sion은 동사·형용사 어간 뒤에 붙어 행위·과정·상태를 나타내는 명사를 만듭니다. "
          'act→action(행동), educate→education(교육), permit→permission(허가)처럼 '
          '동사를 명사로 바꿀 때 자주 쓰이며, 철자는 -tion과 -sion 두 가지로 나뉩니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_tion',
        'grade': 'middle',
        'name_ko': '-tion/-sion 접미어',
        'name_en': 'Suffix -tion/-sion',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_tion_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -tion/-sion suffix groups to $path');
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
    'action',
    '행동, 조치',
    priority: 3,
    structureKo: 'act(행동하다) + ion(명사화) = 행동',
    parts: [
      {'form': 'act', 'role': 'root', 'meaning_ko': '행동하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('deed', '행위'), ('step', '조치')],
    ants: [('inaction', '무행동')],
    ex: 'Quick action by the lifeguard saved the swimmer.',
    exampleKo: '인명 구조원의 빠른 조치가 수영하는 사람을 구했다.',
  ),
  _g(
    'education',
    '교육',
    priority: 3,
    structureKo: 'educat(가르치다) + ion(명사화) = 교육',
    parts: [
      {'form': 'educat', 'role': 'root', 'meaning_ko': '가르치다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('schooling', '학교 교육'), ('instruction', '지도')],
    ants: [('ignorance', '무지')],
    ex: 'A good education opens doors to many careers.',
    exampleKo: '좋은 교육은 많은 진로의 문을 연다.',
  ),
  _g(
    'question',
    '질문',
    priority: 3,
    structureKo: 'quest(묻다) + ion(명사화) = 질문',
    parts: [
      {'form': 'quest', 'role': 'root', 'meaning_ko': '묻다, 구하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('inquiry', '문의'), ('query', '질의')],
    ants: [('answer', '답')],
    ex: 'The student raised a question about the homework deadline.',
    exampleKo: '그 학생은 숙제 마감일에 대해 질문을 했다.',
  ),
  _g(
    'reaction',
    '반응',
    priority: 3,
    structureKo: 'react(반응하다) + ion(명사화) = 반응',
    parts: [
      {'form': 'react', 'role': 'root', 'meaning_ko': '반응하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('response', '응답'), ('reply', '반응')],
    ants: [('silence', '침묵')],
    ex: 'Her reaction to the surprise party was pure joy.',
    exampleKo: '깜짝 파티에 대한 그녀의 반응은 순수한 기쁨이었다.',
  ),
  _g(
    'collection',
    '수집, 모음',
    priority: 3,
    structureKo: 'collect(모으다) + ion(명사화) = 수집',
    parts: [
      {'form': 'collect', 'role': 'root', 'meaning_ko': '모으다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('set', '모음'), ('group', '집합')],
    ants: [('dispersal', '분산')],
    ex: 'The museum displayed a collection of ancient coins.',
    exampleKo: '박물관은 고대 동전 수집품을 전시했다.',
  ),
  _g(
    'infection',
    '감염',
    priority: 3,
    structureKo: 'infect(감염시키다) + ion(명사화) = 감염',
    parts: [
      {'form': 'infect', 'role': 'root', 'meaning_ko': '감염시키다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('contagion', '전염'), ('outbreak', '질병 확산')],
    ants: [('immunity', '면역')],
    ex: 'The nurse checked the wound for signs of infection.',
    exampleKo: '간호사는 상처에 감염 징후가 있는지 확인했다.',
  ),
  _g(
    'permission',
    '허가, 승인',
    priority: 2,
    structureKo: 'permit(허락하다) + sion(명사화) = 허가',
    parts: [
      {'form': 'permit', 'role': 'root', 'meaning_ko': '허락하다'},
      {'form': 'sion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('approval', '승인'), ('consent', '동의')],
    ants: [('refusal', '거절'), ('ban', '금지')],
    ex: 'You need permission to use the science lab after school.',
    exampleKo: '방과 후 과학 실험실을 쓰려면 허가가 필요하다.',
  ),
  _g(
    'discussion',
    '토론, 논의',
    priority: 2,
    structureKo: 'discuss(논의하다) + ion(명사화) = 토론',
    parts: [
      {'form': 'discuss', 'role': 'root', 'meaning_ko': '논의하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('debate', '토론'), ('talk', '대화')],
    ants: [('silence', '침묵')],
    ex: 'The class had a lively discussion about climate change.',
    exampleKo: '학급은 기후 변화에 대해 활발한 토론을 했다.',
  ),
  _g(
    'pollution',
    '오염',
    priority: 2,
    structureKo: 'pollut(오염시키다) + ion(명사화) = 오염',
    parts: [
      {'form': 'pollut', 'role': 'root', 'meaning_ko': '오염시키다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('contamination', '오염'), ('smog', '스모그')],
    ants: [('cleanliness', '청결')],
    ex: 'Air pollution was worse near the busy highway.',
    exampleKo: '바쁜 고속도로 근처에서 대기 오염이 더 심했다.',
  ),
  _g(
    'invention',
    '발명',
    priority: 2,
    structureKo: 'invent(발명하다) + ion(명사화) = 발명',
    parts: [
      {'form': 'invent', 'role': 'root', 'meaning_ko': '발명하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('creation', '창작'), ('innovation', '혁신')],
    ants: [('imitation', '모방')],
    ex: 'The invention of the telephone changed how people communicate.',
    exampleKo: '전화의 발명은 사람들이 소통하는 방식을 바꿨다.',
  ),
  _g(
    'attention',
    '주의, 관심',
    priority: 2,
    structureKo: 'attent(주의하다) + ion(명사화) = 주의',
    parts: [
      {'form': 'attent', 'role': 'root', 'meaning_ko': '주의하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('focus', '집중'), ('notice', '주목')],
    ants: [('neglect', '방치')],
    ex: 'Pay close attention to the safety instructions on the label.',
    exampleKo: '라벨의 안전 지침에 세심한 주의를 기울여라.',
  ),
  _g(
    'formation',
    '형성',
    priority: 2,
    structureKo: 'format(만들다) + ion(명사화) = 형성',
    parts: [
      {'form': 'format', 'role': 'root', 'meaning_ko': '만들다, 형성하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('creation', '생성'), ('development', '발달')],
    ants: [('dissolution', '해체')],
    ex: 'Cloud formation increased as the humid air rose.',
    exampleKo: '습한 공기가 올라가면서 구름 형성이 늘었다.',
  ),
  _g(
    'acquisition',
    '취득, 인수',
    priority: 1,
    structureKo: 'acquisit(얻다) + ion(명사화) = 취득',
    parts: [
      {'form': 'acquisit', 'role': 'root', 'meaning_ko': '얻다, 취득하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('purchase', '구매'), ('takeover', '인수')],
    ants: [('loss', '상실')],
    ex: 'The acquisition of new skills helped her change careers.',
    exampleKo: '새 기술의 취득이 그녀의 직업 전환에 도움이 되었다.',
  ),
  _g(
    'apprehension',
    '불안, 이해',
    priority: 1,
    structureKo: 'apprehend(붙잡다·이해하다) + sion(명사화) = 불안·이해',
    parts: [
      {'form': 'apprehend', 'role': 'root', 'meaning_ko': '붙잡다, 이해하다'},
      {'form': 'sion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('anxiety', '불안'), ('understanding', '이해')],
    ants: [('confidence', '자신감')],
    ex: 'She felt apprehension before speaking in front of the crowd.',
    exampleKo: '그녀는 군중 앞에서 말하기 전에 불안을 느꼈다.',
  ),
  _g(
    'comprehension',
    '이해',
    priority: 1,
    structureKo: 'comprehend(이해하다) + sion(명사화) = 이해',
    parts: [
      {'form': 'comprehend', 'role': 'root', 'meaning_ko': '이해하다'},
      {'form': 'sion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('understanding', '이해'), ('grasp', '파악')],
    ants: [('confusion', '혼란')],
    ex: 'Reading aloud improved his comprehension of the story.',
    exampleKo: '소리 내어 읽기가 이야기에 대한 그의 이해를 높였다.',
  ),
  _g(
    'discretion',
    '신중함, 재량',
    priority: 1,
    structureKo: 'discret(신중한) + ion(명사화) = 신중함',
    parts: [
      {'form': 'discret', 'role': 'root', 'meaning_ko': '신중한'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('caution', '신중'), ('judgment', '판단')],
    ants: [('recklessness', '무모함')],
    ex: 'Use discretion when sharing personal information online.',
    exampleKo: '온라인에서 개인 정보를 공유할 때는 신중함을 발휘해라.',
  ),
  _g(
    'prosecution',
    '기소, 수행',
    priority: 1,
    structureKo: 'prosecut(기소하다) + ion(명사화) = 기소',
    parts: [
      {'form': 'prosecut', 'role': 'root', 'meaning_ko': '기소하다, 수행하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('lawsuit', '소송'), ('trial', '재판')],
    ants: [('defense', '방어')],
    ex: 'The prosecution presented evidence from the security camera.',
    exampleKo: '검찰이 보안 카메라의 증거를 제시했다.',
  ),
  _g(
    'supervision',
    '감독',
    priority: 1,
    structureKo: 'supervis(감독하다) + ion(명사화) = 감독',
    parts: [
      {'form': 'supervis', 'role': 'root', 'meaning_ko': '감독하다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '명사화'},
    ],
    syns: [('oversight', '감시'), ('management', '관리')],
    ants: [('neglect', '방치')],
    ex: 'Children need adult supervision near the swimming pool.',
    exampleKo: '수영장 근처에서는 어린이에게 어른의 감독이 필요하다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'action': _ClozeCfg(
    blank: 'action',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'action'},
  ),
  'education': _ClozeCfg(
    blank: 'education',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'education'},
  ),
  'question': _ClozeCfg(
    blank: 'question',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'question'},
  ),
  'reaction': _ClozeCfg(
    blank: 'reaction',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'reaction'},
  ),
  'collection': _ClozeCfg(
    blank: 'collection',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'collection'},
  ),
  'infection': _ClozeCfg(
    blank: 'infection',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'infection'},
  ),
  'permission': _ClozeCfg(
    blank: 'permission',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'permission'},
  ),
  'discussion': _ClozeCfg(
    blank: 'discussion',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'discussion'},
  ),
  'pollution': _ClozeCfg(
    blank: 'pollution',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pollution'},
  ),
  'invention': _ClozeCfg(
    blank: 'invention',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'invention'},
  ),
  'attention': _ClozeCfg(
    blank: 'attention',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'attention'},
  ),
  'formation': _ClozeCfg(
    blank: 'formation',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'formation'},
  ),
  'acquisition': _ClozeCfg(
    blank: 'acquisition',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'acquisition'},
  ),
  'apprehension': _ClozeCfg(
    blank: 'apprehension',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'apprehension'},
  ),
  'comprehension': _ClozeCfg(
    blank: 'comprehension',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'comprehension'},
  ),
  'discretion': _ClozeCfg(
    blank: 'discretion',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'discretion'},
  ),
  'prosecution': _ClozeCfg(
    blank: 'prosecution',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'prosecution'},
  ),
  'supervision': _ClozeCfg(
    blank: 'supervision',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'supervision'},
  ),
};