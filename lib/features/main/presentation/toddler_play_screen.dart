import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_clock_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/word_tts_service.dart';

/// 별관 유아 놀이터의 작은 놀이 모음.
///
/// 영어·창의·생활습관·복습을 한 화면에서 고른다. 고정 틀, 큰 터치,
/// 음성 안내, 틀려도 격려하는 반응을 원칙으로 한다. 반복·복습은
/// 새 → 복습 예정 → 익힘 단계와 다음 만날 날짜를 기기에 저장한다.
enum ToddlerPlayMode { today, english, creative, life, review }

/// 연령 권장 난이도. 실제 수준에 따라 보호자가 바꿀 수 있다.
enum ToddlerAgeGroup {
  sprout('새싹반', '3~4세', 2),
  petal('꽃잎반', '5~6세', 3),
  fruit('열매반', '6~7세', 4);

  const ToddlerAgeGroup(this.label, this.ageLabel, this.choiceCount);
  final String label;
  final String ageLabel;
  final int choiceCount;
}

class ToddlerPlayScreen extends StatefulWidget {
  const ToddlerPlayScreen({
    super.key,
    this.initialMode = ToddlerPlayMode.english,
    this.initialIndex = 0,
  });

  final ToddlerPlayMode initialMode;

  /// 처음 보여 줄 문항 위치. 복습 이어보기와 골든 검증에 쓴다.
  final int initialIndex;

  @override
  State<ToddlerPlayScreen> createState() => _ToddlerPlayScreenState();
}

class _ToddlerItem {
  const _ToddlerItem({
    required this.id,
    required this.prompt,
    required this.speech,
    required this.english,
    required this.choices,
    required this.answer,
    required this.icon,
    required this.color,
    this.category = '놀이',
    this.hint = '',
  });

  final String id;
  final String prompt;
  final String speech;
  final bool english;
  final List<String> choices;
  final String answer;
  final IconData icon;
  final Color color;
  final String category;
  final String hint;
}

/// 영어 색 문항 왼쪽에 두는 같은 색 물체.
/// 누르면 영어 발음과 한글 뜻을 차례로 들려줘 간접 노출을 늘린다.
class _ColorObject {
  const _ColorObject({
    required this.icon,
    required this.english,
    required this.korean,
    required this.color,
  });

  final IconData icon;
  final String english;
  final String korean;

  /// 물체마다 실제 모습에 가까운 색. 전부 같은 빨강으로 칠하면
  /// 화면이 강하게 느껴지고 물체 구분도 약해진다.
  final Color color;
}

const _redColorObjects = <_ColorObject>[
  _ColorObject(
    icon: Icons.apple_rounded,
    english: 'red apple',
    korean: '빨간 사과',
    color: Color(0xFFD64541),
  ),
  _ColorObject(
    icon: Icons.local_florist_rounded,
    english: 'red rose',
    korean: '빨간 장미',
    color: Color(0xFFD32F2F),
  ),
  _ColorObject(
    icon: Icons.fire_truck_rounded,
    english: 'red fire truck',
    korean: '빨간 소방차',
    color: Color(0xFFB03A2E),
  ),
  _ColorObject(
    icon: Icons.beach_access_rounded,
    english: 'red umbrella',
    korean: '빨간 우산',
    color: Color(0xFFD35450),
  ),
];

/// 4단계 단어 고르기 왼쪽 물체. 1단계 네 물건을 반복하지 않고
/// 서로 다른 색 물건을 둬 빨강이 하나로 정해지게 한다.
const _mixedColorObjects = <_ColorObject>[
  _ColorObject(
    icon: Icons.favorite_rounded,
    english: 'red heart',
    korean: '빨간 하트',
    color: Color(0xFFE53935),
  ),
  _ColorObject(
    icon: Icons.directions_car_rounded,
    english: 'blue car',
    korean: '파란 자동차',
    color: Color(0xFF1E88E5),
  ),
  _ColorObject(
    icon: Icons.star_rounded,
    english: 'yellow star',
    korean: '노란 별',
    color: Color(0xFFF9A825),
  ),
  _ColorObject(
    icon: Icons.park_rounded,
    english: 'green tree',
    korean: '초록 나무',
    color: Color(0xFF43A047),
  ),
];


class _ColorTheme {
  const _ColorTheme({
    required this.word,
    required this.korean,
    required this.color,
    required this.light,
    required this.border,
    required this.objects,
    required this.mixed,
    required this.matchItems,
    required this.matchWordOrder,
    required this.sortItems,
    required this.roomItem,
    required this.roomIcon,
  });
  final String word;
  final String korean;
  final Color color;
  final Color light;
  final Color border;
  final List<_ColorObject> objects;
  final List<_ColorObject> mixed;
  final List<(String, String, IconData, Color)> matchItems;
  final List<String> matchWordOrder;
  final List<(String, IconData, Color, bool)> sortItems;
  final String roomItem;
  final IconData roomIcon;
  String get title => '${word[0].toUpperCase()}${word.substring(1)}';
}

const _yellowColorObjects = <_ColorObject>[
  _ColorObject(icon: Icons.wb_sunny_rounded, english: 'yellow sun', korean: '노란 해', color: Color(0xFFF9A825)),
  _ColorObject(icon: Icons.star_rounded, english: 'yellow star', korean: '노란 별', color: Color(0xFFFBC02D)),
  _ColorObject(icon: Icons.local_florist_rounded, english: 'yellow flower', korean: '노란 꽃', color: Color(0xFFFDD835)),
  _ColorObject(icon: Icons.directions_bus_rounded, english: 'yellow bus', korean: '노란 버스', color: Color(0xFFF9A825)),
];
const _blueColorObjects = <_ColorObject>[
  _ColorObject(icon: Icons.directions_car_rounded, english: 'blue car', korean: '파란 자동차', color: Color(0xFF1E88E5)),
  _ColorObject(icon: Icons.flutter_dash_rounded, english: 'blue bird', korean: '파란 새', color: Color(0xFF42A5F5)),
  _ColorObject(icon: Icons.beach_access_rounded, english: 'blue umbrella', korean: '파란 우산', color: Color(0xFF1976D2)),
  _ColorObject(icon: Icons.water_drop_rounded, english: 'blue drop', korean: '파란 물방울', color: Color(0xFF29B6F6)),
];
const _yellowMixed = <_ColorObject>[
  _ColorObject(icon: Icons.star_rounded, english: 'yellow star', korean: '노란 별', color: Color(0xFFF9A825)),
  _ColorObject(icon: Icons.apple_rounded, english: 'red apple', korean: '빨간 사과', color: Color(0xFFE53935)),
  _ColorObject(icon: Icons.directions_car_rounded, english: 'blue car', korean: '파란 자동차', color: Color(0xFF1E88E5)),
  _ColorObject(icon: Icons.park_rounded, english: 'green tree', korean: '초록 나무', color: Color(0xFF43A047)),
];
const _blueMixed = <_ColorObject>[
  _ColorObject(icon: Icons.directions_car_rounded, english: 'blue car', korean: '파란 자동차', color: Color(0xFF1E88E5)),
  _ColorObject(icon: Icons.favorite_rounded, english: 'red heart', korean: '빨간 하트', color: Color(0xFFE53935)),
  _ColorObject(icon: Icons.star_rounded, english: 'yellow star', korean: '노란 별', color: Color(0xFFF9A825)),
  _ColorObject(icon: Icons.park_rounded, english: 'green tree', korean: '초록 나무', color: Color(0xFF43A047)),
];

const _coreColorThemes = <_ColorTheme>[
  _ColorTheme(
    word: 'red', korean: '빨간', color: Color(0xFFE53935),
    light: Color(0xFFFFEBEE), border: Color(0xFFF3C6C0),
    objects: _redColorObjects, mixed: _mixedColorObjects,
    matchItems: [
      ('apple', 'red', Icons.apple_rounded, Color(0xFFE53935)),
      ('car', 'blue', Icons.directions_car_rounded, Color(0xFF1E88E5)),
      ('star', 'yellow', Icons.star_rounded, Color(0xFFF9A825)),
    ],
    matchWordOrder: ['blue', 'red', 'yellow'],
    sortItems: [
      ('red apple', Icons.apple_rounded, Color(0xFFE53935), true),
      ('blue car', Icons.directions_car_rounded, Color(0xFF1E88E5), false),
      ('red heart', Icons.favorite_rounded, Color(0xFFE53935), true),
      ('yellow star', Icons.star_rounded, Color(0xFFF9A825), false),
      ('red rose', Icons.local_florist_rounded, Color(0xFFD32F2F), true),
      ('green tree', Icons.park_rounded, Color(0xFF43A047), false),
    ],
    roomItem: 'red apple', roomIcon: Icons.apple_rounded,
  ),
  _ColorTheme(
    word: 'yellow', korean: '노란', color: Color(0xFFF9A825),
    light: Color(0xFFFFF8E1), border: Color(0xFFFFE082),
    objects: _yellowColorObjects, mixed: _yellowMixed,
    matchItems: [
      ('star', 'yellow', Icons.star_rounded, Color(0xFFF9A825)),
      ('apple', 'red', Icons.apple_rounded, Color(0xFFE53935)),
      ('car', 'blue', Icons.directions_car_rounded, Color(0xFF1E88E5)),
    ],
    matchWordOrder: ['red', 'blue', 'yellow'],
    sortItems: [
      ('yellow star', Icons.star_rounded, Color(0xFFF9A825), true),
      ('blue car', Icons.directions_car_rounded, Color(0xFF1E88E5), false),
      ('yellow sun', Icons.wb_sunny_rounded, Color(0xFFFBC02D), true),
      ('red apple', Icons.apple_rounded, Color(0xFFE53935), false),
      ('yellow flower', Icons.local_florist_rounded, Color(0xFFFDD835), true),
      ('green tree', Icons.park_rounded, Color(0xFF43A047), false),
    ],
    roomItem: 'yellow star', roomIcon: Icons.star_rounded,
  ),
  _ColorTheme(
    word: 'blue', korean: '파란', color: Color(0xFF1E88E5),
    light: Color(0xFFE3F2FD), border: Color(0xFF90CAF9),
    objects: _blueColorObjects, mixed: _blueMixed,
    matchItems: [
      ('car', 'blue', Icons.directions_car_rounded, Color(0xFF1E88E5)),
      ('star', 'yellow', Icons.star_rounded, Color(0xFFF9A825)),
      ('apple', 'red', Icons.apple_rounded, Color(0xFFE53935)),
    ],
    matchWordOrder: ['yellow', 'red', 'blue'],
    sortItems: [
      ('blue car', Icons.directions_car_rounded, Color(0xFF1E88E5), true),
      ('red apple', Icons.apple_rounded, Color(0xFFE53935), false),
      ('blue bird', Icons.flutter_dash_rounded, Color(0xFF42A5F5), true),
      ('yellow star', Icons.star_rounded, Color(0xFFF9A825), false),
      ('blue umbrella', Icons.beach_access_rounded, Color(0xFF1976D2), true),
      ('green tree', Icons.park_rounded, Color(0xFF43A047), false),
    ],
    roomItem: 'blue car', roomIcon: Icons.directions_car_rounded,
  ),
];


// 크레파스 24색에서 이름이 너무 긴 light orange·tangerine·dark brown·
// ultramarine을 빼고 gold·silver를 넣은 20색. red·yellow·blue는 위
// 상세 테마를 쓰고, 나머지는 같은 5단계 구조로 자동 구성한다.
class _ColorSpec {
  const _ColorSpec(this.word, this.korean, this.color, this.objects);
  final String word;
  final String korean;
  final Color color;
  final List<(IconData, String, String)> objects; // 아이콘, 영어 명사, 한글 명사
}

const _extraColorSpecs = <_ColorSpec>[
  _ColorSpec('orange', '주황', Color(0xfffb8c00), [(Icons.circle_rounded, 'orange', '귤'), (Icons.eco_rounded, 'carrot', '당근'), (Icons.local_florist_rounded, 'flower', '꽃'), (Icons.wb_sunny_rounded, 'sunset', '노을')]),
  _ColorSpec('scarlet', '다홍', Color(0xffe64a2e), [(Icons.local_florist_rounded, 'flower', '꽃'), (Icons.favorite_rounded, 'heart', '하트'), (Icons.apple_rounded, 'apple', '사과'), (Icons.beach_access_rounded, 'umbrella', '우산')]),
  _ColorSpec('pink', '분홍', Color(0xffec407a), [(Icons.local_florist_rounded, 'rose', '장미'), (Icons.favorite_rounded, 'heart', '하트'), (Icons.cake_rounded, 'cake', '케이크'), (Icons.flutter_dash_rounded, 'bird', '새')]),
  _ColorSpec('magenta', '자주', Color(0xffc2188b), [(Icons.local_florist_rounded, 'flower', '꽃'), (Icons.favorite_rounded, 'heart', '하트'), (Icons.star_rounded, 'star', '별'), (Icons.circle_rounded, 'ball', '공')]),
  _ColorSpec('purple', '보라', Color(0xff8e24aa), [(Icons.circle_rounded, 'grapes', '포도'), (Icons.local_florist_rounded, 'tulip', '튤립'), (Icons.star_rounded, 'star', '별'), (Icons.egg_rounded, 'eggplant', '가지')]),
  _ColorSpec('green', '초록', Color(0xff43a047), [(Icons.park_rounded, 'tree', '나무'), (Icons.eco_rounded, 'leaf', '잎'), (Icons.apple_rounded, 'apple', '사과'), (Icons.grass_rounded, 'grass', '풀')]),
  _ColorSpec('light green', '연두', Color(0xff9ccc65), [(Icons.eco_rounded, 'sprout', '새싹'), (Icons.apple_rounded, 'pear', '배'), (Icons.park_rounded, 'tree', '나무'), (Icons.grass_rounded, 'grass', '풀')]),
  _ColorSpec('teal', '청록', Color(0xff00897b), [(Icons.water_drop_rounded, 'drop', '물방울'), (Icons.eco_rounded, 'leaf', '잎'), (Icons.circle_rounded, 'ball', '공'), (Icons.flutter_dash_rounded, 'bird', '새')]),
  _ColorSpec('sky blue', '하늘', Color(0xff4fc3f7), [(Icons.cloud_rounded, 'cloud', '구름'), (Icons.flutter_dash_rounded, 'bird', '새'), (Icons.beach_access_rounded, 'umbrella', '우산'), (Icons.circle_rounded, 'balloon', '풍선')]),
  _ColorSpec('navy', '남색', Color(0xff283593), [(Icons.directions_car_rounded, 'car', '자동차'), (Icons.nightlight_round, 'moon', '달'), (Icons.star_rounded, 'star', '별'), (Icons.water_drop_rounded, 'sea', '바다')]),
  _ColorSpec('brown', '갈색', Color(0xff795548), [(Icons.park_rounded, 'tree', '나무'), (Icons.pets_rounded, 'dog', '강아지'), (Icons.cake_rounded, 'chocolate', '초콜릿'), (Icons.home_rounded, 'house', '집')]),
  _ColorSpec('ocher', '황토', Color(0xffc4903b), [(Icons.landscape_rounded, 'mountain', '산'), (Icons.home_rounded, 'house', '집'), (Icons.circle_rounded, 'pot', '항아리'), (Icons.eco_rounded, 'leaf', '잎')]),
  _ColorSpec('white', '하얀', Color(0xffeceff1), [(Icons.cloud_rounded, 'cloud', '구름'), (Icons.ac_unit_rounded, 'snow', '눈'), (Icons.local_florist_rounded, 'flower', '꽃'), (Icons.egg_rounded, 'egg', '달걀')]),
  _ColorSpec('black', '검은', Color(0xff212121), [(Icons.nightlight_round, 'night', '밤'), (Icons.pets_rounded, 'cat', '고양이'), (Icons.directions_car_rounded, 'car', '자동차'), (Icons.circle_rounded, 'tire', '바퀴')]),
  _ColorSpec('gray', '회색', Color(0xff78909c), [(Icons.cloud_rounded, 'cloud', '구름'), (Icons.pets_rounded, 'cat', '고양이'), (Icons.landscape_rounded, 'rock', '바위'), (Icons.directions_car_rounded, 'car', '자동차')]),
  _ColorSpec('silver', '은색', Color(0xffb0bec5), [(Icons.star_rounded, 'star', '별'), (Icons.nightlight_round, 'moon', '달'), (Icons.directions_car_rounded, 'car', '자동차'), (Icons.circle_rounded, 'coin', '동전')]),
  _ColorSpec('gold', '금색', Color(0xffd4a017), [(Icons.star_rounded, 'star', '별'), (Icons.wb_sunny_rounded, 'sun', '해'), (Icons.circle_rounded, 'coin', '동전'), (Icons.emoji_events_rounded, 'trophy', '트로피')]),
];

_ColorTheme _themeFromSpec(_ColorSpec spec, int index) {
  final objects = [
    for (final (icon, noun, knoun) in spec.objects)
      _ColorObject(
        icon: icon,
        english: '${spec.word} $noun',
        korean: '${spec.korean} $knoun',
        color: spec.color,
      ),
  ];
  // 대비 색 3개: 서로 다르고 이 색과도 다르다.
  const contrast = <(String, String, IconData, Color)>[
    ('red', 'apple', Icons.apple_rounded, Color(0xFFE53935)),
    ('blue', 'car', Icons.directions_car_rounded, Color(0xFF1E88E5)),
    ('yellow', 'star', Icons.star_rounded, Color(0xFFF9A825)),
    ('green', 'tree', Icons.park_rounded, Color(0xFF43A047)),
  ];
  final others = contrast.where((c) => c.$1 != spec.word).take(3).toList();
  final mixed = <_ColorObject>[
    objects.first,
    for (final (w, noun, icon, color) in others)
      _ColorObject(icon: icon, english: '$w $noun', korean: noun, color: color),
  ];
  return _ColorTheme(
    word: spec.word,
    korean: spec.korean,
    color: spec.color,
    light: Color.alphaBlend(spec.color.withValues(alpha: 0.12), Colors.white),
    border: Color.alphaBlend(spec.color.withValues(alpha: 0.45), Colors.white),
    objects: objects,
    mixed: mixed,
    matchItems: [
      (spec.objects[0].$2, spec.word, spec.objects[0].$1, spec.color),
      (others[0].$2, others[0].$1, others[0].$3, others[0].$4),
      (others[1].$2, others[1].$1, others[1].$3, others[1].$4),
    ],
    matchWordOrder: [others[0].$1, spec.word, others[1].$1],
    sortItems: [
      (objects[0].english, objects[0].icon, spec.color, true),
      ('${others[0].$1} ${others[0].$2}', others[0].$3, others[0].$4, false),
      (objects[1].english, objects[1].icon, spec.color, true),
      ('${others[1].$1} ${others[1].$2}', others[1].$3, others[1].$4, false),
      (objects[2].english, objects[2].icon, spec.color, true),
      ('${others[2].$1} ${others[2].$2}', others[2].$3, others[2].$4, false),
    ],
    roomItem: objects.first.english,
    roomIcon: objects.first.icon,
  );
}

final _colorThemes = <_ColorTheme>[
  ..._coreColorThemes,
  for (var i = 0; i < _extraColorSpecs.length; i++)
    _themeFromSpec(_extraColorSpecs[i], i),
];

const _englishItems = <_ToddlerItem>[
  _ToddlerItem(
    id: 'en-red',
    prompt: 'Find red.',
    speech: 'red',
    english: true,
    choices: ['red', 'blue', 'yellow', 'green'],
    answer: 'red',
    icon: Icons.circle_rounded,
    color: Color(0xFFE53935),
    category: '색',
    hint: 'Tap the red things.',
  ),
  _ToddlerItem(
    id: 'en-yellow',
    prompt: 'Find yellow.',
    speech: 'yellow',
    english: true,
    choices: ['yellow', 'red', 'blue', 'green'],
    answer: 'yellow',
    icon: Icons.circle_rounded,
    color: Color(0xFFF9A825),
    category: '색',
    hint: 'Tap the yellow things.',
  ),
  _ToddlerItem(
    id: 'en-blue',
    prompt: 'Find blue.',
    speech: 'blue',
    english: true,
    choices: ['blue', 'red', 'yellow', 'green'],
    answer: 'blue',
    icon: Icons.circle_rounded,
    color: Color(0xFF1E88E5),
    category: '색',
    hint: 'Tap the blue things.',
  ),
  _ToddlerItem(
    id: 'en-cat',
    prompt: 'Find the cat.',
    speech: 'cat',
    english: true,
    choices: ['dog', 'cat', 'bird'],
    answer: 'cat',
    icon: Icons.pets_rounded,
    color: Color(0xFFFFCC80),
  ),
  _ToddlerItem(
    id: 'en-hello',
    prompt: 'Say hello!',
    speech: 'hello',
    english: true,
    choices: ['hello', 'bye', 'thanks'],
    answer: 'hello',
    icon: Icons.waving_hand_rounded,
    color: Color(0xFFA5D6A7),
  ),
  _ToddlerItem(
    id: 'en-apple',
    prompt: 'Find the apple.',
    speech: 'apple',
    english: true,
    choices: ['banana', 'grape', 'apple'],
    answer: 'apple',
    icon: Icons.apple_rounded,
    color: Color(0xFFE53935),
    category: '음식',
    hint: 'It is red and round.',
  ),
  _ToddlerItem(
    id: 'en-red-apple',
    prompt: 'Find the red apple.',
    speech: 'red apple',
    english: true,
    choices: ['red apple', 'blue apple', 'red banana', 'yellow grape'],
    answer: 'red apple',
    icon: Icons.apple_rounded,
    color: Color(0xFFE53935),
    category: '음식',
    hint: 'Red apple!',
  ),
  _ToddlerItem(
    id: 'en-find-apple',
    prompt: 'Find the red apple.',
    speech: 'Find the red apple.',
    english: true,
    choices: ['red apple', 'blue bird', 'yellow banana', 'green grape'],
    answer: 'red apple',
    icon: Icons.search_rounded,
    color: Color(0xFFA5D6A7),
    category: '움직임',
    hint: 'Look for the red apple.',
  ),
];

const _reviewItems = <_ToddlerItem>[
  _ToddlerItem(
    id: 'ko-apple',
    prompt: '그림 낱말을 골라요: 사과',
    speech: '사과',
    english: false,
    choices: ['사과', '바나나', '포도'],
    answer: '사과',
    icon: Icons.apple_rounded,
    color: Color(0xFFFFAB91),
  ),
  _ToddlerItem(
    id: 'num-three',
    prompt: '별이 몇 개일까요? 하나씩 세어 봐요',
    speech: '하나, 둘, 셋',
    english: false,
    choices: ['2', '3', '4'],
    answer: '3',
    icon: Icons.star_rounded,
    color: Color(0xFFFFE082),
  ),
  _ToddlerItem(
    id: 'shape-circle',
    prompt: '동그라미 모양을 골라요',
    speech: '동그라미',
    english: false,
    choices: ['동그라미', '네모', '세모'],
    answer: '동그라미',
    icon: Icons.circle_outlined,
    color: Color(0xFF90CAF9),
  ),
  _ToddlerItem(
    id: 'ko-rabbit',
    prompt: '그림 낱말을 골라요: 토끼',
    speech: '토끼',
    english: false,
    choices: ['곰', '토끼', '새'],
    answer: '토끼',
    icon: Icons.cruelty_free_rounded,
    color: Color(0xFFF8BBD0),
    category: '동물',
    hint: '귀가 길고 깡충 뛰어요.',
  ),
  _ToddlerItem(
    id: 'ko-mom',
    prompt: '가족을 골라요: 엄마',
    speech: '엄마',
    english: false,
    choices: ['엄마', '버스', '비'],
    answer: '엄마',
    icon: Icons.family_restroom_rounded,
    color: Color(0xFFFFCC80),
    category: '가족',
    hint: '나를 안아 주는 가족이에요.',
  ),
  _ToddlerItem(
    id: 'ko-hand',
    prompt: '몸을 골라요: 손',
    speech: '손',
    english: false,
    choices: ['발', '손', '눈'],
    answer: '손',
    icon: Icons.back_hand_rounded,
    color: Color(0xFF90CAF9),
    category: '신체',
    hint: '손을 씻을 때 쓰는 몸이에요.',
  ),
  _ToddlerItem(
    id: 'ko-bus',
    prompt: '탈것을 골라요: 버스',
    speech: '버스',
    english: false,
    choices: ['집', '버스', '사과'],
    answer: '버스',
    icon: Icons.directions_bus_rounded,
    color: Color(0xFFA5D6A7),
    category: '탈것',
    hint: '많은 사람이 함께 타요.',
  ),
  _ToddlerItem(
    id: 'ko-home',
    prompt: '우리 집을 골라요',
    speech: '우리 집',
    english: false,
    choices: ['유치원', '우리 집', '공원'],
    answer: '우리 집',
    icon: Icons.home_rounded,
    color: Color(0xFFFFAB91),
    category: '우리 집',
    hint: '가족과 함께 쉬는 곳이에요.',
  ),
  _ToddlerItem(
    id: 'ko-happy',
    prompt: '기쁜 표정을 골라요',
    speech: '기뻐요',
    english: false,
    choices: ['기뻐요', '졸려요', '아파요'],
    answer: '기뻐요',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: Color(0xFFFFE082),
    category: '감정',
    hint: '입이 활짝 웃어요.',
  ),
  _ToddlerItem(
    id: 'ko-rain',
    prompt: '날씨를 골라요: 비',
    speech: '비',
    english: false,
    choices: ['눈', '비', '바람'],
    answer: '비',
    icon: Icons.umbrella_rounded,
    color: Color(0xFF90CAF9),
    category: '날씨',
    hint: '우산을 펴는 날이에요.',
  ),
  _ToddlerItem(
    id: 'ko-wait',
    prompt: '친구가 먼저 놀고 있어요. 어떻게 할까요?',
    speech: '차례를 기다려요',
    english: false,
    choices: ['차례를 기다려요', '밀치고 놀아요', '울어요'],
    answer: '차례를 기다려요',
    icon: Icons.hourglass_bottom_rounded,
    color: Color(0xFFA5D6A7),
    category: '사회성',
    hint: '내 차례가 곧 와요.',
  ),
  _ToddlerItem(
    id: 'ko-share',
    prompt: '친구가 장난감을 빌려 달래요. 어떻게 할까요?',
    speech: '함께 놀아요',
    english: false,
    choices: ['함께 놀아요', '숨겨요', '던져요'],
    answer: '함께 놀아요',
    icon: Icons.volunteer_activism_rounded,
    color: Color(0xFFF8BBD0),
    category: '사회성',
    hint: '함께 놀면 더 재미있어요.',
  ),
  _ToddlerItem(
    id: 'ko-sad',
    prompt: '친구가 슬퍼 보여요. 어떻게 할까요?',
    speech: '괜찮아? 하고 물어요',
    english: false,
    choices: ['괜찮아? 하고 물어요', '모른 척해요', '놀려요'],
    answer: '괜찮아? 하고 물어요',
    icon: Icons.favorite_rounded,
    color: Color(0xFFFFE082),
    category: '감정',
    hint: '마음을 물어봐 주는 거예요.',
  ),
  _ToddlerItem(
    id: 'num-five',
    prompt: '손가락을 하나씩 세어 봐요. 몇 개일까요?',
    speech: '하나, 둘, 셋, 넷, 다섯',
    english: false,
    choices: ['4', '5', '6'],
    answer: '5',
    icon: Icons.back_hand_rounded,
    color: Color(0xFF90CAF9),
    category: '수 세기',
    hint: '엄지부터 하나씩 세어 봐요.',
  ),
];

/// 한글 자모 소리 → 글자 연결, 이어서 자모+모음 음절 결합까지.
/// 듣고(소리) → 입으로 말해 보고 → 글자를 고르는 순서가 중심이다.
/// 선택지는 열매반 4개까지 낼 수 있게 4개씩 준비한다.
const _jamoItems = <_ToddlerItem>[
  _ToddlerItem(
    id: 'jamo-giyeok',
    prompt: '“그” 소리가 나는 글자를 골라요',
    speech: '그',
    english: false,
    choices: ['ㄱ', 'ㄴ', 'ㄷ', 'ㅁ'],
    answer: 'ㄱ',
    icon: Icons.hearing_rounded,
    color: Color(0xFFA5D6A7),
    category: '한글 자모',
    hint: 'ㄱ은 “그” 소리예요. 입으로 그, 그 말해 봐요.',
  ),
  _ToddlerItem(
    id: 'jamo-nieun',
    prompt: '“느” 소리가 나는 글자를 골라요',
    speech: '느',
    english: false,
    choices: ['ㄴ', 'ㅁ', 'ㅅ', 'ㅇ'],
    answer: 'ㄴ',
    icon: Icons.hearing_rounded,
    color: Color(0xFF90CAF9),
    category: '한글 자모',
    hint: 'ㄴ은 “느” 소리예요. 혀끝을 입천장에 대고 느, 느 말해 봐요.',
  ),
  _ToddlerItem(
    id: 'jamo-mieum',
    prompt: '“므” 소리가 나는 글자를 골라요',
    speech: '므',
    english: false,
    choices: ['ㅁ', 'ㄴ', 'ㅂ', 'ㅅ'],
    answer: 'ㅁ',
    icon: Icons.hearing_rounded,
    color: Color(0xFFFFCC80),
    category: '한글 자모',
    hint: 'ㅁ은 “므” 소리예요. 입술을 붙였다 떼며 므, 므 말해 봐요.',
  ),
  _ToddlerItem(
    id: 'jamo-a',
    prompt: '“아” 소리가 나는 글자를 골라요',
    speech: '아',
    english: false,
    choices: ['ㅏ', 'ㅗ', 'ㅜ', 'ㅓ'],
    answer: 'ㅏ',
    icon: Icons.record_voice_over_rounded,
    color: Color(0xFFFFAB91),
    category: '한글 자모',
    hint: 'ㅏ는 “아” 소리예요. 입을 크게 벌리고 아, 아 말해 봐요.',
  ),
  _ToddlerItem(
    id: 'jamo-o',
    prompt: '“오” 소리가 나는 글자를 골라요',
    speech: '오',
    english: false,
    choices: ['ㅗ', 'ㅏ', 'ㅜ', 'ㅡ'],
    answer: 'ㅗ',
    icon: Icons.record_voice_over_rounded,
    color: Color(0xFFCE93D8),
    category: '한글 자모',
    hint: 'ㅗ는 “오” 소리예요. 입술을 동그랗게 모으고 오, 오 말해 봐요.',
  ),
  _ToddlerItem(
    id: 'jamo-u',
    prompt: '“우” 소리가 나는 글자를 골라요',
    speech: '우',
    english: false,
    choices: ['ㅜ', 'ㅗ', 'ㅡ', 'ㅏ'],
    answer: 'ㅜ',
    icon: Icons.record_voice_over_rounded,
    color: Color(0xFF80CBC4),
    category: '한글 자모',
    hint: 'ㅜ는 “우” 소리예요. 입술을 앞으로 내밀고 우, 우 말해 봐요.',
  ),
  _ToddlerItem(
    id: 'jamo-ga',
    prompt: 'ㄱ에 ㅏ가 붙으면 어떤 소리일까요?',
    speech: '가',
    english: false,
    choices: ['가', '나', '다', '마'],
    answer: '가',
    icon: Icons.merge_rounded,
    color: Color(0xFFFFE082),
    category: '한글 음절',
    hint: '“그”에 “아”가 붙으면 “가”가 돼요. 그, 아, 가!',
  ),
  _ToddlerItem(
    id: 'jamo-mo',
    prompt: 'ㅁ에 ㅗ가 붙으면 어떤 소리일까요?',
    speech: '모',
    english: false,
    choices: ['모', '노', '도', '보'],
    answer: '모',
    icon: Icons.merge_rounded,
    color: Color(0xFFF8BBD0),
    category: '한글 음절',
    hint: '“므”에 “오”가 붙으면 “모”가 돼요. 므, 오, 모!',
  ),
];

/// 복습 목록에서 한글 자모 문항이 시작되는 위치(골든 검증용).
final toddlerJamoReviewIndex = _reviewItems.length;

class _ReviewState {
  const _ReviewState({this.stage = 0, this.dueAt = 0, this.seen = 0});

  /// 0 새, 1 복습 예정, 2 익힘
  final int stage;
  final int dueAt;
  final int seen;

  String get label => switch (stage) {
    2 => '익힘',
    1 => '복습 예정',
    _ => '새',
  };

  Map<String, Object?> toJson() => {
    'stage': stage,
    'dueAt': dueAt,
    'seen': seen,
  };

  static _ReviewState fromJson(Map<String, dynamic> json) => _ReviewState(
    stage: (json['stage'] as num?)?.toInt() ?? 0,
    dueAt: (json['dueAt'] as num?)?.toInt() ?? 0,
    seen: (json['seen'] as num?)?.toInt() ?? 0,
  );
}

class _ToddlerPlayScreenState extends State<ToddlerPlayScreen>
    with SingleTickerProviderStateMixin {
  static const _prefsKey = 'annex_toddler_review_v1';
  static const _todayPrefsKey = 'annex_toddler_today_v1';

  final _tts = WordTtsService();
  late ToddlerPlayMode _mode;
  late final AnimationController _bounce;
  Map<String, _ReviewState> _review = {};
  var _index = 0;
  var _stars = 0;
  String? _feedback;
  var _celebrating = false;
  var _curious = false;
  var _wrongCount = 0;
  var _locked = false;
  // 첫 터치는 미리듣기·예측, 같은 선택지 두 번째 터치가 확정이다.
  String? _previewChoice;
  DateTime? _previewAt;
  // 왼쪽 색 물체 중 마지막으로 눌러 들은 것(테두리로 표시).
  String? _tappedColorObject;
  var _speechToken = 0;
  var _age = ToddlerAgeGroup.petal;
  var _todayStep = 0;
  // red 5단계 흐름: 0 만나기, 1 줄긋기 연결, 2 분류, 3 단어 고르기, 4 따라 쓰기.
  var _colorStage = 0;
  var _inColorFlow = false;
  var _inColorRoom = false;
  var _inColoring = false;
  var _coloringTemplate = 0;
  String? _paintWord;
  final Map<String, Color> _coloringFills = {};
  var _coloringDone = false;
  var _colorIndex = 0;
  final Set<String> _clearedColors = {};
  _ColorTheme get _theme => _colorThemes[_colorIndex];
  // 2단계 줄긋기: 연결을 마친 색 단어, 지금 긋고 있는 물건과 손가락 위치.
  final Set<String> _matchDone = {};
  String? _matchDragObject;
  Offset? _matchDragPoint;
  var _matchWrong = 0;
  var _matchCompleted = false;
  // 줄긋기 정답 때 연결 공간 가운데에 잠깐 띄우는 그림 팝업.
  (String, String, IconData, Color)? _matchPop;
  String? _matchPopText;
  var _matchPopWrong = false;
  var _matchPopSeq = 0;
  Timer? _matchPopTimer;
  final Set<String> _sortPlaced = {};
  var _sortWrong = 0;
  var _sortDone = false;
  final List<double> _trace = List<double>.filled(12, 0);
  var _traceDone = false;
  List<String> _roomItems = [];
  var _sessionAnswered = 0;
  final Map<String, int> _retryAfter = {};
  // 보호자 리포트용 로컬 기록. 서버 기록은 같은 구조로 올릴 수 있게
  // 날짜·영역·정답 여부를 담는다(아직 서버 연동 전).
  final List<Map<String, Object?>> _sessionLog = [];

  // 창의 놀이 상태
  Color _paint = const Color(0xFFE53935);
  final List<Color?> _shapes = List<Color?>.filled(7, null);
  final List<IconData> _stickers = [];

  // 생활습관 순서 놀이 상태
  static const _lifeSteps = ['물 틀기', '비누 칠하기', '문질러 씻기', '물로 헹구기', '수건으로 닦기'];
  var _lifeNext = 0;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _index = widget.initialIndex;
    _inColorRoom = _mode == ToddlerPlayMode.english && _index == 0;
    _inColorFlow = false;
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _loadReview();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_announceCurrent());
    });
  }

  @override
  void dispose() {
    _speechToken++;
    unawaited(_tts.stop());
    _matchPopTimer?.cancel();
    _bounce.dispose();
    super.dispose();
  }

  Future<void> _loadReview() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _roomItems = prefs.getStringList('annex_toddler_room_v1') ?? [];
      _clearedColors.addAll(
        prefs.getStringList('annex_toddler_color_room_v1') ?? const [],
      );
      // 예전 red 완료 기록도 방 색으로 이어받는다.
      if (_roomItems.contains('red apple')) _clearedColors.add('red');
      final rawToday = prefs.getString(_todayPrefsKey);
      if (rawToday != null && rawToday.isNotEmpty) {
        try {
          final map = jsonDecode(rawToday);
          if (map is Map && map['date'] == _todayIsoDate()) {
            final savedStep = (map['step'] as num?)?.toInt() ?? 0;
            final savedIndex = (map['index'] as num?)?.toInt() ?? 0;
            if (savedStep >= 0 && savedStep < 7) {
              _todayStep = savedStep;
              _index = savedIndex < 0 ? 0 : savedIndex;
            }
          }
        } catch (_) {}
      }
      if (mounted) setState(() {});
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _review = decoded.map(
          (key, value) => MapEntry(
            key,
            _ReviewState.fromJson(Map<String, dynamic>.from(value as Map)),
          ),
        );
      });
    } catch (_) {
      // 복습 기록을 읽지 못하면 새 상태로 시작한다.
    }
  }

  Future<void> _saveSessionLog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('annex_toddler_log_v1');
      final list = raw == null || raw.isEmpty
          ? <Object?>[]
          : (jsonDecode(raw) as List).cast<Object?>();
      list.addAll(_sessionLog);
      _sessionLog.clear();
      // 최근 300건만 기기에 남긴다.
      final trimmed = list.length > 300
          ? list.sublist(list.length - 300)
          : list;
      await prefs.setString('annex_toddler_log_v1', jsonEncode(trimmed));
    } catch (_) {}
  }

  String _todayIsoDate() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _saveTodayProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_todayStep >= 7) {
        await prefs.remove(_todayPrefsKey);
      } else {
        await prefs.setString(
          _todayPrefsKey,
          jsonEncode({
            'date': _todayIsoDate(),
            'step': _todayStep,
            'index': _index,
          }),
        );
      }
    } catch (_) {}
  }

  Future<void> _saveReview() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode(_review.map((k, v) => MapEntry(k, v.toJson()))),
      );
    } catch (_) {}
  }

  List<_ToddlerItem> get _items {
    if (_mode == ToddlerPlayMode.today) {
      return switch (_todayStep) {
        // 한글 단계는 자모 소리 1문제(날짜마다 돌아가며) + 낱말 2문제.
        1 => [
          _jamoItems[DateTime.now().day % _jamoItems.length],
          ..._reviewItems.where((e) => e.id.startsWith('ko-')).take(2),
        ],
        2 =>
          _reviewItems
              .where(
                (e) => e.id.startsWith('num-') || e.id.startsWith('shape-'),
              )
              .toList(),
        3 => _englishItems.take(3).toList(),
        _ => const [],
      };
    }
    if (_mode == ToddlerPlayMode.english) return _englishItems;
    if (_mode == ToddlerPlayMode.review) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final all = [..._reviewItems, ..._jamoItems, ..._englishItems];
      // 원래 순서를 마지막 기준으로 써서 정렬이 흔들리지 않게 한다.
      final order = {for (var i = 0; i < all.length; i++) all[i].id: i};
      all.sort((a, b) {
        final sa = _review[a.id] ?? const _ReviewState();
        final sb = _review[b.id] ?? const _ReviewState();
        final dueA = sa.dueAt <= now ? 0 : 1;
        final dueB = sb.dueAt <= now ? 0 : 1;
        if (dueA != dueB) return dueA - dueB;
        final byStage = sa.stage.compareTo(sb.stage);
        if (byStage != 0) return byStage;
        return (order[a.id] ?? 0).compareTo(order[b.id] ?? 0);
      });
      return all;
    }
    return const [];
  }

  _ToddlerItem? get _current {
    if (_inColorFlow && _colorStage == 3) return _colorQuizItem(_theme);
    final items = _items;
    if (items.isEmpty) return null;
    for (final item in items) {
      final due = _retryAfter[item.id];
      if (due != null && due <= _sessionAnswered && _wrongCount == 0)
        return item;
    }
    return items[_index % items.length];
  }

  List<String> _visibleChoices(_ToddlerItem item) {
    // 영어 색 문항은 연령과 오답 단계에 관계없이 4지선다 2행2열로 고정한다.
    // 새싹반은 선택지를 줄이는 대신 힌트를 강하게 준다(_wrongFeedback·시범 표시).
    final count = _isEnglishColorItem(item)
        ? 4
        : _wrongCount >= 2
        ? 2
        : _age.choiceCount;
    final others = item.choices.where((c) => c != item.answer).toList()
      ..shuffle(
        math.Random(item.id.hashCode + _sessionAnswered * 31 + _wrongCount * 7),
      );
    final picked = [item.answer, ...others.take(math.max(0, count - 1))];
    // 재출제마다 위치가 바뀌어 위치 암기를 막는다.
    picked.shuffle(
      math.Random(item.id.hashCode * 17 + _sessionAnswered * 13 + _wrongCount),
    );
    return picked;
  }

  Future<void> _speakItem(_ToddlerItem item, {bool inviteToSay = false}) async {
    final token = ++_speechToken;
    await _tts.stop();
    if (token != _speechToken || !mounted) return;
    if (item.english) {
      // 문제 안내는 한국어 음성 후 영어 음성, 화면 글자는 영어 중심.
      await _tts.speakKorean(
        item.id.startsWith('en-color-')
            ? '${_theme.korean}색을 찾아요.'
            : switch (item.id) {
        'en-red' => '빨간색을 찾아요.',
        'en-yellow' => '노란색을 찾아요.',
        'en-blue' => '파란색을 찾아요.',
        'en-cat' => '고양이를 찾아요.',
        'en-hello' => '인사해요.',
        'en-apple' => '사과를 찾아요.',
              _ => '빨간 사과를 찾아요.',
            },
      );
      if (token != _speechToken || !mounted) return;
      await _tts.speakEnglish(item.prompt);
    } else {
      await _tts.speakKorean(item.prompt);
    }
    if (token != _speechToken || !mounted) return;
    if (item.english && item.speech != item.prompt) {
      await _tts.speakEnglish(item.speech);
    }
    // 자모·음절은 소리를 한 번 더 들려줘 듣기→말하기 연결을 돕는다.
    if (item.category.startsWith('한글')) {
      await _tts.speakKorean(item.speech);
    }
    // 듣기 버튼은 하나만 둔다. 다시 들은 뒤 따라 말하기까지
    // 같은 흐름으로 안내해 버튼 용도가 헷갈리지 않게 한다.
    if (inviteToSay && token == _speechToken && mounted) {
      await (item.english
          ? _tts.speakEnglish('Say it with me!')
          : _tts.speakKorean('입으로 따라 말해 봐요.'));
    }
  }

  Future<void> _announceCurrent() async {
    final token = ++_speechToken;
    await _tts.stop();
    if (token != _speechToken || !mounted) return;
    if (_mode == ToddlerPlayMode.life ||
        (_mode == ToddlerPlayMode.today && _todayStep == 4)) {
      await _tts.speakKorean('놀이터에서 신나게 놀았더니 손이 더러워졌어요. 간식을 먹기 전에 무엇을 해야 할까요?');
      return;
    }
    if (_mode == ToddlerPlayMode.creative ||
        (_mode == ToddlerPlayMode.today && _todayStep == 5)) {
      await _tts.speakKorean('색을 고르고 모양을 눌러 자유롭게 칠해요. 정답은 없어요.');
      return;
    }
    if (_mode == ToddlerPlayMode.today && _todayStep == 0) {
      await _tts.speakKorean('안녕! 호롱이와 오늘의 놀이를 시작해요.');
      return;
    }
    if (_mode == ToddlerPlayMode.today && _todayStep >= 6) {
      await _tts.speakKorean('오늘도 호롱이와 함께 놀았어요. 스티커를 받고 인사해요.');
      return;
    }
    if (_inColoring) {
      await _tts.speakKorean('배운 색으로 도안을 칠해 봐요. 색을 고르고 그림을 눌러요.');
      if (token != _speechToken || !mounted) return;
      await _tts.speakEnglish('Coloring time! Choose a color!');
      return;
    }
    if (_inColorRoom) {
      await _tts.speakKorean('색이 없는 방이에요. 색을 골라 방을 채워 봐요.');
      if (token != _speechToken || !mounted) return;
      await _tts.speakEnglish('Color Room! Choose a color!');
      return;
    }
    if (_inColorFlow && _colorStage != 3) {
      await _tts.speakKorean(switch (_colorStage) {
        0 => '${_theme.korean} 물건을 눌러 들어 봐요.',
        1 => '물건에서 같은 색 글자까지 줄을 그어 봐요.',
        2 => '물건을 끌어서 ${_theme.korean} 바구니와 아닌 바구니에 나눠 넣어 봐요.',
        _ => '글자를 따라 그어 봐요.',
      });
      if (token != _speechToken || !mounted) return;
      await _tts.speakEnglish(switch (_colorStage) {
        0 => 'Look! ${_theme.title}!',
        1 => 'Draw a line! Match the colors.',
        2 => 'Drag and sort.',
        _ => 'Trace ${_theme.word}.',
      });
      return;
    }
    final item = _current;
    if (item != null) await _speakItem(item);
  }

  /// 색 이름이 들어간 선택지는 그 색을 테두리로 쓴다.
  /// 색이 아닌 선택지는 중립 테두리를 써 색상 공부를 방해하지 않는다.
  _ColorTheme? _themeForChoice(String choice) {
    final c = choice.toLowerCase();
    final themes = [..._colorThemes]
      ..sort((a, b) => b.word.length.compareTo(a.word.length));
    for (final t in themes) {
      if (c.contains(t.word) || c.contains(t.korean)) return t;
    }
    return null;
  }

  Color? _choiceColor(String choice) {
    final t = _themeForChoice(choice);
    if (t == null) return null;
    // 흰색·은색은 테두리가 보이게 진한 회색으로 둔다.
    if (t.word == 'white' || t.word == 'silver') {
      return const Color(0xFF90A4AE);
    }
    return t.color;
  }

  /// 답이 색 이름인 영어 문항인가. 'sky blue'처럼 두 단어 색도 포함하고
  /// 'red apple' 같은 구 문항은 제외한다.
  bool _isEnglishColorItem(_ToddlerItem item) =>
      item.english &&
      _colorThemes.any((t) => t.word == item.answer);

  /// 색 5단계 4단계용 문항. 20색 모두 같은 구조로 만든다.
  _ToddlerItem _colorQuizItem(_ColorTheme theme) {
    // 선택지는 익숙한 기본색으로 둬 정답 색 하나에 집중하게 한다.
    final others = ['red', 'blue', 'yellow', 'green']
        .where((w) => w != theme.word)
        .take(3)
        .toList();
    return _ToddlerItem(
      id: 'en-color-${theme.word}',
      prompt: 'Find ${theme.word}.',
      speech: theme.word,
      english: true,
      choices: [theme.word, ...others],
      answer: theme.word,
      icon: Icons.circle_rounded,
      color: theme.color,
      category: '색',
      hint: 'Tap the ${theme.word} things.',
    );
  }

  List<_ColorObject> _colorObjects(_ToddlerItem item) {
    final theme = _colorThemes.where((t) => t.word == item.answer).firstOrNull;
    if (theme == null) return const [];
    // 4단계에서는 서로 다른 색 물건으로 바꿔 정답을 하나로 둔다.
    return _inColorFlow && _colorStage == 3 ? theme.mixed : theme.objects;
  }

  /// 왼쪽 색 물체를 누르면 영어 발음 뒤에 한글 뜻을 들려준다.
  /// 정답 확정과는 무관한 탐색이라 별·오답에 영향을 주지 않는다.
  Future<void> _tapColorObject(_ColorObject object) async {
    if (_locked) return;
    setState(() => _tappedColorObject = object.english);
    final token = ++_speechToken;
    await _tts.stop();
    if (token != _speechToken || !mounted) return;
    await _tts.speakEnglish(object.english);
  }

  String _wrongFeedback(_ToddlerItem item) {
    if (_isEnglishColorItem(item)) {
      // 4지선다를 줄이지 않는 대신, 새싹반과 두 번째 오답부터는
      // 왼쪽 물체 예시까지 말해 주는 강한 힌트를 준다.
      if (_age == ToddlerAgeGroup.sprout || _wrongCount >= 2) {
        return 'Look! ${_theme.roomItem}. Find ${_theme.word}.';
      }
      return 'Try again! Tap the ${_theme.word} things.';
    }
    return switch (_wrongCount) {
      1 => '아하! 그렇게 생각했구나! 호롱이랑 한 번 더 찾아볼까? ${item.hint}',
      2 => '조금만 더 살펴보자! 선택지를 줄였어요. ${item.hint}',
      _ => '이번에는 호롱이가 시범을 보여 줄게. 빛나는 답을 눌러 봐요.',
    };
  }

  Future<void> _speakChoice(_ToddlerItem item, String choice) async {
    if (item.english) {
      await _tts.speakEnglish(choice);
    } else {
      await _tts.speakKorean(choice);
    }
  }

  /// 첫 터치: 발음을 들려주고 한 번 더 누르라고 안내한다(예측).
  /// 같은 선택지 두 번째 터치: 확정한다. 다른 선택지를 누르면
  /// 오답 처리 없이 미리듣기가 그쪽으로 옮겨 간다.
  Future<void> _tapChoice(_ToddlerItem item, String choice) async {
    if (_locked) return;
    final now = DateTime.now();
    final isSecondTouch = _previewChoice == choice;
    if (!isSecondTouch) {
      setState(() {
        _previewChoice = choice;
        _previewAt = now;
        _curious = false;
      });
      final token = ++_speechToken;
      await _tts.stop();
      if (token != _speechToken || !mounted) return;
      await _speakChoice(item, choice);
      if (token != _speechToken || !mounted) return;
      await (item.english
          ? _tts.speakEnglish('Tap again!')
          : _tts.speakKorean('한 번 더 눌러 볼까요?'));
      return;
    }
    // 동시 터치·실수 연타가 바로 확정되지 않게 짧은 간격을 둔다.
    final at = _previewAt;
    if (at != null && now.difference(at).inMilliseconds < 300) return;
    setState(() {
      _previewChoice = null;
      _previewAt = null;
      _tappedColorObject = null;
    });
    await _answer(item, choice);
  }

  Future<void> _answer(_ToddlerItem item, String choice) async {
    if (_locked) return; // 연속 터치·두 손가락 동시 선택 중복 방지
    final correct = choice == item.answer;
    final old = _review[item.id] ?? const _ReviewState();
    final now = DateTime.now();
    if (!correct) {
      setState(() {
        _wrongCount++;
        _curious = true;
        _celebrating = false;
        _feedback = _wrongFeedback(item);
        _review = {
          ..._review,
          item.id: _ReviewState(
            stage: 0,
            dueAt: now.millisecondsSinceEpoch,
            seen: old.seen + 1,
          ),
        };
      });
      unawaited(_saveReview());
      final token = ++_speechToken;
      await _tts.stop();
      if (token == _speechToken && mounted) {
        await _speakChoice(item, choice);
      }
      if (token == _speechToken && mounted) {
        await (item.english
            ? _tts.speakEnglish(_feedback!)
            : _tts.speakKorean(_feedback!));
      }
      return;
    }
    _locked = true;
    _sessionLog.add({
      'at': now.toIso8601String(),
      'item': item.id,
      'category': item.category,
      'age': _age.name,
      'retry': _wrongCount > 0,
    });
    unawaited(_saveSessionLog());
    final wasRetry = _wrongCount > 0;
    final nextStage = math.min(2, old.stage + 1);
    final due = now
        .add(Duration(days: nextStage >= 2 ? 3 : 1))
        .millisecondsSinceEpoch;
    setState(() {
      _sessionAnswered++;
      if (wasRetry) {
        _retryAfter[item.id] = _sessionAnswered + 2; // 2~3문제 뒤 위치를 바꿔 재출제
      } else {
        _retryAfter.remove(item.id);
      }
      _review = {
        ..._review,
        item.id: _ReviewState(stage: nextStage, dueAt: due, seen: old.seen + 1),
      };
      _celebrating = true;
      _curious = false;
      _stars++;
      _feedback = item.english
          ? 'Great job! $choice!'
          : '잘했어요! ${item.hint} 호롱이도 함께 기뻐해요. 별 하나를 받았어요.';
    });
    unawaited(_saveReview());
    final token = ++_speechToken;
    await _tts.stop();
    if (token == _speechToken && mounted) {
      await _speakChoice(item, choice);
    }
    if (token == _speechToken && mounted) {
      await (item.english
          ? _tts.speakEnglish(_feedback!)
          : _tts.speakKorean(_feedback!));
    }
  }

  void _next() {
    if (_inColorFlow && _colorStage == 3) {
      setState(() {
        _colorStage = 4;
        _feedback = null;
        _celebrating = false;
        _curious = false;
        _wrongCount = 0;
        _locked = false;
        _previewChoice = null;
      });
      unawaited(_announceCurrent());
      return;
    }
    setState(() {
      _index++;
      _feedback = null;
      _celebrating = false;
      _curious = false;
      _wrongCount = 0;
      _locked = false;
      _previewChoice = null;
      _previewAt = null;
      _tappedColorObject = null;
      if (_mode == ToddlerPlayMode.today &&
          _index >= _items.length &&
          _todayStep >= 1 &&
          _todayStep <= 3) {
        _todayStep++;
        _index = 0;
      }
    });
    if (_mode == ToddlerPlayMode.today) {
      unawaited(_saveTodayProgress());
    }
    unawaited(_announceCurrent());
  }

  void _advanceToday() {
    setState(() {
      _todayStep = math.min(7, _todayStep + 1);
      _index = 0;
      _feedback = null;
      _celebrating = false;
      _curious = false;
      _wrongCount = 0;
      _locked = false;
      _previewChoice = null;
      _previewAt = null;
      _tappedColorObject = null;
    });
    unawaited(_saveTodayProgress());
    unawaited(_announceCurrent());
  }

  void _switchMode(ToddlerPlayMode mode) {
    _speechToken++;
    unawaited(_tts.stop());
    setState(() {
      _mode = mode;
      _index = 0;
      _inColorRoom = mode == ToddlerPlayMode.english;
      _inColoring = false;
      _inColorFlow = false;
      _colorStage = 0;
      _matchDone.clear();
      _matchDragObject = null;
      _matchDragPoint = null;
      _matchWrong = 0;
      _clearMatchPop();
      _matchCompleted = false;
      _sortPlaced.clear();
      _sortWrong = 0;
      _sortDone = false;
      _trace.setAll(0, List<double>.filled(12, 0));
      _traceDone = false;
      _todayStep = 0;
      _feedback = null;
      _celebrating = false;
      _curious = false;
      _wrongCount = 0;
      _locked = false;
      _previewChoice = null;
      _previewAt = null;
      _tappedColorObject = null;
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_announceCurrent()),
    );
  }

  void _startColor(int index) {
    _speechToken++;
    unawaited(_tts.stop());
    setState(() {
      _colorIndex = index;
      _index = index; // en-red/en-yellow/en-blue 순서와 같다.
      _inColorRoom = false;
      _inColorFlow = true;
      _colorStage = 0;
      _matchDone.clear();
      _matchDragObject = null;
      _matchDragPoint = null;
      _matchWrong = 0;
      _clearMatchPop();
      _matchCompleted = false;
      _sortPlaced.clear();
      _sortWrong = 0;
      _sortDone = false;
      _trace.setAll(0, List<double>.filled(12, 0));
      _traceDone = false;
      _feedback = null;
      _celebrating = false;
      _curious = false;
      _wrongCount = 0;
      _locked = false;
      _previewChoice = null;
      _tappedColorObject = null;
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_announceCurrent()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF8FF),
      appBar: AppBar(
        toolbarHeight: 48,
        leading: IconButton(
          key: const Key('toddler-back-home'),
          tooltip: '별관 홈으로 돌아가기',
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF12345B)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          _mode == ToddlerPlayMode.english ? 'Horongi Play' : '호롱이 놀이터',
          style: const TextStyle(
            color: Color(0xFF12345B),
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFEAF8FF),
        foregroundColor: const Color(0xFF12345B),
        iconTheme: const IconThemeData(color: Color(0xFF12345B)),
        titleTextStyle: const TextStyle(
          color: Color(0xFF12345B),
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: '보호자 보기',
            icon: const Icon(Icons.family_restroom_rounded),
            onPressed: _showParentReport,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFF9A825)),
                const SizedBox(width: 4),
                Text(
                  '$_stars',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 유아 화면에는 설명 배너를 상시 두지 않는다.
                  // 피드백이 있을 때만 호롱이 반응을 짧게 보여 준다.
                  // 줄긋기 단계에서는 위쪽 말풍선 대신 연결 공간 팝업으로 반응을 보여 준다.
                  if (_feedback != null &&
                      !(_inColorFlow && _colorStage == 1)) ...[
                    _HorongHeader(
                      bounce: _bounce,
                      celebrating: _celebrating,
                      curious: _curious,
                      feedback: _feedback,
                      stars: _stars,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final card = AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.04),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: KeyedSubtree(
                            key: ValueKey(_mode),
                            child: switch (_mode) {
                              ToddlerPlayMode.today => _todayCard(),
                              ToddlerPlayMode.english => _inColoring
                                  ? _coloringCard()
                                  : _inColorRoom
                                  ? _colorRoomCard()
                                  : _inColorFlow && _colorStage != 3
                                  ? _colorStageCard()
                                  : _quizCard(),
                              ToddlerPlayMode.review => _quizCard(review: true),
                              ToddlerPlayMode.creative => _creativeCard(),
                              ToddlerPlayMode.life => _lifeCard(),
                            },
                          ),
                        );
                        // 영어·창의·생활습관 가로 화면은 카드를 화면에 꽉 차게 둔다.
                        if (_mode == ToddlerPlayMode.english ||
                            _mode == ToddlerPlayMode.creative ||
                            _mode == ToddlerPlayMode.life) {
                          return SizedBox(height: c.maxHeight, child: card);
                        }
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: c.maxHeight),
                            child: Align(
                              alignment: Alignment.center,
                              child: card,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showParentReport() async {
    var total = 0;
    var today = 0;
    final byCategory = <String, int>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('annex_toddler_log_v1');
      if (raw != null && raw.isNotEmpty) {
        final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
        total = list.length;
        final now = DateTime.now();
        for (final e in list) {
          final at = DateTime.tryParse('${e['at']}');
          if (at != null &&
              at.year == now.year &&
              at.month == now.month &&
              at.day == now.day)
            today++;
          final rawCat = '${e['category'] ?? '놀이'}';
          final cat = rawCat.startsWith('색 ') ? '색' : rawCat;
          byCategory[cat] = (byCategory[cat] ?? 0) + 1;
        }
      }
    } catch (_) {}
    if (!mounted) return;
    final mastered = _review.values.where((e) => e.stage >= 2).length;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('보호자 보기'),
        content: StatefulBuilder(
          builder: (context, setLocal) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('연령 반', style: TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final age in ToddlerAgeGroup.values)
                    ChoiceChip(
                      label: Text('${age.label} ${age.ageLabel}'),
                      selected: _age == age,
                      onSelected: (_) {
                        setState(() => _age = age);
                        setLocal(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                '놀이 고르기',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (mode, label, icon) in [
                    (ToddlerPlayMode.today, '오늘의 놀이', Icons.wb_sunny_rounded),
                    (ToddlerPlayMode.english, '영어 놀이', Icons.translate_rounded),
                    (ToddlerPlayMode.creative, '창의 놀이', Icons.palette_rounded),
                    (ToddlerPlayMode.life, '생활습관', Icons.wash_rounded),
                    (ToddlerPlayMode.review, '복습 카드', Icons.replay_rounded),
                  ])
                    ChoiceChip(
                      avatar: Icon(icon, size: 18),
                      label: Text(label),
                      selected: _mode == mode,
                      onSelected: (_) {
                        Navigator.pop(context);
                        _switchMode(mode);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '오늘 맞힌 놀이 $today개, 지금까지 $total개예요.\n'
                '익힘 단계 카드 $mastered장이에요.\n'
                '${byCategory.isEmpty ? '아직 기록이 없어요.' : byCategory.entries.map((e) => '${e.key} ${e.value}개').join(', ')}\n\n'
                '호롱이 방에 모인 물건: ${_roomItems.isEmpty ? '아직 없어요' : _roomItems.join(', ')}\n'
                '기록은 지금 기기에만 남아요. 서버 기록이 연결되면 다른 기기에서도 이어 볼 수 있어요.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  /// 유아용 큰 아이콘 버튼. 설명글 없이 그림만으로 누르게 한다.
  Widget _iconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    bool filled = false,
    Color? background,
    double iconSize = 44,
    double height = 84,
  }) {
    final child = Icon(icon, size: iconSize);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: filled
            ? FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(height),
                  backgroundColor: background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: child,
              )
            : OutlinedButton(
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(height),
                  side: const BorderSide(color: Color(0xFF9ED7F2), width: 3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: child,
              ),
      ),
    );
  }

  Widget _todayCard() {
    const labels = [
      '호롱이와 인사',
      '한글 놀이 3문제',
      '수 놀이',
      '영어 놀이 3문제',
      '생활습관 놀이',
      '자유 창의 놀이',
      '오늘의 스티커',
      '호롱이와 작별 인사',
    ];
    const icons = [
      Icons.waving_hand_rounded,
      Icons.menu_book_rounded,
      Icons.numbers_rounded,
      Icons.translate_rounded,
      Icons.wash_rounded,
      Icons.palette_rounded,
      Icons.star_rounded,
      Icons.nightlight_rounded,
    ];
    if (_todayStep >= 1 && _todayStep <= 3) return _quizCard();
    if (_todayStep == 4)
      return Column(
        children: [
          _lifeCard(),
          const SizedBox(height: 12),
          _iconButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: '다음 놀이',
            onPressed: _advanceToday,
            filled: true,
            background: const Color(0xFF43A047),
          ),
        ],
      );
    if (_todayStep == 5)
      return Column(
        children: [
          _creativeCard(),
          const SizedBox(height: 12),
          _iconButton(
            icon: Icons.star_rounded,
            tooltip: '스티커 받기',
            onPressed: _advanceToday,
            filled: true,
            background: const Color(0xFFF9A825),
          ),
        ],
      );
    // 여정은 글자 칩 8개 대신 그림 아이콘 줄로만 보여 준다.
    final journey = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Tooltip(
            message: labels[i],
            child: CircleAvatar(
              radius: i == _todayStep ? 34 : 26,
              backgroundColor: i < _todayStep
                  ? const Color(0xFFC8E6C9)
                  : i == _todayStep
                  ? const Color(0xFFFFE082)
                  : const Color(0xFFE3F2FD),
              child: Icon(
                i < _todayStep ? Icons.check_rounded : icons[i],
                size: i == _todayStep ? 38 : 28,
                color: const Color(0xFF12345B),
              ),
            ),
          ),
        ],
      ],
    );
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          labels[_todayStep],
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFF12345B),
          ),
        ),
        const SizedBox(height: 22),
        journey,
      ],
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _iconButton(
          icon: Icons.volume_up_rounded,
          tooltip: '다시 듣기',
          onPressed: () => unawaited(_announceCurrent()),
        ),
        const SizedBox(height: 12),
        if (_todayStep < 7)
          _iconButton(
            icon: _todayStep == 0
                ? Icons.play_arrow_rounded
                : Icons.arrow_forward_rounded,
            tooltip: _todayStep == 0 ? '시작하기' : '다음',
            onPressed: _advanceToday,
            filled: true,
            background: const Color(0xFF43A047),
          ),
      ],
    );
    return _PlayCard(
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: intro),
                  const SizedBox(width: 20),
                  Expanded(flex: 4, child: actions),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [intro, const SizedBox(height: 16), actions],
              ),
      ),
    );
  }

  Widget _choiceButton(_ToddlerItem item, String choice, int i) {
    // 시범 표시는 보통 세 번째 오답부터, 새싹반 색 문항은 두 번째부터.
    final showDemo =
        choice == item.answer &&
        (_wrongCount >= 3 ||
            (_age == ToddlerAgeGroup.sprout &&
                _wrongCount >= 2 &&
                _isEnglishColorItem(item)));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + i * 90),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - t)),
          child: child,
        ),
      ),
      // 선택지는 중립색으로 둔다. 파랑 채움은 색상 공부를 방해한다.
      child: OutlinedButton(
        onPressed: _locked ? null : () => unawaited(_tapChoice(item, choice)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(72),
          backgroundColor: showDemo
              ? const Color(0xFFFFF3C4)
              : _previewChoice == choice
              ? (_choiceColor(choice) ?? const Color(0xFF5B8DB8)).withValues(
                  alpha: 0.14,
                )
              : Colors.white,
          foregroundColor: const Color(0xFF12345B),
          side: BorderSide(
            // 색 문항은 각 선택지의 색으로 테두리를 두른다.
            color:
                _choiceColor(choice) ??
                (showDemo ? const Color(0xFFF9A825) : const Color(0xFFB9D9EA)),
            width: _previewChoice == choice ? 6 : 3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          // textStyle 부분 지정은 테마 글꼴을 덮어써 글자가 깨질 수 있어
          // 크기·굵기는 글자 스타일에서 지정해 글꼴을 상속받는다.
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 번호 배지는 유아에게 의미가 없어 두지 않는다.
            // 미리듣기 중일 때만 스피커로 상태를 보여 준다.
            if (_previewChoice == choice) ...[
              const Icon(
                Icons.volume_up_rounded,
                size: 26,
                color: Color(0xFF12345B),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              // 좁은 화면에서 'yellow'가 두 줄로 꺾이지 않게 한 줄로 줄인다.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  choice,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: Color(0xFF12345B),
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quizCard({bool review = false}) {
    final item = _current;
    if (item == null) return const SizedBox.shrink();
    final choices = _visibleChoices(item);
    // 영어 화면은 카드가 화면 높이를 채우므로 패널도 늘려 쓴다.
    final expandPanels = _mode == ToddlerPlayMode.english;
    // 색 문항은 원 전체를 그 색으로 채워 색 자체가 보이게 한다.
    final isColorShape =
        item.icon == Icons.circle_rounded || item.icon == Icons.circle_outlined;
    // 왼쪽: 큰 도형·문제·듣기·말하기 (기존 한글 화면의 좌우 분할 기준)
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: AnimatedScale(
            scale: _celebrating ? 1.15 : 1,
            duration: const Duration(milliseconds: 280),
            curve: Curves.elasticOut,
            child: CircleAvatar(
              radius: 76,
              backgroundColor: item.color,
              child: isColorShape
                  ? null
                  : Icon(item.icon, size: 96, color: const Color(0xFF12345B)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          item.prompt,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFF12345B),
          ),
        ),
        const SizedBox(height: 18),
        // 듣기 버튼은 큰 스피커 하나만 둔다. 누르면 문제와 발음을
        // 다시 듣고 따라 말하라는 안내까지 이어진다. 선택지 첫
        // 터치 미리듣기와 역할이 겹치지 않는다.
        _iconButton(
          icon: Icons.volume_up_rounded,
          tooltip: '다시 듣고 따라 말하기',
          iconSize: 54,
          height: 76,
          onPressed: () => unawaited(_speakItem(item, inviteToSay: true)),
        ),
      ],
    );
    // 오른쪽: 선택지. 3개면 마지막 칸이 아래 줄 전체를 써 빈 칸이 없다.
    Widget choiceRow(List<int> indexes) => Row(
      crossAxisAlignment: expandPanels
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        for (var j = 0; j < indexes.length; j++) ...[
          if (j > 0) const SizedBox(width: 12),
          Expanded(
            child: expandPanels
                ? _choiceButton(item, choices[indexes[j]], indexes[j])
                : SizedBox(
                    height: 124,
                    child: _choiceButton(item, choices[indexes[j]], indexes[j]),
                  ),
          ),
        ],
      ],
    );
    Widget maybeExpand(Widget w) => expandPanels ? Expanded(child: w) : w;
    final right = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (choices.length <= 2)
          maybeExpand(choiceRow([for (var i = 0; i < choices.length; i++) i]))
        else ...[
          maybeExpand(choiceRow(const [0, 1])),
          const SizedBox(height: 12),
          if (choices.length == 3)
            maybeExpand(choiceRow(const [2]))
          else
            maybeExpand(choiceRow(const [2, 3])),
        ],
      ],
    );
    // 영어 색 문항은 배치를 바꾼다. 왼쪽은 같은 색 물체들을 눌러
    // 영어 발음과 한글 뜻을 듣는 탐색 영역, 오른쪽은 문제와
    // 4지선다 2행2열 선택지다. 설명글 없이 그림만 둔다.
    final isEnglishColor =
        _isEnglishColorItem(item) && _colorObjects(item).length == 4;
    Widget colorObjectButton(_ColorObject object) {
      final tapped = _tappedColorObject == object.english;
      return Tooltip(
        message: object.english,
        child: Semantics(
          button: true,
          label: object.english,
          // 왼쪽 탐색 물체는 동그라미, 오른쪽 정답 선택지는 네모로
          // 모양부터 나눠 정답이 두 곳으로 읽히지 않게 한다.
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _locked ? null : () => unawaited(_tapColorObject(object)),
              customBorder: const CircleBorder(),
              child: Container(
                height: expandPanels ? null : 168,
                decoration: BoxDecoration(
                  color: tapped
                      ? object.color.withValues(alpha: 0.10)
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    // 테두리는 연하게 둔다. 물체 색만으로 같은 색임을
                    // 읽게 하고, 눌렀을 때만 또렷해진다.
                    color: tapped
                        ? object.color.withValues(alpha: 0.65)
                        : const Color(0xFFD7E6EF),
                    width: tapped
                        ? 5
                        : _age == ToddlerAgeGroup.sprout
                        ? 3
                        : 2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedScale(
                      scale: tapped ? 1.18 : 1,
                      duration: const Duration(milliseconds: 220),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _colorObjectArt(object),
                      ),
                    ),
                    Positioned(
                      top: 26,
                      right: 36,
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: tapped ? 34 : 26,
                        color: const Color(0xFF5B8DB8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final objects = _colorObjects(item);
    // 색 문항이 아니면 물체 패널을 만들지 않는다(빈 목록 색인 방지).
    // 왼쪽은 '듣기 탐색' 영역임을 배경·머리말·동그라미 모양으로
    // 분명히 하고, 정답 고르기는 오른쪽 네모 선택지에서만 한다.
    final exploreGrid = !isEnglishColor
        ? const SizedBox.shrink()
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var row = 0; row < 2; row++) ...[
                if (row > 0) const SizedBox(height: 12),
                maybeExpand(
                  Row(
                    crossAxisAlignment: expandPanels
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.center,
                    children: [
                      for (var col = 0; col < 2; col++) ...[
                        if (col > 0) const SizedBox(width: 12),
                        Expanded(
                          child: colorObjectButton(objects[row * 2 + col]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
    final colorLeft = !isEnglishColor
        ? const SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6FF),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFB9D9EA), width: 3),
            ),
            child: Column(
              mainAxisSize: expandPanels ? MainAxisSize.max : MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.hearing_rounded,
                      size: 30,
                      color: Color(0xFF5B8DB8),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Listen',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF5B8DB8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (expandPanels) Expanded(child: exploreGrid) else exploreGrid,
              ],
            ),
          );
    final colorRight = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 스피커는 문제 문장 오른쪽에 작게 둔다. 넓은 버튼을 없애
        // 선택지와 헷갈리지 않게 하되, 유아가 누르기 쉬운 64 크기와
        // 문제·발음 다시 듣기 + 따라 말하기 안내는 그대로 유지한다.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                item.prompt,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF12345B),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: item.english ? 'Listen again' : '다시 듣고 따라 말하기',
              child: Semantics(
                button: true,
                label: item.english ? 'Listen again' : '다시 듣고 따라 말하기',
                child: IconButton.filled(
                  onPressed: () =>
                      unawaited(_speakItem(item, inviteToSay: true)),
                  icon: const Icon(Icons.volume_up_rounded, size: 32),
                  style: IconButton.styleFrom(
                    fixedSize: const Size(64, 64),
                    minimumSize: const Size(64, 64),
                    backgroundColor: const Color(0xFFE3F2FD),
                    foregroundColor: const Color(0xFF12345B),
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        maybeExpand(right),
        if (_inColorFlow && _colorStage == 3) ...[
          const SizedBox(height: 12),
          _stageDots(3),
        ],
      ],
    );
    final firstPanel = isEnglishColor ? colorLeft : left;
    final secondPanel = isEnglishColor ? colorRight : right;
    final feedback = _feedback == null
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 14),
              if (_celebrating) const _StarBurst(),
              if (_celebrating)
                _iconButton(
                  icon: Icons.arrow_forward_rounded,
                  tooltip: '다음 놀이',
                  onPressed: _next,
                  filled: true,
                  background: const Color(0xFF43A047),
                ),
            ],
          );
    return _PlayCard(
      child: LayoutBuilder(
        builder: (context, c) {
          final fill = expandPanels && c.maxHeight.isFinite;
          final panels = c.maxWidth >= (isEnglishColor ? 620 : 760)
              ? Row(
                  crossAxisAlignment: fill
                      ? CrossAxisAlignment.stretch
                      : CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: firstPanel),
                    const SizedBox(width: 20),
                    Expanded(flex: 6, child: secondPanel),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (fill) Expanded(child: firstPanel) else firstPanel,
                    const SizedBox(height: 16),
                    if (fill) Expanded(child: secondPanel) else secondPanel,
                  ],
                );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (fill) Expanded(child: panels) else panels,
              feedback,
            ],
          );
        },
      ),
    );
  }

  // ---- red 5단계 ----
  Widget _colorObjectArt(_ColorObject o) {
    // 주요 부분만 빨강: 잎·줄기는 초록, 바퀴는 검정, 손잡이는 갈색.
    final extra = switch (o.english) {
      'red apple' => const Positioned(
        top: 18,
        right: 34,
        child: Icon(Icons.eco_rounded, size: 48, color: Color(0xFF43A047)),
      ),
      'red rose' => const Positioned(
        bottom: 0,
        child: Icon(Icons.eco_rounded, size: 52, color: Color(0xFF43A047)),
      ),
      // 소방차·우산 아이콘은 바퀴·손잡이가 이미 있어 덧대지 않는다.
      'red fire truck' => const SizedBox.shrink(),
      'red umbrella' => const SizedBox.shrink(),
      _ => const SizedBox.shrink(),
    };
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(o.icon, size: 168, color: o.color),
          extra,
        ],
      ),
    );
  }

  void _advanceColorStage() {
    _clearMatchPop();
    setState(() {
      _colorStage++;
      _feedback = null;
      _celebrating = false;
      _curious = false;
      _wrongCount = 0;
      _locked = false;
      _previewChoice = null;
      _tappedColorObject = null;
    });
    unawaited(_announceCurrent());
  }

  Widget _stageShell({
    required Widget left,
    required Widget right,
    VoidCallback? onNext,
    int leftFlex = 6,
    int rightFlex = 5,
  }) {
    return _PlayCard(
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 620;
          final body = wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: leftFlex, child: left),
                    const SizedBox(width: 20),
                    Expanded(flex: rightFlex, child: right),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: left),
                    const SizedBox(height: 16),
                    Expanded(child: right),
                  ],
                );
          return Column(
            children: [
              Expanded(child: body),
              if (onNext != null) ...[
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: 240,
                    child: _iconButton(
                      icon: Icons.arrow_forward_rounded,
                      tooltip: 'Next',
                      onPressed: onNext,
                      filled: true,
                      background: const Color(0xFF43A047),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _stagePrompt(String text) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const _Horongi(size: 56),
      const SizedBox(width: 12),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFF12345B),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Semantics(
        button: true,
        label: 'Listen again',
        child: IconButton.filled(
          onPressed: () => unawaited(_announceCurrent()),
          icon: const Icon(Icons.volume_up_rounded, size: 32),
          style: IconButton.styleFrom(
            fixedSize: const Size(64, 64),
            minimumSize: const Size(64, 64),
            backgroundColor: const Color(0xFFE3F2FD),
            foregroundColor: const Color(0xFF12345B),
            shape: const CircleBorder(),
          ),
        ),
      ),
    ],
  );

  Widget _colorStageCard() => switch (_colorStage) {
    0 => _meetColorCard(),
    1 => _matchColorCard(),
    2 => _sortColorCard(),
    _ => _traceColorCard(),
  };

  /// 영어 놀이터 입구: 색이 없는 밑그림 방. 색을 클리어할수록
  /// 방 안 물건이 그 색으로 채워진다. 물건/단어를 눌러 시작한다.

  Widget _colorRoomCard() {
    Widget roomObject(_ColorTheme t, double size) {
      final done = _clearedColors.contains(t.word);
      return Icon(
        t.roomIcon,
        size: size,
        color: done ? t.color : const Color(0xFFB0BEC5),
      );
    }

    final scene = Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF7),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFCFD8DC), width: 4),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0, right: 0, bottom: 0, height: 90,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF1F1EC),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                border: Border(top: BorderSide(color: Color(0xFFCFD8DC), width: 4)),
              ),
            ),
          ),
          Positioned(
            top: 28, left: 36,
            child: Container(
              width: 190, height: 170,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFB0BEC5), width: 5),
              ),
              child: Center(child: roomObject(_colorThemes[1], 120)),
            ),
          ),
          Positioned(bottom: 96, left: 70, child: roomObject(_colorThemes[0], 150)),
          Positioned(bottom: 70, right: 50, child: roomObject(_colorThemes[2], 190)),
          const Positioned(top: 28, right: 36, child: _Horongi(size: 92)),
        ],
      ),
    );

    Widget startButton(int i) {
      final t = _colorThemes[i];
      final done = _clearedColors.contains(t.word);
      return Semantics(
        button: true,
        label: 'start ${t.word}',
        child: ExcludeSemantics(
          child: Material(
            color: done ? t.light : Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => _startColor(i),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: done ? t.color : const Color(0xFFB0BEC5),
                    width: done ? 4 : 2,
                  ),
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: t.color,
                      child: done
                          ? const Icon(Icons.check_rounded,
                              size: 24, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        t.word,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: done ? t.color : const Color(0xFF607D8B),
                        ),
                      ),
                    ),
                  ],
                )),
              ),
            ),
          ),
        ),
      );
    }

    final clearedCount =
        _colorThemes.where((t) => _clearedColors.contains(t.word)).length;
    final right = Column(
      children: [
        _stagePrompt('Color Room!'),
        const SizedBox(height: 4),
        Text(
          '$clearedCount / ${_colorThemes.length} colors',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFF5B8DB8),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: 'open coloring',
          child: ExcludeSemantics(
            child: Material(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _inColoring = true;
                    _inColorRoom = false;
                    _paintWord ??= _clearedColors.isEmpty
                        ? null
                        : _clearedColors.first;
                  });
                  unawaited(_announceCurrent());
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFFFB8C00), width: 3),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.palette_rounded,
                          size: 30, color: Color(0xFFFB8C00)),
                      SizedBox(width: 10),
                      Text('Coloring!',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF12345B))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, gridConstraints) {
              const cols = 4;
              const spacing = 6.0;
              final rows = (_colorThemes.length / cols).ceil();
              final tileW =
                  (gridConstraints.maxWidth - spacing * (cols - 1)) / cols;
              final tileH =
                  ((gridConstraints.maxHeight - 4) - spacing * (rows - 1)) /
                  rows;
              final ratio = (tileW > 0 && tileH > 0)
                  ? (tileW / tileH).clamp(0.85, 2.6)
                  : 1.35;
              return GridView.builder(
                key: const Key('color-room-grid'),
                padding: const EdgeInsets.only(bottom: 4),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: spacing,
                  crossAxisSpacing: spacing,
                  childAspectRatio: ratio,
                ),
                itemCount: _colorThemes.length,
                itemBuilder: (_, i) => startButton(i),
              );
            },
          ),
        ),
      ],
    );
    return _stageShell(left: scene, right: right);
  }

  // ---- 색칠 도안: 배운 색으로 칠하며 영어 문장을 듣는다 ----
  static const _coloringTemplates = <(String, String, IconData, String)>[
    // 이름, 한글, 아이콘, 그림 종류
    ('sports car', '스포츠카', Icons.directions_car_rounded, 'car'),
    ('family car', '자동차', Icons.directions_car_filled_rounded, 'car'),
    ('SUV', 'SUV', Icons.airport_shuttle_rounded, 'car'),
    ('pickup truck', '픽업트럭', Icons.local_shipping_rounded, 'truck'),
    ('dump truck', '덤프트럭', Icons.local_shipping_rounded, 'truck'),
    ('bus', '버스', Icons.directions_bus_rounded, 'truck'),
    ('fire truck', '소방차', Icons.fire_truck_rounded, 'truck'),
    ('police car', '경찰차', Icons.local_police_rounded, 'car'),
    ('ambulance', '구급차', Icons.medical_services_rounded, 'truck'),
    ('excavator', '굴착기', Icons.construction_rounded, 'truck'),
    ('train', '기차', Icons.train_rounded, 'truck'),
    ('airplane', '비행기', Icons.flight_rounded, 'plane'),
    ('house', '집', Icons.home_rounded, 'house'),
    ('castle', '성', Icons.castle_rounded, 'house'),
    ('tree house', '나무집', Icons.park_rounded, 'house'),
    ('tent', '텐트', Icons.cabin_rounded, 'house'),
    ('cat', '고양이', Icons.pets_rounded, 'animal'),
    ('dog', '강아지', Icons.pets_rounded, 'animal'),
    ('dinosaur', '공룡', Icons.pets_rounded, 'animal'),
    ('fish', '물고기', Icons.set_meal_rounded, 'fish'),
    ('rocket', '로켓', Icons.rocket_launch_rounded, 'rocket'),
    ('hot air balloon', '열기구', Icons.air_rounded, 'balloon'),
    ('ice cream', '아이스크림', Icons.icecream_rounded, 'icecream'),
    ('rainbow', '무지개', Icons.wb_sunny_rounded, 'rainbow'),
  ];

  Future<void> _tapPaint(_ColorTheme t) async {
    if (!_clearedColors.contains(t.word)) {
      final token = ++_speechToken;
      await _tts.stop();
      if (token == _speechToken && mounted) {
        await _tts.speakEnglish('Learn ${t.word} first!');
      }
      return;
    }
    setState(() => _paintWord = t.word);
    final token = ++_speechToken;
    await _tts.stop();
    if (token == _speechToken && mounted) await _tts.speakEnglish(t.word);
  }

  Future<void> _paintRegion(String region) async {
    final word = _paintWord;
    final template = _coloringTemplates[_coloringTemplate];
    if (word == null) {
      final token = ++_speechToken;
      await _tts.stop();
      if (token == _speechToken && mounted) {
        await _tts.speakEnglish('Choose a color first!');
      }
      return;
    }
    final theme = _colorThemes.firstWhere((t) => t.word == word);
    setState(() {
      _coloringFills['${template.$1}:$region'] = theme.color;
      _coloringDone = ['main', 'top', 'detail']
          .every((r) => _coloringFills.containsKey('${template.$1}:$r'));
      if (_coloringDone) _celebrating = true;
    });
    final token = ++_speechToken;
    await _tts.stop();
    if (token != _speechToken || !mounted) return;
    await _tts.speakEnglish('$word ${template.$1}!');
    if (_coloringDone && token == _speechToken && mounted) {
      await _tts.speakEnglish('Great job! Beautiful ${template.$1}!');
    }
  }

  Widget _coloringCard() {
    final template = _coloringTemplates[_coloringTemplate];
    Color fillOf(String region) =>
        _coloringFills['${template.$1}:$region'] ?? Colors.white;

    Widget regionButton(String region, Alignment alignment) {
      return Align(
        alignment: alignment,
        child: Semantics(
          button: true,
          label: 'paint $region',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => unawaited(_paintRegion(region)),
            child: const SizedBox(width: 150, height: 130),
          ),
        ),
      );
    }

    final left = Column(
      children: [
        _stagePrompt('Color the ${template.$1}!'),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFCFD8DC), width: 4),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ColoringPainter(
                      kind: template.$4,
                      main: fillOf('main'),
                      top: fillOf('top'),
                      detail: fillOf('detail'),
                    ),
                  ),
                ),
                regionButton('top', Alignment.topCenter),
                regionButton('main', Alignment.center),
                regionButton('detail', Alignment.bottomCenter),
                if (_coloringDone)
                  const Positioned(
                      top: 16, right: 16, child: _StarBurst()),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // 도안 고르기: 자동차·집·동물 등 테마를 한 줄로 넘긴다.
        SizedBox(
          height: 74,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _coloringTemplates.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final t = _coloringTemplates[i];
              final selected = i == _coloringTemplate;
              return Semantics(
                button: true,
                label: 'template ${t.$1}',
                child: ExcludeSemantics(
                  child: Material(
                    color: selected
                        ? const Color(0xFFFFF3E0)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: () => setState(() {
                        _coloringTemplate = i;
                        _coloringDone = ['main', 'top', 'detail'].every(
                            (r) => _coloringFills
                                .containsKey('${t.$1}:$r'));
                        _celebrating = false;
                      }),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: 92,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFFB8C00)
                                : const Color(0xFFCFD8DC),
                            width: selected ? 4 : 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(t.$3,
                                size: 30,
                                color: const Color(0xFF12345B)),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(t.$1,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF12345B))),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );

    final right = Column(
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: 'back to color room',
              child: IconButton.filled(
                onPressed: () {
                  setState(() {
                    _inColoring = false;
                    _inColorRoom = true;
                    _celebrating = false;
                  });
                  unawaited(_announceCurrent());
                },
                icon: const Icon(Icons.arrow_back_rounded, size: 30),
                style: IconButton.styleFrom(
                  fixedSize: const Size(60, 60),
                  backgroundColor: const Color(0xFFE3F2FD),
                  foregroundColor: const Color(0xFF12345B),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _stagePrompt('Choose a color!')),
          ],
        ),
        const SizedBox(height: 8),
        if (_clearedColors.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Learn a color first!',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFB8C00))),
          ),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.05,
            ),
            itemCount: _colorThemes.length,
            itemBuilder: (_, i) {
              final t = _colorThemes[i];
              final unlocked = _clearedColors.contains(t.word);
              final selected = _paintWord == t.word;
              return Semantics(
                button: true,
                label: 'paint ${t.word}',
                child: ExcludeSemantics(
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: () => unawaited(_tapPaint(t)),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF12345B)
                                : const Color(0xFFCFD8DC),
                            width: selected ? 5 : 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: unlocked
                                  ? t.color
                                  : const Color(0xFFECEFF1),
                              child: unlocked
                                  ? null
                                  : const Icon(Icons.lock_rounded,
                                      size: 20,
                                      color: Color(0xFF90A4AE)),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(t.word,
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: unlocked
                                          ? const Color(0xFF12345B)
                                          : const Color(0xFF90A4AE))),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
    return _stageShell(left: left, right: right, leftFlex: 7, rightFlex: 5);
  }

  /// red 5단계 진행 점. 지금 단계만 빨강으로 채운다.
  Widget _stageDots(int current) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < 5; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        CircleAvatar(
          radius: i == current ? 11 : 8,
          backgroundColor: i == current ? _theme.color
              : const Color(0xFFCFD8DC),
        ),
      ],
    ],
  );

  Widget _meetColorCard() {
    final objects = _theme.objects;
    Widget btn(_ColorObject o) {
      final tapped = _tappedColorObject == o.english;
      return Semantics(
        button: true,
        label: o.english,
        child: Material(
          color: tapped
              ? o.color.withValues(alpha: 0.07)
              : const Color(0xFFFFFBF9),
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            onTap: () => unawaited(_tapColorObject(o)),
            borderRadius: BorderRadius.circular(28),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: tapped
                      ? o.color.withValues(alpha: 0.65)
                      : _theme.border,
                  width: tapped ? 5 : 2,
                ),
              ),
              child: Center(
                child: AnimatedScale(
                  scale: tapped ? 1.18 : 1,
                  duration: const Duration(milliseconds: 220),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _colorObjectArt(o),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final left = Column(
      children: [
        for (var r = 0; r < 2; r++) ...[
          if (r > 0) const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: btn(objects[r * 2])),
                const SizedBox(width: 12),
                Expanded(child: btn(objects[r * 2 + 1])),
              ],
            ),
          ),
        ],
      ],
    );
    final right = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stagePrompt('Look! ${_theme.title}!'),
        const SizedBox(height: 18),
        CircleAvatar(radius: 64, backgroundColor: _theme.color),
        const SizedBox(height: 12),
        Text(
          _theme.word,
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: _theme.color,
          ),
        ),
        const SizedBox(height: 22),
        _stageDots(0),
      ],
    );
    return _stageShell(left: left, right: right, onNext: _advanceColorStage);
  }

  List<(String, String, IconData, Color)> get _matchItems => _theme.matchItems;
  List<String> get _matchWordOrder => _theme.matchWordOrder;

  Future<void> _finishMatchDrag(Offset point, Size size) async {
    final objectName = _matchDragObject;
    if (objectName == null || _matchCompleted) return;
    final item = _matchItems.firstWhere((e) => e.$1 == objectName);
    // 놓은 위치가 어느 단어 칸인지 판정한다. 칸을 조금 넓혀
    // 유아 손가락이 경계에 걸려도 가까운 단어로 잡히게 한다.
    String? word;
    for (var i = 0; i < _matchWordOrder.length; i++) {
      final rect = _matchWordRect(i, size).inflate(18);
      if (rect.contains(point)) word = _matchWordOrder[i];
    }
    if (word == null) {
      // 단어 칸 밖에서 놓으면 줄만 사라지고 다시 그을 수 있다.
      setState(() {
        _matchDragObject = null;
        _matchDragPoint = null;
      });
      return;
    }
    if (word != item.$2) {
      // 잘못 연결하면 줄이 사라지고 벌점 없이 다시 시도한다.
      _showMatchPop(null, _matchWrong + 1 >= 2
          ? 'Look! ${item.$2} ${item.$1}.'
          : 'Try again!', wrong: true);
      setState(() {
        _matchDragObject = null;
        _matchDragPoint = null;
        _matchWrong++;
        _curious = true;
        _feedback = _matchWrong >= 2
            ? 'Look! ${item.$2} ${item.$1}.'
            : 'Try again!';
      });
      final token = ++_speechToken;
      await _tts.stop();
      if (token == _speechToken && mounted) await _tts.speakEnglish(_feedback!);
      return;
    }
    final last = _matchDone.length + 1 >= _matchItems.length;
    _showMatchPop(item, last ? 'Great! ${item.$2} ${item.$1}!' : '${item.$2} ${item.$1}!');
    setState(() {
      _matchDone.add(item.$2);
      _matchDragObject = null;
      _matchDragPoint = null;
      _curious = false;
      _feedback = last ? 'Great job!' : '${item.$2} ${item.$1}!';
      if (last) {
        _matchCompleted = true;
        _celebrating = true;
        _stars++;
      }
    });
    if (last) {
      _sessionLog.add({
        'at': DateTime.now().toIso8601String(),
        'item': 'color-${_theme.word}-match',
        'category': '색',
        'age': _age.name,
        'retry': _matchWrong > 0,
      });
      unawaited(_saveSessionLog());
    }
    final token = ++_speechToken;
    await _tts.stop();
    if (token == _speechToken && mounted) {
      await _tts.speakEnglish(
        last ? '${_theme.roomItem}! ${_theme.word.split('').join(', ')}. ${_theme.word}!' : '${item.$2} ${item.$1}!',
      );
    }
  }

  Rect _matchObjectRect(int i, Size size) {
    final rowH = size.height / _matchItems.length;
    final gap = _matchRowGap(rowH);
    return Rect.fromLTWH(0, i * rowH + gap, size.width * 0.34, rowH - gap * 2);
  }

  Rect _matchWordRect(int i, Size size) {
    final rowH = size.height / _matchWordOrder.length;
    final gap = _matchRowGap(rowH);
    return Rect.fromLTWH(
      size.width * 0.66,
      i * rowH + gap,
      size.width * 0.34,
      rowH - gap * 2,
    );
  }

  /// 줄 사이 간격. 폰 가로처럼 한 줄이 낮으면 간격을 줄여 칸을 키운다.
  double _matchRowGap(double rowH) => rowH < 64 ? 3 : (rowH < 96 ? 5 : 8);

  void _clearMatchPop() {
    _matchPopTimer?.cancel();
    _matchPopTimer = null;
    _matchPop = null;
    _matchPopText = null;
    _matchPopWrong = false;
  }

  void _showMatchPop(
    (String, String, IconData, Color)? item,
    String text, {
    bool wrong = false,
  }) {
    _matchPopTimer?.cancel();
    final seq = ++_matchPopSeq;
    _matchPop = item;
    _matchPopText = text;
    _matchPopWrong = wrong;
    // 아이가 그림을 볼 수 있게 약 1.3초(마지막 쌍은 조금 더) 보여 준 뒤 사라진다.
    final last = item != null && _matchDone.length + 1 >= _matchItems.length;
    _matchPopTimer = Timer(
      Duration(milliseconds: wrong ? 1100 : (last ? 1600 : 1300)),
      () {
        if (!mounted || seq != _matchPopSeq) return;
        setState(_clearMatchPop);
      },
    );
  }

  Widget _matchHeader(bool compact) {
    if (!compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stagePrompt('Draw a line!'),
          const SizedBox(height: 8),
          _stageDots(1),
        ],
      );
    }
    // 폰 가로: 호롱이·제목·듣기·진행 점(완료 시 다음 버튼)을 한 줄로 합친다.
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const _Horongi(size: 38),
          const SizedBox(width: 8),
          const Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Draw a line!',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF12345B),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Listen again',
            child: IconButton.filled(
              onPressed: () => unawaited(_announceCurrent()),
              icon: const Icon(Icons.volume_up_rounded, size: 24),
              style: IconButton.styleFrom(
                fixedSize: const Size(42, 42),
                minimumSize: const Size(42, 42),
                padding: EdgeInsets.zero,
                backgroundColor: const Color(0xFFE3F2FD),
                foregroundColor: const Color(0xFF12345B),
                shape: const CircleBorder(),
              ),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                CircleAvatar(
                  radius: i == 1 ? 8 : 6,
                  backgroundColor:
                      i == 1 ? _theme.color : const Color(0xFFCFD8DC),
                ),
              ],
            ],
          ),
          if (_matchCompleted) ...[
            const SizedBox(width: 12),
            const Icon(Icons.star_rounded, color: Color(0xFFF9A825), size: 32),
            const SizedBox(width: 8),
            SizedBox(
              width: 110,
              height: 42,
              child: _iconButton(
                icon: Icons.arrow_forward_rounded,
                tooltip: 'Next',
                onPressed: _advanceColorStage,
                filled: true,
                background: const Color(0xFF43A047),
                iconSize: 28,
                height: 42,
              ),
            ),
          ] else
            const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _matchColorCard() {
    return LayoutBuilder(
      builder: (context, outer) {
        final compact = outer.maxHeight <= 430 ||
            MediaQuery.sizeOf(context).height <= 460;
        return _PlayCard(
          padding: compact ? 8 : 20,
          child: Column(
            children: [
              _matchHeader(compact),
              SizedBox(height: compact ? 4 : 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final size = Size(c.maxWidth, c.maxHeight);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) {
                        if (_matchCompleted) return;
                        for (var i = 0; i < _matchItems.length; i++) {
                          final item = _matchItems[i];
                          if (_matchDone.contains(item.$2)) continue;
                          if (_matchObjectRect(
                            i,
                            size,
                          ).inflate(14).contains(details.localPosition)) {
                            setState(() {
                              _matchDragObject = item.$1;
                              _matchDragPoint = details.localPosition;
                            });
                            return;
                          }
                        }
                      },
                      onPanUpdate: (details) {
                        if (_matchDragObject == null) return;
                        setState(() => _matchDragPoint = details.localPosition);
                      },
                      onPanEnd: (_) {
                        final point = _matchDragPoint;
                        if (point != null) {
                          unawaited(_finishMatchDrag(point, size));
                        }
                      },
                      onPanCancel: () => setState(() {
                        _matchDragObject = null;
                        _matchDragPoint = null;
                      }),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // 연결된 줄과 긋는 중인 줄은 물건·단어 아래에 깐다.
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _MatchLinePainter(
                                items: _matchItems,
                                wordOrder: _matchWordOrder,
                                done: _matchDone,
                                dragObject: _matchDragObject,
                                dragPoint: _matchDragPoint,
                              ),
                            ),
                          ),
                          for (var i = 0; i < _matchItems.length; i++)
                            Positioned.fromRect(
                              rect: _matchObjectRect(i, size),
                              child: _matchObjectTile(_matchItems[i]),
                            ),
                          for (var i = 0; i < _matchWordOrder.length; i++)
                            Positioned.fromRect(
                              rect: _matchWordRect(i, size),
                              child: _matchWordTile(_matchWordOrder[i]),
                            ),
                          // 정답 연결 그림 팝업: 줄을 잇는 가운데 공간 위에 뜬다.
                          Positioned(
                            left: size.width * 0.34,
                            width: size.width * 0.32,
                            top: 0,
                            bottom: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  switchInCurve: Curves.easeOutBack,
                                  switchOutCurve: Curves.easeIn,
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: animation,
                                          child: child,
                                        ),
                                      ),
                                  child: _matchPopText == null
                                      ? const SizedBox.shrink()
                                      : _MatchPopCard(
                                          key: ValueKey(
                                            'match-pop-$_matchPopSeq',
                                          ),
                                          item: _matchPop,
                                          text: _matchPopText!,
                                          wrong: _matchPopWrong,
                                          maxHeight: size.height,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (_matchCompleted && !compact) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _StarBurst(),
                    SizedBox(
                      width: 240,
                      child: _iconButton(
                        icon: Icons.arrow_forward_rounded,
                        tooltip: 'Next',
                        onPressed: _advanceColorStage,
                        filled: true,
                        background: const Color(0xFF43A047),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _matchObjectTile((String, String, IconData, Color) item) {
    final done = _matchDone.contains(item.$2);
    final dragging = _matchDragObject == item.$1;
    return Semantics(
      container: true,
      label: 'match ${item.$1}',
      // 안쪽 물건 이름 글자가 라벨과 합쳐지지 않게 분리한다.
      child: ExcludeSemantics(
        child: AnimatedScale(
          scale: dragging ? 1.08 : 1,
          duration: const Duration(milliseconds: 180),
          child: Container(
            decoration: BoxDecoration(
              color: done || dragging
                  ? item.$4.withValues(alpha: 0.12)
                  : const Color(0xFFFFFBF9),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: item.$4.withValues(alpha: done || dragging ? 0.9 : 0.45),
                width: done || dragging ? 6 : 3,
              ),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.$3, size: 92, color: item.$4),
                    const SizedBox(width: 18),
                    Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF12345B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _matchWordTile(String word) {
    final item = _matchItems.firstWhere((e) => e.$2 == word);
    final done = _matchDone.contains(word);
    return Semantics(
      container: true,
      label: 'word $word',
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            color: done
                ? item.$4.withValues(alpha: 0.12)
                : const Color(0xFFFFFBF9),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: item.$4.withValues(alpha: done ? 0.9 : 0.45),
              width: done ? 6 : 3,
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(radius: 22, backgroundColor: item.$4),
                  const SizedBox(width: 16),
                  Text(
                    word,
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: item.$4,
                    ),
                  ),
                  if (done) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.check_circle_rounded, size: 40, color: item.$4),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<(String, IconData, Color, bool)> get _sortItems => _theme.sortItems;

  Future<void> _dropSort(String name, bool targetBasket) async {
    if (_sortDone || _locked || _sortPlaced.contains(name)) return;
    final item = _sortItems.firstWhere((e) => e.$1 == name);
    if (targetBasket != item.$4) {
      // 잘못 넣으면 물건은 제자리로 돌아가고 벌점 없이 다시 시도한다.
      setState(() {
        _sortWrong++;
        _curious = true;
        _feedback = _sortWrong >= 2 ? 'Look! ${item.$1}.' : 'Try again!';
      });
      final token = ++_speechToken;
      await _tts.stop();
      if (token == _speechToken && mounted) await _tts.speakEnglish(_feedback!);
      return;
    }
    final last = _sortPlaced.length + 1 >= _sortItems.length;
    setState(() {
      _sortPlaced.add(name);
      _curious = false;
      _feedback = last ? 'Great job!' : null;
      if (last) {
        _sortDone = true;
        _celebrating = true;
        _stars++;
      }
    });
    if (last) {
      _sessionLog.add({
        'at': DateTime.now().toIso8601String(),
        'item': 'color-${_theme.word}-sort',
        'category': '색',
        'age': _age.name,
        'retry': _sortWrong > 0,
      });
      unawaited(_saveSessionLog());
    }
    final token = ++_speechToken;
    await _tts.stop();
    if (token == _speechToken && mounted) {
      await _tts.speakEnglish(last ? '$name. Great job!' : name);
    }
  }

  Widget _sortColorCard() {
    Widget itemArt((String, IconData, Color, bool) item, double size) =>
        Icon(item.$2, size: size, color: item.$3);

    // 물건 카드: 유아 손가락이 닿기 크게, 끌면 크게 따라온다.
    // 두 번 터치 미리듣기와 섞이지 않게 이 단계는 드래그만 쓴다.
    Widget draggableItem((String, IconData, Color, bool) item) {
      if (_sortPlaced.contains(item.$1)) {
        // 넣은 자리는 빈 칸으로 남겨 나머지 물건 위치가 흔들리지 않는다.
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F9FB),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFD7E6EF), width: 2),
          ),
          child: const Center(
            child: Icon(
              Icons.check_rounded,
              size: 44,
              color: Color(0xFFB9D9EA),
            ),
          ),
        );
      }
      final card = Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFD7E6EF), width: 3),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
        ),
        child: Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: itemArt(item, 132)),
        ),
      );
      return Semantics(
        label: 'drag ${item.$1}',
        child: Draggable<String>(
          data: item.$1,
          maxSimultaneousDrags: 1,
          feedback: Material(
            color: Colors.transparent,
            child: Container(
              width: 168,
              height: 168,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: item.$3, width: 5),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 16),
                ],
              ),
              child: Center(child: itemArt(item, 116)),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.25, child: card),
          child: card,
        ),
      );
    }

    Widget basket(bool target) {
      final placed = _sortItems
          .where((e) => e.$4 == target && _sortPlaced.contains(e.$1))
          .toList();
      return Semantics(
        label: target ? '${_theme.word} basket' : 'not ${_theme.word} basket',
        child: DragTarget<String>(
          onWillAcceptWithDetails: (details) =>
              !_sortPlaced.contains(details.data),
          onAcceptWithDetails: (details) =>
              unawaited(_dropSort(details.data, target)),
          builder: (context, candidate, rejected) {
            final hovering = candidate.isNotEmpty;
            // 안쪽 'red' 글자가 바구니 라벨과 합쳐지지 않게 분리한다.
            return ExcludeSemantics(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: target ? _theme.light : const Color(0xFFECEFF1),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: target ? _theme.color : const Color(0xFF607D8B),
                    width: hovering ? 8 : 5,
                  ),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (target)
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: _theme.color,
                              )
                            else
                              const Icon(
                                Icons.close_rounded,
                                size: 52,
                                color: Color(0xFF607D8B),
                              ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.shopping_basket_rounded,
                              size: 56,
                              color: target
                                  ? _theme.color
                                  : const Color(0xFF607D8B),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              target ? _theme.word : 'not ${_theme.word}',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                color: target
                                    ? _theme.color
                                    : const Color(0xFF607D8B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // 넣은 물건이 바구니 안에 모여 진행이 눈에 보인다.
                        SizedBox(
                          height: 52,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // 빈 자리 3개를 옅게 보여 넣어 모으는
                              // 놀이임을 알린다.
                              for (var i = 0; i < 3; i++) ...[
                                if (i < placed.length)
                                  ExcludeSemantics(
                                    child: itemArt(placed[i], 48),
                                  )
                                else
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: target
                                            ? _theme.border
                                            : const Color(0xFFCFD8DC),
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 10),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    // 왼쪽: 물건 6개 나열(3열×2행). 오른쪽: 바구니 2개.
    final left = Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < 3; col++) ...[
                  if (col > 0) const SizedBox(width: 12),
                  Expanded(child: draggableItem(_sortItems[row * 3 + col])),
                ],
              ],
            ),
          ),
        ],
      ],
    );
    final right = Column(
      children: [
        _stagePrompt('Drag and sort.'),
        const SizedBox(height: 12),
        Expanded(child: basket(true)),
        const SizedBox(height: 12),
        Expanded(child: basket(false)),
        const SizedBox(height: 12),
        _stageDots(2),
      ],
    );
    return _stageShell(
      left: left,
      right: right,
      onNext: _sortDone ? _advanceColorStage : null,
    );
  }

  Future<void> _traceLetter(int i, double delta) async {
    if (_traceDone) return;
    final before = _trace[i];
    setState(() => _trace[i] = (_trace[i] + delta).clamp(0, 1));
    if (before < 1 && _trace[i] >= 1) {
      final token = ++_speechToken;
      await _tts.stop();
      if (token == _speechToken && mounted) await _tts.speakEnglish(_theme.word.replaceAll(' ', '')[i]);
      if (_trace.take(_theme.word.replaceAll(' ', '').length).every((v) => v >= 1) && mounted) {
        setState(() {
          _traceDone = true;
          _celebrating = true;
          _stars++;
          _feedback = 'Great job! ${_theme.word}!';
          if (!_roomItems.contains(_theme.roomItem))
            _roomItems = [..._roomItems, _theme.roomItem];
          _clearedColors.add(_theme.word);
        });
        _sessionLog.add({
          'at': DateTime.now().toIso8601String(),
          'item': 'color-${_theme.word}-trace',
          'category': '색',
          'age': _age.name,
          'retry': false,
        });
        unawaited(_saveSessionLog());
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setStringList('annex_toddler_room_v1', _roomItems);
          await prefs.setStringList(
            'annex_toddler_color_room_v1',
            _clearedColors.toList(),
          );
        } catch (_) {}
        final t2 = ++_speechToken;
        await _tts.stop();
        if (t2 == _speechToken && mounted)
          await _tts.speakEnglish('${_theme.word.split('').join(', ')}. ${_theme.word}! Great job!');
      }
    }
  }

  Widget _traceColorCard() {
    // 안내문 'Trace red.'와 같은 소문자로 맞춰 단어 모양을 그대로 익힌다.
    final letters = _theme.word.replaceAll(' ', '').split('');
    // 따라 그을 길을 점선 상자·시작 점·화살표·점선 밑줄로 보여 준다.
    final left = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < letters.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Semantics(
                button: true,
                label: 'trace ${letters[i]}',
                child: GestureDetector(
                  onTap: () => unawaited(_traceLetter(i, 0.34)),
                  onPanUpdate: (_) => unawaited(_traceLetter(i, 0.08)),
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: _DashedGuidePainter(done: _trace[i] >= 1),
                      child: SizedBox(
                        width: letters.length > 6 ? 72 : letters.length > 4 ? 98 : 150,
                        height: 320,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Positioned(
                              top: 14,
                              left: 16,
                              child: CircleAvatar(
                                radius: 9,
                                backgroundColor: Color(0xFF12345B),
                              ),
                            ),
                            const Positioned(
                              top: 8,
                              right: 12,
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 30,
                                color: Color(0xFF12345B),
                              ),
                            ),
                            AnimatedScale(
                              scale: _trace[i] >= 1 ? 1.12 : 1,
                              duration: const Duration(milliseconds: 220),
                              child: Stack(
                                children: [
                                  Text(
                                    letters[i],
                                    style: TextStyle(
                                      fontSize: letters.length > 6 ? 88 : letters.length > 4 ? 124 : 168,
                                      fontWeight: FontWeight.w900,
                                      foreground: Paint()
                                        ..style = PaintingStyle.stroke
                                        ..strokeWidth = 3
                                        ..color = const Color(0xFF90A4AE),
                                    ),
                                  ),
                                  Text(
                                    letters[i],
                                    style: TextStyle(
                                      fontSize: letters.length > 6 ? 88 : letters.length > 4 ? 124 : 168,
                                      fontWeight: FontWeight.w900,
                                      color: _theme.color.withValues(
                                        alpha: _trace[i] == 0
                                            ? 0
                                            : (0.45 + 0.55 * _trace[i]).clamp(
                                                0,
                                                1,
                                              ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 24; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              const CircleAvatar(radius: 4, backgroundColor: Color(0xFF90A4AE)),
            ],
          ],
        ),
      ],
    );
    final right = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stagePrompt('Trace ${_theme.word}.'),
        const SizedBox(height: 16),
        // 호롱이 방 성장: 배운 색 물건이 방 선반에 남는다.
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _theme.light,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _theme.border, width: 3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _Horongi(size: 56),
              const SizedBox(width: 12),
              // 'red apple' 글자와 같은 빨강 사과로 둔다.
              Icon(_theme.roomIcon, size: 56, color: _theme.color),
              const SizedBox(width: 10),
              Text(
                _theme.roomItem,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF12345B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _stageDots(4),
        if (_traceDone) ...[const SizedBox(height: 12), const _StarBurst()],
      ],
    );
    return _stageShell(
      left: left,
      right: right,
      onNext: _traceDone
          ? () {
              setState(() {
                _inColorFlow = false;
                _inColorRoom = true;
                _feedback = null;
                _celebrating = false;
                _locked = false;
              });
              unawaited(_announceCurrent());
            }
          : null,
    );
  }

  Widget _creativeCard() {
    const palette = [
      Color(0xFFE53935), // 빨강
      Color(0xFFFDD835), // 노랑
      Color(0xFF43A047), // 초록
      Color(0xFF1E88E5), // 파랑
      Color(0xFF8E24AA), // 보라
    ];
    const shapeIcons = [
      Icons.apple_rounded,
      Icons.circle_rounded,
      Icons.square_rounded,
      Icons.change_history_rounded,
      Icons.star_rounded,
      Icons.favorite_rounded,
      Icons.cloud_rounded,
    ];
    return _PlayCard(
      child: Row(
        key: const Key('toddler-creative-split'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 38,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _Horongi(size: 64),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final color in palette)
                      AnimatedScale(
                        scale: _paint == color ? 1.18 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: InkWell(
                          onTap: () => setState(() => _paint = color),
                          borderRadius: BorderRadius.circular(28),
                          child: CircleAvatar(radius: 26, backgroundColor: color),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final icon in [
                      Icons.star_rounded,
                      Icons.favorite_rounded,
                      Icons.local_florist_rounded,
                    ]) ...[
                      Expanded(
                        child: _iconButton(
                          icon: icon,
                          tooltip: '스티커 붙이기',
                          onPressed: () => setState(() => _stickers.add(icon)),
                          filled: true,
                          iconSize: 30,
                          height: 54,
                        ),
                      ),
                      if (icon != Icons.local_florist_rounded)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                if (_stickers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < _stickers.length; i++)
                            Icon(
                              _stickers[i],
                              size: 28,
                              color: const Color(0xFFF9A825),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 62,
            child: LayoutBuilder(
              builder: (context, c) {
                const cols = 4;
                const spacing = 10.0;
                const rows = 2;
                final tileW = (c.maxWidth - spacing * (cols - 1)) / cols;
                final tileH = (c.maxHeight - spacing * (rows - 1)) / rows;
                final ratio = (tileW > 0 && tileH > 0)
                    ? (tileW / tileH).clamp(0.8, 2.2)
                    : 1.2;
                return GridView.count(
                  crossAxisCount: cols,
                  childAspectRatio: ratio,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: spacing,
                  crossAxisSpacing: spacing,
                  children: [
                    for (var i = 0; i < shapeIcons.length; i++)
                      InkWell(
                        onTap: () {
                          setState(() => _shapes[i] = _paint);
                          final blueApple =
                              i == 0 && _paint == const Color(0xFF1E88E5);
                          setState(
                            () => _feedback = blueApple
                                ? '우와! 파란 사과네! 이 사과는 어떤 맛이 날까?'
                                : '예쁘게 칠했어요. 호롱이 방이 꾸며지고 있어요.',
                          );
                          unawaited(_tts.speakKorean(_feedback!));
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          decoration: BoxDecoration(
                            color: (_shapes[i] ?? Colors.white).withValues(
                              alpha: 0.9,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF9ED7F2),
                              width: 3,
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Icon(
                                shapeIcons[i],
                                size: 64,
                                color: _shapes[i] == null
                                    ? const Color(0xFF5B8DB8)
                                    : const Color(0xFF12345B),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _lifeCard() {
    final done = _lifeNext >= _lifeSteps.length;
    return _PlayCard(
      child: Row(
        key: const Key('toddler-life-split'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 36,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _Horongi(size: 76),
                const SizedBox(height: 10),
                Text(
                  done ? '깨끗하게 씻었어요!' : '손 씻기 순서 찾기',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF12345B),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var s = 0; s < _lifeSteps.length; s++)
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: s < _lifeNext
                              ? const Color(0xFF43A047)
                              : const Color(0xFFDCEEF8),
                          border: Border.all(
                            color: const Color(0xFF287BC1),
                            width: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (done)
                  _iconButton(
                    icon: Icons.replay_rounded,
                    tooltip: '다시 해 보기',
                    onPressed: () => setState(() {
                      _lifeNext = 0;
                      _celebrating = false;
                    }),
                    filled: true,
                    background: const Color(0xFF43A047),
                    iconSize: 30,
                    height: 54,
                  )
                else
                  OutlinedButton.icon(
                    key: const Key('toddler-life-clock-btn'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EarlyMathClockScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.access_time_rounded),
                    label: const Text('시계 읽기 놀이'),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 64,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _lifeSteps.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      decoration: BoxDecoration(
                        color: i < _lifeNext
                            ? const Color(0xFFC8E6C9)
                            : i == _lifeNext
                            ? const Color(0xFFFFF3E0)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF9ED7F2),
                          width: 2,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: Key('toddler-life-step-$i'),
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            if (i == _lifeNext) {
                              setState(() {
                                _lifeNext++;
                                if (_lifeNext >= _lifeSteps.length) {
                                  _stars++;
                                  _celebrating = true;
                                }
                              });
                              if (_mode == ToddlerPlayMode.today) {
                                unawaited(_saveTodayProgress());
                              }
                              unawaited(
                                _tts.speakKorean(
                                  _lifeNext >= _lifeSteps.length
                                      ? '깨끗하게 씻었어요. 잘했어요!'
                                      : '좋아요. 다음 순서예요.',
                                ),
                              );
                            } else {
                              setState(() {
                                _curious = true;
                                _feedback = '아하! 호롱이랑 빛나는 순서부터 찾아볼까?';
                              });
                              unawaited(_tts.speakKorean(_feedback!));
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  i < _lifeNext
                                      ? Icons.check_circle_rounded
                                      : Icons.water_drop_rounded,
                                  size: 28,
                                  color: i < _lifeNext
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFF287BC1),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _lifeSteps[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF12345B),
                                    ),
                                  ),
                                ),
                                // 오른쪽 1~5 순서 번호는 정답 노출 방지를 위해 숨긴다.
                                if (i < _lifeNext)
                                  const Icon(
                                    Icons.done_rounded,
                                    color: Color(0xFF2E7D32),
                                    size: 22,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class _HorongHeader extends StatelessWidget {
  const _HorongHeader({
    required this.bounce,
    required this.celebrating,
    required this.curious,
    required this.feedback,
    required this.stars,
  });

  final AnimationController bounce;
  final bool celebrating;
  final bool curious;
  final String? feedback;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF9ED7F2), width: 2),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: bounce,
            builder: (context, child) {
              final t = Curves.easeInOut.transform(bounce.value);
              return Transform.translate(
                offset: Offset(0, celebrating ? -10 * t : -4 * t),
                child: Transform.rotate(
                  angle: celebrating
                      ? 0.06 * (t - 0.5)
                      : curious
                      ? 0.14
                      : 0,
                  child: child,
                ),
              );
            },
            child: const _Horongi(size: 60),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: Text(
                feedback ?? '호롱이',
                key: ValueKey(feedback ?? 'hello'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF12345B),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 호롱이 부엉이. 아이콘 대신 간단한 그림으로 캐릭터를 세운다.
class _Horongi extends StatelessWidget {
  const _Horongi({this.size = 64});
  final double size;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.86,
            height: size * 0.92,
            decoration: const BoxDecoration(
              color: Color(0xFF8D6E63),
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            top: size * 0.08,
            left: size * 0.12,
            child: Icon(
              Icons.change_history_rounded,
              size: size * 0.28,
              color: const Color(0xFF6D4C41),
            ),
          ),
          Positioned(
            top: size * 0.08,
            right: size * 0.12,
            child: Icon(
              Icons.change_history_rounded,
              size: size * 0.28,
              color: const Color(0xFF6D4C41),
            ),
          ),
          Positioned(
            top: size * 0.28,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: size * 0.17,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: size * 0.08,
                    backgroundColor: const Color(0xFF263238),
                  ),
                ),
                SizedBox(width: size * 0.08),
                CircleAvatar(
                  radius: size * 0.17,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: size * 0.08,
                    backgroundColor: const Color(0xFF263238),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: size * 0.24,
            child: Icon(
              Icons.arrow_drop_down_rounded,
              size: size * 0.34,
              color: const Color(0xFFF9A825),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarBurst extends StatelessWidget {
  const _StarBurst();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < 7; i++)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 520 + i * 60),
              curve: Curves.easeOut,
              builder: (context, t, child) {
                final angle = (i / 7) * math.pi * 2;
                return Transform.translate(
                  offset: Offset(
                    math.cos(angle) * 72 * t,
                    math.sin(angle) * 20 * t - 8 * t,
                  ),
                  child: Opacity(
                    opacity: (1 - t * 0.55).clamp(0, 1),
                    child: child,
                  ),
                );
              },
              child: const Icon(
                Icons.star_rounded,
                color: Color(0xFFF9A825),
                size: 28,
              ),
            ),
        ],
      ),
    );
  }
}

/// 2단계 줄긋기: 연결된 줄은 그 색으로 남고, 긋는 중인 줄은
/// 물건 오른쪽 끝에서 손가락까지 따라온다.
/// 줄긋기 정답 때 연결 공간 가운데에 뿅 나타나는 그림 팝업.
class _MatchPopCard extends StatelessWidget {
  const _MatchPopCard({
    super.key,
    required this.item,
    required this.text,
    required this.wrong,
    required this.maxHeight,
  });

  final (String, String, IconData, Color)? item;
  final String text;
  final bool wrong;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final it = item;
    final accent = wrong
        ? const Color(0xFFFFB74D)
        : (it?.$4 ?? const Color(0xFF9ED7F2));
    final border = Color.lerp(accent, const Color(0xFF12345B), 0.25)!;
    final card = Container(
      key: const Key('match-pop-card'),
      width: 230,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: border, width: 4),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 190,
            height: 140,
            child: wrong || it == null
                ? const Center(child: _Horongi(size: 110))
                : CustomPaint(
                    painter: _MatchPopArtPainter(
                      noun: it.$1,
                      icon: it.$3,
                      color: it.$4,
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: wrong
                    ? const Color(0xFF12345B)
                    : Color.lerp(accent, Colors.black, 0.25),
              ),
            ),
          ),
        ],
      ),
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.max(maxHeight, 40) * 4),
          child: card,
        ),
      ),
    );
  }
}

/// 팝업 그림. 사물 이름별로 귀여운 벡터 그림을 실제 색으로 칠한다.
/// 따로 그리지 않은 사물은 같은 색의 아이콘 글꼴로 크게 그린다.
class _MatchPopArtPainter extends CustomPainter {
  const _MatchPopArtPainter({
    required this.noun,
    required this.icon,
    required this.color,
  });

  final String noun;
  final IconData icon;
  final Color color;

  Color get _ink => Color.lerp(color, Colors.black, 0.38)!;
  static const _cheek = Color(0x66FF8A80);
  static const _leaf = Color(0xFF43A047);
  static const _stem = Color(0xFF6D4C41);

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _shape(Canvas c, Path p, {double w = 4}) {
    c.drawPath(p, _fill(color));
    c.drawPath(p, _stroke(_ink, w));
  }

  void _face(Canvas c, Offset at, double s) {
    final eye = _fill(const Color(0xFF263238));
    c.drawCircle(at + Offset(-9 * s, 0), 3.6 * s, eye);
    c.drawCircle(at + Offset(9 * s, 0), 3.6 * s, eye);
    c.drawCircle(at + Offset(-10.2 * s, -1.3 * s), 1.3 * s, _fill(Colors.white));
    c.drawCircle(at + Offset(7.8 * s, -1.3 * s), 1.3 * s, _fill(Colors.white));
    final smile = Path()
      ..moveTo(at.dx - 5 * s, at.dy + 6 * s)
      ..quadraticBezierTo(at.dx, at.dy + 11 * s, at.dx + 5 * s, at.dy + 6 * s);
    c.drawPath(smile, _stroke(const Color(0xFF263238), 2.2 * s));
    c.drawOval(
      Rect.fromCenter(center: at + Offset(-16 * s, 5 * s), width: 9 * s, height: 5 * s),
      _fill(_cheek),
    );
    c.drawOval(
      Rect.fromCenter(center: at + Offset(16 * s, 5 * s), width: 9 * s, height: 5 * s),
      _fill(_cheek),
    );
  }

  void _sparkles(Canvas c) {
    final p = _fill(const Color(0xFFFFD54F));
    for (final (o, r) in [
      (const Offset(16, 22), 7.0),
      (const Offset(184, 30), 5.5),
      (const Offset(176, 118), 6.0),
    ]) {
      final path = Path();
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final rr = i.isEven ? r : r * 0.38;
        final pt = o + Offset(math.cos(a) * rr, math.sin(a) * rr);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      c.drawPath(path, p);
    }
  }

  Path _starPath(Offset o, double r, {double inner = 0.48}) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r * inner;
      final pt = o + Offset(math.cos(a) * rr, math.sin(a) * rr);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }

  Path _heartPath(Rect r) {
    final w = r.width, h = r.height, l = r.left, t = r.top;
    return Path()
      ..moveTo(l + w / 2, t + h)
      ..cubicTo(l - w * 0.1, t + h * 0.55, l + w * 0.05, t, l + w * 0.28, t)
      ..cubicTo(l + w * 0.42, t, l + w * 0.5, t + h * 0.12, l + w / 2, t + h * 0.24)
      ..cubicTo(l + w * 0.5, t + h * 0.12, l + w * 0.58, t, l + w * 0.72, t)
      ..cubicTo(l + w * 0.95, t, l + w * 1.1, t + h * 0.55, l + w / 2, t + h)
      ..close();
  }

  void _leafAt(Canvas c, Offset base, double angle, double len) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(angle);
    final p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -len * 0.42, len, 0)
      ..quadraticBezierTo(len * 0.5, len * 0.42, 0, 0)
      ..close();
    c.drawPath(p, _fill(_leaf));
    c.drawPath(p, _stroke(const Color(0xFF2E7D32), 2));
    c.restore();
  }

  void _apple(Canvas c, {bool pear = false}) {
    final body = pear
        ? (Path()
          ..moveTo(95, 30)
          ..cubicTo(70, 30, 72, 62, 58, 78)
          ..cubicTo(36, 100, 52, 134, 95, 134)
          ..cubicTo(138, 134, 154, 100, 132, 78)
          ..cubicTo(118, 62, 120, 30, 95, 30)
          ..close())
        : (Path()
          ..moveTo(95, 44)
          ..cubicTo(70, 26, 34, 40, 36, 80)
          ..cubicTo(38, 112, 62, 134, 80, 134)
          ..cubicTo(90, 134, 92, 128, 95, 128)
          ..cubicTo(98, 128, 100, 134, 110, 134)
          ..cubicTo(128, 134, 152, 112, 154, 80)
          ..cubicTo(156, 40, 120, 26, 95, 44)
          ..close());
    _shape(c, body);
    c.drawLine(const Offset(95, 42), const Offset(99, 18), _stroke(_stem, 5));
    _leafAt(c, const Offset(99, 24), -0.5, 30);
    c.drawOval(
      Rect.fromCenter(center: const Offset(62, 70), width: 12, height: 22),
      _fill(Colors.white.withValues(alpha: 0.45)),
    );
    _face(c, Offset(95, pear ? 98 : 88), 1.1);
  }

  void _car(Canvas c) {
    const wheel = Color(0xFF37474F);
    final cabin = Path()
      ..moveTo(58, 70)
      ..lineTo(72, 38)
      ..quadraticBezierTo(75, 32, 84, 32)
      ..lineTo(122, 32)
      ..quadraticBezierTo(130, 32, 134, 40)
      ..lineTo(146, 70)
      ..close();
    _shape(c, cabin);
    final window = Paint()..color = const Color(0xFFE1F5FE);
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(76, 40, 22, 24), const Radius.circular(5)),
      window,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(104, 40, 24, 24), const Radius.circular(5)),
      window,
    );
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 66, 144, 44),
        const Radius.circular(18),
      ));
    _shape(c, body);
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(156, 76, 10, 10), const Radius.circular(3)),
      _fill(const Color(0xFFFFF59D)),
    );
    for (final x in [58.0, 134.0]) {
      c.drawCircle(Offset(x, 110), 17, _fill(wheel));
      c.drawCircle(Offset(x, 110), 7, _fill(const Color(0xFFCFD8DC)));
    }
    _face(c, const Offset(96, 84), 0.9);
  }

  void _star(Canvas c) {
    _shape(c, _starPath(const Offset(95, 74), 62), w: 4.5);
    _face(c, const Offset(95, 72), 1.1);
  }

  void _heart(Canvas c) {
    _shape(c, _heartPath(const Rect.fromLTWH(36, 22, 118, 108)));
    _face(c, const Offset(95, 70), 1.1);
  }

  void _tree(Canvas c) {
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(84, 92, 22, 42), const Radius.circular(5)),
      _fill(_stem),
    );
    final crown = Path()
      ..moveTo(95, 8)
      ..lineTo(140, 62)
      ..lineTo(124, 62)
      ..lineTo(154, 104)
      ..lineTo(36, 104)
      ..lineTo(66, 62)
      ..lineTo(50, 62)
      ..close();
    _shape(c, crown);
    _face(c, const Offset(95, 80), 1);
  }

  void _flower(Canvas c, {bool tulip = false, bool rose = false}) {
    c.drawLine(const Offset(95, 70), const Offset(95, 136), _stroke(_leaf, 5));
    _leafAt(c, const Offset(95, 112), 0.5, 28);
    _leafAt(c, const Offset(95, 104), math.pi - 0.5, 28);
    if (tulip) {
      final p = Path()
        ..moveTo(62, 30)
        ..lineTo(74, 46)
        ..lineTo(95, 26)
        ..lineTo(116, 46)
        ..lineTo(128, 30)
        ..quadraticBezierTo(134, 84, 95, 88)
        ..quadraticBezierTo(56, 84, 62, 30)
        ..close();
      _shape(c, p);
      _face(c, const Offset(95, 62), 0.9);
      return;
    }
    final petals = rose ? 6 : 7;
    for (var i = 0; i < petals; i++) {
      final a = i * math.pi * 2 / petals;
      final o = const Offset(95, 52) + Offset(math.cos(a) * 24, math.sin(a) * 24);
      c.drawCircle(o, 19, _fill(color));
      c.drawCircle(o, 19, _stroke(_ink, 3));
    }
    c.drawCircle(const Offset(95, 52), 30, _fill(color));
    if (rose) {
      c.drawArc(Rect.fromCircle(center: const Offset(95, 52), radius: 14), 0, 4.5, false, _stroke(_ink, 2.5));
    }
    _face(c, const Offset(95, 52), 0.95);
  }

  void _sun(Canvas c, {bool sunset = false}) {
    final o = Offset(95, sunset ? 70 : 72);
    final ray = _stroke(color, 7);
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      c.drawLine(o + Offset(math.cos(a) * 44, math.sin(a) * 44),
          o + Offset(math.cos(a) * 60, math.sin(a) * 60), ray);
    }
    c.drawCircle(o, 38, _fill(color));
    c.drawCircle(o, 38, _stroke(_ink, 4));
    if (sunset) {
      c.drawRect(Rect.fromLTWH(10, o.dy + 8, 170, 60), _fill(Colors.white));
      c.drawLine(Offset(14, o.dy + 10), Offset(176, o.dy + 10), _stroke(const Color(0xFF90A4AE), 3));
    }
    _face(c, o + const Offset(0, -2), 1.1);
  }

  void _cloud(Canvas c, {bool snow = false}) {
    final p = Path()
      ..addOval(const Rect.fromLTWH(30, 62, 60, 52))
      ..addOval(const Rect.fromLTWH(62, 34, 70, 70))
      ..addOval(const Rect.fromLTWH(104, 56, 58, 56))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(40, 80, 112, 34), const Radius.circular(16)));
    final outline = color.computeLuminance() > 0.8 ? const Color(0xFF78909C) : _ink;
    c.drawPath(p, _fill(color));
    c.drawPath(p, _stroke(outline, 4));
    if (snow) {
      for (final o in [const Offset(60, 126), const Offset(95, 132), const Offset(130, 126)]) {
        c.drawCircle(o, 4, _fill(const Color(0xFF90CAF9)));
      }
    }
    _face(c, const Offset(95, 80), 1.05);
  }

  void _drop(Canvas c, {bool sea = false}) {
    if (sea) {
      final p = Path()..moveTo(16, 70);
      for (var x = 16.0; x <= 174; x += 2) {
        p.lineTo(x, 70 + math.sin(x / 12) * 8);
      }
      p.lineTo(174, 124);
      p.lineTo(16, 124);
      p.close();
      _shape(c, p);
      _face(c, const Offset(95, 98), 1);
      return;
    }
    final p = Path()
      ..moveTo(95, 12)
      ..cubicTo(120, 52, 146, 72, 146, 94)
      ..cubicTo(146, 122, 124, 136, 95, 136)
      ..cubicTo(66, 136, 44, 122, 44, 94)
      ..cubicTo(44, 72, 70, 52, 95, 12)
      ..close();
    _shape(c, p);
    _face(c, const Offset(95, 94), 1.05);
  }

  void _moon(Canvas c, {bool night = false}) {
    if (night) {
      c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(30, 14, 130, 116), const Radius.circular(22)),
        _fill(color),
      );
      c.drawCircle(const Offset(128, 42), 3, _fill(const Color(0xFFFFF59D)));
      c.drawCircle(const Offset(58, 100), 2.5, _fill(const Color(0xFFFFF59D)));
    }
    final p = Path()
      ..moveTo(118, 16)
      ..cubicTo(60, 20, 40, 100, 92, 130)
      ..cubicTo(120, 142, 150, 128, 158, 110)
      ..cubicTo(104, 122, 84, 50, 118, 16)
      ..close();
    c.drawPath(p, _fill(night ? const Color(0xFFFFF59D) : color));
    c.drawPath(p, _stroke(night ? const Color(0xFFF9A825) : _ink, 4));
    if (!night) _face(c, const Offset(104, 80), 0.8);
  }

  void _ball(Canvas c, {bool balloon = false, bool coin = false}) {
    final o = Offset(95, balloon ? 62 : 74);
    final r = coin ? 50.0 : 54.0;
    c.drawCircle(o, r, _fill(color));
    c.drawCircle(o, r, _stroke(color.computeLuminance() > 0.8 ? const Color(0xFF78909C) : _ink, 4));
    c.drawCircle(o + const Offset(-20, -22), 10, _fill(Colors.white.withValues(alpha: 0.45)));
    if (coin) {
      c.drawCircle(o, r - 10, _stroke(_ink.withValues(alpha: 0.6), 3));
    }
    if (balloon) {
      final s = Path()
        ..moveTo(95, 116)
        ..quadraticBezierTo(86, 126, 96, 138);
      c.drawPath(s, _stroke(const Color(0xFF78909C), 2.5));
      c.drawPath(Path()..moveTo(88, 116)..lineTo(102, 116)..lineTo(95, 110)..close(), _fill(_ink));
    }
    _face(c, o, 1.1);
  }

  void _circleFruit(Canvas c, {bool small = false}) {
    // orange / pot-like round fruit
    final o = const Offset(95, 78);
    c.drawCircle(o, small ? 46 : 54, _fill(color));
    c.drawCircle(o, small ? 46 : 54, _stroke(_ink, 4));
    _leafAt(c, const Offset(97, 26), -0.4, 28);
    c.drawLine(const Offset(95, 30), const Offset(95, 22), _stroke(_stem, 4));
    _face(c, o + const Offset(0, 4), 1.1);
  }

  void _iconFallback(Canvas c, Size size) {
    final light = color.computeLuminance() > 0.8;
    TextPainter paint(Color col) => TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 124,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: col,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final tp = paint(color);
    final at = Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2);
    if (light) {
      final back = paint(const Color(0xFF78909C));
      for (final d in [const Offset(-2, 0), const Offset(2, 0), const Offset(0, -2), const Offset(0, 2)]) {
        back.paint(c, at + d);
      }
    }
    tp.paint(c, at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 190, size.height / 140);
    // soft colored halo behind the picture
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(95, 76), width: 170, height: 124),
      _fill(color.withValues(alpha: color.computeLuminance() > 0.8 ? 0.10 : 0.14)),
    );
    _sparkles(canvas);
    switch (noun) {
      case 'apple':
        _apple(canvas);
      case 'pear':
        _apple(canvas, pear: true);
      case 'car':
        _car(canvas);
      case 'star':
        _star(canvas);
      case 'heart':
        _heart(canvas);
      case 'tree':
        _tree(canvas);
      case 'flower':
        _flower(canvas);
      case 'rose':
        _flower(canvas, rose: true);
      case 'tulip':
        _flower(canvas, tulip: true);
      case 'sun':
        _sun(canvas);
      case 'sunset':
        _sun(canvas, sunset: true);
      case 'cloud':
        _cloud(canvas);
      case 'snow':
        _cloud(canvas, snow: true);
      case 'drop':
        _drop(canvas);
      case 'sea':
        _drop(canvas, sea: true);
      case 'moon':
        _moon(canvas);
      case 'night':
        _moon(canvas, night: true);
      case 'ball':
        _ball(canvas);
      case 'balloon':
        _ball(canvas, balloon: true);
      case 'coin':
        _ball(canvas, coin: true);
      case 'orange':
        _circleFruit(canvas);
      default:
        _iconFallback(canvas, const Size(190, 140));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MatchPopArtPainter old) =>
      old.noun != noun || old.color != color || old.icon != icon;
}

class _MatchLinePainter extends CustomPainter {
  const _MatchLinePainter({
    required this.items,
    required this.wordOrder,
    required this.done,
    required this.dragObject,
    required this.dragPoint,
  });

  final List<(String, String, IconData, Color)> items;
  final List<String> wordOrder;
  final Set<String> done;
  final String? dragObject;
  final Offset? dragPoint;

  Offset _objectAnchor(int i, Size size) =>
      Offset(size.width * 0.34, size.height / items.length * (i + 0.5));

  Offset _wordAnchor(String word, Size size) {
    final i = wordOrder.indexOf(word);
    return Offset(
      size.width * 0.66,
      size.height / wordOrder.length * (i + 0.5),
    );
  }

  void _line(Canvas canvas, Offset a, Offset b, Color color) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawLine(a, b, outline);
    canvas.drawLine(a, b, paint);
    canvas.drawCircle(a, 13, Paint()..color = color);
    canvas.drawCircle(b, 13, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (done.contains(item.$2)) {
        _line(
          canvas,
          _objectAnchor(i, size),
          _wordAnchor(item.$2, size),
          item.$4,
        );
      }
    }
    if (dragObject != null && dragPoint != null) {
      final i = items.indexWhere((e) => e.$1 == dragObject);
      if (i >= 0) {
        _line(canvas, _objectAnchor(i, size), dragPoint!, items[i].$4);
      }
    }
  }

  @override
  bool shouldRepaint(_MatchLinePainter old) =>
      old.done != done ||
      old.dragObject != dragObject ||
      old.dragPoint != dragPoint;
}

/// 따라 쓰기 안내선: 점선 둥근 상자.
class _DashedGuidePainter extends CustomPainter {
  const _DashedGuidePainter({required this.done});
  final bool done;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = done ? const Color(0xFFE53935) : const Color(0xFF90A4AE);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      const Radius.circular(24),
    );
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = (d + 14).clamp(0, metric.length);
        canvas.drawPath(metric.extractPath(d, end.toDouble()), paint);
        d += 24;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedGuidePainter old) => old.done != done;
}

class _PlayCard extends StatelessWidget {
  const _PlayCard({required this.child, this.padding = 20});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF9ED7F2), width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: child,
    );
  }
}


/// 색칠 도안 그림. 종류마다 큰 영역 3개(main·top·detail)를
/// 굵은 윤곽선으로 그려 유아가 눌러 칠하기 쉽게 한다.
class _ColoringPainter extends CustomPainter {
  const _ColoringPainter({
    required this.kind,
    required this.main,
    required this.top,
    required this.detail,
  });
  final String kind;
  final Color main;
  final Color top;
  final Color detail;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF263238);
    void shape(Path path, Color color) {
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(path, outline);
    }

    Path rrect(double x, double y, double ww, double hh, double r) =>
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              Rect.fromLTWH(w * x, h * y, w * ww, h * hh),
              Radius.circular(r)));
    Path circle(double x, double y, double r) =>
        Path()..addOval(Rect.fromCircle(
            center: Offset(w * x, h * y), radius: w * r));
    Path poly(List<(double, double)> pts) {
      final path = Path()..moveTo(w * pts.first.$1, h * pts.first.$2);
      for (final pt in pts.skip(1)) {
        path.lineTo(w * pt.$1, h * pt.$2);
      }
      return path..close();
    }

    switch (kind) {
      case 'car':
        shape(rrect(0.08, 0.52, 0.84, 0.24, 40), main);
        shape(poly([(0.24, 0.52), (0.36, 0.30), (0.64, 0.30), (0.78, 0.52)]), top);
        shape(circle(0.26, 0.78, 0.09), detail);
        shape(circle(0.74, 0.78, 0.09), detail);
      case 'truck':
        shape(rrect(0.06, 0.40, 0.56, 0.36, 24), main);
        shape(poly([(0.62, 0.76), (0.62, 0.48), (0.78, 0.48), (0.92, 0.62), (0.92, 0.76)]), top);
        shape(circle(0.24, 0.80, 0.09), detail);
        shape(circle(0.76, 0.80, 0.09), detail);
      case 'plane':
        shape(poly([(0.08, 0.58), (0.30, 0.42), (0.78, 0.42), (0.92, 0.30), (0.94, 0.58), (0.78, 0.66), (0.30, 0.66)]), main);
        shape(poly([(0.42, 0.62), (0.62, 0.62), (0.74, 0.86), (0.52, 0.86)]), top);
        shape(circle(0.30, 0.54, 0.045), detail);
        shape(circle(0.48, 0.54, 0.045), detail);
        shape(circle(0.66, 0.54, 0.045), detail);
      case 'house':
        shape(rrect(0.24, 0.44, 0.52, 0.44, 16), main);
        shape(poly([(0.16, 0.46), (0.50, 0.16), (0.84, 0.46)]), top);
        shape(rrect(0.43, 0.62, 0.14, 0.26, 30), detail);
      case 'animal':
        shape(circle(0.50, 0.62, 0.24), main);
        shape(circle(0.50, 0.34, 0.17), top);
        shape(poly([(0.36, 0.24), (0.34, 0.08), (0.46, 0.18)]), detail);
        shape(poly([(0.64, 0.24), (0.66, 0.08), (0.54, 0.18)]), detail);
      case 'fish':
        shape(poly([(0.14, 0.50), (0.38, 0.28), (0.68, 0.30), (0.68, 0.70), (0.38, 0.72)]), main);
        shape(poly([(0.68, 0.50), (0.90, 0.30), (0.90, 0.70)]), top);
        shape(circle(0.32, 0.46, 0.04), detail);
      case 'rocket':
        shape(poly([(0.50, 0.08), (0.66, 0.34), (0.66, 0.68), (0.34, 0.68), (0.34, 0.34)]), main);
        shape(circle(0.50, 0.40, 0.09), top);
        shape(poly([(0.34, 0.58), (0.18, 0.82), (0.34, 0.82)]), detail);
        shape(poly([(0.66, 0.58), (0.82, 0.82), (0.66, 0.82)]), detail);
      case 'balloon':
        shape(circle(0.50, 0.36, 0.26), main);
        shape(poly([(0.38, 0.58), (0.62, 0.58), (0.56, 0.74), (0.44, 0.74)]), top);
        shape(rrect(0.40, 0.74, 0.20, 0.14, 12), detail);
      case 'icecream':
        shape(circle(0.50, 0.30, 0.20), main);
        shape(poly([(0.32, 0.44), (0.68, 0.44), (0.50, 0.90)]), top);
        shape(circle(0.50, 0.12, 0.06), detail);
      case 'rainbow':
        for (var i = 0; i < 3; i++) {
          final color = [main, top, detail][i];
          final rect = Rect.fromCircle(
              center: Offset(w * 0.5, h * 0.82), radius: w * (0.38 - i * 0.09));
          canvas.drawArc(rect, 3.14, 3.14, false,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = w * 0.075
                ..color = color);
          canvas.drawArc(rect, 3.14, 3.14, false, outline..strokeWidth = 3);
        }
        shape(circle(0.16, 0.82, 0.09), Colors.white);
        shape(circle(0.84, 0.82, 0.09), Colors.white);
      default:
        shape(circle(0.5, 0.5, 0.3), main);
    }
  }

  @override
  bool shouldRepaint(_ColoringPainter old) =>
      kind != old.kind || main != old.main || top != old.top || detail != old.detail;
}
