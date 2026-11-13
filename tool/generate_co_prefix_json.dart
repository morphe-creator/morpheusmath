// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 co- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 co- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'co-',
      'meaning_ko': '함께, 공동의',
      'note_ko':
          "co-는 'together / jointly'의 뜻으로, "
          'worker→coworker(함께 일하는 동료), author→coauthor(공동 저자), '
          'operate→cooperate(함께 일하다)처럼 둘 이상이 함께 하거나 공동으로 이루는 관계·동작을 나타냅니다. '
          'com-/con-과 달리 co-는 주로 공동 참여·공동 역할을 강조합니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_co',
        'grade': 'middle',
        'name_ko': 'co- 접두어',
        'name_en': 'Prefix co-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_co_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} co- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'cooperate',
  'coordinate',
  'coexist',
  'coproduce',
  'coedit',
};

const _nouns = {
  'coworker',
  'coauthor',
  'cofounder',
  'copilot',
  'cooperation',
  'coalition',
  'coexistence',
  'coefficient',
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
    'cooperate',
    '협력하다, 공동으로 하다',
    structureKo: 'co(함께) + operate(일하다) = 함께 일하다 = 협력하다',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께, 공동으로'},
      {'form': 'operate', 'role': 'root', 'meaning_ko': '일하다, 작동하다'},
    ],
    syns: [('work together', '함께 일하다'), ('collaborate', '협업하다'), ('team up', '팀을 이루다')],
    ants: [('compete', '경쟁하다'), ('oppose', '반대하다'), ('work alone', '혼자 하다')],
    ex: 'Team members cooperate to finish the science fair project on time.',
    exampleKo: '팀원들은 과학 박람회 과제를 제때 끝내기 위해 협력한다.',
  ),
  _g(
    'coordinate',
    '조정하다, 맞추다',
    structureKo: 'co(함께) + ordinate(순서를 맞추다) = 함께 순서를 맞추다 = 조정하다',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'ordinate', 'role': 'root', 'meaning_ko': '순서를 맞추다, 배열하다'},
    ],
    syns: [('organize', '조직하다'), ('arrange', '배치하다'), ('harmonize', '조화시키다')],
    ants: [('disrupt', '방해하다'), ('scatter', '흩뜨리다'), ('confuse', '혼란스럽게 하다')],
    ex: 'The teacher will coordinate the schedule for field trips.',
    exampleKo: '선생님은 현장 학습 일정을 조정할 것이다.',
  ),
  _g(
    'coexist',
    '공존하다',
    structureKo: 'co(함께) + exist(존재하다) = 함께 존재하다 = 공존하다',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'exist', 'role': 'root', 'meaning_ko': '존재하다'},
    ],
    syns: [('live together', '함께 살다'), ('share space', '공간을 나누다'), ('tolerate', '공존하다')],
    ants: [('conflict', '충돌하다'), ('exclude', '배제하다'), ('drive out', '몰아내다')],
    ex: 'Wild birds and squirrels coexist peacefully in the city park.',
    exampleKo: '야생 새와 다람쥐는 도시 공원에서 평화롭게 공존한다.',
  ),
  _g(
    'coproduce',
    '공동 제작하다',
    structureKo: 'co(함께) + produce(만들다) = 함께 만들다 = 공동 제작하다',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께, 공동으로'},
      {'form': 'produce', 'role': 'root', 'meaning_ko': '만들다, 제작하다'},
    ],
    syns: [('make together', '함께 만들다'), ('jointly create', '공동 창작하다'), ('collaborate on', '협력해 만들다')],
    ants: [('produce alone', '혼자 제작하다'), ('cancel', '취소하다')],
    ex: 'Two classes will coproduce a short film for the assembly.',
    exampleKo: '두 학급이 조회를 위해 짧은 영화를 공동 제작할 것이다.',
  ),
  _g(
    'coedit',
    '공동 편집하다',
    structureKo: 'co(함께) + edit(편집하다) = 함께 편집하다 = 공동 편집하다',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께, 공동으로'},
      {'form': 'edit', 'role': 'root', 'meaning_ko': '편집하다'},
    ],
    syns: [('edit together', '함께 편집하다'), ('jointly revise', '공동 수정하다')],
    ants: [('edit alone', '혼자 편집하다'), ('reject', '거부하다')],
    ex: 'The editors coedit the school newspaper each week.',
    exampleKo: '편집자들은 매주 학교 신문을 공동 편집한다.',
  ),
  _g(
    'coworker',
    '동료',
    structureKo: 'co(함께) + worker(일하는 사람) = 함께 일하는 사람 = 동료',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'worker', 'role': 'root', 'meaning_ko': '일하는 사람'},
    ],
    syns: [('colleague', '동료'), ('teammate', '팀 동료'), ('partner', '파트너')],
    ants: [('rival', '경쟁자'), ('stranger', '낯선 사람'), ('boss', '상사')],
    ex: 'My coworker helped me organize the supply closet.',
    exampleKo: '내 동료가 비품 창고 정리를 도와주었다.',
  ),
  _g(
    'coauthor',
    '공동 저자',
    structureKo: 'co(함께) + author(저자) = 함께 쓴 사람 = 공동 저자',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께, 공동으로'},
      {'form': 'author', 'role': 'root', 'meaning_ko': '저자, 작가'},
    ],
    syns: [('joint writer', '공동 집필자'), ('collaborator', '협력 저자')],
    ants: [('sole author', '단독 저자'), ('reader', '독자')],
    ex: 'She is the coauthor of a guide to local history.',
    exampleKo: '그녀는 지역 역사 안내서의 공동 저자이다.',
  ),
  _g(
    'cofounder',
    '공동 창업자',
    structureKo: 'co(함께) + founder(창업자) = 함께 세운 사람 = 공동 창업자',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께, 공동으로'},
      {'form': 'founder', 'role': 'root', 'meaning_ko': '창업자, 설립자'},
    ],
    syns: [('partner', '공동 창립자'), ('co-creator', '공동 설립자')],
    ants: [('employee', '직원'), ('investor only', '투자자만')],
    ex: 'The cofounder spoke about the company\'s early days.',
    exampleKo: '공동 창업자가 회사 초창기 이야기를 했다.',
  ),
  _g(
    'copilot',
    '부조종사',
    structureKo: 'co(함께) + pilot(조종사) = 함께 조종하는 사람 = 부조종사',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'pilot', 'role': 'root', 'meaning_ko': '조종사'},
    ],
    syns: [('assistant pilot', '보조 조종사'), ('second pilot', '제2 조종사')],
    ants: [('passenger', '승객'), ('solo pilot', '단독 조종사')],
    ex: 'The copilot checked the instruments before takeoff.',
    exampleKo: '부조종사는 이륙 전에 계기를 점검했다.',
  ),
  _g(
    'cooperation',
    '협력, 협동',
    structureKo: 'co(함께) + oper(일하다) + ation = 함께 일함 = 협력',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'oper', 'role': 'root', 'meaning_ko': '일하다'},
      {'form': 'ation', 'role': 'suffix', 'meaning_ko': '~하는 것, 행위'},
    ],
    syns: [('teamwork', '팀워크'), ('collaboration', '협업'), ('help', '도움')],
    ants: [('competition', '경쟁'), ('conflict', '갈등'), ('selfishness', '이기심')],
    ex: 'Success depends on cooperation between students and teachers.',
    exampleKo: '성공은 학생과 교사 사이의 협력에 달려 있다.',
  ),
  _g(
    'coalition',
    '연합, 연립',
    structureKo: 'co(함께) + al(하다) + ition = 함께 맺음 = 연합',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'al', 'role': 'root', 'meaning_ko': '맺다, 하다'},
      {'form': 'ition', 'role': 'suffix', 'meaning_ko': '~한 것, 집단'},
    ],
    syns: [('alliance', '동맹'), ('union', '연합'), ('partnership', '파트너십')],
    ants: [('division', '분열'), ('rivalry', '대립'), ('isolation', '고립')],
    ex: 'A coalition of clubs planned the charity walk.',
    exampleKo: '동아리 연합이 자선 걷기 행사를 계획했다.',
  ),
  _g(
    'coexistence',
    '공존',
    structureKo: 'co(함께) + exist(존재) + ence = 함께 존재함 = 공존',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'exist', 'role': 'root', 'meaning_ko': '존재하다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '~하는 상태'},
    ],
    syns: [('living together', '함께 살기'), ('harmony', '조화'), ('tolerance', '관용')],
    ants: [('conflict', '갈등'), ('war', '전쟁'), ('separation', '분리')],
    ex: 'The documentary explained peaceful coexistence between cultures.',
    exampleKo: '그 다큐멘터리는 문화 간 평화로운 공존을 설명했다.',
  ),
  _g(
    'coefficient',
    '계수',
    structureKo: 'co(함께) + effic(효과, 작용) + ient = 함께 작용하는 수 = 계수',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'effic', 'role': 'root', 'meaning_ko': '효과, 작용'},
      {'form': 'ient', 'role': 'suffix', 'meaning_ko': '~하는 것'},
    ],
    syns: [('factor', '인수'), ('multiplier', '곱하는 수'), ('constant', '상수')],
    ants: [('variable alone', '변수만')],
    ex: 'In algebra, the coefficient is the number before the variable.',
    exampleKo: '대수에서 계수는 변수 앞에 오는 숫자이다.',
  ),
  _g(
    'cooperative',
    '협력적인, 협동의',
    structureKo: 'co(함께) + oper(일하다) + ative = 함께 일하는 = 협력적인',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'oper', 'role': 'root', 'meaning_ko': '일하다'},
      {'form': 'ative', 'role': 'suffix', 'meaning_ko': '~하는, ~적인'},
    ],
    syns: [('helpful', '도움이 되는'), ('team-minded', '팀 정신의'), ('willing', '기꺼이 하는')],
    ants: [('uncooperative', '비협조적인'), ('selfish', '이기적인'), ('stubborn', '고집 센')],
    ex: 'Our class showed cooperative behavior during the group quiz.',
    exampleKo: '우리 반은 모둠 퀴즈 중에 협력적인 태도를 보였다.',
  ),
  _g(
    'cohesive',
    '결속력 있는, 응집된',
    structureKo: 'co(함께) + hes(붙다) + ive = 함께 붙는 = 결속력 있는',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'hes', 'role': 'root', 'meaning_ko': '붙다, 응집하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('unified', '통합된'), ('close-knit', '끈끈한'), ('connected', '연결된')],
    ants: [('divided', '분열된'), ('scattered', '흩어진'), ('loose', '느슨한')],
    ex: 'A cohesive team shares goals and supports one another.',
    exampleKo: '결속력 있는 팀은 목표를 공유하고 서로를 돕는다.',
  ),
  _g(
    'coeducational',
    '남녀 공학의',
    structureKo: 'co(함께) + educational(교육의) = 함께 교육받는 = 남녀 공학의',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'educational', 'role': 'root', 'meaning_ko': '교육의'},
    ],
    syns: [('mixed-gender', '남녀 혼성의'), ('coed', '공학의')],
    ants: [('single-sex', '단성별의'), ('segregated', '분리된')],
    ex: 'They attend a coeducational middle school near the river.',
    exampleKo: '그들은 강가 근처의 남녀 공학 중학교에 다닌다.',
  ),
  _g(
    'coordinated',
    '조정된, 잘 맞춰진',
    structureKo: 'co(함께) + ordin(순서) + ated = 함께 맞춘 = 조정된',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'ordin', 'role': 'root', 'meaning_ko': '순서, 배열'},
      {'form': 'ated', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('organized', '정돈된'), ('matched', '맞춰진'), ('harmonized', '조화된')],
    ants: [('messy', '어수선한'), ('clashing', '어울리지 않는'), ('random', '무작위의')],
    ex: 'The dancers wore coordinated costumes in blue and white.',
    exampleKo: '무용수들은 파란색과 흰색으로 맞춘 의상을 입었다.',
  ),
  _g(
    'coexisting',
    '공존하는',
    structureKo: 'co(함께) + exist(존재) + ing = 함께 존재하는 = 공존하는',
    parts: [
      {'form': 'co', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'exist', 'role': 'root', 'meaning_ko': '존재하다'},
      {'form': 'ing', 'role': 'suffix', 'meaning_ko': '~하는'},
    ],
    syns: [('living together', '함께 사는'), ('side by side', '나란히 있는'), ('shared', '공유하는')],
    ants: [('competing', '경쟁하는'), ('separate', '분리된'), ('hostile', '적대적인')],
    ex: 'The exhibit shows coexisting traditions in the same neighborhood.',
    exampleKo: '그 전시는 같은 동네에서 공존하는 전통들을 보여 준다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'cooperate': _ClozeCfg(
    blank: 'cooperate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'cooperates', 'past': 'cooperated'},
  ),
  'coordinate': _ClozeCfg(
    blank: 'coordinate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'coordinates', 'past': 'coordinated'},
  ),
  'coexist': _ClozeCfg(
    blank: 'coexist',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'coexists', 'past': 'coexisted'},
  ),
  'coproduce': _ClozeCfg(
    blank: 'coproduce',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'coproduces', 'past': 'coproduced'},
  ),
  'coedit': _ClozeCfg(
    blank: 'coedit',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'coedits', 'past': 'coedited'},
  ),
  'coworker': _ClozeCfg(
    blank: 'coworker',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'coworker'},
  ),
  'coauthor': _ClozeCfg(
    blank: 'coauthor',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'coauthor'},
  ),
  'cofounder': _ClozeCfg(
    blank: 'cofounder',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'cofounder'},
  ),
  'copilot': _ClozeCfg(
    blank: 'copilot',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'copilot'},
  ),
  'cooperation': _ClozeCfg(
    blank: 'cooperation',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'cooperation'},
  ),
  'coalition': _ClozeCfg(
    blank: 'coalition',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'coalition'},
  ),
  'coexistence': _ClozeCfg(
    blank: 'coexistence',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'coexistence'},
  ),
  'coefficient': _ClozeCfg(
    blank: 'coefficient',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'coefficient'},
  ),
  'cooperative': _ClozeCfg(
    blank: 'cooperative',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'cooperative'},
  ),
  'cohesive': _ClozeCfg(
    blank: 'cohesive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'cohesive'},
  ),
  'coeducational': _ClozeCfg(
    blank: 'coeducational',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'coeducational'},
  ),
  'coordinated': _ClozeCfg(
    blank: 'coordinated',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'coordinated'},
  ),
  'coexisting': _ClozeCfg(
    blank: 'coexisting',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'coexisting'},
  ),
};