import 'dart:math';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';

/// 초등 어휘학습소 「1·2학년 어휘」 초성 한글카드 엔진과 단계 진행 도우미.
///
/// 1·2학년은 직접 글쓰기가 약할 수 있으므로 뜻을 읽어 주고 초성을 제시한 뒤,
/// 해당 초성을 쓰는 한글 글자 카드를 조합해 정답을 맞히는 방식으로 구성한다.
class Grade12ChosungVocab {
  Grade12ChosungVocab._();

  static const doorLabel = '1·2학년 어휘';
  static const questionsPerRound = AnnexGrade12Vocab.questionsPerRound;

  static const List<String> _chosungTable = [
    'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ',
    'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
  ];

  /// 1·2학년이 읽기 쉬운 초성별 대표 한글 음절 풀.
  /// 오답 보기 글자 카드를 만들 때 같은 초성을 유지하면서 자연스러운 글자를 고른다.
  static const Map<String, List<String>> _syllablesByChosung = {
    'ㄱ': ['가', '거', '고', '구', '기', '개', '게', '과', '교', '국', '길', '공', '강', '감', '글', '금', '그', '간', '건', '꿈'],
    'ㄲ': ['까', '꺼', '꼬', '꾸', '끼', '깨', '꿈', '꽃', '끝', '깜', '꿀', '꽉', '깔', '끄'],
    'ㄴ': ['나', '너', '노', '누', '니', '내', '네', '눈', '날', '남', '낮', '느', '놀', '님', '넓', '높'],
    'ㄷ': ['다', '더', '도', '두', '디', '대', '데', '달', '돌', '동', '들', '등', '단', '담', '답', '듣'],
    'ㄸ': ['따', '떠', '또', '뚜', '띠', '때', '땅', '땀', '뜻', '떡', '뜨', '똑', '딱', '뛰'],
    'ㄹ': ['라', '러', '로', '루', '리', '래', '레', '랑', '런', '름', '력', '령', '록', '류', '르'],
    'ㅁ': ['마', '머', '모', '무', '미', '매', '메', '물', '문', '몸', '말', '맛', '맘', '면', '명', '목', '먹'],
    'ㅂ': ['바', '버', '보', '부', '비', '배', '베', '밥', '발', '방', '별', '봄', '불', '북', '빛', '반', '받'],
    'ㅃ': ['빠', '뻐', '뽀', '뿌', '삐', '빼', '빵', '빨', '뼈', '뽑', '뿐', '쁘', '뿔'],
    'ㅅ': ['사', '서', '소', '수', '시', '새', '세', '산', '손', '술', '신', '실', '선', '설', '성', '속', '숲'],
    'ㅆ': ['싸', '써', '쏘', '쑤', '씨', '쌔', '쌀', '쓰', '씻', '쌍', '썩', '쏟', '쑥'],
    'ㅇ': ['아', '어', '오', '우', '이', '애', '에', '안', '알', '앞', '얼', '엄', '옷', '운', '원', '일', '입', '음', '약'],
    'ㅈ': ['자', '저', '조', '주', '지', '재', '제', '집', '잠', '장', '정', '종', '줄', '중', '즐', '작', '잘', '전'],
    'ㅉ': ['짜', '쩌', '쪼', '쭈', '찌', '째', '짝', '쪽', '짧', '찢', '찜', '쯤'],
    'ㅊ': ['차', '처', '초', '추', '치', '채', '체', '책', '창', '천', '철', '청', '친', '춤', '춥', '참', '찾'],
    'ㅋ': ['카', '커', '코', '쿠', '키', '캐', '케', '크', '큰', '콩', '칼', '칸', '컵', '켜', '킬'],
    'ㅌ': ['타', '터', '토', '투', '티', '태', '테', '탈', '탐', '탑', '통', '특', '틀', '트', '튼', '탄'],
    'ㅍ': ['파', '퍼', '포', '푸', '피', '패', '페', '팔', '편', '평', '표', '풀', '풍', '품', '필', '프'],
    'ㅎ': ['하', '허', '호', '후', '히', '해', '헤', '학', '한', '함', '합', '행', '향', '현', '형', '화', '활', '힘', '흐'],
  };

  /// 본관 어휘학습소 공통 별 저장소(korean_vocab_stars_v1)용 단계 식별자.
  static String stageIdForLevel(int levelNumber) {
    return 'kv12:${AnnexGrade12Vocab.levelByNumber(levelNumber).id}';
  }

  /// 한 판 정답률로 0~3개의 별을 매긴다.
  static int starsForRound(int correct, {int total = questionsPerRound}) {
    return LessonStarPolicy.starsFromAccuracy(correct: correct, total: total);
  }

  /// 다음 단계를 열려면 바로 앞 단계를 통과(별 1개 이상)해야 한다.
  static bool isLevelOpen(int levelNumber, Map<String, int> stars) {
    final level = AnnexGrade12Vocab.levelByNumber(levelNumber);
    if (level.openFromStart) return true;
    final previous = AnnexGrade12Vocab.playableLevels
        .where((item) => item.number < levelNumber)
        .toList(growable: false);
    if (previous.isEmpty) return true;
    final earned = stars[stageIdForLevel(previous.last.number)] ?? 0;
    return earned >= 1;
  }

  /// 표시 순서 1·2단계(0·1단계)는 파란별 무료, 3번째 단계부터 파란별 차감.
  static bool isBlueStarFree(int levelNumber) =>
      AnnexGrade12Vocab.displayIndexOf(levelNumber) <=
      StarEconomy.freeLessonChapterCount;

  /// 한글 한 음절의 초성을 뽑는다. 완성형 한글이 아니면 그대로 돌려준다.
  static String chosungOfChar(String char) {
    if (char.isEmpty) return '';
    final code = char.codeUnitAt(0);
    if (code >= 0xAC00 && code <= 0xD7A3) {
      final index = (code - 0xAC00) ~/ 588;
      return _chosungTable[index];
    }
    return char;
  }

  /// 낱말에서 공백을 제외한 글자 목록을 뽑는다.
  static List<String> extractSyllables(String word) {
    final trimmed = word.trim();
    return [
      for (var i = 0; i < trimmed.length; i++)
        if (trimmed[i].trim().isNotEmpty) trimmed[i],
    ];
  }

  /// 낱말의 각 글자에 대응하는 초성 목록을 뽑는다.
  static List<String> extractChosung(String word) {
    return [
      for (final ch in extractSyllables(word)) chosungOfChar(ch),
    ];
  }

  /// 초성 힌트 문자열(예: 'ㅎ ㄱ').
  static String chosungHintText(String word) => extractChosung(word).join(' ');

  /// 정답 글자들과 같은 초성을 쓰는 헷갈리는 한글 글자 카드 덱을 만든다.
  ///
  /// - 덱의 모든 카드는 반드시 정답 낱말에 포함된 초성 중 하나를 가진다.
  /// - 정답의 모든 글자(중복 글자 포함)가 정확히 필요한 수만큼 들어간다.
  /// - 카드 수는 단계(표시 순서 0부터)에 따라 1단계 5장에서 시작해 점차 늘린다.
  ///   [levelIndex]가 없으면 예전처럼 글자 수 기준으로 정한다.
  /// - 어떤 경우에도 정답 글자 수보다는 적지 않게 한다.

  /// 단계별(표시 순서 0~13) 기본 카드 수.
  /// 1단계 5 → 2~3단계 6 → 4~5단계 7 → 6~7단계 8 → 8~9단계 9 → 10~11단계 10 → 12~14단계 12.
  static int cardCountForLevelIndex(int levelIndex) {
    final i = levelIndex.clamp(0, 13);
    if (i <= 0) return 5;
    if (i <= 2) return 6;
    if (i <= 4) return 7;
    if (i <= 6) return 8;
    if (i <= 8) return 9;
    if (i <= 10) return 10;
    return 12;
  }

  /// 단원 번호([levelNumber])의 표시 순서(0부터).
  static int levelIndexOf(int levelNumber) =>
      AnnexGrade12Vocab.displayIndexOf(levelNumber) - 1;

  static List<Grade12ChosungCard> buildChosungCardDeck(
    String word, {
    Random? random,
    int? levelIndex,
  }) {
    final rng = random ?? Random();
    final answerSyllables = extractSyllables(word);
    final answerChosungs = [
      for (final s in answerSyllables) chosungOfChar(s),
    ];
    final baseDeckSize = levelIndex != null
        ? cardCountForLevelIndex(levelIndex)
        : switch (answerSyllables.length) {
            <= 1 => 6,
            2 => 8,
            3 => 9,
            4 => 10,
            _ => max(answerSyllables.length + 4, 12),
          };
    final targetDeckSize = max(baseDeckSize, answerSyllables.length);

    final cards = <Grade12ChosungCard>[];
    var nextId = 0;

    // 1) 정답 글자들을 먼저 모두 넣는다.
    for (var i = 0; i < answerSyllables.length; i++) {
      cards.add(
        Grade12ChosungCard(
          id: 'c${nextId++}',
          syllable: answerSyllables[i],
          chosung: answerChosungs[i],
        ),
      );
    }

    // 2) 정답에 등장하는 초성별로 같은 초성의 오답 후보 글자 풀을 준비한다.
    final usedSyllables = answerSyllables.toSet();
    final uniqueChosungs = <String>[];
    for (final c in answerChosungs) {
      if (!uniqueChosungs.contains(c)) uniqueChosungs.add(c);
    }

    final pools = <String, List<String>>{};
    for (final c in uniqueChosungs) {
      final base = _syllablesByChosung[c] ?? const <String>[];
      final candidates = <String>[];
      final seen = <String>{};
      for (final s in base) {
        if (!usedSyllables.contains(s) && chosungOfChar(s) == c && seen.add(s)) {
          candidates.add(s);
        }
      }
      candidates.shuffle(rng);
      pools[c] = candidates;
    }

    // 3) 초성마다 고르게 오답 글자 카드를 채운다.
    var safety = 0;
    while (cards.length < targetDeckSize && safety < 64) {
      safety++;
      var addedAny = false;
      for (final c in uniqueChosungs) {
        if (cards.length >= targetDeckSize) break;
        final list = pools[c];
        if (list != null && list.isNotEmpty) {
          final pick = list.removeLast();
          usedSyllables.add(pick);
          cards.add(
            Grade12ChosungCard(
              id: 'c${nextId++}',
              syllable: pick,
              chosung: c,
            ),
          );
          addedAny = true;
        }
      }
      if (!addedAny) break;
    }

    cards.shuffle(rng);
    return List<Grade12ChosungCard>.unmodifiable(cards);
  }
}

/// 오른쪽 카드판에 놓이는 한글 한 글자 카드.
class Grade12ChosungCard {
  const Grade12ChosungCard({
    required this.id,
    required this.syllable,
    required this.chosung,
  });

  final String id;
  final String syllable;
  final String chosung;
}

/// 초성 한글카드 문제 한 문항.
class Grade12ChosungQuestion {
  const Grade12ChosungQuestion({
    required this.entry,
    required this.answerSyllables,
    required this.chosungList,
    required this.cards,
  });

  factory Grade12ChosungQuestion.fromEntry(
    AnnexGrade12VocabEntry entry, {
    Random? random,
    int? levelIndex,
  }) {
    final syllables = Grade12ChosungVocab.extractSyllables(entry.word);
    final chosung = Grade12ChosungVocab.extractChosung(entry.word);
    final cards = Grade12ChosungVocab.buildChosungCardDeck(
      entry.word,
      random: random,
      levelIndex: levelIndex,
    );
    return Grade12ChosungQuestion(
      entry: entry,
      answerSyllables: List<String>.unmodifiable(syllables),
      chosungList: List<String>.unmodifiable(chosung),
      cards: cards,
    );
  }

  final AnnexGrade12VocabEntry entry;
  final List<String> answerSyllables;
  final List<String> chosungList;
  final List<Grade12ChosungCard> cards;

  String get answerWord => answerSyllables.join();
  int get slotCount => answerSyllables.length;
}

/// 초성 한글카드 한 판(기본 6문항) 상태 관리.
class Grade12ChosungSession {
  Grade12ChosungSession({
    required this.levelNumber,
    required List<Grade12ChosungQuestion> questions,
  }) : questions = List<Grade12ChosungQuestion>.unmodifiable(questions);

  factory Grade12ChosungSession.forLevel(
    int levelNumber, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final entries = AnnexGrade12Vocab.drawRound(levelNumber, random: rng);
    return Grade12ChosungSession.fromEntries(
      levelNumber: levelNumber,
      entries: entries,
      random: rng,
    );
  }

  factory Grade12ChosungSession.fromEntries({
    required int levelNumber,
    required List<AnnexGrade12VocabEntry> entries,
    Random? random,
  }) {
    final rng = random ?? Random();
    int? levelIndex;
    try {
      levelIndex = Grade12ChosungVocab.levelIndexOf(levelNumber);
    } catch (_) {
      levelIndex = null;
    }
    final questions = [
      for (final entry in entries)
        Grade12ChosungQuestion.fromEntry(
          entry,
          random: rng,
          levelIndex: levelIndex,
        ),
    ];
    return Grade12ChosungSession(
      levelNumber: levelNumber,
      questions: questions,
    );
  }

  final int levelNumber;
  final List<Grade12ChosungQuestion> questions;

  int _index = 0;
  final List<int> _selectedCardIndices = <int>[];
  bool _resolved = false;
  bool _lastWrong = false;
  bool _hadWrongOnCurrent = false;
  int _firstTryCorrect = 0;
  bool _finished = false;
  final Set<String> _collectedIds = <String>{};

  bool get isEmpty => questions.isEmpty;
  bool get finished => _finished || questions.isEmpty;
  int get currentIndex => _index;
  int get totalCount => questions.length;
  int get displayNumber => finished ? totalCount : _index + 1;
  bool get resolved => _resolved;
  bool get lastWrong => _lastWrong;
  int get firstTryCorrect => _firstTryCorrect;
  Set<String> get collectedIds => Set<String>.unmodifiable(_collectedIds);

  Grade12ChosungQuestion get current => questions[_index];

  List<int> get selectedCardIndices =>
      List<int>.unmodifiable(_selectedCardIndices);

  List<String> get placedSyllables => [
    for (final idx in _selectedCardIndices) current.cards[idx].syllable,
  ];

  String get currentAttempt => placedSyllables.join();

  bool get isCompleteSelection =>
      !finished && _selectedCardIndices.length == current.slotCount;

  bool isCardSelected(int cardIndex) =>
      _selectedCardIndices.contains(cardIndex);

  /// 오른쪽 한글카드를 눌렀을 때: 이미 선택된 카드면 취소, 아니면 다음 빈칸에 채운다.
  bool toggleCard(int cardIndex) {
    if (finished || _resolved) return false;
    if (cardIndex < 0 || cardIndex >= current.cards.length) return false;
    _lastWrong = false;
    final existing = _selectedCardIndices.indexOf(cardIndex);
    if (existing >= 0) {
      _selectedCardIndices.removeAt(existing);
      return true;
    }
    if (_selectedCardIndices.length >= current.slotCount) {
      return false;
    }
    _selectedCardIndices.add(cardIndex);
    return true;
  }

  /// 왼쪽 정답 빈칸 슬롯을 눌러 해당 글자 취소.
  bool removeSlotAt(int slotIndex) {
    if (finished || _resolved) return false;
    if (slotIndex < 0 || slotIndex >= _selectedCardIndices.length) {
      return false;
    }
    _lastWrong = false;
    _selectedCardIndices.removeAt(slotIndex);
    return true;
  }

  /// 마지막 글자 하나 지우기.
  bool backspace() {
    if (finished || _resolved || _selectedCardIndices.isEmpty) return false;
    _lastWrong = false;
    _selectedCardIndices.removeLast();
    return true;
  }

  /// 빈칸 모두 비우기.
  void clearSelection() {
    if (finished || _resolved) return;
    _lastWrong = false;
    _selectedCardIndices.clear();
  }

  /// 현재 채운 글자들로 정답을 확인한다.
  bool submit() {
    if (finished || _resolved || !isCompleteSelection) return false;
    final ok = currentAttempt == current.answerWord;
    if (ok) {
      _resolved = true;
      _lastWrong = false;
      if (!_hadWrongOnCurrent) {
        _firstTryCorrect++;
      }
      _collectedIds.add(current.entry.id);
      return true;
    }
    _hadWrongOnCurrent = true;
    _lastWrong = true;
    return false;
  }

  /// 다음 문제로 이동한다. 마지막 문제였다면 세션을 완료한다.
  void next() {
    if (finished || !_resolved) return;
    if (_index + 1 >= questions.length) {
      _finished = true;
      return;
    }
    _index++;
    _selectedCardIndices.clear();
    _resolved = false;
    _lastWrong = false;
    _hadWrongOnCurrent = false;
  }

  int get earnedStars => Grade12ChosungVocab.starsForRound(
    _firstTryCorrect,
    total: totalCount,
  );
}
