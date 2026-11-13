/// 별관 한글학습소 「받아쓰기」 단어 2~5단계의 작은 단계(2-1, 2-2 …).
///
/// - 단계마다 X-1은 예전부터 내던 고정 20문제(문항 id word-lX-01~20)를 그대로 쓴다.
///   그래서 예전 X단계 기록은 X-1 기록으로 이어진다.
/// - X-2부터는 아래 낱말 목록을 20개씩 낸다. 문항 id는 word-lX-21부터 이어 붙인다.
/// - 한 단계 안에서는 쉬운 낱말을 앞에, 소리와 글자가 다른 낱말
///   (된소리·받침 소리·겹받침·사이시옷·비음화 등)을 뒤에 둔다.
/// - 낱말은 국립국어원 기초 어휘(assets/words/korean_basic_vocabulary_grade1_3.json)에서
///   그 단계 구조에 맞는 것만 골랐다. 1단계(한 글자)는 작은 단계로 나누지 않는다.
library;

/// 받아쓰기 목록의 한 칸. [level]은 1~5단계, [subLevel]은 1부터.
class KoreanDictationStage {
  const KoreanDictationStage(this.level, this.subLevel);

  final int level;
  final int subLevel;

  /// 1단계는 '1', 나머지는 '2-1'처럼 보인다.
  String get label => KoreanDictationSubLevels.subLevelCount(level) <= 1
      ? '$level'
      : '$level-$subLevel';

  @override
  bool operator ==(Object other) =>
      other is KoreanDictationStage &&
      other.level == level &&
      other.subLevel == subLevel;

  @override
  int get hashCode => Object.hash(level, subLevel);

  @override
  String toString() => 'KoreanDictationStage($label)';
}

class KoreanDictationSubLevels {
  KoreanDictationSubLevels._();

  static const wordLevelCount = 5;
  static const questionsPerSubLevel = 20;

  /// 작은 단계 X-2부터 낼 낱말. 목록 하나가 작은 단계 하나(20개)다.
  static const addedWords = <int, List<List<String>>>{
    2: [
      // 2-2
      [
        '바다',
        '나라',
        '아기',
        '아이',
        '오리',
        '오이',
        '포도',
        '모자',
        '치마',
        '사자',
        '하마',
        '토끼',
        '피자',
        '소리',
        '다리',
        '기차',
        '모기',
        '파도',
        '이모',
        '고모',
      ],
      // 2-3
      [
        '꼬리',
        '까치',
        '아빠',
        '오빠',
        '조끼',
        '꼬마',
        '도마',
        '보리',
        '피리',
        '소파',
        '파리',
        '가지',
        '가시',
        '소녀',
        '여자',
        '조카',
        '지도',
        '체조',
        '시소',
        '도시',
      ],
      // 2-4
      [
        '기계',
        '세계',
        '차례',
        '카레',
        '카페',
        '제비',
        '네모',
        '세제',
        '미소',
        '미끼',
        '마차',
        '파티',
        '이사',
        '자리',
        '나이',
        '마녀',
        '소라',
        '호미',
        '치타',
        '가짜',
      ],
    ],
    3: [
      // 3-2
      [
        '머리',
        '가루',
        '고추',
        '구두',
        '두부',
        '모래',
        '바나나',
        '고구마',
        '우유',
        '지구',
        '피아노',
        '아버지',
        '어머니',
        '주머니',
        '하루',
        '호수',
        '여우',
        '버스',
        '다리미',
        '도토리',
      ],
      // 3-3
      [
        '해',
        '배',
        '새',
        '고래',
        '개미',
        '노래',
        '새우',
        '배추',
        '베개',
        '매미',
        '찌개',
        '개구리',
        '개나리',
        '메뚜기',
        '무지개',
        '지우개',
        '세수',
        '소매',
        '재채기',
        '케이크',
      ],
      // 3-4
      [
        '쥐',
        '위',
        '뒤',
        '과자',
        '사과',
        '가위',
        '바위',
        '바퀴',
        '의자',
        '돼지',
        '화가',
        '회사',
        '더위',
        '추위',
        '거위',
        '샤워',
        '스웨터',
        '꽈배기',
        '까마귀',
        '무늬',
      ],
    ],
    4: [
      // 4-2
      [
        '밥',
        '집',
        '공',
        '달',
        '별',
        '발',
        '손',
        '산',
        '방',
        '봄',
        '곰',
        '강',
        '감',
        '땅',
        '콩',
        '칼',
        '팔',
        '입',
        '몸',
        '쌀',
      ],
      // 4-3
      [
        '가방',
        '연필',
        '신발',
        '사탕',
        '사람',
        '노랑',
        '딸기',
        '장갑',
        '양말',
        '안경',
        '사진',
        '편지',
        '종이',
        '칭찬',
        '손목',
        '밥상',
        '기린',
        '반지',
        '바람',
        '김치',
      ],
      // 4-4
      [
        '옷',
        '낮',
        '밭',
        '솥',
        '밖',
        '빛',
        '닭',
        '값',
        '잠옷',
        '연못',
        '씨앗',
        '놀이',
        '식당',
        '약속',
        '김밥',
        '칫솔',
        '꽃밭',
        '꽃잎',
        '낱말',
        '학년',
      ],
    ],
    5: [
      // 5-2
      [
        '문',
        '눈',
        '물',
        '엄마',
        '동생',
        '친구',
        '하늘',
        '구름',
        '얼굴',
        '거울',
        '그림',
        '과일',
        '이불',
        '가을',
        '겨울',
        '여름',
        '우산',
        '수박',
        '공원',
        '동물',
      ],
      // 5-3
      [
        '선생님',
        '운동장',
        '냉장고',
        '목도리',
        '침대',
        '수건',
        '접시',
        '방울',
        '도서관',
        '놀이터',
        '자전거',
        '비행기',
        '병원',
        '공룡',
        '호랑이',
        '원숭이',
        '고양이',
        '강아지',
        '다람쥐',
        '할머니',
      ],
      // 5-4
      [
        '숲',
        '부엌',
        '목욕',
        '음악',
        '학교',
        '국수',
        '숙제',
        '책상',
        '박수',
        '떡국',
        '젓가락',
        '숟가락',
        '국물',
        '콧물',
        '흙냄새',
        '햇빛',
        '촛불',
        '윗집',
        '바닷속',
        '비눗물',
      ],
    ],
  };

  /// 작은 단계 설명. X-1은 단계 설명을 그대로 쓴다.
  static const addedSubtitles = <int, List<String>>{
    2: [
      '바다, 포도처럼 자주 듣는 받침 없는 낱말이에요.',
      '꼬리, 아빠처럼 ㄲ·ㅃ·ㅉ 센소리가 든 낱말도 들어 봐요.',
      '기계, 카레처럼 ㅔ·ㅖ가 들어 헷갈리기 쉬운 낱말이에요.',
    ],
    3: [
      '머리, 바나나처럼 받침 없는 두세 글자 낱말이에요.',
      '고래, 베개처럼 ㅐ와 ㅔ가 든 낱말을 구별해요.',
      '사과, 의자처럼 ㅘ·ㅟ·ㅢ가 든 낱말이에요. 무늬는 [무니]로 소리 나요.',
    ],
    4: [
      '밥, 손처럼 받침이 하나 있는 한 글자 낱말이에요.',
      '가방, 연필처럼 받침이 그대로 소리 나는 두 글자 낱말이에요.',
      '옷[옫], 식당[식땅]처럼 받침 소리가 글자와 다르게 나는 낱말이에요.',
    ],
    5: [
      '하늘, 친구처럼 자주 쓰는 생활 낱말이에요.',
      '운동장, 호랑이처럼 세 글자 생활 낱말이에요.',
      '학교[학꾜], 바닷속처럼 소리와 글자가 다른 낱말이에요.',
    ],
  };

  /// [level]단계의 작은 단계 수. 1단계는 1이다.
  static int subLevelCount(int level) {
    if (level < 1 || level > wordLevelCount) return 0;
    return 1 + (addedWords[level]?.length ?? 0);
  }

  /// 목록에 보이는 순서대로 모든 칸: 1, 2-1, 2-2 … 5-4.
  static final List<KoreanDictationStage> stages = List.unmodifiable([
    for (var level = 1; level <= wordLevelCount; level++)
      for (var sub = 1; sub <= subLevelCount(level); sub++)
        KoreanDictationStage(level, sub),
  ]);

  static int get stageCount => stages.length;

  /// 목록 번호(1부터)의 칸. 범위를 넘으면 가장 가까운 칸.
  static KoreanDictationStage stageAt(int display) =>
      stages[(display - 1).clamp(0, stages.length - 1)];

  /// [level]-[subLevel] 칸의 목록 번호(1부터). 없으면 0.
  static int displayIndexOf(int level, int subLevel) {
    final at = stages.indexOf(KoreanDictationStage(level, subLevel));
    return at < 0 ? 0 : at + 1;
  }

  /// 예전 저장값(통과한 가장 높은 단계 1~5)을 새 목록 번호로 바꾼다.
  /// 예전 X단계 통과 = X-1 통과.
  static int legacyLevelToDisplay(int legacyLevel) {
    if (legacyLevel <= 0) return 0;
    return displayIndexOf(legacyLevel.clamp(1, wordLevelCount), 1);
  }

  /// [level]-[subLevel]의 새 낱말 20개. X-1(예전 고정 문제)은 빈 목록이다.
  static List<String> wordsFor(int level, int subLevel) {
    if (subLevel <= 1) return const [];
    final lists = addedWords[level];
    if (lists == null || subLevel - 2 >= lists.length) return const [];
    return lists[subLevel - 2];
  }

  /// 작은 단계 설명. X-1이면 null(단계 설명을 그대로 쓴다).
  static String? subtitleFor(int level, int subLevel) {
    if (subLevel <= 1) return null;
    final list = addedSubtitles[level];
    if (list == null || subLevel - 2 >= list.length) return null;
    return list[subLevel - 2];
  }
}
