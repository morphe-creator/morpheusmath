import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/integral_word_manuscripts.dart';

void main() {
  test('매핑은 H-INT 아이디만 있고 부정적분 6단원이다', () {
    expect(integralWordManuscripts.keys, hasLength(6));
    expect(integralWordManuscripts.keys.toSet(), {
      'H-INT-01',
      'H-INT-02',
      'H-INT-03',
      'H-INT-13',
      'H-INT-14',
      'H-INT-14-1',
    });
    for (final id in integralWordManuscripts.keys) {
      expect(id.startsWith('H-INT-'), isTrue, reason: id);
      expect(IntegralWordManuscripts.has(id), isTrue);
      expect(IntegralWordManuscripts.assetPath(id), isNotNull);
    }
    expect(IntegralWordManuscripts.has('H-INT-04'), isFalse);
    expect(IntegralWordManuscripts.has('H-DER-01'), isFalse);
  });

  test('매핑된 자산이 pubspec과 디스크에 있다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- $integralWordManuscriptAssetDir/'), isTrue);
    for (final item in integralWordManuscripts.values) {
      final file = File(item.assetPath);
      expect(file.existsSync(), isTrue, reason: item.assetPath);
      expect(file.lengthSync(), greaterThan(1000), reason: item.assetPath);
      final head = file.readAsBytesSync().sublist(0, 2);
      expect(head[0], 0x50, reason: item.assetPath);
      expect(head[1], 0x4B, reason: item.assetPath);
    }
  });

  test('매핑된 Word가 앱 자산으로 열린다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final item in integralWordManuscripts.values) {
      final data = await rootBundle.load(item.assetPath);
      expect(data.lengthInBytes, greaterThan(1000), reason: item.assetPath);
      final head = data.buffer.asUint8List(data.offsetInBytes, 2);
      expect(head[0], 0x50, reason: item.assetPath);
      expect(head[1], 0x4B, reason: item.assetPath);
      expect(
        data.lengthInBytes,
        File(item.assetPath).lengthSync(),
        reason: item.assetPath,
      );
    }
  });
}
