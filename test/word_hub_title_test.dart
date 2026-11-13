import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('strip word examples and hub lines', () {
    expect(
      WordTheme.stripWordExamplesFromSubtitle('등위 접속사 (and/but/or등)'),
      '등위 접속사',
    );
    final t = WordTheme(
      id: 't',
      gradeBand: GradeBand.middle,
      nameKo: '접속사 1',
      nameEn: 'C1',
      words: const [],
      subtitleKo: '등위 접속사 (and/but/or등)',
    );
    expect(t.displayNameForHub('ko'), '접속사 1');
    expect(t.hubSubtitleForLocale('ko'), '등위 접속사');
    expect(t.displayNameWithSubtitle('ko'), '접속사 1 · 등위 접속사');
  });
}
