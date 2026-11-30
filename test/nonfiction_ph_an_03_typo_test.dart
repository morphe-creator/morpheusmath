import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';

void main() {
  test('PH-AN-03 지문의 「말을 잘 하는」 띄어쓰기를 고쳤다', () {
    final unit = NonfictionCatalog.byId('PH-AN-03')!;
    final text = unit.sharedPassage.join(' ');
    expect(text, isNot(contains('말을 잘 하는')));
    expect(text, contains('말을 잘하는'));
  });
}
