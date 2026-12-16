// 기존 수학학습소(H-FN) · 그래프 연구소 정비 확인.
// - el45: y = 2^(x−1) + 1 은 오른쪽으로 1
// - H-FN-05: q만 → p만 → 함께 → 표준형 순서
// - H-FN-19: 6항목 한 카드를 네 카드로 나눔
// - 그래프 연구소: 유리함수 연구소는 기본형 y = a/x로 열림
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_rational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';

int _at(List<String> pages, String needle) {
  final i = pages.indexWhere((p) => p.contains(needle));
  expect(i, greaterThanOrEqualTo(0), reason: needle);
  return i;
}

void main() {
  test('el45 예제: 2의 (x−1)제곱 + 1은 오른쪽으로 1', () {
    final text = HighFunctionTheoryPages.pagesFor('H-FN-45').join('\n');
    expect(text.contains('왼쪽으로 1·위로 1'), isFalse);
    expect(text.contains('오른쪽으로 1·위로 1'), isTrue);
  });

  test('H-FN-05 평행이동: q만 → p만 → 함께 → 표준형, 그림은 하나', () {
    final pages = HighRationalTheoryPages.pages(5);
    final q = _at(pages, '【1. 위로 1】');
    final p = _at(pages, '【1. 오른쪽으로 2】');
    final both = _at(pages, '【1. 평행이동】');
    final std = _at(pages, '【1. 표준형】');
    expect(q < p && p < both && both < std, isTrue, reason: '$q $p $both $std');
    expect(pages.where((e) => e.startsWith('__DIAGRAM:')).length, 1);
  });

  test('H-FN-19: 구조 → 바깥 α → 안쪽 a → 평행이동 → 네 방향 순서로 한 카드에 하나씩', () {
    final pages = HighFunctionTheoryPages.pagesFor('H-FN-19');
    final order = [
      _at(pages, '【1. 기본 구조】'),
      _at(pages, '【2. 바깥 계수 α】'),
      _at(pages, '【3. 안쪽 계수 a】'),
      _at(pages, '【4. 평행이동 p, q】'),
      _at(pages, '【5. 네 방향 정리】'),
      _at(pages, '【6. 예제】'),
      _at(pages, '【7. 일차식을 묶어서 시작점 찾기】'),
    ];
    for (var i = 1; i < order.length; i++) {
      expect(order[i] > order[i - 1], isTrue, reason: '$order');
    }
    final first = pages[order[0]];
    expect(first.contains('x축에 대하여'), isFalse, reason: '첫 카드에는 α의 규칙이 없다');
    expect(first.contains('y축에 대하여'), isFalse, reason: '첫 카드에는 a의 규칙이 없다');
    expect(pages[order[1]].contains('y축에 대하여'), isFalse, reason: 'α 카드에 a 규칙이 섞이지 않는다');
    expect(pages[order[2]].contains('x축에 대하여'), isFalse, reason: 'a 카드에 α 규칙이 섞이지 않는다');
  });

  test('그래프 연구소: 유리함수 연구소는 기본형 y = a/x 로 열린다', () {
    final p = graphLabOpening(GraphLabKind.rational);
    expect(p.rationalShape, RationalShape.basic);
    expect(p.equation(GraphLabKind.rational), 'y = 1/x');
    expect(graphLabForm(GraphLabKind.rational, p), 'y = a/x');
    expect(graphLabOpening(GraphLabKind.radical).radicalShape, RadicalShape.start);
  });
}
