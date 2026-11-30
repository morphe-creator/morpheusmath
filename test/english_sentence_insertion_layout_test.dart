import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/presentation/english_sentence_insertion_quiz_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('긴 삽입 문장에서도 보기 5개를 2행 3열로 표시한다', (tester) async {
    tester.view.physicalSize = const Size(1024, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const item = InsertionQuizItem(
      insertSentence:
          'While the movie was mostly in black and white, the director chose one particular thing to add color to so that the audience would notice its meaning immediately.',
      displayPassage:
          '(1) Colors communicate meaning.\n(2) They guide attention.\n(3) A red coat can stand out.\n(4) Viewers remember it.\n(5)',
      question: '다음 글의 (1)~(5) 중 주어진 문장이 들어가기에 가장 적절한 곳은?',
      options: ['(1)', '(2)', '(3)', '(4)', '(5)'],
      correctIndex: 1,
      explanation: '문맥상 (2)가 알맞습니다.',
      correctPositionLabel: '(2)',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: EnglishSentenceInsertionQuizScreen(
            passage: EnglishPassage(
              id: 'layout',
              title: 'Colors',
              text: 'One. Two. Three. Four. Five.',
            ),
            sentences: ['One.', 'Two.', 'Three.', 'Four.', 'Five.'],
            items: [item],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('보기 (삽입할 문장)'), findsNothing);
    expect(
      find.byKey(const ValueKey('insertion-passage-font-controls')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('insertion-options-grid')),
      findsOneWidget,
    );

    final rects = [
      for (var i = 0; i < 5; i++)
        tester.getRect(find.byKey(ValueKey('insertion-option-$i'))),
    ];
    expect(rects[0].top, closeTo(rects[1].top, 1));
    expect(rects[1].top, closeTo(rects[2].top, 1));
    expect(rects[3].top, greaterThan(rects[0].bottom));
    expect(rects[3].left, closeTo(rects[0].left, 1));
    expect(rects[4].left, closeTo(rects[1].left, 1));

    final fontControls = tester.getRect(
      find.byKey(const ValueKey('insertion-passage-font-controls')),
    );
    final settings = tester.getRect(find.byIcon(Icons.settings_outlined));
    expect(fontControls.center.dy, closeTo(settings.center.dy, 2));
    expect(fontControls.right, lessThan(settings.left));
    expect(tester.takeException(), isNull);
  });
}
