// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 counter- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 counter- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'counter-',
      'meaning_ko': '맞서서, 반대로, 대응하여',
      'note_ko':
          "counter-는 'against / in return / opposite direction'의 뜻입니다. "
          'anti-(본질적으로 반대)와 달리 counter-는 상대 행동·방향·균형에 맞서는 느낌이 강합니다. '
          'attack→counterattack(맞받아 공격), act→counteract(작용을 상쇄), '
          'clockwise→counterclockwise(시계와 반대 방향)처럼 쓰입니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_counter',
        'grade': 'middle',
        'name_ko': 'counter- 접두어',
        'name_en': 'Prefix counter-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_counter_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} counter- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {'counteract', 'countermand'};

const _nouns = {
  'counterattack',
  'counterpart',
  'counterbalance',
  'counterfeit',
  'countermeasure',
  'counterargument',
  'counterculture',
  'counterpoint',
  'counterweight',
  'counterexample',
  'counteroffensive',
  'counterproposal',
  'countercurrent',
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
    'counterattack',
    '반격, 역습',
    priority: 3,
    structureKo: 'counter(맞서서) + attack(공격) = 맞받아 치는 공격',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서, 역으로'},
      {'form': 'attack', 'role': 'root', 'meaning_ko': '공격'},
    ],
    syns: [('retaliation', '보복'), ('fight back', '맞받아 싸움')],
    ants: [('surrender', '항복')],
    ex: 'The team launched a quick counterattack after losing the ball.',
    exampleKo: '그 팀은 공을 잃은 뒤 빠른 반격을 펼쳤다.',
  ),
  _g(
    'counterpart',
    '상대편, 대응 인물·사물',
    priority: 3,
    structureKo: 'counter(맞서는) + part(부분) = 맞은편에 있는 대응물',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서는, 대응하는'},
      {'form': 'part', 'role': 'root', 'meaning_ko': '부분, 역할'},
    ],
    syns: [('equivalent', '대응물'), ('matching partner', '짝이 되는 상대')],
    ants: [('unrelated item', '관련 없는 것')],
    ex: 'The mayor met her counterpart from the sister city abroad.',
    exampleKo: '시장은 해외 자매 도시의 대응 인물을 만났다.',
  ),
  _g(
    'counterclockwise',
    '시계 반대 방향의',
    priority: 3,
    structureKo: 'counter(반대로) + clockwise(시계 방향) = 시계와 반대',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '반대로'},
      {'form': 'clockwise', 'role': 'root', 'meaning_ko': '시계 방향'},
    ],
    syns: [('anticlockwise', '반시계 방향'), ('reverse rotation', '역회전')],
    ants: [('clockwise', '시계 방향')],
    ex: 'Turn the knob counterclockwise to open the jar.',
    exampleKo: '시계 반대 방향으로 손잡이를 돌려 병뚜껑을 연다.',
  ),
  _g(
    'counterbalance',
    '균형을 맞추다, 상쇄하다',
    priority: 3,
    structureKo: 'counter(맞서서) + balance(균형) = 반대 무게로 균형 맞춤',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'balance', 'role': 'root', 'meaning_ko': '균형'},
    ],
    syns: [('offset', '상쇄하다'), ('balance out', '균형을 이루다')],
    ants: [('tip over', '넘어지게 하다')],
    ex: 'Heavy weights counterbalance the crane on the construction site.',
    exampleKo: '무거운 추가 공사장 크레인의 균형을 맞춘다.',
  ),
  _g(
    'counterfeit',
    '위조의, 가짜의',
    priority: 3,
    structureKo: 'counter(맞서서·대신) + feit(만들다) = 진짜를 흉내 낸 가짜',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '대신, 흉내'},
      {'form': 'feit', 'role': 'root', 'meaning_ko': '만들다'},
    ],
    syns: [('fake', '가짜의'), ('forged', '위조된')],
    ants: [('genuine', '진짜의'), ('authentic', '정품의')],
    ex: 'The shop returned a counterfeit bill to the bank.',
    exampleKo: '그 가게는 위조 지폐를 은행에 돌려보냈다.',
  ),
  _g(
    'counteract',
    '작용을 상쇄하다, 대항하다',
    priority: 3,
    structureKo: 'counter(맞서서) + act(행동) = 반대 작용으로 막음',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'act', 'role': 'root', 'meaning_ko': '행동, 작용'},
    ],
    syns: [('neutralize', '중화하다'), ('oppose', '대항하다')],
    ants: [('reinforce', '강화하다')],
    ex: 'Fresh air can counteract the sleepy feeling in class.',
    exampleKo: '신선한 공기는 수업 중 졸음을 상쇄할 수 있다.',
  ),
  _g(
    'counterproductive',
    '역효과의, 오히려 해가 되는',
    priority: 2,
    structureKo: 'counter(반대로) + productive(생산적인) = 목적과 반대 결과',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '반대로'},
      {'form': 'productive', 'role': 'root', 'meaning_ko': '생산적인'},
    ],
    syns: [('harmful to goals', '목표에 해로운'), ('self-defeating', '자기 파괴적인')],
    ants: [('helpful', '도움이 되는'), ('effective', '효과적인')],
    ex: 'Yelling at teammates is counterproductive during practice.',
    exampleKo: '연습 중에 팀원에게 소리 지르는 것은 역효과이다.',
  ),
  _g(
    'countermeasure',
    '대책, 대응 조치',
    priority: 2,
    structureKo: 'counter(맞서서) + measure(조치) = 위협에 맞서는 조치',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'measure', 'role': 'root', 'meaning_ko': '조치, 대책'},
    ],
    syns: [('defensive step', '방어 조치'), ('response plan', '대응 계획')],
    ants: [('no response', '무대응')],
    ex: 'Schools added a countermeasure against online cheating.',
    exampleKo: '학교들은 온라인 부정행위에 대한 대책을 추가했다.',
  ),
  _g(
    'counterargument',
    '반론, 반박 논거',
    priority: 2,
    structureKo: 'counter(맞서서) + argument(논거) = 맞서는 논거',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'argument', 'role': 'root', 'meaning_ko': '논거, 주장'},
    ],
    syns: [('rebuttal', '반박'), ('opposing point', '반대 견해')],
    ants: [('agreement', '동의')],
    ex: 'She wrote a counterargument with facts from the report.',
    exampleKo: '그녀는 보고서의 사실로 반론을 썼다.',
  ),
  _g(
    'counterculture',
    '반문화, 주류에 맞서는 문화',
    priority: 2,
    structureKo: 'counter(맞서서) + culture(문화) = 주류 문화에 반대',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'culture', 'role': 'root', 'meaning_ko': '문화'},
    ],
    syns: [('alternative culture', '대안 문화'), ('rebel movement', '반항 운동')],
    ants: [('mainstream culture', '주류 문화')],
    ex: 'The film explores counterculture music in the 1960s.',
    exampleKo: '그 영화는 1960년대 반문화 음악을 다룬다.',
  ),
  _g(
    'counterpoint',
    '대조, 대위(음악)',
    priority: 2,
    structureKo: 'counter(맞서서) + point(점) = 맞선 선율·대비',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'point', 'role': 'root', 'meaning_ko': '점, 선'},
    ],
    syns: [('contrast', '대조'), ('complementary melody', '맞선 멜로디')],
    ants: [('unison', '한음')],
    ex: 'The quiet scene is a counterpoint to the loud battle.',
    exampleKo: '조용한 장면은 시끄러운 전투와 대조를 이룬다.',
  ),
  _g(
    'counterweight',
    '균형추, 상쇄 무게',
    priority: 2,
    structureKo: 'counter(맞서서) + weight(무게) = 반대편 무게로 균형',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'weight', 'role': 'root', 'meaning_ko': '무게'},
    ],
    syns: [('balance weight', '균형 무게'), ('offset load', '상쇄 하중')],
    ants: [('imbalance', '불균형')],
    ex: 'A steel counterweight keeps the elevator cable steady.',
    exampleKo: '강철 균형추가 엘리베이터 케이블을 안정시킨다.',
  ),
  _g(
    'counterintuitive',
    '직관에 반하는',
    priority: 1,
    structureKo: 'counter(반대로) + intuitive(직관적인) = 직감과 반대',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '반대로'},
      {'form': 'intuitive', 'role': 'root', 'meaning_ko': '직관적인'},
    ],
    syns: [('unexpected', '예상 밖의'), ('against common sense', '상식에 어긋나는')],
    ants: [('intuitive', '직관적인'), ('obvious', '명백한')],
    ex: 'The puzzle answer was counterintuitive but correct.',
    exampleKo: '그 퍼즐의 정답은 직관에 반했지만 맞았다.',
  ),
  _g(
    'counterexample',
    '반례',
    priority: 1,
    structureKo: 'counter(맞서서) + example(예) = 주장을 깨는 반대 예',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'example', 'role': 'root', 'meaning_ko': '예, 사례'},
    ],
    syns: [('disproving case', '반증 사례'), ('exception', '예외')],
    ants: [('supporting example', '뒷받침 사례')],
    ex: 'One counterexample showed the rule was not always true.',
    exampleKo: '한 반례가 그 규칙이 항상 맞지 않음을 보여 주었다.',
  ),
  _g(
    'counteroffensive',
    '대공세, 역공',
    priority: 1,
    structureKo: 'counter(맞서서) + offensive(공세) = 맞받아 치는 공세',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'offensive', 'role': 'root', 'meaning_ko': '공세'},
    ],
    syns: [('counterstrike', '반격'), ('retaliatory push', '보복 공세')],
    ants: [('retreat', '후퇴')],
    ex: 'The army planned a counteroffensive at dawn.',
    exampleKo: '군대는 새벽에 대공세를 계획했다.',
  ),
  _g(
    'counterproposal',
    '대안 제안, 반대 제안',
    priority: 1,
    structureKo: 'counter(맞서서) + proposal(제안) = 맞서는 다른 제안',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서'},
      {'form': 'proposal', 'role': 'root', 'meaning_ko': '제안'},
    ],
    syns: [('alternative offer', '대안 제안'), ('rival plan', '경쟁 계획')],
    ants: [('original proposal', '원래 제안')],
    ex: 'The club sent a counterproposal with a lower fee.',
    exampleKo: '동아리는 더 낮은 회비가 담긴 대안 제안을 보냈다.',
  ),
  _g(
    'countercurrent',
    '역류, 반대 흐름',
    priority: 1,
    structureKo: 'counter(반대로) + current(흐름) = 반대 방향 흐름',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '반대로'},
      {'form': 'current', 'role': 'root', 'meaning_ko': '흐름, 해류'},
    ],
    syns: [('reverse flow', '역류'), ('opposing stream', '반대 물줄기')],
    ants: [('main current', '주류')],
    ex: 'Swimmers felt a strong countercurrent near the rocks.',
    exampleKo: '수영하는 사람들은 바위 근처에서 강한 역류를 느꼈다.',
  ),
  _g(
    'countermand',
    '명령을 취소하다, 철회하다',
    priority: 1,
    structureKo: 'counter(맞서서) + mand(명령) = 내려진 명령을 거꾸로',
    parts: [
      {'form': 'counter', 'role': 'prefix', 'meaning_ko': '맞서서, 거꾸로'},
      {'form': 'mand', 'role': 'root', 'meaning_ko': '명령'},
    ],
    syns: [('revoke', '철회하다'), ('cancel an order', '명령을 취소하다')],
    ants: [('issue an order', '명령을 내리다')],
    ex: 'The captain countermanded the earlier evacuation order.',
    exampleKo: '선장은 앞서 내린 대피 명령을 취소했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'counterattack': _ClozeCfg(
    blank: 'counterattack',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterattack'},
  ),
  'counterpart': _ClozeCfg(
    blank: 'counterpart',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterpart'},
  ),
  'counterclockwise': _ClozeCfg(
    blank: 'counterclockwise',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'counterclockwise'},
  ),
  'counterbalance': _ClozeCfg(
    blank: 'counterbalance',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'counterbalanced'},
  ),
  'counterfeit': _ClozeCfg(
    blank: 'counterfeit',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterfeit'},
  ),
  'counteract': _ClozeCfg(
    blank: 'counteract',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counteracted'},
  ),
  'counterproductive': _ClozeCfg(
    blank: 'counterproductive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterproductive'},
  ),
  'countermeasure': _ClozeCfg(
    blank: 'countermeasure',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'countermeasure'},
  ),
  'counterargument': _ClozeCfg(
    blank: 'counterargument',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterargument'},
  ),
  'counterculture': _ClozeCfg(
    blank: 'counterculture',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterculture'},
  ),
  'counterpoint': _ClozeCfg(
    blank: 'counterpoint',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterpoint'},
  ),
  'counterweight': _ClozeCfg(
    blank: 'counterweight',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterweight'},
  ),
  'counterintuitive': _ClozeCfg(
    blank: 'counterintuitive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterintuitive'},
  ),
  'counterexample': _ClozeCfg(
    blank: 'counterexample',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterexample'},
  ),
  'counteroffensive': _ClozeCfg(
    blank: 'counteroffensive',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counteroffensive'},
  ),
  'counterproposal': _ClozeCfg(
    blank: 'counterproposal',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'counterproposal'},
  ),
  'countercurrent': _ClozeCfg(
    blank: 'countercurrent',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'countercurrent'},
  ),
  'countermand': _ClozeCfg(
    blank: 'countermanded',
    agreement: {
      'word_class': 'verb',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'countermanded'},
  ),
};