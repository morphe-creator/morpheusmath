import 'package:morpheusmath/features/memory_archive/domain/memory_unlock.dart';

class MemoryEpisode {
  const MemoryEpisode({
    required this.id,
    required this.characterId,
    required this.sortIndex,
    required this.titleKo,
    required this.unlock,
  });

  final String id;
  final String characterId;
  final int sortIndex;
  final String titleKo;
  final MemoryUnlock unlock;
}
