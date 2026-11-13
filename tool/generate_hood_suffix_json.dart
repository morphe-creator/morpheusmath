// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -hood 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -hood 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-hood',
      'meaning_ko': '시기·상태·집단 명사',
      'note_ko':
          "-hood는 명사(또는 형용사) 뒤에 붙어 '그 시기·상태·집단'을 나타내는 명사를 만듭니다. "
          'child→childhood(어린 시절), neighbor→neighborhood(동네), false→falsehood(거짓)처럼 '
          '사람의 시기·신분·공동체를 구체적인 명사로 바꿀 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_hood',
        'grade': 'middle',
        'name_ko': '-hood 접미어',
        'name_en': 'Suffix -hood',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_hood_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -hood suffix groups to $path');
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
    'childhood',
    '어린 시절',
    priority: 3,
    structureKo: 'child(어린이) + hood(시기) = 어린 시절',
    parts: [
      {'form': 'child', 'role': 'root', 'meaning_ko': '어린이'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('youth', '어린 시절'), ('infancy', '유아기')],
    ants: [('adulthood', '성인기')],
    ex: 'She kept a box of drawings from her childhood.',
    exampleKo: '그녀는 어린 시절 그림을 상자에 보관했다.',
  ),
  _g(
    'neighborhood',
    '동네, 이웃',
    priority: 2,
    structureKo: 'neighbor(이웃) + hood(집단) = 동네',
    parts: [
      {'form': 'neighbor', 'role': 'root', 'meaning_ko': '이웃'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '집단·지역'},
    ],
    syns: [('community', '공동체'), ('district', '지역')],
    ants: [('isolation', '고립')],
    ex: 'Families in the neighborhood organized a weekend cleanup.',
    exampleKo: '동네 가족들이 주말 대청소를 조직했다.',
  ),
  _g(
    'adulthood',
    '성인기',
    priority: 3,
    structureKo: 'adult(성인) + hood(시기) = 성인기',
    parts: [
      {'form': 'adult', 'role': 'root', 'meaning_ko': '성인'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('maturity', '성숙'), ('seniority', '장년')],
    ants: [('childhood', '어린 시절')],
    ex: 'Moving out marked the start of his adulthood.',
    exampleKo: '독립한 것이 그의 성인기의 시작을 알렸다.',
  ),
  _g(
    'motherhood',
    '어머니됨, 모성',
    priority: 3,
    structureKo: 'mother(어머니) + hood(상태) = 어머니됨',
    parts: [
      {'form': 'mother', 'role': 'root', 'meaning_ko': '어머니'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('maternity', '모성'), ('parenthood', '부모됨')],
    ants: [('childlessness', '무자녀')],
    ex: 'Motherhood changed her daily routine completely.',
    exampleKo: '어머니가 된 것이 그녀의 일상을 완전히 바꾸었다.',
  ),
  _g(
    'fatherhood',
    '아버지됨, 부성',
    priority: 3,
    structureKo: 'father(아버지) + hood(상태) = 아버지됨',
    parts: [
      {'form': 'father', 'role': 'root', 'meaning_ko': '아버지'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('paternity', '부성'), ('parenthood', '부모됨')],
    ants: [('childlessness', '무자녀')],
    ex: 'He read books about fatherhood before the baby arrived.',
    exampleKo: '아기가 오기 전에 그는 아버지됨에 관한 책을 읽었다.',
  ),
  _g(
    'brotherhood',
    '형제 관계, 형제단',
    priority: 3,
    structureKo: 'brother(형제) + hood(집단) = 형제 관계',
    parts: [
      {'form': 'brother', 'role': 'root', 'meaning_ko': '형제'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '집단·관계'},
    ],
    syns: [('fraternity', '형제애'), ('fellowship', '동지 관계')],
    ants: [('rivalry', '경쟁')],
    ex: 'The soldiers spoke of brotherhood after months on the same team.',
    exampleKo: '군인들은 같은 팀에서 몇 달을 보낸 뒤 형제 관계를 이야기했다.',
  ),
  _g(
    'sisterhood',
    '자매 관계, 자매단',
    priority: 2,
    structureKo: 'sister(자매) + hood(집단) = 자매 관계',
    parts: [
      {'form': 'sister', 'role': 'root', 'meaning_ko': '자매'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '집단·관계'},
    ],
    syns: [('sorority', '자매단'), ('bond', '유대')],
    ants: [('estrangement', '소원')],
    ex: 'The club celebrated sisterhood through shared volunteer work.',
    exampleKo: '그 동아리는 함께하는 봉사로 자매 관계를 기념했다.',
  ),
  _g(
    'parenthood',
    '부모됨',
    priority: 2,
    structureKo: 'parent(부모) + hood(상태) = 부모됨',
    parts: [
      {'form': 'parent', 'role': 'root', 'meaning_ko': '부모'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('guardianship', '양육'), ('nurturing', '양육')],
    ants: [('childlessness', '무자녀')],
    ex: 'Parenthood taught them patience they never needed before.',
    exampleKo: '부모가 된 것이 그들에게 전에는 필요 없던 인내를 가르쳐 주었다.',
  ),
  _g(
    'likelihood',
    '가능성',
    priority: 2,
    structureKo: 'likely(가능한) + hood(상태) = 가능성',
    parts: [
      {'form': 'likely', 'role': 'root', 'meaning_ko': '가능한'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '상태·정도'},
    ],
    syns: [('probability', '확률'), ('chance', '가능성')],
    ants: [('improbability', '불가능성')],
    ex: 'Dark clouds raised the likelihood of rain during the picnic.',
    exampleKo: '먹구름이 소풍 중 비 올 가능성을 높였다.',
  ),
  _g(
    'livelihood',
    '생계, 생활 수단',
    priority: 2,
    structureKo: 'live(살다) + hood(상태) = 생계',
    parts: [
      {'form': 'live', 'role': 'root', 'meaning_ko': '살다'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '상태·수단'},
    ],
    syns: [('income', '수입'), ('living', '생활')],
    ants: [('unemployment', '실업')],
    ex: 'Fishing was the main livelihood for families along the coast.',
    exampleKo: '낚시가 해안 마을 가족들의 주된 생계였다.',
  ),
  _g(
    'falsehood',
    '거짓, 허위',
    priority: 2,
    structureKo: 'false(거짓의) + hood(상태) = 거짓',
    parts: [
      {'form': 'false', 'role': 'root', 'meaning_ko': '거짓의'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('lie', '거짓말'), ('deception', '기만')],
    ants: [('truth', '진실')],
    ex: 'The reporter exposed a falsehood in the online article.',
    exampleKo: '기자는 온라인 기사 속 거짓을 폭로했다.',
  ),
  _g(
    'boyhood',
    '소년 시절',
    priority: 3,
    structureKo: 'boy(소년) + hood(시기) = 소년 시절',
    parts: [
      {'form': 'boy', 'role': 'root', 'meaning_ko': '소년'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('youth', '어린 시절'), ('childhood', '어린 시절')],
    ants: [('manhood', '장성')],
    ex: 'He learned to swim during his boyhood summers at the lake.',
    exampleKo: '그는 호수에서 보낸 소년 시절 여름에 수영을 배웠다.',
  ),
  _g(
    'girlhood',
    '소녀 시절',
    priority: 1,
    structureKo: 'girl(소녀) + hood(시기) = 소녀 시절',
    parts: [
      {'form': 'girl', 'role': 'root', 'meaning_ko': '소녀'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('youth', '어린 시절'), ('childhood', '어린 시절')],
    ants: [('womanhood', '여성성')],
    ex: 'Her diary captured everyday moments from her girlhood.',
    exampleKo: '그녀의 일기는 소녀 시절의 일상을 담고 있었다.',
  ),
  _g(
    'manhood',
    '남성성, 장성',
    priority: 1,
    structureKo: 'man(남자) + hood(상태) = 남성성',
    parts: [
      {'form': 'man', 'role': 'root', 'meaning_ko': '남자'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('maturity', '성숙'), ('adulthood', '성인기')],
    ants: [('boyhood', '소년 시절')],
    ex: 'The ceremony marked his passage into manhood.',
    exampleKo: '그 의식은 그가 장성함을 알리는 자리였다.',
  ),
  _g(
    'womanhood',
    '여성성',
    priority: 1,
    structureKo: 'woman(여자) + hood(상태) = 여성성',
    parts: [
      {'form': 'woman', 'role': 'root', 'meaning_ko': '여자'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('femininity', '여성성'), ('adulthood', '성인기')],
    ants: [('girlhood', '소녀 시절')],
    ex: 'The essay explored pride and challenges of womanhood.',
    exampleKo: '그 수필은 여성성의 자부심과 어려움을 다루었다.',
  ),
  _g(
    'priesthood',
    '성직, 사제직',
    priority: 1,
    structureKo: 'priest(사제) + hood(상태) = 성직',
    parts: [
      {'form': 'priest', 'role': 'root', 'meaning_ko': '사제'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '직분·상태'},
    ],
    syns: [('ministry', '목회'), ('clergy', '성직')],
    ants: [('laity', '평신도')],
    ex: 'He studied for years before entering the priesthood.',
    exampleKo: '그는 성직에 들어가기 전에 수년간 공부했다.',
  ),
  _g(
    'widowhood',
    '과부 생활',
    priority: 1,
    structureKo: 'widow(과부) + hood(상태) = 과부 생활',
    parts: [
      {'form': 'widow', 'role': 'root', 'meaning_ko': '과부'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('bereavement', '상실'), ('solitude', '고독')],
    ants: [('marriage', '결혼')],
    ex: 'She wrote poems about life during widowhood.',
    exampleKo: '그녀는 과부 생활 동안의 삶에 관한 시를 썼다.',
  ),
  _g(
    'orphanhood',
    '고아 신분',
    priority: 1,
    structureKo: 'orphan(고아) + hood(상태) = 고아 신분',
    parts: [
      {'form': 'orphan', 'role': 'root', 'meaning_ko': '고아'},
      {'form': 'hood', 'role': 'suffix', 'meaning_ko': '시기·상태'},
    ],
    syns: [('abandonment', '유기'), ('homelessness', '보호 없음')],
    ants: [('adoption', '입양')],
    ex: 'The novel follows a character from orphanhood to adulthood.',
    exampleKo: '그 소설은 고아 신분에서 성인기까지 한 인물을 따라간다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'childhood': _ClozeCfg(
    blank: 'childhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'childhood'},
  ),
  'neighborhood': _ClozeCfg(
    blank: 'neighborhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'neighborhood'},
  ),
  'adulthood': _ClozeCfg(
    blank: 'adulthood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'adulthood'},
  ),
  'motherhood': _ClozeCfg(
    blank: 'motherhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'motherhood'},
  ),
  'fatherhood': _ClozeCfg(
    blank: 'fatherhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fatherhood'},
  ),
  'brotherhood': _ClozeCfg(
    blank: 'brotherhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'brotherhood'},
  ),
  'sisterhood': _ClozeCfg(
    blank: 'sisterhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sisterhood'},
  ),
  'parenthood': _ClozeCfg(
    blank: 'parenthood',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'parenthood'},
  ),
  'likelihood': _ClozeCfg(
    blank: 'likelihood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'likelihood'},
  ),
  'livelihood': _ClozeCfg(
    blank: 'livelihood',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'livelihood'},
  ),
  'falsehood': _ClozeCfg(
    blank: 'falsehood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'falsehood'},
  ),
  'boyhood': _ClozeCfg(
    blank: 'boyhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'boyhood'},
  ),
  'girlhood': _ClozeCfg(
    blank: 'girlhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'girlhood'},
  ),
  'manhood': _ClozeCfg(
    blank: 'manhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'manhood'},
  ),
  'womanhood': _ClozeCfg(
    blank: 'womanhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'womanhood'},
  ),
  'priesthood': _ClozeCfg(
    blank: 'priesthood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'priesthood'},
  ),
  'widowhood': _ClozeCfg(
    blank: 'widowhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'widowhood'},
  ),
  'orphanhood': _ClozeCfg(
    blank: 'orphanhood',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'orphanhood'},
  ),
};