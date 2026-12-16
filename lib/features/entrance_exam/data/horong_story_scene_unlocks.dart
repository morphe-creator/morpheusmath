/// 호롱 이야기 장면 해금 기록(구슬로 연 배경 장면).
///
/// - 저장 키: [StorageKeys.horongStorySceneUnlocks] 하나(JSON). 기존 진도·별 키는 건드리지 않는다.
/// - 한 번 연 장면은 다시 볼 때 구슬이 들지 않는다.
/// - 예전에 1화를 읽던 학생은 읽던 위치([StorageKeys.horongStoryEpisode1Beat])까지,
///   끝까지 본 학생([MemoryProgressStore])은 모든 장면을 처음 한 번 무료로 열어 준다.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_scene_gate.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_progress_store.dart';

/// 지갑 기록에 남기는 사용 이유.
const horongStorySceneSpendReason = 'story_scene';

enum HorongStorySceneUnlockResult {
  /// 이미 열려 있었다(구슬 안 씀).
  alreadyOpen,

  /// 구슬을 쓰고 새로 열었다.
  unlocked,

  /// 구슬이 모자라 열지 못했다.
  notEnoughOrbs,
}

class HorongStorySceneUnlocks {
  const HorongStorySceneUnlocks({
    this.ids = const <String>{},
    this.legacyMigrated = false,
  });

  /// `storyId::장면번호` 모음.
  final Set<String> ids;

  /// 예전 읽기 기록을 옮겼는지.
  final bool legacyMigrated;

  /// 0번 장면(오프닝)은 늘 열려 있다.
  bool isOpen(String storyId, int segmentIndex) =>
      segmentIndex <= 0 ||
      ids.contains(horongStorySceneUnlockId(storyId, segmentIndex));

  int openCount(String storyId, int segmentCount) {
    var n = 0;
    for (var i = 0; i < segmentCount; i++) {
      if (isOpen(storyId, i)) n++;
    }
    return n;
  }

  HorongStorySceneUnlocks withOpened(Iterable<String> more) =>
      HorongStorySceneUnlocks(
        ids: {...ids, ...more},
        legacyMigrated: legacyMigrated,
      );

  HorongStorySceneUnlocks markMigrated() =>
      HorongStorySceneUnlocks(ids: ids, legacyMigrated: true);

  Map<String, Object?> toMap() => {
        'ids': (ids.toList()..sort()),
        'legacy': legacyMigrated,
      };

  static HorongStorySceneUnlocks fromMap(Object? raw) {
    if (raw is! Map) return const HorongStorySceneUnlocks();
    return HorongStorySceneUnlocks(
      ids: {
        if (raw['ids'] is List)
          for (final id in raw['ids'] as List)
            if (id is String && id.isNotEmpty) id,
      },
      legacyMigrated: raw['legacy'] == true,
    );
  }
}

class HorongStorySceneUnlockRepository {
  HorongStorySceneUnlockRepository(this._prefs);

  final SharedPreferences _prefs;

  HorongStorySceneUnlocks loadRaw() {
    final raw = _prefs.getString(StorageKeys.horongStorySceneUnlocks);
    if (raw == null || raw.isEmpty) return const HorongStorySceneUnlocks();
    try {
      return HorongStorySceneUnlocks.fromMap(jsonDecode(raw));
    } on FormatException {
      return const HorongStorySceneUnlocks();
    }
  }

  /// 예전 1화 읽기 기록을 한 번만 해금 기록으로 옮겨서 돌려준다.
  /// 바뀐 게 있으면 [changed]가 true.
  ({HorongStorySceneUnlocks unlocks, bool changed}) loadWithLegacy() {
    final current = loadRaw();
    if (current.legacyMigrated) return (unlocks: current, changed: false);
    final segments =
        horongStorySceneSegments(buildHorongStoryEpisode1Beats());
    var lastOpen = 0;
    final completed = MemoryProgressStore(_prefs)
        .of(horongStoryEpisode1StoryId)
        .completed;
    if (completed) {
      lastOpen = segments.isEmpty ? 0 : segments.last.index;
    } else {
      final beat = _prefs.getInt(StorageKeys.horongStoryEpisode1Beat);
      if (beat != null && beat > 0) {
        lastOpen = horongStorySegmentIndexOfBeat(segments, beat);
      }
    }
    final next = current.withOpened([
      for (var i = 1; i <= lastOpen; i++)
        horongStorySceneUnlockId(horongStoryEpisode1StoryId, i),
    ]).markMigrated();
    return (unlocks: next, changed: true);
  }

  Future<void> save(HorongStorySceneUnlocks unlocks) => _prefs.setString(
        StorageKeys.horongStorySceneUnlocks,
        jsonEncode(unlocks.toMap()),
      );
}

final horongStorySceneUnlockRepositoryProvider =
    Provider<HorongStorySceneUnlockRepository>((ref) {
  return HorongStorySceneUnlockRepository(ref.watch(sharedPreferencesProvider));
});

/// 화면에서 쓰는 장면 해금 상태. 구슬은 [horongOrbControllerProvider]로만 쓴다.
class HorongStorySceneUnlockController
    extends Notifier<HorongStorySceneUnlocks> {
  @override
  HorongStorySceneUnlocks build() {
    final repo = ref.watch(horongStorySceneUnlockRepositoryProvider);
    final loaded = repo.loadWithLegacy();
    if (loaded.changed) unawaited(repo.save(loaded.unlocks));
    return loaded.unlocks;
  }

  bool isOpen(String storyId, int segmentIndex) =>
      state.isOpen(storyId, segmentIndex);

  /// 장면 하나를 호롱의 구슬 [HorongOrbCosts.storyScene]개로 연다.
  Future<HorongStorySceneUnlockResult> unlockWithOrb(
    String storyId,
    int segmentIndex,
  ) async {
    if (state.isOpen(storyId, segmentIndex)) {
      return HorongStorySceneUnlockResult.alreadyOpen;
    }
    final id = horongStorySceneUnlockId(storyId, segmentIndex);
    final paid = await ref.read(horongOrbControllerProvider.notifier).spend(
          HorongOrbCosts.storyScene,
          reason: horongStorySceneSpendReason,
          contentId: id,
        );
    if (!paid) return HorongStorySceneUnlockResult.notEnoughOrbs;
    final next = state.withOpened([id]);
    state = next;
    await ref.read(horongStorySceneUnlockRepositoryProvider).save(next);
    return HorongStorySceneUnlockResult.unlocked;
  }
}

final horongStorySceneUnlockControllerProvider = NotifierProvider<
    HorongStorySceneUnlockController, HorongStorySceneUnlocks>(
  HorongStorySceneUnlockController.new,
);
