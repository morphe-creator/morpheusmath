import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/times_table_config.dart';

class DivisionProblemGenerator {
  DivisionProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final problems = <MathProblem>[];
    final table = int.tryParse(levelId.replaceFirst('div_', ''));
    if (table != null &&
        table >= TimesTableConfig.minTable &&
        table <= TimesTableConfig.maxTable) {
      final maxQuotient = TimesTableConfig.multiplierCount(table);
      var pending = <int>[];
      var lastQuotient = 0;
      while (problems.length < count) {
        if (pending.isEmpty) {
          pending = List.generate(maxQuotient, (index) => index + 1)
            ..shuffle(_random);
          if (pending.length > 1 && pending.first == lastQuotient) {
            final swap = pending[0];
            pending[0] = pending[1];
            pending[1] = swap;
          }
        }
        final quotient = pending.removeAt(0);
        final dividend = table * quotient;
        problems.add(
          MathProblem(
            question: '$dividend ÷ $table = ',
            answer: '$quotient',
            explanation: '$table × $quotient = $dividend',
          ),
        );
        lastQuotient = quotient;
      }
      return problems;
    }

    String? lastQuestion;
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final problem = _generateOne(levelId);
      if (problem == null || problem.question == lastQuestion) continue;
      problems.add(problem);
      lastQuestion = problem.question;
    }
    return problems;
  }

  MathProblem? _generateOne(String levelId) {
    if (levelId.startsWith('div_adv_')) {
      return switch (levelId) {
        'div_adv_01' => _twoByOne(exact: true),
        'div_adv_02' => _twoByOne(exact: false),
        'div_adv_03' => _threeByOne(exact: true),
        'div_adv_04' => _threeByOne(exact: false),
        _ => null,
      };
    }

    final table = int.tryParse(levelId.replaceFirst('div_', ''));
    if (table == null ||
        table < TimesTableConfig.minTable ||
        table > TimesTableConfig.maxTable) {
      return null;
    }
    return _tableDivision(table);
  }

  MathProblem _tableDivision(int table) {
    final maxQuotient = TimesTableConfig.multiplierCount(table);
    final quotient = _random.nextInt(maxQuotient) + 1;
    final dividend = table * quotient;
    return MathProblem(
      question: '$dividend ÷ $table = ',
      answer: '$quotient',
      explanation: '$table × $quotient = $dividend',
    );
  }

  MathProblem _twoByOne({required bool exact}) {
    final divisor = _random.nextInt(8) + 2;
    final maxQuotient = 99 ~/ divisor;
    final quotient = _random.nextInt(maxQuotient - 1) + 2;
    final remainder = exact ? 0 : _random.nextInt(divisor - 1) + 1;
    final dividend = divisor * quotient + remainder;
    if (dividend < 10 || dividend > 99) return _twoByOne(exact: exact);
    if (exact) {
      return MathProblem(
        question: '$dividend ÷ $divisor = ',
        answer: '$quotient',
        explanation: '$divisor × $quotient = $dividend',
      );
    }
    final q = dividend ~/ divisor;
    final r = dividend % divisor;
    return MathProblem(
      question: '$dividend ÷ $divisor = ',
      answer: '${q}R$r',
      explanation: '$divisor × $q + $r = $dividend',
      symbols: const ['R'],
    );
  }

  MathProblem _threeByOne({required bool exact}) {
    final divisor = _random.nextInt(8) + 2;
    final maxQuotient = 999 ~/ divisor;
    final quotient = _random.nextInt(maxQuotient - 9) + 10;
    final remainder = exact ? 0 : _random.nextInt(divisor - 1) + 1;
    final dividend = divisor * quotient + remainder;
    if (dividend < 100 || dividend > 999) return _threeByOne(exact: exact);
    if (exact) {
      return MathProblem(
        question: '$dividend ÷ $divisor = ',
        answer: '$quotient',
        explanation: '$divisor × $quotient = $dividend',
      );
    }
    final q = dividend ~/ divisor;
    final r = dividend % divisor;
    return MathProblem(
      question: '$dividend ÷ $divisor = ',
      answer: '${q}R$r',
      explanation: '$divisor × $q + $r = $dividend',
      symbols: const ['R'],
    );
  }
}
