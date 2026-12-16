import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_art.dart';

class _HarborBundle extends CachingAssetBundle {
  _HarborBundle(this.files);
  final Set<String> files;
  final reads = <String>[];

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        for (final asset in files)
          asset: [
            {'asset': asset},
          ],
      })!;
    }
    reads.add(key);
    if (!files.contains(key)) throw FlutterError('Missing $key');
    return ByteData.sublistView(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAQSURBVBhXY3DMfPifARkAACYUAoufMrgtAAAAAElFTkSuQmCC',
      ),
    );
  }

  @override
  Future<ui.ImmutableBuffer> loadBuffer(String key) async {
    final decoded = await load(key);
    return ui.ImmutableBuffer.fromUint8List(
      decoded.buffer.asUint8List(decoded.offsetInBytes, decoded.lengthInBytes),
    );
  }
}

void main() {
  const override = 'assets/images/social_sim/sail/ui/lisbon_harbor.webp';
  test('real Lisbon override decodes as a landscape WebP', () async {
    final bytes = await File(override).readAsBytes();
    expect(ascii.decode(bytes.sublist(0, 4)), 'RIFF');
    expect(ascii.decode(bytes.sublist(8, 12)), 'WEBP');
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final frame = await codec.getNextFrame();
      try {
        expect(frame.image.width, greaterThan(frame.image.height));
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  });

  for (final entry in [
    (port: 'lisbon', supplied: true, expected: override),
    (port: 'lisbon', supplied: false, expected: sailPortAsset('lisbon')),
    (port: 'london', supplied: true, expected: sailPortAsset('london')),
  ]) {
    testWidgets(
      'harbor asset slot: ${entry.port}, override=${entry.supplied}',
      (tester) async {
        final bundle = _HarborBundle({
          sailPortAsset(entry.port),
          if (entry.supplied) override,
        });
        await tester.pumpWidget(
          MaterialApp(
            home: DefaultAssetBundle(
              bundle: bundle,
              child: SailPortBackdrop(
                portId: entry.port,
                season: SailSeason.spring,
                weather: SailWeather.clear,
              ),
            ),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 30));
        }
        expect(bundle.reads, contains(entry.expected));
        if (entry.port == 'london')
          expect(bundle.reads, isNot(contains(override)));
        if (entry.port == 'lisbon' && entry.supplied) {
          expect(bundle.reads, isNot(contains(sailPortAsset('lisbon'))));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
