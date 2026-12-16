import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/app_update_repository.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/widgets/update_notice_gate.dart';

class _FakeUpdateRepository implements AppUpdateRepository {
  AppUpdateInfo? update;

  @override
  Future<AppUpdateInfo?> loadAvailableUpdate() async => update;
}

const _account = GoogleAccountSnapshot(
  id: 'user-1',
  email: 'student@example.com',
  displayName: '학생',
);

void main() {
  testWidgets('로그인 상태에서 새 버전이 있으면 닫을 수 있는 안내를 보여 준다', (tester) async {
    final repository = _FakeUpdateRepository()
      ..update = const AppUpdateInfo(
        latestVersion: '0.1.7',
        latestBuild: 39,
        notes: '안정성 개선',
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdateRepositoryProvider.overrideWithValue(repository),
          googleAccountProvider.overrideWithValue(_account),
        ],
        child: const MaterialApp(
          home: UpdateNoticeGate(
            child: Scaffold(body: Text('학습 화면')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('새 버전이 나왔어요'), findsOneWidget);
    expect(find.text('지금 업데이트'), findsOneWidget);
    expect(find.text('나중에'), findsOneWidget);
    expect(find.textContaining('0.1.7+39'), findsOneWidget);
    expect(find.textContaining('안정성 개선'), findsOneWidget);
    expect(find.text('학습 화면'), findsOneWidget);
    expect(find.text('필수 업데이트가 있어요'), findsNothing);

    await tester.tap(find.text('나중에'));
    await tester.pumpAndSettle();

    expect(find.text('새 버전이 나왔어요'), findsNothing);
    expect(find.text('학습 화면'), findsOneWidget);
  });

  testWidgets('로그인하지 않았으면 업데이트 안내를 띄우지 않는다', (tester) async {
    final repository = _FakeUpdateRepository()
      ..update = const AppUpdateInfo(
        latestVersion: '0.1.7',
        latestBuild: 39,
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdateRepositoryProvider.overrideWithValue(repository),
          googleAccountProvider.overrideWithValue(null),
        ],
        child: const MaterialApp(
          home: UpdateNoticeGate(
            child: Scaffold(body: Text('학습 화면')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('새 버전이 나왔어요'), findsNothing);
    expect(find.text('필수 업데이트가 있어요'), findsNothing);
    expect(find.text('학습 화면'), findsOneWidget);
  });
}
