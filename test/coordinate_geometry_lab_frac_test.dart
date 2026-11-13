import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_geometry_lab.dart';

void main() {
  group('formatCoordRational', () {
    test('정수로 약분', () {
      expect(formatCoordRational(6, 3), '2');
      expect(formatCoordRational(0, 5), '0');
      expect(formatCoordRational(-4, 2), '-2');
    });

    test('기약분수', () {
      expect(formatCoordRational(2, 3), '2/3');
      expect(formatCoordRational(4, 6), '2/3');
      expect(formatCoordRational(10, 3), '10/3');
      expect(formatCoordRational(-2, 4), '-1/2');
      expect(formatCoordRational(2, -4), '-1/2');
    });

    test('분모 0', () {
      expect(formatCoordRational(1, 0), '?');
    });
  });
}
