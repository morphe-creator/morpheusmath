/// Adapts the separately verified Earth22 preflight format to the common
/// lesson models. The classroom entry is intentionally not registered yet.
library;

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

const earth22AssetRoot = 'assets/science/earth22_general/';
const earth22VisualPage = 'earth22.staticExplanation';
typedef Earth22Json = Map<String, dynamic>;

List<Earth22Json> _objects(Object? value) {
  if (value is! List) throw const FormatException('지구과학 배열 자료가 없어요.');
  return value.cast<Earth22Json>();
}

String _id(Earth22Json unit) => unit['id'] as String;

class Earth22DevelopmentIndex {
  Earth22DevelopmentIndex._(this.raw, this.lessonOrder, this.units);
  final Earth22Json raw;
  final List<String> lessonOrder;
  final Map<String, Earth22Json> units;

  factory Earth22DevelopmentIndex.parse(String source) {
    final raw = jsonDecode(source) as Earth22Json;
    final ordered = List<String>.from(raw['lessonOrder'] as List);
    final units = (raw['units'] as Earth22Json).cast<String, Earth22Json>();
    if (ordered.length != 16 ||
        ordered.toSet().length != ordered.length ||
        units.length != ordered.length) {
      throw const FormatException('지구과학 본 차시 목록이 맞지 않아요.');
    }
    for (final (i, id) in ordered.indexed) {
      final expected = 'EARTH22-${(i + 1).toString().padLeft(2, '0')}';
      if (id != expected || !units.containsKey(id) || _id(units[id]!) != id) {
        throw FormatException('지구과학 차시 순서 또는 ID 불일치: $id');
      }
    }
    return Earth22DevelopmentIndex._(
      raw,
      List.unmodifiable(ordered),
      Map.unmodifiable(units),
    );
  }

  static Future<Earth22DevelopmentIndex> load(AssetBundle bundle) async =>
      Earth22DevelopmentIndex.parse(
        await bundle.loadString(
          '${earth22AssetRoot}earth22_general_index.json',
        ),
      );
}

/// Validate asset references before display; only in-package WebP paths qualify.
String earth22ImagePath(Object? raw) {
  if (raw is! String ||
      !RegExp(r'^media/[A-Za-z0-9_-]+/[A-Za-z0-9_-]+\.webp$').hasMatch(raw)) {
    throw FormatException('지구과학 그림 위치가 잘못됐어요: $raw');
  }
  return '${earth22AssetRoot}$raw';
}

/// Assessment never picks artwork from a previous lesson beat. If a neutral
/// exam variant is present, the explanatory concept art is not reused.
class Earth22AssessmentCard {
  const Earth22AssessmentCard({
    required this.title,
    required this.text,
    this.image,
    this.alt,
  });

  final String title;
  final String text;
  final String? image;
  final String? alt;
}

Earth22AssessmentCard? earth22AssessmentCard(
  Earth22Json unit,
  Earth22Json question,
) {
  final id = question['sourceCard'];
  if (id == null) return null;
  final card = (unit['sourceCards'] as Earth22Json)[id] as Earth22Json?;
  if (card == null) throw FormatException('${_id(unit)} 평가 자료 $id 없음');
  final path = card['assessmentImage'] ?? card['image'];
  final hasVariant = card['assessmentImage'] != null;
  return Earth22AssessmentCard(
    title: (card['assessmentTitle'] ?? card['title']) as String,
    text: card['text'] as String,
    image: path == null ? null : earth22ImagePath(path),
    alt: hasVariant
        ? card['assessmentAlt'] as String?
        : card['title'] as String?,
  );
}

Map<String, String> _reactions(Earth22Json raw, List<String> options) {
  final result = <String, String>{};
  for (final reaction in List<String>.from(raw['reactions'] as List)) {
    final colon = reaction.indexOf(':');
    if (colon < 0) continue;
    final token = reaction.substring(0, colon).trim();
    final number = int.tryParse(token);
    final key = number != null && number >= 1 && number <= options.length
        ? options[number - 1]
        : token;
    if (options.contains(key)) {
      result[key] = reaction.substring(colon + 1).trim();
    }
  }
  return result;
}

ElemStepPrompt _prompt(Earth22Json check) {
  final options = List<String>.from(check['options'] as List);
  final index = check['correctIndex'];
  if (index is! int ||
      index < 0 ||
      index >= options.length ||
      options.toSet().length != options.length) {
    throw FormatException('지구과학 개념 확인 정답 불일치: ${check['line']}');
  }
  final answer = options[index];
  final reactions = _reactions(check, options);
  return ElemStepPrompt(
    question: check['prompt'] as String,
    answer: answer,
    choices: List.unmodifiable(options),
    reveal: reactions[answer] ?? '',
    reactions: Map.unmodifiable(reactions),
  );
}

List<ElemConceptStep> _steps(Earth22Json unit) {
  final checks = _objects(unit['conceptChecks']);
  final figures = _objects(
    unit['visual'],
  ).where((art) => art['trigger'] == 'source_line_reference').toList();
  final sections = _objects(unit['conceptSections']);
  final sectionIds = sections.map((s) => s['id']).toSet();
  for (final event in [...checks, ...figures]) {
    if (!sectionIds.contains(event['section'])) {
      throw FormatException('${_id(unit)}의 대사 위치 불일치: ${event['line']}');
    }
  }
  final steps = <ElemConceptStep>[];
  for (final section in sections) {
    final sectionId = section['id'];
    final entries = <(int, ElemStepBeat, String?)>[
      for (final beat in _objects(section['beats']))
        (
          beat['line'] as int,
          ElemStepBeat(
            speech: beat['text'] as String,
            student: beat['speaker'] == 'student',
          ),
          null,
        ),
      for (final check in checks.where((q) => q['section'] == sectionId))
        (check['line'] as int, ElemStepBeat(prompt: _prompt(check)), null),
      for (final art in figures.where((art) => art['section'] == sectionId))
        (
          art['line'] as int,
          const ElemStepBeat(speech: '그림을 함께 살펴봐요.'),
          earth22ImagePath(art['asset']),
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (entries.isEmpty) continue;
    final fields = <String, String>{};
    for (final (i, entry) in entries.indexed) {
      final image = entry.$3;
      if (image != null) fields['beat$i'] = image;
    }
    steps.add(
      ElemConceptStep(
        title: section['heading'] as String,
        beats: List.unmodifiable(entries.map((e) => e.$2)),
        type: fields.isEmpty ? 'dialogue' : earth22VisualPage,
        fields: Map.unmodifiable(fields),
      ),
    );
  }
  if (steps.isEmpty) throw FormatException('${_id(unit)} 개념 원고 없음');
  return steps;
}

ElemLessonPlan earth22LessonPlan(Earth22Json unit) {
  final id = _id(unit);
  final steps = _steps(unit);
  final supp = [
    for (final ext in _objects(unit['optionalLearning'])) ..._steps(ext),
  ];
  return ElemLessonPlan(
    unitId: id,
    treeId: id,
    title: unit['title'] as String,
    steps: List.unmodifiable(steps),
    supplements: List.unmodifiable(supp),
  );
}

/// A portable text-only duel entry. Classroom assessments remain unchanged.
class Earth22DuelCandidate {
  const Earth22DuelCandidate({
    required this.id,
    required this.routeKey,
    required this.prompt,
    required this.explanation,
    required this.correctIndex,
  });
  final String id, routeKey, prompt, explanation;
  final int correctIndex;
}

/// No variety is fabricated: an incomplete selected scope remains unavailable.
/// The contents of the supplied assessment and delta maps are never mutated.
List<Earth22DuelCandidate> earth22DuelCandidates(
  Earth22DevelopmentIndex index,
  Earth22Json duelDelta, {
  required Set<String> unitIds,
}) {
  if (!index.units.keys.toSet().containsAll(unitIds)) {
    throw const FormatException('지구과학 대결 범위를 확인해 주세요.');
  }
  final merged = <String, Earth22DuelCandidate>{};
  void add(Earth22Json q, String unitId) {
    final id = q['id'] as String;
    final prefix = 'earth22-general:$unitId';
    final truth = q['isTrue'];
    final answer = truth == true ? 0 : 1;
    if (truth is! bool ||
        q['sourceCard'] != null ||
        !id.startsWith('$prefix:') ||
        (q['routeKey'] != null && q['routeKey'] != prefix) ||
        (q['correctIndex'] != null && q['correctIndex'] != answer) ||
        merged.containsKey(id)) {
      throw FormatException('지구과학 대결 문항 형식 또는 ID 오류: $id');
    }
    merged[id] = Earth22DuelCandidate(
      id: id,
      routeKey: prefix,
      prompt: q['prompt'] as String,
      explanation: q['explanation'] as String,
      correctIndex: answer,
    );
  }

  for (final unitId in index.lessonOrder.where(unitIds.contains)) {
    final unit = index.units[unitId]!;
    final ox = _objects((unit['assessment'] as Earth22Json)['ox']);
    final bank = {for (final q in ox) q['id'] as String: q};
    for (final id in List<String>.from(unit['duelCandidateIds'] as List)) {
      final q = bank[id];
      if (q == null || q['duelEligibleCandidate'] != true) {
        throw FormatException('지구과학 대결 승인 후보 누락: $id');
      }
      add(q, unitId);
    }
  }
  for (final q in _objects(duelDelta['records'])) {
    final unitId = q['sourceUnitId'] as String;
    if (!unitIds.contains(unitId)) continue;
    if (q['phase'] != 'ox' || q['standaloneCandidate'] != true) {
      throw FormatException('지구과학 대결 추가 문항 형식 오류: ${q['id']}');
    }
    add(q, unitId);
  }
  return List.unmodifiable(merged.values);
}
