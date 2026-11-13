import 'package:morpheusmath/features/korean/data/korean_dictation_sentence_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_spelling.dart';

/// 문장 받아쓰기 1~20단계.
///
/// 1단계는 2어절, 20단계는 20어절이다. 단계가 올라가면 목적어를
/// 기초 어휘의 더 어려운 구간에서 고른다. 사람·장소·동사는 문장이
/// 성립하도록 적은 목록으로 고정하고, 그 목록도 어휘 자산에 있는 말만 쓴다.
class KoreanSentenceDictationBank {
  KoreanSentenceDictationBank._();

  static const levelCount = 20;
  static const sentencesPerLevel = 50;

  /// 1단계는 2어절, 20단계는 20어절이다.
  /// 2어절부터 20어절까지는 19칸이라, 19단계와 20단계는 모두 20어절이고
  /// 20단계가 더 어려운 어휘를 쓴다.
  static int eojeolCount(int level) {
    final count = level + 1;
    if (count > 20) return 20;
    return count;
  }

  static final _cache = <int, List<KoreanDictationSentenceQuestion>>{};

  static const dictionaryVerbs = ['보다', '찾다', '있다', '놀다', '가다', '오다'];

  static String? vocabularyStem(String surface) {
    if (_functionWords.contains(surface)) return null;
    for (final suffix in _stemSuffixes) {
      if (surface.length > suffix.length && surface.endsWith(suffix)) {
        return surface.substring(0, surface.length - suffix.length);
      }
    }
    return surface;
  }

  static Future<List<KoreanDictationSentenceQuestion>> loadLevel(
    int level,
  ) async {
    final normalized = level.clamp(1, levelCount).toInt();
    final cached = _cache[normalized];
    if (cached != null) return cached;
    final built = build(
      await KoreanFoundationVocabularyRepository.load(),
      normalized,
    );
    _cache[normalized] = built;
    return built;
  }

  static List<KoreanDictationSentenceQuestion> build(
    List<KoreanFoundationVocabularyEntry> entries,
    int level,
  ) {
    if (level < 1 || level > levelCount) {
      throw ArgumentError.value(level, 'level', '문장 받아쓰기는 1단계부터 20단계입니다.');
    }
    final pools = _Pools.from(entries);
    final window = pools.window(level);
    final seen = <String>{};
    final questions = <KoreanDictationSentenceQuestion>[];
    for (var index = 0; index < sentencesPerLevel; index++) {
      var attempt = 0;
      late KoreanDictationSentenceQuestion question;
      while (true) {
        question = _compose(level, index, attempt, pools, window);
        if (seen.add(question.sentence)) break;
        attempt++;
        if (attempt > 12) {
          throw StateError('문장이 겹칩니다. level=$level index=$index');
        }
      }
      questions.add(question);
    }
    return questions;
  }

  static KoreanDictationSentenceQuestion _compose(
    int level,
    int index,
    int attempt,
    _Pools pools,
    List<String> window,
  ) {
    final length = eojeolCount(level);
    final pattern = _patterns[length];
    if (pattern == null || pattern.length != length) {
      throw StateError('받아쓰기 $length어절 틀이 맞지 않습니다.');
    }
    final salt = level * 1000 + index * 17 + attempt * 53;
    final cast = _Cast.pick(pools, window, pattern, salt);
    final tokens = <KoreanDictationTokenQuestion>[];
    for (var tokenIndex = 0; tokenIndex < pattern.length; tokenIndex++) {
      final slot = pattern[tokenIndex];
      final answer = cast.surface(slot);
      tokens.add(
        KoreanDictationTokenQuestion(
          id: 'dict-s-$level-${(index + 1).toString().padLeft(2, '0')}-t$tokenIndex',
          answer: answer,
          choices: KoreanEojeol.choicesFor(
            answer: answer,
            alternates: cast.alternates(slot, pools, window),
            salt: salt + tokenIndex * 3,
            level: level,
            swapParticle: _nounSlots.contains(slot),
          ),
        ),
      );
    }
    return KoreanDictationSentenceQuestion(
      id: 'dict-s-$level-${(index + 1).toString().padLeft(2, '0')}',
      levelNumber: level,
      tokens: tokens,
    );
  }
}

enum _Slot {
  timeDay,
  timePart,
  place,
  place2,
  owner,
  owner2,
  subject,
  subject2,
  withPerson,
  withPerson2,
  together,
  together2,
  objectAnd,
  object,
  objectAnd2,
  object2,
  adverb,
  adverb2,
  adverb3,
  adverb4,
  verbConnective,
  verbPolite,
}

const _nounSlots = {
  _Slot.place,
  _Slot.place2,
  _Slot.owner,
  _Slot.owner2,
  _Slot.subject,
  _Slot.subject2,
  _Slot.withPerson,
  _Slot.withPerson2,
  _Slot.objectAnd,
  _Slot.object,
  _Slot.objectAnd2,
  _Slot.object2,
};

const _patterns = <int, List<_Slot>>{
  2: [_Slot.subject, _Slot.verbPolite],
  3: [_Slot.subject, _Slot.object, _Slot.verbPolite],
  4: [_Slot.timeDay, _Slot.subject, _Slot.object, _Slot.verbPolite],
  5: [
    _Slot.timeDay,
    _Slot.place,
    _Slot.subject,
    _Slot.object,
    _Slot.verbPolite,
  ],
  6: [
    _Slot.timeDay,
    _Slot.place,
    _Slot.subject,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  7: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.subject,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  8: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  9: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  10: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  11: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.objectAnd,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  12: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.objectAnd,
    _Slot.object,
    _Slot.adverb2,
    _Slot.adverb,
    _Slot.verbPolite,
  ],
  13: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.subject2,
    _Slot.object2,
    _Slot.verbPolite,
  ],
  14: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.subject2,
    _Slot.object2,
    _Slot.verbPolite,
  ],
  15: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.subject2,
    _Slot.object2,
    _Slot.adverb3,
    _Slot.verbPolite,
  ],
  16: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.owner2,
    _Slot.subject2,
    _Slot.object2,
    _Slot.adverb3,
    _Slot.verbPolite,
  ],
  17: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.owner2,
    _Slot.subject2,
    _Slot.withPerson2,
    _Slot.object2,
    _Slot.adverb3,
    _Slot.verbPolite,
  ],
  18: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.owner2,
    _Slot.subject2,
    _Slot.withPerson2,
    _Slot.together2,
    _Slot.object2,
    _Slot.adverb3,
    _Slot.verbPolite,
  ],
  19: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.owner2,
    _Slot.subject2,
    _Slot.withPerson2,
    _Slot.together2,
    _Slot.objectAnd2,
    _Slot.object2,
    _Slot.adverb3,
    _Slot.verbPolite,
  ],
  20: [
    _Slot.timeDay,
    _Slot.timePart,
    _Slot.place,
    _Slot.owner,
    _Slot.subject,
    _Slot.withPerson,
    _Slot.together,
    _Slot.object,
    _Slot.adverb,
    _Slot.verbConnective,
    _Slot.place2,
    _Slot.owner2,
    _Slot.subject2,
    _Slot.withPerson2,
    _Slot.together2,
    _Slot.objectAnd2,
    _Slot.object2,
    _Slot.adverb4,
    _Slot.adverb3,
    _Slot.verbPolite,
  ],
};

const _stemSuffixes = ['에서', '을', '를', '이', '가', '은', '는', '과', '와', '의', '에'];

const _transitive = <_Verb>[_Verb('보다', '봐요', '보고'), _Verb('찾다', '찾아요', '찾고')];

const _intransitive = <_Verb>[
  _Verb('있다', '있어요', '있고'),
  _Verb('놀다', '놀아요', '놀고'),
  _Verb('가다', '가요', '가고'),
  _Verb('오다', '와요', '오고'),
];

const _closedWords = {
  '오늘',
  '어제',
  '내일',
  '지금',
  '같이',
  '함께',
  '천천히',
  '다시',
  '잘',
  '먼저',
};

final _functionWords = {
  ..._closedWords,
  for (final verb in _transitive) ...[verb.polite, verb.connective],
  for (final verb in _intransitive) ...[verb.polite, verb.connective],
};

const _actorWords = [
  '친구',
  '엄마',
  '아빠',
  '동생',
  '아이',
  '선생님',
  '학생',
  '아기',
  '누나',
  '오빠',
  '언니',
  '형',
  '할머니',
  '할아버지',
  '어린이',
];

const _placeWords = [
  '집',
  '학교',
  '공원',
  '방',
  '가게',
  '교실',
  '도서관',
  '운동장',
  '병원',
  '시장',
  '마을',
  '바다',
  '산',
  '강',
  '마당',
  '식당',
  '놀이터',
  '동물원',
  '박물관',
];

// 동사가 모두 현재형이라 '어제'는 넣지 않는다.
const _timeWords = ['오늘', '내일', '지금'];
const _timePartWords = ['아침', '점심', '저녁', '낮'];
const _mannerWords = ['천천히', '잘', '먼저'];

/// 초등 받아쓰기에서 보고 찾을 수 있는 생활 명사.
/// 공식 어휘에 있는 말만 남기고, 등급과 음절 수로 단계를 나눈다.
const _safeObjectWords = [
  '사과',
  '바나나',
  '포도',
  '수박',
  '딸기',
  '우유',
  '빵',
  '과자',
  '주스',
  '밥',
  '국',
  '계란',
  '사탕',
  '케이크',
  '아이스크림',
  '김밥',
  '떡볶이',
  '만두',
  '비빔밥',
  '불고기',
  '김치',
  '잡채',
  '당근',
  '오이',
  '토마토',
  '감자',
  '고구마',
  '옥수수',
  '과일',
  '야채',
  '미역국',
  '된장찌개',
  '도시락',
  '송편',
  '떡국',
  '호두과자',
  '샌드위치',
  '햄버거',
  '피자',
  '스파게티',
  '샐러드',
  '요구르트',
  '젤리',
  '초콜릿',
  '팝콘',
  '핫도그',
  '가방',
  '모자',
  '신발',
  '양말',
  '장갑',
  '우산',
  '시계',
  '안경',
  '연필',
  '공책',
  '책상',
  '의자',
  '공',
  '인형',
  '풍선',
  '로봇',
  '블록',
  '색종이',
  '크레파스',
  '물감',
  '색연필',
  '필통',
  '가위',
  '테이프',
  '운동화',
  '책가방',
  '물병',
  '달력',
  '지도',
  '수첩',
  '모래시계',
  '도화지',
  '스케치북',
  '알림장',
  '준비물',
  '학용품',
  '참고서',
  '사전',
  '동화책',
  '위인전',
  '꽃',
  '나무',
  '구름',
  '별',
  '달',
  '비',
  '눈',
  '무지개',
  '소나무',
  '진달래',
  '개나리',
  '해바라기',
  '민들레',
  '태극기',
  '무궁화',
  '버스',
  '기차',
  '자동차',
  '자전거',
  '비행기',
  '지하철',
  '헬리콥터',
  '로켓',
  '우주선',
  '인공위성',
  '창문',
  '침대',
  '이불',
  '베개',
  '수건',
  '비누',
  '칫솔',
  '치약',
  '컵',
  '접시',
  '숟가락',
  '젓가락',
  '냄비',
  '주전자',
  '선풍기',
  '에어컨',
  '냉장고',
  '세탁기',
  '청소기',
  '전자레인지',
  '전구',
  '스위치',
  '리모컨',
  '배터리',
  '자석',
  '사진',
  '그림',
  '편지',
  '선물',
  '피아노',
  '드럼',
  '줄넘기',
  '팽이',
  '돗자리',
  '텐트',
  '병아리',
  '토끼',
  '강아지',
  '고양이',
  '나비',
  '금붕어',
  '햄스터',
  '앵무새',
  '코끼리',
  '기린',
  '사자',
  '호랑이',
  '펭귄',
  '돌고래',
  '판다',
  '북극곰',
  '모래',
  '조개',
  '파도',
  '숲',
  '연못',
  '폭포',
  '섬',
  '등대',
  '다리',
  '터널',
  '항구',
  '공항',
  '정류장',
  '신호등',
  '횡단보도',
  '공룡',
  '화석',
  '화산',
  '온도계',
  '나침반',
  '현미경',
  '망원경',
  '컴퓨터',
  '키보드',
  '모니터',
  '프린터',
  '과학관',
  '미술관',
  '수족관',
  '식물원',
  '약국',
  '우체국',
  '소방서',
  '경찰서',
  '의사',
  '간호사',
  '소방관',
  '요리사',
  '가수',
  '화가',
  '엘리베이터',
];

class _Verb {
  const _Verb(this.dictionary, this.polite, this.connective);

  final String dictionary;
  final String polite;
  final String connective;
}

class _Pools {
  _Pools({
    required this.actors,
    required this.places,
    required this.times,
    required this.timeParts,
    required this.manners,
    required this.transitive,
    required this.intransitive,
    required this.nouns,
  });

  final List<String> actors;
  final List<String> places;
  final List<String> times;
  final List<String> timeParts;
  final List<String> manners;
  final List<_Verb> transitive;
  final List<_Verb> intransitive;
  final List<KoreanFoundationVocabularyEntry> nouns;

  static _Pools from(List<KoreanFoundationVocabularyEntry> entries) {
    final words = entries.map((entry) => entry.word).toSet();
    List<String> keep(List<String> source) => [
      for (final word in source)
        if (words.contains(word)) word,
    ];
    List<_Verb> keepVerbs(List<_Verb> source) => [
      for (final verb in source)
        if (words.contains(verb.dictionary)) verb,
    ];
    final roles = {..._actorWords, ..._placeWords};
    final byWord = <String, KoreanFoundationVocabularyEntry>{};
    for (final entry in entries) {
      final pos = entry.partOfSpeech;
      final noun = pos == '명사' || pos.startsWith('명사/');
      if (!noun || !byWord.containsKey(entry.word)) {
        if (noun) byWord[entry.word] = entry;
      }
    }
    final nouns = <KoreanFoundationVocabularyEntry>[];
    final seen = <String>{};
    for (final word in _safeObjectWords) {
      final entry = byWord[word];
      if (entry == null || roles.contains(word) || !seen.add(word)) continue;
      nouns.add(entry);
    }
    nouns.sort((a, b) {
      final score = _difficulty(a).compareTo(_difficulty(b));
      if (score != 0) return score;
      return a.word.compareTo(b.word);
    });
    final pools = _Pools(
      actors: keep(_actorWords),
      places: keep(_placeWords),
      times: keep(_timeWords),
      timeParts: keep(_timePartWords),
      manners: keep(_mannerWords),
      transitive: keepVerbs(_transitive),
      intransitive: keepVerbs(_intransitive),
      nouns: nouns,
    );
    if (pools.actors.length < 4 ||
        pools.places.length < 2 ||
        pools.times.isEmpty ||
        pools.timeParts.isEmpty ||
        pools.manners.length < 2 ||
        !words.contains('다시') ||
        pools.transitive.isEmpty ||
        pools.intransitive.isEmpty ||
        pools.nouns.length < 40) {
      throw StateError('받아쓰기 문장에 쓸 어휘가 부족합니다.');
    }
    return pools;
  }

  List<String> window(int level) {
    final span = (nouns.length / KoreanSentenceDictationBank.levelCount)
        .ceil()
        .clamp(12, nouns.length);
    final maxStart = nouns.length - span;
    final start = level == 1 ? 0 : (maxStart * (level - 1) / 19).round();
    return [for (final entry in nouns.sublist(start, start + span)) entry.word];
  }
}

int _difficulty(KoreanFoundationVocabularyEntry entry) {
  return entry.officialGrade * 100 +
      entry.syllableCount * 10 +
      (entry.hasComplexVowel ? 3 : 0) +
      (entry.hasFinalConsonant ? 1 : 0);
}

class _Cast {
  _Cast({
    required this.timeDay,
    required this.timePart,
    required this.place,
    required this.place2,
    required this.owner,
    required this.owner2,
    required this.subject,
    required this.subject2,
    required this.withPerson,
    required this.withPerson2,
    required this.objectAnd,
    required this.object,
    required this.objectAnd2,
    required this.object2,
    required this.adverb,
    required this.adverb2,
    required this.adverb3,
    required this.adverb4,
    required this.verb1,
    required this.verb2,
    required this.twoClause,
    required this.usesObject,
  });

  final String timeDay;
  final String timePart;
  final String place;
  final String place2;
  final String owner;
  final String owner2;
  final String subject;
  final String subject2;
  final String withPerson;
  final String withPerson2;
  final String objectAnd;
  final String object;
  final String objectAnd2;
  final String object2;
  final String adverb;
  final String adverb2;
  final String adverb3;
  final String adverb4;
  final _Verb verb1;
  final _Verb verb2;
  final bool twoClause;
  final bool usesObject;

  static _Cast pick(
    _Pools pools,
    List<String> window,
    List<_Slot> pattern,
    int salt,
  ) {
    final people = <String>{};
    final spots = <String>{};
    final things = <String>{};
    final manners = <String>{};
    final twoClause = pattern.contains(_Slot.verbConnective);
    final usesObject = pattern.contains(_Slot.object) || twoClause;
    final verbPool = usesObject ? pools.transitive : pools.intransitive;
    final dayPool = pattern.contains(_Slot.timePart)
        ? [
            for (final word in pools.times)
              if (word != '지금') word,
          ]
        : pools.times;
    final days = dayPool.isEmpty ? pools.times : dayPool;
    final hasOwner = pattern.contains(_Slot.owner);
    final hasOwner2 = pattern.contains(_Slot.owner2);
    // 친구·동생 자리를 먼저 잡아 두어 누구의 자리에 같은 말이 오지 않게 한다.
    if (hasOwner) people.add('친구');
    if (hasOwner2) people.add('동생');
    const notOwners = {'친구', '동생', '아기', '아이', '어린이', '학생'};
    final owners = [
      for (final actor in pools.actors)
        if (!notOwners.contains(actor)) actor,
    ];
    final owners2 = owners;
    // ‘다시 먼저’는 어색해서 ‘다시’ 앞에는 천천히·잘만 쓴다.
    final calm = [
      for (final word in pools.manners)
        if (word != '먼저') word,
    ];
    return _Cast(
      timeDay: days[salt.abs() % days.length],
      timePart: pools.timeParts[salt.abs() % pools.timeParts.length],
      place: _pick(pools.places, salt, spots),
      place2: _pick(pools.places, salt + 5, spots),
      // ‘엄마의 아빠가’처럼 어색한 관계가 생기지 않게, 누구의 뒤에는 친구·동생만 둔다.
      owner: hasOwner
          ? _pick(owners, salt + 1, people)
          : _pick(pools.actors, salt + 1, people),
      subject: hasOwner ? '친구' : _pick(pools.actors, salt + 2, people),
      withPerson: _pick(pools.actors, salt + 3, people),
      owner2: hasOwner2
          ? _pick(owners2, salt + 8, people)
          : _pick(pools.actors, salt + 8, people),
      subject2: hasOwner2 ? '동생' : _pick(pools.actors, salt + 9, people),
      withPerson2: _pick(pools.actors, salt + 10, people),
      objectAnd: _pick(window, salt + 4, things),
      object: _pick(window, salt + 6, things),
      objectAnd2: _pick(window, salt + 11, things),
      object2: _pick(window, salt + 12, things),
      adverb: _pick(
        pattern.contains(_Slot.adverb2) ? calm : pools.manners,
        salt + 7,
        manners,
      ),
      adverb2: '다시',
      adverb3: _pick(
        pattern.contains(_Slot.adverb4) ? calm : pools.manners,
        salt + 14,
        manners,
      ),
      adverb4: '다시',
      verb1: verbPool[salt.abs() % verbPool.length],
      verb2: pools.transitive[(salt.abs() + 3) % pools.transitive.length],
      twoClause: twoClause,
      usesObject: usesObject,
    );
  }

  String surface(_Slot slot) {
    return switch (slot) {
      _Slot.timeDay => timeDay,
      _Slot.timePart => '$timePart에',
      _Slot.place => KoreanEojeol.asPlace(place),
      _Slot.place2 => KoreanEojeol.asPlace(place2),
      _Slot.owner => KoreanEojeol.asOwner(owner),
      _Slot.owner2 => KoreanEojeol.asOwner(owner2),
      _Slot.subject => KoreanEojeol.asSubject(subject),
      _Slot.subject2 => KoreanEojeol.asSubject(subject2),
      _Slot.withPerson => KoreanEojeol.asCompanion(withPerson),
      _Slot.withPerson2 => KoreanEojeol.asCompanion(withPerson2),
      _Slot.together => '같이',
      _Slot.together2 => '함께',
      _Slot.objectAnd => KoreanEojeol.asCompanion(objectAnd),
      _Slot.object => KoreanEojeol.asObject(object),
      _Slot.objectAnd2 => KoreanEojeol.asCompanion(objectAnd2),
      _Slot.object2 => KoreanEojeol.asObject(object2),
      _Slot.adverb => adverb,
      _Slot.adverb2 => adverb2,
      _Slot.adverb3 => adverb3,
      _Slot.adverb4 => adverb4,
      _Slot.verbConnective => verb1.connective,
      _Slot.verbPolite => (twoClause ? verb2 : verb1).polite,
    };
  }

  List<String> alternates(_Slot slot, _Pools pools, List<String> window) {
    final values = switch (slot) {
      _Slot.timeDay => pools.times,
      _Slot.timePart => [for (final part in pools.timeParts) '$part에'],
      _Slot.place || _Slot.place2 => [
        for (final place in pools.places) KoreanEojeol.asPlace(place),
      ],
      _Slot.owner || _Slot.owner2 => [
        for (final actor in pools.actors) KoreanEojeol.asOwner(actor),
      ],
      _Slot.subject || _Slot.subject2 => [
        for (final actor in pools.actors) KoreanEojeol.asSubject(actor),
      ],
      _Slot.withPerson || _Slot.withPerson2 => [
        for (final actor in pools.actors) KoreanEojeol.asCompanion(actor),
      ],
      _Slot.together || _Slot.together2 => const ['같이', '함께'],
      _Slot.objectAnd || _Slot.objectAnd2 => [
        for (final word in window) KoreanEojeol.asCompanion(word),
      ],
      _Slot.object ||
      _Slot.object2 => [for (final word in window) KoreanEojeol.asObject(word)],
      _Slot.adverb || _Slot.adverb3 => pools.manners,
      _Slot.adverb2 || _Slot.adverb4 => const ['다시', '또', '먼저'],
      _Slot.verbConnective => [
        for (final verb in pools.transitive) verb.connective,
      ],
      _Slot.verbPolite => [
        for (final verb in usesObject ? pools.transitive : pools.intransitive)
          verb.polite,
      ],
    };
    final answer = surface(slot);
    return [
      for (final value in values)
        if (value != answer) value,
    ];
  }
}

String _pick(List<String> pool, int salt, Set<String> used) {
  for (var step = 0; step < pool.length; step++) {
    final word = pool[(salt.abs() + step) % pool.length];
    if (used.add(word)) return word;
  }
  return pool[salt.abs() % pool.length];
}
