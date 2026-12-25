// Temporary capture harness for 인문학과 윤리 app screens (not committed).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart' as social_common;
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _capture = ValueKey('hue-capture-surface');
final _navKey = GlobalKey<NavigatorState>();
Finder k(String id) => find.byKey(ValueKey(id));

Future<void> _fonts(WidgetTester t) async {
  await t.runAsync(() async {
    ByteData bytes(String p) =>
        ByteData.sublistView(File(p).readAsBytesSync());
    final regular = bytes('assets/fonts/worksheet/GothicA1-Regular.ttf');
    final medium = bytes('assets/fonts/elem_ko/GothicA1-Medium.ttf');
    final bold = bytes('assets/fonts/worksheet/GothicA1-Bold.ttf');
    final extra = bytes('assets/fonts/elem_ko/GothicA1-ExtraBold.ttf');
    for (final name in [
      'Roboto',
      'Noto Sans KR',
      'Noto Sans JP',
      'Noto Sans SC',
      'sans-serif',
      'Ahem',
      'ElemKoK',
    ]) {
      final loader = FontLoader(name)
        ..addFont(Future.value(regular))
        ..addFont(Future.value(medium))
        ..addFont(Future.value(bold))
        ..addFont(Future.value(extra));
      await loader.load();
    }
    final hanja = File('assets/fonts/worksheet/NotoSansKR-Hanja-Regular.ttf');
    if (hanja.existsSync()) {
      final loader = FontLoader('WorksheetHanja')
        ..addFont(Future.value(bytes(hanja.path)));
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          bytes(
            r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
          ),
        ),
      );
    await icons.load();
  });
}

Future<void> _settle(WidgetTester t, [int ms = 60]) async {
  await t.runAsync(() async {
    await Future<void>.delayed(Duration(milliseconds: ms));
    await t.pump();
  });
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _save(WidgetTester t, String name) async {
  final dir = Platform.environment['HUE_SHOTS']!;
  await t.runAsync(() async {
    final imgs = find.byType(Image).evaluate().toList();
    await Future.wait([
      for (final e in imgs) precacheImage((e.widget as Image).image, e),
    ]).timeout(const Duration(seconds: 10), onTimeout: () => <void>[]);
  });
  await _settle(t, 120);
  for (final e in find.byType(RichText).evaluate()) {
    final rt = e.widget as RichText;
    final txt = rt.text.toPlainText();
    if (txt.contains('스스로 선택한') || txt.contains('2022 개정')) {
      final sp = rt.text;
      // ignore: avoid_print
      print('LEGEND[' + name + '] ' + txt + ' :: ' + sp.style.toString());
    }
  }
  final ex = t.takeException();
  if (ex != null) {
    // ignore: avoid_print
    print('EXCEPTION at ' + name + ': ' + ex.toString().split('\n').first);
  }
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_capture));
    final image = await boundary.toImage(pixelRatio: 1.5);
    try {
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final d = Directory(dir)..createSync(recursive: true);
      File(d.path + '/' + name + '.png').writeAsBytesSync(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
    // ignore: avoid_print
    print('SAVED ' + name);
  });
}

Future<void> _tap(WidgetTester t, Finder f, {String reason = ''}) async {
  if (f.evaluate().isEmpty) {
    // ignore: avoid_print
    print('MISSING tap target ' + reason);
    return;
  }
  final target = f.first;
  try {
    await t.ensureVisible(target);
  } catch (_) {}
  await t.pump();
  await t.tap(target, warnIfMissed: false);
  await _settle(t);
}

void _dump(WidgetTester t, String label) {
  final texts = <String>[];
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = w.data ?? w.textSpan?.toPlainText() ?? '';
    if (s.trim().isNotEmpty) texts.add(s.replaceAll('\n', ' '));
  }
  final keys = <String>{};
  for (final e in find.byType(Widget).evaluate()) {
    final key = e.widget.key;
    if (key is ValueKey && key.value is String) keys.add(key.value as String);
  }
  // ignore: avoid_print
  print('=== ' + label + '\nTEXTS: ' + texts.take(45).join(' | ') + '\nKEYS: ' + keys.join(', '));
}

Future<void> _boot(WidgetTester t) async {
  t.view.physicalSize = const Size(1600, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  await _fonts(t);
  final prefs = await SharedPreferences.getInstance();
  final theme = AppTheme.dark;
  await t.pumpWidget(
    RepaintBoundary(
      key: _capture,
      child: ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: _navKey,
          theme: theme.copyWith(
            textTheme: theme.textTheme.apply(fontFamily: 'Roboto'),
            appBarTheme: theme.appBarTheme.copyWith(
              titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
                fontFamily: 'Roboto',
              ),
            ),
          ),
          home: const SocialElectiveClassroom(
            course: socialHumanitiesEthicsCourse,
          ),
        ),
      ),
    ),
  );
  await _settle(t, 300);
}

void main() {
  final dir = Platform.environment['HUE_SHOTS'];

  testWidgets('hue capture', (t) async {
    await _boot(t);
    
    final navKey = _navKey;
    Future<SocialElectiveUnit> unitOf(WidgetTester t, String id) async {
      late SocialElectiveUnit u;
      await t.runAsync(() async {
        u = await loadSocialElectiveUnit(rootBundle, socialHumanitiesEthicsCourse, id);
      });
      return u;
    }

    Future<void> pushScreen(WidgetTester t, Widget w) async {
      navKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => w));
      await _settle(t, 400);
    }

    Future<void> popAll(WidgetTester t) async {
      while (navKey.currentState!.canPop()) {
        navKey.currentState!.pop();
        await _settle(t, 200);
      }
      final sc = find.byType(Scrollable);
      if (sc.evaluate().isNotEmpty) {
        final st = t.state<ScrollableState>(sc.first);
        st.position.jumpTo(0);
        await _settle(t);
      }
    }

    Future<void> openConcept(String id) async {
      await popAll(t);
      final u = await unitOf(t, id);
      final chapters = await (() async {
        late List<SocialElectiveChapter> c;
        await t.runAsync(() async {
          c = await loadSocialElectiveCatalog(rootBundle, socialHumanitiesEthicsCourse);
        });
        return c;
      })();
      final title = chapters.firstWhere((c) => c.id == id).title;
      await pushScreen(
        t,
        SocialConceptDialogueScreen(
          title: title,
          plan: u.plan,
          onFinish: () {},
          finishLabel: '학습 메뉴로 돌아가기',
          recap: u.recap,
          useUnitRecap: false,
        ),
      );
    }

    Future<void> openPractice(String id, PracticeStage stage) async {
      await popAll(t);
      final u = await unitOf(t, id);
      final chapters = await (() async {
        late List<SocialElectiveChapter> c;
        await t.runAsync(() async {
          c = await loadSocialElectiveCatalog(rootBundle, socialHumanitiesEthicsCourse);
        });
        return c;
      })();
      final title = chapters.firstWhere((c) => c.id == id).title;
      final items = u.items(stage, round: 0);
      final mode = items.every((item) => item.correctOption == null)
          ? AssessmentMode.ox
          : stage == PracticeStage.practicalTwo
          ? AssessmentMode.practice2
          : AssessmentMode.practice1;
      const names = {
        PracticeStage.ox: '개념 OX',
        PracticeStage.evidence: '자료해석',
        PracticeStage.practicalOne: '실전문제 1',
        PracticeStage.practicalTwo: '실전문제 2',
      };
      await pushScreen(
        t,
        AssessmentScreen(
          unit: title,
          heading: names[stage],
          subjectAccent: null,
          subjectBadge: '사회',
          mode: mode,
          items: items,
        ),
      );
    }

    bool blocked() =>
        find.byKey(const ValueKey('elem-concept-progress-blocked')).evaluate().isNotEmpty;

    Future<void> resolveBeat() async {
      for (var tries = 0; tries < 4 && blocked(); tries++) {
        var tapped = false;
        for (var i = 0; i < 5; i++) {
          final c = find.byKey(ValueKey('elem-step-choice-' + i.toString()));
          if (c.evaluate().isEmpty) continue;
          await _tap(t, c.at(0), reason: 'choice');
          tapped = true;
          if (!blocked()) break;
        }
        if (!tapped) {
          // ignore: avoid_print
          print('BLOCKED but no choices');
          break;
        }
      }
    }

    String currentStep() {
      for (final e in find.byType(Text).evaluate()) {
        final d = (e.widget as Text).data ?? '';
        if (RegExp(r'^\d+ / \d+단계$').hasMatch(d)) return d;
      }
      if (find.text('시작').evaluate().isNotEmpty && find.byKey(const ValueKey('elem-concept-next')).evaluate().isNotEmpty) return 'start?';
      return '';
    }

    Future<void> advanceWithinStep(int maxN) async {
      final start = currentStep();
      for (var i = 0; i < maxN; i++) {
        await resolveBeat();
        final nx = find.byKey(const ValueKey('elem-concept-next'));
        if (nx.evaluate().isEmpty) break;
        await _tap(t, nx, reason: 'next');
        final now = currentStep();
        if (now != start) {
          // ignore: avoid_print
          print('LEFT STEP ' + start + ' -> ' + now);
          await _tap(t, find.byKey(const ValueKey('elem-concept-prev')), reason: 'prev');
          break;
        }
      }
    }

    Future<void> advance(int n) async {
      for (var i = 0; i < n; i++) {
        await resolveBeat();
        Finder nx = find.byKey(const ValueKey('elem-concept-next'));
        if (nx.evaluate().isEmpty) nx = find.byKey(const ValueKey('elem-concept-finish'));
        if (nx.evaluate().isEmpty) break;
        await _tap(t, nx, reason: 'next');
      }
    }

    Future<void> conceptStep(String label) async {
      await _tap(t, find.text(label), reason: label);
      await advanceWithinStep(14);
      // ignore: avoid_print
      print('STEP NOW ' + label + ' -> ' + currentStep());
    }


    await _save(t, '01_단원선택_코스화면');
    // scroll map to bottom for HUE-12 rows
    {
      final st = t.state<ScrollableState>(find.byType(Scrollable).first);
      st.position.jumpTo(st.position.maxScrollExtent);
      await _settle(t);
      await _save(t, '01b_단원선택_코스화면_아래쪽');
      st.position.jumpTo(0);
      await _settle(t);
    }

    // ---- concept HUE-01
    await openConcept('HUE-01');
    await _save(t, '02_개념정리_HUE-01_시작');
    await conceptStep('1단계');
    await _save(t, '03_개념정리_HUE-01_1단계_대화');
    await conceptStep('2단계');
    await _save(t, '04_개념정리_HUE-01_2단계_표');
    await conceptStep('3단계');
    await _save(t, '05_개념정리_HUE-01_3단계_왼쪽자료없음');

    // ---- recap HUE-01
    await conceptStep('9단계');
    _dump(t, 'HUE-01 step9 end');
    final fin = find.byKey(const ValueKey('elem-concept-finish'));
    // ignore: avoid_print
    print('finish button: ' + fin.evaluate().length.toString() + ' blocked=' + blocked().toString());
    if (fin.evaluate().isNotEmpty) await _tap(t, fin, reason: 'finish');
    await _settle(t, 300);
    _dump(t, 'recap HUE-01');
    await _save(t, '20_마지막정리_HUE-01_되묻기');
    for (var q = 0; q < 12; q++) {
      Finder? target;
      for (var j = 0; j < 10 && target == null; j++) {
        final c = find.byKey(ValueKey('recap-choice-' + j.toString() + '-0'));
        final th = find.byKey(ValueKey('recap-think-' + j.toString()));
        if (c.evaluate().isNotEmpty) target = c;
        if (th.evaluate().isNotEmpty) target = th;
      }
      if (target == null) break;
      await _tap(t, target, reason: 'recap answer');
    }
    final fig = find.byKey(const ValueKey('recap-open-figure'));
    if (fig.evaluate().isNotEmpty) {
      final bt = find.text('정리 그림 보기');
      // ignore: avoid_print
      print('FIGURE BTN ' + bt.evaluate().length.toString() + ' key=' + find.byKey(const ValueKey('recap-open-figure')).evaluate().length.toString());
      if (bt.evaluate().isNotEmpty) {
        try { await t.ensureVisible(bt.first); } catch (_) {}
        await t.pump();
        for (var k = 0; k < 3; k++) {
          await t.dragFrom(const Offset(1200, 650), const Offset(0, -600));
          await _settle(t, 300);
        }
        await _settle(t, 300);
        final btnW = find.ancestor(of: bt.first, matching: find.byType(FilledButton));
        final c = t.getCenter(btnW.first);
        // ignore: avoid_print
        print('FIGURE TAP AT ' + c.toString() + ' hittable=' + btnW.hitTestable().evaluate().length.toString() + ' enabled=' + (t.widget<FilledButton>(btnW.first).onPressed != null).toString());
        await t.tap(btnW.first, warnIfMissed: false);
        await _settle(t, 500);
      }
      // ignore: avoid_print
      print('FIGURE OPEN ' + find.byKey(const ValueKey('recap-figure')).evaluate().length.toString() + ' images=' + find.byType(Image).evaluate().length.toString());
    }
    await _settle(t, 600);
    _dump(t, 'recap figure');
    await _save(t, '21_마지막정리_HUE-01_정리그림');

    // ---- concept HUE-12
    await openConcept('HUE-12');
    await _save(t, '06_개념정리_HUE-12_시작');
    await conceptStep('2단계');
    await _save(t, '07_개념정리_HUE-12_2단계_표');
    await conceptStep('7단계');
    _dump(t, 'HUE-12 step7');
    await _save(t, '08_개념정리_HUE-12_7단계_원그래프');
    await conceptStep('8단계');
    final fin2 = find.byKey(const ValueKey('elem-concept-finish'));
    if (fin2.evaluate().isNotEmpty) await _tap(t, fin2, reason: 'finish');
    for (var q = 0; q < 12; q++) {
      Finder? target;
      for (var j = 0; j < 10 && target == null; j++) {
        final c = find.byKey(ValueKey('recap-choice-' + j.toString() + '-0'));
        final th = find.byKey(ValueKey('recap-think-' + j.toString()));
        if (c.evaluate().isNotEmpty) target = c;
        if (th.evaluate().isNotEmpty) target = th;
      }
      if (target == null) break;
      await _tap(t, target, reason: 'recap answer');
    }
    final fig2 = find.byKey(const ValueKey('recap-open-figure'));
    if (fig2.evaluate().isNotEmpty) {
      final bt = find.text('정리 그림 보기');
      // ignore: avoid_print
      print('FIGURE BTN ' + bt.evaluate().length.toString() + ' key=' + find.byKey(const ValueKey('recap-open-figure')).evaluate().length.toString());
      if (bt.evaluate().isNotEmpty) {
        try { await t.ensureVisible(bt.first); } catch (_) {}
        await t.pump();
        for (var k = 0; k < 3; k++) {
          await t.dragFrom(const Offset(1200, 650), const Offset(0, -600));
          await _settle(t, 300);
        }
        final btnW = find.ancestor(of: bt.first, matching: find.byType(FilledButton));
        // ignore: avoid_print
        print('FIGURE TAP2 hittable=' + btnW.hitTestable().evaluate().length.toString());
        await t.tap(btnW.first, warnIfMissed: false);
        await _settle(t, 500);
      }
      // ignore: avoid_print
      print('FIGURE OPEN ' + find.byKey(const ValueKey('recap-figure')).evaluate().length.toString() + ' images=' + find.byType(Image).evaluate().length.toString());
    }
    await _settle(t, 600);
    await _save(t, '22_마지막정리_HUE-12_정리그림');

    // ---- other graph types
    await openConcept('HUE-03');
    for (final l in ['1단계', '2단계', '3단계', '4단계', '5단계', '6단계', '7단계', '8단계']) {
      await _tap(t, find.text(l), reason: l);
      await advanceWithinStep(14);
      // ignore: avoid_print
      print('GRAPHSCAN HUE-03 ' + l + ' ' + currentStep() + ' big=' + find.textContaining('눌러서 크게').evaluate().length.toString());
      if (find.textContaining('(명)').evaluate().isNotEmpty) {
        _dump(t, 'HUE-03 ' + l);
        await _save(t, '09_개념정리_HUE-03_막대그래프');
        break;
      }
    }
    await openConcept('HUE-04');
    await conceptStep('4단계');
    _dump(t, 'HUE-04 step4');
    await _save(t, '09b_개념정리_HUE-04_띠그래프');

    Future<void> answerCurrent({bool wrong = false}) async {
      // pick an option; double tap to confirm
      final n = find.byKey(const ValueKey('assessment-choice-0'));
      if (n.evaluate().isEmpty) return;
      await _tap(t, n, reason: 'choice0');
      await _tap(t, n, reason: 'choice0 confirm');
    }

    // ---- OX
    await openPractice('HUE-01', PracticeStage.ox);
    await _save(t, '10_개념OX_HUE-01_문제');
    await answerCurrent();
    _dump(t, 'ox answered');
    await _save(t, '11_개념OX_HUE-01_정답확인');

    // ---- evidence
    await openPractice('HUE-01', PracticeStage.evidence);
    _dump(t, 'evidence');
    await _save(t, '12_자료해석_HUE-01_문제');
    await answerCurrent();
    _dump(t, 'evidence answered');
    await _save(t, '13_자료해석_HUE-01_정답확인');
    await openPractice('HUE-12', PracticeStage.evidence);
    await _save(t, '12b_자료해석_HUE-12_문제');

    // ---- practical 1
    await openPractice('HUE-01', PracticeStage.practicalOne);
    _dump(t, 'p1');
    await _save(t, '14_실전문제1_HUE-01_문제');
    await answerCurrent();
    _dump(t, 'p1 answered');
    await _save(t, '15_실전문제1_HUE-01_정답확인');
    await openPractice('HUE-12', PracticeStage.practicalOne);
    await _save(t, '15b_실전문제1_HUE-12_문제');

    // ---- practical 2
    await openPractice('HUE-12', PracticeStage.practicalTwo);
    _dump(t, 'p2');
    await _save(t, '16_실전문제2_HUE-12_문제');
    await answerCurrent();
    await _save(t, '17_실전문제2_HUE-12_정답확인');
    await openPractice('HUE-01', PracticeStage.practicalTwo);
    await _save(t, '16b_실전문제2_HUE-01_문제');
    await popAll(t);
  }, skip: dir == null, timeout: const Timeout(Duration(minutes: 8)));
}
