import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_notes_screen.dart';

void main() {
  test('개념어 페이지는 왼쪽 개념어와 오른쪽 설명을 대응해 구성한다', () {
    final unit = NonfictionCatalog.byId('PH-AN-05')!;
    final columns = nonfictionGlossaryColumns(unit.glossary);

    expect(columns.terms, contains('형상과 질료'));
    expect(columns.explanations, contains('무엇으로 이루어졌느냐'));
    expect(columns.terms, isNot(contains('왼쪽 이름은')));
    expect(columns.explanations, isNot(contains('왼쪽 이름은')));
  });
}
