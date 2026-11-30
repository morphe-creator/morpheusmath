import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_math_distractors.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

bool _isNegativeChoice(String raw) => DuelMathDistractors.looksNegative(raw);

void main() {
  test('정답이 0 이상이고 allowNegative가 꺼지면 오답에 음수가 없다', () {
    for (final answer in const [
      '0',
      '1',
      '2',
      '4',
      '5',
      '12',
      '20',
      '3/4',
      '0.5',
    ]) {
      for (var seed = 0; seed < 80; seed++) {
        final picked = DuelMathDistractors.pick(
          answer,
          rng: Random(seed),
          allowNegative: false,
        );
        expect(picked, isNotNull, reason: '$answer seed $seed');
        expect(picked, hasLength(3), reason: '$answer seed $seed');
        expect(picked!.toSet(), hasLength(3), reason: '$answer $picked');
        expect(picked.contains(answer), isFalse);
        for (final d in picked) {
          expect(
            _isNegativeChoice(d),
            isFalse,
            reason: '정답 $answer 오답 $picked',
          );
        }
        if (RegExp(r'^-?\d+$').hasMatch(answer)) {
          for (final d in picked) {
            expect(
              RegExp(r'^-?\d+$').hasMatch(d),
              isTrue,
              reason: '정수 정답 $answer 인데 $d',
            );
          }
        }
        if (answer.contains('/')) {
          for (final d in picked) {
            expect(d.contains('/'), isTrue, reason: '분수 정답 $answer 인데 $d');
          }
        }
        if (answer.contains('.')) {
          for (final d in picked) {
            expect(d.contains('.'), isTrue, reason: '소수 정답 $answer 인데 $d');
          }
        }
      }
    }
  });

  test('초등 뺄셈·덧셈 단원은 음수를 가르치지 않는다', () {
    expect(DuelMathQuestionFactory.unitTeachesNegatives('sub_01'), isFalse);
    expect(DuelMathQuestionFactory.unitTeachesNegatives('add_01'), isFalse);
    expect(DuelMathQuestionFactory.unitTeachesNegatives('mul_02'), isFalse);
    expect(
      DuelMathQuestionFactory.allowsNegativeChoices('sub_01', '4'),
      isFalse,
    );
    expect(DuelMathQuestionFactory.unitTeachesNegatives('M-ADD-03'), isTrue);
    expect(
      DuelMathQuestionFactory.allowsNegativeChoices('M-ADD-03', '4'),
      isTrue,
    );
    expect(
      DuelMathQuestionFactory.allowsNegativeChoices('sub_01', '-4'),
      isTrue,
    );
  });

  test('초등기초 온라인 대전은 정답이 0 이상이면 음수 보기가 없고 4지선다가 고르다', () {
    final counts = List<int>.filled(4, 0);
    var total = 0;
    var medianLike = 0;
    for (var seed = 1; seed <= 40; seed++) {
      final qs = DuelOnlineBands.build(
        band: DuelOnlineBand.foundation,
        count: 20,
        seed: seed,
      );
      expect(qs, isNotEmpty, reason: 'seed $seed');
      for (final q in qs) {
        expect(q.options, hasLength(4), reason: q.prompt);
        expect(
          q.options.toSet(),
          hasLength(4),
          reason: '${q.prompt} ${q.options}',
        );
        expect(q.correctIndex, inInclusiveRange(0, 3));
        final correct = q.options[q.correctIndex];
        if (!_isNegativeChoice(correct)) {
          for (final o in q.options) {
            expect(
              _isNegativeChoice(o),
              isFalse,
              reason: '${q.prompt} => ${q.options}',
            );
          }
        }
        final nums = [
          for (final o in q.options) DuelMathDistractors.tryParseNumber(o),
        ];
        if (nums.every((n) => n != null)) {
          final values = [for (final n in nums) n!]..sort();
          final ans = DuelMathDistractors.tryParseNumber(correct)!;
          if (ans != values.first && ans != values.last) medianLike++;
        }
        counts[q.correctIndex]++;
        total++;
      }
    }
    expect(total, greaterThanOrEqualTo(200));
    for (var i = 0; i < 4; i++) {
      expect(
        counts[i] / total,
        inInclusiveRange(0.15, 0.35),
        reason: '정답 위치 $i: ${counts[i]}/$total',
      );
    }
    // 정답이 항상 가운데 값이 되면 안 된다.
    expect(medianLike, lessThan(total));
    expect(medianLike, greaterThan(0));
  });

  test('초등 뺄셈 단원만 모아도 빼기 기호가 있어도 음수 보기가 없다', () {
    var seen = 0;
    for (final id in const ['sub_01', 'sub_05', 'sub_10']) {
      for (var seed = 1; seed <= 8; seed++) {
        final qs = DuelQuestionFactory.build(
          subject: HomeworkSubject.math,
          stageIds: [id],
          count: 12,
          seed: seed,
        );
        expect(qs, isNotEmpty, reason: '$id seed $seed');
        for (final q in qs) {
          expect(q.options, hasLength(4));
          expect(q.options.toSet(), hasLength(4));
          final correct = q.options[q.correctIndex];
          if (!_isNegativeChoice(correct)) {
            for (final o in q.options) {
              expect(
                _isNegativeChoice(o),
                isFalse,
                reason: '$id ${q.prompt} => ${q.options}',
              );
            }
          }
          seen++;
        }
      }
    }
    expect(seen, greaterThan(20));
  });
}
