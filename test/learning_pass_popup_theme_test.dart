import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_colors.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/common.dart' show kBg, kBlue;
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_course_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mid_sci_v2_test_helpers.dart';

void main() {
  setUpAll(loadMidSciV2Fonts);

  Future<SharedPreferences> open(
    WidgetTester t,
    Widget screen, {
    Size size = const Size(390, 720),
  }) async {
    SharedPreferences.setMockInitialValues({StorageKeys.redStars: 1000});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: screen),
    ));
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    return prefs;
  }

  testWidgets('중등 사회 트리에서 공용 종이색과 과목 버튼색을 이어 받는다', (t) async {
    final prefs = await open(t, const MidSocialCourseScreen());
    final chip = find.byKey(const ValueKey('learning-pass-midSocial-1'));
    await t.ensureVisible(chip);
    await t.tap(chip);
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    expect(t.widget<Dialog>(find.byKey(const ValueKey('learningPassSheet'))).backgroundColor,
        StudyColors.paper);
    final buy = t.widget<FilledButton>(find.byKey(const ValueKey('lpBuyFull')));
    expect(buy.style!.backgroundColor!.resolve({}), StudyColors.accent);
    expect(find.byKey(const ValueKey('learningPassDistributionNotice')), findsOneWidget);
    expect(find.text('지금 가진 만능 별: 1000개'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.redStars), 1000);
    expect(t.takeException(), isNull);
  });

  testWidgets('중등 사회 학습지 범위가 좁은 화면에서 중앙 팝업으로 열린다', (t) async {
    await open(t, const MidSocialCourseScreen(), size: const Size(320, 560));
    final entry = find.byKey(const ValueKey('msocWorksheet_1'));
    await t.ensureVisible(entry);
    await t.tap(entry);
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    expect(t.widget<Dialog>(find.byKey(const ValueKey('rangeCenteredDialog'))).backgroundColor,
        StudyColors.paper);
    expect(t.takeException(), isNull);
  });

  testWidgets('중등 과학 트리에서 창과 버튼이 기존 과학 색을 쓴다', (t) async {
    await open(t, const MidSciV2HomeScreen(), size: const Size(920, 412));
    await t.tap(find.byKey(const ValueKey('msciPass1')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    expect(t.widget<Dialog>(find.byKey(const ValueKey('learningPassSheet'))).backgroundColor, kBg);
    final buy = t.widget<FilledButton>(find.byKey(const ValueKey('lpBuyFull')));
    expect(buy.style!.backgroundColor!.resolve({}), kBlue);
    expect(find.byKey(const ValueKey('learningPassDistributionNotice')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('밝은 과목색 버튼은 어두운 글자로 대비를 확보한다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const beige = Color(0xFFF1DFC0);
    await t.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: LearningPassSheet(
        subject: LearningPassSubjects.midSocial(1), prefs: prefs, accent: beige,
      )),
    ));
    final style = t.widget<FilledButton>(find.byKey(const ValueKey('lpBuyFull'))).style!;
    final fill = style.backgroundColor!.resolve({})!;
    final ink = style.foregroundColor!.resolve({})!;
    expect(fill, beige);
    expect(studyContrast(fill, ink), greaterThanOrEqualTo(4.5));
  });

  testWidgets('수학 소단원 구매 확인도 기존 종이 톤과 배포 문구를 쓴다', (t) async {
    final prefs = await open(
      t, const ElemCourseScreen(grade: 7, enableSound: false),
      size: const Size(920, 540),
    );
    final first = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('elem-subunit-')).first;
    await t.ensureVisible(first);
    await t.tap(first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    final purchase = find.byWidgetPredicate((w) =>
        w is OutlinedButton && w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('elem-buy-tree-'));
    await t.tap(purchase);
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    final dialog = t.widget<AlertDialog>(find.byKey(const ValueKey('mathTreePassDialog')));
    expect(dialog.backgroundColor, EyChrome.paperCard);
    expect(find.byKey(const ValueKey('learningPassDistributionNotice')), findsOneWidget);
    await t.tap(find.text('취소'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 450));
    expect(prefs.getInt(StorageKeys.redStars), 1000);
    expect(t.takeException(), isNull);
  });
}
