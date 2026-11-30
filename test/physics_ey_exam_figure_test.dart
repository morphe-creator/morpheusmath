import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/features/exam/curriculum_exam_session_screen.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 과학 모의시험의 그림 문항: 본문 인라인 없이 [도형 보기] 팝업으로만 연다.
void main() {
  final pool = MechEnergyCatalog.examPool();
  final figured =
      pool.firstWhere((i) => i.hasPopupFigure && i.id.startsWith('P-EY-I-M1-'));
  final plain = pool.firstWhere((i) => !i.hasPopupFigure);

  void landscape(WidgetTester t, double dpr) {
    t.view.physicalSize = const Size(2400, 1080);
    t.view.devicePixelRatio = dpr;
    addTearDown(t.view.reset);
  }

  Future<void> pump(WidgetTester t, List<SciencePredictItem> items) async {
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: CurriculumExamSessionScreen(
            args: CurriculumExamSessionArgs(
              titleKo: '과학학습소 모의시험',
              theme: CurriculumExamTheme.cosmic,
              accent: const Color(0xFF7986CB),
              items: items,
              mapRoute: '/',
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  Finder imageOf(String asset) => find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == asset,
      );

  Finder tiles() => find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_ChoiceTile',
      );

  /// 틀린 보기를 고른다(보기가 아래에 있으면 먼저 스크롤).
  Future<void> pickWrong(WidgetTester t, SciencePredictItem item) async {
    final tile = tiles().at((item.correctIndex + 1) % item.choices.length);
    await t.ensureVisible(tile);
    await t.pump();
    await t.tap(tile);
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> openAndCheckPopup(WidgetTester t, Finder button) async {
    final asset = figured.popupFigureAsset!;
    expect(imageOf(asset), findsNothing, reason: '본문에 그림이 그려지면 안 된다');
    await t.tap(button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final dialog = find.byKey(const ValueKey('science-figure-dialog'));
    expect(dialog, findsOneWidget);
    expect(imageOf(asset), findsOneWidget);
    expect(find.text(figured.popupFigureCaption), findsOneWidget);
    final screen = Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
    final card = t.getRect(
      find.descendant(of: dialog, matching: find.byType(Material)).first,
    );
    expect(screen.contains(card.topLeft) && screen.contains(card.bottomRight),
        isTrue, reason: '$card in $screen');
    await t.tap(find.byKey(const ValueKey('science-figure-close')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(dialog, findsNothing);
    expect(imageOf(asset), findsNothing);
  }

  for (final dpr in [2.5, 1.0]) {
    testWidgets('그림 문항은 머리글 [도형 보기]로만 그림을 연다 (2400×1080, dpr $dpr)',
        (t) async {
      landscape(t, dpr);
      await pump(t, [figured, plain]);
      final button = find.byKey(const ValueKey('science-figure-button'));
      expect(button, findsOneWidget);
      expect(find.text('도형 보기'), findsOneWidget);
      await openAndCheckPopup(t, button);
      expect(t.takeException(), isNull);

      // 그림 없는 문항에는 버튼이 없다.
      await pickWrong(t, figured);
      await t.tap(find.text('다음 문제').last);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('2 / 2'), findsOneWidget);
      expect(button, findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('결과 화면의 틀린 그림 문항 카드에도 [도형 보기]가 있다', (t) async {
    landscape(t, 2.5);
    await pump(t, [figured]);
    await pickWrong(t, figured);
    await t.tap(find.text('결과 보기').last);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('curriculum-exam-score')), findsOneWidget);
    final button = find.byKey(ValueKey('curriculum-exam-figure-${figured.id}'));
    expect(button, findsOneWidget);
    await openAndCheckPopup(t, button);
    expect(t.takeException(), isNull);
  });

  testWidgets('그림 없는 문항만 틀리면 결과 화면에 [도형 보기]가 없다', (t) async {
    landscape(t, 2.5);
    await pump(t, [plain]);
    await pickWrong(t, plain);
    await t.tap(find.text('결과 보기').last);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(ValueKey('curriculum-exam-wrong-${plain.id}')),
        findsOneWidget);
    expect(find.text('도형 보기'), findsNothing);
  });
}
