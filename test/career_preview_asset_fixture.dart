import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Optional source-file fixture when the complete test bundle cannot be built.
/// The normal run still exercises the generated Flutter asset manifest.
void useCareerSourceAssetsIfRequested() {
  if (Platform.environment['MOPE_CAREER_SOURCE_ASSETS'] != '1') return;
  const codec = StandardMessageCodec();
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final entries = <String, Object?>{};
  const dirs = [
    'assets/science/biological_inheritance_2022',
    'assets/science/cell_metabolism_2022',
    'assets/science/reaction_world_2022',
    'assets/science/matter_energy_2022',
    'assets/social/electives_2022',
    'assets/social/sac',
  ];
  for (final dir in dirs) {
    expect(pubspec, contains('- $dir/'));
    for (final file in Directory(dir).listSync().whereType<File>()) {
      final key = file.path.replaceAll('\\', '/');
      if (key.contains('/BG22-') ||
          key.contains('/sac/') ||
          (dir == 'assets/social/electives_2022' &&
              (key.endsWith('.txt') ||
                  key.endsWith('.webp') ||
                  key.endsWith('.png'))) ||
          key.contains('/POL-') ||
          key.contains('/KGT-') ||
          key.contains('/CM22-') ||
          key.contains('/RW22-') ||
          key.contains('/ME22-') ||
          key.endsWith('/catalog.json')) {
        entries[key] = [
          {'asset': key},
        ];
      }
    }
  }
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
        final key = utf8.decode(
          message!.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
        );
        if (key == 'AssetManifest.bin') return codec.encodeMessage(entries);
        final source = File(key);
        final file = source.existsSync()
            ? source
            : File('build/unit_test_assets/$key');
        if (!file.existsSync()) return null;
        return ByteData.sublistView(file.readAsBytesSync());
      });
}
