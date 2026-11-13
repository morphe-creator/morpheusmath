import 'dart:math';

import 'package:morpheusmath/features/korean_grammar/data/korean_word_choice_extended_data.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 초등 국어는 개별 학년보다 교육과정의 학년군을 기본 단위로 다룬다.
enum KoreanElementaryGradeBand { grade1to2, grade3to4 }

extension KoreanElementaryGradeBandLabel on KoreanElementaryGradeBand {
  String get label => switch (this) {
    KoreanElementaryGradeBand.grade1to2 => '초등 1~2학년군',
    KoreanElementaryGradeBand.grade3to4 => '초등 3~4학년군',
  };
}

/// 개념 설명을 짧은 단위로 나누어 앱과 Word에서 함께 쓰는 페이지.
class KoreanElementaryConceptPage {
  const KoreanElementaryConceptPage({
    required this.title,
    required this.body,
    this.examples = const [],
  });

  final String title;
  final String body;
  final List<String> examples;
}

/// 자음과 모음을 눌러 이름을 듣고 한 글자를 조합해 보는 카드.
class KoreanJamoAssemblyCard {
  const KoreanJamoAssemblyCard({
    required this.result,
    required this.parts,
    required this.partNames,
    this.hint,
  });

  final String result;
  final List<String> parts;
  final List<String> partNames;
  final String? hint;
}

enum KoreanHangulPracticeType { listening, classify, countJamo }

/// 글자 소분류에 따라 듣기·세기 문제를 거르는 범위.
///
/// 한글 놀이 첫 화면의 레벨 선택으로는 쓰지 않는다.
enum KoreanHangulLearningLevel { preschool, grade1, grade2 }

extension KoreanHangulLearningLevelLabel on KoreanHangulLearningLevel {
  String get label => switch (this) {
    KoreanHangulLearningLevel.preschool => '소리와 모양',
    KoreanHangulLearningLevel.grade1 => '글자 만들기',
    KoreanHangulLearningLevel.grade2 => '받침과 낱말',
  };

  String get shortLabel => label;

  String get description => switch (this) {
    KoreanHangulLearningLevel.preschool => '짧은 소리를 듣고 자음과 모양을 가볍게 익혀요.',
    KoreanHangulLearningLevel.grade1 => '자음과 모음을 붙여 글자를 만들고 읽어 봐요.',
    KoreanHangulLearningLevel.grade2 => '받침과 낱말 속 자음·모음의 구조까지 살펴봐요.',
  };

  String get unitTitle => switch (this) {
    KoreanHangulLearningLevel.preschool => '소리와 모양 익히기',
    KoreanHangulLearningLevel.grade1 => '자음과 모음으로 글자 만들기',
    KoreanHangulLearningLevel.grade2 => '받침과 낱말의 구조 살펴보기',
  };

  String get unitExample => switch (this) {
    KoreanHangulLearningLevel.preschool => 'ㄱ  +  ㅏ  =  가',
    KoreanHangulLearningLevel.grade1 => 'ㄴ  +  ㅏ  +  ㅂ  +  ㅣ  =  나비',
    KoreanHangulLearningLevel.grade2 => 'ㅂ  +  ㅏ  +  ㅂ  =  밥',
  };

  String get activityGuide => switch (this) {
    KoreanHangulLearningLevel.preschool => '자음과 모음을 눌러 보고 이름을 들어 봐요.',
    KoreanHangulLearningLevel.grade1 => '자음과 모음을 이어 붙여 낱말을 만들어 봐요.',
    KoreanHangulLearningLevel.grade2 => '받침까지 살펴보고 낱말의 구조를 읽어 봐요.',
  };
}

/// 초등 한글학습소의 문제은행 문항.
class KoreanHangulPracticeQuestion {
  const KoreanHangulPracticeQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explanation,
    this.audioText,
  });

  final String id;
  final KoreanHangulPracticeType type;
  final String prompt;
  final List<String> choices;
  final String answer;
  final String explanation;
  final String? audioText;

  KoreanHangulPracticeItem shuffled(Random random) {
    final shuffled = [...choices]..shuffle(random);
    return KoreanHangulPracticeItem(
      question: this,
      choices: shuffled,
      correctIndex: shuffled.indexOf(answer),
    );
  }
}

class KoreanHangulPracticeItem {
  const KoreanHangulPracticeItem({
    required this.question,
    required this.choices,
    required this.correctIndex,
  });

  final KoreanHangulPracticeQuestion question;
  final List<String> choices;
  final int correctIndex;
}

/// 사물이나 그림을 보고 비슷한 낱말 중 정확한 낱말을 찾는 활동 문항.
class KoreanWordChoiceQuestion {
  const KoreanWordChoiceQuestion({
    required this.id,
    required this.objectLabel,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explanation,
    this.theme = '',
    this.simpleLabel = '',
  });

  final String id;
  final String objectLabel;
  final String prompt;
  final List<String> choices;
  final String answer;
  final String explanation;
  final String theme;
  final String simpleLabel;

  KoreanWordChoiceQuestion shuffled(
    Random random, {
    bool phoneticChoices = false,
  }) {
    final sourceChoices = phoneticChoices ? _phoneticChoiceSet() : choices;
    final shuffledChoices = [...sourceChoices]..shuffle(random);
    return KoreanWordChoiceQuestion(
      id: id,
      objectLabel: objectLabel,
      prompt: prompt,
      choices: shuffledChoices,
      answer: answer,
      explanation: explanation,
      theme: theme,
      simpleLabel: simpleLabel,
    );
  }

  /// 9세 문제는 뜻이 다른 낱말보다 소리가 비슷한 낱말을 비교하도록 한다.
  /// 예: 비행기 → 비헹기, 나비 → 너비.
  List<String> _phoneticChoiceSet() {
    final result = <String>[answer];
    for (var position = 0; position < answer.runes.length; position++) {
      for (final candidate in _vowelChangedWords(answer, position)) {
        if (candidate != answer && !result.contains(candidate)) {
          result.add(candidate);
        }
        if (result.length == 4) return result;
      }
    }
    for (final choice in choices) {
      if (!result.contains(choice)) result.add(choice);
      if (result.length == 4) return result;
    }
    return result;
  }

  static List<String> _vowelChangedWords(String word, int position) {
    final runes = word.runes.toList();
    if (position >= runes.length) return const [];
    final code = runes[position];
    if (code < 0xAC00 || code > 0xD7A3) return const [];
    final syllable = code - 0xAC00;
    final initial = syllable ~/ 588;
    final medial = (syllable % 588) ~/ 28;
    final finalSound = syllable % 28;
    final replacements = [
      0,
      4,
      8,
      13,
      18,
      20,
    ].where((candidate) => candidate != medial).toList();
    return [
      for (final replacement in replacements)
        String.fromCharCodes([
          ...runes.take(position),
          0xAC00 + (initial * 21 + replacement) * 28 + finalSound,
          ...runes.skip(position + 1),
        ]),
    ];
  }
}

/// 교육과정 기준과 교과서 단원을 분리하기 위한 초등 문법 주제.
class KoreanElementaryTopic {
  const KoreanElementaryTopic({
    required this.id,
    required this.gradeBand,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.learningGoal,
    required this.officialBasis,
    this.textbookAliases = const [],
    this.conceptPages = const [],
    this.commonMistakes = const [],
    this.interactiveCards = const [],
  });

  final String id;
  final KoreanElementaryGradeBand gradeBand;
  final int order;
  final String title;
  final String subtitle;
  final String learningGoal;
  final String officialBasis;
  final List<String> textbookAliases;
  final List<KoreanElementaryConceptPage> conceptPages;
  final List<String> commonMistakes;
  final List<KoreanJamoAssemblyCard> interactiveCards;
}

/// 개념 설명 중간에 짧게 제시하는 개념문제 A.
class KoreanConceptQuestionA {
  const KoreanConceptQuestionA({
    required this.id,
    required this.topicId,
    required this.gradeBand,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    required this.officialBasis,
  });

  final String id;
  final String topicId;
  final KoreanElementaryGradeBand gradeBand;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final String officialBasis;

  /// 정답 인덱스를 보기에 맞춰 다시 계산한 객관식 문항을 만든다.
  SciencePredictItem toScienceItem({Random? random}) {
    final base = SciencePredictItem(
      id: id,
      question: question,
      choices: choices,
      correctIndex: correctIndex,
      why: explanation,
      whyPoints: officialBasis,
    );
    return base.shuffledChoices(random);
  }
}

/// 개념을 배운 뒤 문장과 낱말에 적용하는 단원 연습문제.
class KoreanElementaryPracticeQuestion {
  const KoreanElementaryPracticeQuestion({
    required this.id,
    required this.topicId,
    required this.gradeBand,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String topicId;
  final KoreanElementaryGradeBand gradeBand;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explanation;

  SciencePredictItem toScienceItem({Random? random}) => SciencePredictItem(
    id: id,
    question: question,
    choices: choices,
    correctIndex: correctIndex,
    why: explanation,
  ).shuffledChoices(random);
}

/// 초등 1~4학년군 1차 문법 콘텐츠.
class KoreanElementaryGrammar {
  KoreanElementaryGrammar._();

  static const officialSource = '교육부 고시 제2022-33호 [별책 5] 국어과 교육과정 · NCIC 대조 필요';

  /// 7~8세 상황에 맞는 말에만 붙인다. 주제 원본의 페이지 목록에는 넣지 않는다.
  static const greetingPage = KoreanElementaryConceptPage(
    title: '인사하기',
    body: '사람을 만나면 먼저 인사해. 눈을 보고 안녕하세요라고 말해 봐.',
    examples: ['안녕하세요.'],
  );

  /// 7~8세 상황에 맞는 말에만 붙인다. 주제 원본의 페이지 목록에는 넣지 않는다.
  static const thanksPage = KoreanElementaryConceptPage(
    title: '고마워요',
    body: '도움을 받거나 좋은 일을 해 주면 고마워요라고 말해 봐.',
    examples: ['고마워요.', '도와줘서 고마워요.'],
  );

  static const hangulPracticeBank = <KoreanHangulPracticeQuestion>[
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-001',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '가',
      choices: ['가', '나', '다', '마'],
      answer: '가',
      explanation: '들려준 소리는 가야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-002',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '나',
      choices: ['라', '나', '다', '가'],
      answer: '나',
      explanation: '들려준 소리는 나야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-003',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '모',
      choices: ['무', '모', '마', '미'],
      answer: '모',
      explanation: '들려준 소리는 모야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-004',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '바',
      choices: ['보', '부', '바', '비'],
      answer: '바',
      explanation: '들려준 소리는 바야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-005',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '다',
      choices: ['다', '라', '나', '더'],
      answer: '다',
      explanation: '들려준 소리는 다야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-006',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '밥',
      choices: ['밤', '법', '밥', '빔'],
      answer: '밥',
      explanation: '들려준 소리는 밥이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-007',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '집',
      choices: ['집', '짐', '잡', '즙'],
      answer: '집',
      explanation: '들려준 소리는 집이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-008',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '공',
      choices: ['궁', '공', '곤', '강'],
      answer: '공',
      explanation: '들려준 소리는 공이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-009',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '나비',
      choices: ['나무', '나비', '너비', '누비'],
      answer: '나비',
      explanation: '들려준 소리는 나비야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-010',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '바다',
      choices: ['바다', '보다', '부다', '버디'],
      answer: '바다',
      explanation: '들려준 소리는 바다야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-011',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '우유',
      choices: ['오이', '우유', '우물', '아유'],
      answer: '우유',
      explanation: '들려준 소리는 우유야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'LISTEN-012',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '토끼',
      choices: ['토마토', '도끼', '토끼', '토리'],
      answer: '토끼',
      explanation: '들려준 소리는 토끼야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-001',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㄱ',
      choices: ['자음', '모음'],
      answer: '자음',
      explanation: 'ㄱ은 자음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-002',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅏ',
      choices: ['자음', '모음'],
      answer: '모음',
      explanation: 'ㅏ는 모음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-003',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅁ',
      choices: ['자음', '모음'],
      answer: '자음',
      explanation: 'ㅁ은 자음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-004',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅗ',
      choices: ['자음', '모음'],
      answer: '모음',
      explanation: 'ㅗ는 모음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-005',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅂ',
      choices: ['자음', '모음'],
      answer: '자음',
      explanation: 'ㅂ은 자음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-006',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅜ',
      choices: ['자음', '모음'],
      answer: '모음',
      explanation: 'ㅜ는 모음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-007',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㄴ',
      choices: ['자음', '모음'],
      answer: '자음',
      explanation: 'ㄴ은 자음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-008',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅣ',
      choices: ['자음', '모음'],
      answer: '모음',
      explanation: 'ㅣ는 모음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-009',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅅ',
      choices: ['자음', '모음'],
      answer: '자음',
      explanation: 'ㅅ은 자음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-010',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅓ',
      choices: ['자음', '모음'],
      answer: '모음',
      explanation: 'ㅓ는 모음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-011',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅎ',
      choices: ['자음', '모음'],
      answer: '자음',
      explanation: 'ㅎ은 자음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'CLASS-012',
      type: KoreanHangulPracticeType.classify,
      prompt: '이 글자는 자음일까요, 모음일까요?  ㅛ',
      choices: ['자음', '모음'],
      answer: '모음',
      explanation: 'ㅛ는 모음이야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-001',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '밥의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 1개 모음 1개', '자음 2개 모음 1개', '자음 2개 모음 2개', '자음 1개 모음 2개'],
      answer: '자음 2개 모음 1개',
      explanation: '밥은 ㅂ, ㅏ, ㅂ으로 이루어져 자음 2개와 모음 1개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-002',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '집의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 1개 모음 1개', '자음 2개 모음 1개', '자음 2개 모음 2개', '자음 1개 모음 2개'],
      answer: '자음 2개 모음 1개',
      explanation: '집은 ㅈ, ㅣ, ㅂ으로 이루어져 자음 2개와 모음 1개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-003',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '공의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 1개 모음 1개', '자음 2개 모음 1개', '자음 2개 모음 2개', '자음 1개 모음 2개'],
      answer: '자음 2개 모음 1개',
      explanation: '공은 ㄱ, ㅗ, ㅇ으로 이루어져 자음 2개와 모음 1개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-004',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '나비의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 1개 모음 2개', '자음 2개 모음 1개', '자음 2개 모음 2개', '자음 3개 모음 2개'],
      answer: '자음 2개 모음 2개',
      explanation: '나비는 ㄴ, ㅏ, ㅂ, ㅣ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-005',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '바다의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 1개 모음 2개', '자음 2개 모음 2개', '자음 2개 모음 1개', '자음 3개 모음 2개'],
      answer: '자음 2개 모음 2개',
      explanation: '바다는 ㅂ, ㅏ, ㄷ, ㅏ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-006',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '토끼의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 1개 모음 2개', '자음 3개 모음 2개', '자음 2개 모음 1개'],
      answer: '자음 2개 모음 2개',
      explanation: '토끼는 ㅌ, ㅗ, ㄲ, ㅣ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-007',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '나무의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 1개 모음 2개', '자음 2개 모음 1개', '자음 3개 모음 2개'],
      answer: '자음 2개 모음 2개',
      explanation: '나무는 ㄴ, ㅏ, ㅁ, ㅜ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-008',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '우유의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 1개 모음 2개', '자음 2개 모음 1개', '자음 1개 모음 1개'],
      answer: '자음 2개 모음 2개',
      explanation: '우유는 ㅇ, ㅜ, ㅇ, ㅠ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-009',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '하마의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 1개 모음 2개', '자음 2개 모음 1개', '자음 3개 모음 2개'],
      answer: '자음 2개 모음 2개',
      explanation: '하마는 ㅎ, ㅏ, ㅁ, ㅏ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-010',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '두부의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 1개 모음 2개', '자음 2개 모음 1개', '자음 3개 모음 2개'],
      answer: '자음 2개 모음 2개',
      explanation: '두부는 ㄷ, ㅜ, ㅂ, ㅜ로 이루어져 자음 2개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-011',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '가방의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 3개 모음 2개', '자음 2개 모음 3개', '자음 1개 모음 2개'],
      answer: '자음 3개 모음 2개',
      explanation: '가방은 ㄱ, ㅏ, ㅂ, ㅏ, ㅇ으로 이루어져 자음 3개와 모음 2개야.',
    ),
    KoreanHangulPracticeQuestion(
      id: 'COUNT-012',
      type: KoreanHangulPracticeType.countJamo,
      prompt: '사과의 자음과 모음은 각각 몇 개일까요?',
      choices: ['자음 2개 모음 2개', '자음 1개 모음 2개', '자음 2개 모음 3개', '자음 3개 모음 2개'],
      answer: '자음 2개 모음 2개',
      explanation: '사과는 ㅅ, ㅏ, ㄱ, ㅘ로 이루어져 자음 2개와 모음 2개로 세어.',
    ),
  ];

  /// 5~6세용 낱말찾기 문제은행.
  /// 사전식 정의 대신 아이가 생활에서 보고 들은 말로 설명한다.
  static const preschoolWordChoiceBank = <KoreanWordChoiceQuestion>[
    KoreanWordChoiceQuestion(
      id: 'PWORD-001',
      objectLabel: '꽃 옆을 팔랑팔랑 날아다녀요.',
      prompt: '무슨 이름일까요?',
      choices: ['나비', '너비', '나무'],
      answer: '나비',
      explanation: '꽃 옆을 날아다니는 것은 나비야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-002',
      objectLabel: '빨갛거나 초록색이고 아삭아삭 먹어요.',
      prompt: '무슨 이름일까요?',
      choices: ['사과', '소과', '사자'],
      answer: '사과',
      explanation: '아삭아삭 먹는 과일은 사과야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-003',
      objectLabel: '귀가 길고 깡충깡충 뛰어요.',
      prompt: '무슨 동물일까요?',
      choices: ['토끼', '도끼', '토리'],
      answer: '토끼',
      explanation: '귀가 길고 뛰는 동물은 토끼야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-004',
      objectLabel: '야옹야옹 울고 털이 보들보들해요.',
      prompt: '무슨 동물일까요?',
      choices: ['고양이', '고야이', '강아지'],
      answer: '고양이',
      explanation: '야옹 우는 동물은 고양이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-005',
      objectLabel: '멍멍 짖고 꼬리를 흔들어요.',
      prompt: '무슨 동물일까요?',
      choices: ['강아지', '강아치', '고양이'],
      answer: '강아지',
      explanation: '멍멍 짖는 동물은 강아지야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-006',
      objectLabel: '비가 올 때 펼쳐서 써요.',
      prompt: '무슨 물건일까요?',
      choices: ['우산', '우손', '모자'],
      answer: '우산',
      explanation: '비를 막는 물건은 우산이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-007',
      objectLabel: '밤하늘에서 둥글게 빛나요.',
      prompt: '무엇일까요?',
      choices: ['달', '돌', '별'],
      answer: '달',
      explanation: '밤하늘에서 둥글게 빛나는 것은 달이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-008',
      objectLabel: '앉을 때 사용하는 물건이에요.',
      prompt: '무슨 물건일까요?',
      choices: ['의자', '이자', '우산'],
      answer: '의자',
      explanation: '앉을 때 쓰는 물건은 의자야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-009',
      objectLabel: '손에 쥐고 글씨를 써요.',
      prompt: '무슨 물건일까요?',
      choices: ['연필', '연팔', '지우개'],
      answer: '연필',
      explanation: '글씨를 쓰는 물건은 연필이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-010',
      objectLabel: '물을 담아 마셔요.',
      prompt: '무슨 물건일까요?',
      choices: ['컵', '캅', '공'],
      answer: '컵',
      explanation: '물을 담아 마시는 것은 컵이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-011',
      objectLabel: '껍데기를 까서 먹는 노란 음식이에요.',
      prompt: '무슨 음식일까요?',
      choices: ['달걀', '달갈', '사과'],
      answer: '달걀',
      explanation: '껍데기를 까서 먹는 음식은 달걀이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-012',
      objectLabel: '물속에서 헤엄쳐요.',
      prompt: '무슨 동물일까요?',
      choices: ['물고기', '물구기', '토끼'],
      answer: '물고기',
      explanation: '물속에서 헤엄치는 동물은 물고기야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-013',
      objectLabel: '줄기와 초록 잎이 자라요.',
      prompt: '무엇일까요?',
      choices: ['나무', '너무', '나비'],
      answer: '나무',
      explanation: '줄기와 잎이 자라는 것은 나무야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-014',
      objectLabel: '알록달록 피고 좋은 냄새가 나요.',
      prompt: '무엇일까요?',
      choices: ['꽃', '꼿', '공'],
      answer: '꽃',
      explanation: '알록달록 피는 것은 꽃이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-015',
      objectLabel: '하늘에서 환하게 빛나요.',
      prompt: '무엇일까요?',
      choices: ['해', '헤', '달'],
      answer: '해',
      explanation: '하늘에서 환하게 빛나는 것은 해야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-016',
      objectLabel: '하늘에 둥둥 떠 있어요.',
      prompt: '무엇일까요?',
      choices: ['구름', '구룸', '나무'],
      answer: '구름',
      explanation: '하늘에 둥둥 떠 있는 것은 구름이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-017',
      objectLabel: '하늘에서 물방울이 톡톡 떨어져요.',
      prompt: '무엇일까요?',
      choices: ['비', '피', '눈'],
      answer: '비',
      explanation: '하늘에서 떨어지는 물방울은 비야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-018',
      objectLabel: '겨울 하늘에서 하얗게 내려와요.',
      prompt: '무엇일까요?',
      choices: ['눈', '논', '비'],
      answer: '눈',
      explanation: '겨울에 하얗게 내리는 것은 눈이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-019',
      objectLabel: '사람을 태우고 부릉부릉 달려요.',
      prompt: '무슨 탈것일까요?',
      choices: ['버스', '보스', '우산'],
      answer: '버스',
      explanation: '사람을 태우고 달리는 탈것은 버스야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-020',
      objectLabel: '물건을 넣어 등에 메요.',
      prompt: '무슨 물건일까요?',
      choices: ['가방', '가반', '공'],
      answer: '가방',
      explanation: '물건을 넣어 메는 것은 가방이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-021',
      objectLabel: '발에 신고 걸어요.',
      prompt: '무슨 물건일까요?',
      choices: ['신발', '심발', '모자'],
      answer: '신발',
      explanation: '발에 신는 물건은 신발이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-022',
      objectLabel: '머리에 쓰고 햇빛을 가려요.',
      prompt: '무슨 물건일까요?',
      choices: ['모자', '모소', '우산'],
      answer: '모자',
      explanation: '머리에 쓰는 물건은 모자야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-023',
      objectLabel: '밀가루로 만들고 폭신폭신해요.',
      prompt: '무슨 음식일까요?',
      choices: ['빵', '방', '밥'],
      answer: '빵',
      explanation: '밀가루로 만든 음식은 빵이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-024',
      objectLabel: '하얗고 꿀꺽꿀꺽 마셔요.',
      prompt: '무슨 음료일까요?',
      choices: ['우유', '우이', '물'],
      answer: '우유',
      explanation: '하얗게 마시는 음료는 우유야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-025',
      objectLabel: '노랗고 껍질을 벗겨 먹어요.',
      prompt: '무슨 과일일까요?',
      choices: ['바나나', '버나나', '사과'],
      answer: '바나나',
      explanation: '노랗고 껍질을 벗겨 먹는 과일은 바나나야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-026',
      objectLabel: '던지고 굴리며 놀아요.',
      prompt: '무슨 물건일까요?',
      choices: ['공', '콩', '책'],
      answer: '공',
      explanation: '던지고 굴리며 노는 것은 공이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-027',
      objectLabel: '그림과 글이 있고 읽어 봐요.',
      prompt: '무슨 물건일까요?',
      choices: ['책', '잭', '공'],
      answer: '책',
      explanation: '그림과 글을 보는 물건은 책이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-028',
      objectLabel: '째깍째깍 시간을 알려 줘요.',
      prompt: '무슨 물건일까요?',
      choices: ['시계', '시게', '컵'],
      answer: '시계',
      explanation: '시간을 알려 주는 물건은 시계야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-029',
      objectLabel: '밤에 누워서 잠을 자요.',
      prompt: '무엇일까요?',
      choices: ['침대', '침데', '의자'],
      answer: '침대',
      explanation: '누워서 잠을 자는 곳은 침대야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'PWORD-030',
      objectLabel: '방에 들어갈 때 열고 닫아요.',
      prompt: '무엇일까요?',
      choices: ['문', '문은', '눈'],
      answer: '문',
      explanation: '방에 들어갈 때 열고 닫는 것은 문이야.',
    ),
  ];

  static final wordChoiceBank = <KoreanWordChoiceQuestion>[
    KoreanWordChoiceQuestion(
      id: 'WORD-001',
      objectLabel: '날개가 있고 꽃 주변을 날아다녀요.',
      prompt: '이 사물의 이름을 찾아 봐요.',
      choices: ['나비', '니비', '너비'],
      answer: '나비',
      explanation: '꽃 주변을 날아다니는 곤충은 나비야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-002',
      objectLabel: '빨갛거나 초록색이고 나무에서 열려요.',
      prompt: '이 사물의 이름을 찾아 봐요.',
      choices: ['사과', '소과', '서과'],
      answer: '사과',
      explanation: '나무에서 열리는 과일은 사과야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-003',
      objectLabel: '물결이 있고 물놀이를 할 수 있어요.',
      prompt: '이곳의 이름을 찾아 봐요.',
      choices: ['바다', '버다', '보다'],
      answer: '바다',
      explanation: '물결이 넓게 펼쳐진 곳은 바다야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-004',
      objectLabel: '귀가 길고 깡충깡충 뛰어요.',
      prompt: '이 동물의 이름을 찾아 봐요.',
      choices: ['토끼', '도끼', '토기'],
      answer: '토끼',
      explanation: '귀가 길고 깡충깡충 뛰는 동물은 토끼야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-005',
      objectLabel: '집에서 키우고 야옹 하고 울어요.',
      prompt: '이 동물의 이름을 찾아 봐요.',
      choices: ['고양이', '고야이', '구양이'],
      answer: '고양이',
      explanation: '야옹 하고 우는 동물은 고양이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-006',
      objectLabel: '비가 올 때 머리 위에 펴요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['우산', '우손', '오산'],
      answer: '우산',
      explanation: '비를 막을 때 쓰는 물건은 우산이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-007',
      objectLabel: '둥글고 밤하늘에서 빛나요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['달', '돌', '델'],
      answer: '달',
      explanation: '밤하늘에서 빛나는 것은 달이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-008',
      objectLabel: '책을 읽을 때 앉는 곳이에요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['의자', '이자', '오자'],
      answer: '의자',
      explanation: '앉을 때 사용하는 물건은 의자야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-009',
      objectLabel: '따뜻하고 노란 빛을 내요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['햇빛', '핫빛', '해빛'],
      answer: '햇빛',
      explanation: '따뜻하고 밝게 비추는 빛은 햇빛이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-010',
      objectLabel: '손에 들고 글씨를 써요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['연필', '연팔', '연풀'],
      answer: '연필',
      explanation: '글씨를 쓰는 도구는 연필이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-011',
      objectLabel: '물을 마실 때 사용하는 그릇이에요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['컵', '캅', '콥'],
      answer: '컵',
      explanation: '물을 담아 마시는 물건은 컵이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-012',
      objectLabel: '아침에 먹는 노란 음식이에요.',
      prompt: '이 음식의 이름을 찾아 봐요.',
      choices: ['달걀', '달갈', '돌걀'],
      answer: '달걀',
      explanation: '껍데기를 깨서 먹는 음식은 달걀이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-013',
      objectLabel: '멍멍 하고 울며 사람과 함께 지내요.',
      prompt: '이 동물의 이름을 찾아 봐요.',
      choices: ['강아지', '강아치', '강아자'],
      answer: '강아지',
      explanation: '멍멍 하고 우는 동물은 강아지야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-014',
      objectLabel: '물속에서 헤엄치며 지느러미가 있어요.',
      prompt: '이 동물의 이름을 찾아 봐요.',
      choices: ['물고기', '물고기이', '물구기'],
      answer: '물고기',
      explanation: '물속에서 헤엄치는 동물은 물고기야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-015',
      objectLabel: '줄기가 있고 잎과 가지가 자라요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['나무', '너무', '나모'],
      answer: '나무',
      explanation: '줄기와 잎이 자라는 것은 나무야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-016',
      objectLabel: '알록달록 피고 향기가 나요.',
      prompt: '이 식물의 이름을 찾아 봐요.',
      choices: ['꽃', '꼿', '콧'],
      answer: '꽃',
      explanation: '알록달록 피는 식물은 꽃이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-017',
      objectLabel: '하늘에서 빛과 따뜻함을 보내요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['해', '혜', '헤'],
      answer: '해',
      explanation: '하늘에서 빛나는 것은 해야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-018',
      objectLabel: '하늘에 떠 있고 하얗거나 회색이에요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['구름', '구룸', '구름이'],
      answer: '구름',
      explanation: '하늘에 떠 있는 것은 구름이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-019',
      objectLabel: '하늘에서 물방울이 떨어져요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['비', '피', '비이'],
      answer: '비',
      explanation: '하늘에서 떨어지는 물방울은 비야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-020',
      objectLabel: '겨울에 하늘에서 내려오는 하얀 것이에요.',
      prompt: '이것의 이름을 찾아 봐요.',
      choices: ['눈', '논', '눈이'],
      answer: '눈',
      explanation: '겨울에 하늘에서 내리는 하얀 것은 눈이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-021',
      objectLabel: '사람을 태우고 길을 달려요.',
      prompt: '이 탈것의 이름을 찾아 봐요.',
      choices: ['버스', '버스으', '보스'],
      answer: '버스',
      explanation: '사람을 태우고 달리는 탈것은 버스야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-022',
      objectLabel: '두 바퀴가 있고 발로 밟아 움직여요.',
      prompt: '이 탈것의 이름을 찾아 봐요.',
      choices: ['자전거', '자정거', '자전고'],
      answer: '자전거',
      explanation: '두 바퀴를 발로 밟아 움직이는 탈것은 자전거야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-023',
      objectLabel: '친구들과 함께 배우러 가는 곳이에요.',
      prompt: '이곳의 이름을 찾아 봐요.',
      choices: ['학교', '학꾜', '학고'],
      answer: '학교',
      explanation: '친구들과 공부하러 가는 곳은 학교야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-024',
      objectLabel: '책이나 물건을 넣어 등에 메요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['가방', '가방이', '가반'],
      answer: '가방',
      explanation: '물건을 넣어 메는 것은 가방이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-025',
      objectLabel: '발에 신고 걸을 때 사용해요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['신발', '신발이', '심발'],
      answer: '신발',
      explanation: '발에 신는 물건은 신발이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-026',
      objectLabel: '머리에 쓰고 햇빛을 가려요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['모자', '모소', '모자아'],
      answer: '모자',
      explanation: '머리에 쓰는 물건은 모자야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-027',
      objectLabel: '국이나 밥을 먹을 때 손에 들어요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['숟가락', '숫가락', '숟가락이'],
      answer: '숟가락',
      explanation: '국이나 밥을 먹을 때 쓰는 것은 숟가락이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-028',
      objectLabel: '밀가루로 만들고 부드럽게 먹어요.',
      prompt: '이 음식의 이름을 찾아 봐요.',
      choices: ['빵', '방', '빰'],
      answer: '빵',
      explanation: '밀가루로 만든 음식은 빵이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-029',
      objectLabel: '하얗고 마시면 키가 자라는 데 도움을 줘요.',
      prompt: '이 음식의 이름을 찾아 봐요.',
      choices: ['우유', '우이', '오유'],
      answer: '우유',
      explanation: '하얗게 마시는 음료는 우유야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-030',
      objectLabel: '노랗고 껍질을 벗겨 먹는 과일이에요.',
      prompt: '이 과일의 이름을 찾아 봐요.',
      choices: ['바나나', '바나너', '버나나'],
      answer: '바나나',
      explanation: '노랗고 껍질을 벗겨 먹는 과일은 바나나야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-031',
      objectLabel: '밥을 지어 먹는 하얀 곡식이에요.',
      prompt: '이 음식의 이름을 찾아 봐요.',
      choices: ['쌀', '쌀이', '쌜'],
      answer: '쌀',
      explanation: '밥을 짓는 곡식은 쌀이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-032',
      objectLabel: '둥글고 던지거나 굴리며 놀아요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['공', '콩', '공이'],
      answer: '공',
      explanation: '던지거나 굴리며 노는 것은 공이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-033',
      objectLabel: '글과 그림이 있고 읽어 보는 물건이에요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['책', '책이', '잭'],
      answer: '책',
      explanation: '글과 그림을 읽는 물건은 책이야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-034',
      objectLabel: '시간을 알려 주는 물건이에요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['시계', '시게', '시괴'],
      answer: '시계',
      explanation: '시간을 알려 주는 물건은 시계야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-035',
      objectLabel: '밤에 누워서 잠을 자는 곳이에요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['침대', '침데', '짐대'],
      answer: '침대',
      explanation: '잠을 자는 곳은 침대야.',
    ),
    KoreanWordChoiceQuestion(
      id: 'WORD-036',
      objectLabel: '방과 밖을 오갈 때 여닫는 것이에요.',
      prompt: '이 물건의 이름을 찾아 봐요.',
      choices: ['문', '문이', '문은'],
      answer: '문',
      explanation: '방을 드나들 때 여닫는 것은 문이야.',
    ),
    ...koreanExtendedWordChoiceData.map(
      (data) => KoreanWordChoiceQuestion(
        id: data['id']!,
        objectLabel: data['objectLabel']!,
        prompt: data['prompt']!,
        choices: data['choices']!.split('|'),
        answer: data['answer']!,
        explanation: data['explanation']!,
        theme: data['theme']!,
      ),
    ),
  ];

  static List<KoreanWordChoiceQuestion> randomWordChoices({
    int count = 10,
    Random? random,
    bool phoneticChoices = false,
    bool preschool = false,
  }) {
    final source = [...(preschool ? preschoolWordChoiceBank : wordChoiceBank)];
    final rng = random ?? Random();
    source.shuffle(rng);
    return [
      for (var i = 0; i < count; i++)
        source[i % source.length].shuffled(
          rng,
          phoneticChoices: phoneticChoices,
        ),
    ];
  }

  static List<KoreanHangulPracticeItem> randomHangulPractice(
    KoreanHangulPracticeType type, {
    int count = 10,
    Random? random,
    KoreanHangulLearningLevel level = KoreanHangulLearningLevel.grade1,
  }) {
    final source = hangulPracticeBank.where((q) {
      if (q.type != type) return false;
      return switch (level) {
        KoreanHangulLearningLevel.preschool => !{
          'LISTEN-009',
          'LISTEN-010',
          'LISTEN-011',
          'LISTEN-012',
          'COUNT-011',
          'COUNT-012',
        }.contains(q.id),
        KoreanHangulLearningLevel.grade1 => !{
          'LISTEN-011',
          'LISTEN-012',
          'COUNT-011',
          'COUNT-012',
        }.contains(q.id),
        KoreanHangulLearningLevel.grade2 => true,
      };
    }).toList();
    final rng = random ?? Random();
    source.shuffle(rng);
    if (source.isEmpty) return const [];
    // 유아 단계도 항상 10문항을 경험하도록, 작은 문제은행은 순환해 채운다.
    return [
      for (var i = 0; i < count; i++) source[i % source.length].shuffled(rng),
    ];
  }

  static const topics = <KoreanElementaryTopic>[
    KoreanElementaryTopic(
      id: 'EL12-SOUND-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      order: 1,
      title: '글자와 소리',
      subtitle: '글자와 소리가 어떻게 이어지는지 알아봐',
      learningGoal: '자음과 모음을 구별하고 글자와 소리의 관계를 익힌다.',
      officialBasis: officialSource,
      textbookAliases: ['자음과 모음', '소리와 글자'],
      interactiveCards: [
        KoreanJamoAssemblyCard(
          result: '가',
          parts: ['ㄱ', 'ㅏ'],
          partNames: ['기역', '아'],
          hint: '자음 ㄱ과 모음 ㅏ가 만나 가가 돼.',
        ),
        KoreanJamoAssemblyCard(
          result: '나',
          parts: ['ㄴ', 'ㅏ'],
          partNames: ['니은', '아'],
          hint: '자음 ㄴ과 모음 ㅏ가 만나 나가 돼.',
        ),
        KoreanJamoAssemblyCard(
          result: '모',
          parts: ['ㅁ', 'ㅗ'],
          partNames: ['미음', '오'],
          hint: '자음 ㅁ과 모음 ㅗ가 만나 모가 돼.',
        ),
        KoreanJamoAssemblyCard(
          result: '밥',
          parts: ['ㅂ', 'ㅏ', 'ㅂ'],
          partNames: ['비읍', '아', '비읍'],
          hint: '밥은 자음, 모음, 받침 자음이 차례로 모인 글자야.',
        ),
        KoreanJamoAssemblyCard(
          result: '집',
          parts: ['ㅈ', 'ㅣ', 'ㅂ'],
          partNames: ['지읒', '이', '비읍'],
          hint: '마지막 ㅂ은 글자 아래에 놓인 받침이야.',
        ),
        KoreanJamoAssemblyCard(
          result: '공',
          parts: ['ㄱ', 'ㅗ', 'ㅇ'],
          partNames: ['기역', '오', '이응'],
          hint: '공도 마지막에 받침 ㅇ이 들어가.',
        ),
      ],
      conceptPages: [
        KoreanElementaryConceptPage(
          title: '오늘 배울 것',
          body: '오늘은 글자와 소리가 어떻게 이어지는지 알아볼 거야.',
        ),
        KoreanElementaryConceptPage(
          title: '소리와 글자는 다를 수 있어',
          body: '귀로 듣는 것은 소리야. 눈으로 보는 것은 글자야. 글자를 보면 어떤 소리인지 떠올릴 수 있어.',
          examples: ['가를 보고 “가”라고 말해 봐.', '나를 보고 “나”라고 말해 봐.'],
        ),
        KoreanElementaryConceptPage(
          title: '자음과 모음',
          body: '자음과 모음은 한글을 만드는 두 친구야. 두 친구가 만나면 가, 나 같은 글자가 만들어져.',
          examples: ['ㄱ + ㅏ = 가', 'ㄴ + ㅏ = 나', 'ㅁ + ㅗ = 모'],
        ),
        KoreanElementaryConceptPage(
          title: '글자를 소리 내어 읽어 봐',
          body: '글자를 손가락으로 가리키고 천천히 소리 내어 읽어 봐. 눈으로 보고 입으로 말하면 더 잘 기억할 수 있어.',
          examples: ['나 → “나”', '다 → “다”', '마 → “마”'],
        ),
        KoreanElementaryConceptPage(
          title: '자음과 모음이 만나면',
          body: '자음과 모음이 자리에 모이면 한 글자가 돼. 하나씩 소리를 내고, 마지막에는 붙여서 읽어 봐.',
          examples: ['ㅁ + ㅏ → 마', 'ㅂ + ㅗ → 보', 'ㅅ + ㅜ → 수'],
        ),
        KoreanElementaryConceptPage(
          title: '받침이 있는 글자도 읽어 봐',
          body: '글자 아래에 자음이 하나 더 붙으면 받침이라고 해. 아래까지 살펴보고 끝까지 읽어 봐.',
          examples: ['ㄱ + ㅏ + ㄴ → 간', 'ㅂ + ㅏ + ㅂ → 밥', 'ㅈ + ㅣ + ㅂ → 집'],
        ),
      ],
      commonMistakes: [
        '자음만 있는 ㄱ과 자음·모음이 모인 가를 같은 글자로 보지 않도록 해.',
        '글자의 모양과 실제로 내는 소리를 함께 확인해.',
        '받침을 빼고 읽지 말고 글자 아래까지 살펴봐.',
      ],
    ),
    KoreanElementaryTopic(
      id: 'EL12-WORD-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      order: 2,
      title: '낱말과 문장',
      subtitle: '낱말이 모여 문장이 되는 모습을 살펴봐',
      learningGoal: '낱말과 문장을 구별하고 짧은 문장을 완성한다.',
      officialBasis: officialSource,
      textbookAliases: ['낱말과 문장', '문장 만들기'],
      conceptPages: [
        KoreanElementaryConceptPage(
          title: '오늘 배울 것',
          body: '오늘은 낱말과 문장이 어떻게 다른지 알아볼 거야.',
        ),
        KoreanElementaryConceptPage(
          title: '낱말이란 무엇일까?',
          body: '낱말은 뜻을 가지고 있는 말의 한 덩어리야. ‘책’, ‘학교’, ‘달리다’처럼 혼자서도 뜻을 나타낼 수 있어.',
          examples: ['책', '학교', '달리다'],
        ),
        KoreanElementaryConceptPage(
          title: '문장이란 무엇일까?',
          body:
              '문장은 여러 낱말이 모여 하나의 생각을 나타내는 말이야. 문장을 읽으면 누가 무엇을 하는지, 어떤 일이 일어났는지 알 수 있어.',
          examples: ['나는 책을 읽어요.', '강아지가 달려요.'],
        ),
        KoreanElementaryConceptPage(
          title: '낱말과 문장을 구별해 봐',
          body: '‘사과’는 하나의 낱말이지만, ‘나는 사과를 먹어요.’는 여러 낱말이 모여 생각을 나타내는 문장이야.',
          examples: ['낱말: 사과', '문장: 나는 사과를 먹어요.'],
        ),
        KoreanElementaryConceptPage(
          title: '낱말을 이어 문장을 만들어 봐',
          body:
              '알맞은 낱말을 순서대로 이어 붙이면 내가 하고 싶은 말을 문장으로 나타낼 수 있어. 누가 무엇을 하는지 생각해 봐.',
          examples: ['강아지 + 가 + 달려요. → 강아지가 달려요.', '나는 + 물을 + 마셔요.'],
        ),
        KoreanElementaryConceptPage(
          title: '낱말 하나를 바꾸면 뜻도 달라져',
          body:
              '문장 속 낱말을 바꾸면 문장의 뜻이 달라질 수 있어. 어떤 낱말을 바꾸었는지 찾아보면 문장을 더 잘 이해할 수 있어.',
          examples: ['큰 공이 굴러가요.', '작은 공이 굴러가요.', '큰 ↔ 작은'],
        ),
      ],
      commonMistakes: [
        '낱말 하나를 문장이라고 생각하지 않도록 해.',
        '문장은 여러 낱말이 모여 하나의 생각을 나타내는지 확인해.',
        '낱말의 순서를 바꿀 때 문장의 뜻이 자연스러운지 읽어 봐.',
      ],
    ),
    KoreanElementaryTopic(
      id: 'EL12-PUNCT-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      order: 3,
      title: '문장 부호',
      subtitle: '문장의 끝을 알려 주는 표시를 알아봐',
      learningGoal: '마침표·물음표·느낌표의 쓰임을 구별한다.',
      officialBasis: officialSource,
      textbookAliases: ['문장 부호', '알맞은 문장 부호'],
      conceptPages: [
        KoreanElementaryConceptPage(
          title: '오늘 배울 것',
          body: '오늘은 문장의 뜻과 끝을 알려 주는 문장 부호를 알아볼 거야.',
        ),
        KoreanElementaryConceptPage(
          title: '문장 부호란 무엇일까?',
          body: '문장 부호는 문장을 읽을 때 뜻과 느낌을 알 수 있도록 도와주는 표시야.',
          examples: ['나는 학교에 가요.', '오늘 학교에 가니?', '와, 정말 멋지다!'],
        ),
        KoreanElementaryConceptPage(
          title: '마침표와 물음표',
          body: '그냥 알려 주는 문장의 맨 끝에는 마침표를 써. 누군가에게 물어보는 문장의 맨 끝에는 물음표를 써.',
          examples: ['나는 책을 읽어요.', '무슨 책을 읽니?'],
        ),
        KoreanElementaryConceptPage(
          title: '느낌표',
          body: '놀라거나 기쁜 마음을 강하게 나타내는 문장의 맨 끝에는 느낌표를 써.',
          examples: ['정말 멋지다!', '앗, 뜨거워!'],
        ),
        KoreanElementaryConceptPage(
          title: '문장 속에서 잠깐 쉬어 가는 쉼표',
          body:
              '쉼표는 문장 가운데에서 말을 잠깐 나누거나, 여러 가지를 차례로 늘어놓을 때 쓰는 표시야. 문장의 맨 끝에 쓰는 부호와 구별해 봐.',
          examples: ['사과, 배, 포도를 먹어요.', '민수야, 이리 와.'],
        ),
        KoreanElementaryConceptPage(
          title: '문장을 읽고 부호를 골라 봐',
          body:
              '무엇을 알려 주는지, 물어보는지, 느낌을 강하게 나타내는지 먼저 살펴봐. 그다음 문장의 맨 끝에 알맞은 부호를 써.',
          examples: [
            '나는 책을 읽어요. → 알려 주는 말',
            '책을 읽었니? → 물어보는 말',
            '정말 재미있다! → 느낌이 큰 말',
          ],
        ),
      ],
      commonMistakes: [
        '알려 주는 말인지, 묻는 말인지, 느낌을 나타내는 말인지 보고 부호를 골라.',
        '물어보는 문장에는 마침표가 아니라 물음표를 써.',
        '쉼표와 마침표의 위치를 바꾸어 쓰지 않도록 해.',
      ],
    ),
    KoreanElementaryTopic(
      id: 'EL12-EXPR-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      order: 4,
      title: '상황에 맞는 말',
      subtitle: '누구에게 어떻게 말하면 좋을지 생각해 봐',
      learningGoal: '상황과 상대에 맞는 인사말·높임말·예절 표현을 고른다.',
      officialBasis: officialSource,
      textbookAliases: ['바른 말', '상황에 맞게 말하기'],
      conceptPages: [
        KoreanElementaryConceptPage(
          title: '오늘 배울 것',
          body: '오늘은 누구에게, 어떤 상황에서, 어떻게 말하면 좋은지 알아볼 거야.',
        ),
        KoreanElementaryConceptPage(
          title: '상황을 먼저 살펴봐',
          body: '말을 하기 전에는 누구와 이야기하는지, 어디에서 이야기하는지, 무엇을 부탁하거나 알리려는지 생각해 봐.',
          examples: ['친구에게 부탁할 때', '선생님께 질문할 때', '처음 만난 사람에게 인사할 때'],
        ),
        KoreanElementaryConceptPage(
          title: '상대에 맞게 말해 봐',
          body:
              '친한 친구에게 하는 말과 어른께 하는 말은 다를 수 있어. 어른께 부탁할 때는 ‘주세요’, ‘돼요?’처럼 공손한 표현을 사용해.',
          examples: ['친구야, 연필 빌려 줘.', '선생님, 연필을 빌려도 돼요?'],
        ),
        KoreanElementaryConceptPage(
          title: '부탁과 감사의 말을 함께 써 봐',
          body: '부탁할 때는 공손하게 말하고, 도움을 받으면 고맙다는 말을 전하면 좋아.',
          examples: ['도와주세요.', '고마워.', '감사합니다.'],
        ),
        KoreanElementaryConceptPage(
          title: '인사말도 때와 장소에 따라 달라',
          body: '아침인지, 낮인지, 밤인지에 따라 어울리는 인사말이 달라. 헤어질 때와 다시 만날 때의 말도 생각해 봐.',
          examples: [
            '아침에 만나서: 안녕하세요.',
            '집을 나설 때: 다녀오겠습니다.',
            '밤에 잘 때: 안녕히 주무세요.',
          ],
        ),
        KoreanElementaryConceptPage(
          title: '말투와 표정도 함께 살펴봐',
          body: '같은 말이라도 목소리와 표정에 따라 느낌이 달라질 수 있어. 상대방이 기분 나쁘지 않도록 부드럽게 말해 봐.',
          examples: ['“도와줄래?”라고 부드럽게 말하기', '“고마워.”라고 눈을 보고 말하기'],
        ),
      ],
      commonMistakes: [
        '친구에게 쓰는 말을 어른께 그대로 사용하지 않도록 해.',
        '부탁할 때 명령하듯 말하기보다 공손한 표현을 골라.',
        '인사할 때는 상대를 바라보고 또렷하게 말해.',
      ],
    ),
    KoreanElementaryTopic(
      id: 'EL34-SPELL-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      order: 1,
      title: '맞춤법과 띄어쓰기 기초',
      subtitle: '소리와 글자가 다를 때 바르게 적어 봐',
      learningGoal: '기본 맞춤법과 낱말 사이 띄어쓰기를 실제 문장에 적용한다.',
      officialBasis: officialSource,
      textbookAliases: ['바르게 쓰기', '국어사전과 맞춤법'],
    ),
    KoreanElementaryTopic(
      id: 'EL34-WORD-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      order: 2,
      title: '낱말의 종류와 역할',
      subtitle: '낱말이 문장에서 어떤 일을 하는지 찾아봐',
      learningGoal: '사람·사물·동작·상태를 나타내는 낱말의 역할을 구별한다.',
      officialBasis: officialSource,
      textbookAliases: ['낱말의 종류', '문장 속 낱말'],
    ),
    KoreanElementaryTopic(
      id: 'EL34-SENT-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      order: 3,
      title: '문장의 중심',
      subtitle: '누가 무엇을 하는지 문장에서 찾아봐',
      learningGoal: '문장의 중심 내용과 주어·서술어의 기본 관계를 파악한다.',
      officialBasis: officialSource,
      textbookAliases: ['문장 성분', '문장의 짜임'],
    ),
    KoreanElementaryTopic(
      id: 'EL34-MEAN-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      order: 4,
      title: '낱말의 뜻과 쓰임',
      subtitle: '같은 말도 문장에 따라 뜻이 달라질 수 있어',
      learningGoal: '비슷한 말·반대말·문맥에 맞는 낱말을 구별한다.',
      officialBasis: officialSource,
      textbookAliases: ['낱말의 뜻', '사전에서 낱말 찾기'],
    ),
  ];

  static const conceptQuestions = <KoreanConceptQuestionA>[
    KoreanConceptQuestionA(
      id: 'EL12-SOUND-A-001',
      topicId: 'EL12-SOUND-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 중 자음과 모음이 함께 이루어진 글자는 무엇일까요?',
      choices: ['ㄱ', 'ㅏ', '가', 'ㅎ'],
      correctIndex: 2,
      explanation: '‘가’는 자음 ㄱ과 모음 ㅏ가 함께 모여서 이루어진 글자야.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL12-SOUND-A-002',
      topicId: 'EL12-SOUND-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 중 모음은 무엇일까요?',
      choices: ['ㄴ', 'ㅗ', 'ㅁ', 'ㅅ'],
      correctIndex: 1,
      explanation: 'ㅗ는 목소리가 막히지 않고 나는 모음이야. ㄴ, ㅁ, ㅅ은 자음이야.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL12-PUNCT-A-001',
      topicId: 'EL12-PUNCT-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 문장의 맨 끝 빈칸(㉠)에 들어갈 문장 부호는 무엇일까요?\n오늘 학교에 가니 ㉠',
      choices: ['.', ',', '?', '!'],
      correctIndex: 2,
      explanation: '누군가에게 물어보는 문장이니까 문장 맨 끝에 물음표(?)를 써.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL12-PUNCT-A-002',
      topicId: 'EL12-PUNCT-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 문장의 맨 끝 빈칸(㉠)에 들어갈 문장 부호는 무엇일까요?\n와, 정말 멋지다 ㉠',
      choices: ['?', '.', '!', ','],
      correctIndex: 2,
      explanation: '놀라거나 감탄하는 문장이니까 문장 맨 끝에 느낌표(!)를 써.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL12-WORD-A-001',
      topicId: 'EL12-WORD-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 중 낱말이 모여 생각을 나타내는 문장은 무엇일까요?',
      choices: ['달리다', '푸른', '나는 책을 읽어요.', '책'],
      correctIndex: 2,
      explanation: '“나는 책을 읽어요.”는 여러 낱말이 모여 하나의 생각을 나타내는 문장이야.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL12-EXPR-A-001',
      topicId: 'EL12-EXPR-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '선생님께 연필을 빌릴 때 가장 알맞은 말은 무엇일까요?',
      choices: ['연필 줘.', '연필 빌려도 돼요?', '연필 내놔.', '연필 있냐?'],
      correctIndex: 1,
      explanation: '선생님께 부탁할 때는 공손하게 “빌려도 돼요?”라고 말하면 좋아.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL34-SPELL-A-001',
      topicId: 'EL34-SPELL-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      question: '다음 문장에서 낱말 사이를 띄어 쓴 것은 무엇일까요?',
      choices: ['나는학교에간다.', '나는 학교에 간다.', '나는 학교에간다.', '나는학교에 간다.'],
      correctIndex: 1,
      explanation: '“나는”, “학교에”, “간다”는 각각의 낱말이니까 낱말 사이를 띄어 써.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL34-WORD-A-001',
      topicId: 'EL34-WORD-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      question: '다음 문장에서 움직임을 나타내는 낱말은 무엇일까요?\n민지가 공을 던졌어요.',
      choices: ['민지', '공', '던졌어요', '그림'],
      correctIndex: 2,
      explanation: '“던졌어요”는 무엇을 했는지 알려 주는 움직임의 낱말이야.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL34-SENT-A-001',
      topicId: 'EL34-SENT-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      question: '다음 문장에서 행동을 나타내는 낱말은 무엇일까요?\n수아가 그림을 그려요.',
      choices: ['수아가', '그림을', '그려요', '예뻐요'],
      correctIndex: 2,
      explanation: '“그려요”는 수아가 무엇을 하는지 알려 주는 행동의 낱말이야.',
      officialBasis: officialSource,
    ),
    KoreanConceptQuestionA(
      id: 'EL34-MEAN-A-001',
      topicId: 'EL34-MEAN-01',
      gradeBand: KoreanElementaryGradeBand.grade3to4,
      question: '다음 문장에서 “밝다”와 뜻이 반대인 낱말은 무엇일까요?\n방 안이 밝다.',
      choices: ['환하다', '어둡다', '맑다', '빛나다'],
      correctIndex: 1,
      explanation: '“밝다”와 반대되는 뜻을 가진 낱말은 “어둡다”야.',
      officialBasis: officialSource,
    ),
  ];

  static const practiceQuestions = <KoreanElementaryPracticeQuestion>[
    KoreanElementaryPracticeQuestion(
      id: 'EL12-SOUND-B-001',
      topicId: 'EL12-SOUND-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 중 자음과 모음이 바르게 모인 글자는 무엇일까요?',
      choices: ['ㄱㅏ', '가', 'ㄴㅏ', 'ㅁㅗ'],
      correctIndex: 1,
      explanation: '자음과 모음이 한 글자 안에 모이면 ‘가’처럼 읽고 쓸 수 있어.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-SOUND-B-002',
      topicId: 'EL12-SOUND-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '“나비”의 첫 글자 “나”는 어떤 자음과 모음이 모여 만든 글자일까요?',
      choices: ['ㄴ + ㅏ', 'ㄴ + ㅓ', 'ㅁ + ㅏ', 'ㅂ + ㅣ'],
      correctIndex: 0,
      explanation: '나는 자음 ㄴ과 모음 ㅏ가 모여 만든 글자야.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-WORD-B-001',
      topicId: 'EL12-WORD-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 중 낱말을 바르게 배열해 문장을 만든 것은 무엇일까요?',
      choices: ['읽어요 나는 책을.', '책을 읽어요 나는.', '나는 읽어요 책을.', '나는 책을 읽어요.'],
      correctIndex: 3,
      explanation: '‘나는 책을 읽어요.’처럼 낱말을 알맞은 순서로 배열하면 하나의 생각을 나타내는 문장이 돼.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-WORD-B-002',
      topicId: 'EL12-WORD-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 중 문장이 아닌 낱말은 무엇일까요?',
      choices: ['꽃', '꽃이 피어요.', '나는 꽃을 보아요.', '꽃이 예뻐요.'],
      correctIndex: 0,
      explanation: '‘꽃’은 하나의 낱말이고, 나머지는 여러 낱말이 모여 생각을 나타내는 문장이야.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-PUNCT-B-001',
      topicId: 'EL12-PUNCT-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 문장의 맨 끝 빈칸(㉠)에 들어갈 문장 부호는 무엇일까요?\n나는 학교에 가요 ㉠',
      choices: ['?', '!', '.', ','],
      correctIndex: 2,
      explanation: '무엇을 알려 주는 문장이므로 문장 맨 끝에 마침표(.)를 써.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-PUNCT-B-002',
      topicId: 'EL12-PUNCT-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '다음 문장의 맨 끝 빈칸(㉠)에 들어갈 문장 부호는 무엇일까요?\n정말 재미있다 ㉠',
      choices: ['.', '!', '?', ','],
      correctIndex: 1,
      explanation: '재미있다는 느낌을 강하게 나타내는 문장이므로 문장 맨 끝에 느낌표(!)를 써.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-EXPR-B-001',
      topicId: 'EL12-EXPR-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '선생님께 도움을 부탁할 때 가장 알맞은 말은 무엇일까요?',
      choices: ['이것 좀 해 줘.', '이것 좀 해.', '선생님, 이것을 도와주세요.', '빨리 해 줘.'],
      correctIndex: 2,
      explanation: '선생님께 부탁할 때는 ‘도와주세요’처럼 공손한 표현을 사용하면 좋아.',
    ),
    KoreanElementaryPracticeQuestion(
      id: 'EL12-EXPR-B-002',
      topicId: 'EL12-EXPR-01',
      gradeBand: KoreanElementaryGradeBand.grade1to2,
      question: '친구가 연필을 빌려 주었을 때 가장 알맞게 할 말은 무엇일까요?',
      choices: ['왜 빌려 줘?', '고마워.', '더 줘.', '빨리 가.'],
      correctIndex: 1,
      explanation: '친구가 도와주었으니 ‘고마워’라고 말하면 좋아.',
    ),
  ];

  static List<KoreanElementaryTopic> topicsFor(
    KoreanElementaryGradeBand gradeBand,
  ) => [
    for (final topic in topics)
      if (topic.gradeBand == gradeBand) topic,
  ]..sort((a, b) => a.order.compareTo(b.order));

  static List<KoreanConceptQuestionA> questionsFor(
    KoreanElementaryGradeBand gradeBand,
  ) => [
    for (final question in conceptQuestions)
      if (question.gradeBand == gradeBand) question,
  ];

  static List<KoreanConceptQuestionA> questionsForTopic(String topicId) => [
    for (final question in conceptQuestions)
      if (question.topicId == topicId) question,
  ];

  static List<KoreanElementaryPracticeQuestion> practiceForTopic(
    String topicId,
  ) => [
    for (final question in practiceQuestions)
      if (question.topicId == topicId) question,
  ];

  /// 학년군 연결, 보기 수, 정답 범위처럼 게시 전에 자동 확인할 항목.
  static List<String> validate() {
    final errors = <String>[];
    final topicById = {for (final topic in topics) topic.id: topic};
    final questionIds = <String>{};
    final practiceIds = <String>{};
    for (final topic in topics) {
      if (topic.conceptPages.isEmpty) {
        errors.add('${topic.id}: 개념정리가 아직 없습니다.');
      }
    }
    for (final question in conceptQuestions) {
      if (!questionIds.add(question.id)) {
        errors.add('${question.id}: 문제 ID가 중복되었습니다.');
      }
      final topic = topicById[question.topicId];
      if (topic == null) {
        errors.add('${question.id}: 연결된 주제가 없습니다.');
      } else if (topic.gradeBand != question.gradeBand) {
        errors.add('${question.id}: 주제와 문제의 학년군이 다릅니다.');
      }
      if (question.choices.length != 4) {
        errors.add('${question.id}: 보기는 4개여야 합니다.');
      }
      if (question.correctIndex < 0 ||
          question.correctIndex >= question.choices.length) {
        errors.add('${question.id}: 정답 위치가 보기 범위를 벗어났습니다.');
      }
      if (question.question.contains('빈칸') &&
          !question.question.contains('㉠')) {
        errors.add('${question.id}: 빈칸 위치 표기가 없습니다.');
      }
      if (question.explanation.trim().isEmpty) {
        errors.add('${question.id}: 해설이 비어 있습니다.');
      }
    }
    for (final question in practiceQuestions) {
      if (!practiceIds.add(question.id)) {
        errors.add('${question.id}: 연습문제 ID가 중복되었습니다.');
      }
      final topic = topicById[question.topicId];
      if (topic == null) {
        errors.add('${question.id}: 연결된 주제가 없습니다.');
      } else if (topic.gradeBand != question.gradeBand) {
        errors.add('${question.id}: 주제와 문제의 학년군이 다릅니다.');
      }
      if (question.choices.length != 4) {
        errors.add('${question.id}: 연습문제 보기는 4개여야 합니다.');
      }
      if (question.correctIndex < 0 ||
          question.correctIndex >= question.choices.length) {
        errors.add('${question.id}: 연습문제 정답 위치가 잘못되었습니다.');
      }
      if (question.explanation.trim().isEmpty) {
        errors.add('${question.id}: 연습문제 해설이 비어 있습니다.');
      }
    }
    return errors;
  }
}
