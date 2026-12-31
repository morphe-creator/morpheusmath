// 초등 과학 실제 장면 WebP(초2 밀기·당기기 + 초3~초6 개념 장면) 검증.
//  - 준비된(Ready) 슬롯 경로마다 파일이 실제로 있고, WebP이며, 150KB 이하이고, pubspec에 폴더가 등록돼 있다.
//  - 개념 화면은 WebP 장면을 먼저 쓰고(이름표 장면만 기존 그림), 가로 3해상도에서 넘침이 없다.
//  - 밀기·당기기 무대는 공용 놀이터 심볼 대신 판별 WebP 카드와 조용한 배경을 쓰고, 넘침이 없다.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g1_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g2_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g3_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g4_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g5_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g6_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_minigame_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _QuietSpeaker implements ElemSciSpeaker {
  @override
  Future<void> speak(String text, {double volume = 1.0}) async {}

  @override
  Future<void> stop() async {}
}

Future<Widget> _app(WidgetTester tester, Widget home, Size size) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      elemSciSpeakerProvider.overrideWithValue(_QuietSpeaker()),
    ],
    child: MaterialApp(home: home),
  );
}

Future<void> _settle(WidgetTester tester, [int ms = 500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// 학년 → (슬롯 맵, 준비된 id).
final _grades = <int, (Map<String, String>, Set<String>)>{
  1: (kElemSciG1WebpSlots, kElemSciG1WebpReady),
  2: (kElemSciG2WebpSlots, kElemSciG2WebpReady),
  3: (kElemSciG3WebpSlots, kElemSciG3WebpReady),
  4: (kElemSciG4WebpSlots, kElemSciG4WebpReady),
  5: (kElemSciG5WebpSlots, kElemSciG5WebpReady),
  6: (kElemSciG6WebpSlots, kElemSciG6WebpReady),
};

final _courses = <int, ElemScienceCourse>{
  3: ElemScienceCourses.grade3,
  4: ElemScienceCourses.grade4,
  5: ElemScienceCourses.grade5,
  6: ElemScienceCourses.grade6,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const tablets = [Size(1280, 800), Size(1024, 600), Size(2000, 1200)];

  group('WebP 파일 · 경로', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    for (final MapEntry(key: grade, value: (slots, ready)) in _grades.entries) {
      test('초$grade: 준비된 슬롯마다 파일이 있고 WebP · 150KB 이하 · pubspec 폴더 등록', () {
        expect(ready, isNotEmpty);
        for (final id in ready) {
          final path = slots[id];
          expect(path, isNotNull, reason: '$id 슬롯 경로');
          expect(path, startsWith('assets/images/science/elementary/g$grade/'), reason: id);
          final f = File(path!);
          expect(f.existsSync(), isTrue, reason: '$path 파일 없음');
          final bytes = f.readAsBytesSync();
          expect(bytes.length, lessThanOrEqualTo(150 * 1024), reason: '$path ${bytes.length}B');
          expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: path);
          expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: path);
          final dir = path.substring(0, path.lastIndexOf('/') + 1);
          expect(pubspec.contains('- $dir'), isTrue, reason: 'pubspec.yaml에 $dir 등록 필요');
        }
      });
    }

    for (final MapEntry(key: grade, value: course) in _courses.entries) {
      test('초$grade: 이름표 장면을 뺀 모든 개념 단계가 WebP 장면을 쓴다', () {
        final ready = _grades[grade]!.$2;
        for (final u in course.units) {
          for (final s in u.steps) {
            if (s.showLabels) {
              expect(ready.contains(s.id), isFalse, reason: '${s.id}: 이름표 장면은 기존 그림');
            } else {
              expect(ready.contains(s.id), isTrue, reason: '${s.id} WebP 없음');
              expect(elemSciWebpFor(s.id), isNotNull, reason: s.id);
            }
          }
        }
      });
    }

    test('초2 밀기·당기기: 12판 모두 장면 WebP, 배경 한 장', () {
      final unit = ElemScienceCourses.grade2.units.firstWhere((u) => u.game.kind == ElemSciGameKind.pushPull);
      expect(unit.game.rounds, hasLength(12));
      for (final r in unit.game.rounds) {
        expect(elemSciG2WebpFor(r.id), isNotNull, reason: r.id);
      }
      expect(elemSciG2WebpFor('g2-push-backdrop'), kElemSciG2PushBackdrop);
    });

    testWidgets('에셋 번들에서 실제로 읽힌다(pubspec 등록 확인)', (tester) async {
      final paths = [for (final (slots, ready) in _grades.values) for (final id in ready) slots[id]!];
      await tester.runAsync(() async {
        for (final p in paths) {
          final data = await rootBundle.load(p);
          expect(data.lengthInBytes, greaterThan(1000), reason: p);
        }
      });
    });
  });

  group('개념 화면 스모크(가로 3해상도 · 넘침 0)', () {
    for (final MapEntry(key: grade, value: course) in _courses.entries) {
      for (final size in tablets) {
        testWidgets('초$grade 개념 화면 ${size.width.toInt()}×${size.height.toInt()}', (tester) async {
          for (final unit in course.units) {
            final app = await _app(
              tester,
              ElemScienceConceptScreen(key: ValueKey('c-${unit.id}'), unit: unit, layout: StudyTemplateLayout.upperGrades),
              size,
            );
            await tester.pumpWidget(app);
            await _settle(tester, 300);
            for (var i = 0; i < unit.steps.length; i++) {
              final step = unit.steps[i];
              final title = find.byKey(const ValueKey('elem-sci-concept-title'));
              expect(title, findsOneWidget);
              if (step.showLabels) {
                expect(find.byType(ElemSciArtView), findsOneWidget, reason: step.id);
              } else {
                final webp = find.byKey(ValueKey('elem-sci-webp-${step.id}'));
                expect(webp, findsOneWidget, reason: '${step.id}: WebP 장면');
                final img = tester.widget<Image>(find.byKey(ValueKey('elem-sci-webp-img-${step.id}')));
                expect((img.image as AssetImage).assetName, elemSciWebpFor(step.id));
                expect(img.fit, BoxFit.contain, reason: '${step.id}: 좌우 비교 장면이 잘리지 않게 전체 표시');
                expect(tester.getRect(webp).right, lessThanOrEqualTo(tester.getRect(title).left), reason: '${step.id}: 그림 왼쪽');
                expect(tester.getRect(webp).width, greaterThan(200), reason: step.id);
              }
              expect(tester.takeException(), isNull, reason: '${unit.id} 단계 $i');
              if (i < unit.steps.length - 1) {
                await tester.tap(find.byKey(const ValueKey('elem-sci-concept-next')));
                await _settle(tester, 500);
              }
            }
          }
          await _clear(tester);
        });
      }
    }
  });

  group('초2 밀기·당기기 무대', () {
    final unit = ElemScienceCourses.grade2.units.firstWhere((u) => u.game.kind == ElemSciGameKind.pushPull);

    for (final size in tablets) {
      testWidgets('판 WebP 카드 · 조용한 배경 · 화살표 · 넘침 0 (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
        final rounds = ElemScienceSession.gameRounds(unit.game, random: Random(3));
        final app = await _app(tester, ElemScienceMiniGameScreen(unit: unit, random: Random(3)), size);
        await tester.pumpWidget(app);
        await _settle(tester, 300);
        await tester.tap(find.byKey(const ValueKey('elem-sci-ta-start')));
        await _settle(tester, 200);
        expect(find.byKey(const ValueKey('g2-push-backdrop-webp')), findsOneWidget);
        // 공용 놀이터 심볼 배경은 더 이상 쓰지 않는다.
        final stagePainters = tester.widgetList<CustomPaint>(find.byType(CustomPaint)).where((p) => p.painter is ElemSciScenePainter);
        expect(stagePainters, isEmpty);
        for (var i = 0; i < 4; i++) {
          final r = rounds[i];
          final card = find.byKey(ValueKey('g2-push-webp-${r.id}'));
          expect(card, findsOneWidget, reason: r.id);
          final item = find.byKey(ValueKey('g2-push-item-${r.id}-$i'));
          final rect = tester.getRect(item);
          expect(rect.width, greaterThan(150), reason: '${r.id}: 장면 카드가 충분히 크다');
          expect(rect.bottom, lessThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('g2-push-tally-0'))).top), reason: '카드가 쟁반을 가리지 않는다');
          final x0 = rect.left;
          await tester.tap(find.byKey(ValueKey('elem-sci-game-opt-${r.answer}')));
          await _settle(tester, 500);
          final x1 = tester.getTopLeft(item).dx;
          if (r.answer == 0) {
            expect(x1, greaterThan(x0 + 20), reason: '${r.id}: 밀면 멀어진다');
            expect(find.byKey(const ValueKey('g2-push-arrow')), findsOneWidget);
          } else {
            expect(x1, lessThan(x0 - 20), reason: '${r.id}: 당기면 가까워진다');
            expect(find.byKey(const ValueKey('g2-pull-arrow')), findsOneWidget);
          }
          expect(tester.takeException(), isNull, reason: r.id);
          await _settle(tester, 300);
        }
        await _clear(tester);
      });
    }
  });

  testWidgets('파일이 없으면 차분한 폴백(이모지 카드 · 두 색 바탕)으로 돌아간다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 400,
          height: 300,
          child: ElemSciWebpOr(
            slotId: 'g2p-1',
            resolver: (id) => 'assets/images/__missing__/$id.webp',
            fallback: const ColoredBox(key: ValueKey('calm-fallback'), color: Color(0xFFF1F8E9)),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    expect(find.byKey(const ValueKey('calm-fallback')), findsOneWidget);
  });
}
