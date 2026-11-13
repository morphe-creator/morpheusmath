// M-QUAD-06 합차 인수분해 문제 은행 재생성
import 'dart:convert';
import 'dart:io';

import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';

void main() {
  final gen = MiddleEquationGenerator();
  final ps = gen.generate('M-QUAD-06', 50);
  final problems = [
    for (final p in ps)
      {
        'question': p.question,
        'answer': p.answer,
        'explanation': p.explanation,
      },
  ];
  final json = {
    'id': 'M-QUAD-06',
    'grade': 'middle',
    'title': '(a+b)(a−b)',
    'sGradeSeconds': 9.0,
    'gradeStepSeconds': 0.7,
    'defaultCount': 50,
    'answerPrefix': '',
    'symbols': ['x'],
    'problems': problems,
  };
  final enc = const JsonEncoder.withIndent('  ');
  File('assets/questions/middle/M-QUAD-06.json')
      .writeAsStringSync('${enc.convert(json)}\n');
  stdout.writeln('Wrote ${problems.length} problems for M-QUAD-06');

  // 9x²−9 형태 검증 샘플
  for (final p in ps) {
    if (p.question.contains('9x²-9=0') || p.question.contains('9x²-9')) {
      stdout.writeln('--- 9x²-9 sample ---');
      stdout.writeln(p.question);
      stdout.writeln('answer=${p.answer}');
      stdout.writeln(p.explanation);
      break;
    }
  }
  // 분수 계수 샘플
  for (final p in ps.skip(10)) {
    if (p.question.contains('/')) {
      stdout.writeln('--- frac sample (after #10) ---');
      stdout.writeln(p.question.split('\n').first);
      stdout.writeln('answer=${p.answer}');
      break;
    }
  }
}
