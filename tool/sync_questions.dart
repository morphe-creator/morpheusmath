// ignore_for_file: avoid_print
// md → json 변환 (Single Source of Truth: md)
// 사용: dart run tool/sync_questions.dart
//
// md 위치: assets/questions/{middle,high}/md/*.md
// json 출력: assets/questions/{middle,high}/{ID}.json

import 'dart:convert';
import 'dart:io';

void main() {
  var converted = 0;
  for (final grade in ['middle', 'high']) {
    converted += _convertDirectory(grade);
  }
  print('\n완료: $converted개 레벨 변환');
}

int _convertDirectory(String grade) {
  final mdDir = Directory('assets/questions/$grade/md');
  final outDir = Directory('assets/questions/$grade');
  if (!mdDir.existsSync()) {
    print('md 디렉터리 없음: ${mdDir.path}');
    return 0;
  }
  outDir.createSync(recursive: true);

  var converted = 0;
  for (final file in mdDir.listSync().whereType<File>()) {
    if (!file.path.endsWith('.md')) continue;
    final name = file.uri.pathSegments.last;
    if (name.startsWith('_')) continue;

    final json = _parseMd(file.readAsStringSync(), grade);
    if (json == null) {
      print('건너뜀 (파싱 실패): ${file.path}');
      continue;
    }

    final id = json['id'] as String;
    final out = File('${outDir.path}/$id.json');
    out.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));

    final count = (json['problems'] as List).length;
    print('✓ $id.json ($count문항)');
    if (count < 20) {
      print('  ⚠ 권장 20문항 이상 (현재 $count)');
    }
    converted++;
  }
  return converted;
}

Map<String, dynamic>? _parseMd(String content, String defaultGrade) {
  final idMatch = RegExp(
    r'^##\s+((?:M|H)-[A-Z0-9-]+)',
    multiLine: true,
  ).firstMatch(content);
  if (idMatch == null) return null;
  final id = idMatch.group(1)!;

  var grade = defaultGrade;
  final gradeMatch = RegExp(r'grade:\s*(\w+)').firstMatch(content);
  if (gradeMatch != null) grade = gradeMatch.group(1)!;

  double sTime = 6;
  final sMatch = RegExp(r's_time:\s*([\d.]+)').firstMatch(content);
  if (sMatch != null) sTime = double.parse(sMatch.group(1)!);

  double step = 0.5;
  final stepMatch = RegExp(r'step:\s*([\d.]+)').firstMatch(content);
  if (stepMatch != null) step = double.parse(stepMatch.group(1)!);

  var defaultCount = 20;
  final countMatch = RegExp(r'count:\s*(\d+)').firstMatch(content);
  if (countMatch != null) defaultCount = int.parse(countMatch.group(1)!);

  var answerPrefix = 'x=';
  final prefixMatch = RegExp(r'answer_prefix:\s*(\S+)').firstMatch(content);
  if (prefixMatch != null) {
    final raw = prefixMatch.group(1)!;
    if (raw == 'none' || raw == '-') {
      answerPrefix = '';
    } else {
      answerPrefix = raw;
    }
  }

  final symbols = <String>['x'];
  final symMatch = RegExp(r'symbols:\s*\[([^\]]*)\]').firstMatch(content);
  if (symMatch != null) {
    symbols
      ..clear()
      ..addAll(
        symMatch
            .group(1)!
            .split(',')
            .map((s) => s.trim().replaceAll("'", '').replaceAll('"', ''))
            .where((s) => s.isNotEmpty),
      );
  }
  if (answerPrefix.isEmpty && symbols.length == 1 && symbols.first == 'x') {
    symbols.clear();
  }

  final problems = <Map<String, dynamic>>[];
  final blocks = content.split(RegExp(r'###\s+문제\s+\d+'));
  for (var i = 1; i < blocks.length; i++) {
    final block = blocks[i];
    final explMatch = RegExp(r'###\s+해설\s+\d+').firstMatch(block);
    if (explMatch == null) continue;

    final hintMatch = RegExp(r'###\s+힌트\s+\d+').firstMatch(block);
    final explStart = explMatch.start;

    String question;
    String? hint;
    if (hintMatch != null && hintMatch.start < explStart) {
      question = block.substring(0, hintMatch.start).trim();
      hint = block.substring(hintMatch.end, explStart).trim();
      if (hint.isEmpty) hint = null;
    } else {
      question = block.substring(0, explStart).trim();
    }

    final explanationBlock =
        block.substring(explStart).replaceFirst(RegExp(r'###\s+해설\s+\d+'), '').trim();
    final explanation = explanationBlock;
    final firstLine = explanationBlock.split('\n').first.trim();

    var answer = _extractAnswerFromExplanation(firstLine);

    if (answer.isEmpty) {
      final ansMatch =
          RegExp(r'answer:\s*(.+)$', multiLine: true).firstMatch(block);
      if (ansMatch != null) answer = ansMatch.group(1)!.trim();
    }

    if (question.isEmpty || answer.isEmpty) continue;
    final item = <String, dynamic>{
      'question': question,
      'answer': answer,
      'explanation': explanation,
    };
    if (hint != null) item['hint'] = hint;
    problems.add(item);
  }

  if (problems.isEmpty) return null;

  return {
    'id': id,
    'grade': grade,
    'sGradeSeconds': sTime,
    'gradeStepSeconds': step,
    'defaultCount': defaultCount,
    'answerPrefix': answerPrefix,
    'symbols': symbols,
    'problems': problems,
  };
}

String _extractAnswerFromExplanation(String explanation) {
  final trimmed = explanation.trim();
  if (trimmed.isEmpty) return '';

  final segments = trimmed
      .split(RegExp(r'→|->'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (segments.isEmpty) return '';
  return segments.last;
}
