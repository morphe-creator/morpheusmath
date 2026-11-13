// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 tele- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 tele- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'tele-',
      'meaning_ko': '멀리, 원거리의',
      'note_ko':
          "tele-는 그리스어 tele(멀리)에서 왔으며 'far / distant'의 뜻으로, "
          'phone→telephone(멀리서 듣다), vision→television(멀리서 보다), '
          'scope→telescope(멀리를 보다)처럼 거리를 넘어 전달·관찰함을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_tele',
        'grade': 'middle',
        'name_ko': 'tele- 접두어',
        'name_en': 'Prefix tele-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_tele_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} tele- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'telephone',
  'television',
  'telescope',
  'telegram',
  'telegraph',
  'telepathy',
  'teleportation',
  'telemedicine',
  'teleconference',
  'telecommunication',
  'telemetry',
  'teleprompter',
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
    'telephone',
    '전화',
    structureKo: 'tele(멀리) + phone(소리) = 멀리서 소리를 전하는 = 전화',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'phone', 'role': 'root', 'meaning_ko': '소리'},
    ],
    syns: [('phone', '전화'), ('call device', '통화 기기')],
    ants: [('face-to-face talk', '대면 대화'), ('letter only', '편지만')],
    ex: 'Please answer the telephone before it rings twice.',
    exampleKo: '전화가 두 번 울리기 전에 받으세요.',
  ),
  _g(
    'television',
    '텔레비전, TV',
    structureKo: 'tele(멀리) + vision(보다) = 멀리서 보는 기기 = 텔레비전',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'vision', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('TV', 'TV'), ('broadcast screen', '방송 화면')],
    ants: [('radio only', '라디오만'), ('print media', '인쇄 매체')],
    ex: 'We watched the news on television after dinner.',
    exampleKo: '우리는 저녁 식사 후 텔레비전으로 뉴스를 봤다.',
  ),
  _g(
    'telescope',
    '망원경',
    structureKo: 'tele(멀리) + scope(보다) = 멀리를 보는 기구 = 망원경',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'scope', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('stargazing tool', '별 관측 기구'), ('optical instrument', '광학 기구')],
    ants: [('microscope', '현미경'), ('naked eye', '육안')],
    ex: 'Astronomers aimed the telescope at Jupiter last night.',
    exampleKo: '천문학자들은 어젯밤 망원경을 목성에 맞췄다.',
  ),
  _g(
    'telegram',
    '전보',
    structureKo: 'tele(멀리) + gram(보내다, 글) = 멀리 보내는 글 = 전보',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'gram', 'role': 'root', 'meaning_ko': '글, 보내다'},
    ],
    syns: [('wire message', '전신 메시지'), ('short dispatch', '짧은 통신')],
    ants: [('long letter', '긴 편지'), ('face-to-face note', '대면 전달')],
    ex: 'Grandpa once sent a telegram to announce his arrival.',
    exampleKo: '할아버지는 도착 소식을 전보로 보내신 적이 있다.',
  ),
  _g(
    'telegraph',
    '전신, 전신기',
    structureKo: 'tele(멀리) + graph(쓰다) = 멀리 글을 전하는 = 전신',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'graph', 'role': 'root', 'meaning_ko': '쓰다, 기록'},
    ],
    syns: [('wire system', '전신 체계'), ('Morse device', '모스 전신기')],
    ants: [('modern internet', '현대 인터넷'), ('oral message', '구두 전달')],
    ex: 'The museum shows an old telegraph that used Morse code.',
    exampleKo: '박물관에는 모스 부호를 쓰던 옛 전신기가 전시되어 있다.',
  ),
  _g(
    'telepathy',
    '텔레파시, 초감각적 전달',
    structureKo: 'tele(멀리) + pathy(느끼다) = 멀리서 마음을 느끼는 = 텔레파시',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'pathy', 'role': 'root', 'meaning_ko': '느끼다, 감정'},
    ],
    syns: [('mind reading', '독심술'), ('thought transfer', '생각 전달')],
    ants: [('spoken words', '말로 전달'), ('written note', '글로 전달')],
    ex: 'The fantasy novel describes telepathy between twin sisters.',
    exampleKo: '그 판타지 소설은 쌍둥이 자매 사이의 텔레파시를 묘사한다.',
  ),
  _g(
    'teleportation',
    '순간이동, 원거리 이동',
    structureKo: 'tele(멀리) + port(나르다) + ation = 멀리 순간 이동',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'port', 'role': 'root', 'meaning_ko': '나르다, 옮기다'},
      {'form': 'ation', 'role': 'suffix', 'meaning_ko': '~하는 것'},
    ],
    syns: [('instant travel', '즉시 이동'), ('beam transport', '빔 이동')],
    ants: [('walking', '걷기'), ('slow journey', '느린 여행')],
    ex: 'Science fiction heroes use teleportation to escape danger.',
    exampleKo: 'SF 영웅들은 위험에서 벗어나기 위해 순간이동을 쓴다.',
  ),
  _g(
    'telemedicine',
    '원격 의료, 텔레메디슨',
    structureKo: 'tele(멀리) + medicine(의학) = 멀리서 하는 의료',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'medicine', 'role': 'root', 'meaning_ko': '의학, 치료'},
    ],
    syns: [('remote care', '원격 진료'), ('online clinic', '온라인 진료')],
    ants: [('in-person visit', '대면 진료'), ('hospital only', '병원만')],
    ex: 'Telemedicine lets patients talk with doctors by video.',
    exampleKo: '원격 의료로 환자는 영상으로 의사와 상담할 수 있다.',
  ),
  _g(
    'teleconference',
    '원격 회의, 화상 회의',
    structureKo: 'tele(멀리) + conference(회의) = 멀리서 하는 회의',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'conference', 'role': 'root', 'meaning_ko': '회의'},
    ],
    syns: [('video meeting', '화상 회의'), ('remote call', '원격 통화')],
    ants: [('in-room meeting', '대면 회의'), ('solo work', '혼자 작업')],
    ex: 'Our team joined a teleconference with partners in Seoul.',
    exampleKo: '우리 팀은 서울 파트너와 원격 회의에 참여했다.',
  ),
  _g(
    'telecommunication',
    '원거리 통신, 텔레커뮤니케이션',
    structureKo: 'tele(멀리) + communication(통신) = 멀리 통신',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'communication', 'role': 'root', 'meaning_ko': '통신, 소통'},
    ],
    syns: [('long-distance comms', '장거리 통신'), ('network service', '망 서비스')],
    ants: [('local chat', '근거리 대화'), ('face-to-face only', '대면만')],
    ex: 'Telecommunication satellites connect remote villages to the internet.',
    exampleKo: '원거리 통신 위성이 외딴 마을을 인터넷에 연결한다.',
  ),
  _g(
    'telemetry',
    '원격 측정, 텔레메트리',
    structureKo: 'tele(멀리) + metry(측정) = 멀리서 데이터를 재는 것',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'metry', 'role': 'root', 'meaning_ko': '측정'},
    ],
    syns: [('remote sensing', '원격 감지'), ('data transmission', '데이터 전송')],
    ants: [('manual reading', '직접 읽기'), ('local gauge', '현장 계기')],
    ex: 'Spacecraft send telemetry about temperature and speed to Earth.',
    exampleKo: '우주선은 온도와 속도 원격 측정 데이터를 지구로 보낸다.',
  ),
  _g(
    'teleprompter',
    '텔레프롬프터, 대본 표시기',
    structureKo: 'tele(멀리) + prompter(알려 주는) = 멀리서 글을 보여 주는 장치',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'prompter', 'role': 'root', 'meaning_ko': '알려 주는 사람·장치'},
    ],
    syns: [('script display', '대본 표시'), ('cue screen', '큐 화면')],
    ants: [('memorized speech', '암기 연설'), ('paper notes', '종이 메모')],
    ex: 'The anchor read the script from a teleprompter on camera.',
    exampleKo: '앵커는 카메라 앞 텔레프롬프터에서 대본을 읽었다.',
  ),
  _g(
    'televised',
    'TV로 방송된',
    structureKo: 'tele(멀리) + vis(보다) + ed = TV로 방송된',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'vis', 'role': 'root', 'meaning_ko': '보다'},
      {'form': 'ed', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('broadcast', '방송된'), ('on air', '방송 중인')],
    ants: [('unbroadcast', '방송 안 된'), ('private only', '비공개만')],
    ex: 'The televised debate reached millions of viewers nationwide.',
    exampleKo: 'TV로 방송된 토론은 전국 수백만 시청자에게 전달됐다.',
  ),
  _g(
    'telephonic',
    '전화의, 전화로 하는',
    structureKo: 'tele(멀리) + phon(소리) + ic = 전화의',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'phon', 'role': 'root', 'meaning_ko': '소리'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('phone-based', '전화 기반'), ('call-related', '통화 관련')],
    ants: [('in-person', '대면의'), ('written only', '서면 전용')],
    ex: 'We completed a telephonic interview before the onsite visit.',
    exampleKo: '현장 방문 전에 전화 인터뷰를 마쳤다.',
  ),
  _g(
    'telescopic',
    '망원경의, 신축식의',
    structureKo: 'tele(멀리) + scop(보다) + ic = 멀리 보는, 신축식의',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'scop', 'role': 'root', 'meaning_ko': '보다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('extendable', '늘릴 수 있는'), ('long-range view', '원거리 시야')],
    ants: [('fixed-length', '고정 길이'), ('microscopic', '현미경의')],
    ex: 'A telescopic antenna can pull out for better reception.',
    exampleKo: '신축식 안테나를 당기면 수신이 더 좋아진다.',
  ),
  _g(
    'telepathic',
    '텔레파시의, 마음으로 전하는',
    structureKo: 'tele(멀리) + path(느끼다) + ic = 텔레파시의',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'path', 'role': 'root', 'meaning_ko': '느끼다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('mind-to-mind', '마음 대 마음'), ('psychic', '초능력의')],
    ants: [('verbal', '말로 하는'), ('visible signal', '눈에 보이는 신호')],
    ex: 'The comic hero has a telepathic link with his mentor.',
    exampleKo: '그 만화 영웅은 멘토와 텔레파시적 연결을 갖고 있다.',
  ),
  _g(
    'telegraphic',
    '전신의, 간결한',
    structureKo: 'tele(멀리) + graph(쓰다) + ic = 전신의, 짧게 쓴',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'graph', 'role': 'root', 'meaning_ko': '쓰다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('brief', '간결한'), ('wire-style', '전신식의')],
    ants: [('wordy', '장황한'), ('lengthy', '긴')],
    ex: 'Her telegraphic reply was only three short words.',
    exampleKo: '그녀의 간결한 답장은 짧은 세 단어였다.',
  ),
  _g(
    'televisual',
    'TV의, 텔레비전 방송의',
    structureKo: 'tele(멀리) + vis(보다) + ual = TV의',
    parts: [
      {'form': 'tele', 'role': 'prefix', 'meaning_ko': '멀리'},
      {'form': 'vis', 'role': 'root', 'meaning_ko': '보다'},
      {'form': 'ual', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('TV-related', 'TV 관련'), ('screen broadcast', '화면 방송')],
    ants: [('audio-only', '음성만'), ('print-based', '인쇄 기반')],
    ex: 'The director studied televisual framing for live sports.',
    exampleKo: '그 감독은 생중계 스포츠의 TV 화면 구성을 연구했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'telephone': _ClozeCfg(
    blank: 'telephone',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'telephone'},
  ),
  'television': _ClozeCfg(
    blank: 'television',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'television'},
  ),
  'telescope': _ClozeCfg(
    blank: 'telescope',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'telescope'},
  ),
  'telegram': _ClozeCfg(
    blank: 'telegram',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telegram'},
  ),
  'telegraph': _ClozeCfg(
    blank: 'telegraph',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telegraph'},
  ),
  'telepathy': _ClozeCfg(
    blank: 'telepathy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telepathy'},
  ),
  'teleportation': _ClozeCfg(
    blank: 'teleportation',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'teleportation'},
  ),
  'telemedicine': _ClozeCfg(
    blank: 'Telemedicine',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telemedicine'},
  ),
  'teleconference': _ClozeCfg(
    blank: 'teleconference',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'teleconference'},
  ),
  'telecommunication': _ClozeCfg(
    blank: 'Telecommunication',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telecommunication'},
  ),
  'telemetry': _ClozeCfg(
    blank: 'telemetry',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telemetry'},
  ),
  'teleprompter': _ClozeCfg(
    blank: 'teleprompter',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'teleprompter'},
  ),
  'televised': _ClozeCfg(
    blank: 'televised',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'televised'},
  ),
  'telephonic': _ClozeCfg(
    blank: 'telephonic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'telephonic'},
  ),
  'telescopic': _ClozeCfg(
    blank: 'telescopic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telescopic'},
  ),
  'telepathic': _ClozeCfg(
    blank: 'telepathic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telepathic'},
  ),
  'telegraphic': _ClozeCfg(
    blank: 'telegraphic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'telegraphic'},
  ),
  'televisual': _ClozeCfg(
    blank: 'televisual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'televisual'},
  ),
};