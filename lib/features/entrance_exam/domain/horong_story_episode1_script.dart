import 'package:flutter/material.dart';

import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1.dart';

/// 위젯 테스트에서 타자 효과를 바로 끝낸다.
bool horongStoryInstantTyping = false;

/// 어절 단위로만 줄을 바꾸도록, 공백이 아닌 글자 사이에 word joiner를 넣는다.
String horongStoryKeepWords(String text) {
  if (text.isEmpty) return text;
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    buffer.write(ch);
    if (i + 1 >= text.length) continue;
    final next = text[i + 1];
    if (!_isHorongBreakSpace(ch) && !_isHorongBreakSpace(next)) {
      buffer.write('\u2060');
    }
  }
  return buffer.toString();
}

bool _isHorongBreakSpace(String ch) {
  return ch == ' ' || ch == '\n' || ch == '\t';
}

/// 1화 문단의 역할. 화면에서 대사·속말·의성어를 나누어 보여 준다.
enum HorongStoryLineKind { body, dialogue, thought, sound, aside }

class HorongStoryLine {
  const HorongStoryLine({required this.kind, required this.text});

  final HorongStoryLineKind kind;
  final String text;
}

class HorongStorySceneArt {
  const HorongStorySceneArt({
    required this.id,
    required this.labelKo,
    required this.fallbackColor,
    this.assetPath,
  });

  final String id;
  final String labelKo;

  /// 아직 삽화가 없을 때 쓰는 분위기 색.
  final Color fallbackColor;

  /// 준비된 삽화만 경로가 있다.
  final String? assetPath;

  bool get hasAsset => assetPath != null;
}

class HorongStoryBeat {
  const HorongStoryBeat({
    required this.sceneId,
    required this.lines,
    this.chapterHeading,
    this.gateId,
  });

  final String sceneId;

  /// 구슬 해금 묶음 ID. 없으면 삽화(sceneId)가 바뀔 때마다 새 장면이다.
  /// 2화처럼 삽화가 많은 이야기는 여러 삽화를 한 묶음으로 묶어 구슬 수를 줄인다.
  final String? gateId;

  String get segmentKey => gateId ?? sceneId;
  final String? chapterHeading;
  final List<HorongStoryLine> lines;

  bool get isEmpty =>
      (chapterHeading == null || chapterHeading!.trim().isEmpty) &&
      lines.every((line) => line.text.trim().isEmpty) &&
      lines.isEmpty;

  int get typableLength {
    var n = chapterHeading?.length ?? 0;
    for (final line in lines) {
      n += line.text.length;
    }
    return n;
  }
}

class HorongStoryBeatSpec {
  const HorongStoryBeatSpec({
    required this.chapterIndex,
    required this.start,
    required this.end,
    required this.sceneId,
    this.showChapterHeading = false,
    this.gateId,
  });

  final int chapterIndex;
  final int start;
  final int end;
  final String sceneId;
  final bool showChapterHeading;
  final String? gateId;
}

/// 원고의 장면 나눔 표시(예: `·  ·  ·`).
bool _isHorongSceneBreak(String trimmed) =>
    trimmed.contains('·') && trimmed.replaceAll(RegExp(r'[·\s]'), '').isEmpty;

HorongStoryLineKind horongStoryLineKind(String text) {
  final trimmed = text.trim();
  if (trimmed == '쾅!' || trimmed == '탕.' || _isHorongSceneBreak(trimmed)) {
    return HorongStoryLineKind.sound;
  }
  if (trimmed.startsWith('“')) {
    return HorongStoryLineKind.dialogue;
  }
  if (trimmed.startsWith('‘')) {
    return HorongStoryLineKind.thought;
  }
  if (trimmed.startsWith('(') && trimmed.endsWith(')')) {
    return HorongStoryLineKind.aside;
  }
  return HorongStoryLineKind.body;
}

const horongStoryEpisode1Scenes = <HorongStorySceneArt>[
  HorongStorySceneArt(
    id: 'scene01_intro',
    labelKo: '서재 창가의 호롱',
    fallbackColor: Color(0xFFC49A5A),
    assetPath: 'assets/image/story/episode1/scene01_intro.webp',
  ),
  HorongStorySceneArt(
    id: 'scene02_choryang_house',
    labelKo: '초량 언덕 집',
    fallbackColor: Color(0xFF5E7384),
    assetPath: 'assets/image/story/episode1/scene02_choryang_house.webp',
  ),
  HorongStorySceneArt(
    id: 'scene03_ledger',
    labelKo: '장부와 곡식',
    fallbackColor: Color(0xFF8A6A3A),
    assetPath: 'assets/image/story/episode1/scene03_ledger.webp',
  ),
  HorongStorySceneArt(
    id: 'scene04_suited_guest',
    labelKo: '양복 손님',
    fallbackColor: Color(0xFF4A3F4A),
    assetPath: 'assets/image/story/episode1/scene04_suited_guest.webp',
  ),
  HorongStorySceneArt(
    id: 'scene05_raid_night',
    labelKo: '습격의 밤',
    fallbackColor: Color(0xFF1C1410),
    assetPath: 'assets/image/story/episode1/scene05_raid_night.webp',
  ),
  HorongStorySceneArt(
    id: 'scene06_alley_car',
    labelKo: '골목 끝 자동차',
    fallbackColor: Color(0xFF2A2420),
    assetPath: 'assets/image/story/episode1/scene06_alley_car.webp',
  ),
  HorongStorySceneArt(
    id: 'scene07_songak_village',
    labelKo: '송악산 초가 마을',
    fallbackColor: Color(0xFF6E7A4E),
    assetPath: 'assets/image/story/episode1/scene07_songak_village.webp',
  ),
  HorongStorySceneArt(
    id: 'scene08_fireplace',
    labelKo: '아궁이',
    fallbackColor: Color(0xFF7A3E24),
    assetPath: 'assets/image/story/episode1/scene08_fireplace.webp',
  ),
  HorongStorySceneArt(
    id: 'scene09_lamp',
    labelKo: '호롱불',
    fallbackColor: Color(0xFFB8863A),
    assetPath: 'assets/image/story/episode1/scene09_lamp.webp',
  ),
];

HorongStorySceneArt horongStorySceneArtById(String id) {
  for (final scene in horongStoryEpisode1Scenes) {
    if (scene.id == id) return scene;
  }
  return horongStoryEpisode1Scenes.first;
}

const horongStoryEpisode1BeatSpecs = <HorongStoryBeatSpec>[
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 0,
    end: 0,
    sceneId: 'scene01_intro',
    showChapterHeading: true,
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 0,
    end: 2,
    sceneId: 'scene01_intro',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 2,
    end: 3,
    sceneId: 'scene01_intro',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 3,
    end: 5,
    sceneId: 'scene01_intro',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 5,
    end: 8,
    sceneId: 'scene01_intro',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 8,
    end: 9,
    sceneId: 'scene02_choryang_house',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 9,
    end: 11,
    sceneId: 'scene02_choryang_house',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 11,
    end: 13,
    sceneId: 'scene02_choryang_house',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 13,
    end: 16,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 16,
    end: 19,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 19,
    end: 21,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 21,
    end: 24,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 24,
    end: 25,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 25,
    end: 28,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 28,
    end: 31,
    sceneId: 'scene03_ledger',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 31,
    end: 33,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 33,
    end: 36,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 36,
    end: 39,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 39,
    end: 40,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 40,
    end: 43,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 43,
    end: 45,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 45,
    end: 47,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 47,
    end: 50,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 50,
    end: 53,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 53,
    end: 54,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 54,
    end: 55,
    sceneId: 'scene04_suited_guest',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 55,
    end: 57,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 57,
    end: 60,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 60,
    end: 63,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 63,
    end: 66,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 66,
    end: 69,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 69,
    end: 72,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 72,
    end: 75,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 75,
    end: 78,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 78,
    end: 81,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 81,
    end: 84,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 84,
    end: 86,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 86,
    end: 88,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 88,
    end: 90,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 90,
    end: 93,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 93,
    end: 94,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 94,
    end: 96,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 96,
    end: 99,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 99,
    end: 102,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 102,
    end: 104,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 104,
    end: 106,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 106,
    end: 108,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 108,
    end: 111,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 111,
    end: 113,
    sceneId: 'scene05_raid_night',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 113,
    end: 116,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 116,
    end: 119,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 119,
    end: 121,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 121,
    end: 124,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 124,
    end: 126,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 126,
    end: 128,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 0,
    start: 128,
    end: 131,
    sceneId: 'scene06_alley_car',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 0,
    end: 0,
    sceneId: 'scene07_songak_village',
    showChapterHeading: true,
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 0,
    end: 3,
    sceneId: 'scene07_songak_village',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 3,
    end: 5,
    sceneId: 'scene07_songak_village',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 5,
    end: 8,
    sceneId: 'scene07_songak_village',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 8,
    end: 11,
    sceneId: 'scene07_songak_village',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 11,
    end: 13,
    sceneId: 'scene07_songak_village',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 13,
    end: 15,
    sceneId: 'scene07_songak_village',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 15,
    end: 17,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 17,
    end: 19,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 19,
    end: 22,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 22,
    end: 25,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 25,
    end: 28,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 28,
    end: 31,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 31,
    end: 34,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 34,
    end: 36,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 36,
    end: 38,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 38,
    end: 41,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 41,
    end: 43,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 43,
    end: 46,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 46,
    end: 47,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 47,
    end: 50,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 50,
    end: 53,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 53,
    end: 56,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 56,
    end: 57,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 57,
    end: 60,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 60,
    end: 61,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 61,
    end: 64,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 64,
    end: 66,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 66,
    end: 69,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 69,
    end: 72,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 72,
    end: 73,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 73,
    end: 76,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 76,
    end: 79,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 79,
    end: 80,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 80,
    end: 83,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 83,
    end: 84,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 84,
    end: 87,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 87,
    end: 88,
    sceneId: 'scene08_fireplace',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 88,
    end: 91,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 91,
    end: 93,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 93,
    end: 96,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 96,
    end: 97,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 97,
    end: 100,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 100,
    end: 101,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 101,
    end: 104,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 104,
    end: 107,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 107,
    end: 110,
    sceneId: 'scene09_lamp',
  ),
  HorongStoryBeatSpec(
    chapterIndex: 1,
    start: 110,
    end: 113,
    sceneId: 'scene09_lamp',
  ),
];

List<HorongStoryBeat> buildHorongStoryEpisode1Beats([
  HorongStoryEpisode episode = horongStoryEpisode1,
]) {
  return [
    for (final spec in horongStoryEpisode1BeatSpecs)
      horongStoryBeatFromSpec(episode, spec),
  ];
}

HorongStoryBeat horongStoryBeatFromSpec(
  HorongStoryEpisode episode,
  HorongStoryBeatSpec spec,
) {
  final chapter = episode.chapters[spec.chapterIndex];
  final lines = [
    for (final text in chapter.paragraphs.sublist(spec.start, spec.end))
      HorongStoryLine(kind: horongStoryLineKind(text), text: text),
  ];
  return HorongStoryBeat(
    sceneId: spec.sceneId,
    gateId: spec.gateId,
    chapterHeading: spec.showChapterHeading ? chapter.heading : null,
    lines: lines,
  );
}
