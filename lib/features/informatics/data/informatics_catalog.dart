import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/templates/concept_txt/bundled_chapter_txt.dart';

class InformaticsCatalogEntry {
  const InformaticsCatalogEntry({
    required this.id,
    required this.title,
    required this.concept,
    this.practice,
  });
  final String id;
  final String title;
  final InformaticsConcept concept;
  final InformaticsPractice? practice;
}

abstract final class InformaticsCatalog {
  static const root = 'docs/informatics_pilot/';
  static const pilotConcept = '${root}INF-01.txt';
  static const pilotPractice = '${root}INF-01.practice.txt';

  static final _conceptPath = RegExp(
    r'^docs/informatics_pilot/units/(INF-\d{2})\.txt$',
  );

  static Future<List<InformaticsCatalogEntry>> load(AssetBundle bundle) async {
    final chapters =
        await loadBundledChapterTxt<InformaticsConcept, InformaticsPractice>(
          bundle,
          locateConcepts: (assets) => {
            if (assets.contains(pilotConcept)) 'INF-01': pilotConcept,
            for (final asset in assets)
              if (_conceptPath.firstMatch(asset) case final match?
                  when match[1] != 'INF-01')
                match[1]!: asset,
          },
          readConcept: (content, id, assets) {
            final concept = parseInformaticsConcept(
              content,
              imageExists: assets.contains,
            );
            if (concept.lesson.unitId != id ||
                concept.lesson.title.trim().isEmpty) {
              throw FormatException('파일명과 정보 단원 ID가 같아야 하며 제목이 필요해요: $id');
            }
            return concept;
          },
          readPractice: (content, id, assets) {
            final practice = parseInformaticsPractice(
              content,
              expectedUnit: id,
              imageExists: assets.contains,
            );
            verifyInformaticsPracticePlan(practice);
            return practice;
          },
          onInvalid: (asset, error) =>
              debugPrint('Informatics catalogue ($asset): $error'),
        );
    return List.unmodifiable(
      chapters.map(
        (chapter) => InformaticsCatalogEntry(
          id: chapter.id,
          title: chapter.concept.lesson.title,
          concept: chapter.concept,
          practice: chapter.practice,
        ),
      ),
    );
  }
}
