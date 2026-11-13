import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

List<String> _ids(String prefix, int from, int to) => [
      for (var i = from; i <= to; i++)
        '$prefix-${i.toString().padLeft(2, '0')}',
    ];

int _dualCount(List<String> pages) {
  var n = 0;
  for (final p in pages) {
    if (p.startsWith('__DIAGRAM:')) continue;
    n++;
  }
  return n;
}

void main() {
  final mul = _ids('M-MUL', 1, 12);
  final div = _ids('M-DIV', 1, 12);
  final exp = _ids('M-EXP', 1, 12);
  final poly = _ids('M-POLY', 12, 23);
  final divm = _ids('M-DIVM', 1, 29);
  final target = [...mul, ...div, ...exp, ...poly, ...divm];

  test('hasTheory인 MUL/DIV/EXP/POLY-12-23/DIVM 은 5+ dual', () {
    for (final id in target) {
      expect(MiddleNumberTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = MiddleNumberTheoryPages.pagesFor(id);
      expect(pages, isNotEmpty, reason: id);
      final dual = _dualCount(pages);
      expect(dual, greaterThanOrEqualTo(5), reason: '$id dual=$dual');
      for (final p in pages) {
        if (p.startsWith('__DIAGRAM:')) continue;
        expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
      }
    }
  });

  test('ADD-01 · SUB-01 회귀 5+ dual', () {
    for (final id in ['M-ADD-01', 'M-SUB-01']) {
      expect(MiddleNumberTheoryPages.hasTheory(id), isTrue, reason: id);
      final dual = _dualCount(MiddleNumberTheoryPages.pagesFor(id));
      expect(dual, greaterThanOrEqualTo(5), reason: '$id dual=$dual');
    }
  });

  test('두껍게 한 단원 본문에 캐럿 ^ 없음', () {
    for (final id in target) {
      final j = MiddleNumberTheoryPages.pagesFor(id).join('\n');
      expect(j.contains('^'), isFalse, reason: id);
    }
  });

  test('이미 두꺼운 DIV-01~04 키워드 유지', () {
    final d1 = MiddleNumberTheoryPages.pagesFor('M-DIV-01').join();
    expect(d1.contains('같은 부호') || d1.contains('부호가 같으면'), isTrue);
    expect(d1.contains('0으로'), isTrue);
    final d2 = MiddleNumberTheoryPages.pagesFor('M-DIV-02').join();
    expect(d2.contains('왼쪽부터'), isTrue);
  });
}
