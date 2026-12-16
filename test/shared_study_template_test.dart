// 과목 공용 학습 템플릿(StudyShell · 통합 설정 · 학년별 배치)과
// 1단계 적용 화면(초1·초2 기초 과학 개념·문제) 검사.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSpeaker implements ElemSciSpeaker {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {double volume = 1.0}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

const _landscapes = [Size(1280, 800), Size(1024, 600), Size(2000, 1200)];
const _portraits = [Size(420, 860), Size(360, 740), Size(800, 1280)];

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false, ...values});
  return SharedPreferences.getInstance();
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(SharedPreferences? prefs, Widget home) => ProviderScope(
      overrides: [
        if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
        elemSciSpeakerProvider.overrideWithValue(_FakeSpeaker()),
      ],
      child: MaterialApp(home: home),
    );

Future<void> _settle(WidgetTester tester, [int ms = 500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// [finder] 글자에 실제로 적용된 배율.
double _scaleOf(WidgetTester tester, Finder finder) =>
    MediaQuery.of(tester.element(finder)).textScaler.scale(10) / 10;

String? _valueText(WidgetTester tester, String side) =>
    tester.widget<Text>(find.byKey(ValueKey('study-scale-$side-value'))).data;

bool _enabled(WidgetTester tester, String key) {
  final ink = find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(InkWell));
  return tester.widget<InkWell>(ink.first).onTap != null;
}

Widget _demoShell(StudyTemplateLayout layout) => StudyShell(
      layout: layout,
      title: '공용 템플릿',
      subtitle: '미리보기',
      onReplay: () {},
      body: StudySplit(
        left: const StudyTextPane.left(child: Text('왼쪽 글', key: ValueKey('demo-left'))),
        right: StudyTextPane.right(
          child: StudyScrollPane(
            child: Column(
              children: [
                const Text('오른쪽 글', key: ValueKey('demo-right')),
                for (var i = 0; i < 40; i++) Text('줄 $i'),
              ],
            ),
          ),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('대비·배치 규칙', () {
    test('공용 색은 WCAG 4.5:1 이상이고 과학 고대비 규칙과 같다', () {
      expect(studyContrast(StudyColors.ink, StudyColors.paper), greaterThanOrEqualTo(4.5));
      expect(studyContrast(StudyColors.ink, StudyColors.sheet), greaterThanOrEqualTo(4.5));
      expect(studyContrast(StudyColors.inkSoft, StudyColors.sheet), greaterThanOrEqualTo(4.5));
      expect(studyContrast(StudyColors.inkSoft, StudyColors.paper), greaterThanOrEqualTo(4.5));
      expect(studyContrast(StudyColors.accent, StudyColors.sheet), greaterThanOrEqualTo(4.5));
      final fill = studyButtonFill(StudyColors.accent);
      expect(studyContrast(studyOnFill(fill), fill), greaterThanOrEqualTo(4.5));
      for (final course in [ElemScienceCourses.grade1, ElemScienceCourses.grade2]) {
        for (final u in course.units) {
          final a = Color(u.accent);
          expect(studyButtonFill(a), elemSciButtonFill(a), reason: u.id);
          expect(studyOnFill(studyButtonFill(a)), elemSciOnFill(elemSciButtonFill(a)), reason: u.id);
          final f = studyButtonFill(a);
          expect(studyContrast(studyOnFill(f), f), greaterThanOrEqualTo(4.5), reason: u.id);
        }
      }
    });

    test('학년별 밀도: 초1·2는 저학년, 초3~고3은 고학년 배치', () {
      for (final g in [1, 2]) {
        expect(StudyDensity.forGrade(g), StudyDensity.lower);
        expect(StudyTemplateLayout.forGrade(g).textScaleMode, StudyTextScaleMode.single);
        expect(StudyTemplateLayout.forGrade(g).allowInk, isFalse);
      }
      for (var g = 3; g <= 12; g++) {
        expect(StudyDensity.forGrade(g), StudyDensity.upper);
        expect(StudyTemplateLayout.forGrade(g).textScaleMode, StudyTextScaleMode.split);
        expect(StudyTemplateLayout.forGrade(g).allowInk, isTrue);
      }
      final custom = StudyTemplateLayout.upperGrades.copyWith(leftFlex: 2, showScrollHint: false);
      expect(custom.leftFlex, 2);
      expect(custom.showScrollHint, isFalse);
      expect(custom.density, StudyDensity.upper);
    });

    test('글씨 배율 단계·키', () {
      expect(StudyTextScale.keyFor(StudyTextSide.body), 'study_ui_v1:text_scale_body');
      expect(StudyTextScale.keyFor(StudyTextSide.body).startsWith('elem_course_v1'), isFalse);
      expect(StudyTextScale.increase(1.6), 1.6);
      expect(StudyTextScale.decrease(0.85), 0.85);
      expect(StudyTextScale.sanitize(1.13), 1.2);
      expect(StudyTextScale.sanitize(null), 1.0);
    });
  });

  group('통합 설정 단추(⚙️)', () {
    testWidgets('저학년: 본문 글씨 크기 확대·축소, 한계에서 흐림, 저장', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs({});
      await tester.pumpWidget(_app(prefs, _demoShell(StudyTemplateLayout.lowerGrades)));
      await _settle(tester, 300);
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-right'))), closeTo(1.0, 1e-6));

      await tester.tap(find.byKey(const ValueKey('study-settings')));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('study-settings-sheet')), findsOneWidget);
      expect(find.text('글씨 크기'), findsOneWidget);
      expect(find.text('음향'), findsOneWidget);
      expect(find.byKey(const ValueKey('study-scale-body-up')), findsOneWidget);
      expect(find.byKey(const ValueKey('study-scale-left-up')), findsNothing);
      expect(find.byKey(const ValueKey('study-scale-range')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('study-scale-body-up')));
      await _settle(tester, 300);
      expect(_valueText(tester, 'body'), '120%');
      expect(prefs.getDouble('study_ui_v1:text_scale_body'), 1.2);
      // 저학년 한 칸 모드에서는 왼쪽·오른쪽 칸 모두 본문 배율을 따른다.
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-right'))), closeTo(1.2, 1e-6));
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-left'))), closeTo(1.2, 1e-6));

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const ValueKey('study-scale-body-up')), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _settle(tester, 200);
      expect(_valueText(tester, 'body'), '160%');
      expect(_enabled(tester, 'study-scale-body-up'), isFalse);
      expect(_enabled(tester, 'study-scale-body-down'), isTrue);

      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('study-scale-body-down')), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _settle(tester, 200);
      expect(_valueText(tester, 'body'), '85%');
      expect(_enabled(tester, 'study-scale-body-down'), isFalse);
      expect(prefs.getDouble('study_ui_v1:text_scale_body'), 0.85);

      await tester.tap(find.byKey(const ValueKey('study-scale-reset')));
      await _settle(tester, 200);
      expect(_valueText(tester, 'body'), '100%');
      expect(tester.takeException(), isNull);
      await _clear(tester);
    });

    testWidgets('고학년: 왼쪽·오른쪽 따로, 저장된 값 불러오기', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs({'study_ui_v1:text_scale_left': 1.4});
      await tester.pumpWidget(_app(prefs, _demoShell(StudyTemplateLayout.upperGrades)));
      await _settle(tester, 300);
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-left'))), closeTo(1.4, 1e-6));
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-right'))), closeTo(1.0, 1e-6));

      await tester.tap(find.byKey(const ValueKey('study-settings')));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('study-scale-body-up')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('study-scale-right-up')));
      await _settle(tester, 300);
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-right'))), closeTo(1.2, 1e-6));
      expect(_scaleOf(tester, find.byKey(const ValueKey('demo-left'))), closeTo(1.4, 1e-6));
      expect(prefs.getDouble('study_ui_v1:text_scale_right'), 1.2);
      expect(tester.takeException(), isNull);
      await _clear(tester);
    });

    testWidgets('음향: 읽어주기·목소리 크기·배경음·효과음이 설정 저장소에 반영된다', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs({StorageKeys.elemReadAloudEnabled: true, StorageKeys.backgroundMusicEnabled: true});
      await tester.pumpWidget(_app(prefs, _demoShell(StudyTemplateLayout.lowerGrades)));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('study-settings')));
      await _settle(tester, 600);

      final container = ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('study-settings-sheet'))));
      expect(container.read(elemReadAloudEnabledProvider), isTrue);
      await tester.tap(find.byKey(const ValueKey('study-sound-read-aloud')));
      await _settle(tester, 300);
      expect(container.read(elemReadAloudEnabledProvider), isFalse);
      expect(prefs.getBool(StorageKeys.elemReadAloudEnabled), isFalse);

      final voice = find.descendant(of: find.byKey(const ValueKey('study-sound-voice-volume')), matching: find.byType(Slider));
      await tester.drag(voice, const Offset(-2000, 0));
      await _settle(tester, 300);
      expect(container.read(hollongTtsVolumeProvider), lessThan(0.05));

      final bgmVol = find.descendant(of: find.byKey(const ValueKey('study-sound-bgm-volume')), matching: find.byType(Slider));
      await tester.ensureVisible(bgmVol);
      await _settle(tester, 200);
      await tester.drag(bgmVol, const Offset(2000, 0));
      await _settle(tester, 300);
      expect(container.read(backgroundMusicVolumeProvider), greaterThan(0.95));

      final bgmSwitch = find.byKey(const ValueKey('study-sound-bgm'));
      await tester.ensureVisible(bgmSwitch);
      await _settle(tester, 200);
      await tester.tap(bgmSwitch);
      await _settle(tester, 300);
      expect(container.read(backgroundMusicEnabledProvider), isFalse);
      expect(tester.widget<Slider>(bgmVol).onChanged, isNull);
      expect(container.read(soundEffectsEnabledProvider), isTrue);

      final sfxSwitch = find.byKey(const ValueKey('study-sound-sfx'));
      await tester.ensureVisible(sfxSwitch);
      await _settle(tester, 200);
      await tester.tap(sfxSwitch);
      await _settle(tester, 300);
      expect(container.read(soundEffectsEnabledProvider), isFalse);
      expect(container.read(backgroundMusicEnabledProvider), isFalse);

      await tester.tap(sfxSwitch);
      await _settle(tester, 200);
      final sfxVol = find.descendant(of: find.byKey(const ValueKey('study-sound-sfx-volume')), matching: find.byType(Slider));
      await tester.ensureVisible(sfxVol);
      await _settle(tester, 200);
      await tester.drag(sfxVol, const Offset(-2000, 0));
      await _settle(tester, 300);
      expect(container.read(soundEffectsVolumeProvider), lessThan(0.05));
      expect(tester.takeException(), isNull);
      await _clear(tester);
    });

    testWidgets('설정 저장소가 없으면 음향 칸만 숨긴다', (tester) async {
      _size(tester, const Size(1024, 600));
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_app(null, _demoShell(StudyTemplateLayout.lowerGrades)));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('study-settings')));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('study-scale-body-up')), findsOneWidget);
      expect(find.text('음향'), findsNothing);
      expect(tester.takeException(), isNull);
      await _clear(tester);
    });

    testWidgets('긴 본문은 ▼ 아래 내용 있음 안내가 뜨고 끝까지 내리면 사라진다', (tester) async {
      _size(tester, const Size(1024, 600));
      final prefs = await _prefs({});
      await tester.pumpWidget(_app(prefs, _demoShell(StudyTemplateLayout.upperGrades)));
      await _settle(tester, 400);
      expect(find.byKey(const ValueKey('study-more-below')), findsOneWidget);
      await tester.drag(find.text('줄 3'), const Offset(0, -5000));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('study-more-below')), findsNothing);
      await _clear(tester);
    });
  });

  group('초1·초2 기초 과학: 공용 템플릿 적용', () {
    final courses = [ElemScienceCourses.grade1, ElemScienceCourses.grade2];

    testWidgets('개념 화면: 공용 위 막대·설정·고대비 다시 듣기, 세로/가로 넘침 0', (tester) async {
      for (final course in courses) {
        for (final scale in [1.0, 1.6]) {
          for (final size in [..._landscapes, ..._portraits]) {
            final unit = course.units.first;
            _size(tester, size);
            final prefs = await _prefs({'study_ui_v1:text_scale_body': scale});
            await tester.pumpWidget(_app(prefs, ElemScienceConceptScreen(key: ValueKey('c-${unit.id}-$size-$scale'), unit: unit)));
            await _settle(tester, 400);
            expect(find.byType(StudyShell), findsOneWidget);
            expect(find.byKey(const ValueKey('study-settings')), findsOneWidget);
            expect(find.byKey(const ValueKey('elem-sci-back')), findsOneWidget);
            final replay = tester.widget<FilledButton>(find.byKey(const ValueKey('elem-sci-replay')));
            final fill = replay.style!.backgroundColor!.resolve({})!;
            final fg = replay.style!.foregroundColor!.resolve({})!;
            expect(fill, elemSciButtonFill(Color(unit.accent)));
            expect(studyContrast(fg, fill), greaterThanOrEqualTo(4.5));
            for (var i = 0; i < unit.steps.length; i++) {
              expect(tester.takeException(), isNull, reason: '${unit.id} $size x$scale 장면 ${i + 1}');
              expect(_scaleOf(tester, find.byKey(const ValueKey('elem-sci-concept-title'))), closeTo(scale, 1e-6));
              if (i < unit.steps.length - 1) {
                final next = find.byKey(const ValueKey('elem-sci-concept-next'));
                await tester.ensureVisible(next);
                await tester.tap(next);
                await _settle(tester, 500);
              }
            }
            await _clear(tester);
          }
        }
      }
    });

    testWidgets('개념 화면: 모든 단원 첫 장면이 가로·세로에서 넘치지 않는다', (tester) async {
      for (final course in courses) {
        for (final unit in course.units) {
          for (final size in const [Size(1280, 800), Size(420, 860)]) {
            _size(tester, size);
            final prefs = await _prefs({});
            await tester.pumpWidget(_app(prefs, ElemScienceConceptScreen(key: ValueKey('a-${unit.id}-$size'), unit: unit)));
            await _settle(tester, 400);
            expect(tester.takeException(), isNull, reason: '${unit.id} $size');
            await _clear(tester);
          }
        }
      }
    });

    testWidgets('개념 화면: 설정에서 글씨를 키우면 글 칸에 바로 반영된다', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs({});
      final unit = ElemScienceCourses.grade1.units.first;
      await tester.pumpWidget(_app(prefs, ElemScienceConceptScreen(unit: unit)));
      await _settle(tester, 400);
      await tester.tap(find.byKey(const ValueKey('study-settings')));
      await _settle(tester, 600);
      await tester.tap(find.byKey(const ValueKey('study-scale-body-up')));
      await tester.tap(find.byKey(const ValueKey('study-scale-body-up')));
      await _settle(tester, 300);
      await tester.tap(find.byKey(const ValueKey('study-settings-close')));
      await _settle(tester, 600);
      expect(_scaleOf(tester, find.byKey(const ValueKey('elem-sci-concept-title'))), closeTo(1.4, 1e-6));
      expect(prefs.getDouble('study_ui_v1:text_scale_body'), 1.4);
      expect(tester.takeException(), isNull);
      await _clear(tester);
    });

    testWidgets('문제 화면: 전 문항 풀이·결과까지 세로/가로 넘침 0 (기본·최대 글씨)', (tester) async {
      for (final course in courses) {
        for (final scale in [1.0, 1.6]) {
          for (final size in const [Size(1280, 800), Size(1024, 600), Size(420, 860), Size(360, 740)]) {
            final unit = course.units[1 % course.units.length];
            _size(tester, size);
            final prefs = await _prefs({'study_ui_v1:text_scale_body': scale});
            var stars = -1;
            await tester.pumpWidget(_app(
              prefs,
              ElemSciencePracticeScreen(
                key: ValueKey('p-${unit.id}-$size-$scale'),
                unit: unit,
                tree: unit.checkTree,
                isCheck: true,
                random: Random(3),
                onFinished: (s) => stars = s,
              ),
            ));
            await _settle(tester, 300);
            expect(find.byType(StudyShell), findsOneWidget);
            expect(find.byKey(const ValueKey('study-settings')), findsOneWidget);
            var guard = 0;
            while (find.byKey(const ValueKey('elem-sci-practice-result')).evaluate().isEmpty && guard++ < 40) {
              expect(tester.takeException(), isNull, reason: '${unit.id} $size x$scale 문제 $guard');
              expect(_scaleOf(tester, find.byKey(const ValueKey('elem-sci-prompt'))), closeTo(scale, 1e-6));
              final choice = find.byKey(const ValueKey('elem-sci-choice-0'));
              await tester.ensureVisible(choice);
              await tester.tap(choice);
              await _settle(tester, 400);
              expect(tester.takeException(), isNull, reason: '${unit.id} $size x$scale 해설 $guard');
              final next = find.byKey(const ValueKey('elem-sci-next'));
              await tester.ensureVisible(next);
              await tester.tap(next);
              await _settle(tester, 400);
            }
            expect(find.byKey(const ValueKey('elem-sci-practice-result')), findsOneWidget);
            expect(stars, inInclusiveRange(0, 3));
            expect(tester.takeException(), isNull, reason: '${unit.id} $size x$scale 결과');
            await _clear(tester);
          }
        }
      }
    });

    testWidgets('문제 화면: 연습 나무 첫 화면과 설정 창이 모든 단원에서 넘치지 않는다', (tester) async {
      for (final course in courses) {
        for (final unit in course.units) {
          for (final tree in unit.trees.take(1)) {
            for (final size in const [Size(1280, 800), Size(420, 860)]) {
              _size(tester, size);
              final prefs = await _prefs({});
              await tester.pumpWidget(_app(
                prefs,
                ElemSciencePracticeScreen(key: ValueKey('t-${unit.id}-$size'), unit: unit, tree: tree, random: Random(1)),
              ));
              await _settle(tester, 300);
              expect(tester.takeException(), isNull, reason: '${unit.id} $size');
              await tester.tap(find.byKey(const ValueKey('study-settings')));
              await _settle(tester, 600);
              expect(find.byKey(const ValueKey('study-settings-sheet')), findsOneWidget);
              expect(tester.takeException(), isNull, reason: '${unit.id} $size 설정 창');
              await _clear(tester);
            }
          }
        }
      }
    });
  });
}
