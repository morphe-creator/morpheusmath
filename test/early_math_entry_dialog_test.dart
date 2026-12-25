import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_counting_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_number_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_session.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_shape_play_screen.dart';
import 'package:morpheusmath/features/main/presentation/children_learning_annex_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> open(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('1부터 10까지 세기 입장 창이 보인다', (tester) async {
    await open(tester, const EarlyMathCountingScreen());
    expect(find.text('몇 개를 최대로 할까?'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.text('몇 문제를 풀어 볼까?'), findsOneWidget);
    expect(find.text('15개'), findsOneWidget);
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    expect(find.text('몇 문제를 풀어 볼까?'), findsNothing);
    expect(find.text('몇 개를 최대로 할까?'), findsNothing);
    expect(find.text('하나씩 세어 보자!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('별관 학습소 개발자 계정은 즉시 숫자 길 카드가 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
    await open(tester, const ChildrenLearningAnnexScreen());
    await tester.pumpAndSettle();
    expect(find.text('공사중이에요'), findsNothing);
    expect(find.byKey(const Key('annex-card-number-path')), findsOneWidget);
    expect(find.text('숫자 길'), findsOneWidget);
  });

  testWidgets('별관 비로그인 및 일반 계정은 길게 눌러도 진입할 수 없다', (tester) async {
    for (final email in <String?>[null, 'student@example.test']) {
      await tester.pumpWidget(const SizedBox.shrink());
      SharedPreferences.setMockInitialValues({
        if (email != null) StorageKeys.googleUserEmail: email,
      });
      await open(tester, const ChildrenLearningAnnexScreen());
      await tester.pumpAndSettle();
      expect(find.text('공사중이에요'), findsOneWidget);
      await tester.longPress(find.byKey(const Key('annex-construction-icon')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('annex-card-number-path')), findsNothing);
      expect(find.text('공사중이에요'), findsOneWidget);
    }
  });

  testWidgets('모양과 위치 놀이 입장 창이 보인다', (tester) async {
    await open(tester, const EarlyMathShapePlayScreen());
    expect(find.text('어떤 놀이를 해 볼까?'), findsOneWidget);
    expect(find.text('모양 찾기'), findsOneWidget);
    await tester.tap(find.text('모양 찾기'));
    await tester.pumpAndSettle();
    expect(find.text('어떤 놀이를 해 볼까?'), findsNothing);
    expect(find.text('몇 문제를 풀어 볼까?'), findsOneWidget);
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    expect(find.text('몇 문제를 풀어 볼까?'), findsNothing);
    expect(find.text('모양과 위치를 찾아 봐!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('숫자 놀이 입장 창이 보인다', (tester) async {
    await open(tester, const EarlyMathNumberPlayScreen());
    expect(find.text('어떤 놀이를 해 볼까?'), findsOneWidget);
    expect(find.text('숫자 카드'), findsOneWidget);
    await tester.tap(find.text('숫자 카드'));
    await tester.pumpAndSettle();
    expect(find.text('몇 문제를 풀어 볼까?'), findsOneWidget);
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    expect(find.text('어떤 놀이를 해 볼까?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('위치 찾기는 십자가 틀과 2행 3열 보기를 쓴다', (tester) async {
    await open(tester, const EarlyMathShapePlayScreen());
    await tester.tap(find.text('위치 찾기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('early-math-position-cross')), findsOneWidget);
    expect(find.byKey(const Key('early-math-shape-scene')), findsNothing);
    final cross = tester.getTopLeft(
      find.byKey(const Key('early-math-position-cross')),
    );
    final up = tester.getTopLeft(find.text('위'));
    final down = tester.getTopLeft(find.text('아래'));
    final left = tester.getTopLeft(find.text('왼쪽'));
    final right = tester.getTopLeft(find.text('오른쪽'));
    final center = tester.getTopLeft(find.text('중앙'));
    expect(cross.dx, lessThan(up.dx));
    expect(up.dy, lessThan(down.dy - 8));
    expect((up.dy - left.dy).abs(), lessThan(12));
    expect((up.dy - right.dy).abs(), lessThan(12));
    expect((down.dy - center.dy).abs(), lessThan(12));
    expect(left.dx, lessThan(right.dx));
    expect(find.text('⭐'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('십자 모형 자리를 누르면 위치 이름을 읽어 준다', (tester) async {
    final tts = _RecordingTts();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [wordTtsServiceProvider.overrideWithValue(tts)],
        child: const MaterialApp(home: EarlyMathShapePlayScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('위치 찾기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    const names = ['위', '아래', '왼쪽', '오른쪽', '중앙'];
    final centers = <String, Offset>{};
    for (final name in names) {
      final spot = find.byKey(ValueKey('early-math-position-spot-$name'));
      centers[name] = tester.getCenter(spot);
      await tester.tap(spot);
      await tester.pump();
    }

    expect(tts.spoken.sublist(tts.spoken.length - 5), names);
    expect(centers['위']!.dy, lessThan(centers['중앙']!.dy));
    expect(centers['아래']!.dy, greaterThan(centers['중앙']!.dy));
    expect(centers['왼쪽']!.dx, lessThan(centers['중앙']!.dx));
    expect(centers['오른쪽']!.dx, greaterThan(centers['중앙']!.dx));
    expect(find.text('정답이면 한 번 더 눌러 줘요.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('놀이 결과에는 맞힌 수와 틀린 수가 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EarlyMathResultView(
          title: '모양과 위치 놀이',
          correct: 8,
          total: 10,
          onAgain: _noop,
          onLeave: _noop,
        ),
      ),
    );
    expect(find.text('8/10'), findsOneWidget);
    expect(find.text('정말 잘했어!'), findsOneWidget);
    expect(find.text('문제 수'), findsOneWidget);
    expect(find.text('맞힌 수'), findsOneWidget);
    expect(find.text('틀린 수'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('다시 하기'), findsOneWidget);
  });
}

void _noop() {}

class _RecordingTts extends WordTtsService {
  final spoken = <String>[];

  @override
  Future<void> speakKorean(String text, {double rate = 0.45, double? volume}) async {
    spoken.add(text);
  }
}
