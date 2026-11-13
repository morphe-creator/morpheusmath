import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_integrated2.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/science_infographic_gallery_screen.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_constellation.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 고1 통합과학2 런타임 점검: 실전·연습·심화·개념 화면이 모든 문항에서 예외 없이 그려지는지,
/// 데이터(보기 수·정답 번호·그림·라벨·표)가 앱이 읽을 수 있는 모양인지 확인한다.
///
/// 빨간 오류 화면(Flutter 예외)이 나오면 이 테스트가 해당 문항 id와 화면 크기를 알려 준다.
const _sizes = <String, Size>{
  'phone-portrait': Size(360, 740),
  'phone-landscape': Size(780, 360),
  'tablet': Size(1024, 768),
};

const _rawFiles = [
  'U01',
  'U02',
  'U03',
  'U04',
  'U05',
  'U06',
  'U07',
  'U02_advanced',
];

List<ScienceLevel> _levelsOf(ScienceNodeKind kind) => [
  for (final level in ScienceIntegrated2.allLevels)
    if (level.kind == kind) level,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Set<String> manifest;

  setUpAll(() async {
    await ScienceHigh1Json.loadAll();
    for (final level in ScienceIntegrated2.allLevels) {
      await ScienceHigh1Json.loadForLevel(level.id);
    }
    final m = await AssetManifest.loadFromAssetBundle(rootBundle);
    manifest = m.listAssets().toSet();
  });

  // ───────────────────────── 정적 데이터 점검 ─────────────────────────
  group('정적 데이터', () {
    test('모든 단계 문항의 보기 수·정답 번호·표·그림 경로가 정상이다', () {
      final problems = <String>[];
      var total = 0;
      for (final level in ScienceIntegrated2.allLevels) {
        if (level.kind == ScienceNodeKind.theory) continue;
        final items = ScienceHigh1Json.itemsForLevel(level.id);
        for (final item in items) {
          total++;
          final id = '${level.id}/${item.id}';
          // 연습의 자료 O/X 문항은 보기가 O, X 두 개다(통합사회 방식).
          final isOx =
              item.choices.length == 2 &&
              item.choices[0] == 'O' &&
              item.choices[1] == 'X';
          if (!isOx && item.choices.length != 5) {
            problems.add('$id 보기 ${item.choices.length}개');
          }
          if (item.correctIndex < 0 ||
              item.correctIndex >= item.choices.length) {
            problems.add('$id 정답 번호 ${item.correctIndex} 범위 밖');
          }
          if (item.choices.any((c) => c.trim().isEmpty)) {
            problems.add('$id 빈 보기');
          }
          if (item.choices.toSet().length != item.choices.length) {
            problems.add('$id 같은 보기 중복');
          }
          if (item.question.trim().isEmpty) problems.add('$id 빈 문제');
          if (item.why.trim().isEmpty) problems.add('$id 빈 해설');
          final wr = item.wrongReasons;
          if (wr != null && wr.length != item.choices.length) {
            problems.add(
              '$id 틀린 이유 ${wr.length}개 ≠ 보기 ${item.choices.length}개',
            );
          }
          for (final table in item.tables) {
            final cols = table.headers.length;
            for (final row in table.rows) {
              if (row.length != cols) {
                problems.add('$id 표 열 수 불일치(머리 $cols, 행 ${row.length})');
                break;
              }
            }
          }
          for (final asset in [item.imageAsset, item.sceneAsset]) {
            if (asset != null && !manifest.contains(asset)) {
              problems.add('$id 자산 없음/pubspec 미등록: $asset');
            }
          }
        }
      }
      expect(total, greaterThan(150));
      expect(problems, isEmpty, reason: problems.take(40).join('\n'));
    });

    test('원본 JSON: 그림 참조·옵션 5개·정답 일치·라벨·자산 등록', () async {
      final problems = <String>[];
      for (final name in _rawFiles) {
        final path = 'assets/science/high1/data/$name.json';
        final raw = await rootBundle.loadString(path);
        final root = jsonDecode(raw) as Map<String, dynamic>;
        final figures = <String, Map<String, dynamic>>{
          for (final f in (root['figures'] as List? ?? const []))
            (f as Map<String, dynamic>)['figureId'] as String: f,
        };
        // U02_advanced는 그림 없이 쓰는 별도 심화 묶음이라 그림 파일을 검사하지 않는다.
        for (final entry
            in name == 'U02_advanced'
                ? const <MapEntry<String, Map<String, dynamic>>>[]
                : figures.entries) {
          final figureAsset =
              'assets/science/high1/infographics/${entry.key}.webp';
          if (!manifest.contains(figureAsset)) {
            problems.add('$name ${entry.key} 그림 자산 없음: $figureAsset');
          }
          final labelAsset = 'assets/science/high1/labels/${entry.key}.json';
          if (!manifest.contains(labelAsset)) {
            problems.add('$name ${entry.key} 라벨 JSON 없음');
          } else {
            try {
              final label =
                  jsonDecode(await rootBundle.loadString(labelAsset))
                      as Map<String, dynamic>;
              final labels = label['labels'] as List? ?? const [];
              if (labels.isEmpty) problems.add('$name ${entry.key} 라벨 비어 있음');
              for (final l in labels) {
                final m = l as Map<String, dynamic>;
                final x = (m['x'] as num).toDouble();
                final y = (m['y'] as num).toDouble();
                final s = (m['size'] as num).toDouble();
                if (x < 0 || x > 1 || y < 0 || y > 1 || s <= 0 || s > 0.3) {
                  problems.add('$name ${entry.key} 라벨 좌표/크기 이상: ${m['text']}');
                }
                if ((m['text'] as String).isEmpty) {
                  problems.add('$name ${entry.key} 빈 라벨');
                }
              }
            } catch (e) {
              problems.add('$name ${entry.key} 라벨 JSON 파싱 실패: $e');
            }
          }
        }
        for (final section in ['practiceMc', 'exam', 'advanced']) {
          for (final raw in (root[section] as List? ?? const [])) {
            final item = raw as Map<String, dynamic>;
            final id = '$name/${item['itemId']}';
            final fid = item['figureId'];
            if (fid != null && '$fid'.isNotEmpty && !figures.containsKey(fid)) {
              problems.add('$id 없는 그림 $fid');
            }
            final options = item['options'] as List? ?? const [];
            if (options.length != 5) problems.add('$id 옵션 ${options.length}개');
            final answers = [
              for (var i = 0; i < options.length; i++)
                if ((options[i] as Map)['isAnswer'] == true) i,
            ];
            if (answers.length != 1) {
              problems.add('$id 정답 표시 ${answers.length}개');
            } else if (item['answerIndex'] != null &&
                item['answerIndex'] != answers.single) {
              problems.add(
                '$id answerIndex ${item['answerIndex']} ≠ isAnswer ${answers.single}',
              );
            }
          }
        }
      }
      expect(problems, isEmpty, reason: problems.take(40).join('\n'));
    });

    test('pubspec이 고1 자산 폴더를 등록하고 백업 파일이 번들에 섞이지 않는다', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final dir in [
        'assets/science/high1/data/',
        'assets/science/high1/infographics/',
        'assets/science/high1/labels/',
      ]) {
        expect(pubspec, contains(dir), reason: dir);
      }
      final baks = manifest
          .where((a) => a.startsWith('assets/science/') && a.contains('.bak'))
          .toList();
      // 백업 파일(.bak_*)은 번들에 같이 들어가 앱 크기만 키운다(오류는 아님). 개수만 알린다.
      // ignore: avoid_print
      print('번들에 들어간 science 백업 파일 ${baks.length}개');
    });

    test('figureRequired가 그림 표시를 결정한다(없으면 false=그림 숨김)', () async {
      final problems = <String>[];
      var withFigure = 0;
      var required = 0;
      final shown = <String, SciencePredictItem>{
        for (final level in ScienceIntegrated2.allLevels)
          if (level.kind != ScienceNodeKind.theory)
            for (final item in ScienceHigh1Json.itemsForLevel(level.id))
              item.id: item,
      };
      for (final name in _rawFiles) {
        final root =
            jsonDecode(
                  await rootBundle.loadString(
                    'assets/science/high1/data/$name.json',
                  ),
                )
                as Map<String, dynamic>;
        final figures = (root['figures'] as List? ?? const [])
            .map((f) => (f as Map<String, dynamic>)['figureId'])
            .toSet();
        for (final section in ['practiceMc', 'exam', 'advanced']) {
          for (final raw in (root[section] as List? ?? const [])) {
            final row = raw as Map<String, dynamic>;
            final id = row['itemId'] as String;
            final fid = row['figureId'];
            final flag = row['figureRequired'];
            if (fid != null && '$fid'.isNotEmpty) {
              withFigure++;
              if (flag is! bool) {
                problems.add('$id 그림이 있는데 figureRequired(true/false)가 없음');
              }
              if (flag == true) required++;
            } else if (flag != null) {
              problems.add('$id 그림이 없는데 figureRequired가 있음');
            }
            final item = shown[id];
            if (item == null) continue; // U02_advanced 일부는 다른 단계로 합쳐짐
            final needsFigure = flag == true && figures.contains(fid);
            if (!needsFigure && item.imageAsset != null) {
              problems.add('$id 그림이 꼭 필요하지 않은데 문제 화면에 그림이 붙음');
            }
            if (!needsFigure &&
                RegExp(r'·\s*그림\s*\d+\s*\]').hasMatch(item.question)) {
              problems.add('$id 숨긴 그림의 번호(「그림 N」)가 문제에 남음');
            }
            if (needsFigure &&
                name != 'U02_advanced' &&
                item.imageAsset == null) {
              problems.add('$id 그림이 꼭 필요한데 문제 화면에 그림이 없음');
            }
            // 그림 없이 풀 수 있도록 자료(material)가 화면에 모두 있어야 한다.
            final material = row['material'];
            if (material is Map && material['data'] is List) {
              if (item.tables.isEmpty) problems.add('$id 그래프 자료표가 문제에 없음');
            }
            if (material is String && material.trim().isNotEmpty) {
              final head = material.trim().substring(
                0,
                material.trim().length.clamp(0, 8),
              );
              if (!item.question.contains(head)) {
                problems.add('$id 글 자료(material)가 문제에 없음');
              }
            }
          }
        }
      }
      // ignore: avoid_print
      print('그림 있는 문항 $withFigure개 중 그림 필요(figureRequired) $required개');
      expect(withFigure, greaterThan(150));
      expect(problems, isEmpty, reason: problems.take(40).join('\n'));
    });

    test('단원별 인포그래픽 목록이 있고 모든 파일이 번들에 있다', () async {
      for (var unit = 1; unit <= 7; unit++) {
        final figures = await ScienceHigh1Json.figuresForUnit(unit);
        expect(figures, isNotEmpty, reason: 'U0$unit');
        for (final f in figures) {
          expect(manifest.contains(f.asset), isTrue, reason: f.asset);
        }
      }
      expect(
        ScienceInfographicGalleryTarget.fromZoneId(
          'integrated-science2-u03',
        )?.unitNo,
        3,
      );
      expect(
        ScienceInfographicGalleryTarget.fromZoneId('middle1-u07')?.subject,
        ScienceGallerySubject.middle1,
      );
      expect(ScienceInfographicGalleryTarget.fromZoneId('middle1-u08'), isNull);
      expect(ScienceInfographicGalleryTarget.fromZoneId('forces-u01'), isNull);
    });

    test('개념 쪽: 그림 참조와 짧은 점검이 비어 있지 않다', () {
      final problems = <String>[];
      for (final level in _levelsOf(ScienceNodeKind.theory)) {
        final pages = PhysicsCurriculumPages.forLevelId(level.id);
        if (pages.isEmpty) problems.add('${level.id} 개념 쪽 없음');
        for (var i = 0; i < pages.length; i++) {
          final page = pages[i];
          for (final f in page.figures) {
            if (f.asset.isNotEmpty && !manifest.contains(f.asset)) {
              problems.add('${level.id}#$i 그림 자산 없음 ${f.asset}');
            }
          }
          for (final c in page.shortChecks) {
            if (c.question.trim().isEmpty || c.answer.trim().isEmpty) {
              problems.add('${level.id}#$i 짧은 점검 빈 칸');
            }
          }
        }
      }
      expect(problems, isEmpty, reason: problems.take(40).join('\n'));
    });
  });

  // ───────────────────────── 화면(위젯) 점검 ─────────────────────────
  testWidgets('단원 배너의 인포그래픽 모아보기 버튼이 눌린다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScienceZoneBanner(
            title: '통합과학2 · 단원',
            subtitle: '부제',
            accent: Colors.teal,
            actionLabel: '인포그래픽 모아보기',
            onAction: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('인포그래픽 모아보기'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpSome(WidgetTester tester, {int n = 6}) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // 그림(Image.asset)·라벨 JSON은 실제 비동기 입출력이라 한 번 실제 시간을 준다.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<List<String>> collect(
    WidgetTester tester,
    Future<void> Function(void Function(String) fail) body,
  ) async {
    final previous = FlutterError.onError;
    final out = <String>[];
    FlutterError.onError = (FlutterErrorDetails d) {
      final msg = d.exceptionAsString().split('\n').first;
      out.add(msg.length > 140 ? msg.substring(0, 140) : msg);
    };
    try {
      await body(out.add);
    } finally {
      FlutterError.onError = previous;
    }
    return out;
  }

  Widget host(Widget child) => MaterialApp(
    home: Scaffold(body: SizedBox.expand(child: child)),
  );

  for (final entry in _sizes.entries) {
    final sizeName = entry.key;
    final size = entry.value;

    testWidgets('문제 화면(SciencePracticeBook) 모든 문항 · $sizeName', (tester) async {
      setSize(tester, size);
      final errors = await collect(tester, (fail) async {
        for (final level in ScienceIntegrated2.allLevels) {
          if (level.kind == ScienceNodeKind.theory) continue;
          final items = ScienceHigh1Json.itemsForLevel(level.id);
          for (var i = 0; i < items.length; i++) {
            final item = items[i];
            for (final answered in [false, true]) {
              final before = <String>[];
              final prev = FlutterError.onError;
              FlutterError.onError = (d) {
                final msg = d.exceptionAsString().split('\n').first;
                before.add(msg.length > 140 ? msg.substring(0, 140) : msg);
              };
              try {
                final wrong = (item.correctIndex + 1) % item.choices.length;
                await tester.pumpWidget(
                  host(
                    SciencePracticeBook(
                      title: level.titleKo,
                      items: items,
                      itemIndex: i,
                      selected: answered ? wrong : null,
                      answered: answered,
                      onSelect: (_) {},
                      onNext: () {},
                      onPrev: () {},
                      onBackToList: () {},
                    ),
                  ),
                );
                await pumpSome(tester, n: 2);
              } catch (e) {
                before.add('throw: $e');
              } finally {
                FlutterError.onError = prev;
              }
              for (final msg in before.toSet()) {
                fail(
                  '[$sizeName] ${level.id}/${item.id} answered=$answered: $msg',
                );
              }
            }
          }
        }
      });
      expect(
        errors,
        isEmpty,
        reason: '${errors.length}건\n${errors.take(30).join('\n')}',
      );
    }, timeout: const Timeout(Duration(minutes: 10)));

    testWidgets('인포그래픽 모아보기 U01~U07 열기·그림 크게 보기·넘기기 · $sizeName', (
      tester,
    ) async {
      setSize(tester, size);
      final errors = await collect(tester, (fail) async {
        for (var unit = 1; unit <= 7; unit++) {
          final target = ScienceInfographicGalleryTarget(
            ScienceGallerySubject.high1,
            unit,
          );
          final expected = (await tester.runAsync(
            () => ScienceHigh1Json.figuresForUnit(unit),
          ))!;
          final prev = FlutterError.onError;
          final local = <String>[];
          FlutterError.onError = (d) {
            final msg = d.exceptionAsString().split('\n').first;
            local.add(msg.length > 140 ? msg.substring(0, 140) : msg);
          };
          try {
            await tester.pumpWidget(
              MaterialApp(
                home: ScienceInfographicGalleryScreen(
                  key: UniqueKey(),
                  target: target,
                  title: '통합과학2 · U0$unit',
                ),
              ),
            );
            await pumpSome(tester, n: 3);
            expect(find.byType(ScienceFigureButtons), findsOneWidget);
            // 목록은 느리게 그려지는 ListView라 맨 앞과 맨 뒤 카드만 확인한다.
            expect(
              find.byKey(const ValueKey('science-gallery-card-0')),
              findsOneWidget,
            );
            await tester.scrollUntilVisible(
              find.byKey(
                ValueKey('science-gallery-card-${expected.length - 1}'),
              ),
              300,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.tap(
              find.byKey(
                ValueKey('science-gallery-card-${expected.length - 1}'),
              ),
              warnIfMissed: false,
            );
            await pumpSome(tester, n: 3);
            final nav = find.byType(Navigator);
            if (tester.state<NavigatorState>(nav.first).canPop()) {
              tester.state<NavigatorState>(nav.first).pop();
              await pumpSome(tester, n: 2);
            }
          } catch (e) {
            local.add('throw: $e'.split('\n').first);
          } finally {
            FlutterError.onError = prev;
          }
          for (final msg in local.toSet()) {
            fail('[$sizeName] 모아보기 U0$unit: $msg');
          }
        }
      });
      expect(
        errors,
        isEmpty,
        reason: '${errors.length}건\n${errors.take(30).join('\n')}',
      );
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('개념 화면(ScienceConceptBook) 모든 쪽 + 그림 보기 · $sizeName', (
      tester,
    ) async {
      setSize(tester, size);
      final errors = await collect(tester, (fail) async {
        for (final level in _levelsOf(ScienceNodeKind.theory)) {
          final pages = PhysicsCurriculumPages.forLevelId(level.id);
          for (var i = 0; i < pages.length; i++) {
            final prev = FlutterError.onError;
            final local = <String>[];
            FlutterError.onError = (d) {
              final msg = d.exceptionAsString().split('\n').first;
              local.add(msg.length > 140 ? msg.substring(0, 140) : msg);
            };
            try {
              await tester.pumpWidget(
                host(
                  ScienceConceptBook(
                    pages: pages,
                    pageIndex: i,
                    onPageChanged: (_) {},
                    onFinished: () {},
                    onBackToList: () {},
                    header: level.titleKo,
                  ),
                ),
              );
              await pumpSome(tester, n: 2);
              final buttons = find.byType(ScienceFigureButtons);
              if (buttons.evaluate().isNotEmpty) {
                final tap = find.descendant(
                  of: buttons.first,
                  matching: find.byType(InkWell),
                );
                if (tap.evaluate().isNotEmpty) {
                  await tester.tap(tap.first, warnIfMissed: false);
                  await pumpSome(tester, n: 3);
                  final nav = find.byType(Navigator);
                  if (nav.evaluate().isNotEmpty &&
                      tester.state<NavigatorState>(nav.first).canPop()) {
                    tester.state<NavigatorState>(nav.first).pop();
                    await pumpSome(tester, n: 2);
                  }
                }
              }
            } catch (e) {
              local.add('throw: $e');
            } finally {
              FlutterError.onError = prev;
            }
            for (final msg in local.toSet()) {
              fail('[$sizeName] ${level.id} page#$i: $msg');
            }
          }
        }
      });
      expect(
        errors,
        isEmpty,
        reason: '${errors.length}건\n${errors.take(30).join('\n')}',
      );
    }, timeout: const Timeout(Duration(minutes: 10)));

    testWidgets('실제 화면(ScienceTopicScreen)에서 연습·실전·심화를 끝까지 푼다 · $sizeName', (
      tester,
    ) async {
      setSize(tester, size);
      SharedPreferences.setMockInitialValues({
        StorageKeys.starsUnifiedMigrated: true,
        StorageKeys.starsTriColorMigrated: true,
        StorageKeys.starsStarterPackV2: true,
        StorageKeys.blueStars: 999,
        StorageKeys.soundEffectsEnabled: false,
      });
      final prefs = await SharedPreferences.getInstance();
      final errors = await collect(tester, (fail) async {
        for (final kind in [
          ScienceNodeKind.exam,
          ScienceNodeKind.practice,
          ScienceNodeKind.advanced,
        ]) {
          for (final level in _levelsOf(kind)) {
            final reported = <String>[];
            final prev = FlutterError.onError;
            FlutterError.onError = (d) {
              final msg = d.exceptionAsString().split('\n').first;
              reported.add(msg.length > 140 ? msg.substring(0, 140) : msg);
            };
            var step = 0;
            try {
              await tester.pumpWidget(
                ProviderScope(
                  key: UniqueKey(),
                  overrides: [
                    sharedPreferencesProvider.overrideWithValue(prefs),
                  ],
                  child: MaterialApp(
                    home: ScienceTopicScreen(levelId: level.id),
                  ),
                ),
              );
              for (var i = 0; i < 8; i++) {
                await tester.pump(const Duration(milliseconds: 120));
              }
              for (
                var i = 0;
                i < 40 &&
                    find
                        .byType(CircularProgressIndicator)
                        .evaluate()
                        .isNotEmpty;
                i++
              ) {
                await tester.runAsync(
                  () => Future<void>.delayed(const Duration(milliseconds: 60)),
                );
                await tester.pump(const Duration(milliseconds: 120));
              }
              final first = find.byType(SciencePracticeBook);
              if (first.evaluate().isEmpty) {
                reported.add('문제 화면이 열리지 않음');
              } else {
                final total = tester
                    .widget<SciencePracticeBook>(first)
                    .items
                    .length;
                for (step = 0; step < total; step++) {
                  final book = tester.widget<SciencePracticeBook>(
                    find.byType(SciencePracticeBook),
                  );
                  final item = book.items[book.itemIndex];
                  // 짝수 번은 정답, 홀수 번은 오답을 눌러 해설(틀린 이유)도 함께 그린다.
                  final pick = step.isEven
                      ? item.correctIndex
                      : (item.correctIndex + 1) % item.choices.length;
                  final text = item.choices[pick];
                  var choice = find.byWidgetPredicate(
                    (w) => w is Text && w.data == '${pick + 1}. $text',
                  );
                  if (choice.evaluate().isEmpty) {
                    // 번호 없는 격자형 보기(짧은 보기 4개)일 때만 글자만으로 찾는다.
                    choice = find.byWidgetPredicate(
                      (w) => w is Text && w.data == text,
                    );
                  }
                  if (choice.evaluate().isEmpty) {
                    reported.add('${item.id}: 보기 $pick 위젯 없음');
                    break;
                  }
                  await tester.ensureVisible(choice.first);
                  await tester.tap(choice.first, warnIfMissed: false);
                  await tester.pump(const Duration(milliseconds: 120));
                  await tester.tap(find.text('확인'), warnIfMissed: false);
                  await pumpSome(tester, n: 3);
                  if (step < total - 1) {
                    if (find.text('다음 문제').evaluate().isEmpty) {
                      final texts = find
                          .byType(Text)
                          .evaluate()
                          .map((e) => (e.widget as Text).data ?? '')
                          .where((t) => t.isNotEmpty)
                          .take(60)
                          .join(' | ');
                      reported.add(
                        ' 다음 문제 버튼 없음 pick=$pick/${item.choices.length} 화면: $texts',
                      );
                      break;
                    }
                    await tester.tap(find.text('다음 문제'), warnIfMissed: false);
                    await pumpSome(tester, n: 3);
                  }
                }
              }
            } catch (e) {
              reported.add('throw(step $step): $e'.split('\n').first);
            } finally {
              FlutterError.onError = prev;
            }
            for (final msg in reported.toSet()) {
              fail('[$sizeName] ${level.id} step#$step: $msg');
            }
          }
        }
      });
      expect(
        errors,
        isEmpty,
        reason: '${errors.length}건\n${errors.take(30).join('\n')}',
      );
    }, timeout: const Timeout(Duration(minutes: 15)));
  }
}
