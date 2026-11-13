import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Fake implements CloudSyncService {
  @override
  bool get isCloudAvailable => true;
  @override
  ProgressSummary buildLocalProgress() => const ProgressSummary();
  @override
  Future<CloudUserProfile?> fetchUser(String uid) async =>
      CloudUserProfile.fromMap(uid, {'displayName': uid});
}

void main() {
  late FakeFirebaseFirestore db;
  late SharedPreferences prefs;
  MockFirebaseAuth auth(String uid) =>
      MockFirebaseAuth(mockUser: MockUser(uid: uid), signedIn: true);
  FriendRepository friends(String uid) =>
      FriendRepository(_Sync(), prefs, firestore: db, auth: auth(uid));
  AssignmentRepository assignments(String uid) => AssignmentRepository(
    sync: _Sync(),
    prefs: prefs,
    firestore: db,
    auth: auth(uid),
  );
  Future<void> seed({bool teacher = false}) =>
      db.collection('friendships').doc('a_b').set({
        'uids': ['a', 'b'],
        'status': 'accepted',
        'relation': teacher ? 'teacher_student' : 'friend',
        if (teacher) 'teacherUid': 'a',
        if (teacher) 'studentUid': 'b',
        'createdAt': '2026-09-17T10:00:00',
      });
  setUp(() async {
    db = FakeFirebaseFirestore();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test(
    'relationship remains friend until recipient accepts the change',
    () async {
      await seed();
      expect(
        await friends('a').sendRelationChange('b', RelationOffer.iAmTeacher),
        isNull,
      );
      expect(
        (await friends('a').listFriends()).single.relation,
        FriendshipRelation.friend,
      );
      final request = (await friends('b').incomingRequests()).single;
      expect(request.isRelationChange, isTrue);
      await friends('b').acceptRequest(request.id);
      expect((await friends('a').listMyStudents()).single.uid, 'b');
      expect(
        (await friends('b').listFriends()).single.isMyTeacher('b'),
        isTrue,
      );
      expect(
        await friends('b').sendRelationChange('a', RelationOffer.friend),
        isNull,
      );
      await friends(
        'a',
      ).acceptRequest((await friends('a').incomingRequests()).single.id);
      expect(
        (await friends('a').listFriends()).single.relation,
        FriendshipRelation.friend,
      );
      expect(await friends('a').listMyStudents(), isEmpty);
    },
  );

  test(
    'recipient teacher role is set correctly after a student proposal',
    () async {
      await seed();
      expect(
        await friends('b').sendRelationChange('a', RelationOffer.iAmStudent),
        isNull,
      );
      await friends(
        'a',
      ).acceptRequest((await friends('a').incomingRequests()).single.id);
      expect((await friends('a').listMyStudents()).single.uid, 'b');
    },
  );

  test('rejecting a change preserves original relationship', () async {
    await seed();
    await friends('a').sendRelationChange('b', RelationOffer.iAmTeacher);
    await friends(
      'b',
    ).rejectRequest((await friends('b').incomingRequests()).single.id);
    expect(
      (await friends('a').listFriends()).single.relation,
      FriendshipRelation.friend,
    );
  });

  test('stale relationship proposal cannot overwrite newer data', () async {
    await seed();
    await friends('a').sendRelationChange('b', RelationOffer.iAmTeacher);
    final request = (await friends('b').incomingRequests()).single;
    await db.collection('friendships').doc('a_b').update({
      'updatedAt': 'newer',
    });
    await expectLater(friends('b').acceptRequest(request.id), throwsStateError);
    expect(
      (await friends('a').listFriends()).single.relation,
      FriendshipRelation.friend,
    );
  });

  test('same relation does not create a request', () async {
    await seed();
    expect(
      await friends('a').sendRelationChange('b', RelationOffer.friend),
      contains('같은 관계'),
    );
    expect((await db.collection('friendRequests').get()).docs, isEmpty);
  });

  for (final subject in HomeworkSubject.values) {
    test(
      'custom title homework, receiver completion and teacher notification: ${subject.name}',
      () async {
        await seed(teacher: true);
        expect(
          await assignments('a').assignHomework(
            studentUid: 'b',
            subject: subject,
            stageId: '',
            titleKo: '오늘 복습하기',
          ),
          isNull,
        );
        final homework = (await assignments('b').listMyHomework()).single;
        expect(homework.isCustom, isTrue);
        expect(homework.subject, subject);
        expect(await assignments('b').markComplete(homework.id), isNull);
        expect(
          (await assignments('a').listStudentHomework('b')).single.status,
          HomeworkStatus.completed,
        );
        final mail = (await db.collection('progressMails').get()).docs.single
            .data();
        expect(mail['toUid'], 'a');
        expect(mail['kind'], 'assignmentComplete');
        expect(mail.containsKey('completedScore'), isFalse);
      },
    );
  }

  test('friend without teacher role cannot assign homework', () async {
    await seed();
    expect(
      await assignments('a').assignHomework(
        studentUid: 'b',
        subject: HomeworkSubject.history,
        stageId: '',
        titleKo: '복습',
      ),
      isNotNull,
    );
    expect((await db.collection('assignments').get()).docs, isEmpty);
  });

  test(
    'stage homework respects minimum score and completion identity',
    () async {
      await seed(teacher: true);
      await assignments('a').assignHomework(
        studentUid: 'b',
        subject: HomeworkSubject.science,
        stageId: 'stage',
        titleKo: '과학',
        minScore: 80,
      );
      final id = (await assignments('b').listMyHomework()).single.id;
      expect(await assignments('b').markComplete(id), isNotNull);
      expect(await assignments('b').markComplete(id, score: 70), isNotNull);
      expect(await assignments('a').markComplete(id, score: 100), isNotNull);
      expect(await assignments('b').markComplete(id, score: 85), isNull);
      expect(
        (await assignments('b').listMyHomework()).single.completedScore,
        85,
      );
      expect(await assignments('b').markComplete(id, score: 100), isNotNull);
      expect((await db.collection('progressMails').get()).docs, hasLength(1));
    },
  );

  test('six-subject snapshot round trip and legacy compatibility', () {
    final p = ProgressSummary.fromMap(const {'mathLevelsCompleted': 2});
    expect(p.subjects.length, 7);
    expect(p.science.levelsCompleted, 0);
    final full = ProgressSummary.fromMap(
      const ProgressSummary(
        science: SubjectProgress(levelsCompleted: 3),
      ).toMap(),
    );
    expect(full.science.levelsCompleted, 3);
  });

  test('school records retain best scores and average all units', () async {
    final records = SchoolRecordRepository(prefs);
    await records.save(subject: 'history', stageId: 'one', score: 80);
    await records.save(subject: 'history', stageId: 'one', score: 20);
    await records.save(subject: 'history', stageId: 'two', score: 100);
    expect(records.summary('history').levelsCompleted, 2);
    expect(records.summary('history').bestAvgScore, 90);
    expect(records.summary('history').recentLevels.first.at, isNotNull);
  });
}
