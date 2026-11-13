import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';

/// 국어 어휘 묶음을 숙제 단원으로 가리키는 아이디.
/// `kv:{학년}:{초성}:{묶음번호}`
abstract final class KoreanVocabularyHomework {
  KoreanVocabularyHomework._();

  static const prefix = 'kv';

  static String stageId(
    KoreanVocabularyTrainingBand band,
    KoreanVocabularyTreeUnit unit,
  ) => '$prefix:${band.name}:${unit.initial}:${unit.index}';

  static String assessmentStageId(
    KoreanVocabularyTrainingBand band,
    String initial,
  ) => '$prefix:${band.name}:$initial:assessment';

  static String leafTitle(
    KoreanVocabularyTrainingBand band,
    KoreanVocabularyTreeUnit unit,
  ) {
    final raw = '${band.title} · ${unit.span}';
    if (raw.length <= 120) return raw;
    return raw.substring(0, 120);
  }

  static Future<List<KoreanVocabularyHomeworkNode>> nodes() async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    return nodesFrom(entries);
  }

  static List<KoreanVocabularyHomeworkNode> nodesFrom(
    Iterable<KoreanVocabularyTrainingEntry> entries,
  ) {
    final list = entries.toList(growable: false);
    final roots = <KoreanVocabularyHomeworkNode>[];
    for (final band in KoreanVocabularyTrainingBand.values) {
      final units = KoreanVocabularyTrainingRepository.treeUnits(
        list.where((entry) => entry.band == band),
      );
      if (units.isEmpty) continue;
      final byInitial = <String, List<KoreanVocabularyTreeUnit>>{};
      for (final unit in units) {
        byInitial.putIfAbsent(unit.initial, () => []).add(unit);
      }
      roots.add(
        KoreanVocabularyHomeworkNode(
          id: '$prefix:${band.name}',
          title: band.title,
          children: [
            for (final initial in byInitial.keys)
              KoreanVocabularyHomeworkNode(
                id: '$prefix:${band.name}:$initial',
                title: initial,
                children: [
                  for (final unit in byInitial[initial]!)
                    KoreanVocabularyHomeworkNode(
                      id: stageId(band, unit),
                      title: leafTitle(band, unit),
                    ),
                ],
              ),
          ],
        ),
      );
    }
    return roots;
  }

  static ({KoreanVocabularyTrainingBand band, KoreanVocabularyTreeUnit unit})?
  findUnit(Iterable<KoreanVocabularyTrainingEntry> entries, String stageId) {
    final parts = stageId.split(':');
    if (parts.length != 4 || parts[0] != prefix) return null;
    final band = KoreanVocabularyTrainingBand.values
        .where((item) => item.name == parts[1])
        .firstOrNull;
    final index = int.tryParse(parts[3]);
    if (band == null || index == null || index <= 0) return null;
    final initial = parts[2];
    final units = KoreanVocabularyTrainingRepository.treeUnits(
      entries.where((entry) => entry.band == band),
    );
    KoreanVocabularyTreeUnit? last;
    for (final unit in units) {
      if (unit.initial != initial) continue;
      if (unit.index == index) return (band: band, unit: unit);
      last = unit;
    }
    // 마지막 칸이 앞 칸에 합쳐져 없어진 예전 묶음 id는 합쳐진 칸으로 보낸다.
    if (last != null && index == last.index + 1) {
      return (band: band, unit: last);
    }
    return null;
  }
}

class KoreanVocabularyHomeworkNode {
  const KoreanVocabularyHomeworkNode({
    required this.id,
    required this.title,
    this.children = const [],
  });

  final String id;
  final String title;
  final List<KoreanVocabularyHomeworkNode> children;

  bool get isLeaf => children.isEmpty;
}
