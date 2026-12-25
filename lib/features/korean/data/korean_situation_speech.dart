import 'dart:math';

import 'package:morpheusmath/features/korean/data/korean_hangul_spelling.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

/// 상황에 맞는 말. 누가 한 말을 듣고 알맞은 답을 고른다.
class KoreanSituationSpeechQuestion {
  const KoreanSituationSpeechQuestion({
    required this.id,
    required this.speaker,
    required this.line,
    required this.choices,
    required this.answer,
    required this.explanation,
  });

  final String id;

  /// 조사 없는 이름. 화면에서는 “친구가 말해요.”처럼 붙인다.
  final String speaker;

  /// 그 사람이 한 말. 질문 듣기가 읽는다.
  final String line;
  final List<String> choices;
  final String answer;
  final String explanation;

  Map<String, dynamic> toJson() => {
    'id': id,
    'speaker': speaker,
    'line': line,
    'choices': choices,
    'answer': answer,
    'explanation': explanation,
  };

  factory KoreanSituationSpeechQuestion.fromJson(Map<String, dynamic> json) {
    final choices = (json['choices'] as List<dynamic>? ?? const [])
        .map((value) => value.toString())
        .toList(growable: false);
    return KoreanSituationSpeechQuestion(
      id: json['id']?.toString() ?? '',
      speaker: json['speaker']?.toString() ?? '',
      line: json['line']?.toString() ?? '',
      choices: choices,
      answer: json['answer']?.toString() ?? '',
      explanation: json['explanation']?.toString() ?? '',
    );
  }

  String get speakerLabel => '${KoreanEojeol.asSubject(speaker)} 말해요.';

  /// 짧은 답은 2행 2열, 긴 답은 4행이다.
  bool get usesTwoByTwo => KoreanSituationSpeech.usesTwoByTwo(choices);

  KoreanSituationSpeechQuestion shuffled(Random random) {
    final next = [...choices]..shuffle(random);
    return KoreanSituationSpeechQuestion(
      id: id,
      speaker: speaker,
      line: line,
      choices: next,
      answer: answer,
      explanation: explanation,
    );
  }
}

class KoreanSituationSpeech {
  KoreanSituationSpeech._();

  /// 이 길이보다 긴 답이 있으면 한 줄에 하나씩 네 줄로 둔다.
  static const shortChoiceLength = 12;

  static bool usesTwoByTwo(List<String> choices) {
    var longest = 0;
    for (final choice in choices) {
      final length = choice.runes.length;
      if (length > longest) longest = length;
    }
    return longest <= shortChoiceLength;
  }

  static List<KoreanSituationSpeechQuestion> questionsFor(
    KoreanHangulLearningLevel level,
  ) {
    return switch (level) {
      KoreanHangulLearningLevel.preschool => const [],
      KoreanHangulLearningLevel.grade1 => _grade1,
      KoreanHangulLearningLevel.grade2 => _grade2,
    };
  }

  /// 9세에서 한 단계 더 생각해 보는 별도 상황 문제은행.
  static List<KoreanSituationSpeechQuestion> advancedQuestionsFor(
    KoreanHangulLearningLevel level,
  ) {
    return level == KoreanHangulLearningLevel.grade2
        ? _grade2Advanced
        : const [];
  }

  /// 7~8세. 인사와 고마움. 같은 장면에서 나올 법한 그럴듯한 오답으로 구성한다.
  static const _grade1 = <KoreanSituationSpeechQuestion>[
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-01',
      speaker: '친구',
      line: '안녕!',
      choices: ['안녕!', '잘 가!', '잘 자!', '다녀왔어.'],
      answer: '안녕!',
      explanation: '친구가 안녕이라고 하면 안녕이라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-02',
      speaker: '엄마',
      line: '학교 잘 다녀와.',
      choices: ['네, 다녀올게요.', '다녀왔습니다.', '안녕히 주무세요.', '잘 먹겠습니다.'],
      answer: '네, 다녀올게요.',
      explanation: '잘 다녀오라고 하면 네, 다녀올게요라고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-03',
      speaker: '친구',
      line: '가방 들어 줄게.',
      choices: ['고마워.', '미안해.', '괜찮아.', '잘 가.'],
      answer: '고마워.',
      explanation: '도와주면 고마워라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-04',
      speaker: '아빠',
      line: '맛있게 먹으렴.',
      choices: ['잘 먹겠습니다.', '잘 먹었습니다.', '다녀오겠습니다.', '안녕히 주무세요.'],
      answer: '잘 먹겠습니다.',
      explanation: '맛있게 먹으라고 하면 잘 먹겠습니다라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-05',
      speaker: '동생',
      line: '같이 놀래?',
      choices: ['좋아.', '잘 가.', '고마워.', '미안해.'],
      answer: '좋아.',
      explanation: '같이 놀자고 하면 좋아라고 답해도 좋아.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-06',
      speaker: '친구',
      line: '내일 또 놀자.',
      choices: ['응, 놀자.', '어서 와.', '미안해.', '고마워.'],
      answer: '응, 놀자.',
      explanation: '내일 또 놀자는 말에 응, 놀자라고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-07',
      speaker: '엄마',
      line: '사람을 만나면 인사해야지.',
      choices: ['안녕하세요.', '안녕히 가세요.', '잘 먹었습니다.', '안녕히 주무세요.'],
      answer: '안녕하세요.',
      explanation: '사람을 만나면 안녕하세요라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-08',
      speaker: '친구',
      line: '과자 줄까?',
      choices: ['고마워.', '미안해.', '잘 가.', '어서 와.'],
      answer: '고마워.',
      explanation: '과자를 주면 고마워라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-09',
      speaker: '할머니',
      line: '생일 축하한다.',
      choices: ['고맙습니다.', '죄송합니다.', '다녀왔습니다.', '잘 먹겠습니다.'],
      answer: '고맙습니다.',
      explanation: '축하를 받으면 고맙습니다라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-10',
      speaker: '친구',
      line: '부딪혀서 미안해.',
      choices: ['괜찮아.', '고마워.', '미안해.', '잘 가.'],
      answer: '괜찮아.',
      explanation: '친구가 사과하면 괜찮아라고 답해 줘.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-11',
      speaker: '엄마',
      line: '이제 잘 자렴.',
      choices: ['안녕히 주무세요.', '좋은 아침이에요.', '다녀오겠습니다.', '잘 먹겠습니다.'],
      answer: '안녕히 주무세요.',
      explanation: '잠자기 전에 어른께는 안녕히 주무세요라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-12',
      speaker: '친구',
      line: '내 장난감 빌려줄게.',
      choices: ['고마워.', '미안해.', '괜찮아.', '어서 와.'],
      answer: '고마워.',
      explanation: '친구가 빌려주면 고마워라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-13',
      speaker: '친구',
      line: '미안해, 내가 넘어뜨렸어.',
      choices: ['괜찮아.', '고마워.', '어서 와.', '잘 가.'],
      answer: '괜찮아.',
      explanation: '미안하다고 하면 괜찮아라고 말해 줘.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-14',
      speaker: '엄마',
      line: '밥 먹자.',
      choices: ['네, 갈게요.', '잘 먹었습니다.', '안녕히 주무세요.', '다녀오겠습니다.'],
      answer: '네, 갈게요.',
      explanation: '밥 먹자고 하면 네, 갈게요라고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-15',
      speaker: '친구',
      line: '오늘 내 생일이야.',
      choices: ['생일 축하해!', '고마워!', '미안해!', '잘 가!'],
      answer: '생일 축하해!',
      explanation: '생일인 친구에게는 생일 축하해라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-16',
      speaker: '동생',
      line: '넘어져서 아파.',
      choices: ['괜찮아?', '고마워.', '잘 가.', '어서 와.'],
      answer: '괜찮아?',
      explanation: '아프다고 하면 괜찮아라고 물어봐.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-17',
      speaker: '아빠',
      line: '다녀왔다.',
      choices: ['어서 오세요.', '잘 다녀오세요.', '안녕히 계세요.', '안녕히 주무세요.'],
      answer: '어서 오세요.',
      explanation: '집에 오신 분께는 어서 오세요라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-18',
      speaker: '친구',
      line: '나 이제 집에 갈게.',
      choices: ['잘 가.', '어서 와.', '잘 자.', '다녀왔어.'],
      answer: '잘 가.',
      explanation: '헤어질 때는 잘 가라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-19',
      speaker: '동생',
      line: '과자 나눠 먹자.',
      choices: ['좋아, 같이 먹자.', '잘 가.', '미안해.', '어서 와.'],
      answer: '좋아, 같이 먹자.',
      explanation: '나누자고 하면 좋아라고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-20',
      speaker: '엄마',
      line: '양치하고 자자.',
      choices: ['네, 양치할게요.', '다녀오겠습니다.', '잘 먹겠습니다.', '어서 오세요.'],
      answer: '네, 양치할게요.',
      explanation: '엄마 말씀에는 네라고 공손하게 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-21',
      speaker: '친구',
      line: '도와줘서 고마워.',
      choices: ['아니야, 괜찮아.', '미안해.', '잘 가.', '어서 와.'],
      answer: '아니야, 괜찮아.',
      explanation: '고맙다고 하면 아니야, 괜찮아라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-22',
      speaker: '할머니',
      line: '어서 와라.',
      choices: ['안녕하세요?', '안녕히 계세요.', '잘 먹었습니다.', '안녕히 주무세요.'],
      answer: '안녕하세요?',
      explanation: '할머니께는 안녕하세요라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-23',
      speaker: '친구',
      line: '내가 먼저 해도 돼?',
      choices: ['응, 먼저 해.', '잘 가.', '고마워.', '어서 와.'],
      answer: '응, 먼저 해.',
      explanation: '부탁에는 응, 먼저 해라고 마음을 전해.',
    ),
  ];

  /// 9세. 상대, 부탁, 때와 장소를 담는다.
  static const _grade2 = <KoreanSituationSpeechQuestion>[
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-01',
      speaker: '선생님',
      line: '연필이 필요하니?',
      choices: ['선생님, 연필을 빌려도 돼요?', '연필 줘.', '연필 내놔.', '연필 있냐?'],
      answer: '선생님, 연필을 빌려도 돼요?',
      explanation: '선생님께는 빌려도 돼요라고 공손하게 부탁해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-02',
      speaker: '선생님',
      line: '어려운 문제가 있니?',
      choices: ['선생님, 이것을 도와주세요.', '이것 좀 해 줘.', '빨리 해 줘.', '이것 좀 해.'],
      answer: '선생님, 이것을 도와주세요.',
      explanation: '선생님께 도움을 구할 때는 도와주세요라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-03',
      speaker: '친구',
      line: '연필 빌려 줄까?',
      choices: ['고마워.', '왜 빌려 줘?', '더 줘.', '빨리 가.'],
      answer: '고마워.',
      explanation: '친구가 빌려 주면 고마워라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-04',
      speaker: '엄마',
      line: '학교에 다녀오렴.',
      choices: ['다녀오겠습니다.', '다녀왔습니다.', '잘 자요.', '배고파요.'],
      answer: '다녀오겠습니다.',
      explanation: '집을 나설 때는 다녀오겠습니다라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-05',
      speaker: '아빠',
      line: '이제 잘 시간이란다.',
      choices: ['안녕히 주무세요.', '잘 가.', '밥 먹자.', '몰라.'],
      answer: '안녕히 주무세요.',
      explanation: '밤에 잘 때는 안녕히 주무세요라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-06',
      speaker: '친구',
      line: '좋은 아침!',
      choices: ['안녕, 좋은 아침!', '잘 자.', '배고파.', '몰라.'],
      answer: '안녕, 좋은 아침!',
      explanation: '친구가 아침 인사를 하면 친구에게 맞는 말로 반갑게 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-07',
      speaker: '친구',
      line: '처음 만났네.',
      choices: ['안녕, 만나서 반가워.', '뭐야.', '싫어.', '몰라.'],
      answer: '안녕, 만나서 반가워.',
      explanation: '처음 만난 친구에게는 안녕, 만나서 반가워라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-08',
      speaker: '선생님',
      line: '문을 닫아 줄래?',
      choices: ['네, 닫아 드릴게요.', '네가 해.', '싫어.', '몰라.'],
      answer: '네, 닫아 드릴게요.',
      explanation: '선생님의 부탁에는 네, 닫아 드릴게요라고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-09',
      speaker: '모르는 사람',
      line: '나와 같이 가면 맛있는 것을 사 줄게.',
      choices: [
        '싫어요. 부모님께 먼저 말할게요.',
        '네, 같이 갈게요.',
        '맛있는 것만 주세요.',
        '어디로 가면 돼요?',
      ],
      answer: '싫어요. 부모님께 먼저 말할게요.',
      explanation: '모르는 사람이 따라오라고 하면 가지 말고, 부모님이나 가까운 어른에게 알려야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-10',
      speaker: '선생님',
      line: '숙제를 못 가져왔니?',
      choices: ['죄송해요. 내일 꼭 가져올게요.', '저는 숙제가 싫어요.', '몰라요.', '다른 친구한테 물어보세요.'],
      answer: '죄송해요. 내일 꼭 가져올게요.',
      explanation: '잘못했을 때는 죄송하다고 말하고 어떻게 할지 알려 드려.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-11',
      speaker: '친구',
      line: '미안, 네 지우개를 잃어버렸어.',
      choices: ['괜찮아. 다음엔 조심하자.', '내 거 내놔.', '너랑 안 놀아.', '몰라.'],
      answer: '괜찮아. 다음엔 조심하자.',
      explanation: '친구가 사과하면 괜찮다고 말해 주는 게 좋아.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-12',
      speaker: '엄마',
      line: '동생이랑 사이좋게 놀았니?',
      choices: ['네, 같이 블록을 쌓았어요.', '아니요, 때렸어요.', '몰라요.', '잘 자요.'],
      answer: '네, 같이 블록을 쌓았어요.',
      explanation: '있었던 일을 사실대로 자세히 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-13',
      speaker: '선생님',
      line: '교실에서는 어떻게 걸어야 할까요?',
      choices: ['천천히 걸어야 해요.', '뛰어다녀요.', '소리 질러요.', '몰라요.'],
      answer: '천천히 걸어야 해요.',
      explanation: '교실에서는 다치지 않게 천천히 걸어야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-14',
      speaker: '할머니',
      line: '용돈 주마.',
      choices: ['감사합니다, 할머니.', '더 주세요.', '적어요.', '몰라요.'],
      answer: '감사합니다, 할머니.',
      explanation: '선물을 받으면 감사합니다라고 인사해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-15',
      speaker: '친구',
      line: '같이 줄 서자.',
      choices: ['응, 여기 뒤에 서자.', '내가 먼저 설래.', '싫어, 저리 가.', '몰라.'],
      answer: '응, 여기 뒤에 서자.',
      explanation: '줄은 차례대로 서고 새치기하지 않아.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-16',
      speaker: '아빠',
      line: '방이 어지럽구나.',
      choices: ['네, 지금 치울게요.', '제 방 아니에요.', '나중에요.', '몰라요.'],
      answer: '네, 지금 치울게요.',
      explanation: '어지러운 방은 바로 치운다고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-17',
      speaker: '선생님',
      line: '수업이 끝났어요. 인사해요.',
      choices: ['감사합니다. 안녕히 계세요.', '잘 자요.', '배고파요.', '몰라요.'],
      answer: '감사합니다. 안녕히 계세요.',
      explanation: '수업이 끝나면 선생님께 감사 인사를 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-18',
      speaker: '친구',
      line: '그 장난감 나도 만져 봐도 돼?',
      choices: ['응, 조심해서 만져 봐.', '안 돼. 저리 가.', '내 거야.', '몰라.'],
      answer: '응, 조심해서 만져 봐.',
      explanation: '친구에게는 부드럽게 허락하고 조심하라고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-19',
      speaker: '이웃 아저씨',
      line: '안녕, 몇 학년이니?',
      choices: ['안녕하세요. 3학년이에요.', '몰라요.', '왜요?', '알려 주기 싫어요.'],
      answer: '안녕하세요. 3학년이에요.',
      explanation: '어른이 물으면 인사하고 공손하게 대답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-20',
      speaker: '엄마',
      line: '저녁 먹기 전에 손을 씻으렴.',
      choices: ['네, 깨끗이 씻을게요.', '손은 안 씻어요.', '밥부터 먹을래요.', '몰라요.'],
      answer: '네, 깨끗이 씻을게요.',
      explanation: '밥 먹기 전에는 손을 깨끗이 씻어야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-21',
      speaker: '친구',
      line: '나 오늘 시험을 못 봤어.',
      choices: ['괜찮아. 다음에 잘 볼 수 있어.', '너는 바보야.', '나는 잘 봤어.', '몰라.'],
      answer: '괜찮아. 다음에 잘 볼 수 있어.',
      explanation: '속상한 친구에게는 위로하는 말을 해 줘.',
    ),
  ];

  static const _grade2Advanced = <KoreanSituationSpeechQuestion>[
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-01',
      speaker: '친구',
      line: '다른 친구가 실수한 일을 모두에게 말해도 될까?',
      choices: [
        '그 친구가 속상할 수 있으니 말하지 않는 게 좋겠어.',
        '재미있으니까 모두에게 말하자.',
        '빨리 크게 말해 줘.',
        '그냥 사진을 찍어 보내자.',
      ],
      answer: '그 친구가 속상할 수 있으니 말하지 않는 게 좋겠어.',
      explanation: '친구의 마음과 사생활을 먼저 생각하고, 허락 없이 다른 사람에게 알리지 않아야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-02',
      speaker: '선생님',
      line: '모둠 활동에서 의견이 서로 다르면 어떻게 하면 좋을까?',
      choices: [
        '서로의 생각을 차례로 듣고, 함께 방법을 찾아봐요.',
        '내 생각이 맞다고 큰 소리로 말해요.',
        '친구의 의견은 듣지 않아요.',
        '아무 말 없이 자리를 떠나요.',
      ],
      answer: '서로의 생각을 차례로 듣고, 함께 방법을 찾아봐요.',
      explanation: '의견이 다를 때는 상대의 말을 듣고 함께 해결 방법을 찾는 태도가 좋아.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-03',
      speaker: '동생',
      line: '내가 만든 블록 작품을 같이 봐 줄래?',
      choices: [
        '응, 무엇을 만들었는지 이야기해 줘.',
        '그건 별로야. 치워.',
        '바빠. 저리 가.',
        '내가 더 잘 만드니까 필요 없어.',
      ],
      answer: '응, 무엇을 만들었는지 이야기해 줘.',
      explanation: '동생의 작품을 존중하고 관심을 보이며 따뜻하게 대답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-04',
      speaker: '모르는 사람',
      line: '휴대폰을 잠깐 빌려주면 선물을 줄게.',
      choices: [
        '싫어요. 부모님이나 선생님께 먼저 말할게요.',
        '네, 여기 있어요.',
        '선물부터 보여 주세요.',
        '비밀번호도 알려 드릴게요.',
      ],
      answer: '싫어요. 부모님이나 선생님께 먼저 말할게요.',
      explanation: '모르는 사람에게 휴대폰이나 개인정보를 건네지 말고 가까운 어른에게 알려야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-05',
      speaker: '선생님',
      line: '숙제를 집에 두고 왔구나.',
      choices: [
        '죄송해요. 내일 꼭 가져올게요.',
        '숙제가 저절로 없어졌어요.',
        '엄마가 안 챙겨 줘서 그래요.',
        '그럼 숙제는 안 할래요.',
      ],
      answer: '죄송해요. 내일 꼭 가져올게요.',
      explanation: '잘못을 솔직하게 말하고 어떻게 할지 약속해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-06',
      speaker: '친구',
      line: '달리기에서 꼴찌를 해서 속상해.',
      choices: [
        '끝까지 열심히 달렸잖아. 다음에 또 해 보자.',
        '꼴찌라니 정말 웃기다.',
        '나는 일등 했는데.',
        '그건 네가 느려서 그래.',
      ],
      answer: '끝까지 열심히 달렸잖아. 다음에 또 해 보자.',
      explanation: '속상한 친구에게는 마음을 알아주고 힘이 나는 말을 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-07',
      speaker: '할머니',
      line: '글씨가 작아서 잘 안 보이네.',
      choices: ['제가 읽어 드릴게요.', '저도 바빠요.', '그것도 안 보여요?', '혼자 읽으세요.'],
      answer: '제가 읽어 드릴게요.',
      explanation: '어른이 어려워하시면 공손하게 도와 드리겠다고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-08',
      speaker: '친구',
      line: '네 지우개를 잃어버렸어. 정말 미안해.',
      choices: [
        '괜찮아. 다음부터 조심해 줘.',
        '당장 똑같은 걸 사 와.',
        '너랑 다시는 안 놀 거야.',
        '모두에게 다 말할 거야.',
      ],
      answer: '괜찮아. 다음부터 조심해 줘.',
      explanation: '친구가 진심으로 사과하면 받아 주고 바라는 점을 부드럽게 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-09',
      speaker: '동생',
      line: '장난감 정리하는 것 좀 도와줄래?',
      choices: [
        '그래, 같이 하면 금방 끝날 거야.',
        '네가 어질렀으니까 혼자 해.',
        '귀찮아. 나는 안 할래.',
        '나중에 엄마가 치우실 거야.',
      ],
      answer: '그래, 같이 하면 금방 끝날 거야.',
      explanation: '도움을 부탁받으면 기꺼이 함께하겠다고 답해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-10',
      speaker: '선생님',
      line: '친구가 발표하다가 말이 막혔어요. 어떻게 하면 좋을까요?',
      choices: [
        '끝까지 기다려 주고 잘했다고 말해 줘요.',
        '따라 하면서 크게 웃어요.',
        '빨리 하라고 재촉해요.',
        '옆 친구와 떠들어요.',
      ],
      answer: '끝까지 기다려 주고 잘했다고 말해 줘요.',
      explanation: '발표하는 친구를 기다려 주고 응원하는 태도가 좋아.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-11',
      speaker: '선생님',
      line: '인터넷에서 모르는 사람이 만나자고 하면 어떻게 할까요?',
      choices: [
        '만나지 않고 부모님께 바로 말해요.',
        '혼자 몰래 만나러 가요.',
        '집 주소를 알려 줘요.',
        '친구들에게 자랑해요.',
      ],
      answer: '만나지 않고 부모님께 바로 말해요.',
      explanation: '모르는 사람과 만나자는 약속은 하지 않고 어른께 알려야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-12',
      speaker: '친구',
      line: '내 비밀인데 너한테만 말해 줄게. 아무한테도 말하지 마.',
      choices: ['알겠어. 약속할게.', '다 말하고 다닐 거야.', '반 친구들한테 알려 줘야지.', '몰라, 듣기 싫어.'],
      answer: '알겠어. 약속할게.',
      explanation: '친구의 비밀은 지켜 주는 것이 좋아.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-13',
      speaker: '엄마',
      line: '길에서 쓰레기를 봤는데 어떻게 하면 좋을까?',
      choices: ['쓰레기통에 버려요.', '그냥 발로 차요.', '다른 곳에 던져요.', '못 본 척해요.'],
      answer: '쓰레기통에 버려요.',
      explanation: '쓰레기는 쓰레기통에 버려서 거리를 깨끗하게 지켜.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-14',
      speaker: '동생',
      line: '나도 같이 하고 싶어.',
      choices: ['순서를 정해서 같이 하자.', '안 돼. 너는 못 해.', '저리 가.', '나중에 말해 줄게.'],
      answer: '순서를 정해서 같이 하자.',
      explanation: '동생과 순서를 정해 함께하면 서로 즐거워.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-15',
      speaker: '선생님',
      line: '친구가 놀림을 받고 있어요. 어떻게 하면 좋을까요?',
      choices: ['놀리지 말라고 말하고 선생님께 알려요.', '같이 웃어요.', '못 본 척해요.', '나도 따라서 놀려요.'],
      answer: '놀리지 말라고 말하고 선생님께 알려요.',
      explanation: '놀림을 보면 말리고 어른께 도움을 구해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-16',
      speaker: '친구',
      line: '시험 때 답을 보여 줘.',
      choices: ['그건 반칙이라서 안 돼.', '알겠어, 보여 줄게.', '돈 주면 보여 줄게.', '선생님 몰래 하자.'],
      answer: '그건 반칙이라서 안 돼.',
      explanation: '정직하지 못한 부탁은 부드럽게 거절해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-17',
      speaker: '엄마',
      line: '길을 건널 때는 어떻게 해야 할까?',
      choices: [
        '초록불에 좌우를 살피고 건너요.',
        '빨간불에도 빨리 건너요.',
        '친구를 보면 달려가요.',
        '휴대폰을 보며 건너요.',
      ],
      answer: '초록불에 좌우를 살피고 건너요.',
      explanation: '길은 초록불에 좌우를 살피고 건너야 안전해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-18',
      speaker: '할머니',
      line: '이 무거운 짐을 옮겨야 하는데...',
      choices: [
        '할머니, 제가 같이 들어 드릴게요.',
        '저는 바빠요.',
        '그냥 놓고 가세요.',
        '저는 힘들어서 못 해요.',
      ],
      answer: '할머니, 제가 같이 들어 드릴게요.',
      explanation: '어려운 어른을 보면 먼저 도와 드리겠다고 말해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-19',
      speaker: '선생님',
      line: '도서관에서는 어떻게 행동해야 할까요?',
      choices: [
        '작은 목소리로 말하고 책을 소중히 다뤄요.',
        '큰 소리로 이야기해요.',
        '책을 던지며 놀아요.',
        '음식을 먹으며 읽어요.',
      ],
      answer: '작은 목소리로 말하고 책을 소중히 다뤄요.',
      explanation: '도서관에서는 조용히 하고 책을 소중히 다뤄야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-20',
      speaker: '친구',
      line: '내가 발표할 때 떨려. 어떡하지?',
      choices: ['천천히 숨을 쉬면 괜찮아질 거야.', '웃기니까 그냥 해.', '그럼 하지 마.', '나는 안 떨려.'],
      answer: '천천히 숨을 쉬면 괜찮아질 거야.',
      explanation: '긴장한 친구에게는 응원하는 말을 해 줘.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-21',
      speaker: '아빠',
      line: '물건이 고장 났는데 누가 그랬니?',
      choices: ['제가 그랬어요. 죄송해요.', '저 아니에요. 동생이 그랬어요.', '몰라요.', '원래 고장 나 있었어요.'],
      answer: '제가 그랬어요. 죄송해요.',
      explanation: '잘못했다면 솔직하게 말하고 사과해야 해.',
    ),
    KoreanSituationSpeechQuestion(
      id: 'SPEECH-G2-A-22',
      speaker: '친구',
      line: '우리 반 새 친구가 혼자 있어.',
      choices: ['같이 놀자고 말해 볼까?', '모른 척하자.', '저 친구랑은 놀지 말자.', '우리끼리만 놀자.'],
      answer: '같이 놀자고 말해 볼까?',
      explanation: '새 친구에게 먼저 다가가 함께 놀자고 말해 봐.',
    ),
  ];
}
