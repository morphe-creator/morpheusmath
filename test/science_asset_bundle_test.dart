import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('물리 DualPane이 쓰는 하위 폴더 그림이 번들에 있다', () async {
    for (final path in [
      'assets/science/practice/arrow_one.webp',
      'assets/science/practice/arrow_many.webp',
      'assets/science/practice/force_12_4.webp',
      'assets/science/concept/eun_push.webp',
      'assets/science/concept/both_push.webp',
      'assets/science/lab_car_side.webp',
    ]) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1000), reason: path);
    }
  });
}
