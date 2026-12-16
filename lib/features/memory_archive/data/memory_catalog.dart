import 'package:morpheusmath/features/memory_archive/domain/memory_character.dart';
import 'package:morpheusmath/features/memory_archive/domain/memory_episode.dart';
import 'package:morpheusmath/features/memory_archive/domain/memory_unlock.dart';

/// 기억앨범 목록. 새 화는 여기에만 등록한다.
abstract final class MemoryCatalog {
  static const horongId = 'horong';
  static const eunseolId = 'eunseol';
  static const heukseolId = 'heukseol';

  static const horongEpisode1Id = 'horong_ep1';
  static const horongEpisode2Id = 'horong_ep2';

  static const characters = <MemoryCharacter>[
    MemoryCharacter(id: horongId, displayNameKo: '호롱'),
    MemoryCharacter(id: eunseolId, displayNameKo: '은설', slotOnly: true),
    MemoryCharacter(id: heukseolId, displayNameKo: '흑설', slotOnly: true),
  ];

  static const episodes = <MemoryEpisode>[
    MemoryEpisode(
      id: horongEpisode1Id,
      characterId: horongId,
      sortIndex: 1,
      titleKo: '1화. 도망쳐서 배워라',
      unlock: MemoryUnlock.entranceFirstSubject,
    ),
    MemoryEpisode(
      id: horongEpisode2Id,
      characterId: horongId,
      sortIndex: 2,
      titleKo: '2화. 모든 것을 배우자',
      unlock: MemoryUnlock(
        kind: MemoryUnlockKind.previousEpisode,
        previousEpisodeId: horongEpisode1Id,
      ),
    ),
  ];

  static MemoryCharacter? characterById(String id) {
    for (final c in characters) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<MemoryEpisode> episodesOf(String characterId) => [
    for (final e in episodes)
      if (e.characterId == characterId) e,
  ];

  /// ColorBurst 캐릭터가 섞이지 않았는지 검사용.
  static const forbiddenIds = <String>{
    'claire',
    'elia',
    'eliaa',
    'anonymous',
    'hongryeon',
    '클레어',
    '엘리아',
    '무명',
    '홍련',
  };
}
