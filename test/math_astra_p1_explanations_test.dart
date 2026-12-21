import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

String _normalized(String text) => text.replaceAll('\r\n', '\n').trimRight();

ElemTree _tree(int grade, String id) => ElemCourses.forGrade(
  grade,
)!.units.expand((unit) => unit.allTrees).singleWhere((tree) => tree.id == id);

String _spoken(String tree) => ElemConceptBook.mustScreens(tree)
    .map((screen) => screen.lessonPlan)
    .whereType<ElemLessonPlan>()
    .first
    .steps
    .expand((step) => step.beats)
    .map((beat) => beat.speech)
    .join('\n');

void main() {
  const units = [
    'g3-addsub',
    'g3-picgraph',
    'g4-fracadd',
    'g5-round',
    'm2-fneq',
    'm2-prob',
    'h3-comb',
  ];
  for (final id in units) {
    test('$id: author, asset and app-compiled manuscript agree', () {
      final author = File('docs/elementary_concepts/$id.md').readAsStringSync();
      final asset = File(
        'assets/elementary_concepts/$id.md',
      ).readAsStringSync();
      expect(_normalized(asset), _normalized(author));
      expect(_normalized(elemConceptSources[id]!), _normalized(author));
    });
  }

  test('초등 런타임 설명: 자리올림과 범례, 분모와 자연수 범위', () {
    expect(_tree(3, '초3-덧뺄-01').summary, contains('10 이상'));
    expect(_spoken('초3-덧뺄-01'), contains('딱 10이어도 0을 쓰고 1을 올려요'));
    expect(_spoken('초3-그림그래프-01'), contains('큰 그림 1개는 10명'));
    expect(_spoken('초4-분수덧뺄-01'), contains('한 조각은 한 판의 {1/8}'));
    expect(_spoken('초4-분수덧뺄-01'), contains('{9/6}은 가분수'));
    expect(_spoken('초5-어림-01'), contains('자연수 중에서 10 이상 15 미만'));
    expect(_spoken('초5-어림-01'), contains('10.5도 범위에는 들어가지만'));
  });

  test('중등 런타임 설명: 직선의 세 경우와 곱셈에 필요한 조건', () {
    final line = _tree(8, '중2-함수방정식-01').summary;
    for (final phrase in ['동시에 0이 아니면', '일차함수', '수평선', '수직선']) {
      expect(line, contains(phrase));
    }
    expect(_spoken('중2-함수방정식-01'), contains('상수함수라서 수평선'));
    expect(_spoken('중2-함수방정식-01'), contains('그래프는 y축에 평행한 수직선'));
    expect(_tree(8, '중2-확률-01').summary, contains('n가지씩이면 m × n'));
    expect(_spoken('중2-확률-01'), contains('2 + 3 = 5'));
  });

  test('고등 런타임 설명: 번호 좌석과 회전으로 같은 배열을 구분', () {
    final text = _spoken('고3-경우-01');
    expect(_tree(12, '고3-경우-01').summary, contains('번호가 있는 좌석은 n!'));
    expect(text, contains('번호 없는 원탁이면 {4!/4} = 6가지'));
    expect(text, contains('4! = 24가지'));
    expect(text, contains('왼쪽 자리와 오른쪽 자리'));
    expect(text, contains('서로 다른 5색을 각 면에 한 번씩'));
  });
}
