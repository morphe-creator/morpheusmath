/// 호롱 이야기를 「배경 그림이 바뀌는 장면」 단위로 나눈다.
///
/// - 같은 배경이 이어지는 묶음(beat)들은 한 장면이다.
/// - 첫 장면(오프닝)은 무료, 배경이 바뀌는 지점마다 호롱의 구슬로 다음 장면을 연다.
library;

import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';

/// 이야기 1화의 저장용 이름. 기억보관소 에피소드 ID와 같다.
const horongStoryEpisode1StoryId = 'horong_ep1';

/// 이야기 2화의 저장용 이름. 기억보관소 에피소드 ID와 같다.
const horongStoryEpisode2StoryId = 'horong_ep2';

/// 배경 그림 하나로 이어지는 장면.
class HorongStorySceneSegment {
  const HorongStorySceneSegment({
    required this.index,
    required this.sceneId,
    required this.startBeat,
    required this.endBeat,
  });

  /// 0부터. 0번(오프닝)은 무료.
  final int index;

  /// 배경 그림 ID.
  final String sceneId;

  /// 이 장면의 첫 묶음 번호(포함).
  final int startBeat;

  /// 이 장면이 끝나는 묶음 번호(제외).
  final int endBeat;

  int get beatCount => endBeat - startBeat;

  bool get isFree => index == 0;

  bool containsBeat(int beat) => beat >= startBeat && beat < endBeat;
}

/// 배경 ID 목록을 장면으로 나눈다. 연속으로 같은 배경이면 한 장면,
/// 배경이 바뀔 때마다 새 장면이다(같은 배경이 나중에 다시 나오면 그것도 새 장면).
List<HorongStorySceneSegment> horongStorySegmentsFromSceneIds(
  List<String> sceneIds,
) {
  final out = <HorongStorySceneSegment>[];
  var start = 0;
  for (var i = 1; i <= sceneIds.length; i++) {
    if (i == sceneIds.length || sceneIds[i] != sceneIds[start]) {
      out.add(
        HorongStorySceneSegment(
          index: out.length,
          sceneId: sceneIds[start],
          startBeat: start,
          endBeat: i,
        ),
      );
      start = i;
    }
  }
  return out;
}

List<HorongStorySceneSegment> horongStorySceneSegments(
  List<HorongStoryBeat> beats,
) {
  return horongStorySegmentsFromSceneIds([
    for (final beat in beats) beat.segmentKey,
  ]);
}

/// [beat]가 속한 장면 번호. 범위를 벗어나면 가까운 끝 장면.
int horongStorySegmentIndexOfBeat(
  List<HorongStorySceneSegment> segments,
  int beat,
) {
  if (segments.isEmpty) return 0;
  for (final segment in segments) {
    if (segment.containsBeat(beat)) return segment.index;
  }
  return beat < 0 ? 0 : segments.last.index;
}

/// 저장할 장면 해금 ID. 예: `horong_ep1::3`.
String horongStorySceneUnlockId(String storyId, int segmentIndex) =>
    '$storyId::$segmentIndex';

/// 지금 열 수 있는 마지막 묶음 번호. 앞에서부터 처음 잠긴 장면 직전까지.
int horongStoryLastReachableBeat(
  List<HorongStorySceneSegment> segments,
  bool Function(int segmentIndex) isOpen,
) {
  if (segments.isEmpty) return 0;
  for (final segment in segments) {
    if (!segment.isFree && !isOpen(segment.index)) {
      return segment.startBeat - 1;
    }
  }
  return segments.last.endBeat - 1;
}
