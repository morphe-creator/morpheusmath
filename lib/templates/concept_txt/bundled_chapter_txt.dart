import 'package:flutter/services.dart';

/// Result of loading one chapter; an invalid companion never hides the lesson.
class BundledChapter<Concept, Practice> {
  const BundledChapter({
    required this.id,
    required this.conceptPath,
    required this.concept,
    required this.practicePath,
    required this.practice,
  });
  final String id;
  final String conceptPath;
  final Concept concept;
  final String? practicePath;
  final Practice? practice;
}

/// Bundled TXT catalogue shared by subject-specific parsers. Flutter's asset
/// manifest is generated at build time; this is not an external file picker.
Future<List<BundledChapter<C, P>>> loadBundledChapterTxt<C, P>(
  AssetBundle bundle, {
  required Map<String, String> Function(Set<String> assets) locateConcepts,
  required C Function(String content, String unitId, Set<String> assets)
  readConcept,
  required P Function(String content, String unitId, Set<String> assets)
  readPractice,
  required void Function(String path, Object error) onInvalid,
}) async {
  final assets = (await AssetManifest.loadFromAssetBundle(
    bundle,
  )).listAssets().toSet();
  final locations = locateConcepts(assets);
  final ids = locations.keys.toList()..sort();
  final chapters = await Future.wait(
    ids.map((id) async {
      final path = locations[id]!;
      final C concept;
      try {
        concept = readConcept(await bundle.loadString(path), id, assets);
      } catch (error) {
        onInvalid(path, error);
        return null;
      }
      final candidate = path.replaceFirst(RegExp(r'\.txt$'), '.practice.txt');
      P? practice;
      if (assets.contains(candidate)) {
        try {
          practice = readPractice(
            await bundle.loadString(candidate),
            id,
            assets,
          );
        } catch (error) {
          onInvalid(candidate, error);
        }
      }
      return BundledChapter<C, P>(
        id: id,
        conceptPath: path,
        concept: concept,
        practicePath: practice == null ? null : candidate,
        practice: practice,
      );
    }),
  );
  return List.unmodifiable(chapters.whereType<BundledChapter<C, P>>());
}
