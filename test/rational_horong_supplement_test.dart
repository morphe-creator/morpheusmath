import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/rational_horong_supplement.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/solution_hint_popup.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

List<String> opts(MathProblem p) => RegExp(
  r'^\d+\. (.*)$',
  multiLine: true,
).allMatches(p.question).map((m) => m[1]!).toList();
int num(String s) =>
    int.parse(s.replaceAll(' ', '').replaceAll('−', '-').replaceAll('+', ''));
void main() {
  test('48 input sets per level: independently substitute each option', () {
    final re = RegExp(r'y = (−?\d+)/\(x ([+−] \d+)\) ([+−] \d+)');
    final line = RegExp(r'직선 y = x ([+−] \d+)');
    const known = [3, 5, '±6'];
    final rng = Random(65);
    var set = 0;
    for (final id in rationalSupplementIds) {
      final stems = <String>{};
      for (var i = 0; i < 48; i++) {
        final prob = rationalSupplement(id, i, rng);
        final stem = prob.question.split('\n(답:').first;
        stems.add(stem);
        final hit = re.firstMatch(stem)!;
        final a = num(hit[1]!), p = -num(hit[2]!), q = num(hit[3]!);
        final options = opts(prob);
        expect(options.toSet(), hasLength(5));
        final right = options[int.parse(prob.answer) - 1];
        if (i == 0) expect(right, '${known[set]}');
        bool valid(String option) {
          if (id == 'H-FN-50') {
            final b = num(option.substring(1));
            return b * b + 4 * a == 0 && a != 0;
          }
          final x = num(option);
          if (x == p) return false;
          if (id == 'H-FN-49') {
            final y = num(RegExp(r'수평선 y = (−?\d+)').firstMatch(stem)![1]!);
            return a == (y - q) * (x - p);
          }
          final l = num(line.firstMatch(stem)?[1] ?? '0');
          final given = num(RegExp(r'x좌표가 (−?\d+)').firstMatch(stem)![1]!);
          expect(a, (given + l - q) * (given - p));
          return x != given && a == (x + l - q) * (x - p);
        }

        expect(options.where(valid), [right], reason: stem);
        expect(
          parseHorongHint(
            solutionHintForProblem(
              problem: prob,
              levelId: id,
              problemIndex: 15,
            ),
          ),
          hasLength(4),
        );
      }
      expect(stems.length, greaterThanOrEqualTo(30), reason: id);
      debugPrint('$id unique-stems=${stems.length}');
      set++;
    }
  });

  test('live generator retains older problems and mixes in new type', () {
    for (final id in rationalSupplementIds) {
      final problems = HighFunctionProblemGenerator(
        random: Random(17),
      ).generate(id, 20);
      expect(problems, hasLength(20));
      expect(parseHorongHint(problems.first.hint), isNull);
      expect(
        problems.where((p) => parseHorongHint(p.hint) != null),
        hasLength(greaterThanOrEqualTo(3)),
      );
    }
  });

  testWidgets('호롱이 질문에서 원할 때만 기존 방법의 한계와 풀이 공개', (tester) async {
    var closed = false;
    final p = rationalSupplement('H-FN-10', 0, Random(2));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SolutionHintPopup(
            text: p.hint!,
            onDismiss: () => closed = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Finder at(int n) => find.byKey(ValueKey('horong-guide-step-$n'));
    expect(at(0), findsOneWidget);
    expect(at(3), findsNothing);
    for (final (label, n) in [
      ('궁금해요', 1),
      ('첫 단계 보기', 2),
      ('풀이 끝까지 보기', 3),
      ('이전 설명', 2),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(at(n), findsOneWidget);
      expect(closed, isFalse);
    }
    await tester.tap(find.text('직접 풀기'));
    expect(closed, isTrue);
  });
}
