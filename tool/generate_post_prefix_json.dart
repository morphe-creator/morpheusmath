// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 post- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 post- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'post-',
      'meaning_ko': '뒤, 이후 / 나중에',
      'note_ko':
          "post-는 'after / behind'의 뜻으로, "
          'pone→postpone(뒤로 미루다), card→postcard(우편으로 보내는 카드), war→postwar(전쟁 이후)처럼 '
          '시간·순서상 뒤이거나 이후를 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_post',
        'grade': 'middle',
        'name_ko': 'post- 접두어',
        'name_en': 'Prefix post-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_post_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} post- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {'postpone', 'postdate'};

const _nouns = {
  'postcard',
  'postscript',
  'postmark',
  'postage',
  'postlude',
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
    'postpone',
    '연기하다, 미루다',
    structureKo: 'post(뒤로) + pone(놓다) = 뒤로 놓다 = 연기하다',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '뒤로, 이후'},
      {'form': 'pone', 'role': 'root', 'meaning_ko': '놓다'},
    ],
    syns: [('delay', '미루다'), ('put off', '연기하다'), ('defer', '연기하다')],
    ants: [('advance', '앞당기다'), ('hurry', '서두르다')],
    ex: 'Rain may postpone the outdoor concert.',
    exampleKo: '비가 내리면 야외 콘서트가 연기될 수 있다.',
  ),
  _g(
    'postdate',
    '날짜를 뒤로 적다',
    structureKo: 'post(뒤) + date(날짜) = 날짜를 뒤로 적다',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '뒤로'},
      {'form': 'date', 'role': 'root', 'meaning_ko': '날짜'},
    ],
    syns: [('backdate', '소급 일자로 적다'), ('date later', '나중 날짜로 적다')],
    ants: [('antedate', '날짜를 앞당겨 적다'), ('predate', '앞날짜로 적다')],
    ex: 'Do not postdate a check before you have enough money.',
    exampleKo: '잔액이 충분하기 전에 수표에 미래 날짜를 적지 마세요.',
  ),
  _g(
    'postcard',
    '엽서',
    structureKo: 'post(우편) + card(카드) = 우편 카드 = 엽서',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '우편, 보내다'},
      {'form': 'card', 'role': 'root', 'meaning_ko': '카드'},
    ],
    syns: [('mail card', '우편 카드'), ('greeting card', '인사 카드')],
    ants: [('letter', '편지'), ('email', '이메일')],
    ex: 'She sent a postcard from Busan to her cousin.',
    exampleKo: '그녀는 부산에서 사촌에게 엽서를 보냈다.',
  ),
  _g(
    'postwar',
    '전후의',
    structureKo: 'post(이후) + war(전쟁) = 전쟁 이후 = 전후의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'war', 'role': 'root', 'meaning_ko': '전쟁'},
    ],
    syns: [('after the war', '전쟁 후'), ('peacetime', '평화 시기의')],
    ants: [('prewar', '전전의'), ('wartime', '전시의')],
    ex: 'Postwar cities rebuilt schools and hospitals quickly.',
    exampleKo: '전후 도시들은 학교와 병원을 빠르게 재건했다.',
  ),
  _g(
    'postscript',
    '추신(PS)',
    structureKo: 'post(뒤) + script(쓰다) = 뒤에 덧붙여 쓴 글 = 추신',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '뒤에'},
      {'form': 'script', 'role': 'root', 'meaning_ko': '쓰다'},
    ],
    syns: [('P.S.', '추신'), ('afterword', '뒷말')],
    ants: [('preface', '서문'), ('introduction', '도입')],
    ex: 'He added a short postscript to thank his teacher.',
    exampleKo: '그는 선생님께 감사하는 짧은 추신을 덧붙였다.',
  ),
  _g(
    'postmark',
    '소인(우편 소인)',
    structureKo: 'post(우편) + mark(표시) = 우편 표시 = 소인',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '우편'},
      {'form': 'mark', 'role': 'root', 'meaning_ko': '표시'},
    ],
    syns: [('stamp mark', '우편 도장'), ('mail stamp', '우편 소인')],
    ants: [('blank envelope', '빈 봉투')],
    ex: 'The postmark shows the letter was sent on Monday.',
    exampleKo: '소인을 보면 그 편지가 월요일에 발송된 것을 알 수 있다.',
  ),
  _g(
    'postage',
    '우편 요금',
    structureKo: 'post(우편) + age(비용) = 우편 비용 = 우편 요금',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '우편'},
      {'form': 'age', 'role': 'root', 'meaning_ko': '비용, 상태'},
    ],
    syns: [('mail fee', '우편 요금'), ('stamp cost', '우표 비용')],
    ants: [('free shipping', '무료 배송')],
    ex: 'Include enough postage so the package arrives safely.',
    exampleKo: '소포가 안전하게 도착하도록 우편 요금을 충분히 붙이세요.',
  ),
  _g(
    'postgraduate',
    '대학원의, 대학원생의',
    structureKo: 'post(이후) + graduate(졸업) = 학부 이후 = 대학원의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'graduate', 'role': 'root', 'meaning_ko': '졸업하다'},
    ],
    syns: [('graduate-level', '대학원 수준의'), ('master\'s level', '석사 수준의')],
    ants: [('undergraduate', '학부의'), ('high school', '고등학교의')],
    ex: 'She began postgraduate research in marine biology.',
    exampleKo: '그녀는 해양 생물학 대학원 연구를 시작했다.',
  ),
  _g(
    'posthumous',
    '사후의, 돌아가신 뒤의',
    structureKo: 'post(이후) + hum(땅, 묻다) + ous = 묻힌 뒤의 = 사후의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'hum', 'role': 'root', 'meaning_ko': '땅, 묻다'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('after death', '사후의'), ('postmortem fame', '사후 명성')],
    ants: [('living', '생전의'), ('lifetime', '일생의')],
    ex: 'The poet received a posthumous award for her final book.',
    exampleKo: '그 시인은 마지막 시집으로 사후 상을 받았다.',
  ),
  _g(
    'postnatal',
    '출생 후의',
    structureKo: 'post(이후) + natal(출생의) = 출생 이후 = 출생 후의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'natal', 'role': 'root', 'meaning_ko': '출생의'},
    ],
    syns: [('after birth', '출생 후'), ('newborn care', '신생아 돌봄')],
    ants: [('prenatal', '출생 전의'), ('antenatal', '산전의')],
    ex: 'Postnatal classes teach basic baby care skills.',
    exampleKo: '출생 후 수업은 기본 아기 돌봄 기술을 가르친다.',
  ),
  _g(
    'postmodern',
    '포스트모던의, 현대 이후의',
    structureKo: 'post(이후) + modern(현대의) = 현대 이후 = 포스트모던의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'modern', 'role': 'root', 'meaning_ko': '현대의'},
    ],
    syns: [('after modernism', '모더니즘 이후'), ('contemporary style', '현대적 양식')],
    ants: [('modern', '모던의'), ('classical', '고전의')],
    ex: 'The gallery features postmodern art from the 1980s.',
    exampleKo: '그 갤러리는 1980년대 포스트모던 미술을 전시한다.',
  ),
  _g(
    'postseason',
    '시즌 후의, 포스트시즌',
    structureKo: 'post(이후) + season(시즌) = 시즌 이후 = 포스트시즌',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'season', 'role': 'root', 'meaning_ko': '시즌'},
    ],
    syns: [('playoffs', '플레이오프'), ('after regular season', '정규 시즌 후')],
    ants: [('preseason', '프리시즌'), ('regular season', '정규 시즌')],
    ex: 'The team trained hard for the postseason tournament.',
    exampleKo: '그 팀은 포스트시즌 토너먼트를 위해 열심히 훈련했다.',
  ),
  _g(
    'postgame',
    '경기 후의',
    structureKo: 'post(이후) + game(경기) = 경기 이후 = 경기 후의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'game', 'role': 'root', 'meaning_ko': '경기'},
    ],
    syns: [('after the match', '경기 후'), ('post-match', '경기 후의')],
    ants: [('pregame', '경기 전의'), ('halftime', '하프타임')],
    ex: 'Players shook hands during the postgame ceremony.',
    exampleKo: '선수들은 경기 후 시상식에서 악수했다.',
  ),
  _g(
    'postelection',
    '선거 후의',
    structureKo: 'post(이후) + election(선거) = 선거 이후 = 선거 후의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'election', 'role': 'root', 'meaning_ko': '선거'},
    ],
    syns: [('after voting', '투표 후'), ('post-vote period', '선거 이후 기간')],
    ants: [('preelection', '선거 전의'), ('campaign', '유세 기간')],
    ex: 'Postelection analysis explained the close results.',
    exampleKo: '선거 후 분석이 접전 결과를 설명했다.',
  ),
  _g(
    'postoperative',
    '수술 후의',
    structureKo: 'post(이후) + operative(수술의) = 수술 이후 = 수술 후의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'operative', 'role': 'root', 'meaning_ko': '수술의'},
    ],
    syns: [('after surgery', '수술 후'), ('recovery phase', '회복 단계')],
    ants: [('preoperative', '수술 전의'), ('surgical prep', '수술 준비')],
    ex: 'Postoperative care includes rest and light meals.',
    exampleKo: '수술 후 관리에는 휴식과 가벼운 식사가 포함된다.',
  ),
  _g(
    'postlude',
    '후주곡, 뒤에 이어지는 곡',
    structureKo: 'post(뒤) + lude(연주) = 뒤에 연주하는 = 후주곡',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '뒤에'},
      {'form': 'lude', 'role': 'root', 'meaning_ko': '연주하다'},
    ],
    syns: [('closing piece', '맺음곡'), ('afterpiece', '후반곡')],
    ants: [('prelude', '전주곡'), ('overture', '서곡')],
    ex: 'The organist played a gentle postlude after the service.',
    exampleKo: '오르간 연주자가 예배 후 부드러운 후주곡을 연주했다.',
  ),
  _g(
    'postcolonial',
    '탈식민지 시대의, 식민지 이후의',
    structureKo: 'post(이후) + colonial(식민지의) = 식민지 이후 = 탈식민지의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '이후'},
      {'form': 'colonial', 'role': 'root', 'meaning_ko': '식민지의'},
    ],
    syns: [('after colonial rule', '식민 통치 이후'), ('decolonized era', '탈식민 시대')],
    ants: [('colonial', '식민지의'), ('imperial', '제국주의의')],
    ex: 'Students studied postcolonial literature in world history class.',
    exampleKo: '학생들은 세계사 수업에서 탈식민지 문학을 공부했다.',
  ),
  _g(
    'postpaid',
    '선불의, 요금이 지불된',
    structureKo: 'post(뒤, 나중에) + paid(지불된) = 나중에 지불된 = 선불의',
    parts: [
      {'form': 'post', 'role': 'prefix', 'meaning_ko': '나중에, 뒤'},
      {'form': 'paid', 'role': 'root', 'meaning_ko': '지불된'},
    ],
    syns: [('prepaid', '선불의'), ('postage paid', '우편료 지불')],
    ants: [('collect on delivery', '착불'), ('unpaid', '미지불의')],
    ex: 'Send the form in a postpaid return envelope.',
    exampleKo: '양식을 우편료 선불 회신 봉투에 넣어 보내세요.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'postpone': _ClozeCfg(
    blank: 'postpone',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'postpones', 'past': 'postponed'},
  ),
  'postdate': _ClozeCfg(
    blank: 'postdate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'postdates', 'past': 'postdated'},
  ),
  'postcard': _ClozeCfg(
    blank: 'postcard',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postcard'},
  ),
  'postwar': _ClozeCfg(
    blank: 'Postwar',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'postwar'},
  ),
  'postscript': _ClozeCfg(
    blank: 'postscript',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postscript'},
  ),
  'postmark': _ClozeCfg(
    blank: 'postmark',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postmark'},
  ),
  'postage': _ClozeCfg(
    blank: 'postage',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'postage'},
  ),
  'postgraduate': _ClozeCfg(
    blank: 'postgraduate',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postgraduate'},
  ),
  'posthumous': _ClozeCfg(
    blank: 'posthumous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'posthumous'},
  ),
  'postnatal': _ClozeCfg(
    blank: 'Postnatal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'postnatal'},
  ),
  'postmodern': _ClozeCfg(
    blank: 'postmodern',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postmodern'},
  ),
  'postseason': _ClozeCfg(
    blank: 'postseason',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postseason'},
  ),
  'postgame': _ClozeCfg(
    blank: 'postgame',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'postgame'},
  ),
  'postelection': _ClozeCfg(
    blank: 'Postelection',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postelection'},
  ),
  'postoperative': _ClozeCfg(
    blank: 'Postoperative',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postoperative'},
  ),
  'postlude': _ClozeCfg(
    blank: 'postlude',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'postlude'},
  ),
  'postcolonial': _ClozeCfg(
    blank: 'postcolonial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'postcolonial'},
  ),
  'postpaid': _ClozeCfg(
    blank: 'postpaid',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'postpaid'},
  ),
};