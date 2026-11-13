// ignore_for_file: avoid_print
// dart run tool/import_abr_words.dart
//
// [참고용 보관] ABR 800단어 PDF 파서·병합 스크립트.
// 초등 단어장은 tool/generate_elementary_pos_json.dart (품사별)로 운영합니다.
// abr_raw.txt는 단어 선정 참고용만 — 자동 JSON 편입하지 마세요.
//
// (레거시) ABR 800단어 → 초등 테마(일차별 + 기존 갈래 보강) 병합
import 'dart:convert';
import 'dart:io';

void main() {
  final rawPath = 'tool/data/abr_raw.txt';
  final jsonPath = 'assets/words/elementary_words.json';
  final raw = File(rawPath).readAsStringSync();
  final entries = _parseAbr(raw);
  if (entries.length != 800) {
    print('경고: 파싱 ${entries.length}개 (기대 800)');
  }

  final root =
      jsonDecode(File(jsonPath).readAsStringSync()) as Map<String, dynamic>;
  final themes =
      (root['themes'] as List).cast<Map<String, dynamic>>();

  final elementary = themes
      .where((t) =>
          t['grade'] == 'elementary' &&
          !(t['id'] as String).startsWith('abr_'))
      .toList();
  final nonElementary =
      themes.where((t) => t['grade'] != 'elementary').toList();

  // 기존 초등 테마에 ABR 단어 보강(영어 철자 일치 시 ABR 뜻 추가, 테마 간 중복 허용)
  var crossThemeAdds = 0;
  for (final e in entries) {
    for (final theme in elementary) {
      if (theme['id'].toString().startsWith('abr_')) continue;
      final words = theme['words'] as List;
      final hit = words.any(
        (w) => _enKey((w as Map)['en'] as String) == _enKey(e.en),
      );
      if (!hit) continue;
      final duplicate = words.any((w) {
        final map = w as Map;
        return map['en'] == e.en && map['ko'] == e.ko;
      });
      if (duplicate) continue;
      words.add({'en': e.en, 'ko': e.ko});
      crossThemeAdds++;
    }
  }

  // ABR 일차 테마 (1~27일차, 30개씩·27일차 20개)
  final dayThemes = <Map<String, dynamic>>[];
  for (var day = 1; day <= 27; day++) {
    final start = (day - 1) * 30 + 1;
    final end = day < 27 ? day * 30 : 800;
    final dayWords = entries.where((e) => e.num >= start && e.num <= end).toList()
      ..sort((a, b) => a.num.compareTo(b.num));
    final id = 'abr_day_${day.toString().padLeft(2, '0')}';
    dayThemes.add({
      'id': id,
      'grade': 'elementary',
      'name_ko': 'ABR $day일차 ($start~$end)',
      'name_en': 'ABR Day $day ($start–$end)',
      'words': dayWords.map((e) => {'en': e.en, 'ko': e.ko}).toList(),
    });
  }

  // 의미 갈래 테마 (ABR 목록 기준 자동 분류, 다른 테마와 중복 허용)
  final semanticThemes = _buildSemanticThemes(entries);

  final newElementary = [
    ...elementary,
    ...semanticThemes,
    ...dayThemes,
  ];

  root['themes'] = [...newElementary, ...nonElementary];
  File(jsonPath).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(root),
  );

  final elemCount = newElementary
      .fold<int>(0, (s, t) => s + (t['words'] as List).length);
  print('ABR 파싱: ${entries.length}단어');
  print('기존 갈래 보강 추가: $crossThemeAdds건');
  print(
    '신규 테마: 의미 ${semanticThemes.length}개 + 일차 ${dayThemes.length}개',
  );
  print('초등 총 ${newElementary.length}테마 / $elemCount 단어(중복 포함)');
  print('저장: $jsonPath');
}

class _AbrEntry {
  _AbrEntry({required this.num, required this.en, required this.ko});
  final int num;
  final String en;
  final String ko;
}

String _enKey(String en) =>
    en.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

List<_AbrEntry> _parseAbr(String raw) {
  final entries = <_AbrEntry>[];
  final lineRe = RegExp(
    r'(\d+)\s+(.+?)\s+('
    r'[\u3131-\uD7A3~<>0-9.,!?/\s가-힣A-Za-z]+?'
    r')(?=\s+\d+\s|$)',
  );

  for (final line in raw.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('Day') ||
        trimmed.contains('Copyright') ||
        trimmed.startsWith('--')) {
      continue;
    }
    for (final m in lineRe.allMatches(trimmed)) {
      final num = int.parse(m.group(1)!);
      final en = m.group(2)!.trim();
      final ko = m.group(3)!.trim();
      entries.add(_AbrEntry(num: num, en: en, ko: ko));
    }
  }

  entries.sort((a, b) => a.num.compareTo(b.num));
  return entries;
}

/// ABR 800단어 의미 갈래 (테마별 암기용, 단어 중복 허용)
const _semanticThemeDefs = {
  'abr_people': (
    ko: 'ABR · 사람·가족',
    en: 'ABR · People & Family',
    keys: {
      'baby', 'boy', 'girl', 'child', 'kid', 'man', 'woman', 'people', 'person',
      'mother', 'mom', 'father', 'dad', 'parent', 'son', 'daughter', 'brother',
      'sister', 'family', 'friend', 'aunt', 'uncle', 'cousin', 'grandmother',
      'grandma', 'grandpa', 'mr.', 'mrs.', 'sir', 'lady', 'king', 'queen',
      'classmate', 'student', 'teacher', 'doctor', 'nurse', 'police', 'pilot',
      'captain', 'he', 'she', 'we', 'you', 'i', 'they', 'who',
    },
  ),
  'abr_school': (
    ko: 'ABR · 학교·학습',
    en: 'ABR · School & Study',
    keys: {
      'school', 'class', 'lesson', 'library', 'book', 'notebook', 'note',
      'pen', 'pencil', 'eraser', 'ruler', 'chalk', 'paper', 'page', 'desk',
      'chair', 'dictionary', 'diary', 'homework', 'test', 'exam', 'study',
      'learn', 'read', 'write', 'draw', 'spell', 'question', 'answer',
      'problem', 'score', 'computer', 'crayon', 'count', 'math', 'english',
    },
  ),
  'abr_food': (
    ko: 'ABR · 음식',
    en: 'ABR · Food & Drink',
    keys: {
      'apple', 'banana', 'bread', 'rice', 'water', 'milk', 'egg', 'meat',
      'fish', 'soup', 'salad', 'cake', 'candy', 'juice', 'tea', 'coffee',
      'pizza', 'hamburger', 'chicken', 'cheese', 'butter', 'breakfast',
      'lunch', 'dinner', 'supper', 'eat', 'drink', 'cook', 'restaurant',
      'potato', 'tomato', 'grape', 'melon', 'pear', 'strawberry', 'salt',
      'sugar', 'food', 'hungry', 'thirsty', 'taste', 'fork', 'spoon',
      'chopstick', 'bowl', 'dish', 'cup', 'bottle',
    },
  ),
  'abr_animals': (
    ko: 'ABR · 동물',
    en: 'ABR · Animals',
    keys: {
      'animal', 'cat', 'dog', 'bird', 'horse', 'cow', 'pig', 'sheep', 'duck',
      'chicken', 'rabbit', 'mouse', 'lion', 'tiger', 'bear', 'monkey', 'deer',
      'dolphin', 'hen', 'zoo', 'pet',
    },
  ),
  'abr_nature': (
    ko: 'ABR · 자연·날씨',
    en: 'ABR · Nature & Weather',
    keys: {
      'tree', 'flower', 'grass', 'leaf', 'sun', 'moon', 'star', 'sky', 'cloud',
      'rain', 'snow', 'wind', 'river', 'lake', 'sea', 'beach', 'mountain',
      'island', 'earth', 'forest', 'garden', 'stone', 'rock', 'sand', 'fire',
      'spring', 'summer', 'autumn', 'fall', 'winter', 'season', 'weather',
      'storm', 'rainbow', 'hot', 'cold', 'warm', 'wet', 'dry',
    },
  ),
  'abr_home': (
    ko: 'ABR · 집·생활',
    en: 'ABR · Home & Daily Life',
    keys: {
      'house', 'home', 'room', 'door', 'window', 'wall', 'floor', 'roof', 'bed',
      'table', 'kitchen', 'bathroom', 'bath', 'key', 'lamp', 'clock', 'phone',
      'telephone', 'television', 'tv', 'fridge', 'apartment', 'address', 'yard',
      'curtain', 'mirror', 'stairs', 'chair', 'sofa', 'wear', 'wash', 'wake',
      'sleep', 'open', 'close', 'clean', 'brush',
    },
  ),
  'abr_body': (
    ko: 'ABR · 몸',
    en: 'ABR · Body',
    keys: {
      'head', 'hair', 'face', 'eye', 'ear', 'nose', 'mouth', 'tooth', 'neck',
      'shoulder', 'arm', 'hand', 'finger', 'leg', 'knee', 'foot', 'body',
      'heart', 'lip', 'back', 'sick', 'hurt', 'tired',
    },
  ),
  'abr_colors': (
    ko: 'ABR · 색·모양·크기',
    en: 'ABR · Colors, Shapes & Size',
    keys: {
      'red', 'blue', 'yellow', 'green', 'orange', 'purple', 'pink', 'brown',
      'black', 'white', 'gray', 'gold', 'silver', 'color', 'light', 'dark',
      'bright', 'deep', 'round', 'square', 'circle', 'line', 'shape', 'size',
      'big', 'small', 'large', 'little', 'long', 'short', 'tall', 'high',
      'low', 'wide', 'narrow', 'thick', 'thin', 'heavy',
    },
  ),
  'abr_places': (
    ko: 'ABR · 장소·교통',
    en: 'ABR · Places & Transport',
    keys: {
      'park', 'market', 'store', 'shop', 'hospital', 'hotel', 'airport',
      'station', 'subway', 'bus', 'car', 'train', 'taxi', 'boat', 'ship',
      'plane', 'bicycle', 'road', 'street', 'city', 'town', 'village',
      'country', 'world', 'place', 'map', 'north', 'south', 'east', 'west',
      'center', 'office', 'bank', 'church', 'temple', 'museum', 'camp',
      'beach', 'farm', 'field', 'hall', 'restaurant', 'supermarket',
    },
  ),
  'abr_actions': (
    ko: 'ABR · 동작·동사',
    en: 'ABR · Actions & Verbs',
    keys: {
      'go', 'come', 'run', 'walk', 'jump', 'swim', 'fly', 'ride', 'drive',
      'play', 'work', 'make', 'do', 'get', 'give', 'take', 'put', 'pull',
      'push', 'carry', 'bring', 'send', 'buy', 'sell', 'pay', 'find', 'look',
      'see', 'hear', 'listen', 'speak', 'talk', 'say', 'tell', 'ask', 'call',
      'help', 'love', 'hate', 'like', 'want', 'need', 'know', 'think', 'feel',
      'believe', 'hope', 'try', 'begin', 'start', 'finish', 'stop', 'win',
      'lose', 'fight', 'hit', 'kick', 'throw', 'catch', 'climb', 'dance',
      'sing', 'laugh', 'cry', 'smile', 'eat', 'drink', 'cut', 'draw', 'write',
      'read', 'learn', 'teach', 'study', 'remember', 'forget', 'wait', 'visit',
      'move', 'turn', 'open', 'close', 'change', 'grow', 'build', 'break',
    },
  ),
  'abr_emotions': (
    ko: 'ABR · 감정·성격',
    en: 'ABR · Feelings & Traits',
    keys: {
      'happy', 'sad', 'angry', 'afraid', 'glad', 'gentle', 'kind', 'nice',
      'good', 'bad', 'great', 'fun', 'sorry', 'mad', 'quiet', 'loud', 'brave',
      'busy', 'free', 'safe', 'danger', 'lucky', 'proud', 'shy', 'surprise',
      'wonder', 'enjoy', 'worry', 'excited', 'beautiful', 'pretty', 'stupid',
      'smart', 'rich', 'poor', 'famous', 'strange', 'same', 'different',
    },
  ),
  'abr_time': (
    ko: 'ABR · 시간·숫자',
    en: 'ABR · Time & Numbers',
    keys: {
      'morning', 'afternoon', 'evening', 'night', 'today', 'tomorrow',
      'yesterday', 'tonight', 'day', 'week', 'month', 'year', 'hour', 'minute',
      'time', 'early', 'late', 'always', 'often', 'never', 'once', 'again',
      'soon', 'now', 'then', 'when', 'calendar', 'date', 'birthday', 'holiday',
      'vacation', 'o\'clock', 'hundred', 'thousand', 'million', 'zero', 'one',
      'two', 'first', 'last', 'next', 'before', 'after', 'ago', 'until',
    },
  ),
};

List<Map<String, dynamic>> _buildSemanticThemes(List<_AbrEntry> entries) {
  final themes = <Map<String, dynamic>>[];
  for (final def in _semanticThemeDefs.entries) {
    final meta = def.value;
    final words = <Map<String, String>>[];
    for (final e in entries) {
      if (meta.keys.contains(_enKey(e.en))) {
        words.add({'en': e.en, 'ko': e.ko});
      }
    }
    if (words.isEmpty) continue;
    themes.add({
      'id': def.key,
      'grade': 'elementary',
      'name_ko': meta.ko,
      'name_en': meta.en,
      'words': words,
    });
  }
  return themes;
}
