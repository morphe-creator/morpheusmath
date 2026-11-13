import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quadratic_problem_type_dialog.dart';

void main() {
  test('유형이 여러 개인 중등 이차함수 레벨은 유형 목록을 제공한다', () {
    final types = quadraticProblemTypesFor('M-FN-16');

    expect(types.length, greaterThan(1));
    expect(types.map((type) => type.id).toSet().length, types.length);
  });

  test('선택한 유형만 이차함수 문제로 생성된다', () {
    final generator = FunctionProblemGenerator();

    final focused = generator.generate(
      'M-FN-16',
      12,
      typeId: 'move',
    );

    expect(focused, isNotEmpty);
    expect(
      focused.every(
        (problem) => quadraticProblemTypeFor('M-FN-16', problem) == 'move',
      ),
      isTrue,
    );
  });

  test('그래프 조건으로 기본형을 구하는 유형이 생성된다', () {
    final generator = FunctionProblemGenerator();
    final focused = generator.generate(
      'M-FN-27',
      8,
      typeId: 'standard_form',
    );

    expect(focused, isNotEmpty);
    expect(
      focused.every(
        (problem) =>
            quadraticProblemTypeFor('M-FN-27', problem) == 'standard_form' &&
            problem.question.contains('기본형 y=ax²+bx+c'),
      ),
      isTrue,
    );
  });

  testWidgets('이차함수 유형 선택은 2열 팝업으로 열린다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showQuadraticProblemTypeDialog(
              context,
              levelId: 'M-FN-16',
            ),
            child: const Text('열기'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byKey(const ValueKey('quadratic-select-all')), findsOneWidget);
    expect(find.byKey(const ValueKey('quadratic-type-move')), findsOneWidget);
  });

  test('각 선택 유형은 해당 레벨의 생성 문제와 연결된다', () {
    final generator = FunctionProblemGenerator();

    for (final entry in <String, List<QuadraticProblemType>>{
      for (final levelId in [
        'M-FN-12',
        'M-FN-13',
        'M-FN-14',
        'M-FN-16',
        'M-FN-17',
        'M-FN-18',
        'M-FN-19',
        'M-FN-21',
        'M-FN-22',
        'M-FN-27',
        'M-FN-28',
        'M-FN-43',
        'M-FN-44',
        'M-FN-45',
        'M-FN-46',
      ])
        levelId: quadraticProblemTypesFor(levelId),
    }.entries) {
      for (final type in entry.value) {
        final problems = generator.generate(
          entry.key,
          4,
          typeId: type.id,
        );
        expect(problems, isNotEmpty, reason: '${entry.key}/${type.id}');
        expect(
          problems.every(
            (problem) =>
                quadraticProblemTypeFor(entry.key, problem) == type.id,
          ),
          isTrue,
          reason: '${entry.key}/${type.id} 분류 불일치',
        );
      }
    }
  });
}
