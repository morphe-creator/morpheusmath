/// 초1~2 국어 시범 챕터 묶음. 한 챕터는 그림책·말덩어리·탐정·도감 네 틀을 가진다.
library;

import 'content.dart';
import 'models.dart';

/// 한 단원(짧은 놀이 챕터)의 콘텐츠.
class ElemKoChapter {
  const ElemKoChapter({
    required this.id,
    required this.title,
    required this.unitCode,
    required this.unitLabel,
    required this.playHint,
    required this.stories,
    required this.sentences,
    required this.detectives,
    required this.cardName,
    required this.cardCaption,
    required this.learnedWords,
    this.orbReason,
    this.rewardSays,
    this.coverArt,
  });

  final String id;
  final String title;

  /// 단원 지도 번호와 동기화. 예: `1-2-03`.
  final String unitCode;

  /// 예: `1학년 2학기 3단원`.
  final String unitLabel;

  /// 단원 지도에 적는 한 줄 목표.
  final String playHint;

  final List<StoryScene> stories;
  final List<SentenceItem> sentences;
  final List<DetectiveItem> detectives;
  final String cardName;
  final String cardCaption;
  final List<String> learnedWords;
  final String? orbReason;
  final String? rewardSays;

  /// 챕터 고르기 카드 그림. 없으면 첫 장면 그림.
  final ArtScene? coverArt;

  ArtScene get cover => coverArt ?? stories.first.art;

  String get orbReasonOrDefault => orbReason ?? '$cardName 챕터를 끝까지 마쳤어요';
  String get rewardSaysOrDefault => rewardSays ?? '오늘 배운 말을 잘 모았어요! 정말 멋져!';
}

/// 시범 1챕터: 1학년 2학기 3단원 「숲속 소풍과 흉내 내는 말」.
const kForestPicnicChapter = ElemKoChapter(
  id: kChapterId,
  title: kChapterTitle,
  unitCode: '1-2-03',
  unitLabel: '1학년 2학기 3단원',
  playHint: '흉내 내는 말, 짧은 문장, 문장부호',
  stories: kStoryScenes,
  sentences: kSentenceItems,
  detectives: kDetectiveItems,
  cardName: kCardName,
  cardCaption: kCardCaption,
  learnedWords: kLearnedWords,
  orbReason: '숲속 소풍 챕터를 끝까지 마쳤어요',
  rewardSays: '깡충깡충, 주룩주룩, 동글동글… 흉내 내는 말과 꾸며 주는 말을 잘 찾았어! 정말 멋져!',
);
