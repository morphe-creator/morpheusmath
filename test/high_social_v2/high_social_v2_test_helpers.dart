// 고등 사회 v2 시험 도우미: 박스 검수와 같은 글꼴(GothicA1 'K' · NotoSerif-Italic 'MI') + 시험용 앱 틀.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_frame.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';

/// 중등 과학 v2와 같은 시험 글꼴 폴더(앱 에셋 아님).
const _fontDir = 'test/fixtures/mid_sci_v2_fonts';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.view(File('$_fontDir/$f').readAsBytesSync().buffer)));
  }
  await l.load();
}

/// 박스 검수와 같은 글꼴로 맞춘다 (앱에서는 gFont = null → 앱 글꼴).
Future<void> loadHighSocV2Fonts() async {
  await _font('K', ['GothicA1-Regular.ttf', 'GothicA1-Medium.ttf', 'GothicA1-Bold.ttf', 'GothicA1-ExtraBold.ttf']);
  await _font('MI', ['NotoSerif-Italic.ttf']);
  gFont = 'K';
  gMathFont = 'MI';
  gFontFallback = null;
}

/// 박스 PilotApp과 같은 시험용 앱 틀.
class PilotApp extends StatelessWidget {
  const PilotApp({super.key, required this.home, this.textScale = 1.0});
  final Widget home;
  final double textScale;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'K', useMaterial3: true),
        builder: (c, child) => HighSocV2Frame(textScale: textScale, child: child!),
        home: home,
      );
}
