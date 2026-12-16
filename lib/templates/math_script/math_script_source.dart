/// 대본 텍스트를 가져오는 곳. 앱은 assets/math_script/ 의 .txt 를 직접 읽는다(변환 단계 없음).
library;

import 'package:flutter/services.dart';

class ScriptEntry {
  const ScriptEntry(this.id);

  /// 에셋 경로(또는 메모리 키).
  final String id;

  String get fileName => id.split('/').last;
}

abstract class ScriptSource {
  Future<List<ScriptEntry>> list();
  Future<String> read(String id);
}

class AssetScriptSource implements ScriptSource {
  AssetScriptSource({AssetBundle? bundle, this.dir = 'assets/math_script/'})
      : bundle = bundle ?? rootBundle;
  final AssetBundle bundle;
  final String dir;

  @override
  Future<List<ScriptEntry>> list() async {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final ids = manifest
        .listAssets()
        .where((a) => a.startsWith(dir) && a.endsWith('.txt'))
        .toList()
      ..sort();
    return [for (final id in ids) ScriptEntry(id)];
  }

  @override
  Future<String> read(String id) => bundle.loadString(id);
}

class MemoryScriptSource implements ScriptSource {
  MemoryScriptSource(this.files);
  final Map<String, String> files;

  @override
  Future<List<ScriptEntry>> list() async =>
      [for (final k in files.keys.toList()..sort()) ScriptEntry(k)];

  @override
  Future<String> read(String id) async => files[id]!;
}
