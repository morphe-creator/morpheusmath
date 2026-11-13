import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';

void main() {
  const sharedTerms = ['구', '절', '완전한 절', '수식어구', '준동사'];

  test('수식어구 라인 탭 범위와 공통 용어 ID가 같다', () {
    final slice = GrammarMapTab.modifiers.slice(grammarBasicUnit1Levels);
    expect(slice, isNotEmpty);
    expect(slice.first.id, 'E-GR-D-52-T');
    expect(slice.last.id, 'E-GR-D-53C-P');
    for (final level in slice) {
      expect(isModifierLineLevelId(level.id), isTrue, reason: level.id);
    }
    expect(isModifierLineLevelId('E-GR-D-51-T'), isFalse);
    expect(isModifierLineLevelId('E-GR-D-54-T'), isFalse);
    expect(isModifierLineLevelId('E-GR-B-17-T'), isFalse);
  });

  test('수식어구 라인은 구·절·완전한 절을 용어정리 앞에 둔다', () {
    final samples = [
      'E-GR-D-52-T',
      'E-GR-D-52-P',
      'E-GR-D-52E-T',
      'E-GR-D-52J-T',
      'E-GR-D-52R-T',
      'E-GR-D-52V-T',
      'E-GR-D-53C-T',
    ];
    for (final id in samples) {
      final terms = glossaryFor(id).map((e) => e.term).toList();
      expect(terms.take(sharedTerms.length), sharedTerms, reason: id);
      for (final term in sharedTerms) {
        expect(terms.where((t) => t == term).length, 1, reason: '$id $term');
      }
    }
  });

  test('분사구문1은 단원이 정의한 완전한 절 뜻을 유지한다', () {
    final complete = glossaryFor('E-GR-D-52R-T')
        .firstWhere((e) => e.term == '완전한 절');
    expect(complete.definition.contains('I walked home'), isTrue);
  });

  test('뼈대·응용 탭은 수식어구 공통 용어를 앞에 붙이지 않는다', () {
    expect(
      glossaryFor('E-GR-D-51-T').first.term,
      isNot('구'),
    );
    expect(
      glossaryFor('E-GR-D-54-T').map((e) => e.term).toList(),
      isNot(contains('구')),
    );
  });
}
