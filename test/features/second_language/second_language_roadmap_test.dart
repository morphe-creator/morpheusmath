import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object> _row(String id, int number, String title, String glyphs) =>
    {
      'id': id,
      'number': number,
      'title': title,
      'script': 'hiragana',
      'isReady': true,
      'characters': [
        for (final glyph in glyphs.split(''))
          {'id': '${id}_$glyph', 'char': glyph, 'romaji': glyph},
      ],
      'reviewWords': [
        {'word': 'あい', 'meaningKo': '사랑'},
        {'word': 'いえ', 'meaningKo': '집'},
        {'word': 'うえ', 'meaningKo': '위'},
        {'word': 'あお', 'meaningKo': '파랑'},
      ],
    };

class _RoadmapFixture extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final value = key == SecondLanguageRepository.manifestPath
        ? {
            'kanaFiles': ['fixture'],
          }
        : {
            'units': [
              _row('hira_a', 1, '첫째 연습', 'あい'),
              _row('hira_ka', 2, '둘째 연습', 'かき'),
            ],
          };
    return ByteData.sublistView(
      Uint8List.fromList(utf8.encode(jsonEncode(value))),
    );
  }
}

const _continueKey = ValueKey('second-lang-continue');
const _bypassKey = ValueKey('second-lang-bypass');
const _firstBoss = 'classroom_result_v1:second_language:hira_a_boss:quiz';

Future<SharedPreferences> _openRoadmap(
  WidgetTester tester,
  Map<String, Object> initial,
) async {
  tester.view.physicalSize = const Size(1000, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: SecondLanguageHubScreen(
          repository: SecondLanguageRepository(bundle: _RoadmapFixture()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('진도 60점 기준으로 다음 가나 해금, 이어서 하기와 도감 연동', (tester) async {
    final prefs = await _openRoadmap(tester, {
      'classroom_result_v1:second_language:hira_a:concept': 100,
      'classroom_result_v1:second_language:hira_a:quiz': 100,
      _firstBoss: 50,
    });
    expect(find.byKey(_bypassKey), findsNothing);
    // 상단을 줄이면서 「다음:」 안내는 콤팩트 진도 표시의 툴팁으로 옮겼다.
    expect(
      find.byTooltip('전체 진척도 0/3 · 다음: 첫째 연습'),
      findsOneWidget,
    );

    await tester.tap(find.text('둘째 연습').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('잠김 · 앞 단원'), findsOneWidget);

    await tester.tap(find.byKey(_continueKey));
    await tester.pumpAndSettle();
    final quiz = tester.widget<ReadingQuizScreen>(
      find.byType(ReadingQuizScreen),
    );
    expect(quiz.unitId, 'hira_a_boss');
    expect(quiz.bossMode, isTrue);

    await prefs.setInt(_firstBoss, 60);
    Navigator.of(tester.element(find.byType(ReadingQuizScreen))).pop();
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('전체 진척도 1/3 · 다음: 둘째 연습'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('가나 도감'));
    await tester.pumpAndSettle();
    expect(find.text('가나 도감 · 2/4자'), findsOneWidget);
    expect(find.text('★'), findsOneWidget);
  });

  testWidgets('개발자 잠금 해제는 기존 진도를 변경하지 않는다', (tester) async {
    final prefs = await _openRoadmap(tester, {
      StorageKeys.googleUserEmail: AdminConfig.googleEmail,
    });
    // 개발자 계정은 「잠금해제」 칩을 누르지 않아도 처음부터 모든 단원이 열려 있다.
    expect(tester.widget<FilterChip>(find.byKey(_bypassKey)).selected, isTrue);
    await tester.tap(find.text('둘째 연습').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('잠김 · 앞 단원'), findsNothing);

    // 칩을 끄면 학생에게 보이는 순차 잠금을 그대로 미리 볼 수 있다.
    await tester.tap(find.byKey(_bypassKey));
    await tester.pumpAndSettle();
    expect(find.textContaining('잠김 · 앞 단원'), findsOneWidget);

    // 다시 켜면 잠금이 풀리고, 그동안 기존 진도는 바뀌지 않는다.
    await tester.tap(find.byKey(_bypassKey));
    await tester.pumpAndSettle();
    expect(find.textContaining('잠김 · 앞 단원'), findsNothing);
    expect(prefs.getInt(_firstBoss), isNull);
    expect(
      prefs.getKeys().where((k) => k.startsWith('classroom_result_v1:')),
      isEmpty,
    );
  });
}