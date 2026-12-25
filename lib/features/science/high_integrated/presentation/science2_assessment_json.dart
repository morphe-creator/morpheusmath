import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';

import 'package:morpheusmath/templates/response/assessment_screen.dart';
import '../data/high_int_science_txt.dart';
import 'pacific_comparison_figure.dart';

typedef Science2Banks = ({
  List<AssessmentItem> ox,
  List<AssessmentItem> evidence,
  List<AssessmentItem> first,
  List<AssessmentItem> second,
});

Future<Science2Banks> loadScience2Assessment(
  AssetBundle bundle,
  String unit,
) async => parseScience2Assessment(
  await bundle.loadString('$science2FinalDirectory${unit}_assessment.json'),
  unit,
);

const _science2BaseCounts = [6, 2, 5, 5];

/// OX, 자료해석, 실전1, 실전2. Register expansions here so the
/// validation and the classroom map share the same approved counts.
const _science2ExpandedCounts = <String, List<int>>{
  'SCI2-05': [6, 4, 6, 6],
  'SCI2-08': [6, 4, 6, 6],
};

List<int> science2ExpectedCounts(String unit) =>
    _science2ExpandedCounts[unit] ?? _science2BaseCounts;

Science2Banks parseScience2Assessment(String raw, String unit) {
  final data = jsonDecode(raw);
  if (data is! Map ||
      data['unit'] != unit ||
      data['ox'] is! List ||
      data['questions'] is! List) {
    throw const FormatException('통합과학2 평가 파일 구조가 맞지 않아요.');
  }
  final ids = <String>{};
  String needed(Object? raw, String name) {
    if (raw is! String || raw.trim().isEmpty) throw FormatException(name);
    return raw.trim();
  }

  final ox = <AssessmentItem>[];
  final categories = {
    for (final k in ['D', 'P1', 'P2']) k: <AssessmentItem>[],
  };
  String readId(Map<dynamic, dynamic> q, RegExp pattern) {
    final id = needed(q['id'], '문항 ID가 필요해요.');
    final match = pattern.firstMatch(id);
    if (!id.startsWith('$unit-') ||
        match == null ||
        match.start != unit.length ||
        match.end != id.length ||
        !ids.add(id)) {
      throw FormatException('문항 ID 오류: $id');
    }
    return id;
  }

  for (final value in data['ox'] as List) {
    if (value is! Map) throw const FormatException('OX 문항이 필요해요.');
    final id = readId(value, RegExp(r'-OX-\d\d$'));
    final mark = value['answer'];
    if (mark != 'O' && mark != 'X') throw FormatException('OX 정답 오류: $id');
    ox.add(
      AssessmentItem(
        id: id,
        prompt: needed(value['statement'], 'OX 진술'),
        explanation: needed(value['explanation'], 'OX 해설'),
        falseClause: mark == 'X' ? 0 : null,
        wholeStatementOx: true,
      ),
    );
  }
  for (final value in data['questions'] as List) {
    if (value is! Map) throw const FormatException('객관식 문항이 필요해요.');
    final pattern = RegExp(r'-(D|P1-|P2-)\d\d$');
    final id = readId(value, pattern);
    final type = pattern.firstMatch(id)![1]!.replaceAll('-', '');
    final options = value['options'];
    final key = value['answer_index'];
    if (options is! List ||
        options.length != 5 ||
        key is! int ||
        key < 1 ||
        key > 5) {
      throw FormatException('보기 수 또는 정답 번호 오류: $id');
    }
    final choices = <String>[];
    final feedback = <String>[];
    for (final option in options) {
      if (option is! Map) throw FormatException('보기 구조 오류: $id');
      choices.add(needed(option['text'], '보기 누락: $id'));
      feedback.add(needed(option['feedback'], '보기별 해설 누락: $id'));
    }
    if (choices.toSet().length != 5) throw FormatException('중복된 보기: $id');
    WidgetBuilder? material;
    final source = value['stimulus'];
    if (source is Map && source['type'] == 'pacific_comparison') {
      material = (_) => const PacificComparisonFigure();
    } else if (source != null) {
      if (source is! Map ||
          source['type'] != 'table' ||
          source['columns'] is! List ||
          source['rows'] is! List) {
        throw FormatException('자료 형식 오류: $id');
      }
      final heading = (source['columns'] as List)
          .map((e) => e.toString())
          .toList();
      final rows = <List<String>>[];
      for (final entry in source['rows'] as List) {
        if (entry is! List || entry.length != heading.length) {
          throw FormatException('자료의 표 열 수 오류: $id');
        }
        rows.add(entry.map((e) => e.toString()).toList());
      }
      final note = source['note'];
      material = (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('문제 자료'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                for (final name in heading) DataColumn(label: Text(name)),
              ],
              rows: [
                for (final row in rows)
                  DataRow(
                    cells: [for (final cell in row) DataCell(Text(cell))],
                  ),
              ],
            ),
          ),
          if (note is String && note.isNotEmpty) Text(note),
        ],
      );
    }
    categories[type]!.add(
      AssessmentItem(
        id: id,
        prompt: needed(value['question'], '질문 누락: $id'),
        explanation: needed(value['explanation'], '해설 누락: $id'),
        options: List.unmodifiable(choices),
        optionFeedback: List.unmodifiable(feedback),
        correctOption: key - 1,
        material: material,
      ),
    );
  }
  final expectedCounts = science2ExpectedCounts(unit);
  if (ox.length != expectedCounts[0] ||
      ox.where((q) => q.isTrue).length * 2 != ox.length ||
      categories['D']!.length != expectedCounts[1] ||
      categories['P1']!.length != expectedCounts[2] ||
      categories['P2']!.length != expectedCounts[3]) {
    throw FormatException('단계별 문항 수 또는 OX 균형 오류: $unit');
  }
  return (
    ox: List.unmodifiable(ox),
    evidence: List.unmodifiable(categories['D']!),
    first: List.unmodifiable(categories['P1']!),
    second: List.unmodifiable(categories['P2']!),
  );
}

/// Preserve the authoring ID and original option order for wrong-note storage.
/// The display key and per-option feedback follow the same permutation.
AssessmentItem shuffledScience2Options(AssessmentItem item, Random random) {
  if (!item.id.startsWith('SCI2-') ||
      item.options.length < 2 ||
      item.correctOption == null ||
      item.optionFeedback.length != item.options.length) {
    return item;
  }
  final original = item.canonicalSource ?? item;
  final indexes = List<int>.generate(original.options.length, (i) => i)
    ..shuffle(random);
  return AssessmentItem(
    id: original.id,
    prompt: original.prompt,
    explanation: original.explanation,
    clauses: original.clauses,
    falseClause: original.falseClause,
    correction: original.correction,
    options: List.unmodifiable(indexes.map((i) => original.options[i])),
    correctOption: indexes.indexOf(original.correctOption!),
    material: original.material,
    wholeStatementOx: original.wholeStatementOx,
    optionFeedback: List.unmodifiable(indexes.map((i) => original.optionFeedback[i])),
    hint: original.hint,
    wideMaterial: original.wideMaterial,
    statementContext: original.statementContext,
    phraseChoices: original.phraseChoices,
    falsePhrase: original.falsePhrase,
    canonicalSource: original,
  );
}

class Science2AssessmentMenu extends StatelessWidget {
  const Science2AssessmentMenu({
    super.key,
    required this.title,
    required this.banks,
  });
  final String title;
  final Future<Science2Banks> banks;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('$title · 문제 연습')),
    body: SafeArea(
      child: FutureBuilder<Science2Banks>(
        future: banks,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('이 단원의 평가 자료를 열지 못했어요.'));
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final modes = [
            ('개념 OX', AssessmentMode.ox, data.ox),
            ('자료해석', AssessmentMode.practice1, data.evidence),
            ('실전문제 1', AssessmentMode.practice1, data.first),
            ('실전문제 2', AssessmentMode.practice2, data.second),
          ];
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final (label, mode, items) in modes)
                Card(
                  child: ListTile(
                    title: Text(label),
                    subtitle: Text('${items.length}문항'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      final random = Random();
                      final order = items.map((q) => shuffledScience2Options(q, random)).toList()
                        ..shuffle(random);
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => AssessmentScreen(
                            unit: title,
                            mode: mode,
                            items: order,
                            heading: label,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
