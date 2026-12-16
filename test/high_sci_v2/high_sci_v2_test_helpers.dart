// 고등 선택과학 v2 시험 도우미: 박스 검수와 같은 글꼴(GothicA1 'K' · NotoSerif-Italic 'MI' · MaterialIcons) + 시험용 앱 틀.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_frame.dart';
import 'package:morpheusmath/features/science/high_sci_v2/common.dart';

/// 중등 과학 v2 · 고등 사회 v2와 같은 시험 글꼴 폴더(앱 에셋 아님).
const _fontDir = 'test/fixtures/mid_sci_v2_fonts';

Future<void> _font(String family, List<String> paths) async {
  final l = FontLoader(family);
  for (final p in paths) {
    l.addFont(Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
  }
  await l.load();
}

/// Flutter SDK 안의 MaterialIcons 글꼴(박스 · PC 모두). 못 찾으면 null.
String? _materialIconsPath() {
  final cands = <String>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) cands.add('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  final exe = Platform.resolvedExecutable.replaceAll('\\', '/');
  final i = exe.indexOf('/bin/cache/');
  if (i > 0) cands.add('${exe.substring(0, i)}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  cands.add('/home/box/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  for (final c in cands) {
    if (File(c).existsSync()) return c;
  }
  return null;
}

/// 박스 검수와 같은 글꼴로 맞춘다 (앱에서는 gFont = null → 앱 글꼴).
Future<void> loadHighSciV2Fonts() async {
  await _font('K', ['$_fontDir/GothicA1-Regular.ttf', '$_fontDir/GothicA1-Medium.ttf', '$_fontDir/GothicA1-Bold.ttf', '$_fontDir/GothicA1-ExtraBold.ttf']);
  await _font('MI', ['$_fontDir/NotoSerif-Italic.ttf']);
  final icons = _materialIconsPath();
  if (icons != null) await _font('MaterialIcons', [icons]);
  gFont = 'K';
  gMathFont = 'MI';
  gFontFallback = null;
}

/// 미리보기 그림 저장(기본 꺼짐): HSCI_PREVIEW=1 이면 build/high_sci_v2_out/ 에 저장한다.
final bool highSciV2PreviewOut = Platform.environment['HSCI_PREVIEW'] == '1';
const String highSciV2OutDir = 'build/high_sci_v2_out';

/// 박스 PilotApp과 같은 시험용 앱 틀.
class PilotApp extends StatelessWidget {
  const PilotApp({super.key, required this.home, this.textScale = 1.0});
  final Widget home;
  final double textScale;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'K', useMaterial3: true),
        builder: (c, child) => HighSciV2Frame(textScale: textScale, child: child!),
        home: home,
      );
}
