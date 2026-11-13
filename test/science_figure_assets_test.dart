import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';

const _topics = ['P-FL-01', 'P-FL-03'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pubspec.yaml에 그림 폴더 두 곳이 등록되어 있다', () {
    final text = File('pubspec.yaml').readAsStringSync();
    for (final t in _topics) {
      expect(text.contains('- assets/science/img/$t/'), isTrue, reason: t);
    }
  });

  test('밀도 10장·부력 15장 그림 파일이 모두 번들에 있고 1600×1000 WebP다', () async {
    var total = 0;
    final seen = <String>{};
    for (final t in _topics) {
      final pages = PhysicsCurriculumPages.forTopic(t);
      for (final p in pages) {
        for (final f in p.figures) {
          expect(seen.add(f.asset), isTrue, reason: '중복 ${f.asset}');
          final ByteData data = await rootBundle.load(f.asset);
          final b = data.buffer.asUint8List();
          expect(b.length, greaterThan(8000), reason: f.asset);
          // WebP: 'RIFF'(0-3) .. 'WEBP'(8-11), 'VP8X' 확장 헤더에 가로-1·세로-1이 3바이트씩 들어 있다.
          expect(String.fromCharCodes(b.sublist(0, 4)), 'RIFF', reason: f.asset);
          expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP', reason: f.asset);
          expect(String.fromCharCodes(b.sublist(12, 16)), 'VP8X', reason: f.asset);
          final w = 1 + (b[24] | (b[25] << 8) | (b[26] << 16));
          final h = 1 + (b[27] | (b[28] << 8) | (b[29] << 16));
          expect([w, h], [1600, 1000], reason: f.asset);
          total++;
        }
      }
    }
    expect(total, 25);
  });

  test('그림 폴더에 목록에 없는 파일이 없다(번들에 불필요한 파일이 섞이지 않는다)', () {
    final expected = <String>{};
    for (final t in _topics) {
      for (final p in PhysicsCurriculumPages.forTopic(t)) {
        for (final f in p.figures) {
          expected.add(f.asset);
        }
      }
    }
    final onDisk = <String>{};
    for (final t in _topics) {
      for (final e in Directory('assets/science/img/$t').listSync()) {
        if (e is File) {
          onDisk.add(e.path.replaceAll('\\', '/'));
        }
      }
    }
    expect(onDisk, expected);
  });
}
