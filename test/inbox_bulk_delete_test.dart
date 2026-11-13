import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/widgets/inbox_bulk_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Fake implements CloudSyncService {}

ProgressMail _mail(String id, {bool read = false}) => ProgressMail(
  id: id,
  fromUid: 'a',
  toUid: 'me',
  fromName: '친구',
  subject: id,
  progress: const ProgressSummary(),
  read: read,
);

GiftMail _gift(String id, {bool claimed = false}) => GiftMail(
  id: id,
  fromUid: 'admin',
  toUid: 'me',
  fromName: '관리자',
  subject: id,
  redStars: 3,
  claimed: claimed,
);

void main() {
  group('InboxBulkPlan', () {
    test('selected: 고른 우편만, 미수령 선물은 제외하고 개수를 센다', () {
      final plan = InboxBulkPlan.selected(
        selectedMailIds: {'m1', 'ghost'},
        selectedGiftIds: {'gOpen', 'gDone'},
        mails: [_mail('m1'), _mail('m2', read: true)],
        gifts: [_gift('gOpen'), _gift('gDone', claimed: true)],
      );
      expect(plan.mailIds, ['m1']);
      expect(plan.giftIds, ['gDone']);
      expect(plan.skippedUnclaimed, 1);
      expect(plan.deletableCount, 2);
    });

    test('selected: 이 기기에서 받은 선물은 지울 수 있다', () {
      final plan = InboxBulkPlan.selected(
        selectedMailIds: const {},
        selectedGiftIds: {'gOpen'},
        mails: const [],
        gifts: [_gift('gOpen')],
        locallyClaimed: const {'gOpen'},
      );
      expect(plan.giftIds, ['gOpen']);
      expect(plan.skippedUnclaimed, 0);
    });

    test('readOnly: 읽은 메일과 받은 선물만, 미수령 선물은 건너뛴다', () {
      final plan = InboxBulkPlan.readOnly(
        mails: [_mail('unread'), _mail('read', read: true)],
        gifts: [_gift('open'), _gift('done', claimed: true)],
      );
      expect(plan.mailIds, ['read']);
      expect(plan.giftIds, ['done']);
      expect(plan.skippedUnclaimed, 1);
    });

    test('모두 미수령이면 지울 것이 없다', () {
      final plan = InboxBulkPlan.selected(
        selectedMailIds: const {},
        selectedGiftIds: {'a', 'b'},
        mails: const [],
        gifts: [_gift('a'), _gift('b')],
      );
      expect(plan.isEmpty, isTrue);
      expect(plan.skippedUnclaimed, 2);
    });

    test('안내 문구', () {
      const plan = InboxBulkPlan(
        mailIds: ['a', 'b'],
        giftIds: ['c'],
        skippedUnclaimed: 2,
      );
      expect(
        inboxBulkConfirmText(plan),
        '3개의 우편을 삭제할까요? 삭제한 우편은 되돌릴 수 없어요.\n\n'
        '2개는 받지 않은 보상이 있어 남겨 두었어요.',
      );
      expect(
        inboxBulkConfirmText(const InboxBulkPlan(mailIds: ['a'])),
        '1개의 우편을 삭제할까요? 삭제한 우편은 되돌릴 수 없어요.',
      );
    });
  });

  group('FriendRepository.deleteInboxItems', () {
    late FakeFirebaseFirestore db;
    late SharedPreferences prefs;

    Future<FriendRepository> repo() async => FriendRepository(
      _Sync(),
      prefs,
      firestore: db,
      auth: MockFirebaseAuth(mockUser: MockUser(uid: 'me'), signedIn: true),
    );

    Future<void> seedMail(String id, {bool read = false, String to = 'me'}) =>
        db.collection('progressMails').doc(id).set({
          'fromUid': 'sender',
          'toUid': to,
          'fromName': '보낸 사람',
          'subject': id,
          'progress': const ProgressSummary().toMap(),
          'read': read,
          'createdAt': '2026-11-10T10:00:00',
        });

    Future<void> seedGift(String id, {bool claimed = false}) =>
        db.collection('giftMails').doc(id).set({
          'fromUid': 'admin',
          'toUid': 'me',
          'fromName': '관리자',
          'subject': id,
          'redStars': 4,
          'claimed': claimed,
          'createdAt': '2026-11-10T10:00:00',
        });

    setUp(() async {
      db = FakeFirebaseFirestore();
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('선택한 우편만 지운다 (읽지 않은 메일도 선택하면 지워진다)', () async {
      final me = await repo();
      await seedMail('m1');
      await seedMail('m2', read: true);
      await seedMail('m3');
      final r = await me.deleteInboxItems(mailIds: ['m1', 'm2']);
      expect(r.deleted, 2);
      expect((await me.listInbox()).map((m) => m.id), ['m3']);
    });

    test('미수령 선물은 서버 상태를 다시 확인해 남겨 둔다', () async {
      final me = await repo();
      await seedGift('open');
      await seedGift('done', claimed: true);
      final r = await me.deleteInboxItems(giftIds: ['open', 'done']);
      expect(r.deletedGiftIds, ['done']);
      expect(r.skippedUnclaimed, 1);
      expect((await me.listGiftInbox()).map((g) => g.id), ['open']);
    });

    test('남의 우편은 id를 넘겨도 지우지 않는다', () async {
      final me = await repo();
      await seedMail('other', read: true, to: 'someone');
      final r = await me.deleteInboxItems(mailIds: ['other']);
      expect(r.deleted, 0);
      expect(
        (await db.collection('progressMails').doc('other').get()).exists,
        isTrue,
      );
    });

    test('deleteReadInbox는 읽은 것과 받은 선물만 지운다', () async {
      final me = await repo();
      await seedMail('unread');
      await seedMail('read', read: true);
      await seedGift('open');
      await seedGift('done', claimed: true);
      expect(await me.deleteReadInbox(), 2);
      expect((await me.listInbox()).map((m) => m.id), ['unread']);
      expect((await me.listGiftInbox()).map((g) => g.id), ['open']);
    });

    test('450개를 넘어도 여러 batch로 모두 지운다', () async {
      final me = await repo();
      for (var i = 0; i < 460; i++) {
        await seedMail('m$i', read: true);
      }
      final r = await me.deleteInboxItems(
        mailIds: [for (var i = 0; i < 460; i++) 'm$i'],
      );
      expect(r.deleted, 460);
      expect(await me.listInbox(), isEmpty);
    });
  });

  group('InboxBulkBar', () {
    Future<void> pump(
      WidgetTester tester, {
      required bool selecting,
      int selected = 0,
      bool allSelected = false,
      int readCount = 2,
      List<String>? log,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InboxBulkBar(
              selecting: selecting,
              selectedCount: selected,
              allSelected: allSelected,
              busy: false,
              readCount: readCount,
              onStartSelect: () => log?.add('start'),
              onCancel: () => log?.add('cancel'),
              onToggleAll: () => log?.add('all'),
              onDeleteSelected: () => log?.add('delete'),
              onDeleteRead: () => log?.add('read'),
            ),
          ),
        ),
      );
    }

    testWidgets('평소에는 선택·읽은 우편 모두 삭제 버튼', (tester) async {
      final log = <String>[];
      await pump(tester, selecting: false, log: log);
      expect(find.text('선택'), findsOneWidget);
      expect(find.text('읽은 우편 모두 삭제'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('inbox-select-start')));
      await tester.tap(find.byKey(const ValueKey('inbox-delete-read')));
      expect(log, ['start', 'read']);
    });

    testWidgets('읽은 우편이 없으면 읽은 우편 삭제 버튼을 숨긴다', (tester) async {
      await pump(tester, selecting: false, readCount: 0);
      expect(find.text('읽은 우편 모두 삭제'), findsNothing);
    });

    testWidgets('선택 모드: 개수 표시, 0개면 선택 삭제 비활성', (tester) async {
      await pump(tester, selecting: true, selected: 0);
      expect(find.text('선택 0개'), findsOneWidget);
      expect(find.text('전체 선택'), findsOneWidget);
      final btn = tester.widget<FilledButton>(
        find.byKey(const ValueKey('inbox-delete-selected')),
      );
      expect(btn.onPressed, isNull);
    });

    testWidgets('선택 모드: 전체 해제 문구와 동작', (tester) async {
      final log = <String>[];
      await pump(
        tester,
        selecting: true,
        selected: 3,
        allSelected: true,
        log: log,
      );
      expect(find.text('선택 3개'), findsOneWidget);
      expect(find.text('전체 해제'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('inbox-select-all')));
      await tester.tap(find.byKey(const ValueKey('inbox-delete-selected')));
      await tester.tap(find.byKey(const ValueKey('inbox-select-cancel')));
      expect(log, ['all', 'delete', 'cancel']);
    });
  });

  group('confirmAndDeleteInbox', () {
    late FakeFirebaseFirestore db;
    late FriendRepository me;

    Future<void> seed() async {
      for (final id in ['m1', 'm2']) {
        await db.collection('progressMails').doc(id).set({
          'fromUid': 's',
          'toUid': 'me',
          'fromName': 'x',
          'subject': id,
          'progress': const ProgressSummary().toMap(),
          'read': true,
          'createdAt': '2026-11-10T10:00:00',
        });
      }
      await db.collection('giftMails').doc('open').set({
        'fromUid': 'admin',
        'toUid': 'me',
        'fromName': 'x',
        'subject': 'open',
        'redStars': 2,
        'claimed': false,
        'createdAt': '2026-11-10T10:00:00',
      });
    }

    setUp(() async {
      db = FakeFirebaseFirestore();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      me = FriendRepository(
        _Sync(),
        prefs,
        firestore: db,
        auth: MockFirebaseAuth(mockUser: MockUser(uid: 'me'), signedIn: true),
      );
      await seed();
    });

    Future<InboxBulkDeleteResult?> open(
      WidgetTester tester,
      InboxBulkPlan plan,
    ) async {
      InboxBulkDeleteResult? out;
      var done = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  out = await confirmAndDeleteInbox(
                    context,
                    repository: me,
                    plan: plan,
                  );
                  done = true;
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(done, isFalse); // 확인창이 떠 있다
      return out;
    }

    testWidgets('확인창 문구와 미수령 안내', (tester) async {
      await open(
        tester,
        const InboxBulkPlan(
          mailIds: ['m1', 'm2'],
          skippedUnclaimed: 1,
        ),
      );
      expect(
        find.textContaining('2개의 우편을 삭제할까요? 삭제한 우편은 되돌릴 수 없어요.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('1개는 받지 않은 보상이 있어 남겨 두었어요'),
        findsOneWidget,
      );
      expect(find.text('취소'), findsOneWidget);
      expect(find.text('삭제'), findsOneWidget);
    });

    testWidgets('취소하면 아무것도 지워지지 않는다', (tester) async {
      await open(
        tester,
        const InboxBulkPlan(mailIds: ['m1', 'm2'], giftIds: []),
      );
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect((await db.collection('progressMails').get()).docs.length, 2);
      expect((await db.collection('giftMails').get()).docs.length, 1);
    });

    testWidgets('삭제를 누르면 고른 우편만 지워지고 미수령 선물은 남는다', (tester) async {
      await open(
        tester,
        const InboxBulkPlan(mailIds: ['m1'], giftIds: ['open']),
      );
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      final ids = (await db.collection('progressMails').get()).docs.map(
        (d) => d.id,
      );
      expect(ids, ['m2']);
      // plan에 잘못 들어온 미수령 선물도 서버 확인으로 남는다
      expect((await db.collection('giftMails').doc('open').get()).exists, isTrue);
    });

    testWidgets('지울 것이 없고 미수령만 있으면 안내만 보여 준다', (tester) async {
      var deleted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  final r = await confirmAndDeleteInbox(
                    context,
                    repository: me,
                    plan: const InboxBulkPlan(skippedUnclaimed: 3),
                    onDeleting: () => deleted = true,
                  );
                  expect(r, isNull);
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('삭제할 우편이 없어요'), findsOneWidget);
      expect(find.textContaining('3개는 받지 않은 보상이 있어 남겨 두었어요'), findsOneWidget);
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(deleted, isFalse);
      expect((await db.collection('progressMails').get()).docs.length, 2);
    });
  });
}
