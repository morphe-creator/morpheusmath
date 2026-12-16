/// 「숲속 소풍과 흉내 내는 말」 콘텐츠 (100% 자체 창작 · 저작권 이슈 없음).
library;

import 'models.dart';

const String kChapterId = '초1-kor-forest-picnic';
const String kChapterTitle = '숲속 소풍과 흉내 내는 말';

// ───────────────────────── Step 1 · 그림책 모험 ─────────────────────────

class StoryChoice {
  const StoryChoice({
    required this.word,
    required this.correct,
    required this.variant,
    required this.reactionNarration,
    required this.horongSays,
    required this.sfxDetail,
  });
  final String word;
  final bool correct;
  final ArtVariant variant;

  /// 장면 말풍선·해설(웃긴 반응 / 정답 칭찬)
  final String reactionNarration;
  final String horongSays;
  final String sfxDetail;
}

class StoryScene {
  const StoryScene({
    required this.title,
    required this.art,
    required this.narration,
    required this.promptBefore,
    required this.promptAfter,
    required this.question,
    required this.choices,
    required this.fullSentence,
  });
  final String title;
  final ArtScene art;
  final String narration;

  /// 빈칸 문장: [promptBefore] + 빈칸 + [promptAfter]
  final String promptBefore;
  final String promptAfter;
  final String question;
  final List<StoryChoice> choices;
  final String fullSentence;

  StoryChoice get answer => choices.firstWhere((c) => c.correct);
  String get readAloud => '$narration $question';
}

const List<StoryScene> kStoryScenes = [
  StoryScene(
    title: '첫 번째 장면 · 풀밭',
    art: ArtScene.meadow,
    narration: '아기 토끼가 숲속 풀밭을 달려가요. 귀를 쫑긋쫑긋!',
    question: '토끼는 어떻게 뛰어갈까요?',
    promptBefore: '아기 토끼가 ',
    promptAfter: ' 뛰어가요.',
    fullSentence: '아기 토끼가 깡충깡충 뛰어가요!',
    choices: [
      StoryChoice(
        word: '엉금엉금',
        correct: false,
        variant: ArtVariant.crawl,
        reactionNarration: '어? 토끼가 거북이처럼 엉금엉금 기어가네!',
        horongSays: '히히, 진짜 느리다! 토끼는 어떻게 뛸까? 다시 골라 볼까?',
        sfxDetail: 'funny_turtle_crawl',
      ),
      StoryChoice(
        word: '깡충깡충',
        correct: true,
        variant: ArtVariant.happy,
        reactionNarration: '토끼가 깡충깡충 신나게 뛰어가요!',
        horongSays: '맞아! 폴짝 뛰는 모습을 \'깡충깡충\'이라고 해.',
        sfxDetail: 'bunny_hop',
      ),
      StoryChoice(
        word: '어슬렁어슬렁',
        correct: false,
        variant: ArtVariant.stroll,
        reactionNarration: '어머, 토끼가 사자처럼 어슬렁어슬렁 걸어가요!',
        horongSays: '하하, 토끼가 사자인 척하네! 폴짝 뛰는 소리는 뭘까?',
        sfxDetail: 'funny_lion_stroll',
      ),
    ],
  ),
  StoryScene(
    title: '두 번째 장면 · 소나기',
    art: ArtScene.rain,
    narration: '와르르! 갑자기 소나기가 내려요. 토끼와 다람쥐가 커다란 우산을 폈어요.',
    question: '빗소리를 흉내 내는 말은 무엇일까요?',
    promptBefore: '비가 ',
    promptAfter: ' 내려요.',
    fullSentence: '비가 주룩주룩 내려요!',
    choices: [
      StoryChoice(
        word: '바삭바삭',
        correct: false,
        variant: ArtVariant.snackRain,
        reactionNarration: '어라? 하늘에서 과자가 바삭바삭 쏟아져요!',
        horongSays: '와, 과자 비다! 냠냠… 아니, 아니! 비가 내리는 소리는 뭘까?',
        sfxDetail: 'funny_snack_rain',
      ),
      StoryChoice(
        word: '주룩주룩',
        correct: true,
        variant: ArtVariant.happy,
        reactionNarration: '주룩주룩! 빗방울이 우산 위에서 춤을 춰요.',
        horongSays: '딩동댕! 비가 세차게 내리는 소리가 \'주룩주룩\'이야.',
        sfxDetail: 'rain_loop',
      ),
      StoryChoice(
        word: '부릉부릉',
        correct: false,
        variant: ArtVariant.toyCar,
        reactionNarration: '부릉부릉! 빗속으로 장난감 자동차가 지나가요!',
        horongSays: '비가 자동차 소리를 낼까? 다시 귀를 쫑긋 기울여 볼까?',
        sfxDetail: 'funny_toy_car',
      ),
    ],
  ),
  StoryScene(
    title: '세 번째 장면 · 도시락',
    art: ArtScene.picnic,
    narration: '비가 그치고 소풍 시간! 다람쥐가 도시락 뚜껑을 열어요. 짠!',
    question: '어떤 주먹밥이 들어 있을까요?',
    promptBefore: '도시락 속에 ',
    promptAfter: '이 있어요.',
    fullSentence: '도시락 속에 동글동글 주먹밥이 있어요!',
    choices: [
      StoryChoice(
        word: '뾰족뾰족 주먹밥',
        correct: false,
        variant: ArtVariant.spiky,
        reactionNarration: '앗, 주먹밥이 고슴도치처럼 뾰족뾰족! 따끔!',
        horongSays: '콕콕 찔리겠다! 먹기 좋은 모양은 뭘까? 다시 골라 볼까?',
        sfxDetail: 'funny_spiky',
      ),
      StoryChoice(
        word: '흐물흐물 주먹밥',
        correct: false,
        variant: ArtVariant.melty,
        reactionNarration: '주먹밥이 흐물흐물 녹아내려요! 토끼 눈이 휘둥그레!',
        horongSays: '으앗, 젤리 같아! 포동포동 단단한 모양은 뭘까?',
        sfxDetail: 'funny_melty',
      ),
      StoryChoice(
        word: '동글동글 주먹밥',
        correct: true,
        variant: ArtVariant.happy,
        reactionNarration: '동글동글 주먹밥이 도시락에 쏙쏙 들어 있어요!',
        horongSays: '정답! 둥근 모양을 꾸며 주는 말이 \'동글동글\'이야.',
        sfxDetail: 'lunchbox_open',
      ),
    ],
  ),
];

// ───────────────────────── Step 2 · 말덩어리 문장 블록 ─────────────────────────

enum BlockKind { who, where, how, did }

extension BlockKindInfo on BlockKind {
  String get label => switch (this) {
        BlockKind.who => '누가',
        BlockKind.where => '어디서',
        BlockKind.how => '어떻게',
        BlockKind.did => '무엇을 했어요',
      };
}

class SentenceItem {
  const SentenceItem({
    required this.art,
    required this.pictureHint,
    required this.answer,
    required this.pool,
    required this.oddNotes,
  });
  final ArtScene art;
  final String pictureHint;

  /// 정답: who, where, how, did 순서
  final List<String> answer;

  /// 종류별 후보 블록 (각 3개)
  final Map<BlockKind, List<String>> pool;

  /// 어색한 블록 → 재미있는 힌트
  final Map<String, String> oddNotes;

  String get sentence => '${answer.join(' ')}.';
}

const List<SentenceItem> kSentenceItems = [
  SentenceItem(
    art: ArtScene.meadow,
    pictureHint: '그림을 보고 이야기에 맞는 문장을 만들어요.',
    answer: ['아기 토끼가', '풀밭에서', '깡충깡충', '뛰어갔어요'],
    pool: {
      BlockKind.who: ['다람쥐가', '아기 토끼가', '아기 곰이'],
      BlockKind.where: ['연못에서', '풀밭에서', '나무 위에서'],
      BlockKind.how: ['깡충깡충', '주룩주룩', '엉금엉금'],
      BlockKind.did: ['낮잠을 잤어요', '뛰어갔어요', '도시락을 먹었어요'],
    },
    oddNotes: {
      '다람쥐가': '그림 속 주인공은 귀가 길쭉한 친구예요.',
      '아기 곰이': '그림 속 주인공은 귀가 길쭉한 친구예요.',
      '연못에서': '그림에는 연못이 없어요. 초록 풀밭이 보여요.',
      '나무 위에서': '토끼가 나무 위로 올라갔을까요?',
      '주룩주룩': '주룩주룩은 비가 내리는 소리예요!',
      '엉금엉금': '토끼가 거북이처럼 기어갈까요?',
      '낮잠을 잤어요': '그림 속 토끼는 쌩쌩 달리고 있어요!',
      '도시락을 먹었어요': '그림 속 토끼는 달리는 중이에요!',
    },
  ),
  SentenceItem(
    art: ArtScene.squirrelEat,
    pictureHint: '나무 아래에서 무슨 일이 벌어지고 있을까요?',
    answer: ['다람쥐가', '나무 아래에서', '냠냠', '도시락을 먹었어요'],
    pool: {
      BlockKind.who: ['다람쥐가', '아기 곰이', '호롱이가'],
      BlockKind.where: ['연못에서', '나무 아래에서', '구름 위에서'],
      BlockKind.how: ['냠냠', '깡충깡충', '주룩주룩'],
      BlockKind.did: ['낮잠을 잤어요', '도시락을 먹었어요', '우산을 폈어요'],
    },
    oddNotes: {
      '아기 곰이': '그림 속 친구는 꼬리가 복슬복슬해요.',
      '호롱이가': '그림 속 친구는 꼬리가 복슬복슬해요.',
      '연못에서': '그림에는 연못이 없어요. 큰 나무가 보여요.',
      '구름 위에서': '구름 위로 올라가면 도시락이 날아가겠어요!',
      '깡충깡충': '앉아서 먹는데 깡충깡충 뛸 수 있을까요?',
      '주룩주룩': '주룩주룩은 비 내리는 소리예요.',
      '낮잠을 잤어요': '다람쥐 손에 맛있는 주먹밥이 있어요!',
      '우산을 폈어요': '그림 속 하늘은 맑아요.',
    },
  ),
  SentenceItem(
    art: ArtScene.rainbowDance,
    pictureHint: '무지개 아래에서 호롱이가 신나요!',
    answer: ['호롱이가', '무지개 아래에서', '빙글빙글', '춤을 췄어요'],
    pool: {
      BlockKind.who: ['호롱이가', '다람쥐가', '아기 곰이'],
      BlockKind.where: ['무지개 아래에서', '연못 속에서', '도시락 안에서'],
      BlockKind.how: ['빙글빙글', '냠냠', '엉금엉금'],
      BlockKind.did: ['춤을 췄어요', '낮잠을 잤어요', '도시락을 먹었어요'],
    },
    oddNotes: {
      '다람쥐가': '그림 속 주인공은 안경 쓴 하얀 부엉이예요.',
      '아기 곰이': '그림 속 주인공은 안경 쓴 하얀 부엉이예요.',
      '연못 속에서': '연못에 풍덩 빠지면 깃털이 다 젖어요!',
      '도시락 안에서': '도시락 안에 들어가기엔 호롱이가 너무 커요!',
      '냠냠': '냠냠은 맛있게 먹는 소리예요.',
      '엉금엉금': '부엉이가 거북이처럼 기어갈까요?',
      '낮잠을 잤어요': '그림 속 호롱이는 눈을 반짝 뜨고 있어요!',
      '도시락을 먹었어요': '그림 속 호롱이는 빙글빙글 돌고 있어요!',
    },
  ),
];

// ───────────────────────── Step 3 · 표정·말풍선 탐정 ─────────────────────────

class DetectiveItem {
  const DetectiveItem({
    required this.art,
    required this.clue,
    required this.mood,
    required this.lines,
    required this.correctLine,
    required this.correctPunct,
    required this.lineOops,
    required this.punctOops,
    required this.punctWhy,
    required this.bubbleLeft,
    this.solvedArt,
    this.solvedMood,
    this.solvedSays,
  });
  final ArtScene art;
  final String clue;
  final Mood mood;
  final List<String> lines;
  final int correctLine;
  final String correctPunct;

  /// 어울리지 않는 대사를 골랐을 때 재미있는 반응 (line 인덱스 → 문장)
  final Map<int, String> lineOops;

  /// 어울리지 않는 문장부호를 골랐을 때 (부호 → 문장)
  final Map<String, String> punctOops;

  /// 정답 칭찬 / 문장부호 쓰임 설명
  final String punctWhy;
  final bool bubbleLeft;

  /// 정답을 맞히면 바뀌는 마무리 그림·표정·한 줄 설명.
  final ArtScene? solvedArt;
  final Mood? solvedMood;
  final String? solvedSays;

  String get answerText => '${lines[correctLine]}$correctPunct';
}

const List<String> kPunctMarks = ['!', '?', '.'];

const List<DetectiveItem> kDetectiveItems = [
  DetectiveItem(
    art: ArtScene.squirrelSad,
    clue: '도시락을 떨어뜨린 다람쥐의 표정을 보세요. 마음이 어떨까요?',
    mood: Mood.sad,
    lines: ['아이고, 도시락이 떨어졌어', '야호, 소풍 간다', '냠냠, 정말 맛있다'],
    correctLine: 0,
    correctPunct: '.',
    lineOops: {
      1: '어? 다람쥐가 \'야호, 소풍 간다\'라고 했어요. 도시락이 떨어졌는데 신이 날까요?',
      2: '어? 도시락이 땅에 떨어졌는데 \'냠냠\' 맛있다고요? 먹을 도시락이 없어요!',
    },
    punctOops: {
      '!': '와, 다람쥐가 속상한데도 큰 소리로 외쳤어요! 속상할 땐 조용히 말할 것 같아요.',
      '?': '도시락이 떨어졌어? 다람쥐도 모르고 있었나 봐요! 하지만 다람쥐는 이미 알고 있어요.',
    },
    punctWhy: '마침표(.)는 차분하게 말을 끝낼 때 써요. 속상한 마음을 조용히 말해요.',
    bubbleLeft: true,
    solvedArt: ArtScene.squirrelComforted,
    solvedMood: Mood.smile,
    solvedSays: '친구가 다람쥐를 토닥여 주었어요. 다람쥐가 살짝 미소를 지어요.',
  ),
  DetectiveItem(
    art: ArtScene.rainbowBunny,
    clue: '무지개를 본 토끼의 표정을 보세요. 마음이 어떨까요?',
    mood: Mood.wow,
    lines: ['아함, 졸려요', '우아, 무지개다', '쿨쿨, 잘 자요'],
    correctLine: 1,
    correctPunct: '!',
    lineOops: {
      0: '어? 눈이 동그란 토끼가 \'아함, 졸려요\'라고 했어요. 하나도 안 졸려 보이는데요?',
      2: '어? 토끼가 \'쿨쿨, 잘 자요\'라고 했어요. 무지개가 떴는데 잠이 올까요?',
    },
    punctOops: {
      '?': '무지개다? 토끼가 무지개인지 아닌지 헷갈려해요. 정말 눈앞에 있는데!',
      '.': '토끼가 무지개를 보고도 시큰둥하게 말해요. 깜짝 놀란 표정과 안 어울려요!',
    },
    punctWhy: '느낌표(!)는 놀라거나 기쁜 마음을 힘주어 말할 때 써요.',
    bubbleLeft: false,
    solvedMood: Mood.cheer,
    solvedSays: '토끼가 무지개를 보며 활짝 웃어요!',
  ),
  DetectiveItem(
    art: ArtScene.bearLost,
    clue: '길을 잃은 아기 곰에게 호롱이가 말을 걸어요. 호롱이는 무엇을 하는 걸까요?',
    mood: Mood.curious,
    lines: ['도시락이 정말 맛있어', '아기 곰아, 어디로 가고 싶니', '무지개가 떴어요'],
    correctLine: 1,
    correctPunct: '?',
    lineOops: {
      0: '어? 호롱이가 \'도시락이 정말 맛있어\'라고 했어요. 길을 잃은 곰은 도시락 이야기를 듣고 싶지 않아요!',
      2: '어? 호롱이가 \'무지개가 떴어요\'라고 했어요. 곰은 길을 찾고 싶은데 말이에요!',
    },
    punctOops: {
      '!': '아기 곰아, 어디로 가고 싶니! 호롱이가 화가 난 것처럼 들려요. 곰이 깜짝 놀라요!',
      '.': '호롱이가 대답을 기다리지 않고 말해요. 곰은 뭐라고 해야 할지 몰라요!',
    },
    punctWhy: '물음표(?)는 궁금해서 물어볼 때 써요. 대답을 기다리는 말이에요.',
    bubbleLeft: true,
    solvedArt: ArtScene.bearGuided,
    solvedMood: Mood.smile,
    solvedSays: '호롱이가 길을 물어 주니, 아기 곰이 안심하고 미소 지어요.',
  ),
];

// ───────────────────────── Step 4 · 동화 도감 ─────────────────────────

const String kCardName = '숲속 소풍';
const String kCardCaption = '깡충깡충 · 주룩주룩 · 동글동글';
const List<String> kLearnedWords = ['깡충깡충', '주룩주룩', '동글동글', '냠냠', '빙글빙글'];

const String kOrbGuideTitle = '호롱의 구슬과 별빛 파편은 어디에 쓰나요?';
const List<String> kOrbGuideLines = [
  '호롱의 구슬: 4층 블록게임에 들어가서 한 판 놀 때 써요.',
  '별빛 파편: 블록게임에서 능력치를 키울 때 써요.',
  '더 열심히 공부할수록 블록게임을 더 신나게 즐길 수 있어요!',
];
const String kReviewOnlyText = '복습으로 풀어 봤어요. 보상은 내 학년 이상 콘텐츠에서 받을 수 있어요.';
