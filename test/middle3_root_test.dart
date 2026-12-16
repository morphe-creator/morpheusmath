import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid3_unit_checks.dart';

// 중3 제곱근과 실수: 화면 글의 수식만 읽어 값을 다시 계산해 정답을 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-root',
    title: '제곱근과 실수',
    treeIds: const ['중3-제곱근-01', '중3-제곱근-02', '중3-제곱근-03', '중3-제곱근-04'],
    appliedId: '중3-제곱근-응용',
    codes: const ['9수01-07', '9수01-08', '9수01-09'],
    legacy: const {'M-IRR-02', 'M-IRR-14', 'M-IRR-01', 'M-IRR-08', 'M-IRR-09', 'M-IRR-10', 'M-IRR-11', 'M-IRR-12', 'M-IRR-13'},
    prereqLabels: const ['중2 피타고라스 정리', '중2 유리수와 순환소수'],
    internalCode: 'M3-ROOT',
  );

  test('제곱근 읽기: 「루트」 「플러스마이너스」 「a 루트 b」 「2분의 루트 3」', () {
    expect(elemSpeechText('±√{7}'), '플러스마이너스 루트 7');
    expect(elemSpeechText('2√{3}이에요'), '2 루트 3이에요');
    expect(elemSpeechText('{√{3}/2}'), '2분의 루트 3');
    expect(elemSpeechText('√{{2/3}}'), '루트 3분의 2');
    expect(elemSpeechText('(√{3})^{2} = 3'), '루트 3의 제곱은 3');
    expect(elemSpeechText('a√{b}'), '에이 루트 비');
    expect(elemSpeechText('−√{5}와 √{5}'), '마이너스 루트 5와 루트 5');
  });
}
