enum MemoryUnlockKind {
  always,
  entranceFirstSubject,
  previousEpisode,
  lockedSlot,
}

class MemoryUnlock {
  const MemoryUnlock({required this.kind, this.previousEpisodeId});

  final MemoryUnlockKind kind;
  final String? previousEpisodeId;

  static const always = MemoryUnlock(kind: MemoryUnlockKind.always);
  static const entranceFirstSubject = MemoryUnlock(
    kind: MemoryUnlockKind.entranceFirstSubject,
  );
  static const lockedSlot = MemoryUnlock(kind: MemoryUnlockKind.lockedSlot);

  /// 앞 화를 끝까지 읽으면 열린다.
  static MemoryUnlock previousEpisode(String episodeId) => MemoryUnlock(
    kind: MemoryUnlockKind.previousEpisode,
    previousEpisodeId: episodeId,
  );
}
