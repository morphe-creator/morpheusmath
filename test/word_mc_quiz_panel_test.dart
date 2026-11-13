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
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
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

  testWidgets('어휘 객관식은 휴대폰에서도 문제 왼쪽·보기 오른쪽이다', (tester) async {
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
    expect(promptCenter.dx, lessThan(choiceCenter.dx));
  });
}
