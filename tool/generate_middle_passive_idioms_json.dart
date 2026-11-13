// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 수동태 숙어 (be + 과거분사 + 전치사) JSON 생성.
/// 전치사 단어장 다음에 배치. 테마당 15표현.
/// 실행: dart run tool/generate_middle_passive_idioms_json.dart
void main() {
  final themes = [
    _theme(
      id: 'middle_passive_with',
      nameKo: '수동 숙어 1',
      nameEn: 'Passive Idioms 1',
      subtitleKo: 'be + 과거분사 + with (상태·도구)',
      subtitleEn: 'be + p.p. + with',
      usage: 'with',
      items: _withItems,
    ),
    _theme(
      id: 'middle_passive_in_for_at',
      nameKo: '수동 숙어 2',
      nameEn: 'Passive Idioms 2',
      subtitleKo: 'be + 과거분사 + in/for/at',
      subtitleEn: 'be + p.p. + in / for / at',
      usage: 'in_for_at',
      items: _inForAtItems,
    ),
    _theme(
      id: 'middle_passive_of_to_on',
      nameKo: '수동 숙어 3',
      nameEn: 'Passive Idioms 3',
      subtitleKo: 'be + 과거분사 + of/to/on/as',
      subtitleEn: 'be + p.p. + of / to / on / as',
      usage: 'of_to_on',
      items: _ofToOnItems,
    ),
  ];

  for (final t in themes) {
    final n = (t['words'] as List).length;
    if (n < 15) {
      stderr.writeln('Theme ${t['id']} has only $n items (need ≥15)');
      exit(1);
    }
  }

  final json = {
    'description':
        '중등 수동태 숙어 — be + 과거분사 + 전치사 (전치사 단어장 다음 · 예문 빈칸·필기)',
    'themes': themes,
  };

  const path = 'assets/words/middle_passive_idioms.json';
  File(path).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(json),
  );
  final total = themes.fold<int>(
    0,
    (s, t) => s + (t['words'] as List).length,
  );
  print('Wrote $path ($total expressions in ${themes.length} themes)');
}

Map<String, dynamic> _theme({
  required String id,
  required String nameKo,
  required String nameEn,
  required String subtitleKo,
  required String subtitleEn,
  required String usage,
  required List<_Item> items,
}) {
  final words = <Map<String, dynamic>>[];
  final groups = <Map<String, dynamic>>[];
  for (final it in items) {
    words.add({
      'en': it.en,
      'ko': it.ko,
      'pos': 'phrase',
      'priority': it.priority,
      'example_en': it.exampleEn,
      'example_ko': it.exampleKo,
    });
    groups.add({
      'essential': {
        'en': it.en,
        'ko': it.ko,
        'priority': it.priority,
        'pos': 'phrase',
      },
      'mainExample': it.exampleEn,
      'example_ko': it.exampleKo,
      'synonyms': it.synonyms
          .map((s) => {'en': s.$1, 'ko': s.$2, 'example': s.$3})
          .toList(),
      'antonyms': it.antonyms
          .map((s) => {'en': s.$1, 'ko': s.$2, 'example': s.$3})
          .toList(),
      'difference': it.difference,
      'cloze': {
        'sentence': it.clozeSentence,
        'blank_form': it.en,
        'example_ko': it.exampleKo,
        'agreement': {
          'word_class': 'adjective',
          'usage': 'participle',
          'tense': it.tense,
          'person': 'third',
          'number': 'singular',
        },
        'verb_forms': {
          'base': it.en,
          'past': it.en,
        },
      },
    });
  }
  return {
    'id': id,
    'grade': 'middle',
    'pos': 'phrase',
    'name_ko': nameKo,
    'name_en': nameEn,
    'subtitle_ko': subtitleKo,
    'subtitle_en': subtitleEn,
    'quiz_type': 'cloze_handwriting',
    'default_pos': 'phrase',
    'words': words,
    'groups': groups,
  };
}

class _Item {
  const _Item({
    required this.en,
    required this.ko,
    required this.exampleEn,
    required this.exampleKo,
    required this.clozeSentence,
    required this.difference,
    this.priority = 3,
    this.tense = 'past',
    this.synonyms = const [],
    this.antonyms = const [],
  });

  final String en;
  final String ko;
  final String exampleEn;
  final String exampleKo;
  final String clozeSentence;
  final String difference;
  final int priority;
  final String tense;
  final List<(String, String, String)> synonyms;
  final List<(String, String, String)> antonyms;
}

// ── 테마 1: with ────────────────────────────────────────────

final _withItems = <_Item>[
  _Item(
    en: 'covered with',
    ko: '~로 덮여 있다',
    exampleEn: 'The desk was covered with colorful stickers after art class.',
    exampleKo: '미술 수업 후 책상이 알록달록한 스티커로 덮여 있었다.',
    clozeSentence:
        'The desk was _____ colorful stickers after art class.',
    difference: 'be covered with: 표면이 ~로 덮임. filled with: 속이 ~로 가득 참.',
    synonyms: [
      ('coated with', '~로 코팅되다', 'The fries were coated with salt.'),
    ],
  ),
  _Item(
    en: 'filled with',
    ko: '~로 가득 차 있다',
    exampleEn: 'My backpack was filled with heavy textbooks and a snack.',
    exampleKo: '내 가방은 무거운 교과서와 간식으로 가득 차 있었다.',
    clozeSentence:
        'My backpack was _____ heavy textbooks and a snack.',
    difference: 'filled with: 내부가 참. covered with: 겉이 덮임.',
  ),
  _Item(
    en: 'packed with',
    ko: '~로 빽빽하다, 가득하다',
    exampleEn: 'The lunch box was packed with kimbap and fruit.',
    exampleKo: '도시락은 김밥과 과일로 빽빽했다.',
    clozeSentence: 'The lunch box was _____ kimbap and fruit.',
    difference: 'packed with: 아주 빽빽히 채움(강조). filled with: 일반적인 가득 참.',
  ),
  _Item(
    en: 'crowded with',
    ko: '~로 붐비다',
    exampleEn: 'The hallway was crowded with students before the first bell.',
    exampleKo: '첫 종 전에 복도가 학생들로 붐볐다.',
    clozeSentence:
        'The hallway was _____ students before the first bell.',
    difference: 'crowded with: 사람·사물이 많아 붐빔. filled with: 더 넓은 쓰임.',
  ),
  _Item(
    en: 'decorated with',
    ko: '~로 장식되어 있다',
    exampleEn: 'The classroom was decorated with balloons for the festival.',
    exampleKo: '교실이 축제용 풍선으로 장식되어 있었다.',
    clozeSentence:
        'The classroom was _____ balloons for the festival.',
    difference: 'decorated with: 꾸미다. covered with: 덮다(장식 의도 아님).',
  ),
  _Item(
    en: 'equipped with',
    ko: '~을 갖추고 있다',
    exampleEn: 'The new lab is equipped with microscopes and tablets.',
    exampleKo: '새 실험실은 현미경과 태블릿을 갖추고 있다.',
    clozeSentence:
        'The new lab is _____ microscopes and tablets.',
    difference: 'equipped with: 필요한 장비를 갖춤. armed with: 무기·도구를 들고 있음(비유도 가능).',
    tense: 'present',
  ),
  _Item(
    en: 'faced with',
    ko: '~에 직면하다',
    exampleEn: 'We were faced with a hard choice between two clubs.',
    exampleKo: '우리는 두 동아리 사이에서 어려운 선택에 직면했다.',
    clozeSentence:
        'We were _____ a hard choice between two clubs.',
    difference: 'faced with: 어려운 상황에 맞닥뜨림. charged with: 혐의를 받다/임무를 맡다.',
  ),
  _Item(
    en: 'satisfied with',
    ko: '~에 만족하다',
    exampleEn: 'She was satisfied with her score on the English quiz.',
    exampleKo: '그녀는 영어 퀴즈 점수에 만족했다.',
    clozeSentence:
        'She was _____ her score on the English quiz.',
    difference: 'satisfied with: 만족. pleased with: 기쁨·만족(더 감정 표현).',
    synonyms: [
      ('content with', '~에 만족하다', 'He seemed content with the simple meal.'),
    ],
  ),
  _Item(
    en: 'pleased with',
    ko: '~에 기뻐하다, 만족하다',
    exampleEn: 'My teacher was pleased with our teamwork on the project.',
    exampleKo: '선생님은 우리 프로젝트 팀워크에 기뻐하셨다.',
    clozeSentence:
        'My teacher was _____ our teamwork on the project.',
    difference: 'pleased with: 기쁘고 만족. bored with: 지루함(반대 감정).',
  ),
  _Item(
    en: 'bored with',
    ko: '~에 지루해하다',
    exampleEn: 'I got bored with the same game after three hours.',
    exampleKo: '세 시간 후 같은 게임에 지루해졌다.',
    clozeSentence:
        'I got _____ the same game after three hours.',
    difference: 'bored with: 질림. busy with: 바쁘게 매달림.',
  ),
  _Item(
    en: 'busy with',
    ko: '~로 바쁘다',
    exampleEn: 'Dad is busy with work emails even on Saturday.',
    exampleKo: '아빠는 토요일에도 업무 이메일로 바쁘시다.',
    clozeSentence:
        'Dad is _____ work emails even on Saturday.',
    difference: 'busy with: ~하느라 바쁨. connected with: ~와 관련됨.',
    tense: 'present',
  ),
  _Item(
    en: 'connected with',
    ko: '~와 관련되다, 연결되다',
    exampleEn: 'This story is connected with last week’s lesson on kindness.',
    exampleKo: '이 이야기는 지난주 친절 수업과 관련된다.',
    clozeSentence:
        'This story is _____ last week’s lesson on kindness.',
    difference: 'connected with: 연결·관련. associated with: 연상·결부.',
    tense: 'present',
  ),
  _Item(
    en: 'associated with',
    ko: '~와 연관되다',
    exampleEn: 'Spicy food is often associated with winter snacks in our club.',
    exampleKo: '매운 음식은 우리 동아리에서 겨울 간식과 자주 연관된다.',
    clozeSentence:
        'Spicy food is often _____ winter snacks in our club.',
    difference: 'associated with: 이미지·관계가 맺어짐. charged with: 법적 혐의/임무.',
    tense: 'present',
  ),
  _Item(
    en: 'charged with',
    ko: '(혐의로) 기소되다 / (임무를) 맡다',
    exampleEn: 'In the play, the hero was charged with protecting the village.',
    exampleKo: '연극에서 주인공은 마을을 지키는 임무를 맡았다.',
    clozeSentence:
        'In the play, the hero was _____ protecting the village.',
    difference: 'charged with: 혐의/임무. armed with: 무기·도구를 지님.',
    priority: 2,
  ),
  _Item(
    en: 'armed with',
    ko: '~을 갖추고, ~을 들고',
    exampleEn: 'I entered the exam room armed with a pencil and eraser.',
    exampleKo: '연필과 지우개를 갖추고 시험장에 들어갔다.',
    clozeSentence:
        'I entered the exam room _____ a pencil and eraser.',
    difference: 'armed with: (비유) 필요한 것을 들고. equipped with: 장비를 설치·보유.',
  ),
];

// ── 테마 2: in / for / at ────────────────────────────────────

final _inForAtItems = <_Item>[
  _Item(
    en: 'interested in',
    ko: '~에 관심이 있다',
    exampleEn: 'Many students are interested in space and robots.',
    exampleKo: '많은 학생이 우주와 로봇에 관심이 있다.',
    clozeSentence: 'Many students are _____ space and robots.',
    difference: 'interested in: 관심. involved in: 참여·관여.',
    tense: 'present',
  ),
  _Item(
    en: 'involved in',
    ko: '~에 관여하다, 참여하다',
    exampleEn: 'She is involved in the school newspaper every week.',
    exampleKo: '그녀는 매주 학교 신문에 참여한다.',
    clozeSentence:
        'She is _____ the school newspaper every week.',
    difference: 'involved in: 활동에 끼어 있음. absorbed in: 몰두.',
    tense: 'present',
  ),
  _Item(
    en: 'absorbed in',
    ko: '~에 몰두하다',
    exampleEn: 'He was absorbed in a comic book during the break.',
    exampleKo: '쉬는 시간에 그는 만화책에 몰두해 있었다.',
    clozeSentence:
        'He was _____ a comic book during the break.',
    difference: 'absorbed in: 깊게 빠짐. engaged in: 활동에 참여 중.',
  ),
  _Item(
    en: 'engaged in',
    ko: '~에 종사하다, 참여하다',
    exampleEn: 'The class was engaged in a heated debate about phones.',
    exampleKo: '반은 휴대폰에 대한 열띤 토론에 참여하고 있었다.',
    clozeSentence:
        'The class was _____ a heated debate about phones.',
    difference: 'engaged in: 공식적으로 참여. known for: ~로 알려짐.',
  ),
  _Item(
    en: 'known for',
    ko: '~로 유명하다, 알려지다',
    exampleEn: 'Our school is known for its strong choir.',
    exampleKo: '우리 학교는 강한 합창단으로 알려져 있다.',
    clozeSentence: 'Our school is _____ its strong choir.',
    difference: 'known for: ~로 유명. famous for: 더 대중적으로 유명.',
    tense: 'present',
  ),
  _Item(
    en: 'famous for',
    ko: '~로 유명하다',
    exampleEn: 'Jeju is famous for its beautiful beaches and oranges.',
    exampleKo: '제주도는 아름다운 해변과 감귤로 유명하다.',
    clozeSentence:
        'Jeju is _____ its beautiful beaches and oranges.',
    difference: 'famous for: 명소·특산. responsible for: 책임이 있음.',
    tense: 'present',
  ),
  _Item(
    en: 'responsible for',
    ko: '~에 책임이 있다',
    exampleEn: 'I am responsible for cleaning the whiteboard today.',
    exampleKo: '오늘 나는 칠판 청소를 맡을 책임이 있다.',
    clozeSentence:
        'I am _____ cleaning the whiteboard today.',
    difference: 'responsible for: 책임. prepared for: 준비됨.',
    tense: 'present',
  ),
  _Item(
    en: 'prepared for',
    ko: '~을 준비하다, ~에 대비하다',
    exampleEn: 'We were prepared for the fire drill at noon.',
    exampleKo: '우리는 정오 소방 훈련에 대비되어 있었다.',
    clozeSentence: 'We were _____ the fire drill at noon.',
    difference: 'prepared for: 준비 완료. ready for: 비슷한 뜻, 더 일상적.',
  ),
  _Item(
    en: 'ready for',
    ko: '~할 준비가 되다',
    exampleEn: 'Are you ready for the final presentation tomorrow?',
    exampleKo: '내일 최종 발표 준비됐어?',
    clozeSentence:
        'Are you _____ the final presentation tomorrow?',
    difference: 'ready for: 준비 OK. suited for: 적성에 맞음.',
    tense: 'present',
  ),
  _Item(
    en: 'suited for',
    ko: '~에 적합하다',
    exampleEn: 'This quiet corner is suited for focused reading.',
    exampleKo: '이 조용한 모퉁이는 집중 독서에 적합하다.',
    clozeSentence:
        'This quiet corner is _____ focused reading.',
    difference: 'suited for: 어울림·적성. noted for: 특히 ~로 유명.',
    tense: 'present',
    priority: 2,
  ),
  _Item(
    en: 'noted for',
    ko: '~로 유명하다, 주목받다',
    exampleEn: 'The chef is noted for creative school-lunch recipes.',
    exampleKo: '그 요리사는 창의적인 급식 레시피로 유명하다.',
    clozeSentence:
        'The chef is _____ creative school-lunch recipes.',
    difference: 'noted for: 전문성·특징이 눈에 띔. surprised at: 놀람.',
    tense: 'present',
    priority: 2,
  ),
  _Item(
    en: 'surprised at',
    ko: '~에 놀라다',
    exampleEn: 'I was surprised at the sudden pop quiz on Friday.',
    exampleKo: '금요일 갑작스러운 쪽지 시험에 놀랐다.',
    clozeSentence:
        'I was _____ the sudden pop quiz on Friday.',
    difference: 'surprised at: 놀람. amazed at: 더 강한 감탄·놀람.',
  ),
  _Item(
    en: 'amazed at',
    ko: '~에 감탄하다, 놀라다',
    exampleEn: 'We were amazed at how fast the robot finished the maze.',
    exampleKo: '로봇이 미로를 끝내는 속도에 감탄했다.',
    clozeSentence:
        'We were _____ how fast the robot finished the maze.',
    difference: 'amazed at: 강한 감탄. shocked at: 충격적 놀람.',
  ),
  _Item(
    en: 'shocked at',
    ko: '~에 충격을 받다',
    exampleEn: 'Students were shocked at the broken window in the gym.',
    exampleKo: '학생들은 체육관의 깨진 창문에 충격을 받았다.',
    clozeSentence:
        'Students were _____ the broken window in the gym.',
    difference: 'shocked at: 충격. angry at: 화남.',
  ),
  _Item(
    en: 'angry at',
    ko: '~에 화나다',
    exampleEn: 'Mom was angry at the muddy footprints on the floor.',
    exampleKo: '엄마는 바닥에 난 진흙 발자국에 화가 나셨다.',
    clozeSentence:
        'Mom was _____ the muddy footprints on the floor.',
    difference: 'angry at: (사람·사물)에 화. interested in: 관심(감정 반대 아님).',
  ),
];

// ── 테마 3: of / to / on / as ────────────────────────────────

final _ofToOnItems = <_Item>[
  _Item(
    en: 'made of',
    ko: '~로 만들어지다 (재료가 보임)',
    exampleEn: 'This desk is made of wood from a local forest.',
    exampleKo: '이 책상은 지역 숲의 나무로 만들어졌다.',
    clozeSentence:
        'This desk is _____ wood from a local forest.',
    difference: 'made of: 재료가 그대로 보임. made from: 재료가 변해 잘 안 보임.',
    tense: 'present',
  ),
  _Item(
    en: 'made from',
    ko: '~로 만들어지다 (원료가 변함)',
    exampleEn: 'Paper is made from wood pulp and recycled notes.',
    exampleKo: '종이는 목재 펄프와 재활용 노트에서 만들어진다.',
    clozeSentence:
        'Paper is _____ wood pulp and recycled notes.',
    difference: 'made from: 원료 변형. composed of: 구성 요소 나열.',
    tense: 'present',
  ),
  _Item(
    en: 'composed of',
    ko: '~로 구성되다',
    exampleEn: 'The team is composed of six players and one coach.',
    exampleKo: '팀은 선수 여섯과 코치 한 명으로 구성된다.',
    clozeSentence:
        'The team is _____ six players and one coach.',
    difference: 'composed of: 구성원·성분. full of: 가득 참.',
    tense: 'present',
  ),
  _Item(
    en: 'full of',
    ko: '~로 가득하다',
    exampleEn: 'The hallway was full of laughter after the game.',
    exampleKo: '경기 후 복도가 웃음으로 가득했다.',
    clozeSentence:
        'The hallway was _____ laughter after the game.',
    difference: 'full of: 가득. tired of: 질림.',
  ),
  _Item(
    en: 'tired of',
    ko: '~에 싫증나다',
    exampleEn: 'I am tired of hearing the same alarm every morning.',
    exampleKo: '매일 아침 같은 알람 소리에 질렸다.',
    clozeSentence:
        'I am _____ hearing the same alarm every morning.',
    difference: 'tired of: 싫증. proud of: 자랑.',
    tense: 'present',
  ),
  _Item(
    en: 'proud of',
    ko: '~을 자랑스러워하다',
    exampleEn: 'We are proud of our class for winning the science fair.',
    exampleKo: '우리는 과학 경진대회 우승에 우리 반을 자랑스러워한다.',
    clozeSentence:
        'We are _____ our class for winning the science fair.',
    difference: 'proud of: 자랑. afraid of: 두려움.',
    tense: 'present',
  ),
  _Item(
    en: 'afraid of',
    ko: '~을 두려워하다',
    exampleEn: 'Some kids are afraid of speaking in front of the class.',
    exampleKo: '어떤 아이들은 반 앞에서 말하는 것을 두려워한다.',
    clozeSentence:
        'Some kids are _____ speaking in front of the class.',
    difference: 'afraid of: 두려움. aware of: 알고 있음.',
    tense: 'present',
  ),
  _Item(
    en: 'aware of',
    ko: '~을 알고 있다, 인식하다',
    exampleEn: 'Please be aware of the wet floor near the water fountain.',
    exampleKo: '정수기 근처 젖은 바닥에 주의하세요.',
    clozeSentence:
        'Please be _____ the wet floor near the water fountain.',
    difference: 'aware of: 인지. capable of: 능력 있음.',
    tense: 'present',
  ),
  _Item(
    en: 'capable of',
    ko: '~을 할 수 있다',
    exampleEn: 'She is capable of solving hard math problems alone.',
    exampleKo: '그녀는 어려운 수학 문제를 혼자 풀 수 있다.',
    clozeSentence:
        'She is _____ solving hard math problems alone.',
    difference: 'capable of: 능력. related to: 관련.',
    tense: 'present',
    priority: 2,
  ),
  _Item(
    en: 'related to',
    ko: '~와 관련되다',
    exampleEn: 'This question is related to yesterday’s reading.',
    exampleKo: '이 문제는 어제 읽기와 관련된다.',
    clozeSentence:
        'This question is _____ yesterday’s reading.',
    difference: 'related to: 주제 관련. used to: 익숙함(be used to).',
    tense: 'present',
  ),
  _Item(
    en: 'used to',
    ko: '~에 익숙하다 (be used to)',
    exampleEn: 'I am used to waking up early for morning club.',
    exampleKo: '나는 아침 동아리 때문에 일찍 일어나는 것에 익숙하다.',
    clozeSentence:
        'I am _____ waking up early for morning club.',
    difference:
        'be used to + -ing/명사: 익숙함. used to + 동사원형: 과거에 ~하곤 했다(다른 구문).',
    tense: 'present',
  ),
  _Item(
    en: 'accustomed to',
    ko: '~에 익숙하다',
    exampleEn: 'After a month, I became accustomed to the new timetable.',
    exampleKo: '한 달 후 새 시간표에 익숙해졌다.',
    clozeSentence:
        'After a month, I became _____ the new timetable.',
    difference: 'accustomed to: 익숙해짐(격식). used to: 더 일상적.',
    priority: 2,
  ),
  _Item(
    en: 'based on',
    ko: '~에 기초하다',
    exampleEn: 'The movie is based on a true story from our town.',
    exampleKo: '그 영화는 우리 동네의 실화에 기초한다.',
    clozeSentence:
        'The movie is _____ a true story from our town.',
    difference: 'based on: 근거·원작. known as: ~로 불림.',
    tense: 'present',
  ),
  _Item(
    en: 'known as',
    ko: '~로 알려지다, ~라고 불리다',
    exampleEn: 'She is known as the queen of the science club.',
    exampleKo: '그녀는 과학 동아리의 여왕으로 알려져 있다.',
    clozeSentence:
        'She is _____ the queen of the science club.',
    difference: 'known as: 호칭·별명. regarded as: ~로 여겨짐.',
    tense: 'present',
  ),
  _Item(
    en: 'regarded as',
    ko: '~로 여겨지다',
    exampleEn: 'Honesty is regarded as the most important rule in our class.',
    exampleKo: '정직은 우리 반에서 가장 중요한 규칙으로 여겨진다.',
    clozeSentence:
        'Honesty is _____ the most important rule in our class.',
    difference: 'regarded as: 평가·인식. known as: 이름으로 알려짐.',
    tense: 'present',
    priority: 2,
  ),
];
