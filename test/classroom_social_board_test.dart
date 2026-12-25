import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpRoom(
    WidgetTester tester,
    Widget room, {
    Size size = const Size(1280, 720),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: room)));
    await tester.pump();
  }

  testWidgets('사회학습실 칠판은 새 중고등 입구와 이전 학습소를 분리한다', (tester) async {
    await pumpRoom(tester, const ClassroomHubScreen.social());

    expect(find.text('중고등 사회학습소'), findsOneWidget);
    expect(find.text('이전 사회학습소'), findsOneWidget);
    expect(find.text('고등 통합사회'), findsNothing);
    expect(find.text('사회학습소'), findsNothing);
    expect(find.text('공사를 아직 진행하고 있습니다.'), findsNothing);
  });

  testWidgets('고등 통합사회에서 새 교실과 구 교실을 고를 수 있다', (tester) async {
    await pumpRoom(tester, const ClassroomHubScreen.social());
    await tester.tap(find.text('이전 사회학습소'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('고등 통합사회'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('새 사회교실'), findsOneWidget);
    expect(find.text('구 사회교실'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('과학실 칠판에는 오래된 공사 안내가 남아 있지 않다', (tester) async {
    await pumpRoom(tester, const ClassroomHubScreen.science());

    expect(find.text('공사를 아직 진행하고 있습니다.'), findsNothing);
    expect(find.byIcon(Icons.construction_outlined), findsNothing);
    expect(find.text('초등 과학학습소'), findsOneWidget);
    expect(find.text('중고등 과학학습소'), findsOneWidget);
    expect(find.text('과학실험소'), findsOneWidget);
  });

  testWidgets('자동학습추천은 기능이 있는 교실의 팻말 바로 아래에 놓인다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });

    for (final entry in <(Widget, String)>[
      (const ClassroomHubScreen.math(), 'math'),
      (const ClassroomHubScreen.history(), 'history'),
      (const ClassroomHubScreen.social(), 'social'),
    ]) {
      await pumpRoom(tester, entry.$1);

      final plate = find.byKey(ValueKey('classroom-nameplate-${entry.$2}'));
      final recommendation = find.byKey(
        ValueKey('classroom-auto-recommendation-${entry.$2}'),
      );
      expect(plate, findsOneWidget);
      expect(recommendation, findsOneWidget);
      expect(find.text('자동학습추천'), findsOneWidget);

      final plateRect = tester.getRect(plate);
      final recommendationRect = tester.getRect(recommendation);
      expect(recommendationRect.top, greaterThanOrEqualTo(plateRect.bottom));
      expect(
        (recommendationRect.left - plateRect.left).abs(),
        lessThan(plateRect.width * 0.1),
      );
    }
  });

  testWidgets('추천 기능이 없는 교실에는 빈 장식 카드를 만들지 않는다', (tester) async {
    // 국어학습실은 독해 추천 카드가 있어 이 목록에 넣지 않는다.
    for (final room in <Widget>[
      const ClassroomHubScreen.english(),
      const ClassroomHubScreen.science(),
    ]) {
      await pumpRoom(tester, room);
      expect(find.text('자동학습추천'), findsNothing);
    }
  });

  testWidgets('작은 가로 화면에서도 추천 카드가 화면 안에 들어온다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });

    for (final entry in <(Widget, String)>[
      (const ClassroomHubScreen.math(), 'math'),
      (const ClassroomHubScreen.history(), 'history'),
      (const ClassroomHubScreen.social(), 'social'),
    ]) {
      await pumpRoom(
        tester,
        entry.$1,
        size: const Size(800, 480),
      );
      final cardRect = tester.getRect(
        find.byKey(ValueKey('classroom-auto-recommendation-${entry.$2}')),
      );
      expect(cardRect.left, greaterThanOrEqualTo(0));
      expect(cardRect.top, greaterThanOrEqualTo(0));
      expect(cardRect.right, lessThanOrEqualTo(800));
      expect(cardRect.bottom, lessThanOrEqualTo(480));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('수학교실 칠판은 2×2 위에 중고등 수학학습소 가로 한 줄이고 실전학습소는 숨긴다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    await pumpRoom(tester, const ClassroomHubScreen.math());

    expect(find.text('초등 학습소'), findsOneWidget);
    expect(find.text('구 연산학습소'), findsOneWidget);
    expect(find.text('그래프 연구소'), findsOneWidget);
    expect(find.text('AI 오답노트'), findsOneWidget);
    expect(find.text('중고등 수학학습소'), findsOneWidget);
    expect(find.text('실전학습소'), findsNothing);
    expect(find.text('준비중'), findsNothing);
    expect(find.text('수학 놀이'), findsNothing);
    expect(find.text('수학고등학습소'), findsNothing);
    expect(find.text('고등 수학학습소'), findsNothing);
    expect(find.text('중등 수학학습소'), findsNothing);

    final elem = tester.getCenter(find.text('초등 학습소'));
    final ops = tester.getCenter(find.text('구 연산학습소'));
    final graph = tester.getCenter(find.text('그래프 연구소'));
    final ai = tester.getCenter(find.text('AI 오답노트'));
    final mid = tester.getCenter(find.text('중고등 수학학습소'));
    expect(elem.dy, closeTo(ops.dy, 8));
    expect(graph.dy, closeTo(ai.dy, 8));
    expect(elem.dy, lessThan(graph.dy));
    expect(graph.dy, lessThan(mid.dy));
    expect(elem.dx, lessThan(ops.dx));
    expect(graph.dx, lessThan(ai.dx));
    // 마지막 줄은 칠판 가로를 쓰므로, 중등 학습소는 위 네 칸 가운데에 가깝다.
    expect(mid.dx, closeTo((graph.dx + ai.dx) / 2, 24));
    for (final label in ['초등 학습소', '구 연산학습소', '그래프 연구소', 'AI 오답노트', '중고등 수학학습소']) {
      final r = tester.getRect(find.text(label));
      expect(r.left, greaterThanOrEqualTo(0), reason: label);
      expect(r.top, greaterThanOrEqualTo(0), reason: label);
      expect(r.right, lessThanOrEqualTo(1280), reason: label);
      expect(r.bottom, lessThanOrEqualTo(720), reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('작은 가로 화면에서도 중고등 수학학습소 칸이 넘치지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    await pumpRoom(tester, const ClassroomHubScreen.math(), size: const Size(800, 480));
    for (final label in ['초등 학습소', '구 연산학습소', '그래프 연구소', 'AI 오답노트', '중고등 수학학습소']) {
      expect(find.text(label), findsOneWidget);
      final r = tester.getRect(find.text(label));
      expect(r.left, greaterThanOrEqualTo(0), reason: label);
      expect(r.top, greaterThanOrEqualTo(0), reason: label);
      expect(r.right, lessThanOrEqualTo(800), reason: label);
      expect(r.bottom, lessThanOrEqualTo(480), reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  void allowPlatformCalls(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  test('실전학습소 라우트는 남아 있고 칠판 문은 꺼 둔다', () {
    expect(ClassroomHubScreen.showMathPracticalExamDoor, isFalse);
    expect(AppRoutes.mathPracticalExam, '/math-practical');
  });

  testWidgets('수학교실 초등 학습소 문을 누르면 학년 선택 화면이 열린다', (tester) async {
    allowPlatformCalls(tester);
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    await pumpRoom(tester, const ClassroomHubScreen.math());
    await tester.tap(find.text('초등 학습소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('초등 학습소'), findsWidgets);
    expect(find.byKey(const ValueKey('elem-lab-grade-1')), findsOneWidget);
    expect(find.text('초1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('수학교실 중고등 수학학습소 문을 누르면 중1~중3과 고1~고3이 모두 열려 있다', (tester) async {
    allowPlatformCalls(tester);
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    await pumpRoom(tester, const ClassroomHubScreen.math());
    await tester.tap(find.text('중고등 수학학습소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('중고등 학습소'), findsOneWidget);
    expect(find.byKey(const ValueKey('mid-lab-grade-1')), findsOneWidget);
    expect(find.text('중1'), findsOneWidget);
    expect(find.text('중2'), findsOneWidget);
    expect(find.text('중3'), findsOneWidget);
    expect(find.textContaining('준비 중'), findsNothing);
    final m2 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('mid-lab-grade-2')));
    final m3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('mid-lab-grade-3')));
    expect(m2.onPressed, isNotNull);
    expect(m3.onPressed, isNotNull);
    // 아래 줄: 고1 · 고2 · 고3(확률과 통계: 경우의 수 · 확률 · 통계) 모두 열 수 있다.
    expect(find.text('고1'), findsOneWidget);
    expect(find.text('고2'), findsOneWidget);
    expect(find.text('고3'), findsOneWidget);
    final h1 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-1')));
    expect(h1.ready, isTrue);
    expect(h1.onPressed, isNotNull);
    expect(h1.badge, isNot(anyOf('준비중', '개발자 오픈')));
    final h2 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-2')));
    expect(h2.ready, isTrue);
    expect(h2.onPressed, isNotNull);
    final h3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-3')));
    expect(h3.ready, isTrue);
    expect(h3.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
