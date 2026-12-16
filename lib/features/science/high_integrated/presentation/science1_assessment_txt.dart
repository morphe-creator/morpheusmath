import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'science_assessment_menu.dart';
import 'force_time_graph.dart';

const science1AssessmentAsset =
    'docs/science_concepts/sci1_final/SCI1_assessments.txt';

Future<Map<String, ScienceUnitAssessment>> loadScience1AssessmentBanks(
  AssetBundle bundle,
) async {
  try {
    return parseScience1AssessmentBanks(
      await bundle.loadString(science1AssessmentAsset),
      onInvalid: (message) => debugPrint(message),
    );
  } on FlutterError catch (e) {
    debugPrint('통합과학1 평가 자료를 불러오지 못함: $e');
    return const {};
  }
}

Map<String, ScienceUnitAssessment> parseScience1AssessmentBanks(
  String source, {
  void Function(String)? onInvalid,
}) {
  final raw = source.replaceFirst('\uFEFF', '');
  final result = <String, ScienceUnitAssessment>{};
  for (final block in raw.split(RegExp(r'(?=^@\d{2}\|)', multiLine: true))) {
    final lines = block
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('#'))
        .toList();
    if (lines.isEmpty) continue;
    try {
      final header = lines.first.split('|');
      final n = header.length == 2 && header[0].startsWith('@')
          ? int.tryParse(header[0].substring(1))
          : null;
      if (n == null || n < 1 || n > 25 || header[1].isEmpty) {
        throw const FormatException('차시 머리말 오류');
      }
      final id = 'SCI1-${n.toString().padLeft(2, '0')}';
      if (result.containsKey(id)) throw FormatException('중복 차시 $id');
      result[id] = _parseChapter(id, header[1], lines.skip(1));
    } on FormatException catch (e) {
      if (onInvalid == null) rethrow;
      onInvalid('평가 자료 제외(${lines.first}): ${e.message}');
    }
  }
  return Map.unmodifiable(result);
}

ScienceUnitAssessment _parseChapter(
  String id,
  String name,
  Iterable<String> lines,
) {
  final ox = <AssessmentItem>[];
  final stages = <List<AssessmentItem>>[];
  final materials = <String>{};
  var title = '';
  var stage = 0;
  var rows = <(String, String)>[];
  var questions = <List<String>>[];
  var graphs = <ForceTimeSeries>[];
  void closeStage() {
    if (stage == 0) return;
    final validCards =
        graphs.isEmpty &&
        rows.length == 5 &&
        rows.map((r) => r.$1).toSet().length == rows.length;
    final validGraphs =
        rows.isEmpty &&
        graphs.isNotEmpty &&
        graphs.length <= 5 &&
        graphs.map((g) => g.label).toSet().length == graphs.length &&
        questions.every((q) => q.first == 'm');
    if ((!validCards && !validGraphs) ||
        (questions.length < 5 || questions.length > 7) ||
        !materials.add(title)) {
      throw const FormatException('단계마다 자료 카드 또는 그래프와 문항 5개가 필요합니다.');
    }
    final data = List<(String, String)>.unmodifiable(rows);
    final traces = List<ForceTimeSeries>.unmodifiable(graphs);
    final heading = '자료 $stage · $title';
    final generated = <AssessmentItem>[];
    for (final q in questions) {
      final key = '$id-P$stage-${generated.length + 1}';
      final List<String> options;
      final int answer;
      if (q[0] == 'q' && q.length == 4) {
        options = data.map((e) => '기록 ${e.$1}').toList()
          ..shuffle(
            Random(
              key.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff),
            ),
          );
        answer = options.indexOf('기록 ${q[2]}');
      } else if (q[0] == 'm' && q.length == 9) {
        options = q.sublist(3, 8);
        answer = (int.tryParse(q[2]) ?? 0) - 1;
      } else {
        throw FormatException('실전 문제 형식 오류: ${q[1]}');
      }
      if (answer < 0 ||
          answer >= options.length ||
          options.toSet().length != 5) {
        throw FormatException('정답/보기 오류: ${q[1]}');
      }
      generated.add(
        AssessmentItem(
          id: key,
          prompt: q[1],
          options: List.unmodifiable(options),
          correctOption: answer,
          explanation: q.last,
          wideMaterial: traces.isNotEmpty,
          material: (_) => traces.isEmpty
              ? ScienceEvidenceCards(title: heading, cards: data)
              : ForceTimeGraphSet(title: heading, series: traces),
        ),
      );
    }
    if (generated.map((item) => item.prompt).toSet().length != generated.length) {
      throw const FormatException('실전 중복 질문');
    }
    stages.add(List.unmodifiable(generated));
  }

  for (final line in lines) {
    final p = line.split('|').map((s) => s.trim()).toList();
    if (p.any((s) => s.isEmpty)) throw FormatException('빈 항목: $line');
    final kind = p.first;
    final incorrect = const {'x': 1, 'x0': 0, 'x2': 2}[kind];
    if ((kind == '@1' || kind == '@2') && p.length == 2) {
      final next = int.parse(kind.substring(1));
      if (next != stage + 1) throw const FormatException('실전 단계 순서 오류');
      closeStage();
      stage = next;
      title = p[1];
      rows = [];
      questions = [];
      graphs = [];
    } else if (stage == 0 &&
        (kind == 'o' && p.length == 3 ||
            incorrect != null && (p.length == 4 || p.length == 5))) {
      final clauses = p[1].split('~').map((v) => v.trim()).toList();
      if (incorrect != null && clauses.length != 3) {
        throw const FormatException('X 구절은 3개가 필요합니다.');
      }
      if (clauses.any((x) => x.isEmpty)) throw const FormatException('빈 구절');
      final prompt = clauses.join(' ');
      if (kind == 'o' && clauses.length == 1) {
        final words = prompt.split(' ');
        if (words.length < 3) throw const FormatException('O 구절을 나눌 수 없습니다.');
        final a = words.length ~/ 3;
        final b = words.length * 2 ~/ 3;
        clauses
          ..clear()
          ..addAll([
            words.take(a).join(' '),
            words.sublist(a, b).join(' '),
            words.skip(b).join(' '),
          ]);
      }
      ox.add(
        AssessmentItem(
          id: '$id-OX-${ox.length + 1}',
          prompt: prompt,
          clauses: List.unmodifiable(clauses),
          falseClause: incorrect,
          correction: incorrect != null ? p[2] : null,
          explanation: incorrect == null ? p[2] : p[3],
          statementContext: p.length == 5 ? p[4] : null,
        ),
      );
    } else if (stage > 0 && kind == 'g' && p.length == 3) {
      graphs.add(ForceTimeSeries.parse(p[1], p[2]));
    } else if (stage > 0 && kind == 'd' && p.length == 3) {
      rows.add((p[1], p[2]));
    } else if (stage > 0 && (kind == 'q' || kind == 'm') && p.length > 1) {
      questions.add(p);
    } else {
      throw FormatException('알 수 없는 행: $line');
    }
  }
  closeStage();
  if (stages.length != 2 ||
      ox.where((q) => q.isTrue).length < 5 ||
      ox.where((q) => !q.isTrue).length < 5 ||
      ox.map((q) => q.prompt).toSet().length != ox.length) {
    throw const FormatException('차시에는 O·X 각 5개와 실전 1·2가 필요합니다.');
  }
  return ScienceUnitAssessment(
    title: name,
    caption: '정답을 고르기 전에 자료의 조건과 근거를 먼저 확인해요.',
    ox: List.unmodifiable(ox),
    one: stages[0],
    two: stages[1],
  );
}
