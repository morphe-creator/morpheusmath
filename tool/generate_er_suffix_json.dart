// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -er / -or 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -er / -or 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-er / -or',
      'meaning_ko': '~하는 사람·것',
      'note_ko':
          "-er / -or는 동사·명사 어근 뒤에 붙어 '~하는 사람' 또는 '~하는 도구·것'을 만듭니다. "
          'teach→teacher(가르치는 사람), act→actor(연기하는 사람), visit→visitor(방문하는 사람)처럼 '
          '행위자를 나타낼 때 자주 씁니다. 같은 뜻이라도 어근에 따라 -er와 -or 철자가 달라질 수 있습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_er',
        'grade': 'middle',
        'name_ko': '-er / -or 접미어',
        'name_en': 'Suffix -er / -or',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_er_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -er / -or suffix groups to $path');
}

String _posFor(String en) => 'noun';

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
    'teacher',
    '선생님, 교사',
    priority: 3,
    structureKo: 'teach(가르치다) + -er = 가르치는 사람',
    parts: [
      {'form': 'teach', 'role': 'root', 'meaning_ko': '가르치다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('instructor', '강사'), ('educator', '교육자')],
    ants: [('student', '학생')],
    ex: 'Our English teacher gave us a short quiz today.',
    exampleKo: '우리 영어 선생님이 오늘 짧은 퀴즈를 냈다.',
  ),
  _g(
    'player',
    '선수, 운동선수',
    priority: 3,
    structureKo: 'play(경기하다) + -er = 경기하는 사람',
    parts: [
      {'form': 'play', 'role': 'root', 'meaning_ko': '경기하다, 놀다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('athlete', '운동선수'), ('teammate', '팀원')],
    ants: [('spectator', '관중'), ('coach', '코치')],
    ex: 'The best player on our basketball team scored twenty points.',
    exampleKo: '우리 농구팀 최고의 선수가 20점을 득점했다.',
  ),
  _g(
    'writer',
    '작가, 저자',
    priority: 3,
    structureKo: 'write(쓰다) + -er = 글을 쓰는 사람',
    parts: [
      {'form': 'write', 'role': 'root', 'meaning_ko': '쓰다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('author', '작가'), ('novelist', '소설가')],
    ants: [('reader', '독자')],
    ex: 'The writer spent two years finishing her first novel.',
    exampleKo: '그 작가는 첫 소설을 끝내는 데 2년을 보냈다.',
  ),
  _g(
    'runner',
    '주자, 달리기 선수',
    priority: 3,
    structureKo: 'run(달리다) + -er = 달리는 사람',
    parts: [
      {'form': 'run', 'role': 'root', 'meaning_ko': '달리다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('sprinter', '단거리 주자'), ('jogger', '조깅하는 사람')],
    ants: [('walker', '걷는 사람')],
    ex: 'The fastest runner crossed the finish line first.',
    exampleKo: '가장 빠른 주자가 먼저 결승선을 통과했다.',
  ),
  _g(
    'visitor',
    '방문객, 방문자',
    priority: 3,
    structureKo: 'visit(방문하다) + -or = 방문하는 사람',
    parts: [
      {'form': 'visit', 'role': 'root', 'meaning_ko': '방문하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('guest', '손님'), ('tourist', '관광객')],
    ants: [('host', '주인'), ('resident', '거주자')],
    ex: 'Each visitor must sign in at the front desk.',
    exampleKo: '모든 방문객은 안내 데스크에 서명해야 한다.',
  ),
  _g(
    'singer',
    '가수',
    priority: 3,
    structureKo: 'sing(노래하다) + -er = 노래하는 사람',
    parts: [
      {'form': 'sing', 'role': 'root', 'meaning_ko': '노래하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('vocalist', '보컬'), ('performer', '공연자')],
    ants: [('listener', '청취자')],
    ex: 'The singer practiced the song before the school concert.',
    exampleKo: '그 가수는 학교 콘서트 전에 노래를 연습했다.',
  ),
  _g(
    'painter',
    '화가, 도장공',
    priority: 2,
    structureKo: 'paint(그리다·칠하다) + -er = 그리거나 칠하는 사람',
    parts: [
      {'form': 'paint', 'role': 'root', 'meaning_ko': '그리다, 칠하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('artist', '화가'), ('decorator', '도장공')],
    ants: [('viewer', '감상자')],
    ex: 'The painter used bright colors in the school mural.',
    exampleKo: '그 화가는 학교 벽화에 밝은 색을 사용했다.',
  ),
  _g(
    'speaker',
    '연설자, 발표자',
    priority: 2,
    structureKo: 'speak(말하다) + -er = 말하는 사람',
    parts: [
      {'form': 'speak', 'role': 'root', 'meaning_ko': '말하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('orator', '연설가'), ('presenter', '발표자')],
    ants: [('listener', '청중')],
    ex: 'The guest speaker talked about careers in science.',
    exampleKo: '초청 연설자는 과학 분야 진로에 대해 이야기했다.',
  ),
  _g(
    'trainer',
    '트레이너, 훈련사',
    priority: 2,
    structureKo: 'train(훈련하다) + -er = 훈련시키는 사람',
    parts: [
      {'form': 'train', 'role': 'root', 'meaning_ko': '훈련하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('coach', '코치'), ('instructor', '지도자')],
    ants: [('trainee', '수련생')],
    ex: 'The trainer helped athletes stretch before practice.',
    exampleKo: '트레이너는 연습 전에 선수들의 스트레칭을 도왔다.',
  ),
  _g(
    'actor',
    '배우, 행위자',
    priority: 2,
    structureKo: 'act(연기하다) + -or = 연기하는 사람',
    parts: [
      {'form': 'act', 'role': 'root', 'meaning_ko': '연기하다, 행동하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('performer', '연기자'), ('thespian', '연기자')],
    ants: [('audience', '관객')],
    ex: 'The lead actor remembered every line in the play.',
    exampleKo: '주연 배우는 연극의 모든 대사를 외웠다.',
  ),
  _g(
    'inventor',
    '발명가',
    priority: 2,
    structureKo: 'invent(발명하다) + -or = 발명하는 사람',
    parts: [
      {'form': 'invent', 'role': 'root', 'meaning_ko': '발명하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('creator', '창작자'), ('designer', '설계자')],
    ants: [('copier', '모방자')],
    ex: 'The inventor built a small robot for the science fair.',
    exampleKo: '그 발명가는 과학 박람회를 위해 작은 로봇을 만들었다.',
  ),
  _g(
    'reporter',
    '기자, 보도자',
    priority: 2,
    structureKo: 'report(보도하다) + -er = 보도하는 사람',
    parts: [
      {'form': 'report', 'role': 'root', 'meaning_ko': '보도하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('journalist', '기자'), ('correspondent', '특파원')],
    ants: [('source', '정보 제공자')],
    ex: 'The reporter interviewed students about the recycling program.',
    exampleKo: '그 기자는 재활용 프로그램에 대해 학생들을 인터뷰했다.',
  ),
  _g(
    'operator',
    '조작자, 운영자',
    priority: 1,
    structureKo: 'operate(조작하다) + -or = 조작하는 사람',
    parts: [
      {'form': 'operate', 'role': 'root', 'meaning_ko': '조작하다, 운영하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('controller', '조작자'), ('handler', '담당자')],
    ants: [('observer', '관찰자')],
    ex: 'The machine operator fixed the error before lunch.',
    exampleKo: '기계 조작자는 점심 전에 오류를 고쳤다.',
  ),
  _g(
    'spectator',
    '관중, 구경꾼',
    priority: 1,
    structureKo: 'spectate(구경하다) + -or = 구경하는 사람',
    parts: [
      {'form': 'spectate', 'role': 'root', 'meaning_ko': '구경하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('onlooker', '구경꾼'), ('bystander', '방관자')],
    ants: [('player', '선수'), ('performer', '공연자')],
    ex: 'Thousands of spectators filled the stadium for the final game.',
    exampleKo: '수천 명의 관중이 결승전을 보기 위해 경기장을 가득 채웠다.',
  ),
  _g(
    'contractor',
    '도급업자, 계약업체',
    priority: 1,
    structureKo: 'contract(계약하다) + -or = 계약을 맺은 업체',
    parts: [
      {'form': 'contract', 'role': 'root', 'meaning_ko': '계약하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람·업체'},
    ],
    syns: [('builder', '건설업자'), ('supplier', '납품업체')],
    ants: [('client', '발주자')],
    ex: 'The contractor repaired the school roof during vacation.',
    exampleKo: '도급업체는 방학 동안 학교 지붕을 수리했다.',
  ),
  _g(
    'employer',
    '고용주, 사업주',
    priority: 1,
    structureKo: 'employ(고용하다) + -er = 고용하는 사람',
    parts: [
      {'form': 'employ', 'role': 'root', 'meaning_ko': '고용하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('boss', '상사'), ('executive', '경영자')],
    ants: [('employee', '직원')],
    ex: 'The employer offered part-time jobs to senior students.',
    exampleKo: '그 고용주는 고학년 학생들에게 아르바이트 자리를 제공했다.',
  ),
  _g(
    'performer',
    '연주자, 공연자',
    priority: 1,
    structureKo: 'perform(공연하다) + -er = 공연하는 사람',
    parts: [
      {'form': 'perform', 'role': 'root', 'meaning_ko': '공연하다'},
      {'form': '-er', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('entertainer', '연예인'), ('musician', '연주자')],
    ants: [('spectator', '관객')],
    ex: 'Each performer bowed after the talent show.',
    exampleKo: '각 공연자는 재능 쇼가 끝난 뒤 인사를 했다.',
  ),
  _g(
    'distributor',
    '유통업체, 배급업자',
    priority: 1,
    structureKo: 'distribute(배급하다) + -or = 배급하는 업체',
    parts: [
      {'form': 'distribute', 'role': 'root', 'meaning_ko': '배급하다'},
      {'form': '-or', 'role': 'suffix', 'meaning_ko': '~하는 사람·업체'},
    ],
    syns: [('supplier', '공급업체'), ('dealer', '판매업자')],
    ants: [('manufacturer', '제조업체')],
    ex: 'The distributor delivered textbooks to our school.',
    exampleKo: '유통업체가 우리 학교에 교과서를 배송했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'teacher': _ClozeCfg(
    blank: 'teacher',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'teacher'},
  ),
  'player': _ClozeCfg(
    blank: 'player',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'player'},
  ),
  'writer': _ClozeCfg(
    blank: 'writer',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'writer'},
  ),
  'runner': _ClozeCfg(
    blank: 'runner',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'runner'},
  ),
  'visitor': _ClozeCfg(
    blank: 'visitor',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'visitor'},
  ),
  'singer': _ClozeCfg(
    blank: 'singer',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'singer'},
  ),
  'painter': _ClozeCfg(
    blank: 'painter',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'painter'},
  ),
  'speaker': _ClozeCfg(
    blank: 'speaker',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'speaker'},
  ),
  'trainer': _ClozeCfg(
    blank: 'trainer',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'trainer'},
  ),
  'actor': _ClozeCfg(
    blank: 'actor',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'actor'},
  ),
  'inventor': _ClozeCfg(
    blank: 'inventor',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inventor'},
  ),
  'reporter': _ClozeCfg(
    blank: 'reporter',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'reporter'},
  ),
  'operator': _ClozeCfg(
    blank: 'operator',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'operator'},
  ),
  'spectator': _ClozeCfg(
    blank: 'spectators',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'spectators'},
  ),
  'contractor': _ClozeCfg(
    blank: 'contractor',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'contractor'},
  ),
  'employer': _ClozeCfg(
    blank: 'employer',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'employer'},
  ),
  'performer': _ClozeCfg(
    blank: 'performer',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'performer'},
  ),
  'distributor': _ClozeCfg(
    blank: 'distributor',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'distributor'},
  ),
};