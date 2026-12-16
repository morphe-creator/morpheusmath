// 초등 사회·과학 학습소 읽어주기(TTS) 연결·해제 검사.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_concept_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_dialog_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_practice_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SocSpeaker implements ElemSocialSpeaker {
  final spoken = <String>[];
  var stops = 0;

  @override
  Future<void> speak(String text, {double volume = 1.0}) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

class _SciSpeaker implements ElemSciSpeaker {
  final spoken = <String>[];
  var stops = 0;

  @override
  Future<void> speak(String text, {double volume = 1.0}) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

Future<(SharedPreferences, _SocSpeaker)> _socSetup({bool readAloud = true}) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: readAloud});
  return (await SharedPreferences.getInstance(), _SocSpeaker());
}

Future<(SharedPreferences, _SciSpeaker)> _sciSetup({bool readAloud = true}) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: readAloud});
  return (await SharedPreferences.getInstance(), _SciSpeaker());
}

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _socApp(SharedPreferences prefs, _SocSpeaker speaker, Widget home) => ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        elemSocialSpeakerProvider.overrideWithValue(speaker),
      ],
      child: MaterialApp(home: home),
    );

Widget _sciApp(SharedPreferences prefs, _SciSpeaker speaker, Widget home) => ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        elemSciSpeakerProvider.overrideWithValue(speaker),
      ],
      child: MaterialApp(home: home),
    );

Future<void> _settle(WidgetTester tester, [int ms = 400]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('읽어주기 문장 다듬기', () {
    test('이모지와 화살표는 빼고 읽는다', () {
      expect(elemSciSpeechText('👀 눈으로 봐요 ⭐'), '눈으로 봐요');
      expect(elemSciSpeechText('눈과 눈사람 → 겨울'), '눈과 눈사람 , 겨울');
      expect(elemSocSpeechText('👋 안녕 → 인사'), '안녕 , 인사');
    });

    test('단위와 기호는 한국어로 읽는다', () {
      expect(elemSciSpeechText('물이 100℃에서 끓어요.'), '물이 100 도에서 끓어요.');
      expect(elemSciSpeechText('오늘은 25°C예요.'), '오늘은 25 도예요.');
      expect(elemSciSpeechText('서울에서 부산까지 약 400 km예요.'), '서울에서 부산까지 약 400 킬로미터예요.');
      expect(elemSciSpeechText('속력은 5 m/s예요.'), '속력은 5 미터 매 초예요.');
      expect(elemSciSpeechText('시속 60 km/h로 달려요.'), '시속 60 킬로미터 매 시로 달려요.');
      expect(elemSciSpeechText('3 × 4 ÷ 2'), '3 곱하기 4 나누기 2');
      expect(elemSocSpeechText('200 mL의 물을 넣어요.'), '200 밀리리터의 물을 넣어요.');
    });
  });

  group('초등 사회 읽어주기', () {
    final unit = ElemSocialCourses.unitById('g3-soc-1')!;

    testWidgets('개념 화면은 켜져 있으면 자동으로 읽고, 꺼져 있으면 읽지 않는다', (tester) async {
      _size(tester);
      final (onPrefs, onSpeaker) = await _socSetup();
      await tester.pumpWidget(_socApp(onPrefs, onSpeaker, ElemSocialConceptScreen(unit: unit)));
      await _settle(tester);
      expect(onSpeaker.spoken, isNotEmpty);
      expect(onSpeaker.spoken.first, contains(unit.steps.first.title));

      final (offPrefs, offSpeaker) = await _socSetup(readAloud: false);
      await tester.pumpWidget(_socApp(offPrefs, offSpeaker, ElemSocialConceptScreen(unit: unit)));
      await _settle(tester);
      expect(offSpeaker.spoken, isEmpty);

      await tester.tap(find.byKey(const ValueKey('study-replay')));
      await _settle(tester);
      expect(offSpeaker.spoken, isNotEmpty);
    });

    testWidgets('호롱이 대화는 켜져 있으면 자동으로 읽고, 다시 듣기는 꺼져 있어도 읽는다', (tester) async {
      _size(tester);
      final (onPrefs, onSpeaker) = await _socSetup();
      await tester.pumpWidget(_socApp(onPrefs, onSpeaker, ElemSocialDialogScreen(unit: unit)));
      await _settle(tester);
      expect(onSpeaker.spoken, isNotEmpty);

      final (offPrefs, offSpeaker) = await _socSetup(readAloud: false);
      await tester.pumpWidget(_socApp(offPrefs, offSpeaker, ElemSocialDialogScreen(unit: unit)));
      await _settle(tester);
      expect(offSpeaker.spoken, isEmpty);
      await tester.tap(find.byKey(const ValueKey('study-replay')));
      await _settle(tester);
      expect(offSpeaker.spoken, isNotEmpty);
    });

    testWidgets('연습 화면은 문제·해설을 읽고, 꺼져 있으면 자동 낭독을 하지 않는다', (tester) async {
      _size(tester);
      final (onPrefs, onSpeaker) = await _socSetup();
      await tester.pumpWidget(_socApp(onPrefs, onSpeaker, ElemSocialPracticeScreen(unit: unit, setIndex: 0)));
      await _settle(tester);
      expect(onSpeaker.spoken, isNotEmpty);
      expect(onSpeaker.spoken.first, contains('번 문제'));

      final before = onSpeaker.spoken.length;
      await tester.tap(find.byKey(const ValueKey('elem-soc-choice-0')));
      await _settle(tester);
      expect(onSpeaker.spoken.length, greaterThan(before));
      expect(onSpeaker.spoken.last, anyOf(contains('정답이에요'), contains('정답은')));

      final (offPrefs, offSpeaker) = await _socSetup(readAloud: false);
      await tester.pumpWidget(_socApp(offPrefs, offSpeaker, ElemSocialPracticeScreen(unit: unit, setIndex: 0)));
      await _settle(tester);
      expect(offSpeaker.spoken, isEmpty);
      await tester.tap(find.byKey(const ValueKey('study-replay')));
      await _settle(tester);
      expect(offSpeaker.spoken, isNotEmpty);
    });

    testWidgets('인터랙션 화면은 안내를 읽고, 꺼져 있으면 자동 낭독을 하지 않는다', (tester) async {
      _size(tester);
      final (onPrefs, onSpeaker) = await _socSetup();
      await tester.pumpWidget(_socApp(onPrefs, onSpeaker, ElemSocialInteractionScreen(unit: unit, seed: 1)));
      await _settle(tester);
      expect(onSpeaker.spoken, isNotEmpty);
      expect(onSpeaker.spoken.first, contains(unit.interaction.intro.split(' ').first));

      final (offPrefs, offSpeaker) = await _socSetup(readAloud: false);
      await tester.pumpWidget(_socApp(offPrefs, offSpeaker, ElemSocialInteractionScreen(unit: unit, seed: 1)));
      await _settle(tester);
      expect(offSpeaker.spoken, isEmpty);
      await tester.tap(find.byKey(const ValueKey('study-replay')));
      await _settle(tester);
      expect(offSpeaker.spoken, isNotEmpty);
    });
  });

  group('초등 과학 읽어주기', () {
    testWidgets('개념 화면은 켜져 있으면 자동으로 읽고, 꺼져 있으면 다시 듣기만 읽는다', (tester) async {
      _size(tester);
      final unit = ElemScienceCourses.grade1.units.first;
      final (onPrefs, onSpeaker) = await _sciSetup();
      await tester.pumpWidget(_sciApp(onPrefs, onSpeaker, ElemScienceConceptScreen(unit: unit)));
      await _settle(tester);
      expect(onSpeaker.spoken, isNotEmpty);

      final (offPrefs, offSpeaker) = await _sciSetup(readAloud: false);
      await tester.pumpWidget(_sciApp(offPrefs, offSpeaker, ElemScienceConceptScreen(unit: unit)));
      await _settle(tester);
      expect(offSpeaker.spoken, isEmpty);
      await tester.tap(find.byKey(const ValueKey('elem-sci-replay')));
      await _settle(tester);
      expect(offSpeaker.spoken, isNotEmpty);
    });
  });
}
