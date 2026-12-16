import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_catalog.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_progress_store.dart';
import 'package:morpheusmath/features/memory_archive/domain/memory_unlock.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('호롱 1화가 있고 은설·흑설은 자리만 둔다', () {
    expect(MemoryCatalog.characters.map((e) => e.id).toList(), [
      'horong',
      'eunseol',
      'heukseol',
    ]);
    expect(MemoryCatalog.episodes, hasLength(2));
    expect(MemoryCatalog.episodes.first.id, MemoryCatalog.horongEpisode1Id);
    expect(MemoryCatalog.episodes.first.titleKo, '1화. 도망쳐서 배워라');
    expect(
      MemoryCatalog.episodes.first.unlock.kind,
      MemoryUnlockKind.entranceFirstSubject,
    );
    final ep2 = MemoryCatalog.episodes.last;
    expect(ep2.id, MemoryCatalog.horongEpisode2Id);
    expect(ep2.titleKo, '2화. 모든 것을 배우자');
    expect(ep2.unlock.kind, MemoryUnlockKind.previousEpisode);
    expect(ep2.unlock.previousEpisodeId, MemoryCatalog.horongEpisode1Id);
    expect(MemoryCatalog.characterById('eunseol')!.slotOnly, isTrue);
    expect(MemoryCatalog.characterById('heukseol')!.slotOnly, isTrue);
    expect(MemoryCatalog.episodesOf('eunseol'), isEmpty);
    expect(MemoryCatalog.episodesOf('heukseol'), isEmpty);
  });

  test('ColorBurst 캐릭터 이름은 카탈로그에 없다', () {
    final ids = {
      ...MemoryCatalog.characters.map((e) => e.id),
      ...MemoryCatalog.characters.map((e) => e.displayNameKo),
      ...MemoryCatalog.episodes.map((e) => e.id),
      ...MemoryCatalog.episodes.map((e) => e.characterId),
    };
    for (final banned in MemoryCatalog.forbiddenIds) {
      expect(ids, isNot(contains(banned)), reason: banned);
    }
  });

  test('진행을 memory_archive_progress_v1에 저장한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = MemoryProgressStore(prefs);
    expect(store.of('horong_ep1').opened, isFalse);
    await store.markOpened('horong_ep1');
    expect(store.of('horong_ep1').opened, isTrue);
    expect(store.of('horong_ep1').completed, isFalse);
    await store.markCompleted('horong_ep1', beatIndex: 3);
    expect(store.of('horong_ep1').completed, isTrue);
    expect(store.of('horong_ep1').beatIndex, 3);
    expect(prefs.getString(StorageKeys.memoryArchiveProgressV1), isNotNull);
    expect(
      prefs.getString(StorageKeys.memoryArchiveProgressV1),
      contains('horong_ep1'),
    );
  });
}
