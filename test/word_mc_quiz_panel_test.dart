import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_mc_quiz_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> container() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
  }

  testWidgets('객관식 패널에 4개 보기가 보인다', (tester) async {
    final c = await container();
    addTearDown(c.dispose);
    final q = WordQuizQuestion(
      themeId: 't',
      promptKo: '사과',
      correctEn: 'apple',
      choices: const ['apple', 'banana', 'cherry', 'date'],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ko'),
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: WordMcQuizPanel(
                question: q,
                promptLabel: '다음 뜻에 맞는 영어 단어는?',
                answered: false,
                onPick: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('사과'), findsOneWidget);
    expect(find.text('apple'), findsOneWidget);
    expect(find.text('banana'), findsOneWidget);
    expect(find.text('cherry'), findsOneWidget);
    expect(find.text('date'), findsOneWidget);
  });

  testWidgets('작은 높이에서도 보기가 유지된다', (tester) async {
    final c = await container();
    addTearDown(c.dispose);
    final q = WordQuizQuestion(
      themeId: 't',
      promptKo: '매우 긴 한국어 뜻입니다. 여러 줄로 표시되어도 보기가 사라져서는 안 됩니다.',
      correctEn: 'word',
      choices: const ['word', 'test', 'exam', 'quiz'],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ko'),
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 320,
              child: WordMcQuizPanel(
                question: q,
                promptLabel: '뜻',
                answered: false,
                onPick: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('word'), findsOneWidget);
    expect(find.text('test'), findsOneWidget);
  });

  testWidgets('어휘 객관식은 휴대폰에서 문제를 보기 위에 표시한다', (tester) async {
    final c = await container();
    addTearDown(c.dispose);
    final q = WordQuizQuestion(
      themeId: 't',
      promptKo: '사과',
      correctEn: 'apple',
      choices: const ['apple', 'banana', 'cherry', 'date'],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ko'),
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 600,
              child: WordMcQuizPanel(
                question: q,
                promptLabel: '뜻',
                answered: false,
                onPick: (_) {},
                splitLayout: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final promptCenter = tester.getCenter(find.text('사과'));
    final choiceCenter = tester.getCenter(find.text('apple'));
    expect(promptCenter.dy, lessThan(choiceCenter.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('넓은 노트는 좌우, 큰 글자의 좁은 노트는 위아래 배치다', (tester) async {
    final c = await container();
    addTearDown(c.dispose);
    const longAnswer = 'look forward to meeting the new classmates';
    final q = WordQuizQuestion(
      themeId: 't',
      promptKo: '기대하다',
      correctEn: longAnswer,
      choices: const [longAnswer, 'anticipate', 'complete', 'include'],
    );
    String? picked;
    Future<void> open(double width, double scale) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ko'),
            home: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: SizedBox(
                    width: width,
                    height: 300,
                    child: WordNotebook(
                      child: WordMcQuizPanel(
                        question: q,
                        promptLabel: '뜻',
                        answered: false,
                        onPick: (value) => picked = value,
                        splitLayout: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(780, 1);
    expect(
      tester.getCenter(find.text('기대하다')).dx,
      lessThan(tester.getCenter(find.text(longAnswer)).dx),
    );
    await open(320, 1.6);
    expect(
      tester.getCenter(find.text('기대하다')).dy,
      lessThan(tester.getCenter(find.text(longAnswer)).dy),
    );
    await Scrollable.ensureVisible(
      tester.element(find.text(longAnswer)),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(longAnswer));
    expect(picked, longAnswer);
    expect(tester.takeException(), isNull);
  });
}
