// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ward 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'adverb',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -ward 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ward',
      'meaning_ko': '~쪽으로, ~을 향하여 (방향)',
      'note_ko':
          "-ward는 어근 뒤에 붙어 방향을 나타내는 부사·형용사를 만드는 접미어입니다. "
          'forward(앞쪽으로), upward(위쪽으로), homeward(집 방향으로)처럼 '
          '「어느 방향으로」 이동·향함을 꾸밉니다. '
          'eastward·westward처럼 동서남북 방향을 나타내기도 하고, '
          'afterward처럼 시간상 「이후에」의 뜻을 갖는 경우도 있습니다. '
          'leeward·windward처럼 바람 방향을 나타내는 항해·기상 용어도 있습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ward',
        'grade': 'middle',
        'name_ko': '-ward 접미어',
        'name_en': 'Suffix -ward',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adverb',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ward_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ward suffix groups to $path');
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
    'forward',
    '앞쪽으로, 앞으로',
    priority: 3,
    structureKo: 'for(앞) + ward(～쪽으로) = 앞쪽으로',
    parts: [
      {'form': 'for', 'role': 'root', 'meaning_ko': '앞'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('ahead', '앞으로'), ('onward', '나아가며')],
    ants: [('backward', '뒤쪽으로'), ('back', '뒤로')],
    ex: 'Please step forward when your name is called.',
    exampleKo: '이름이 불리면 앞으로 한 걸음 나오세요.',
  ),
  _g(
    'backward',
    '뒤쪽으로, 뒤로',
    priority: 3,
    structureKo: 'back(뒤) + ward(～쪽으로) = 뒤쪽으로',
    parts: [
      {'form': 'back', 'role': 'root', 'meaning_ko': '뒤'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('back', '뒤로'), ('rearward', '뒤쪽으로')],
    ants: [('forward', '앞쪽으로'), ('ahead', '앞으로')],
    ex: 'He glanced backward before crossing the narrow bridge.',
    exampleKo: '그는 좁은 다리를 건너기 전에 뒤를 돌아보았다.',
  ),
  _g(
    'upward',
    '위쪽으로, 위로',
    priority: 3,
    structureKo: 'up(위) + ward(～쪽으로) = 위쪽으로',
    parts: [
      {'form': 'up', 'role': 'root', 'meaning_ko': '위'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('up', '위로'), ('aloft', '공중으로')],
    ants: [('downward', '아래쪽으로'), ('down', '아래로')],
    ex: 'Balloons drifted upward into the clear afternoon sky.',
    exampleKo: '풍선이 맑은 오후 하늘 쪽으로 천천히 떠올랐다.',
  ),
  _g(
    'downward',
    '아래쪽으로, 아래로',
    priority: 3,
    structureKo: 'down(아래) + ward(～쪽으로) = 아래쪽으로',
    parts: [
      {'form': 'down', 'role': 'root', 'meaning_ko': '아래'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('down', '아래로'), ('downhill', '내리막으로')],
    ants: [('upward', '위쪽으로'), ('up', '위로')],
    ex: 'Rain ran downward along the classroom window glass.',
    exampleKo: '비가 교실 창문 유리를 따라 아래쪽으로 흘러내렸다.',
  ),
  _g(
    'onward',
    '앞으로 (계속), 나아가며',
    priority: 3,
    structureKo: 'on(앞으로) + ward(～쪽으로) = 앞으로 계속',
    parts: [
      {'form': 'on', 'role': 'root', 'meaning_ko': '앞으로'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('forward', '앞으로'), ('ahead', '나아가며')],
    ants: [('backward', '뒤쪽으로'), ('back', '뒤로')],
    ex: 'They marched onward despite the cold mountain wind.',
    exampleKo: '그들은 차가운 산바람에도 앞으로 계속 행진했다.',
  ),
  _g(
    'outward',
    '밖쪽으로, 외부로',
    priority: 3,
    structureKo: 'out(밖) + ward(～쪽으로) = 밖쪽으로',
    parts: [
      {'form': 'out', 'role': 'root', 'meaning_ko': '밖'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('outside', '밖으로'), ('externally', '외부로')],
    ants: [('inward', '안쪽으로'), ('inside', '안으로')],
    ex: 'The doors swung outward into the sunny school courtyard.',
    exampleKo: '문이 햇살 가득한 학교 마당 쪽으로 밖으로 열렸다.',
  ),
  _g(
    'inward',
    '안쪽으로, 내부로',
    priority: 2,
    structureKo: 'in(안) + ward(～쪽으로) = 안쪽으로',
    parts: [
      {'form': 'in', 'role': 'root', 'meaning_ko': '안'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('inside', '안으로'), ('internally', '내부로')],
    ants: [('outward', '밖쪽으로'), ('outside', '밖으로')],
    ex: 'She turned inward to reflect after the debate ended.',
    exampleKo: '그녀는 토론이 끝난 뒤 내면을 돌아보며 생각했다.',
  ),
  _g(
    'homeward',
    '집 방향으로, 고향으로',
    priority: 2,
    structureKo: 'home(집) + ward(～쪽으로) = 집 방향으로',
    parts: [
      {'form': 'home', 'role': 'root', 'meaning_ko': '집'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('homewards', '집으로'), ('home', '집으로')],
    ants: [('away', '멀리'), ('outward', '밖으로')],
    ex: 'The hikers started homeward before the trail grew dark.',
    exampleKo: '등산객들은 길이 어두워지기 전에 집 방향으로 출발했다.',
  ),
  _g(
    'eastward',
    '동쪽으로',
    priority: 2,
    structureKo: 'east(동쪽) + ward(～쪽으로) = 동쪽으로',
    parts: [
      {'form': 'east', 'role': 'root', 'meaning_ko': '동쪽'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('east', '동쪽으로'), ('eastwards', '동쪽으로')],
    ants: [('westward', '서쪽으로'), ('west', '서쪽으로')],
    ex: 'The train headed eastward across the wide river bridge.',
    exampleKo: '기차가 넓은 강 다리를 건너 동쪽으로 향했다.',
  ),
  _g(
    'westward',
    '서쪽으로',
    priority: 2,
    structureKo: 'west(서쪽) + ward(～쪽으로) = 서쪽으로',
    parts: [
      {'form': 'west', 'role': 'root', 'meaning_ko': '서쪽'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('west', '서쪽으로'), ('westwards', '서쪽으로')],
    ants: [('eastward', '동쪽으로'), ('east', '동쪽으로')],
    ex: 'Migrating birds flew westward as the seasons slowly changed.',
    exampleKo: '철새들이 계절이 바뀌며 서쪽으로 날아갔다.',
  ),
  _g(
    'northward',
    '북쪽으로',
    priority: 2,
    structureKo: 'north(북쪽) + ward(～쪽으로) = 북쪽으로',
    parts: [
      {'form': 'north', 'role': 'root', 'meaning_ko': '북쪽'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('north', '북쪽으로'), ('northwards', '북쪽으로')],
    ants: [('southward', '남쪽으로'), ('south', '남쪽으로')],
    ex: 'Explorers moved northward through forests of tall pine trees.',
    exampleKo: '탐험가들이 키 큰 소나무 숲을 지나 북쪽으로 나아갔다.',
  ),
  _g(
    'southward',
    '남쪽으로',
    priority: 2,
    structureKo: 'south(남쪽) + ward(～쪽으로) = 남쪽으로',
    parts: [
      {'form': 'south', 'role': 'root', 'meaning_ko': '남쪽'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('south', '남쪽으로'), ('southwards', '남쪽으로')],
    ants: [('northward', '북쪽으로'), ('north', '북쪽으로')],
    ex: 'Warm winds blew southward across the open coastal plain.',
    exampleKo: '따뜻한 바람이 열린 해안 평원을 가로질러 남쪽으로 불었다.',
  ),
  _g(
    'afterward',
    '그 후에, 나중에',
    priority: 1,
    structureKo: 'after(이후) + ward(～쪽으로) = 그 후에',
    parts: [
      {'form': 'after', 'role': 'root', 'meaning_ko': '이후'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('afterwards', '그 후에'), ('later', '나중에')],
    ants: [('before', '전에'), ('previously', '이전에')],
    ex: 'We shared pizza afterward and talked about the game.',
    exampleKo: '우리는 그 후에 피자를 나눠 먹으며 경기 이야기를 했다.',
  ),
  _g(
    'skyward',
    '하늘 쪽으로, 하늘을 향해',
    priority: 1,
    structureKo: 'sky(하늘) + ward(～쪽으로) = 하늘 쪽으로',
    parts: [
      {'form': 'sky', 'role': 'root', 'meaning_ko': '하늘'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('upward', '위쪽으로'), ('aloft', '공중으로')],
    ants: [('downward', '아래쪽으로'), ('groundward', '땅 쪽으로')],
    ex: 'Fireworks shot skyward above the cheering festival crowd.',
    exampleKo: '불꽃놀이가 환호하는 축제 인파 위로 하늘 쪽으로 솟았다.',
  ),
  _g(
    'seaward',
    '바다 쪽으로, 바다를 향해',
    priority: 1,
    structureKo: 'sea(바다) + ward(～쪽으로) = 바다 쪽으로',
    parts: [
      {'form': 'sea', 'role': 'root', 'meaning_ko': '바다'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('seawards', '바다 쪽으로'), ('offshore', '해상으로')],
    ants: [('landward', '육지 쪽으로'), ('shoreward', '해안 쪽으로')],
    ex: 'Fishing boats sailed seaward at dawn from the quiet harbor.',
    exampleKo: '고기잡이 배들이 새벽에 조용한 항구에서 바다 쪽으로 출항했다.',
  ),
  _g(
    'toward',
    '~쪽으로, ~을 향해',
    priority: 1,
    structureKo: 'to(～로) + ward(～쪽으로) = ~쪽으로',
    parts: [
      {'form': 'to', 'role': 'root', 'meaning_ko': '～로'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('towards', '~쪽으로')],
    ants: [('away', '멀리'), ('from', '~에서')],
    ex: 'Walk toward the main gate and turn left at the library.',
    exampleKo: '정문 쪽으로 걸어가서 도서관에서 왼쪽으로 도세요.',
  ),
  _g(
    'leeward',
    '바람을 피한 쪽으로, 바람 막이 쪽',
    priority: 1,
    structureKo: 'lee(바람막이) + ward(～쪽으로) = 바람을 피한 쪽',
    parts: [
      {'form': 'lee', 'role': 'root', 'meaning_ko': '바람막이'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('downwind', '풍하 쪽으로'), ('sheltered', '바람 막은')],
    ants: [('windward', '바람 맞는 쪽'), ('upwind', '풍상 쪽으로')],
    ex: 'Campers rested on the leeward side of the rocky hill.',
    exampleKo: '캠퍼들이 바위 언덕의 바람을 피한 쪽에서 쉬었다.',
  ),
  _g(
    'windward',
    '바람 맞는 쪽으로, 풍상 쪽',
    priority: 1,
    structureKo: 'wind(바람) + ward(～쪽으로) = 바람 맞는 쪽',
    parts: [
      {'form': 'wind', 'role': 'root', 'meaning_ko': '바람'},
      {'form': 'ward', 'role': 'suffix', 'meaning_ko': '～쪽으로'},
    ],
    syns: [('upwind', '풍상 쪽으로'), ('exposed', '바람 드는')],
    ants: [('leeward', '바람 피한 쪽'), ('downwind', '풍하 쪽으로')],
    ex: 'Strong gusts struck the windward face of the lighthouse.',
    exampleKo: '강한 돌풍이 등대의 바람 맞는 면을 세게 때렸다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'forward': _ClozeCfg(
    blank: 'forward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'forward'},
  ),
  'backward': _ClozeCfg(
    blank: 'backward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'backward'},
  ),
  'upward': _ClozeCfg(
    blank: 'upward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'upward'},
  ),
  'downward': _ClozeCfg(
    blank: 'downward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'downward'},
  ),
  'onward': _ClozeCfg(
    blank: 'onward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'onward'},
  ),
  'outward': _ClozeCfg(
    blank: 'outward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'outward'},
  ),
  'inward': _ClozeCfg(
    blank: 'inward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inward'},
  ),
  'homeward': _ClozeCfg(
    blank: 'homeward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'homeward'},
  ),
  'eastward': _ClozeCfg(
    blank: 'eastward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'eastward'},
  ),
  'westward': _ClozeCfg(
    blank: 'westward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'westward'},
  ),
  'northward': _ClozeCfg(
    blank: 'northward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'northward'},
  ),
  'southward': _ClozeCfg(
    blank: 'southward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'southward'},
  ),
  'afterward': _ClozeCfg(
    blank: 'afterward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'afterward'},
  ),
  'skyward': _ClozeCfg(
    blank: 'skyward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'skyward'},
  ),
  'seaward': _ClozeCfg(
    blank: 'seaward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'seaward'},
  ),
  'toward': _ClozeCfg(
    blank: 'toward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'toward'},
  ),
  'leeward': _ClozeCfg(
    blank: 'leeward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'leeward'},
  ),
  'windward': _ClozeCfg(
    blank: 'windward',
    agreement: {
      'word_class': 'adverb',
      'usage': 'modifier',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'windward'},
  ),
};