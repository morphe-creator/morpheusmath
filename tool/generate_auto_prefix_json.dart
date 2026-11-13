// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 auto- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 auto- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'auto-',
      'meaning_ko': '스스로, 자동으로 / 자기 자신',
      'note_ko':
          "auto-는 'self / by itself'의 뜻으로, "
          'mat→automatic(스스로 움직이는), mobile→automobile(스스로 움직이는 차), '
          'bio→autobiography(자신의 전기)처럼 사람이나 기계가 스스로 하는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_auto',
        'grade': 'middle',
        'name_ko': 'auto- 접두어',
        'name_en': 'Prefix auto-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_auto_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} auto- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'automate',
  'autograph',
  'autostart',
  'autoload',
  'autofill',
  'autoplay',
  'autocorrect',
  'autodetect',
  'autosave',
  'autoreply',
};

const _nouns = {'automobile', 'autobiography', 'autonomy', 'autopilot', 'autopsy'};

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
    'automatic',
    '자동의',
    structureKo: 'auto(스스로) + mat(움직이다) + ic = 스스로 움직이는 = 자동의',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '스스로'},
      {'form': 'mat', 'role': 'root', 'meaning_ko': '움직이다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('self-operating', '자동 작동'), ('mechanical', '기계적인')],
    ants: [('manual', '수동의'), ('hand-operated', '수작동의')],
    ex: 'The automatic doors open when you approach.',
    exampleKo: '자동문은 가까이 가면 열린다.',
  ),
  _g(
    'automobile',
    '자동차',
    structureKo: 'auto(스스로) + mobile(움직이는) = 스스로 움직이는 것 = 자동차',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '스스로'},
      {'form': 'mobile', 'role': 'root', 'meaning_ko': '움직이는'},
    ],
    syns: [('car', '자동차'), ('vehicle', '차량'), ('motorcar', '승용차')],
    ants: [('bicycle', '자전거'), ('walk', '도보')],
    ex: 'The automobile industry invests in electric cars.',
    exampleKo: '자동차 산업은 전기차에 투자한다.',
  ),
  _g(
    'autobiography',
    '자서전',
    structureKo: 'auto(자신) + bio(삶) + graphy(쓰다) = 자신의 삶을 쓴 것 = 자서전',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자신'},
      {'form': 'bio', 'role': 'root', 'meaning_ko': '삶'},
      {'form': 'graphy', 'role': 'suffix', 'meaning_ko': '쓰다, 기록'},
    ],
    syns: [('memoir', '회고록'), ('life story', '일대기')],
    ants: [('biography', '전기'), ('fiction', '소설')],
    ex: 'She read an athlete\'s autobiography for book club.',
    exampleKo: '그녀는 독서 모임을 위해 운동선수의 자서전을 읽었다.',
  ),
  _g(
    'autograph',
    '자필 서명 / 사인하다',
    structureKo: 'auto(자신) + graph(쓰다) = 자신의 글씨 = 자필 서명',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자신'},
      {'form': 'graph', 'role': 'root', 'meaning_ko': '쓰다'},
    ],
    syns: [('signature', '서명'), ('sign', '사인')],
    ants: [('print', '인쇄'), ('copy', '복사')],
    ex: 'Fans asked the singer to autograph their posters.',
    exampleKo: '팬들은 가수에게 포스터에 사인해 달라고 요청했다.',
  ),
  _g(
    'autonomy',
    '자율, 자치',
    structureKo: 'auto(자신) + nomy(법, 통치) = 자신이 스스로 다스림 = 자율',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자신'},
      {'form': 'nomy', 'role': 'root', 'meaning_ko': '법, 통치'},
    ],
    syns: [('independence', '독립'), ('self-rule', '자치'), ('freedom', '자유')],
    ants: [('dependence', '의존'), ('control', '통제')],
    ex: 'Students gain autonomy when they plan their own projects.',
    exampleKo: '학생들은 스스로 프로젝트를 계획할 때 자율성을 얻는다.',
  ),
  _g(
    'automate',
    '자동화하다',
    structureKo: 'auto(스스로) + mate(움직이다) = 스스로 움직이게 하다 = 자동화하다',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '스스로'},
      {'form': 'mate', 'role': 'root', 'meaning_ko': '움직이다'},
    ],
    syns: [('mechanize', '기계화하다'), ('computerize', '컴퓨터화하다')],
    ants: [('manualize', '수동화하다'), ('do by hand', '수작업하다')],
    ex: 'Factories automate repetitive tasks with robots.',
    exampleKo: '공장들은 로봇으로 반복 작업을 자동화한다.',
  ),
  _g(
    'autonomous',
    '자율적인, 독립적인',
    structureKo: 'auto(자신) + nom(법) + ous = 자신이 스스로 다스리는 = 자율적인',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자신'},
      {'form': 'nom', 'role': 'root', 'meaning_ko': '법, 통치'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('independent', '독립적인'), ('self-governing', '자치하는')],
    ants: [('dependent', '의존하는'), ('controlled', '통제된')],
    ex: 'Some drones can fly on autonomous routes.',
    exampleKo: '일부 드론은 자율 경로로 비행할 수 있다.',
  ),
  _g(
    'autopilot',
    '자동 조종 장치',
    structureKo: 'auto(자동) + pilot(조종) = 자동 조종 = 자동 조종 장치',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'pilot', 'role': 'root', 'meaning_ko': '조종하다'},
    ],
    syns: [('auto steering', '자동 조향'), ('cruise control', '크루즈 컨트롤')],
    ants: [('manual control', '수동 조종')],
    ex: 'The plane flew on autopilot for most of the trip.',
    exampleKo: '그 비행기는 대부분의 구간을 자동 조종으로 비행했다.',
  ),
  _g(
    'autopsy',
    '부검',
    structureKo: 'auto(자신) + opsy(보다) = 직접 보는 검사 = 부검',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '직접, 자신'},
      {'form': 'opsy', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('postmortem', '사후 검사'), ('examination', '검사')],
    ants: [('diagnosis alive', '생전 진단')],
    ex: 'Doctors performed an autopsy to find the cause of death.',
    exampleKo: '의사들은 사망 원인을 찾기 위해 부검을 실시했다.',
  ),
  _g(
    'automotive',
    '자동차의',
    structureKo: 'auto(자동) + mot(움직이다) + ive = 자동으로 움직이는 = 자동차의',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'mot', 'role': 'root', 'meaning_ko': '움직이다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('car-related', '자동차 관련'), ('vehicular', '차량의')],
    ants: [('pedestrian', '보행자의')],
    ex: 'He wants a career in the automotive industry.',
    exampleKo: '그는 자동차 산업에서 경력을 쌓고 싶어 한다.',
  ),
  _g(
    'autostart',
    '자동 시작 / 자동으로 시작되다',
    structureKo: 'auto(자동) + start(시작) = 자동 시작',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'start', 'role': 'root', 'meaning_ko': '시작'},
    ],
    syns: [('auto launch', '자동 실행'), ('boot up', '부팅')],
    ants: [('manual start', '수동 시작'), ('shutdown', '종료')],
    ex: 'Enable autostart so the app opens at login.',
    exampleKo: '로그인 시 앱이 열리도록 자동 시작을 켜세요.',
  ),
  _g(
    'autoload',
    '자동으로 불러오다',
    structureKo: 'auto(자동) + load(불러오다) = 자동으로 불러오다',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'load', 'role': 'root', 'meaning_ko': '불러오다, 싣다'},
    ],
    syns: [('auto import', '자동 가져오기'), ('fetch', '가져오다')],
    ants: [('manual load', '수동 불러오기')],
    ex: 'The page will autoload new messages every minute.',
    exampleKo: '페이지는 매분 새 메시지를 자동으로 불러온다.',
  ),
  _g(
    'autofill',
    '자동으로 채우다',
    structureKo: 'auto(자동) + fill(채우다) = 자동으로 채우다',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'fill', 'role': 'root', 'meaning_ko': '채우다'},
    ],
    syns: [('auto complete', '자동 완성'), ('populate', '채우다')],
    ants: [('clear', '비우다'), ('erase', '지우다')],
    ex: 'Browsers autofill your address on order forms.',
    exampleKo: '브라우저는 주문 양식에 주소를 자동으로 채운다.',
  ),
  _g(
    'autoplay',
    '자동 재생 / 자동으로 재생되다',
    structureKo: 'auto(자동) + play(재생) = 자동 재생',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'play', 'role': 'root', 'meaning_ko': '재생하다'},
    ],
    syns: [('auto run', '자동 실행'), ('stream', '스트리밍')],
    ants: [('pause', '일시 정지'), ('manual play', '수동 재생')],
    ex: 'Turn off autoplay to save mobile data.',
    exampleKo: '모바일 데이터를 아끼려면 자동 재생을 끄세요.',
  ),
  _g(
    'autocorrect',
    '자동 수정 / 자동으로 고치다',
    structureKo: 'auto(자동) + correct(고치다) = 자동으로 고치다',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'correct', 'role': 'root', 'meaning_ko': '고치다'},
    ],
    syns: [('fix', '고치다'), ('spell-check', '맞춤법 검사')],
    ants: [('ignore errors', '오류 무시'), ('typo', '오타')],
    ex: 'Phones autocorrect common spelling mistakes.',
    exampleKo: '휴대폰은 흔한 철자 실수를 자동으로 고친다.',
  ),
  _g(
    'autodetect',
    '자동 감지 / 자동으로 감지하다',
    structureKo: 'auto(자동) + detect(감지) = 자동으로 감지하다',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'detect', 'role': 'root', 'meaning_ko': '감지하다'},
    ],
    syns: [('sense', '감지하다'), ('recognize', '인식하다')],
    ants: [('miss', '놓치다'), ('overlook', '간과하다')],
    ex: 'The camera autodetects faces in group photos.',
    exampleKo: '카메라는 단체 사진에서 얼굴을 자동으로 감지한다.',
  ),
  _g(
    'autosave',
    '자동 저장 / 자동으로 저장되다',
    structureKo: 'auto(자동) + save(저장) = 자동 저장',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'save', 'role': 'root', 'meaning_ko': '저장하다'},
    ],
    syns: [('backup', '백업'), ('store', '저장하다')],
    ants: [('lose data', '데이터 손실'), ('delete', '삭제')],
    ex: 'The editor autosaves your essay every thirty seconds.',
    exampleKo: '편집기는 30초마다 에세이를 자동 저장한다.',
  ),
  _g(
    'autoreply',
    '자동 응답 / 자동으로 답장하다',
    structureKo: 'auto(자동) + reply(답장) = 자동 응답',
    parts: [
      {'form': 'auto', 'role': 'prefix', 'meaning_ko': '자동'},
      {'form': 'reply', 'role': 'root', 'meaning_ko': '답장하다'},
    ],
    syns: [('auto response', '자동 응답'), ('out-of-office', '부재중 답장')],
    ants: [('manual reply', '직접 답장'), ('silence', '묵답')],
    ex: 'Set an autoreply when you are on vacation.',
    exampleKo: '휴가 중일 때 자동 응답을 설정하세요.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'automatic': _ClozeCfg(
    blank: 'automatic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'automatic'},
  ),
  'automobile': _ClozeCfg(
    blank: 'automobile',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'automobile'},
  ),
  'autobiography': _ClozeCfg(
    blank: 'autobiography',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'autobiography'},
  ),
  'autograph': _ClozeCfg(
    blank: 'autograph',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'autographs', 'past': 'autographed'},
  ),
  'autonomy': _ClozeCfg(
    blank: 'autonomy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'autonomy'},
  ),
  'automate': _ClozeCfg(
    blank: 'automate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'automates', 'past': 'automated'},
  ),
  'autonomous': _ClozeCfg(
    blank: 'autonomous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'autonomous'},
  ),
  'autopilot': _ClozeCfg(
    blank: 'autopilot',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'autopilot'},
  ),
  'autopsy': _ClozeCfg(
    blank: 'autopsy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'autopsy'},
  ),
  'automotive': _ClozeCfg(
    blank: 'automotive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'automotive'},
  ),
  'autostart': _ClozeCfg(
    blank: 'autostart',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'autostarts', 'past': 'autostarted'},
  ),
  'autoload': _ClozeCfg(
    blank: 'autoload',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'autoloads', 'past': 'autoloaded'},
  ),
  'autofill': _ClozeCfg(
    blank: 'autofill',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'autofills', 'past': 'autofilled'},
  ),
  'autoplay': _ClozeCfg(
    blank: 'autoplay',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'autoplays', 'past': 'autoplayed'},
  ),
  'autocorrect': _ClozeCfg(
    blank: 'autocorrect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'autocorrects', 'past': 'autocorrected'},
  ),
  'autodetect': _ClozeCfg(
    blank: 'autodetects',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'autodetects', 'past': 'autodetected'},
  ),
  'autosave': _ClozeCfg(
    blank: 'autosaves',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'autosaves', 'past': 'autosaved'},
  ),
  'autoreply': _ClozeCfg(
    blank: 'autoreply',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'autoreplies', 'past': 'autoreplied'},
  ),
};