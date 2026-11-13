import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/services/docx_omml.dart';

void main() {
  group('DocxOmml fractions', () {
    test('3/4 becomes stacked OMML fraction', () {
      final xml = DocxOmml.paragraph('기울기 3/4');
      expect(xml.contains('<m:oMath>'), isTrue);
      expect(xml.contains('<m:f>'), isTrue);
      expect(xml.contains('<m:t xml:space="preserve">3</m:t>'), isTrue);
      expect(xml.contains('<m:t xml:space="preserve">4</m:t>'), isTrue);
      expect(xml.contains('3/4'), isFalse);
    });

    test('Korean text keeps 1/3 as math, not the words', () {
      final xml = DocxOmml.paragraph('전체의 1/3입니다.');
      expect(xml.contains('전체의'), isTrue);
      expect(xml.contains('<m:t xml:space="preserve">1</m:t>'), isTrue);
      expect(xml.contains('<m:t xml:space="preserve">3</m:t>'), isTrue);
      expect(xml.contains('1/3'), isFalse);
    });

    test('ratio with colon is not a fraction', () {
      final xml = DocxOmml.paragraph('AP:PB=1:2');
      expect(xml.contains('<m:f>'), isFalse);
      expect(xml.contains('<m:bar>'), isTrue);
      expect(xml.contains('1:2') || xml.contains('1</m:t>'), isTrue);
    });

    test('http:// is not a fraction', () {
      final xml = DocxOmml.paragraph('http://example.com');
      expect(xml.contains('<m:f>'), isFalse);
    });

    test('paren expressions (Δy)/(Δx) style', () {
      final hit = DocxOmml.findFraction('(−4−2)/(8−0)=−3/4');
      expect(hit, isNotNull);
      expect(hit!.num, '−4−2');
      expect(hit.den, '8−0');
    });

    test('nested 1/(−1/2) puts inner fraction in the denominator', () {
      final xml = DocxOmml.paragraph('−1/(−1/2)=2');
      expect(xml.contains('<m:den>'), isTrue);
      expect(RegExp('<m:f>').allMatches(xml).length, greaterThanOrEqualTo(2));
    });

    test('unicode minus fraction −1/2', () {
      final hit = DocxOmml.findFraction('m=−1/2');
      expect(hit, isNotNull);
      expect(hit!.num, '−1');
      expect(hit.den, '2');
    });
  });
}
