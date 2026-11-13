// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ness 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ness 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ness',
      'meaning_ko': '상태·성질 명사',
      'note_ko':
          "-ness는 형용사 뒤에 붙어 '그 성질·상태'를 나타내는 명사를 만듭니다. "
          'happy→happiness(행복), kind→kindness(친절), dark→darkness(어둠)처럼 '
          '감정·성질·상태를 구체적인 명사로 바꿀 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ness',
        'grade': 'middle',
        'name_ko': '-ness 접미어',
        'name_en': 'Suffix -ness',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ness_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ness suffix groups to $path');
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
    'happiness',
    '행복',
    priority: 3,
    structureKo: 'happy(행복한) + ness(상태) = 행복',
    parts: [
      {'form': 'happy', 'role': 'root', 'meaning_ko': '행복한'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('joy', '기쁨'), ('delight', '즐거움')],
    ants: [('sadness', '슬픔')],
    ex: 'Sharing food brought happiness to the whole neighborhood.',
    exampleKo: '음식을 나누는 것이 온 동네에 행복을 가져다주었다.',
  ),
  _g(
    'kindness',
    '친절',
    priority: 3,
    structureKo: 'kind(친절한) + ness(상태) = 친절',
    parts: [
      {'form': 'kind', 'role': 'root', 'meaning_ko': '친절한'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('gentleness', '온유'), ('goodwill', '선의')],
    ants: [('cruelty', '잔인함')],
    ex: 'A stranger showed kindness by returning the lost wallet.',
    exampleKo: '낯선 사람이 잃어버린 지갑을 돌려주며 친절을 베풀었다.',
  ),
  _g(
    'darkness',
    '어둠',
    priority: 3,
    structureKo: 'dark(어두운) + ness(상태) = 어둠',
    parts: [
      {'form': 'dark', 'role': 'root', 'meaning_ko': '어두운'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('night', '밤'), ('gloom', '어스름')],
    ants: [('light', '빛')],
    ex: 'The hikers waited in darkness until the moon appeared.',
    exampleKo: '등산객들은 달이 뜰 때까지 어둠 속에서 기다렸다.',
  ),
  _g(
    'illness',
    '질병',
    priority: 3,
    structureKo: 'ill(아픈) + ness(상태) = 질병',
    parts: [
      {'form': 'ill', 'role': 'root', 'meaning_ko': '아픈'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('sickness', '병'), ('disease', '질환')],
    ants: [('health', '건강')],
    ex: 'Her illness kept her home from school for three days.',
    exampleKo: '그녀의 질병 때문에 사흘 동안 학교에 가지 못했다.',
  ),
  _g(
    'sadness',
    '슬픔',
    priority: 3,
    structureKo: 'sad(슬픈) + ness(상태) = 슬픔',
    parts: [
      {'form': 'sad', 'role': 'root', 'meaning_ko': '슬픈'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('sorrow', '비애'), ('grief', '슬픔')],
    ants: [('happiness', '행복')],
    ex: 'There was sadness in the room when the team lost the final game.',
    exampleKo: '팀이 결승전에서 졌을 때 방 안에 슬픔이 감돌았다.',
  ),
  _g(
    'weakness',
    '약점, 허약',
    priority: 3,
    structureKo: 'weak(약한) + ness(상태) = 약점·허약',
    parts: [
      {'form': 'weak', 'role': 'root', 'meaning_ko': '약한'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('frailty', '허약'), ('flaw', '약점')],
    ants: [('strength', '강함')],
    ex: 'Admitting a weakness helped him train more effectively.',
    exampleKo: '약점을 인정하는 것이 그가 더 효과적으로 훈련하는 데 도움이 되었다.',
  ),
  _g(
    'willingness',
    '기꺼이 함, 의지',
    priority: 2,
    structureKo: 'willing(기꺼이 하는) + ness(상태) = 기꺼이 함',
    parts: [
      {'form': 'willing', 'role': 'root', 'meaning_ko': '기꺼이 하는'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('readiness', '준비됨'), ('eagerness', '열망')],
    ants: [('reluctance', '꺼림')],
    ex: 'Her willingness to help made the project finish early.',
    exampleKo: '그녀의 기꺼이 돕는 마음이 프로젝트를 일찍 끝내게 했다.',
  ),
  _g(
    'loneliness',
    '외로움',
    priority: 2,
    structureKo: 'loneli(외로운) + ness(상태) = 외로움',
    parts: [
      {'form': 'loneli', 'role': 'root', 'meaning_ko': '외로운'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('isolation', '고립'), ('solitude', '고독')],
    ants: [('companionship', '동행')],
    ex: 'Moving to a new city brought feelings of loneliness at first.',
    exampleKo: '새 도시로 이사한 뒤 처음에는 외로움이 느껴졌다.',
  ),
  _g(
    'brightness',
    '밝기',
    priority: 2,
    structureKo: 'bright(밝은) + ness(상태) = 밝기',
    parts: [
      {'form': 'bright', 'role': 'root', 'meaning_ko': '밝은'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('brilliance', '광채'), ('lightness', '밝음')],
    ants: [('dimness', '어두움')],
    ex: 'The brightness of the screen hurt his eyes after midnight.',
    exampleKo: '자정이 지난 뒤 화면의 밝기가 그의 눈을 아프게 했다.',
  ),
  _g(
    'fairness',
    '공정함',
    priority: 2,
    structureKo: 'fair(공정한) + ness(상태) = 공정함',
    parts: [
      {'form': 'fair', 'role': 'root', 'meaning_ko': '공정한'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('justice', '정의'), ('impartiality', '공평')],
    ants: [('unfairness', '불공정')],
    ex: 'Students asked for fairness in how exam grades were given.',
    exampleKo: '학생들은 시험 성적 부여 방식의 공정함을 요구했다.',
  ),
  _g(
    'nervousness',
    '불안함, 긴장',
    priority: 2,
    structureKo: 'nervous(긴장한) + ness(상태) = 불안함',
    parts: [
      {'form': 'nervous', 'role': 'root', 'meaning_ko': '긴장한'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('anxiety', '불안'), ('tension', '긴장')],
    ants: [('calmness', '평온')],
    ex: 'Deep breaths reduced her nervousness before the piano recital.',
    exampleKo: '깊게 숨 쉬기가 피아노 연주회 전 그녀의 불안함을 줄였다.',
  ),
  _g(
    'roughness',
    '거칠기',
    priority: 2,
    structureKo: 'rough(거친) + ness(상태) = 거칠기',
    parts: [
      {'form': 'rough', 'role': 'root', 'meaning_ko': '거친'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('coarseness', '거침'), ('harshness', '거칠음')],
    ants: [('smoothness', '매끄러움')],
    ex: 'The roughness of the old rope cut into his hands.',
    exampleKo: '낡은 밧줄의 거칠기가 그의 손에 박였다.',
  ),
  _g(
    'consciousness',
    '의식',
    priority: 1,
    structureKo: 'conscious(의식 있는) + ness(상태) = 의식',
    parts: [
      {'form': 'conscious', 'role': 'root', 'meaning_ko': '의식 있는'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('awareness', '인식'), ('mind', '정신')],
    ants: [('unconsciousness', '무의식')],
    ex: 'He slowly regained consciousness after hitting his head.',
    exampleKo: '그는 머리를 부딪힌 뒤 천천히 의식을 되찾았다.',
  ),
  _g(
    'righteousness',
    '정의로움',
    priority: 1,
    structureKo: 'righteous(정의로운) + ness(상태) = 정의로움',
    parts: [
      {'form': 'righteous', 'role': 'root', 'meaning_ko': '정의로운'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('integrity', '성실'), ('virtue', '덕')],
    ants: [('wickedness', '사악함')],
    ex: 'The story praised the righteousness of the quiet hero.',
    exampleKo: '그 이야기는 조용한 영웅의 정의로움을 칭찬했다.',
  ),
  _g(
    'tediousness',
    '지루함',
    priority: 1,
    structureKo: 'tedious(지루한) + ness(상태) = 지루함',
    parts: [
      {'form': 'tedious', 'role': 'root', 'meaning_ko': '지루한'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('boredom', '지루함'), ('monotony', '단조로움')],
    ants: [('excitement', '흥분')],
    ex: 'The tediousness of copying data made the interns yawn.',
    exampleKo: '데이터를 베껴 쓰는 지루함 때문에 인턴들이 하품을 했다.',
  ),
  _g(
    'aggressiveness',
    '공격성',
    priority: 1,
    structureKo: 'aggressive(공격적인) + ness(상태) = 공격성',
    parts: [
      {'form': 'aggressive', 'role': 'root', 'meaning_ko': '공격적인'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('hostility', '적대감'), ('boldness', '대담함')],
    ants: [('passiveness', '수동성')],
    ex: 'The coach warned against aggressiveness that broke the rules.',
    exampleKo: '코치는 규칙을 어기는 공격성에 대해 경고했다.',
  ),
  _g(
    'selfishness',
    '이기심',
    priority: 1,
    structureKo: 'selfish(이기적인) + ness(상태) = 이기심',
    parts: [
      {'form': 'selfish', 'role': 'root', 'meaning_ko': '이기적인'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('greed', '탐욕'), ('self-interest', '사사로움')],
    ants: [('generosity', '관대함')],
    ex: 'Selfishness at the buffet left nothing for late arrivals.',
    exampleKo: '뷔페에서의 이기심 때문에 늦게 온 사람들에게 남은 것이 없었다.',
  ),
  _g(
    'forgiveness',
    '용서',
    priority: 1,
    structureKo: 'forgive(용서하다) + ness(상태) = 용서',
    parts: [
      {'form': 'forgive', 'role': 'root', 'meaning_ko': '용서하다'},
      {'form': 'ness', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('pardon', '용서'), ('mercy', '자비')],
    ants: [('resentment', '원한')],
    ex: 'Forgiveness healed the friendship after the harsh argument.',
    exampleKo: '용서가 격한 말다툼 뒤 우정을 회복시켰다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'happiness': _ClozeCfg(
    blank: 'happiness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'happiness'},
  ),
  'kindness': _ClozeCfg(
    blank: 'kindness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'kindness'},
  ),
  'darkness': _ClozeCfg(
    blank: 'darkness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'darkness'},
  ),
  'illness': _ClozeCfg(
    blank: 'illness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'illness'},
  ),
  'sadness': _ClozeCfg(
    blank: 'sadness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sadness'},
  ),
  'weakness': _ClozeCfg(
    blank: 'weakness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'weakness'},
  ),
  'willingness': _ClozeCfg(
    blank: 'willingness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'willingness'},
  ),
  'loneliness': _ClozeCfg(
    blank: 'loneliness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'loneliness'},
  ),
  'brightness': _ClozeCfg(
    blank: 'brightness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'brightness'},
  ),
  'fairness': _ClozeCfg(
    blank: 'fairness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'fairness'},
  ),
  'nervousness': _ClozeCfg(
    blank: 'nervousness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nervousness'},
  ),
  'roughness': _ClozeCfg(
    blank: 'roughness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'roughness'},
  ),
  'consciousness': _ClozeCfg(
    blank: 'consciousness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'consciousness'},
  ),
  'righteousness': _ClozeCfg(
    blank: 'righteousness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'righteousness'},
  ),
  'tediousness': _ClozeCfg(
    blank: 'tediousness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'tediousness'},
  ),
  'aggressiveness': _ClozeCfg(
    blank: 'aggressiveness',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'aggressiveness'},
  ),
  'selfishness': _ClozeCfg(
    blank: 'selfishness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'selfishness'},
  ),
  'forgiveness': _ClozeCfg(
    blank: 'forgiveness',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'forgiveness'},
  ),
};