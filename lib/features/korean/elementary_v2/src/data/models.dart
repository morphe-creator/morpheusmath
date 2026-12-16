/// 초1~2 국어 「숲속 소풍과 흉내 내는 말」 공용 모델·콜백 규약.
library;

/// 그림책 장면 그림 종류.
enum ArtScene {
  meadow, rain, picnic, squirrelEat, squirrelSad, squirrelComforted,
  rainbowBunny, rainbowDance, bearLost, bearGuided,
  signFork, chestnuts, flowerField, morningGate, forestElder, thanksGift,
  // 나머지 단원용 새 장면
  schoolGate, classroom, letterBlocks, wordTable, pond, moonNight, birthday,
  mailbox, stage, playground, snowDay, seedGarden, bookCorner, towerFall,
}

/// 장면 그림의 변형 — 엉뚱 오답을 골랐을 때 장면이 웃기게 바뀐다.
enum ArtVariant { normal, happy, crawl, stroll, snackRain, toyCar, spiky, melty, confused }

/// 캐릭터 표정.
enum Mood { happy, smile, sad, wow, shock, confused, curious, cheer }

/// 효과음 트리거 종류 (앱의 SFX 서비스에 연결).
enum ElemKoSfx { pageTurn, tap, correct, funnyWrong, blockSnap, sentenceDone, stickerGet, orbGet, shardGet }

/// 읽어주기(TTS) 연결점. 기본은 소리 없는 [ElemKoSilentSpeaker].
abstract class ElemKoSpeaker {
  /// 다 읽을 때까지 끝나지 않는 Future.
  Future<void> speak(String text);
  Future<void> stop();
}

class ElemKoSilentSpeaker implements ElemKoSpeaker {
  const ElemKoSilentSpeaker();
  @override
  Future<void> speak(String text) async {}
  @override
  Future<void> stop() async {}
}

typedef ElemKoSfxCallback = void Function(ElemKoSfx sfx, String detail);
typedef ElemKoTtsStateCallback = void Function(String text, bool playing);

/// 보상 바 한 칸.
class RewardItem {
  const RewardItem({required this.kind, required this.name, required this.qty, required this.reason});
  final RewardKind kind;
  final String name;
  final int qty;
  final String reason;
}

enum RewardKind { orb, shard }

/// 챕터 결과 (첫 도전 정답 수 기준).
class ChapterResult {
  const ChapterResult({required this.step1, required this.step2, required this.step3});
  final int step1;
  final int step2;
  final int step3;
  static const int step1Total = 3;
  static const int step2Total = 3;
  static const int step3Total = 3;
  int get correct => step1 + step2 + step3;
  int get total => step1Total + step2Total + step3Total;
  double get ratio => correct / total;
}

/// 별빛 파편 드롭 개수 결정기. 실제 앱에서는 `StarlightShardController.claimDropForScore`
/// (contentGrade 전달, dedupe) 로 교체한다. 시범에서는 첫 도전 정답률로 정해 둔다.
typedef ShardDropResolver = int Function(ChapterResult result);

int defaultShardDrop(ChapterResult r) {
  if (r.ratio >= 0.9) return 2;
  if (r.ratio >= 0.5) return 1;
  return 0;
}

/// 챕터 보상 목록. [reviewOnly]면(내 학년보다 아래 콘텐츠) 보상 없이 복습 안내만.
List<RewardItem> buildRewards(ChapterResult r, {bool reviewOnly = false, ShardDropResolver shardDrop = defaultShardDrop, String orbReason = '숲속 소풍 챕터를 끝까지 마쳤어요'}) {
  if (reviewOnly) return const [];
  final shards = shardDrop(r);
  return [
    RewardItem(kind: RewardKind.orb, name: '호롱의 구슬', qty: 2, reason: orbReason),
    if (shards > 0)
      RewardItem(kind: RewardKind.shard, name: '별빛 파편', qty: shards, reason: '첫 도전으로 ${r.correct}/${r.total}개 맞혔어요'),
  ];
}
