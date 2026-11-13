import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/free_homework_send.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/social/domain/homework_send_cost.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const email = 'teacher@example.com';

  group('FreeHomeworkSendPolicy', () {
    test('무료 한도는 10번', () {
      expect(IapConfig.freeHomeworkSendLimit, 10);
      expect(FreeHomeworkSendPolicy.limit, 10);
    });

    test('남은 횟수 계산 (음수·초과 방어)', () {
      expect(FreeHomeworkSendPolicy.remaining(0), 10);
      expect(FreeHomeworkSendPolicy.remaining(3), 7);
      expect(FreeHomeworkSendPolicy.remaining(10), 0);
      expect(FreeHomeworkSendPolicy.remaining(15), 0);
      expect(FreeHomeworkSendPolicy.remaining(-2), 10);
    });

    test('10번 쓰면 소진, 9번까지는 보낼 수 있음', () {
      expect(FreeHomeworkSendPolicy.isExhausted(9), isFalse);
      expect(FreeHomeworkSendPolicy.isExhausted(10), isTrue);
      expect(
        FreeHomeworkSendPolicy.access(unlimited: false, used: 9),
        HomeworkSendAccess.free,
      );
      expect(
        FreeHomeworkSendPolicy.access(unlimited: false, used: 10),
        HomeworkSendAccess.exhausted,
      );
      expect(FreeHomeworkSendPolicy.canSend(unlimited: false, used: 10), isFalse);
    });

    test('구독·관리자는 사용 횟수와 무관하게 무제한', () {
      expect(
        FreeHomeworkSendPolicy.access(unlimited: true, used: 999),
        HomeworkSendAccess.unlimited,
      );
      expect(FreeHomeworkSendPolicy.canSend(unlimited: true, used: 999), isTrue);
    });

    test('서버·로컬이 다르면 큰 값', () {
      expect(FreeHomeworkSendPolicy.merge(3, 5), 5);
      expect(FreeHomeworkSendPolicy.merge(7, 2), 7);
      expect(FreeHomeworkSendPolicy.merge(null, 4), 4);
      expect(FreeHomeworkSendPolicy.merge(null, null), 0);
      expect(FreeHomeworkSendPolicy.parseServerValue(4.0), 4);
      expect(FreeHomeworkSendPolicy.parseServerValue('x'), 0);
    });

    test('안내 문구', () {
      expect(
        FreeHomeworkSendPolicy.remainingLabelKo(3),
        '무료 숙제 보내기 7/10번 남음',
      );
      expect(
        FreeHomeworkSendPolicy.sentMessageKo(3),
        '숙제를 보냈습니다. (무료 숙제 보내기 7번 남음)',
      );
      expect(
        FreeHomeworkSendPolicy.exhaustedMessageKo,
        '무료 숙제 보내기 10번을 모두 사용했습니다.',
      );
    });
  });

  group('TeacherEntitlement (무료 좌석·무제한 여부)', () {
    test('미구독 선생님: 학생 3명까지 연결·숙제, 별은 학생당 1개', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(TeacherEntitlement.seatLimit(email, prefs), 3);
      expect(
        TeacherEntitlement.canAddStudent(email, prefs, currentStudentCount: 2),
        isTrue,
      );
      expect(
        TeacherEntitlement.canAddStudent(email, prefs, currentStudentCount: 3),
        isFalse,
      );
      // 예전에 더 많이 연결한 선생님: 연결은 남고 새로 추가만 막힌다.
      expect(
        TeacherEntitlement.canAddStudent(email, prefs, currentStudentCount: 40),
        isFalse,
      );
      expect(TeacherEntitlement.maxHomeworkRecipients(email, prefs), 3);
      expect(
        TeacherEntitlement.canSendHomeworkTo(email, prefs, recipientCount: 3),
        isTrue,
      );
      expect(
        TeacherEntitlement.canSendHomeworkTo(email, prefs, recipientCount: 4),
        isFalse,
      );
      expect(
        HomeworkSendCost.yellowStars(studentCount: 3, teacherPaid: false),
        3,
      );
      expect(TeacherEntitlement.homeworkSendSkipsStars(email, prefs), isFalse);
      expect(TeacherEntitlement.hasUnlimitedHomeworkSends(email, prefs), isFalse);
    });

    test('미구독이면 남은 좌석 팩 값이 있어도 3명', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.teacherSeatPacks: 1,
      });
      final prefs = await SharedPreferences.getInstance();
      expect(TeacherEntitlement.seatLimit(email, prefs), 3);
    });

    test('구독 선생님: 숙제 무제한, 좌석 10 + 팩(최대 20)', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.teacherSubActive: true,
        StorageKeys.teacherSeatPacks: 1,
      });
      final prefs = await SharedPreferences.getInstance();
      expect(TeacherEntitlement.hasUnlimitedHomeworkSends(email, prefs), isTrue);
      expect(TeacherEntitlement.homeworkSendSkipsStars(email, prefs), isTrue);
      expect(TeacherEntitlement.seatLimit(email, prefs), 20);
      expect(
        TeacherEntitlement.canAddStudent(email, prefs, currentStudentCount: 50),
        isTrue,
      );
      expect(TeacherEntitlement.maxHomeworkRecipients(email, prefs), isNull);
      expect(
        HomeworkSendCost.yellowStars(studentCount: 30, teacherPaid: true),
        0,
      );
    });

    test('관리자: 숙제·좌석 무제한', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const admin = AdminConfig.googleEmail;
      expect(TeacherEntitlement.hasUnlimitedHomeworkSends(admin, prefs), isTrue);
      expect(TeacherEntitlement.homeworkSendSkipsStars(admin, prefs), isTrue);
      expect(TeacherEntitlement.seatLimit(admin, prefs), isNull);
      expect(
        TeacherEntitlement.canAddStudent(admin, prefs, currentStudentCount: 500),
        isTrue,
      );
    });
  });

  group('FreeHomeworkSendCounter', () {
    test('로그인 없으면 로컬 카운터만 +1', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final counter = FreeHomeworkSendCounter(
        prefs: prefs,
        firestore: FakeFirebaseFirestore(),
        auth: MockFirebaseAuth(),
      );
      expect(await counter.recordSuccessfulSend(email: email), 1);
      expect(await counter.recordSuccessfulSend(email: email), 2);
      expect(counter.cachedUsed(email: email), 2);
      expect(await counter.refresh(email: email), 2);
    });

    test('로그인 시 users/{uid}.freeHomeworkSendsUsed 를 1씩 증가', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      final counter = FreeHomeworkSendCounter(
        prefs: prefs,
        firestore: db,
        auth: MockFirebaseAuth(
          mockUser: MockUser(uid: 'u1', email: email),
          signedIn: true,
        ),
      );
      expect(await counter.recordSuccessfulSend(email: email), 1);
      expect(await counter.recordSuccessfulSend(email: email), 2);
      final snap = await db.collection('users').doc('u1').get();
      expect(snap.data()?[FreeHomeworkSendCounter.serverField], 2);
    });

    test('재설치(로컬 0)여도 서버 값을 믿고, 로컬이 크면 서버를 올림', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('u1').set({
        FreeHomeworkSendCounter.serverField: 10,
      });
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'u1', email: email),
        signedIn: true,
      );
      final counter = FreeHomeworkSendCounter(
        prefs: prefs,
        firestore: db,
        auth: auth,
      );
      final used = await counter.refresh(email: email);
      expect(used, 10);
      expect(counter.cachedUsed(email: email), 10);
      expect(FreeHomeworkSendPolicy.isExhausted(used), isTrue);

      // 로컬이 더 큰 경우 (서버 반영 실패 후 등)
      await prefs.setInt(FreeHomeworkSendCounter.cacheKeyFor(email), 12);
      expect(await counter.refresh(email: email), 12);
      final snap = await db.collection('users').doc('u1').get();
      expect(snap.data()?[FreeHomeworkSendCounter.serverField], 12);
    });

    test('로컬 캐시는 계정(이메일)별로 분리', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final counter = FreeHomeworkSendCounter(
        prefs: prefs,
        firestore: FakeFirebaseFirestore(),
        auth: MockFirebaseAuth(),
      );
      await counter.recordSuccessfulSend(email: 'a@example.com');
      expect(counter.cachedUsed(email: 'A@example.com'), 1);
      expect(counter.cachedUsed(email: 'b@example.com'), 0);
    });
  });
}
