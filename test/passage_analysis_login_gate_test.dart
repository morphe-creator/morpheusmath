import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/passage_analysis_login_gate.dart';

void main() {
  late List<bool> results;

  Future<void> pumpGate(
    WidgetTester tester, {
    required bool isLoggedIn,
    Future<bool> Function()? onLogin,
  }) async {
    results = [];
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, _) => Scaffold(
            body: TextButton(
              key: const ValueKey('start-analysis'),
              onPressed: () async {
                final ok = await ensurePassageAnalysisSignedIn(
                  context,
                  isLoggedIn: isLoggedIn,
                  onLogin: onLogin,
                );
                results.add(ok);
              },
              child: const Text('start'),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.shop,
          builder: (_, _) => const Scaffold(
            body: Text('shop-login'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets('로그인되지 않으면 안내창이 뜨고 분석은 시작하지 않는다', (tester) async {
    await pumpGate(tester, isLoggedIn: false);
    await tester.tap(find.byKey(const ValueKey('start-analysis')));
    await tester.pumpAndSettle();

    expect(find.text('지문분석은 로그인 후 사용할 수 있어요'), findsOneWidget);
    expect(find.byKey(const ValueKey('passage-analysis-login-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('passage-analysis-login-cancel')), findsOneWidget);
    expect(find.text('shop-login'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('passage-analysis-login-cancel')));
    await tester.pumpAndSettle();

    expect(find.text('지문분석은 로그인 후 사용할 수 있어요'), findsNothing);
    expect(results, [false]);
    expect(find.text('shop-login'), findsNothing);
  });

  testWidgets('안내창에서 로그인하기를 누르면 구글 로그인을 실행하고 매점으로 가지 않는다', (tester) async {
    var loginCalls = 0;
    await pumpGate(
      tester,
      isLoggedIn: false,
      onLogin: () async {
        loginCalls += 1;
        return true;
      },
    );
    await tester.tap(find.byKey(const ValueKey('start-analysis')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('passage-analysis-login-button')));
    await tester.pumpAndSettle();

    expect(find.text('shop-login'), findsNothing);
    expect(loginCalls, 1);
    expect(results, [true]);
  });

  testWidgets('로그인에 실패하면 분석을 시작하지 않는다', (tester) async {
    var loginCalls = 0;
    await pumpGate(
      tester,
      isLoggedIn: false,
      onLogin: () async {
        loginCalls += 1;
        return false;
      },
    );
    await tester.tap(find.byKey(const ValueKey('start-analysis')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('passage-analysis-login-button')));
    await tester.pumpAndSettle();

    expect(find.text('shop-login'), findsNothing);
    expect(loginCalls, 1);
    expect(results, [false]);
  });

  testWidgets('로그인되어 있으면 안내창 없이 분석을 시작할 수 있다', (tester) async {
    await pumpGate(tester, isLoggedIn: true);
    await tester.tap(find.byKey(const ValueKey('start-analysis')));
    await tester.pumpAndSettle();

    expect(find.text('지문분석은 로그인 후 사용할 수 있어요'), findsNothing);
    expect(results, [true]);
    expect(find.text('shop-login'), findsNothing);
  });

  test('로그인 필요 오류 문구를 알아본다', () {
    expect(
      isPassageAnalysisLoginRequiredError(
        StateError('서버 AI를 사용하려면 Firebase 로그인이 필요합니다.'),
      ),
      isTrue,
    );
    expect(
      isPassageAnalysisLoginRequiredError(StateError('네트워크 오류')),
      isFalse,
    );
  });
}
