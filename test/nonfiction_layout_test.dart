import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_notes_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_quiz_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_training_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpAt(
    WidgetTester tester,
    Widget child, {
    required Size size,
    Map<String, Object> initialValues = const {},
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
      ...initialValues,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(home: child),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('개념 화면은 넓은 화면에서 왼쪽 요점 오른쪽 설명이다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionNotesScreen(unitId: 'PH-AN-01'),
      size: const Size(1280, 800),
    );

    expect(
      find.byKey(const ValueKey('nonfiction-notes-topic')),
      findsOneWidget,
    );
    expect(find.textContaining('은설'), findsNothing);
    expect(find.textContaining('흑설'), findsNothing);
    expect(tester.takeException(), isNull);

    final paper = tester
        .widget<Scaffold>(find.byType(Scaffold))
        .backgroundColor;
    expect(paper, SocialStudyChrome.paper);
  });

  testWidgets('확인 문제는 왼쪽 문항 오른쪽 해설이다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionQuizScreen(unitId: 'PH-AN-01', layerName: 'check'),
      size: const Size(1280, 800),
    );

    final question = tester.getRect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
    );
    final explain = tester.getRect(
      find.byKey(const ValueKey('nonfiction-explain-pane')),
    );
    expect(find.byKey(const ValueKey('nonfiction-passage-pane')), findsNothing);
    expect(question.left, lessThan(explain.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('비문학 실전은 왼쪽 지문 오른쪽 문항이다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionQuizScreen(unitId: 'PH-AN-01', layerName: 'passage'),
      size: const Size(1280, 800),
    );

    final passage = tester.getRect(
      find.byKey(const ValueKey('nonfiction-passage-pane')),
    );
    final question = tester.getRect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
    );
    expect(passage.left, lessThan(question.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('(가)(나) 복합 지문은 왼쪽에 이어 보인다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionQuizScreen(unitId: 'PH-OV-03', layerName: 'overview'),
      size: const Size(1280, 800),
    );

    expect(
      find.byKey(const ValueKey('nonfiction-passage-pane')),
      findsOneWidget,
    );
    expect(find.text('(가)'), findsWidgets);
    expect(find.text('(나)'), findsWidgets);
    final unit = NonfictionCatalog.byId('PH-OV-03')!;
    expect(unit.usesLeftPassage(unit.passageQuestions.first), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('문제·개념·트리 화면이 폰과 태블릿 가로에서 넘치지 않는다', (tester) async {
    const sizes = <Size>[
      Size(390, 844),
      Size(844, 390),
      Size(1024, 768),
      Size(1280, 800),
    ];
    const screens = <(String, Widget)>[
      ('notes', NonfictionNotesScreen(unitId: 'PH-AN-01')),
      ('check', NonfictionQuizScreen(unitId: 'PH-AN-01', layerName: 'check')),
      (
        'passage',
        NonfictionQuizScreen(unitId: 'PH-AN-01', layerName: 'passage'),
      ),
      (
        'overview',
        NonfictionQuizScreen(unitId: 'PH-OV-01', layerName: 'overview'),
      ),
      ('tree', NonfictionTrainingScreen()),
    ];
    for (final size in sizes) {
      for (final screen in screens) {
        await pumpAt(tester, screen.$2, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: '${screen.$1} ${size.width}x${size.height}',
        );
        expect(
          find.byType(OverflowBar),
          findsNothing,
          reason: 'overflow bar ${screen.$1}',
        );
      }
    }
  });

  testWidgets('시대 탭을 누르면 배경과 단원 노드가 바뀐다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionTrainingScreen(),
      size: const Size(1280, 800),
    );

    expect(
      find.byKey(const ValueKey('nonfiction-training-title')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-map-backdrop-ancient')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-AN-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-ME-01')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('nonfiction-era-chip-medieval')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('nonfiction-map-backdrop-medieval')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-ME-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-AN-01')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('동양철학 계보는 고대·중세·근대·현대 탭과 단원을 보여 준다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionTrainingScreen(),
      size: const Size(1280, 800),
    );

    await tester.tap(
      find.byKey(const ValueKey('nonfiction-tradition-chip-eastern')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('nonfiction-era-chip-eastern-ancient')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-era-chip-eastern-medieval')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-era-chip-eastern-modern')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-era-chip-eastern-contemporary')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-EA-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-AN-01')),
      findsNothing,
    );

    final modernChip = find.byKey(
      const ValueKey('nonfiction-era-chip-eastern-modern'),
    );
    await tester.ensureVisible(modernChip);
    await tester.tap(modernChip);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-EK-01')),
      findsOneWidget,
    );

    final contemporaryChip = find.byKey(
      const ValueKey('nonfiction-era-chip-eastern-contemporary'),
    );
    await tester.ensureVisible(contemporaryChip);
    await tester.tap(contemporaryChip);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-EC-01')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('동양 근대·현대 12단원의 개념·확인·실전 화면이 열린다', (tester) async {
    const unitIds = <String>[
      'PH-EK-01',
      'PH-EK-02',
      'PH-EK-03',
      'PH-EK-04',
      'PH-EK-05',
      'PH-EK-06',
      'PH-EK-07',
      'PH-EC-01',
      'PH-EC-02',
      'PH-EC-03',
      'PH-EC-04',
      'PH-EC-05',
    ];
    const pass = <String, Object>{StorageKeys.nonfictionTreeOwned: true};

    for (final unitId in unitIds) {
      final screens = <(String, Widget)>[
        ('notes', NonfictionNotesScreen(unitId: unitId)),
        ('check', NonfictionQuizScreen(unitId: unitId, layerName: 'check')),
        ('passage', NonfictionQuizScreen(unitId: unitId, layerName: 'passage')),
      ];
      for (final screen in screens) {
        await pumpAt(
          tester,
          screen.$2,
          size: const Size(1280, 800),
          initialValues: pass,
        );
        expect(tester.takeException(), isNull, reason: '$unitId ${screen.$1}');
      }
    }
  });

  testWidgets('동양철학 중세 탭에서 본편과 보충 단원이 열린다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionTrainingScreen(),
      size: const Size(1280, 800),
    );

    await tester.tap(
      find.byKey(const ValueKey('nonfiction-tradition-chip-eastern')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-era-chip-eastern-medieval')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-EM-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('nonfiction-unit-node-PH-EA-01')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('단원 동작은 촘촘히 배치하고 PDF·Word는 문서 버튼으로 묶는다', (tester) async {
    await pumpAt(
      tester,
      const NonfictionTrainingScreen(),
      size: const Size(1280, 800),
    );

    final notes = find.byKey(
      const ValueKey('nonfiction-launch-notes-PH-AN-01'),
    );
    final documents = find.byKey(
      const ValueKey('nonfiction-documents-PH-AN-01'),
    );
    expect(notes, findsOneWidget);
    expect(documents, findsOneWidget);
    expect(find.text('문서로 받기'), findsWidgets);
    expect(find.text('PDF 파일받기'), findsNothing);
    expect(find.text('Word 파일받기'), findsNothing);
    expect(tester.getTopLeft(notes).dy, tester.getTopLeft(documents).dy);
    expect(tester.getSize(documents).width, lessThan(160));
    expect(tester.takeException(), isNull);
  });
}
