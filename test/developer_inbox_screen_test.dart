import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/counsel/data/developer_message_repository.dart';
import 'package:morpheusmath/features/counsel/presentation/developer_inbox_screen.dart';

const _admin = GoogleAccountSnapshot(
  id: 'admin',
  email: 'morpheschool@gmail.com',
  displayName: '교장',
);

const _student = GoogleAccountSnapshot(
  id: 'student',
  email: 'student@example.com',
  displayName: '은솔',
);

Future<DeveloperMessageRepository> _seededRepo() async {
  final db = FakeFirebaseFirestore();
  final repo = DeveloperMessageRepository(
    firestore: db,
    currentUid: () => 'u1',
    currentEmail: () => 'student@example.com',
  );
  await repo.send(
    body: '칠판이 가려요',
    nickname: '은솔',
    grade: '초3',
    appVersion: '0.1.4+32',
  );
  return repo;
}

Widget _app({
  required GoogleAccountSnapshot? account,
  required DeveloperMessageRepository repo,
}) {
  return ProviderScope(
    overrides: [googleAccountProvider.overrideWithValue(account)],
    child: MaterialApp(home: DeveloperInboxScreen(repository: repo)),
  );
}

void main() {
  testWidgets('일반 학생에게는 쪽지 목록이 보이지 않는다', (tester) async {
    final repo = await _seededRepo();
    await tester.pumpWidget(_app(account: _student, repo: repo));
    await tester.pump();

    expect(find.text('개발자 계정만 볼 수 있어요.'), findsOneWidget);
    expect(find.text('은솔 · 초3'), findsNothing);
    expect(find.text('칠판이 가려요'), findsNothing);
  });

  testWidgets('개발자 계정은 목록을 보고 열어 읽음 표시와 메모를 남긴다', (tester) async {
    final repo = await _seededRepo();
    await tester.pumpWidget(_app(account: _admin, repo: repo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('받은 쪽지함'), findsOneWidget);
    expect(find.text('은솔 · 초3'), findsOneWidget);
    expect(find.text('개발자 계정만 볼 수 있어요.'), findsNothing);

    await tester.tap(find.text('은솔 · 초3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('쪽지 보기'), findsOneWidget);
    expect(find.text('칠판이 가려요'), findsOneWidget);
    expect((await repo.list()).single.read, isTrue);

    await tester.enterText(
      find.byKey(const Key('developer-reply-field')),
      '확인했어요',
    );
    await tester.tap(find.text('메모 저장'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('메모를 저장했어요.'), findsOneWidget);
    expect((await repo.list()).single.reply, '확인했어요');
  });
}
