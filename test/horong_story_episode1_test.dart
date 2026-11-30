import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';

void main() {
  test('1화 원고가 로드된다', () {
    expect(horongStoryEpisode1.title, '1화. 도망쳐서 배워라');
    expect(horongStoryEpisode1.chapters, isNotEmpty);
    expect(horongStoryEpisode1.allParagraphs, isNotEmpty);
  });

  test('1화는 장이 두 개다', () {
    expect(horongStoryEpisode1.chapters, hasLength(2));
    expect(horongStoryEpisode1.chapters[0].heading, '1943년 겨울, 부산 초량');
    expect(horongStoryEpisode1.chapters[1].heading, '1944년 봄, 개성 외곽');
  });

  test('빈 문단이 없다', () {
    expect(horongStoryEpisode1.chapters[0].heading.trim(), isNotEmpty);
    expect(horongStoryEpisode1.chapters[1].heading.trim(), isNotEmpty);
    for (final paragraph in horongStoryEpisode1.allParagraphs) {
      expect(paragraph.trim(), isNotEmpty);
    }
  });

  test('장면마다 sceneId와 에셋이 연결된다', () {
    expect(horongStoryEpisode1Scenes, isNotEmpty);
    final ids = <String>{};
    for (final scene in horongStoryEpisode1Scenes) {
      expect(scene.id.trim(), isNotEmpty);
      expect(ids.add(scene.id), isTrue, reason: 'sceneId 중복 ${scene.id}');
      expect(scene.labelKo.trim(), isNotEmpty);
      final art = horongStorySceneArtById(scene.id);
      expect(art.id, scene.id);
    }
    const withArt = <String>[
      'scene01_intro',
      'scene02_choryang_house',
      'scene03_ledger',
      'scene04_suited_guest',
      'scene05_raid_night',
      'scene06_alley_car',
      'scene07_songak_village',
      'scene08_fireplace',
      'scene09_lamp',
    ];
    for (final id in withArt) {
      final art = horongStorySceneArtById(id);
      expect(art.hasAsset, isTrue, reason: id);
      expect(art.assetPath, 'assets/image/story/episode1/$id.webp');
    }
    for (final scene in horongStoryEpisode1Scenes) {
      if (withArt.contains(scene.id)) continue;
      expect(scene.hasAsset, isFalse, reason: scene.id);
      expect(scene.assetPath, isNull);
    }
    for (final spec in horongStoryEpisode1BeatSpecs) {
      expect(
        horongStoryEpisode1Scenes.any((scene) => scene.id == spec.sceneId),
        isTrue,
        reason: '알 수 없는 sceneId ${spec.sceneId}',
      );
    }
  });

  test('원고 문단이 빠지지 않는다', () {
    final beats = buildHorongStoryEpisode1Beats();
    expect(beats, isNotEmpty);
    var chapterIndex = 0;
    var paragraphIndex = 0;
    for (final beat in beats) {
      if (beat.chapterHeading != null) {
        expect(
          beat.chapterHeading,
          horongStoryEpisode1.chapters[chapterIndex].heading,
        );
      }
      for (final line in beat.lines) {
        final chapter = horongStoryEpisode1.chapters[chapterIndex];
        expect(
          paragraphIndex,
          lessThan(chapter.paragraphs.length),
          reason: '장 $chapterIndex 문단이 더 있음',
        );
        expect(line.text, chapter.paragraphs[paragraphIndex]);
        paragraphIndex += 1;
        if (paragraphIndex >= chapter.paragraphs.length) {
          chapterIndex += 1;
          paragraphIndex = 0;
        }
      }
    }
    expect(chapterIndex, horongStoryEpisode1.chapters.length);
    expect(paragraphIndex, 0);
  });

  test('빈 묶음이 없다', () {
    final beats = buildHorongStoryEpisode1Beats();
    expect(beats, isNotEmpty);
    for (final (index, beat) in beats.indexed) {
      expect(beat.isEmpty, isFalse, reason: '빈 묶음 $index');
      expect(beat.lines.length, lessThanOrEqualTo(3), reason: '묶음 $index');
      for (final line in beat.lines) {
        expect(line.text.trim(), isNotEmpty);
      }
    }
    expect(beats.where((beat) => beat.chapterHeading != null), hasLength(2));
  });

  test('어절 중간에서 줄이 바뀌지 않는다', () {
    final kept = horongStoryKeepWords('조금 부끄러운데');
    expect(kept, '조\u2060금 부\u2060끄\u2060러\u2060운\u2060데');
    expect(kept.contains('부\u2060끄러운데'), isFalse);
    expect(kept.split(' '), ['조\u2060금', '부\u2060끄\u2060러\u2060운\u2060데']);
  });
}
