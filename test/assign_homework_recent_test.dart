import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/assign_homework_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Fake implements CloudSyncService {
  @override
  bool get isCloudAvailable => true;

  @override
  ProgressSummary buildLocalProgress() => const ProgressSummary();
}

HomeworkAssignment _item({
  required HomeworkSubject subject,
  required String stageId,
  required String title,
  required DateTime at,
  String studentUid = 'b',
}) {
  return HomeworkAssignment(
    id: '$stageId-$studentUid',
    teacherUid: 'a',
    studentUid: studentUid,
    subject: subject,
    stageId: stageId,
    titleKo: title,
    status: HomeworkStatus.assigned,
    assignedAt: at,
  );
}

void main() {
  final origin = DateTime.utc(2026, 10, 1, 9);

  group('과목별 최근 숙제', () {
    test('마지막에 보낸 단원만, 학생 수만큼 중복되지 않는다', () {
      final titles = latestHomeworkTitlesForSubject([
        _item(
          subject: HomeworkSubject.math,
          stageId: 'old',
          title: '옛 단원',
          at: origin,
        ),
        _item(
          subject: HomeworkSubject.math,
          stageId: 'add',
          title: '소수의 덧셈',
          at: origin.add(const Duration(days: 1)),
        ),
        _item(
          subject: HomeworkSubject.math,
          stageId: 'sub',
          title: '소수의 뺄셈',
          at: origin.add(const Duration(days: 1, seconds: 2)),
        ),
        _item(
          subject: HomeworkSubject.math,
          stageId: 'add',
          title: '소수의 덧셈',
          at: origin.add(const Duration(days: 1, seconds: 4)),
          studentUid: 'c',
        ),
        _item(
          subject: HomeworkSubject.science,
          stageId: 'matter',
          title: '물질의 상태',
          at: origin.add(const Duration(days: 2)),
        ),
      ], HomeworkSubject.math);

      expect(titles, ['소수의 덧셈', '소수의 뺄셈']);
      expect(recentHomeworkCaption(titles), '최근 숙제 : 소수의 덧셈, 소수의 뺄셈입니다.');
    });

    test('3분이 지난 이전 보내기는 빠진다', () {
      final titles = latestHomeworkTitlesForSubject([
        _item(
          subject: HomeworkSubject.word,
          stageId: 'when',
          title: 'when',
          at: origin,
        ),
        _item(
          subject: HomeworkSubject.word,
          stageId: 'because',
          title: 'because',
          at: origin.add(const Duration(minutes: 3, seconds: 1)),
        ),
      ], HomeworkSubject.word);
      expect(recentHomeworkCaption(titles), '최근 숙제 : because입니다.');
    });

    test('기록이 없으면 아직 없다고 적는다', () {
      expect(recentHomeworkCaption(const []), '최근 숙제 : 아직 없습니다.');
    });
  });

  testWidgets('3단계 단원 설정 안내 아래에 최근 숙제가 보인다', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = FakeFirebaseFirestore();
    Future<void> add({
      required String subject,
      required String stageId,
      required String title,
      required DateTime at,
      String studentUid = 'b',
    }) {
      return db.collection('assignments').add({
        'teacherUid': 'a',
        'studentUid': studentUid,
        'subject': subject,
        'stageId': stageId,
        'titleKo': title,
        'status': 'assigned',
        'assignedAt': at.toIso8601String(),
      });
    }

    await add(subject: 'math', stageId: 'old', title: '옛 단원', at: origin);
    await add(
      subject: 'math',
      stageId: 'add',
      title: '소수의 덧셈',
      at: origin.add(const Duration(days: 1)),
    );
    await add(
      subject: 'math',
      stageId: 'sub',
      title: '소수의 뺄셈',
      at: origin.add(const Duration(days: 1, seconds: 2)),
      studentUid: 'c',
    );
    await add(
      subject: 'science',
      stageId: 'matter',
      title: '물질의 상태',
      at: origin.add(const Duration(days: 2)),
    );

    final repo = AssignmentRepository(
      sync: _Sync(),
      prefs: prefs,
      firestore: db,
      auth: MockFirebaseAuth(mockUser: MockUser(uid: 'a'), signedIn: true),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assignmentRepositoryProvider.overrideWithValue(repo),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: AssignHomeworkSheet(
              candidates: [
                FriendLink(
                  uid: 'b',
                  displayName: '김학생',
                  progress: ProgressSummary(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('최근 숙제'), findsNothing);

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(find.textContaining('최근 숙제'), findsNothing);

    // 2단계(수학): 학년별 → 중1 을 누르면 3단계로 바로 넘어간다.
    expect(find.textContaining('최근 숙제'), findsNothing);
    await tester.tap(find.text('학년별'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('중1'));
    await tester.tap(find.text('중1'));
    await tester.pumpAndSettle();

    const mathLine = '최근 숙제 : 소수의 덧셈, 소수의 뺄셈입니다.';
    final mathGuide = find.textContaining('단원을 눌러 들어가');
    expect(find.text(mathLine), findsOneWidget);
    expect(find.text('학년별 · 중1'), findsOneWidget);
    expect(find.text('1학기 · 소인수분해'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(mathLine)).dy,
      greaterThan(tester.getTopLeft(mathGuide).dy),
    );
    const guide = '학생이 학습할 단원을 선택해 주세요. 선택한 단원마다 숙제가 만들어집니다.';

    await tester.tap(find.text('이전'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('과학'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    final scienceLine = find.text('최근 숙제 : 물질의 상태입니다.');
    expect(scienceLine, findsOneWidget);
    expect(
      tester.getTopLeft(scienceLine).dy,
      greaterThan(tester.getTopLeft(find.text(guide)).dy),
    );
  });

  testWidgets('작은 화면에서 목표 점수를 켜도 4단계 옵션을 스크롤할 수 있다', (tester) async {
    tester.view.physicalSize = const Size(1000, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = AssignmentRepository(
      sync: _Sync(),
      prefs: prefs,
      firestore: FakeFirebaseFirestore(),
      auth: MockFirebaseAuth(mockUser: MockUser(uid: 'a'), signedIn: true),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assignmentRepositoryProvider.overrideWithValue(repo),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: AssignHomeworkSheet(
              candidates: [
                FriendLink(
                  uid: 'b',
                  displayName: '김학생',
                  progress: ProgressSummary(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('과학'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final options = find.byKey(const Key('assign_homework_options_scroll'));
    final scrollable = find.descendant(
      of: options,
      matching: find.byType(Scrollable),
    );
    expect(options, findsOneWidget);
    expect(scrollable, findsOneWidget);
    expect(
      tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);
  });
}
