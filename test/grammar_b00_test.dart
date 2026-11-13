import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('00 문법이란이 개정최종본 제목과 용어를 쓴다', () {
    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-00-T');
    expect(theory.unitIndex, 0);
    expect(theory.titleKo, '00 문법이란');
    expect(theory.subtitleKo, '해석의 지도 · 핵심문장과 추가 정보');
    expect(glossaryFor('E-GR-B-00-T'), isNotEmpty);
    final pages = theoryPagesFor('E-GR-B-00-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.any((page) => page.title.contains('추가 정보')), isTrue);
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('The door opens'))),
      isTrue,
    );
  });

  test('00 작문은 최종본 10문항이다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-00-P'), isTrue);
    final bank = practiceBankFor('E-GR-B-00-P');
    expect(bank.length, 10);
    expect(bank.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'Birds fly in the sky'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The door opens'),
      isTrue,
    );
    expect(samplePracticeFor('E-GR-B-00-P'), isNotEmpty);
  });
}
