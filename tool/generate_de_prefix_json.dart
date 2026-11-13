// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 de- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 de- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'de-',
      'meaning_ko': '아래로, 떨어져 / 반대로, 없애다 / 완전히',
      'note_ko':
          "de-는 'down / away / off' 또는 'reverse / thoroughly'의 뜻으로, "
          'crease→decrease(아래로 줄다), part→depart(떠나다), code→decode(암호를 풀다)처럼 '
          '아래로 내려가거나 떨어져 나가거나, 반대 방향·완전한 동작을 나타냅니다. '
          'discover(발견하다)는 dis-+cover이므로 dis- 테마에서 학습합니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_de',
        'grade': 'middle',
        'name_ko': 'de- 접두어',
        'name_en': 'Prefix de-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_de_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} de- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'decrease',
  'depart',
  'describe',
  'destroy',
  'develop',
  'decode',
  'define',
  'decompose',
  'defend',
  'demand',
  'deliver',
  'decline',
};

const _nouns = {'detail', 'defeat', 'decision', 'device', 'delay'};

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
    'decrease',
    '줄이다, 감소하다',
    structureKo: 'de(아래로) + crease(자라다) = 아래로 자라게 하다 = 줄이다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '아래로'},
      {'form': 'crease', 'role': 'root', 'meaning_ko': '자라다, 늘다'},
    ],
    syns: [('reduce', '줄이다'), ('lower', '낮추다'), ('shrink', '줄어들다')],
    ants: [('increase', '늘리다'), ('grow', '자라다'), ('rise', '오르다')],
    ex: 'Prices decrease during the winter sale.',
    exampleKo: '겨울 세일 기간에 가격이 줄어든다.',
  ),
  _g(
    'depart',
    '출발하다, 떠나다',
    structureKo: 'de(떠나) + part(나누다, 떠나다) = 떠나다 = 출발하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떠나, 멀리'},
      {'form': 'part', 'role': 'root', 'meaning_ko': '나누다, 떠나다'},
    ],
    syns: [('leave', '떠나다'), ('set off', '출발하다'), ('go away', '가다')],
    ants: [('arrive', '도착하다'), ('stay', '머무르다'), ('remain', '남다')],
    ex: 'The train departs at nine o\'clock.',
    exampleKo: '기차는 9시에 출발한다.',
  ),
  _g(
    'describe',
    '설명하다, 묘사하다',
    structureKo: 'de(철저히) + scribe(쓰다) = 자세히 쓰다 = 설명하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '철저히, 아래로'},
      {'form': 'scribe', 'role': 'root', 'meaning_ko': '쓰다'},
    ],
    syns: [('explain', '설명하다'), ('portray', '묘사하다'), ('tell', '말하다')],
    ants: [('hide', '숨기다'), ('confuse', '혼란스럽게 하다')],
    ex: 'Please describe your favorite hobby in three sentences.',
    exampleKo: '좋아하는 취미를 세 문장으로 설명해 주세요.',
  ),
  _g(
    'destroy',
    '파괴하다',
    structureKo: 'de(완전히) + stroy(쌓다) = 완전히 무너뜨리다 = 파괴하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '완전히, 반대로'},
      {'form': 'stroy', 'role': 'root', 'meaning_ko': '쌓다, 건설하다'},
    ],
    syns: [('ruin', '망치다'), ('demolish', '철거하다'), ('wreck', '부수다')],
    ants: [('build', '짓다'), ('create', '만들다'), ('repair', '수리하다')],
    ex: 'The fire destroyed several old buildings downtown.',
    exampleKo: '화재가 시내의 오래된 건물 여러 채를 파괴했다.',
  ),
  _g(
    'develop',
    '발전시키다, 개발하다',
    structureKo: 'de(풀어) + velop(감싸다) = 풀어 발전시키다 = 발전시키다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '풀어, 떨어져'},
      {'form': 'velop', 'role': 'root', 'meaning_ko': '감싸다'},
    ],
    syns: [('grow', '성장하다'), ('improve', '개선하다'), ('advance', '발전하다')],
    ants: [('decline', '쇠퇴하다'), ('stagnate', '정체되다')],
    ex: 'Cities develop new parks for local residents.',
    exampleKo: '도시들은 지역 주민을 위해 새 공원을 개발한다.',
  ),
  _g(
    'decode',
    '해독하다, 암호를 풀다',
    structureKo: 'de(반대로) + code(암호) = 암호를 거꾸로 풀다 = 해독하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '반대로, 풀다'},
      {'form': 'code', 'role': 'root', 'meaning_ko': '암호, 부호'},
    ],
    syns: [('decipher', '해독하다'), ('translate', '해석하다')],
    ants: [('encode', '암호화하다'), ('scramble', '뒤섞다')],
    ex: 'Can you decode this secret message from the club?',
    exampleKo: '동아리의 이 비밀 메시지를 해독할 수 있니?',
  ),
  _g(
    'defend',
    '방어하다, 지키다',
    structureKo: 'de(떨어져) + fend(막다) = 막아서 지키다 = 방어하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떨어져, 막아'},
      {'form': 'fend', 'role': 'root', 'meaning_ko': '막다, 치다'},
    ],
    syns: [('protect', '보호하다'), ('guard', '지키다'), ('shield', '방어하다')],
    ants: [('attack', '공격하다'), ('surrender', '항복하다')],
    ex: 'The goalie defended the goal bravely.',
    exampleKo: '골키퍼가 용감하게 골대를 방어했다.',
  ),
  _g(
    'demand',
    '요구하다',
    structureKo: 'de(완전히) + mand(명령하다) = 강하게 요구하다 = 요구하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '완전히, 강하게'},
      {'form': 'mand', 'role': 'root', 'meaning_ko': '명령하다'},
    ],
    syns: [('require', '요구하다'), ('request', '요청하다'), ('insist', '주장하다')],
    ants: [('offer', '제공하다'), ('supply', '공급하다')],
    ex: 'Workers demand safer working conditions.',
    exampleKo: '노동자들은 더 안전한 근로 조건을 요구한다.',
  ),
  _g(
    'deliver',
    '배달하다, 전달하다',
    structureKo: 'de(떨어져) + liver(자유롭게 하다) = 풀어 전달하다 = 배달하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떨어져, 완전히'},
      {'form': 'liver', 'role': 'root', 'meaning_ko': '자유롭게 하다, 전달하다'},
    ],
    syns: [('bring', '가져오다'), ('carry', '나르다'), ('hand over', '건네다')],
    ants: [('keep', '보관하다'), ('withhold', '주지 않다')],
    ex: 'The courier delivers packages every afternoon.',
    exampleKo: '택배 기사는 매일 오후에 소포를 배달한다.',
  ),
  _g(
    'decline',
    '거절하다 / 감소하다',
    structureKo: 'de(아래로) + cline(기울다) = 아래로 기울다 = 거절하다, 감소하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '아래로'},
      {'form': 'cline', 'role': 'root', 'meaning_ko': '기울다'},
    ],
    syns: [('refuse', '거절하다'), ('reject', '거부하다'), ('fall', '떨어지다')],
    ants: [('accept', '받아들이다'), ('increase', '늘다'), ('agree', '동의하다')],
    ex: 'He declined the invitation politely.',
    exampleKo: '그는 초대를 정중하게 거절했다.',
  ),
  _g(
    'detail',
    '세부 사항',
    structureKo: 'de(떨어져) + tail(자르다) = 잘라낸 조각 = 세부 사항',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떨어져, 완전히'},
      {'form': 'tail', 'role': 'root', 'meaning_ko': '자르다'},
    ],
    syns: [('particular', '세부'), ('item', '항목'), ('feature', '특징')],
    ants: [('overview', '개요'), ('summary', '요약')],
    ex: 'Read every detail in the contract carefully.',
    exampleKo: '계약서의 모든 세부 사항을 꼼꼼히 읽으세요.',
  ),
  _g(
    'defeat',
    '패배 / 패배시키다',
    structureKo: 'de(아래로) + feat(행동, 업적) = 아래로 눌러 = 패배',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '아래로'},
      {'form': 'feat', 'role': 'root', 'meaning_ko': '행동, 업적'},
    ],
    syns: [('loss', '패배'), ('failure', '실패'), ('beat', '이기다')],
    ants: [('victory', '승리'), ('win', '이기다'), ('success', '성공')],
    ex: 'Our team suffered a narrow defeat yesterday.',
    exampleKo: '우리 팀은 어제 아슬아슬한 패배를 당했다.',
  ),
  _g(
    'decision',
    '결정',
    structureKo: 'de(떨어져) + cis(자르다) + ion = 잘라내 선택 = 결정',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떨어져, 완전히'},
      {'form': 'cis', 'role': 'root', 'meaning_ko': '자르다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '행위, 결과'},
    ],
    syns: [('choice', '선택'), ('judgment', '판단'), ('resolution', '결심')],
    ants: [('indecision', '우유부단'), ('hesitation', '망설임')],
    ex: 'Her decision surprised the whole class.',
    exampleKo: '그녀의 결정은 반 전체를 놀라게 했다.',
  ),
  _g(
    'device',
    '장치, 기기',
    structureKo: 'de(떨어져) + vice(길, 방식) = 따로 만든 것 = 장치',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떨어져, 따로'},
      {'form': 'vice', 'role': 'root', 'meaning_ko': '길, 방식'},
    ],
    syns: [('gadget', '기기'), ('tool', '도구'), ('machine', '기계')],
    ants: [('manual work', '수작업')],
    ex: 'This device tracks your daily steps.',
    exampleKo: '이 장치는 하루 걸음 수를 기록한다.',
  ),
  _g(
    'delay',
    '지연, 연기',
    structureKo: 'de(떨어져) + lay(놓다) = 뒤로 놓다 = 지연',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '떨어져, 뒤로'},
      {'form': 'lay', 'role': 'root', 'meaning_ko': '놓다'},
    ],
    syns: [('postpone', '연기'), ('holdup', '지체'), ('wait', '기다림')],
    ants: [('speed', '속도'), ('haste', '서두름'), ('punctuality', '시간 엄수')],
    ex: 'Rain caused a long delay at the airport.',
    exampleKo: '비 때문에 공항에서 긴 지연이 발생했다.',
  ),
  _g(
    'define',
    '정의하다, 규정하다',
    structureKo: 'de(완전히) + fine(경계) = 경계를 분명히 하다 = 정의하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '완전히, 아래로'},
      {'form': 'fine', 'role': 'root', 'meaning_ko': '경계, 끝'},
    ],
    syns: [('explain', '설명하다'), ('describe', '묘사하다')],
    ants: [('confuse', '혼란스럽게 하다'), ('blur', '흐리게 하다')],
    ex: 'Please define the word courage in your own sentence.',
    exampleKo: '용기라는 단어를 네 문장으로 정의해 보세요.',
  ),
  _g(
    'decompose',
    '분해하다, 썩다',
    structureKo: 'de(반대로) + compose(짓다) = 짓은 것을 거꾸로 = 분해하다',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '반대로, 없애다'},
      {'form': 'compose', 'role': 'root', 'meaning_ko': '짓다, 구성하다'},
    ],
    syns: [('break down', '분해하다'), ('decay', '썩다')],
    ants: [('compose', '구성하다'), ('build', '짓다')],
    ex: 'Fallen leaves decompose into rich soil over time.',
    exampleKo: '낙엽은 시간이 지나면 비옥한 흙으로 분해된다.',
  ),
  _g(
    'delicious',
    '맛있는',
    structureKo: 'de(완전히) + lic(끌다) + ious = 매우 끌리는 = 맛있는',
    parts: [
      {'form': 'de', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'lic', 'role': 'root', 'meaning_ko': '끌다, 유혹하다'},
      {'form': 'ious', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('tasty', '맛있는'), ('yummy', '맛있는'), ('flavorful', '풍미 있는')],
    ants: [('tasteless', '맛없는'), ('bland', '싱거운'), ('awful', '끔찍한')],
    ex: 'The homemade soup was absolutely delicious.',
    exampleKo: '집에서 만든 수프는 정말 맛있었다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'decrease': _ClozeCfg(
    blank: 'decrease',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'decreases', 'past': 'decreased'},
  ),
  'depart': _ClozeCfg(
    blank: 'departs',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'departs', 'past': 'departed'},
  ),
  'describe': _ClozeCfg(
    blank: 'describe',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'describes', 'past': 'described'},
  ),
  'destroy': _ClozeCfg(
    blank: 'destroyed',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'destroys', 'past': 'destroyed'},
  ),
  'develop': _ClozeCfg(
    blank: 'develop',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'develops', 'past': 'developed'},
  ),
  'decode': _ClozeCfg(
    blank: 'decode',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'decodes', 'past': 'decoded'},
  ),
  'defend': _ClozeCfg(
    blank: 'defended',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'defends', 'past': 'defended'},
  ),
  'demand': _ClozeCfg(
    blank: 'demand',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'demands', 'past': 'demanded'},
  ),
  'deliver': _ClozeCfg(
    blank: 'delivers',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'delivers', 'past': 'delivered'},
  ),
  'decline': _ClozeCfg(
    blank: 'declined',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'declines', 'past': 'declined'},
  ),
  'detail': _ClozeCfg(
    blank: 'detail',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'detail'},
  ),
  'defeat': _ClozeCfg(
    blank: 'defeat',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'defeat'},
  ),
  'decision': _ClozeCfg(
    blank: 'decision',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'decision'},
  ),
  'device': _ClozeCfg(
    blank: 'device',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'device'},
  ),
  'delay': _ClozeCfg(
    blank: 'delay',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'delay'},
  ),
  'define': _ClozeCfg(
    blank: 'define',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'defines', 'past': 'defined'},
  ),
  'decompose': _ClozeCfg(
    blank: 'decompose',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'decomposes', 'past': 'decomposed'},
  ),
  'delicious': _ClozeCfg(
    blank: 'delicious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'delicious'},
  ),
};