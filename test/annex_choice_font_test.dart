import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_pronunciation_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/main/presentation/children_learning_annex_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_compare_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_number_play_screen.dart';

const _gieok = KoreanHangulPracticeQuestion(
  id: 'PRON-NAME-ㄱ',
  type: KoreanHangulPracticeType.listening,
  prompt: '발음을 듣고 글자를 골라 봐.',
  audioText: '기역',
  choices: ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'],
  answer: 'ㄱ',
  explanation: '이름은 기역이야.',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('짧은 변 600 미만은 보기 배율 1이고 태블릿은 더 크다', () {
    expect(annexChoiceDeviceFactor(const Size(900, 500)), 1);
    expect(annexChoiceDeviceFactor(const Size(800, 600)), 1);
    expect(
      annexChoiceDeviceFactor(const Size(1280, 800)),
      closeTo(1 + (200 / 280) * 0.8, 0.001),
    );
    expect(annexChoiceDeviceFactor(const Size(2000, 900)), 1.8);
  });

  testWidgets('별관 설정 버튼 왼쪽에 보기 글자 조절이 있다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 360);
    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ChildrenLearningAnnexScreen()),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('annex-choice-font-up')), findsOneWidget);
    expect(find.byTooltip('보기 글자 확대'), findsOneWidget);
    expect(find.byTooltip('설정'), findsOneWidget);
    final controls = tester.getTopLeft(
      find.byKey(const Key('annex-choice-font-controls')),
    );
    final settings = tester.getTopLeft(find.byTooltip('설정'));
    expect(controls.dx, lessThan(settings.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('태블릿 비교 보기와 숫자 버튼은 휴대폰보다 크고 확대 버튼이 더 키운다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> open(Size size, Widget screen) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await open(const Size(900, 500), const EarlyMathCompareScreen());
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    final phoneChoice = _choiceFont(tester, '왼쪽이에요');
    final phoneMark = tester
        .widget<Text>(find.byKey(const Key('early-math-compare-mark-왼쪽')))
        .style!
        .fontSize!;

    await open(const Size(1280, 800), const EarlyMathCompareScreen());
    final tabletChoice = _choiceFont(tester, '왼쪽이에요');
    expect(phoneChoice, closeTo(16, 1));
    expect(phoneMark, closeTo(27, 0.5));
    expect(tabletChoice, greaterThan(phoneChoice * 1.3));

    final up = find.byKey(const Key('annex-choice-font-up'));
    expect(tester.getTopLeft(up).dx, greaterThan(0));
    await tester.tap(up);
    await tester.pump();
    final grown = _choiceFont(tester, '왼쪽이에요');
    expect(grown, greaterThan(tabletChoice * 1.05));
    expect(
      prefs.getDouble(StorageKeys.annexChoiceFontScale),
      closeTo(1.1, 0.02),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('태블릿 숫자 보기는 휴대폰보다 크고 문제 숫자는 그대로 남는다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> open(Size size) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: EarlyMathNumberPlayScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await open(const Size(900, 500));
    final phoneButton = tester
        .getSize(find.byKey(const ValueKey('early-math-answer-1')))
        .width;
    final phoneTile = tester
        .getSize(find.byKey(const Key('early-math-number-tile')))
        .width;

    await open(const Size(1280, 800));
    final tabletButton = tester
        .getSize(find.byKey(const ValueKey('early-math-answer-1')))
        .width;
    final tabletTile = tester
        .getSize(find.byKey(const Key('early-math-number-tile')))
        .width;

    expect(phoneButton, closeTo(62, 2));
    expect(phoneTile, closeTo(150, 2));
    expect(tabletButton, greaterThan(phoneButton * 1.7));
    expect(tabletTile, greaterThan(phoneTile * 1.7));
    expect(tester.takeException(), isNull);
  });

  testWidgets('발음 연습 보기는 태블릿에서 커지고 설정 버튼은 그 오른쪽에 있다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<double> scaleAt(Size size) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KoreanHangulPronunciationScreen(
              level: KoreanHangulLearningLevel.grade1,
              questions: const [_gieok],
              playSounds: false,
              choicePreview: false,
              speakText: (_) async {},
            ),
          ),
        ),
      );
      await tester.pump();
      final letter = find.descendant(
        of: find.byKey(const ValueKey('pronounce-choice-0')),
        matching: find.byType(Text),
      );
      return MediaQuery.textScalerOf(tester.element(letter)).scale(1);
    }

    final phone = await scaleAt(const Size(900, 500));
    final tablet = await scaleAt(const Size(1280, 800));
    expect(phone, 1);
    expect(tablet, greaterThan(1.5));
    final controls = tester.getTopLeft(
      find.byKey(const Key('annex-choice-font-controls')),
    );
    final settings = tester.getTopLeft(
      find.byKey(const Key('pronounce-settings')),
    );
    expect(controls.dx, lessThan(settings.dx));
    expect(tester.takeException(), isNull);
  });
}

double _choiceFont(WidgetTester tester, String label) {
  final finder = find.text(label);
  final text = tester.widget<Text>(finder);
  final context = tester.element(finder);
  final specified =
      text.style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14;
  return MediaQuery.textScalerOf(context).scale(specified);
}
