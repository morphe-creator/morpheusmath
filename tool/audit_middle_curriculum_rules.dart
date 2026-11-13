// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

void main() {
  final issues = <String>[];
  final dir = Directory('assets/questions/middle');
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final id = json['id']?.toString() ?? file.uri.pathSegments.last;
    final problems = (json['problems'] as List?) ?? const [];
    if (!_isPrincipleException(id) && problems.length < 50) {
      issues.add('$id: ${problems.length} problems, expected 50~100');
    }
  }

  if (issues.isEmpty) {
    print('middle curriculum rule audit ok');
    return;
  }
  for (final issue in issues) {
    print(issue);
  }
  exitCode = 1;
}

bool _isPrincipleException(String id) {
  // These levels ask a small fixed set of definitions/properties rather than
  // calculation variants. They still need enough variety for a normal session,
  // which is covered by audit_question_bank.dart.
  return id == 'M-INEQ-01' ||
      id == 'M-INEQ-02' ||
      id == 'M-INEQ-12' ||
      id == 'M-INEQ-13' ||
      id == 'M-QUAD-01';
}
