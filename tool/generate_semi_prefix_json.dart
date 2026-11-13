// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 semi- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 semi- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'semi-',
      'meaning_ko': '반, 절반 / 부분적으로',
      'note_ko':
          "semi-는 'half / partly'의 뜻으로, "
          'circle→semicircle(반원), final→semifinal(준결승), colon→semicolon(반쌍점)처럼 '
          '완전하지 않고 절반이거나 부분적인 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_semi',
        'grade': 'middle',
        'name_ko': 'semi- 접두어',
        'name_en': 'Prefix semi-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_semi_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} semi- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'semicircle',
  'semifinal',
  'semicolon',
  'semiconductor',
  'semitone',
  'semitrailer',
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
    'semicircle',
    '반원',
    structureKo: 'semi(반) + circle(원) = 반원',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반, 절반'},
      {'form': 'circle', 'role': 'root', 'meaning_ko': '원'},
    ],
    syns: [('half circle', '반원'), ('arc', '호')],
    ants: [('full circle', '완전한 원')],
    ex: 'Draw a semicircle above the doorway as a decoration.',
    exampleKo: '문 위에 장식으로 반원을 그리세요.',
  ),
  _g(
    'semicircular',
    '반원형의',
    structureKo: 'semi(반) + circular(원형의) = 반원형의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'circular', 'role': 'root', 'meaning_ko': '원형의'},
    ],
    syns: [('half-round', '반원형의'), ('curved', '곡선의')],
    ants: [('straight', '직선의'), ('angular', '각진')],
    ex: 'The semicircular window let in soft afternoon light.',
    exampleKo: '반원형 창문이 부드러운 오후 햇빛을 들여왔다.',
  ),
  _g(
    'semifinal',
    '준결승',
    structureKo: 'semi(반) + final(결승) = 결승 직전 = 준결승',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반, 직전'},
      {'form': 'final', 'role': 'root', 'meaning_ko': '결승'},
    ],
    syns: [('semi-final round', '준결승전'), ('penultimate match', '결승 직전 경기')],
    ants: [('final', '결승'), ('opening round', '예선')],
    ex: 'Our team reached the semifinal after a close game.',
    exampleKo: '우리 팀은 접전 끝에 준결승에 진출했다.',
  ),
  _g(
    'semicolon',
    '세미콜론(;) , 반쌍점',
    structureKo: 'semi(반) + colon(쌍점) = 반쌍점 = 세미콜론',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'colon', 'role': 'root', 'meaning_ko': '쌍점(:)'},
    ],
    syns: [('punctuation mark', '구두점')],
    ants: [('comma', '쉼표'), ('period', '마침표')],
    ex: 'Use a semicolon to join two related sentences.',
    exampleKo: '관련 있는 두 문장을 이을 때 세미콜론을 사용하세요.',
  ),
  _g(
    'semiannual',
    '반년마다의, 연 2회의',
    structureKo: 'semi(반) + annual(매년의) = 반년마다 = 연 2회의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'annual', 'role': 'root', 'meaning_ko': '매년의'},
    ],
    syns: [('twice a year', '연 2회'), ('biannual', '반기마다의')],
    ants: [('annual', '연 1회의'), ('monthly', '매월의')],
    ex: 'The club publishes a semiannual newsletter in June and December.',
    exampleKo: '그 동아리는 6월과 12월에 반기 소식지를 발행한다.',
  ),
  _g(
    'semitransparent',
    '반투명한',
    structureKo: 'semi(반) + transparent(투명한) = 반투명한',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반, 부분적으로'},
      {'form': 'transparent', 'role': 'root', 'meaning_ko': '투명한'},
    ],
    syns: [('translucent', '반투명한'), ('see-through partly', '부분적으로 비치는')],
    ants: [('opaque', '불투명한'), ('transparent', '완전히 투명한')],
    ex: 'The semitransparent curtain softens the morning sunlight.',
    exampleKo: '반투명 커튼이 아침 햇빛을 부드럽게 만든다.',
  ),
  _g(
    'semiconscious',
    '반의식적인, 몽롱한',
    structureKo: 'semi(반) + conscious(의식하는) = 반쯤 의식하는',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'conscious', 'role': 'root', 'meaning_ko': '의식하는'},
    ],
    syns: [('drowsy', '몽롱한'), ('half-awake', '반쯤 깨어 있는')],
    ants: [('fully conscious', '완전히 의식하는'), ('alert', '정신이 드는')],
    ex: 'He was semiconscious after waking from a deep nap.',
    exampleKo: '깊은 낮잠에서 깨어난 그는 반의식 상태였다.',
  ),
  _g(
    'semidetached',
    '겹집의(한쪽 벽을 공유하는)',
    structureKo: 'semi(반) + detached(분리된) = 완전히 떨어지지 않은 = 겹집의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반, 부분적으로'},
      {'form': 'detached', 'role': 'root', 'meaning_ko': '분리된'},
    ],
    syns: [('duplex', '연립의'), ('shared-wall house', '벽 공유 주택')],
    ants: [('detached', '단독의'), ('apartment', '아파트')],
    ex: 'They live in a semidetached house with a small garden.',
    exampleKo: '그들은 작은 정원이 있는 겹집에 산다.',
  ),
  _g(
    'semiskilled',
    '준숙련의',
    structureKo: 'semi(반) + skilled(숙련된) = 반쯤 숙련된 = 준숙련의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'skilled', 'role': 'root', 'meaning_ko': '숙련된'},
    ],
    syns: [('partly trained', '부분 훈련된'), ('intermediate', '중급의')],
    ants: [('skilled', '숙련된'), ('unskilled', '미숙련의')],
    ex: 'Semiskilled workers operate basic factory machines.',
    exampleKo: '준숙련 노동자들이 기본 공장 기계를 조작한다.',
  ),
  _g(
    'semisweet',
    '준단맛의, 약간 단맛의',
    structureKo: 'semi(반) + sweet(단) = 반쯤 단 = 준단맛의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'sweet', 'role': 'root', 'meaning_ko': '단맛의'},
    ],
    syns: [('lightly sweet', '약간 단'), ('medium sweet', '중간 단맛')],
    ants: [('bittersweet', '쓴맛 섞인'), ('very sweet', '매우 단')],
    ex: 'She baked semisweet chocolate cookies for the class.',
    exampleKo: '그녀는 반에 준단맛 초콜릿 쿠키를 구웠다.',
  ),
  _g(
    'semiprecious',
    '준보석의',
    structureKo: 'semi(반) + precious(귀한) = 완전히 귀하지 않은 = 준보석의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반, 부분적으로'},
      {'form': 'precious', 'role': 'root', 'meaning_ko': '귀한, 보석'},
    ],
    syns: [('semi-precious stone', '준보석'), ('ornamental stone', '장식용 돌')],
    ants: [('precious', '귀보석의'), ('diamond', '다이아몬드')],
    ex: 'The ring has a semiprecious amethyst stone.',
    exampleKo: '그 반지에는 준보석 자수정이 박혀 있다.',
  ),
  _g(
    'semiconductor',
    '반도체',
    structureKo: 'semi(반) + conductor(전도체) = 반쯤 전도하는 = 반도체',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'conductor', 'role': 'root', 'meaning_ko': '전도체'},
    ],
    syns: [('chip material', '칩 재료'), ('silicon device', '실리콘 소자')],
    ants: [('conductor', '도체'), ('insulator', '절연체')],
    ex: 'Smartphones rely on advanced semiconductor chips.',
    exampleKo: '스마트폰은 첨단 반도체 칩에 의존한다.',
  ),
  _g(
    'semitone',
    '반음',
    structureKo: 'semi(반) + tone(음) = 반음',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'tone', 'role': 'root', 'meaning_ko': '음, 음정'},
    ],
    syns: [('half step', '반음계'), ('half tone', '반음')],
    ants: [('whole tone', '온음'), ('octave', '8도')],
    ex: 'Moving up one semitone changes the pitch slightly.',
    exampleKo: '반음만큼 올리면 음높이가 조금 변한다.',
  ),
  _g(
    'semiarid',
    '반건조의',
    structureKo: 'semi(반) + arid(건조한) = 반쯤 건조한 = 반건조의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'arid', 'role': 'root', 'meaning_ko': '건조한'},
    ],
    syns: [('dry', '건조한'), ('semi-desert', '반사막의')],
    ants: [('humid', '습한'), ('rainy', '비가 많은')],
    ex: 'Cacti grow well in semiarid regions.',
    exampleKo: '선인장은 반건조 지역에서 잘 자란다.',
  ),
  _g(
    'semiautomatic',
    '반자동의',
    structureKo: 'semi(반) + automatic(자동의) = 반자동의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'automatic', 'role': 'root', 'meaning_ko': '자동의'},
    ],
    syns: [('partly automatic', '부분 자동'), ('assisted', '보조되는')],
    ants: [('manual', '수동의'), ('fully automatic', '완전 자동')],
    ex: 'The semiautomatic door opens when it senses motion.',
    exampleKo: '반자동 문은 움직임을 감지하면 열린다.',
  ),
  _g(
    'semiofficial',
    '준공식의',
    structureKo: 'semi(반) + official(공식의) = 반쯤 공식적인 = 준공식의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'official', 'role': 'root', 'meaning_ko': '공식의'},
    ],
    syns: [('partly official', '부분 공식'), ('informal official', '비공식 공식')],
    ants: [('official', '공식의'), ('unofficial', '비공식의')],
    ex: 'A semiofficial report confirmed the event date.',
    exampleKo: '준공식 보고서가 행사 날짜를 확인했다.',
  ),
  _g(
    'semiprofessional',
    '준프로의, 반프로의',
    structureKo: 'semi(반) + professional(전문가의) = 반쯤 전문가 = 준프로의',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반'},
      {'form': 'professional', 'role': 'root', 'meaning_ko': '전문가의'},
    ],
    syns: [('amateur-pro', '아마추어-프로 중간'), ('part-time pro', '부분 전문')],
    ants: [('professional', '프로의'), ('amateur', '아마추어의')],
    ex: 'He plays in a semiprofessional basketball league.',
    exampleKo: '그는 준프로 농구 리그에서 뛴다.',
  ),
  _g(
    'semitrailer',
    '세미 트레일러(대형 트럭 적재 트레일러)',
    structureKo: 'semi(반) + trailer(트레일러) = 트럭에 반쯤 연결된 = 세미 트레일러',
    parts: [
      {'form': 'semi', 'role': 'prefix', 'meaning_ko': '반, 부분 연결'},
      {'form': 'trailer', 'role': 'root', 'meaning_ko': '트레일러'},
    ],
    syns: [('big rig trailer', '대형 트레일러'), ('freight trailer', '화물 트레일러')],
    ants: [('small truck', '소형 트럭')],
    ex: 'A long semitrailer carried goods across the highway.',
    exampleKo: '긴 세미 트레일러가 고속도로를 가로질러 화물을 실어 나르고 있었다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'semicircle': _ClozeCfg(
    blank: 'semicircle',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'semicircle'},
  ),
  'semicircular': _ClozeCfg(
    blank: 'semicircular',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semicircular'},
  ),
  'semifinal': _ClozeCfg(
    blank: 'semifinal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'semifinal'},
  ),
  'semicolon': _ClozeCfg(
    blank: 'semicolon',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'semicolon'},
  ),
  'semiannual': _ClozeCfg(
    blank: 'semiannual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semiannual'},
  ),
  'semitransparent': _ClozeCfg(
    blank: 'semitransparent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semitransparent'},
  ),
  'semiconscious': _ClozeCfg(
    blank: 'semiconscious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semiconscious'},
  ),
  'semidetached': _ClozeCfg(
    blank: 'semidetached',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'semidetached'},
  ),
  'semiskilled': _ClozeCfg(
    blank: 'Semiskilled',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'semiskilled'},
  ),
  'semisweet': _ClozeCfg(
    blank: 'semisweet',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semisweet'},
  ),
  'semiprecious': _ClozeCfg(
    blank: 'semiprecious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semiprecious'},
  ),
  'semiconductor': _ClozeCfg(
    blank: 'semiconductor',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'semiconductor'},
  ),
  'semitone': _ClozeCfg(
    blank: 'semitone',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'semitone'},
  ),
  'semiarid': _ClozeCfg(
    blank: 'semiarid',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'semiarid'},
  ),
  'semiautomatic': _ClozeCfg(
    blank: 'semiautomatic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semiautomatic'},
  ),
  'semiofficial': _ClozeCfg(
    blank: 'semiofficial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semiofficial'},
  ),
  'semiprofessional': _ClozeCfg(
    blank: 'semiprofessional',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semiprofessional'},
  ),
  'semitrailer': _ClozeCfg(
    blank: 'semitrailer',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'semitrailer'},
  ),
};