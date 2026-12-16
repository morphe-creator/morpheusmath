/// Strict ingestion for the four Informatics assessment pools.
/// This has no UI dependencies and does not register an app course.
library;

import 'informatics_course.dart';

enum InformaticsPracticeStage {
  ox('OX'),
  evidence('자료해석'),
  practicalOne('실전1'),
  practicalTwo('실전2');

  const InformaticsPracticeStage(this.label);
  final String label;
}

typedef InformaticsSource = ({
  String id,
  String title,
  List<String> body,
  List<List<String>> rows,
  String? image,
  String? graph,
});

typedef InformaticsQuestion = ({
  String id,
  InformaticsPracticeStage stage,
  String? sourceId,
  String prompt,
  List<String> options,
  String answer,
  int? errorClause,
  String? correction,
  String explanation,
});

class InformaticsPractice {
  const InformaticsPractice(
    this.unitId,
    this.conceptSourceIds,
    this.sources,
    this.questions,
  );

  final String unitId;
  final Set<String> conceptSourceIds;
  final Map<String, InformaticsSource> sources;
  final List<InformaticsQuestion> questions;

  Iterable<InformaticsQuestion> pool(InformaticsPracticeStage stage) =>
      questions.where((question) => question.stage == stage);
}

class _Block {
  _Block(this.kind, this.id, this.line);
  final String kind;
  final String id;
  final int line;
  final fields = <String, List<String>>{};

  List<String> all(String tag) => fields[tag] ?? const [];
  String? optional(String tag) => fields[tag]?.single;
  String take(String tag) =>
      optional(tag) ?? _invalid(line, '@$kind $id: $tag 필드가 없어요.');
}

Never _invalid(int line, String message) =>
    throw FormatException('$line행: $message');

final _validId = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$');

final _marker = RegExp(r'^@(unit|concept자료|자료|문항)\s+(.+)$');
final _field = RegExp(r'^([^:：]+)[:：]\s*(.+)$');
final _webp = RegExp(
  r'^assets/(?:[A-Za-z0-9_-]+/)*[A-Za-z0-9_-]+\.webp$',
  caseSensitive: false,
);

const _sourceTags = {'제목', '본문', '행', '이미지', '그래프'};
const _questionTags = {'단계', '자료', '질문', '보기', '정답', '오류구절', '교정', '해설'};
const _repeat = {'본문', '행', '보기'};

/// Reads UTF-8 text (optional BOM/CRLF). Throws [FormatException] with a
/// source line before returning partial or miswired content.
InformaticsPractice parseInformaticsPractice(
  String raw, {
  String? expectedUnit,
  InformaticsCourse course = InformaticsCourse.information,
  bool Function(String path)? imageExists,
}) {
  final lines = raw
      .replaceFirst(RegExp(r'^\uFEFF'), '')
      .split(RegExp(r'\r?\n'));
  String? unitId;
  Set<String>? conceptIds;
  var conceptLine = 0;
  _Block? active;
  final blocks = <_Block>[];
  final ids = <(String, String)>{};
  for (var i = 0; i < lines.length; i++) {
    final line = i + 1;
    final text = lines[i].trim();
    if (text.isEmpty || text.startsWith('#')) continue;
    final marker = _marker.firstMatch(text);
    if (marker != null) {
      final kind = marker[1]!;
      final id = marker[2]!.trim();
      if (kind == 'unit' || kind == 'concept자료') {
        if (blocks.isNotEmpty) _invalid(line, '머리말은 블록 전에 써 주세요.');
        if (kind == 'unit') {
          if (unitId != null || !course.unitPattern.hasMatch(id)) {
            _invalid(line, '중복되거나 잘못된 @unit입니다.');
          }
          if (expectedUnit != null && id != expectedUnit) {
            _invalid(line, '@unit이 개념 원고와 달라요: $expectedUnit');
          }
          unitId = id;
        } else {
          if (conceptIds != null) _invalid(line, '@concept자료가 중복됐어요.');
          final parts = id == '-'
              ? <String>[]
              : id.split(',').map((s) => s.trim()).toList();
          if (parts.any((s) => !_validId.hasMatch(s)) ||
              parts.toSet().length != parts.length) {
            _invalid(line, '@concept자료에는 서로 다른 ID를 쉼표로 연결해 주세요.');
          }
          conceptIds = parts.toSet();
          conceptLine = line;
        }
      } else {
        if (!_validId.hasMatch(id) || !ids.add((kind, id))) {
          _invalid(line, '중복되거나 잘못된 @$kind ID: $id');
        }
        active = _Block(kind, id, line);
        blocks.add(active);
      }
      continue;
    }
    final field = _field.firstMatch(text);
    if (field == null || active == null) _invalid(line, '형식을 알 수 없어요: $text');
    final tag = field[1]!.trim();
    final value = field[2]!.trim();
    final tags = active.kind == '자료' ? _sourceTags : _questionTags;
    if (!tags.contains(tag) || value.isEmpty) {
      _invalid(line, '이 블록에는 「$tag」 필드를 쓸 수 없거나 값이 비었어요.');
    }
    final values = active.fields.putIfAbsent(tag, () => []);
    if (values.isNotEmpty && !_repeat.contains(tag)) {
      _invalid(line, '「$tag」 필드가 중복됐어요.');
    }
    values.add(value);
  }
  if (unitId == null || conceptIds == null) {
    _invalid(0, '@unit과 @concept자료가 모두 필요해요.');
  }

  final sources = <String, InformaticsSource>{};
  for (final b in blocks.where((b) => b.kind == '자료')) {
    final rows = [
      for (final row in b.all('행'))
        row.split('|').map((s) => s.trim()).toList(growable: false),
    ];
    if (rows.isNotEmpty &&
        (rows.first.length < 2 ||
            rows.any((r) => r.length != rows.first.length || r.contains('')))) {
      _invalid(b.line, '@자료 ${b.id}: 행은 빈 칸 없이 같은 열 개수여야 해요.');
    }
    final image = b.optional('이미지');
    if (image != null &&
        (!_webp.hasMatch(image) || imageExists?.call(image) == false)) {
      _invalid(b.line, '@자료 ${b.id}: 이미지가 없거나 assets/…의 WebP가 아니에요.');
    }
    final graph = b.optional('그래프');
    if (graph != null &&
        (graph != '막대' ||
            rows.length < 2 ||
            rows.first.length != 2 ||
            rows
                .skip(1)
                .any((row) => num.tryParse(row[1])?.isFinite != true))) {
      _invalid(b.line, '@자료 ${b.id}: 막대 그래프에는 머리행과 두 열의 유한한 수치 자료가 필요해요.');
    }
    if (rows.isEmpty && b.all('본문').isEmpty && image == null) {
      _invalid(b.line, '@자료 ${b.id}: 본문, 행, 이미지 가운데 하나 이상이 필요해요.');
    }
    sources[b.id] = (
      id: b.id,
      title: b.take('제목'),
      body: List.unmodifiable(b.all('본문')),
      rows: List.unmodifiable(
        rows.map((row) => List<String>.unmodifiable(row)),
      ),
      image: image,
      graph: graph,
    );
  }
  for (final id in conceptIds) {
    if (!sources.containsKey(id)) {
      _invalid(conceptLine, '정의되지 않은 개념 자료 ID: $id');
    }
  }

  final questions = <InformaticsQuestion>[];
  final lowerSources = {...conceptIds};
  final secondSources = <String, int>{};
  for (final b in blocks.where((b) => b.kind == '문항')) {
    final kind = b.take('단계');
    final stage = InformaticsPracticeStage.values
        .where((s) => s.label == kind)
        .firstOrNull;
    if (stage == null) _invalid(b.line, '알 수 없는 평가 단계: $kind');
    final src = b.take('자료');
    final sourceId = src == '-' ? null : src;
    if ((sourceId == null && stage != InformaticsPracticeStage.ox) ||
        (sourceId != null && !sources.containsKey(sourceId))) {
      _invalid(b.line, '@문항 ${b.id}: 존재하는 자료 ID가 필요해요.');
    }
    if (sourceId != null) {
      if (stage == InformaticsPracticeStage.practicalTwo) {
        secondSources.putIfAbsent(sourceId, () => b.line);
      } else {
        lowerSources.add(sourceId);
      }
    }

    final prompt = b.take('질문');
    final options = b.all('보기');
    final answer = b.take('정답');
    final error = b.optional('오류구절');
    final correction = b.optional('교정');
    final errorClause = int.tryParse(error ?? '');
    final ox = stage == InformaticsPracticeStage.ox;
    if (options.length != (ox ? 3 : 5) ||
        options.toSet().length != options.length) {
      _invalid(b.line, '${stage.label}: 서로 다른 보기 ${ox ? 3 : 5}개가 필요해요.');
    }
    if (ox) {
      // Each selectable clause must assert something that can be true or false.
      final questionMark = RegExp(r'[?？]');
      if (options.any(questionMark.hasMatch) ||
          RegExp(r'[?？]\s*[.。]').hasMatch(prompt)) {
        _invalid(b.line, '${b.id}: OX 보기에는 질문이 아닌 진술을 써야 해요.');
      }
      if (answer != 'O' && answer != 'X') {
        _invalid(b.line, 'OX의 정답은 O 또는 X여야 해요.');
      }
      if (answer == 'X' &&
          (errorClause == null ||
              errorClause < 1 ||
              errorClause > 3 ||
              correction == null ||
              correction == options[errorClause - 1])) {
        _invalid(b.line, 'X 문항은 오류구절 번호(1~3)와 다른 교정 문구가 필요해요.');
      }
      if (answer == 'O' && (error != null || correction != null)) {
        _invalid(b.line, 'O 문항에는 오류구절과 교정을 쓰지 않아요.');
      }
      final ranges = <(int, int)>[];
      for (final clause in options) {
        final start = prompt.indexOf(clause);
        if (start < 0 || prompt.indexOf(clause, start + 1) >= 0) {
          _invalid(b.line, 'OX 보기는 질문에 그대로 한 번만 나오는 구절이어야 해요: $clause');
        }
        final end = start + clause.length;
        if (ranges.any((span) => start < span.$2 && span.$1 < end)) {
          _invalid(b.line, 'OX 구절은 서로 겹칠 수 없어요.');
        }
        ranges.add((start, end));
      }
    } else {
      if (!RegExp(r'^[1-5]$').hasMatch(answer)) {
        _invalid(b.line, '객관식 정답은 1~5번이어야 해요.');
      }
      if (error != null || correction != null) {
        _invalid(b.line, '오류구절과 교정은 X 문항에서만 써요.');
      }
    }
    questions.add((
      id: b.id,
      stage: stage,
      sourceId: sourceId,
      prompt: prompt,
      options: List.unmodifiable(options),
      answer: answer,
      errorClause: errorClause,
      correction: correction,
      explanation: b.take('해설'),
    ));
  }
  for (final stage in InformaticsPracticeStage.values) {
    if (!questions.any((q) => q.stage == stage)) {
      _invalid(0, '${stage.label} 문항이 없어요.');
    }
  }
  for (final entry in secondSources.entries) {
    if (lowerSources.contains(entry.key)) {
      _invalid(entry.value, '실전2 자료는 앞 단계에서 재사용할 수 없어요: ${entry.key}');
    }
  }
  return InformaticsPractice(
    unitId,
    Set.unmodifiable(conceptIds),
    Map.unmodifiable(sources),
    List.unmodifiable(questions),
  );
}

/// Authoring contract for the four publishable Informatics assessment pools.
/// Keep structural parsing separately usable for drafts and small fixtures.
void verifyInformaticsPracticePlan(InformaticsPractice bank) {
  const sizes = [10, 4, 5, 5];
  final usedEarlier = <String>{};
  final practicalTwo = <String>{};
  final prompts = <String>{};
  String normalize(String text) =>
      text.replaceAll(RegExp(r'\s+'), '').toLowerCase();
  String bodyFingerprint(InformaticsSource source) => [
    ...source.body,
    for (final row in source.rows) row.join('|'),
    source.image ?? '',
  ].map(normalize).join('/');
  for (final stage in InformaticsPracticeStage.values) {
    final pool = bank.pool(stage).toList();
    if (pool.length != sizes[stage.index]) {
      throw FormatException(
        '${bank.unitId} ${stage.label}: ${sizes[stage.index]}문항이 필요하지만 ${pool.length}문항이에요.',
      );
    }
    if (stage == InformaticsPracticeStage.practicalOne ||
        stage == InformaticsPracticeStage.practicalTwo) {
      if (pool.map((q) => q.answer).toSet().length != 5) {
        throw FormatException(
          '${bank.unitId} ${stage.label}: 정답 위치 1~5번이 각 한 번씩 필요해요.',
        );
      }
    }
    for (final question in pool) {
      if (!prompts.add(normalize(question.prompt))) {
        throw FormatException('${bank.unitId} ${question.id}: 문항의 질문이 중복돼요.');
      }
      final source = bank.sources[question.sourceId];
      if (source == null) continue;
      if (stage == InformaticsPracticeStage.practicalTwo) {
        practicalTwo.add(bodyFingerprint(source));
      } else {
        usedEarlier.add(bodyFingerprint(source));
      }
    }
  }
  // Include the concept materials, even when none of the earlier questions use them.
  for (final id in bank.conceptSourceIds) {
    if (bank.sources[id] case final source?) {
      usedEarlier.add(bodyFingerprint(source));
    }
  }
  if (practicalTwo.any(usedEarlier.contains)) {
    throw FormatException('${bank.unitId}: 실전2는 앞 단계와 내용이 다른 독립 자료가 필요해요.');
  }
}
