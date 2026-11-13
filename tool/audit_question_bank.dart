// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

void main() {
  final roots = [
    Directory('assets/questions/middle'),
    Directory('assets/questions/high'),
  ];
  final issues = <String>[];
  for (final root in roots) {
    if (!root.existsSync()) continue;
    final files =
        root
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      _auditFile(file, issues);
    }
  }

  if (issues.isEmpty) {
    print('question bank audit ok');
    return;
  }
  for (final issue in issues) {
    print(issue);
  }
  exitCode = 1;
}

void _auditFile(File file, List<String> issues) {
  final raw = file.readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final id = json['id']?.toString() ?? file.uri.pathSegments.last;
  final problems = json['problems'];
  if (problems is! List) {
    issues.add('$id: problems is not a list');
    return;
  }
  final defaultCount = json['defaultCount'];
  if (defaultCount is int && problems.length < defaultCount) {
    issues.add('$id: ${problems.length} problems < defaultCount $defaultCount');
  }
  if (problems.length < 20) {
    issues.add('$id: only ${problems.length} problems');
  }

  final seenQuestions = <String>{};
  var uniqueQuestionCount = 0;
  for (var i = 0; i < problems.length; i++) {
    final problem = problems[i];
    if (problem is! Map<String, dynamic>) {
      issues.add('$id[$i]: problem is not an object');
      continue;
    }
    final question = problem['question']?.toString().trim() ?? '';
    final answer = problem['answer']?.toString().trim() ?? '';
    final explanation = problem['explanation']?.toString().trim() ?? '';
    if (question.isEmpty) issues.add('$id[$i]: empty question');
    if (answer.isEmpty) issues.add('$id[$i]: empty answer');
    if (explanation.isEmpty) issues.add('$id[$i]: empty explanation');
    if (question.contains('정답:')) {
      issues.add('$id[$i]: question contains answer marker');
    }
    if (seenQuestions.add(question)) uniqueQuestionCount++;
  }

  final isHighGeneratedBank =
      id.startsWith('H-PE-') ||
      (id.startsWith('H-PR-') &&
          int.tryParse(id.split('-').last) != null &&
          int.parse(id.split('-').last) >= 6);
  final expectedSessionCount = isHighGeneratedBank
      ? 10
      : defaultCount is int
      ? defaultCount
      : 20;
  final minUnique = (expectedSessionCount * 0.75).ceil();
  if (uniqueQuestionCount < minUnique) {
    issues.add(
      '$id: too few unique questions ($uniqueQuestionCount/${problems.length}, expected at least $minUnique)',
    );
  }
}
