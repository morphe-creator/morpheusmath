import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

import 'unified_worksheet_exporter.dart';

/// Converts only the production bank's complete, keyed problems.
Future<WorksheetUnitSpec> worksheetUnitFromPracticeBank({
  required AssetBundle bundle,
  required WorksheetCourse course,
  required String id,
  required String title,
  required PracticeBank bank,
  List<ConceptBlock> summary = const [],
  List<ConceptBlock> explanation = const [],
}) async {
  final sourceCache = <String, Future<List<ProblemMaterial>?>>{};
  Future<List<ProblemMaterial>?> materials(String? sourceId) async {
    if (sourceId == null) return const [];
    final source = bank.sources[sourceId];
    if (source == null) return null;
    return sourceCache.putIfAbsent(sourceId, () async {
      // This format's overlay figure can encode evidence unavailable in text.
      if (source.venn != null || source.graph != null) return null;
      MaterialImage? image;
      if (source.image case final path?) {
        image = await _worksheetImage(bundle, path);
        if (image == null) return null;
      }
      return [
        if (source.body.isNotEmpty || source.dialogue.isNotEmpty)
          MaterialPassage([
            for (final line in source.body) (source.speaker ?? '', line),
            ...source.dialogue,
          ], title: source.title),
        if (source.rows.isNotEmpty)
          MaterialTable(source.rows, caption: source.title),
        if (image != null) image,
      ];
    });
  }

  final problems = <WorksheetProblem>[];
  WorksheetDifficulty difficulty(PracticeStage stage) => switch (stage) {
    PracticeStage.ox => WorksheetDifficulty.easy,
    PracticeStage.evidence ||
    PracticeStage.practicalOne => WorksheetDifficulty.normal,
    PracticeStage.practicalTwo => WorksheetDifficulty.hard,
  };

  final embedded = {
    for (final q in bank.questions)
      for (final b in q.bogi) b.$2,
  };
  for (final s in bank.statements.values) {
    if (embedded.contains(s.id)) continue;
    final data = await materials(s.sourceId);
    if (data == null || (s.sourceId != null && data.isEmpty)) continue;
    problems.add(
      WorksheetProblem(
        kind: WorksheetProblemKind.practice,
        stem: s.text,
        materials: data,
        choices: const ['맞다', '틀리다'],
        answerIndex: s.truth ? 0 : 1,
        explanation: [
          s.explanation,
          if (s.correction case final c?) '바른 설명: $c',
        ],
        sourceLabel: s.stage.label,
        dedupeKey: '$id:${s.id}',
        difficulty: difficulty(s.stage),
      ),
    );
  }
  for (final q in bank.questions) {
    final key = q.answerIndex;
    if (key == null || key < 0 || key >= q.options.length) continue;
    final data = await materials(q.sourceId);
    if (data == null || (q.sourceId != null && data.isEmpty)) continue;
    if (q.bogi.any((b) => !bank.statements.containsKey(b.$2))) continue;
    problems.add(
      WorksheetProblem(
        kind: WorksheetProblemKind.practice,
        stem: q.prompt,
        materials: [
          ...data,
          if (q.bogi.isNotEmpty)
            MaterialBogi(
              [for (final (_, id) in q.bogi) bank.statements[id]!.text],
              labels: [for (final (label, _) in q.bogi) label],
            ),
        ],
        choices: q.options,
        answerIndex: key,
        explanation: [q.explanation],
        sourceLabel: q.stage.label,
        dedupeKey: '$id:${q.id}',
        difficulty: difficulty(q.stage),
      ),
    );
  }
  return WorksheetUnitSpec(
    id: id,
    badge: id,
    title: title,
    course: course,
    summary: summary,
    explanation: explanation,
    sources: [
      if (problems.isNotEmpty)
        FixedProblemSource(
          kind: WorksheetProblemKind.practice,
          label: '학습소 문제은행',
          problems: problems,
        ),
    ],
  );
}

Future<MaterialImage?> _worksheetImage(AssetBundle bundle, String path) async {
  try {
    final data = await bundle.load(path);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      targetWidth: 960,
      allowUpscaling: false,
    );
    try {
      final frame = await codec.getNextFrame();
      final image = frame.image;
      try {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) return null;
        return MaterialImage(
          png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          image.width,
          image.height,
        );
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  } catch (_) {
    return null;
  }
}
