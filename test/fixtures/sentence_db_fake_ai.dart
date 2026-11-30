import 'dart:convert';

/// 오프라인 테스트용 가짜 AI 응답 (문장 DB 6개 섹션). 실제 AI 호출은 하지 않는다.
const fixtureSentences = <String>[
  'Urban gardens have become increasingly popular in many cities around the world.',
  'These gardens provide fresh vegetables that residents can harvest throughout the summer.',
  'Neighbors who work together often develop stronger friendships and a greater sense of community.',
  'Children who visit the gardens learn where their food actually comes from.',
  'Some cities have even converted abandoned lots into productive green spaces.',
  'Studies show that plants in crowded areas can reduce the temperature of nearby buildings.',
  'However, finding enough land for gardens remains the biggest challenge for city planners.',
  'If more people volunteer their time, urban gardens could transform the way cities look and feel.',
];

Map<String, dynamic> _j(String s) => jsonDecode(s) as Map<String, dynamic>;

final fakeContentJson = _j(jsonEncode({
  'entries': [
    {
      'n': 1,
      'original_ko': '도시 텃밭은 전 세계 많은 도시에서 점점 인기를 얻고 있다.',
      'paraphrase': [
        {'en': 'City gardening is getting more and more popular in many places across the globe.', 'ko': '도시 원예는 전 세계 많은 곳에서 점점 인기를 얻고 있다.'}
      ],
      'lexswap': [
        {'en': 'Urban gardens have become increasingly unpopular in many cities around the world.', 'ko': '도시 텃밭은 전 세계 많은 도시에서 점점 인기가 없어지고 있다.', 'from': 'popular', 'to': 'unpopular'}
      ],
      'different': [
        {'en': 'Most cities have banned gardens because they attract insects.', 'ko': '대부분의 도시는 곤충을 끌어들인다는 이유로 텃밭을 금지했다.', 'kind': 'opposite'}
      ],
      'ontopic': [
        {'en': 'Urban gardens have become increasingly popular in a few small towns in Asia.', 'ko': '도시 텃밭은 아시아의 몇몇 작은 마을에서 점점 인기를 얻고 있다.', 'from': 'many cities around the world', 'to': 'a few small towns in Asia'}
      ],
    },
    {
      'n': 2,
      'original_ko': '이 텃밭들은 주민들이 여름 내내 수확할 수 있는 신선한 채소를 제공한다.',
      'paraphrase': [
        {'en': 'Residents can pick fresh vegetables from these gardens during the whole summer.', 'ko': '주민들은 여름 내내 이 텃밭에서 신선한 채소를 딸 수 있다.'}
      ],
      'lexswap': [
        {'en': 'These gardens provide fresh vegetables that residents can harvest throughout the winter.', 'ko': '이 텃밭들은 주민들이 겨울 내내 수확할 수 있는 신선한 채소를 제공한다.', 'from': 'summer', 'to': 'winter'}
      ],
      'different': [
        {'en': 'Gardens are too expensive for residents to maintain.', 'ko': '텃밭은 주민들이 유지하기에 너무 비싸다.', 'kind': 'unsupported'}
      ],
      'ontopic': [
        {'en': 'These gardens provide fresh flowers that residents can sell throughout the summer.', 'ko': '이 텃밭들은 주민들이 여름 내내 팔 수 있는 신선한 꽃을 제공한다.', 'from': 'vegetables that residents can harvest', 'to': 'flowers that residents can sell'}
      ],
    },
    {
      'n': 3,
      'original_ko': '함께 일하는 이웃들은 종종 더 강한 우정과 더 큰 공동체 의식을 키운다.',
      'paraphrase': [
        {'en': 'People living nearby who cooperate often build closer friendships and a stronger feeling of community.', 'ko': '협력하는 이웃들은 종종 더 가까운 우정과 더 강한 공동체 의식을 쌓는다.'}
      ],
      'lexswap': [
        {'en': 'Neighbors who work together often develop weaker friendships and a greater sense of community.', 'ko': '함께 일하는 이웃들은 종종 더 약한 우정과 더 큰 공동체 의식을 키운다.', 'from': 'stronger', 'to': 'weaker'}
      ],
      'different': [
        {'en': 'Neighbors rarely speak to each other at the gardens.', 'ko': '이웃들은 텃밭에서 서로 거의 말하지 않는다.', 'kind': 'opposite'}
      ],
      'ontopic': [
        {'en': 'Neighbors who compete against each other often develop stronger friendships and a greater sense of pride.', 'ko': '서로 경쟁하는 이웃들은 종종 더 강한 우정과 더 큰 자부심을 키운다.', 'from': 'work together', 'to': 'compete against each other'}
      ],
    },
    {
      'n': 4,
      'original_ko': '텃밭을 찾는 아이들은 음식이 실제로 어디에서 오는지 배운다.',
      'paraphrase': [
        {'en': 'Kids who go to the gardens find out where the food they eat really originates.', 'ko': '텃밭에 가는 아이들은 자신이 먹는 음식이 실제로 어디서 오는지 알게 된다.'}
      ],
      'lexswap': [
        {'en': 'Children who visit the gardens forget where their food actually comes from.', 'ko': '텃밭을 찾는 아이들은 음식이 실제로 어디에서 오는지 잊어버린다.', 'from': 'learn', 'to': 'forget'}
      ],
      'different': [
        {'en': 'Adults are not allowed to enter the gardens.', 'ko': '어른들은 텃밭에 들어갈 수 없다.', 'kind': 'unsupported'}
      ],
      'ontopic': [
        {'en': 'Children who visit the gardens learn how to cook their food in the kitchen.', 'ko': '텃밭을 찾는 아이들은 주방에서 음식을 요리하는 법을 배운다.', 'from': 'where their food actually comes from', 'to': 'how to cook their food in the kitchen'}
      ],
    },
    {
      'n': 5,
      'original_ko': '일부 도시는 버려진 부지를 생산적인 녹지 공간으로 바꾸기까지 했다.',
      'paraphrase': [
        {'en': 'A number of cities have even turned empty plots of land into useful green areas.', 'ko': '일부 도시는 빈 땅을 쓸모 있는 녹지로 바꾸기까지 했다.'}
      ],
      'lexswap': [
        {'en': 'Some cities have even converted productive lots into abandoned green spaces.', 'ko': '일부 도시는 생산적인 부지를 버려진 녹지 공간으로 바꾸기까지 했다.', 'from': 'abandoned lots into productive', 'to': 'productive lots into abandoned'}
      ],
      'different': [
        {'en': 'No city has ever used empty land for gardening.', 'ko': '어떤 도시도 빈 땅을 텃밭으로 쓴 적이 없다.', 'kind': 'opposite'}
      ],
      'ontopic': [
        {'en': 'Some cities have even converted abandoned lots into expensive parking spaces.', 'ko': '일부 도시는 버려진 부지를 값비싼 주차 공간으로 바꾸기까지 했다.', 'from': 'productive green spaces', 'to': 'expensive parking spaces'}
      ],
    },
    {
      'n': 6,
      'original_ko': '연구에 따르면 붐비는 지역의 식물은 인근 건물의 온도를 낮출 수 있다.',
      'paraphrase': [
        {'en': 'Research indicates that vegetation in packed neighborhoods can lower how hot the buildings around it get.', 'ko': '연구에 따르면 붐비는 동네의 식물은 주변 건물의 열기를 낮출 수 있다.'}
      ],
      'lexswap': [
        {'en': 'Studies show that plants in crowded areas can increase the temperature of nearby buildings.', 'ko': '연구에 따르면 붐비는 지역의 식물은 인근 건물의 온도를 높일 수 있다.', 'from': 'reduce', 'to': 'increase'}
      ],
      'different': [
        {'en': 'Plants cannot grow in places with many people.', 'ko': '식물은 사람이 많은 곳에서는 자랄 수 없다.', 'kind': 'opposite'}
      ],
      'ontopic': [
        {'en': 'Studies show that plants in crowded areas can reduce the noise of nearby buildings.', 'ko': '연구에 따르면 붐비는 지역의 식물은 인근 건물의 소음을 줄일 수 있다.', 'from': 'temperature', 'to': 'noise'}
      ],
    },
  ]
}));

final fakeTitlesJson = _j(jsonEncode({
  'titles': [
    for (var i = 0; i < 6; i++)
      {
        'en': ['How Urban Gardens Improve City Life', 'The Many Benefits of City Gardening', 'Growing Community in Urban Spaces', 'Why Cities Need Neighborhood Gardens', 'Green Spaces That Bring People Together', 'Urban Farming and Its Social Value'][i],
        'ko': ['도시 텃밭이 도시 생활을 개선하는 방법', '도시 원예의 다양한 장점', '도시 공간에서 키우는 공동체', '도시에 동네 텃밭이 필요한 이유', '사람들을 모으는 녹색 공간', '도시 농업과 그 사회적 가치'][i],
        'role': 'main',
        'evidence': [1, 3, 8],
        'reason': '지문 전체가 도시 텃밭의 이로움을 다룹니다.',
      },
    {'en': 'Fresh Vegetables for Summer Meals', 'ko': '여름 식탁을 위한 신선한 채소', 'role': 'too_narrow', 'evidence': [2], 'reason': '채소 수확은 세부 내용일 뿐입니다.'},
    {'en': 'The Surprising Changes in Modern Life', 'ko': '현대 생활의 놀라운 변화들', 'role': 'too_broad', 'evidence': [1], 'reason': '너무 포괄적입니다.'},
    {'en': 'What Children Learn About Their Food', 'ko': '아이들이 음식에 대해 배우는 것', 'role': 'detail_as_main', 'evidence': [4], 'reason': '세부 사례를 주제로 착각했습니다.'},
    {'en': 'Why Urban Gardens Always Fail Quickly', 'ko': '도시 텃밭이 늘 빨리 실패하는 이유', 'role': 'opposite', 'evidence': [1, 8], 'reason': '지문과 반대입니다.'},
    {'en': 'Tips for Training a Young Puppy Well', 'ko': '어린 강아지를 잘 훈련하는 방법', 'role': 'off_topic', 'evidence': [], 'reason': '지문과 무관합니다.'},
    {'en': 'Lower Temperatures in Crowded Buildings', 'ko': '붐비는 건물의 낮아진 온도', 'role': 'too_narrow', 'evidence': [6], 'reason': '일부 세부만 다룹니다.'},
    {'en': 'Gardens Are Too Costly for Most Cities', 'ko': '대부분의 도시에 너무 비싼 텃밭', 'role': 'opposite', 'evidence': [5], 'reason': '지문과 반대입니다.'},
    {'en': 'A Recipe Collection for Busy Families', 'ko': '바쁜 가족을 위한 요리법 모음', 'role': 'off_topic', 'evidence': [], 'reason': '지문과 무관합니다.'},
  ]
}));

final fakeGrammarJson = _j(jsonEncode({
  'slots': [
    {'n': 2, 'gid': 'G07', 'span': 'that residents can harvest', 'correct': 'that residents can harvest', 'wrong': [{'text': 'what residents can harvest', 'type': '관계사'}], 'allowed': [], 'note': '선행사 vegetables를 받는 관계대명사 that.'},
    {'n': 3, 'gid': 'G01', 'span': 'Neighbors who work together often develop', 'correct': 'Neighbors who work together often develop', 'wrong': [{'text': 'Neighbors who work together often develops', 'type': '수일치'}], 'allowed': [], 'note': '주어 Neighbors는 복수.'},
    {'n': 4, 'gid': 'G07', 'span': 'where their food actually comes from', 'correct': 'where their food actually comes from', 'wrong': [{'text': 'where their food actually come from', 'type': '수일치'}], 'allowed': [], 'note': 'food는 단수.'},
    {'n': 5, 'gid': 'G02', 'span': 'have even converted', 'correct': 'have even converted', 'wrong': [{'text': 'have even converting', 'type': '시제'}], 'allowed': [], 'note': '현재완료는 have + p.p.'},
    {'n': 6, 'gid': 'G08', 'span': 'Studies show that plants', 'correct': 'Studies show that plants', 'wrong': [{'text': 'Studies show what plants', 'type': '접속사'}], 'allowed': [], 'note': 'show 뒤 완전한 절은 that.'},
    {'n': 7, 'gid': 'G03', 'span': 'finding enough land for gardens remains', 'correct': 'finding enough land for gardens remains', 'wrong': [{'text': 'finding enough land for gardens remain', 'type': '수일치'}], 'allowed': [], 'note': '동명사 주어는 단수.'},
    {'n': 8, 'gid': 'G09', 'span': 'could transform the way', 'correct': 'could transform the way', 'wrong': [{'text': 'could transforming the way', 'type': '준동사'}], 'allowed': [], 'note': '조동사 뒤 동사원형.'},
  ],
  'suspicious': [],
}));

final fakeVocabJson = _j(jsonEncode({
  'slots': [
    for (final s in const [
      [1, 'popular', 'adj', 'well-liked', 'unpopular'],
      [1, 'increasingly', 'adv', 'more and more', 'decreasingly'],
      [2, 'fresh', 'adj', 'new', 'stale'],
      [2, 'provide', 'verb', 'supply', 'remove'],
      [3, 'stronger', 'adj', 'firmer', 'weaker'],
      [3, 'together', 'adv', 'jointly', 'separately'],
      [4, 'learn', 'verb', 'discover', 'forget'],
      [5, 'abandoned', 'adj', 'deserted', 'crowded'],
      [5, 'productive', 'adj', 'fruitful', 'useless'],
      [6, 'reduce', 'verb', 'lower', 'increase'],
      [6, 'crowded', 'adj', 'packed', 'empty'],
      [7, 'enough', 'adj', 'sufficient', 'little'],
      [7, 'biggest', 'adj', 'largest', 'smallest'],
      [8, 'volunteer', 'verb', 'donate', 'refuse'],
      [8, 'transform', 'verb', 'change', 'preserve'],
    ])
      {
        'n': s[0],
        'span': s[1],
        'pos': s[2],
        'synonyms': [{'text': s[3], 'ko': '유의어'}],
        'antonym': {'text': s[4], 'ko': '반의어'},
      },
  ]
}));

final fakeUnrelatedJson = _j(jsonEncode({
  'keys': [
    {
      'n': 2,
      'similar': [
        'Fresh vegetables from the gardens are shared among the families nearby.',
        'Residents pick tomatoes and beans from the community plots every week.',
      ],
      'unrelated': ['The new smartphone has a longer battery life than the old model.'],
    },
    {
      'n': 3,
      'similar': [
        'Working side by side in the plots helps neighbors build lasting trust.',
        'Shared tasks at the community plots make neighbors feel connected to one another.',
      ],
      'unrelated': ['Volcanoes form when hot rock rises through cracks in the ground.'],
    },
    {
      'n': 5,
      'similar': [
        'Empty corners of the city are being turned into small vegetable plots.',
        'Unused spaces between buildings now hold rows of vegetables and herbs.',
      ],
      'unrelated': ['The soccer final was postponed because of a sudden thunderstorm.'],
    },
  ]
}));

/// 작문 카드 청크: 카드는 낱말 하나씩(관사 포함, 6~15개), 함정도 낱말 하나이고 바꾼 문장이 분명히 틀린 것.
final fakeChunksJson = _j(jsonEncode({
  'chunks': [
    {
      'n': 2,
      'parts': ['fresh', 'vegetables', 'that', 'residents', 'can', 'harvest', 'throughout', 'the', 'summer'],
      'ko': '주민들이 여름 내내 수확할 수 있는 신선한 채소',
      'order_fixed': true,
      'distractors': [
        {'text': 'harvests', 'base': 'harvest', 'type': '동사형태', 'grammar_point': '조동사 뒤 동사원형', 'why': '조동사 뒤에는 동사원형이 온다'},
        {'text': 'harvesting', 'base': 'harvest', 'type': '동사형태', 'grammar_point': '조동사 뒤 동사원형', 'why': '조동사 뒤에 -ing 형은 올 수 없다'},
      ],
    },
    {
      'n': 5,
      'parts': ['converted', 'abandoned', 'lots', 'into', 'productive', 'green', 'spaces'],
      'ko': '버려진 부지를 생산적인 녹지로 바꿨다',
      'order_fixed': true,
      'distractors': [
        {'text': 'convert', 'base': 'converted', 'type': '동사형태', 'grammar_point': 'have + 과거분사', 'why': 'have 뒤에는 과거분사가 와야 한다'},
      ],
    },
    {
      'n': 6,
      'parts': ['plants', 'in', 'crowded', 'areas', 'can', 'reduce', 'the', 'temperature', 'of', 'nearby', 'buildings'],
      'ko': '붐비는 지역의 식물은 인근 건물의 온도를 낮출 수 있다',
      'order_fixed': true,
      'distractors': [
        {'text': 'reduces', 'base': 'reduce', 'type': '동사형태', 'grammar_point': '조동사 뒤 동사원형', 'why': '조동사 뒤에는 동사원형이 온다'},
        {'text': 'reducing', 'base': 'reduce', 'type': '동사형태', 'grammar_point': '조동사 뒤 동사원형', 'why': '조동사 뒤에 -ing 형은 올 수 없다'},
      ],
    },
    {
      'n': 8,
      'parts': ['urban', 'gardens', 'could', 'transform', 'the', 'way', 'cities', 'look'],
      'ko': '도시 텃밭은 도시의 모습을 바꿀 수 있다',
      'order_fixed': true,
      'distractors': [
        {'text': 'transforms', 'base': 'transform', 'type': '동사형태', 'grammar_point': '조동사 뒤 동사원형', 'why': '조동사 뒤에는 동사원형이 온다'},
        {'text': 'transformed', 'base': 'transform', 'type': '동사형태', 'grammar_point': '조동사 뒤 동사원형', 'why': '조동사 뒤에는 동사원형이 온다'},
      ],
    },
  ]
}));