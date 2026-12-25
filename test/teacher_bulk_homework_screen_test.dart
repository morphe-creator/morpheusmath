import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/homework_bulk_sender.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';
import 'package:morpheusmath/features/social/presentation/teacher_bulk_homework_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeBulkSender implements HomeworkBulkSender {
  final sent = <BulkHomeworkPlan>[];
  String? nextError;
  int? popped;

  @override
  bool get teacherPaid => true;

  @override
  bool canSendTo(int count) => true;

  @override
  Future<Map<String, int>> openHomeworkCounts() async => {'c': 2};

  @override
  Future<String?> send(BulkHomeworkPlan plan) async {
    sent.add(plan);
    return nextError;
  }
}

final _now = DateTime(2026, 11, 15, 14);

FriendLink _s(String uid, String name, {int? daysAgo}) => FriendLink(
  uid: uid,
  displayName: name,
  progress: ProgressSummary(
    updatedAt: daysAgo == null ? null : _now.subtract(Duration(days: daysAgo)),
  ),
);

final _students = [
  _s('b', '김초삼', daysAgo: 1),
  _s('c', '이초삼', daysAgo: 9),
  _s('d', '박중일', daysAgo: 0),
  _s('e', '최미정'),
];

Future<FakeBulkSender> _pump(WidgetTester tester, {Size size = const Size(1280, 800)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    StorageKeys.teacherStudentRosterTags: jsonEncode({
      't:b': {'grade': 'e3', 'group': '2반'},
      't:c': {'grade': 'e3'},
      't:d': {'grade': 'm1', 'group': '2반'},
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  final sender = FakeBulkSender();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        homeworkBulkSenderProvider.overrideWithValue(sender),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  sender.popped = await Navigator.of(context).push<int>(
                    MaterialPageRoute(
                      builder: (_) => TeacherBulkHomeworkScreen(
                        students: _students,
                        teacherUid: 't',
                        clock: () => _now,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return sender;
}

bool _visible(String uid) =>
    find.byKey(Key('bulk-student-$uid')).evaluate().isNotEmpty;

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// 단원 고르기 창에서 첫 갈래 전체를 체크하고 닫는다.
Future<void> _pickFirstBranch(WidgetTester tester, String groupKey, {bool legacy = false}) async {
  await _tap(tester, find.byKey(Key('bulk-pick-$groupKey')));
  if (legacy) await _tap(tester, find.byKey(const Key('bulk-math-mode-byGrade')));
  final boxes = find.descendant(
    of: find.byType(HomeworkStageTreePicker),
    matching: find.byType(Checkbox),
  );
  await tester.tap(boxes.first);
  await tester.pumpAndSettle();
  await _tap(tester, find.byKey(const Key('bulk-stage-done')));
}

void main() {
  testWidgets('학년·이름·남은 숙제·쉰 학생으로 거른다', (tester) async {
    await _pump(tester);
    expect(tester.takeException(), isNull);
    for (final u in ['b', 'c', 'd', 'e']) {
      expect(_visible(u), isTrue, reason: u);
    }
    // 초3만.
    await _tap(tester, find.byKey(const Key('bulk-filter-e3')));
    expect([for (final u in ['b', 'c', 'd', 'e']) _visible(u)], [true, true, false, false]);
    // 초3 + 학년 미정.
    await _tap(tester, find.byKey(const Key('bulk-filter-none')));
    expect([for (final u in ['b', 'c', 'd', 'e']) _visible(u)], [true, true, false, true]);
    await _tap(tester, find.byKey(const Key('bulk-filter-e3')));
    await _tap(tester, find.byKey(const Key('bulk-filter-none')));
    // 반.
    await _tap(tester, find.byKey(const Key('bulk-class-2반')));
    expect([for (final u in ['b', 'c', 'd', 'e']) _visible(u)], [true, false, true, false]);
    await _tap(tester, find.text('전체').first);
    // 남은 숙제 있음(c 2개).
    await _tap(tester, find.byKey(const Key('bulk-filter-open')));
    expect([for (final u in ['b', 'c', 'd', 'e']) _visible(u)], [false, true, false, false]);
    expect(find.textContaining('남은 숙제 2'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bulk-filter-open')));
    // 7일 넘게 쉼(c 9일, e 기록 없음).
    await _tap(tester, find.byKey(const Key('bulk-filter-inactive')));
    expect([for (final u in ['b', 'c', 'd', 'e']) _visible(u)], [false, true, false, true]);
    await _tap(tester, find.byKey(const Key('bulk-filter-inactive')));
    // 이름 찾기.
    await tester.enterText(find.byKey(const Key('bulk-search')), '중일');
    await tester.pumpAndSettle();
    expect([for (final u in ['b', 'c', 'd', 'e']) _visible(u)], [false, false, true, false]);
  });

  testWidgets('전체 선택은 보이는 학생만, 학년 빠른 선택은 그 학년 모두', (tester) async {
    await _pump(tester);
    await _tap(tester, find.byKey(const Key('bulk-filter-e3')));
    await _tap(tester, find.byKey(const Key('bulk-select-all')));
    expect(find.text('선택 2명'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bulk-filter-e3')));
    await _tap(tester, find.byKey(const Key('bulk-quick-m1')));
    expect(find.text('선택 3명'), findsOneWidget);
    // 섞인 학년이면 학년별 보내기를 고를 수 있다.
    expect(find.byKey(const Key('bulk-mode')), findsOneWidget);
    expect(find.byKey(const Key('bulk-group-e3')), findsOneWidget);
    expect(find.byKey(const Key('bulk-group-m1')), findsOneWidget);
    // 다시 누르면 모두 해제.
    await _tap(tester, find.byKey(const Key('bulk-select-all')));
    await _tap(tester, find.byKey(const Key('bulk-select-all')));
    expect(find.text('선택 0명'), findsOneWidget);
  });

  testWidgets('학년별로 맞춰 보내기: 확인 요약 후 학생마다 자기 학년 숙제', (tester) async {
    final sender = await _pump(tester);
    await _tap(tester, find.byKey(const Key('bulk-quick-e3')));
    await _tap(tester, find.byKey(const Key('bulk-quick-m1')));
    expect(find.text('선택 3명'), findsOneWidget);

    // 명시적으로 기존 학년별을 선택해도 예전 숙제 ID를 그대로 쓴다.
    // 고르지 않은 학년이 있으면 막는다.
    await _pickFirstBranch(tester, 'e3', legacy: true);
    await _tap(tester, find.byKey(const Key('bulk-send')));
    expect(find.byKey(const Key('bulk-confirm')), findsNothing);
    expect(find.text('중1 숙제를 골라 주세요.'), findsOneWidget);

    await _pickFirstBranch(tester, 'm1', legacy: true);
    await _tap(tester, find.byKey(const Key('bulk-send')));
    expect(find.byKey(const Key('bulk-confirm')), findsOneWidget);
    expect(find.text('3명에게 숙제 보내기'), findsOneWidget);
    expect(find.byKey(const Key('bulk-confirm-e3')), findsOneWidget);
    expect(find.byKey(const Key('bulk-confirm-m1')), findsOneWidget);
    expect(find.text('초3 학생 2명'), findsOneWidget);
    expect(find.text('중1 학생 1명'), findsOneWidget);
    expect(find.text('김초삼, 이초삼'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bulk-confirm-send')));

    expect(sender.sent, hasLength(1));
    final plan = sender.sent.single;
    expect(plan.studentCount, 3);
    final all = MathHomeworkCatalog.byGrade();
    final e34 = all.firstWhere((r) => r.titleKo == '초등 3~4학년').leafIds.toSet();
    final m1 = all.firstWhere((r) => r.titleKo == '중1').leafIds.toSet();
    final payloads = plan.assignmentPayloads(teacherUid: 't', now: _now);
    final byStudent = <String, Set<String>>{};
    for (final p in payloads) {
      byStudent.putIfAbsent(p['studentUid'] as String, () => {}).add(p['stageId'] as String);
    }
    expect(byStudent['b'], e34);
    expect(byStudent['c'], e34);
    expect(byStudent['d'], m1);
    // 보낸 뒤 화면을 닫는다.
    expect(find.byType(TeacherBulkHomeworkScreen), findsNothing);
    expect(sender.popped, payloads.length);
  });

  testWidgets('모두 같은 숙제로 바꾸면 한 묶음', (tester) async {
    final sender = await _pump(tester);
    await _tap(tester, find.byKey(const Key('bulk-quick-e3')));
    await _tap(tester, find.byKey(const Key('bulk-quick-none')));
    await _tap(tester, find.byKey(const Key('bulk-mode-same')));
    expect(find.byKey(const Key('bulk-group-all')), findsOneWidget);
    await _pickFirstBranch(tester, 'all');
    await _tap(tester, find.byKey(const Key('bulk-send')));
    await _tap(tester, find.byKey(const Key('bulk-confirm-send')));
    final plan = sender.sent.single;
    expect(plan.groups, hasLength(1));
    expect(plan.groups.single.studentUids.toSet(), {'b', 'c', 'e'});
  });

  testWidgets('고등 학습소는 학생 버전을 확인하기 전에는 보내지 않는다', (tester) async {
    final sender = await _pump(tester);
    await _tap(tester, find.byKey(const Key('bulk-edit-e')));
    await _tap(tester, find.byKey(const Key('bulk-tag-grade-h3')));
    await _tap(tester, find.byKey(const Key('bulk-tag-save')));
    await _tap(tester, find.byKey(const Key('bulk-quick-h3')));
    await _pickFirstBranch(tester, 'all');
    Future<void> confirmPlan() async {
      await _tap(tester, find.byKey(const Key('bulk-send')));
      await _tap(tester, find.byKey(const Key('bulk-confirm-send')));
      expect(find.text('학생 앱 버전 확인'), findsOneWidget);
      expect(sender.sent, isEmpty);
    }
    await confirmPlan();
    await _tap(tester, find.text('돌아가기'));
    expect(sender.sent, isEmpty);
    await confirmPlan();
    await _tap(tester, find.byKey(const Key('confirm-high-homework-version')));
    expect(sender.sent, hasLength(1));
    expect(sender.sent.single.groups.single.stages.every((s) => s.stageId.startsWith('elem:고3-')), isTrue);
  });

  testWidgets('보내기 실패 문장은 화면에 남는다', (tester) async {
    final sender = await _pump(tester);
    sender.nextError = '노란별이 모자랍니다.';
    await _tap(tester, find.byKey(const Key('bulk-quick-m1')));
    await _pickFirstBranch(tester, 'all');
    await _tap(tester, find.byKey(const Key('bulk-send')));
    await _tap(tester, find.byKey(const Key('bulk-confirm-send')));
    expect(find.byKey(const Key('bulk-error')), findsOneWidget);
    expect(find.byType(TeacherBulkHomeworkScreen), findsOneWidget);
  });

  testWidgets('학년·반 정하기가 저장되고 목록에 반영된다', (tester) async {
    await _pump(tester);
    await _tap(tester, find.byKey(const Key('bulk-edit-e')));
    await _tap(tester, find.byKey(const Key('bulk-tag-grade-h1')));
    await tester.enterText(find.byKey(const Key('bulk-tag-group')), '토요반');
    await _tap(tester, find.byKey(const Key('bulk-tag-save')));
    expect(find.byKey(const Key('bulk-quick-h1')), findsOneWidget);
    expect(find.byKey(const Key('bulk-class-토요반')), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonDecode(prefs.getString(StorageKeys.teacherStudentRosterTags)!) as Map;
    expect(raw['t:e'], {'grade': 'h1', 'group': '토요반'});
  });

  for (final size in const [Size(1280, 800), Size(740, 360), Size(640, 360), Size(800, 1280), Size(390, 844)]) {
    testWidgets('${size.width}x${size.height} 넘치지 않음', (tester) async {
      await _pump(tester, size: size);
      await _tap(tester, find.byKey(const Key('bulk-quick-e3')));
      await _tap(tester, find.byKey(const Key('bulk-quick-m1')));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('bulk-send')), findsOneWidget);
    });
  }
}
