// 중등 과학(새 23단원) 시험 도우미: 넘침을 재는 글꼴(GothicA1 · NotoSerif-Italic) + 화면 띄우기 + 단원 화면 목록.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/common.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/shell.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';

const _fontDir = 'test/fixtures/mid_sci_v2_fonts';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.view(File('$_fontDir/$f').readAsBytesSync().buffer)));
  }
  await l.load();
}

/// 박스 검수와 같은 글꼴로 맞춘다 (앱에서는 gFont = null → 앱 글꼴).
Future<void> loadMidSciV2Fonts() async {
  await _font('K', ['GothicA1-Regular.ttf', 'GothicA1-Medium.ttf', 'GothicA1-Bold.ttf', 'GothicA1-ExtraBold.ttf']);
  // 학습소 단추(EyChrome)는 fontFamily 가 Roboto 라, 같은 한글 글꼴을 그 이름으로도 올린다(미리보기·시험 하네스).
  await _font('Roboto', ['GothicA1-Regular.ttf', 'GothicA1-Bold.ttf', 'GothicA1-ExtraBold.ttf']);
  await _font('Noto Sans KR', ['GothicA1-Regular.ttf', 'GothicA1-Bold.ttf']);
  await _font('MI', ['NotoSerif-Italic.ttf']);
  gFont = 'K';
  gMathFont = 'MI';
  gFontFallback = null;
}

const midSciV2Sizes = [Size(1280, 800), Size(800, 360)];
const midSciV2Scales = [1.0, 1.3];

Future<void> pumpMidSciV2(WidgetTester tester, Widget w, Size size, double scale, {StudySettings? settings}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
    child: MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'K', useMaterial3: true),
      home: SciFrame(settings: settings ?? StudySettings(), child: w),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

/// 한 단원의 화면 상태 (렌더 · 넘침 검사용)
Map<String, Widget> midSciV2ScreensOf(UnitSpec u) {
  final m = <String, Widget>{
    'roadmap0': UnitRoadmapScreen(unit: u, done: 0),
    'roadmap3': UnitRoadmapScreen(unit: u, done: 3),
    'roadmap_settings': UnitRoadmapScreen(unit: u, done: 1, showSettings: true),
  };
  for (var i = 0; i < u.study.length; i++) {
    m['study${i}_1'] = ConceptStudyScreen(unit: u, index: i, revealed: 1);
    m['study${i}_all'] = ConceptStudyScreen(unit: u, index: i, revealed: u.study[i].steps.length);
  }
  for (var i = 0; i < u.dialogue.length; i++) {
    final t = u.dialogue[i];
    m['dialogue${i}_ask'] = ConceptDialogueScreen(unit: u, index: i);
    m['dialogue${i}_right'] = ConceptDialogueScreen(unit: u, index: i, picked: t.correct);
    m['dialogue${i}_wrong'] = ConceptDialogueScreen(unit: u, index: i, picked: t.correct == 0 ? 1 : 0);
  }
  for (var s = 0; s < u.steps.length; s++) {
    final st = u.steps[s];
    for (var t = 0; t < st.talks.length; t++) {
      m['step${s + 1}_talk${t}_right'] = StepNodeScreen(unit: u, stepIndex: s, talkIndex: t, talkPicked: st.talks[t].correct);
      m['step${s + 1}_talk${t}_wrong'] = StepNodeScreen(unit: u, stepIndex: s, talkIndex: t, talkPicked: st.talks[t].correct == 0 ? 1 : 0);
    }
    final pool = st.rule.all();
    for (var v = 0; v < pool.length; v++) {
      m['step${s + 1}_q$v'] = StepNodeScreen(unit: u, stepIndex: s, phase: StepPhase.question, params: pool[v], picked: 2);
      m['step${s + 1}_sol$v'] = StepNodeScreen(unit: u, stepIndex: s, phase: StepPhase.solution, params: pool[v], picked: 0);
    }
  }
  final ni = u.interactions.length;
  for (var i = 0; i < ni; i++) {
    final it = u.interactions[i];
    if (it is DepthProbeSpec) {
      for (final d in [0, 3600, it.maxDepth]) {
        m['interaction${i}_d$d'] = InteractionScreen(unit: u, page: i, depth: d);
      }
    } else if (it is SliderLabSpec) {
      for (final x in {it.min, (it.min + it.max) / 2, it.max}) {
        m['interaction${i}_x${x.round()}'] = InteractionScreen(unit: u, page: i, labValue: x);
      }
    } else if (it is SortSpec) {
      m['interaction${i}_start'] = InteractionScreen(unit: u, page: i, selected: 0);
      m['interaction${i}_done'] = InteractionScreen(unit: u, page: i, placed: {for (var k = 0; k < it.items.length; k++) k: k == 1 ? (it.items[k].bin + 1) % it.bins.length : it.items[k].bin});
    }
  }
  for (var d = 0; d < u.deep.length; d++) {
    m['deep${d}_ask'] = InteractionScreen(unit: u, page: ni + d);
    m['deep${d}_picked'] = InteractionScreen(unit: u, page: ni + d, deepPicked: u.deep[d].correct);
  }
  return m;
}
