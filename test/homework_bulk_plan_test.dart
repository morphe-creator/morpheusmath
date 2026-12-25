import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/homework_bulk_sender.dart';
import 'package:morpheusmath/features/social/data/teacher_roster_tags.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_grade_match.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Fake implements CloudSyncService {
  @override
  bool get isCloudAvailable => true;

  @override
  ProgressSummary buildLocalProgress() => const ProgressSummary();
}

final _now = DateTime(2026, 11, 15, 14);

const _students = [
  RosterStudent(uid: 'b', name: '김초삼', grade: SchoolGrade.e3, group: '2반'),
  RosterStudent(uid: 'c', name: '이초삼', grade: SchoolGrade.e3, openHomework: 2),
  RosterStudent(uid: 'd', name: '박중일', grade: SchoolGrade.m1, group: '2반'),
  RosterStudent(uid: 'e', name: '최미정'),
];

const _addE3 = StagePick(stageId: 'E3-ADD', titleKo: '세 자리 덧셈');
const _subE3 = StagePick(stageId: 'E3-SUB', titleKo: '세 자리 뺄셈');
const _eqM1 = StagePick(stageId: 'M1-EQ', titleKo: '일차방정식');

void main() {
  group('학생 거르기', () {
    final list = [
      ..._students.take(3),
      RosterStudent(
        uid: 'e',
        name: '최미정',
        lastActiveAt: _now.subtract(const Duration(days: 1)),
      ),
      RosterStudent(
        uid: 'f',
        name: '정쉼표',
        grade: SchoolGrade.m1,
        lastActiveAt: _now.subtract(const Duration(days: 10)),
      ),
    ];
    List<String> uids(RosterFilter f) => [
      for (final s in f.apply(list, _now)) s.uid,
    ];

    test('빈 조건은 모두', () {
      expect(uids(const RosterFilter()), ['b', 'c', 'd', 'e', 'f']);
    });
    test('학년', () {
      expect(uids(const RosterFilter(grades: {SchoolGrade.e3})), ['b', 'c']);
      expect(
        uids(
          const RosterFilter(grades: {SchoolGrade.m1}, includeNoGrade: true),
        ),
        ['d', 'e', 'f'],
      );
      expect(uids(const RosterFilter(includeNoGrade: true)), ['e']);
    });
    test('반·이름·남은 숙제·쉰 학생', () {
      expect(uids(const RosterFilter(group: '2반')), ['b', 'd']);
      expect(uids(const RosterFilter(query: '초삼')), ['b', 'c']);
      expect(uids(const RosterFilter(onlyOpenHomework: true)), ['c']);
      // 기록이 없거나 7일 넘게 쉰 학생.
      expect(uids(const RosterFilter(onlyInactive: true)), [
        'b',
        'c',
        'd',
        'f',
      ]);
      expect(
        uids(const RosterFilter(grades: {SchoolGrade.m1}, onlyInactive: true)),
        ['d', 'f'],
      );
    });
  });

  test('학년별 묶음: 초→중→고, 학년 미정은 맨 뒤', () {
    final groups = groupStudentsByGrade(_students.reversed);
    expect(groups.map((e) => e.key), [SchoolGrade.e3, SchoolGrade.m1, null]);
    expect(groups.first.value.map((s) => s.name), ['김초삼', '이초삼']);
    expect(gradeLabelKo(null), '학년 미정');
  });

  group('보내기 내용(payload)', () {
    test('학년별로 맞춰 보내기: 학생마다 자기 학년 숙제', () {
      final plan = BulkHomeworkPlan.byGrade(
        subject: HomeworkSubject.math,
        students: _students.take(3).toList(),
        stagesByGrade: {
          SchoolGrade.e3: [_addE3, _subE3],
          SchoolGrade.m1: [_eqM1],
        },
        deadlineAt: _now.add(const Duration(days: 2)),
        minScore: 80,
      );
      expect(plan.studentCount, 3);
      expect(plan.assignmentCount, 5);
      expect(plan.groupsMissingStages, isEmpty);
      final p = plan.assignmentPayloads(teacherUid: 't', now: _now);
      final byStudent = <String, List<String>>{};
      for (final m in p) {
        byStudent
            .putIfAbsent(m['studentUid'] as String, () => [])
            .add(m['stageId'] as String);
        expect(m['teacherUid'], 't');
        expect(m['subject'], 'math');
        expect(m['status'], 'assigned');
        expect(m['minScore'], 80);
        expect(m['assignedAt'], _now.toIso8601String());
        expect(
          m['deadlineAt'],
          _now.add(const Duration(days: 2)).toIso8601String(),
        );
      }
      expect(byStudent, {
        'b': ['E3-ADD', 'E3-SUB'],
        'c': ['E3-ADD', 'E3-SUB'],
        'd': ['M1-EQ'],
      });
    });

    test('학년 묶음 숙제를 안 고르면 그 묶음을 알려 준다', () {
      final plan = BulkHomeworkPlan.byGrade(
        subject: HomeworkSubject.math,
        students: _students,
        stagesByGrade: {
          SchoolGrade.e3: [_addE3],
        },
        deadlineAt: _now,
      );
      expect(plan.groupsMissingStages.map((g) => g.label), ['중1', '학년 미정']);
      // 고르지 않은 묶음 학생은 받는 학생 수에 넣지 않는다.
      expect(plan.studentCount, 2);
    });

    test('모두 같은 숙제 · 직접 낸 숙제(빈 stageId)는 목표 점수 없음', () {
      final plan = BulkHomeworkPlan.same(
        subject: HomeworkSubject.word,
        students: _students,
        stages: const [
          _addE3,
          StagePick(stageId: '', titleKo: '단어장 읽기'),
        ],
        deadlineAt: _now,
        minScore: 70,
      );
      final p = plan.assignmentPayloads(teacherUid: 't', now: _now);
      expect(p, hasLength(8));
      expect(
        p
            .where((m) => m['stageId'] == '')
            .every((m) => !m.containsKey('minScore')),
        isTrue,
      );
      expect(p.first['subject'], 'word');
    });

    test('같은 학생·같은 단원은 한 번만', () {
      final plan = BulkHomeworkPlan(
        subject: HomeworkSubject.math,
        deadlineAt: _now,
        groups: const [
          BulkHomeworkGroup(label: 'A', studentUids: ['b'], stages: [_addE3]),
          BulkHomeworkGroup(
            label: 'B',
            studentUids: ['b'],
            stages: [_addE3, _subE3],
          ),
        ],
      );
      expect(plan.assignmentPayloads(teacherUid: 't', now: _now), hasLength(2));
    });
  });

  group('일괄 쓰기 나누기', () {
    Map<String, dynamic> doc(String uid, int i) => {
      'studentUid': uid,
      'stageId': 's$i',
    };

    test('학생 10명씩', () {
      final payloads = [
        for (var s = 0; s < 25; s++)
          for (var i = 0; i < 2; i++) doc('u$s', i),
      ];
      final chunks = AssignmentRepository.chunkBulkPayloads(payloads);
      expect(chunks.map((c) => c.length), [20, 20, 10]);
      for (final c in chunks) {
        expect(
          c.map((m) => m['studentUid']).toSet().length,
          lessThanOrEqualTo(10),
        );
      }
    });

    test('문서 450개씩', () {
      final payloads = [for (var i = 0; i < 1000; i++) doc('u', i)];
      final chunks = AssignmentRepository.chunkBulkPayloads(payloads);
      expect(chunks.map((c) => c.length), [450, 450, 100]);
    });
  });

  group('AssignmentRepository.assignHomeworkPlan', () {
    late FakeFirebaseFirestore db;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      db = FakeFirebaseFirestore();
      for (final s in ['b', 'c', 'd']) {
        await db.collection('friendships').doc('a_$s').set({
          'uids': ['a', s],
          'status': 'accepted',
          'relation': 'teacher_student',
          'teacherUid': 'a',
          'studentUid': s,
        });
      }
    });

    AssignmentRepository repo() => AssignmentRepository(
      sync: _Sync(),
      prefs: prefs,
      firestore: db,
      auth: MockFirebaseAuth(mockUser: MockUser(uid: 'a'), signedIn: true),
    );

    test('학년별 숙제를 한 번에 저장', () async {
      final plan = BulkHomeworkPlan.byGrade(
        subject: HomeworkSubject.math,
        students: _students.take(3).toList(),
        stagesByGrade: {
          SchoolGrade.e3: [_addE3, _subE3],
          SchoolGrade.m1: [_eqM1],
        },
        deadlineAt: DateTime.now().add(const Duration(days: 2)),
      );
      expect(await repo().assignHomeworkPlan(plan), isNull);
      final snap = await db.collection('assignments').get();
      expect(snap.docs, hasLength(5));
      final d = snap.docs.where((x) => x.data()['studentUid'] == 'd').toList();
      expect(d.single.data()['stageId'], 'M1-EQ');
      expect(d.single.data()['titleKo'], '일차방정식');
      // 기존 숙제 목록 읽기로도 그대로 보인다.
      final sent = await repo().listSentByMe();
      expect(countOpenHomework(sent), {'b': 2, 'c': 2, 'd': 1});
    });

    test('고등 학습소 단건과 일괄 숙제는 같은 버전과 ID로 열리고 완료된다', () async {
      final high = MathHomeworkCatalog.byCenter().last;
      final stageId = high.children.first.children.first.leafIds.first;
      expect(ElemHomework.isHighStage(stageId), isTrue);
      final deadline = DateTime.now().add(const Duration(days: 2));
      expect(
        await repo().assignHomework(
          studentUid: 'b',
          subject: HomeworkSubject.math,
          stageId: stageId,
          titleKo: '고등 학습소',
          minScore: 80,
          deadlineAt: deadline,
        ),
        isNull,
      );
      expect(
        await repo().assignHomeworkPlan(
          BulkHomeworkPlan.same(
            subject: HomeworkSubject.math,
            students: [_students[1]],
            stages: [StagePick(stageId: stageId, titleKo: '고등 학습소')],
            minScore: 80,
            deadlineAt: deadline,
          ),
        ),
        isNull,
      );
      final sent = await repo().listSentByMe();
      expect(sent, hasLength(2));
      for (final a in sent) {
        expect(a.stageId, stageId);
        expect(a.minAppVersion, ElemHomework.highMinAppVersion);
        expect(
          ElemHomework.playableTree(
            a.stageId,
            installedVersion: '0.1.7+42',
            assignmentMinVersion: a.minAppVersion,
          ),
          isNull,
        );
        expect(
          ElemHomework.playableTree(
            a.stageId,
            installedVersion: '0.1.8+43',
            assignmentMinVersion: a.minAppVersion,
          )?.stages,
          isNotEmpty,
        );
        expect(
          ElemHomework.playableTree(
            a.stageId,
            installedVersion: '1.1.0+44',
            assignmentMinVersion: a.minAppVersion,
          )?.id,
          ElemHomework.treeIdOf(a.stageId),
        );
        final student = AssignmentRepository(
          sync: _Sync(),
          prefs: prefs,
          firestore: db,
          auth: MockFirebaseAuth(
            mockUser: MockUser(uid: a.studentUid),
            signedIn: true,
          ),
        );
        await student.checkOpenAssignmentsAndNotify(
          stageId: stageId,
          subject: 'math',
          score: 79,
        );
        expect(
          (await student.listMyHomework()).single.status,
          HomeworkStatus.assigned,
        );
        await student.checkOpenAssignmentsAndNotify(
          stageId: stageId,
          subject: 'math',
          score: 80,
        );
        expect(
          (await student.listMyHomework()).single.status,
          HomeworkStatus.completed,
        );
      }
    });

    test('연결 안 된 학생이 섞이면 아무것도 쓰지 않는다', () async {
      final plan = BulkHomeworkPlan.same(
        subject: HomeworkSubject.math,
        students: _students,
        stages: const [_addE3],
        deadlineAt: DateTime.now().add(const Duration(days: 2)),
      );
      expect(await repo().assignHomeworkPlan(plan), '연결된 학생이 아닙니다');
      expect((await db.collection('assignments').get()).docs, isEmpty);
    });

    test('숙제를 안 고른 학년 묶음이 있으면 막는다', () async {
      final plan = BulkHomeworkPlan.byGrade(
        subject: HomeworkSubject.math,
        students: _students.take(3).toList(),
        stagesByGrade: {
          SchoolGrade.e3: [_addE3],
        },
        deadlineAt: DateTime.now().add(const Duration(days: 2)),
      );
      expect(await repo().assignHomeworkPlan(plan), '중1 숙제를 골라 주세요');
      expect((await db.collection('assignments').get()).docs, isEmpty);
    });
  });

  test('학년·반 표시 저장은 선생님마다 따로', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final a = TeacherRosterTags(prefs, teacherUid: 'a');
    final z = TeacherRosterTags(prefs, teacherUid: 'z');
    await a.save('b', grade: SchoolGrade.e3, group: ' 2반 ');
    await z.save('b', grade: SchoolGrade.h1, group: '');
    expect(a.load()['b']?.grade, SchoolGrade.e3);
    expect(a.load()['b']?.group, '2반');
    expect(z.load()['b']?.grade, SchoolGrade.h1);
    await a.save('b', grade: null, group: '');
    expect(a.load().containsKey('b'), isFalse);
    final raw = jsonDecode(
      prefs.getString(StorageKeys.teacherStudentRosterTags)!,
    );
    expect((raw as Map).keys, ['z:b']);
  });

  group('학년에 맞는 단원', () {
    test('수학은 학년별 카탈로그에서 그 학년 갈래만', () {
      final all = MathHomeworkCatalog.byGrade();
      final titles = all.map((r) => r.titleKo).toSet();
      for (final g in SchoolGrade.values) {
        final r = HomeworkGradeMatch.rootsFor(
          subject: HomeworkSubject.math,
          grade: g,
          subjectRoots: const [],
          mathGradeRoots: all,
        );
        final want = HomeworkGradeMatch.mathGroupTitles(
          g,
        ).where(titles.contains);
        if (want.isEmpty) continue;
        expect(r.matched, isTrue, reason: g.labelKo);
        expect(
          r.roots.map((n) => n.titleKo).toSet(),
          want.toSet(),
          reason: g.labelKo,
        );
      }
      final m1 = HomeworkGradeMatch.rootsFor(
        subject: HomeworkSubject.math,
        grade: SchoolGrade.m1,
        subjectRoots: const [],
        mathGradeRoots: all,
      );
      expect(m1.roots.single.titleKo, '중1');
    });

    test('초등·중등·고등 갈래 트리는 학교급으로, 없으면 전체', () {
      const roots = [
        HomeworkTreeNode(
          id: 'w:e',
          titleKo: '초등',
          children: [HomeworkTreeNode(id: '1', titleKo: 'x')],
        ),
        HomeworkTreeNode(
          id: 'w:m',
          titleKo: '중등',
          children: [HomeworkTreeNode(id: '2', titleKo: 'y')],
        ),
      ];
      final e = HomeworkGradeMatch.rootsFor(
        subject: HomeworkSubject.word,
        grade: SchoolGrade.e5,
        subjectRoots: roots,
      );
      expect(e.matched, isTrue);
      expect(e.roots.single.id, 'w:e');
      final h = HomeworkGradeMatch.rootsFor(
        subject: HomeworkSubject.word,
        grade: SchoolGrade.h2,
        subjectRoots: roots,
      );
      expect(h.matched, isFalse);
      expect(h.roots, hasLength(2));
      final none = HomeworkGradeMatch.rootsFor(
        subject: HomeworkSubject.history,
        grade: null,
        subjectRoots: roots,
      );
      expect(none.matched, isFalse);
    });
  });

  test('비문학 훈련소 숙제: 최신 철학 카탈로그의 모든 단원(PH-*)', () async {
    expect(HomeworkSubjectX.fromWire('nonfiction'), HomeworkSubject.nonfiction);
    expect(HomeworkSubject.nonfiction.labelKo, '비문학');
    final roots = await HomeworkCurriculumTrees.forSubject(
      HomeworkSubject.nonfiction,
    );
    final leaves = HomeworkCurriculumTrees.leafTitles(roots);
    expect(leaves, hasLength(NonfictionCatalog.unitCount));
    expect(leaves.keys.toSet(), NonfictionCatalog.units.map((u) => u.id).toSet());
    expect(leaves.keys.every((id) => id.startsWith('PH-')), isTrue);
    expect(roots.first.titleKo, '서양철학');
    expect(roots.last.titleKo, '동양철학');
    expect(leaves['PH-AN-01'], contains('탈레스'));
    expect(leaves['PH-EA-01'], contains('공자'));
    expect(leaves['PH-EM-01'], contains('대승불교'));
    // 학년으로 좁힐 갈래가 없으니 전체 트리.
    final r = HomeworkGradeMatch.rootsFor(
      subject: HomeworkSubject.nonfiction,
      grade: SchoolGrade.h1,
      subjectRoots: roots,
    );
    expect(r.matched, isFalse);
    expect(r.roots, hasLength(roots.length));
  });
}
