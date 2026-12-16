/// PvP 타일 WebP 스프라이트(256×256). 로드가 끝나기 전에는 [paintPvpCell]이 보석 페인터로 그린다.
library;

import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';

/// 모페스쿨 대전모드 전용 타일 텍스처. 컬러버스트 PNG를 박스에서 WebP로 변환해 넣었어요.
abstract final class PvpTileSprites {
  static const assetDir = 'assets/images/lounge_block_pvp/tiles/';

  static const Map<String, String> paths = {
    'ruby': '${assetDir}tile_ruby.webp',
    'citrine': '${assetDir}tile_citrine.webp',
    'emerald': '${assetDir}tile_emerald.webp',
    'sapphire': '${assetDir}tile_sapphire.webp',
    'lantern': '${assetDir}tile_lantern.webp',
    'stone': '${assetDir}tile_stone.webp',
    'steel': '${assetDir}tile_steel.webp',
    'steel_cracked': '${assetDir}tile_steel_cracked.webp',
  };

  static final Map<String, ui.Image> images = {};
  static bool ready = false;
  static Future<void>? _inflight;

  static Future<void> load() => _inflight ??= _loadAll();

  static Future<void> _loadAll() async {
    for (final e in paths.entries) {
      final data = await rootBundle.load(e.value);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      images[e.key] = frame.image;
    }
    ready = images.length == paths.length;
  }

  static ui.Image? imageFor(int code, {bool lantern = false}) {
    if (!ready) return null;
    if (lantern) return images['lantern'];
    final key = switch (code) {
      1 => 'ruby',
      2 => 'citrine',
      3 => 'emerald',
      4 => 'sapphire',
      LoungeBlockCell.stone => 'stone',
      LoungeBlockCell.steel => 'steel',
      LoungeBlockCell.crackedSteel => 'steel_cracked',
      _ => null,
    };
    return key == null ? null : images[key];
  }
}
