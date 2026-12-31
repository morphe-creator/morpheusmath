import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_collector.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_share_sync.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/guardian_report/presentation/wrong_check_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _mathWrong(String levelId, String q, String a) => {
      'levelId': levelId,
      'problem': {'question': q, 'answer': a, 'explanation': ''},
      'correctStreak': 0,
      'createdAt': DateTime(2026, 12, 20).toIso8601String(),
    };

final _mathPool = jsonEncode([
  _mathWrong('M-EQ-01', '2x + 3 = 11 일 때 x의 값은?', '4'),
  _mathWrong('M-EQ-01', '{3/4}x = 6 일 때 x의 값은?', '8'),
  _mathWrong('M-DIVM-01', '12와 18의 최대공약수는?', '6'),
]);

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _loadFonts(WidgetTester t) async {
  await t.runAsync(() async {
    final korean = FontLoader('MopheCapture')
      ..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Bold.ttf'));
    await korean.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(
        File(r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf')
            .readAsBytesSync(),
      )));
    await icons.load();
  });
}

ThemeData get _theme => ThemeData(
      fontFamily: 'MopheCapture',
      useMaterial3: true,
    );

Future<void> _shot(WidgetTester t, String name) async {
  final dir = Platform.environment['MOPHE_WRONG_CHECK_SHOTS'];
  if (dir == null || dir.isEmpty) return;
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('wrong-check-capture')),
    );
    final image = await boundary.toImage(pixelRatio: 1.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(dir).createSync(recursive: true);
    File('$dir${Platform.pathSeparator}$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Widget _wrap(SharedPreferences prefs, Widget child) => RepaintBoundary(
      key: const ValueKey('wrong-check-capture'),
      child: ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _theme,
          home: child,
        ),
      ),
    );

void main() {
  test('local collector reads stored math wrong notes', () async {
    final prefs = await _prefs({StorageKeys.mathWrongPool: _mathPool});
    final items = LocalWrongCheckCollector(prefs).collect();
    expect(items.length, 3);
    expect(items.where((e) => e.subjectKo == '수학').length, 3);
    expect(items.map((e) => e.typeId).toSet(), {'M-EQ-01', 'M-DIVM-01'});
    expect(items.first.answer, isNotEmpty);
  });

  test('parent learners: only local-device child uses this device notes',
      () {
    final now = DateTime(2026, 12, 28);
    final learners = parentWrongCheckLearners([
      GuardianChildProfile(
        id: 'c1',
        name: '민수',
        grade: LearnerGradeChoice.m1,
        isLocalDevice: true,
        createdAt: now,
      ),
      GuardianChildProfile(
        id: 'c2',
        name: '서연',
        grade: LearnerGradeChoice.e5,
        inviteCode: 'ABC123',
        createdAt: now,
      ),
    ]);
    expect(learners[0].localRecords, isTrue);
    expect(learners[1].localRecords, isFalse);
    expect(learners[1].unavailableReason, contains('자녀 오답'));
  });

  test('teacher learners: grade from roster tag, local only for owner',
      () async {
    final prefs = await _prefs({
      StorageKeys.progressOwnerUid: 'stu-2',
      StorageKeys.teacherStudentRosterTags: jsonEncode({
        'tea-1:stu-1': {'grade': 'm2', 'group': ''},
      }),
    });
    final learners = teacherWrongCheckLearners(
      students: const [
        TeacherReportStudent(
          uid: 'stu-1',
          name: '민수',
          grade: LearnerGradeChoice.m1,
        ),
        TeacherReportStudent(uid: 'stu-2', name: '서연'),
      ],
      prefs: prefs,
      currentUid: 'tea-1',
    );
    expect(learners[0].gradeLabel, '중2');
    expect(learners[0].localRecords, isFalse);
    expect(learners[1].gradeLabel, '학년 미확인');
    expect(learners[1].localRecords, isTrue);
  });

  testWidgets('parent screen shows local child wrong problems and selection',
      (t) async {
    t.view.physicalSize = const Size(915, 412);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({StorageKeys.mathWrongPool: _mathPool});
    final learners = parentWrongCheckLearners([
      GuardianChildProfile(
        id: 'c1',
        name: '민수',
        grade: LearnerGradeChoice.m1,
        isLocalDevice: true,
        createdAt: DateTime(2026, 12, 28),
      ),
      GuardianChildProfile(
        id: 'c2',
        name: '서연',
        grade: LearnerGradeChoice.e5,
        inviteCode: 'ABC123',
        createdAt: DateTime(2026, 12, 28),
      ),
    ]);
    await t.pumpWidget(_wrap(
      prefs,
      WrongCheckScreen(teacherMode: false, learners: learners),
    ));
    await t.pumpAndSettle();
    expect(find.text('자녀 오답 체크하기'), findsOneWidget);
    expect(find.text('자녀별'), findsOneWidget);
    expect(find.text('틀린 문제 3개'), findsOneWidget);
    expect(find.textContaining('2x + 3 = 11'), findsOneWidget);
    await _shot(t, 'parent_child_wrong_check_phone_landscape');

    await t.tap(find.byType(Checkbox).first);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('wrong-check-selection-btn')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('wrong-check-selection-dialog')),
        findsOneWidget);
    await _shot(t, 'parent_selection_list');
    await t.tap(find.text('닫기'));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const ValueKey('wrong-check-side-c2')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('wrong-check-unavailable')), findsOneWidget);
    expect(find.textContaining('2x + 3 = 11'), findsNothing);
    await _shot(t, 'parent_remote_child');
  });

  testWidgets('teacher screen groups by grade and counts wrong students',
      (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({StorageKeys.mathWrongPool: _mathPool});
    const learners = [
      WrongCheckLearner(
        id: 'teacher-a',
        name: '민수',
        gradeLabel: '중1',
        gradeOrder: 6,
        localRecords: true,
      ),
      WrongCheckLearner(
        id: 'teacher-b',
        name: '서연',
        gradeLabel: '중1',
        gradeOrder: 6,
        localRecords: false,
        unavailableReason: '문항별 오답노트는 학생 기기와 학생 본인 계정에만 저장되어 있어, 다른 기기의 학생 오답은 아직 불러올 수 없어요.',
        progress: ProgressSummary(
          math: SubjectProgress(
            levelsCompleted: 3,
            bestAvgScore: 60,
            recentLevels: [
              RecentLevelEntry(levelId: 'M-EQ-01', score: 55),
            ],
          ),
        ),
      ),
      WrongCheckLearner(
        id: 'teacher-c',
        name: '하늘',
        gradeLabel: '초5',
        gradeOrder: 4,
        localRecords: false,
        unavailableReason: '문항별 오답노트는 학생 기기와 학생 본인 계정에만 저장되어 있어, 다른 기기의 학생 오답은 아직 불러올 수 없어요.',
      ),
    ];
    await t.pumpWidget(_wrap(
      prefs,
      const WrongCheckScreen(teacherMode: true, learners: learners),
    ));
    await t.pumpAndSettle();
    expect(find.text('학생 오답 체크하기'), findsOneWidget);
    expect(find.text('학년별'), findsOneWidget);
    expect(find.byKey(const ValueKey('wrong-check-side-초5')), findsOneWidget);
    expect(find.byKey(const ValueKey('wrong-check-side-중1')), findsOneWidget);
    // 초5가 먼저(학년 순).
    expect(find.text('초5 · 학생 1명'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('wrong-check-side-중1')));
    await t.pumpAndSettle();
    expect(find.text('중1 · 학생 2명'), findsOneWidget);
    expect(find.text('틀린 문제 3개'), findsOneWidget);
    expect(find.textContaining('1명 틀림 · 민수'), findsWidgets);
    expect(find.byKey(const ValueKey('wrong-check-unavailable')), findsOneWidget);
    expect(find.textContaining('70점 미만 단원'), findsOneWidget);
    await _shot(t, 'teacher_grade_wrong_check_tablet');
  });

  testWidgets('teacher merges same problem missed by several students',
      (t) async {
    t.view.physicalSize = const Size(915, 412);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final prefs = await _prefs({});
    const problems = [
      WrongCheckProblem(
        key: 'math|same',
        subjectKo: '수학',
        typeId: 'M-EQ-01',
        typeTitle: '일차방정식',
        question: '2x + 3 = 11',
        answer: '4',
      ),
    ];
    const learners = [
      WrongCheckLearner(
        id: 'teacher-a',
        name: '민수',
        gradeLabel: '중1',
        gradeOrder: 6,
        localRecords: true,
      ),
      WrongCheckLearner(
        id: 'teacher-b',
        name: '서연',
        gradeLabel: '중1',
        gradeOrder: 6,
        localRecords: true,
      ),
    ];
    await t.pumpWidget(_wrap(
      prefs,
      const WrongCheckScreen(
        teacherMode: true,
        learners: learners,
        localProblemsOverride: problems,
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('2명 틀림 · 민수, 서연'), findsOneWidget);
  });

  testWidgets('guardian report shows child wrong-check entry',
      (t) async {
    t.view.physicalSize = const Size(915, 412);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({
      StorageKeys.mathWrongPool: _mathPool,
      StorageKeys.guardianChildrenV1: jsonEncode([
        {
          'id': 'c1',
          'name': '민수',
          'grade': 'm1',
          'isLocalDevice': true,
          'createdAt': DateTime(2026, 12, 1).toIso8601String(),
        },
      ]),
    });
    await t.pumpWidget(_wrap(
      prefs,
      const GuardianReportScreen(bypassPinForTest: true),
    ));
    await t.pumpAndSettle();
    expect(find.text('자녀 오답 체크하기'), findsOneWidget);
    await _shot(t, 'parent_report_entry');
    await t.tap(find.byKey(const ValueKey('wrong-check-entry-btn')));
    await t.pumpAndSettle();
    expect(find.text('틀린 문제 3개'), findsOneWidget);
  });

  testWidgets('teacher report shows student wrong-check entry', (t) async {
    t.view.physicalSize = const Size(915, 412);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({});
    await t.pumpWidget(_wrap(
      prefs,
      const GuardianReportScreen.teacher(
        students: [
          TeacherReportStudent(
            uid: 'stu-1',
            name: '민수',
            grade: LearnerGradeChoice.m1,
          ),
        ],
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('학생 오답 체크하기'), findsOneWidget);
    await _shot(t, 'teacher_report_entry');
  });

  test('share codec round trip keeps question, answer and choices', () {
    final problems = [
      const WrongCheckProblem(
        key: 'math|a',
        subjectKo: '수학',
        typeId: 'M-EQ-01',
        typeTitle: '일차방정식',
        question: '2x + 3 = 11',
        answer: '4',
      ),
      WrongCheckProblem(
        key: 'history|b',
        subjectKo: '역사',
        typeId: 'h1',
        typeTitle: '고려',
        question: '고려를 세운 사람은?',
        answer: '왕건',
        choices: const ['왕건', '견훤', '궁예'],
        at: DateTime(2026, 12, 20),
        wrongCount: 2,
      ),
    ];
    final chunks = WrongCheckShareCodec.chunk(problems);
    expect(chunks, isNotEmpty);
    final back = WrongCheckShareCodec.decodeChunks(chunks);
    expect(back.length, 2);
    expect(back[1].choices, ['왕건', '견훤', '궁예']);
    expect(back[1].wrongCount, 2);
    expect(back[1].at, DateTime(2026, 12, 20));
    expect(
      WrongCheckShareCodec.fingerprint(chunks),
      WrongCheckShareCodec.fingerprint(WrongCheckShareCodec.chunk(problems)),
    );
  });

  test('share codec splits large lists and caps chunk size', () {
    final many = [
      for (var i = 0; i < 400; i++)
        WrongCheckProblem(
          key: 'math|$i',
          subjectKo: '수학',
          typeId: 'L',
          typeTitle: '유형',
          question: '문제 $i ${'가' * 900}',
        ),
    ];
    final chunks = WrongCheckShareCodec.chunk(many);
    expect(chunks.length, greaterThan(1));
    for (final c in chunks) {
      expect(c.length, lessThanOrEqualTo(WrongCheckShareCodec.maxChunkChars + 4000));
    }
    expect(WrongCheckShareCodec.decodeChunks(chunks).length, 400);
  });

  test('korean vocabulary wrong note shows the word, not the id', () async {
    final prefs = await _prefs({
      StorageKeys.koreanVocabWrong: jsonEncode([
        {'id': 'high1-context', 'streak': 0},
      ]),
    });
    final raw = LocalWrongCheckCollector(prefs).collect();
    expect(raw.single.question, 'high1-context');
    final resolved = await LocalWrongCheckCollector(prefs).collectResolved();
    final vocab = resolved.where((p) => p.subjectKo == '국어 어휘').single;
    expect(vocab.question, isNot('high1-context'));
    expect(vocab.question.trim(), isNotEmpty);
  });

  testWidgets('teacher sees remote student shared wrong problems', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({});
    const learners = [
      WrongCheckLearner(
        id: 'teacher-b',
        name: '서연',
        gradeLabel: '중1',
        gradeOrder: 6,
        localRecords: false,
        remoteUid: 'stu-b',
      ),
      WrongCheckLearner(
        id: 'teacher-c',
        name: '하늘',
        gradeLabel: '중1',
        gradeOrder: 6,
        localRecords: false,
        remoteUid: 'stu-c',
      ),
    ];
    await t.pumpWidget(_wrap(
      prefs,
      WrongCheckScreen(
        teacherMode: true,
        learners: learners,
        localProblemsOverride: const [],
        remoteLoaderOverride: (l) async {
          if (l.id == 'teacher-b') {
            return const WrongCheckRemoteResult(
              WrongCheckRemoteStatus.ok,
              [
                WrongCheckProblem(
                  key: 'math|remote',
                  subjectKo: '수학',
                  typeId: 'M-EQ-01',
                  typeTitle: '일차방정식',
                  question: '5x - 2 = 13 일 때 x의 값은?',
                  answer: '3',
                ),
              ],
            );
          }
          return const WrongCheckRemoteResult(
            WrongCheckRemoteStatus.ok,
            [
              WrongCheckProblem(
                key: 'math|remote',
                subjectKo: '수학',
                typeId: 'M-EQ-01',
                typeTitle: '일차방정식',
                question: '5x - 2 = 13 일 때 x의 값은?',
                answer: '3',
              ),
            ],
          );
        },
      ),
    ));
    await t.pumpAndSettle();
    expect(find.textContaining('5x - 2 = 13'), findsOneWidget);
    expect(find.text('2명 틀림 · 서연, 하늘'), findsOneWidget);
    await _shot(t, 'teacher_remote_students_shared_wrong');
  });

  testWidgets('parent sees approval request for remote child', (t) async {
    t.view.physicalSize = const Size(915, 412);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({});
    final learners = parentWrongCheckLearners([
      GuardianChildProfile(
        id: 'c2',
        name: '서연',
        grade: LearnerGradeChoice.e5,
        inviteCode: 'ABC123',
        createdAt: DateTime(2026, 12, 28),
      ),
    ]);
    await t.pumpWidget(_wrap(
      prefs,
      WrongCheckScreen(
        teacherMode: false,
        learners: learners,
        localProblemsOverride: const [],
        viewerUidOverride: 'parent-1',
        remoteLoaderOverride: (_) async => const WrongCheckRemoteResult(
          WrongCheckRemoteStatus.needsApproval,
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.textContaining('보호자 열람을 허용'), findsOneWidget);
    expect(find.text('자녀에게 오답 열람 요청'), findsOneWidget);
    await _shot(t, 'parent_remote_child_needs_approval');
  });

  testWidgets('parent sees approved remote child wrong problems', (t) async {
    t.view.physicalSize = const Size(915, 412);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({});
    final learners = parentWrongCheckLearners([
      GuardianChildProfile(
        id: 'c2',
        name: '서연',
        grade: LearnerGradeChoice.e5,
        inviteCode: 'ABC123',
        createdAt: DateTime(2026, 12, 28),
      ),
    ]);
    await t.pumpWidget(_wrap(
      prefs,
      WrongCheckScreen(
        teacherMode: false,
        learners: learners,
        localProblemsOverride: const [],
        remoteLoaderOverride: (_) async => const WrongCheckRemoteResult(
          WrongCheckRemoteStatus.ok,
          [
            WrongCheckProblem(
              key: 'kor-vocab|high1-context',
              subjectKo: '국어 어휘',
              typeId: 'vocab',
              typeTitle: '어휘 학습',
              question: '맥락',
              answer: '글의 앞뒤 흐름',
            ),
          ],
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('맥락'), findsOneWidget);
    expect(find.byKey(const ValueKey('wrong-check-unavailable')), findsNothing);
    await _shot(t, 'parent_remote_child_shared_wrong');
  });

  List<WrongCheckProblem> sampleProblems(int n) => [
        for (var i = 0; i < n; i++)
          WrongCheckProblem(
            key: 'sample|$i',
            subjectKo: i.isEven ? '수학' : '국어 어휘',
            typeId: 'T${i % 3}',
            typeTitle: ['일차방정식', '어휘 학습', '분수 계산'][i % 3],
            question: switch (i) {
              0 => '2x + 3 = 11 일 때 x의 값은?',
              1 => '맥락',
              2 =>
                '{3/4} ÷ {2/5} + √{16} 의 값을 구하고, 그 값이 자연수인지 이유를 쓰시오. 계산 과정을 모두 적어야 하며, 약분한 결과가 기약분수인지까지 확인하시오.',
              3 => 'x² − 5x + 6 = 0 의 두 근의 합은?',
              _ => '12와 18의 최대공약수는?',
            },
            answer: ['4', '글의 앞뒤 흐름', '{47/8}', '5', '6'][i % 5],
            choices: i == 3 ? const ['3', '5', '6', '−5'] : const [],
          ),
      ];

  Future<void> pumpCheck(
    WidgetTester t, {
    required bool teacherMode,
    required Size size,
    required int count,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _loadFonts(t);
    final prefs = await _prefs({});
    final learners = teacherMode
        ? const [
            WrongCheckLearner(
              id: 'teacher-a',
              name: '민수',
              gradeLabel: '중1',
              gradeOrder: 6,
              localRecords: true,
            ),
            WrongCheckLearner(
              id: 'teacher-b',
              name: '서연',
              gradeLabel: '중1',
              gradeOrder: 6,
              localRecords: true,
            ),
          ]
        : parentWrongCheckLearners([
            GuardianChildProfile(
              id: 'c1',
              name: '민수',
              grade: LearnerGradeChoice.m1,
              isLocalDevice: true,
              createdAt: DateTime(2026, 12, 28),
            ),
          ]);
    await t.pumpWidget(_wrap(
      prefs,
      WrongCheckScreen(
        teacherMode: teacherMode,
        learners: learners,
        localProblemsOverride: sampleProblems(count),
      ),
    ));
    await t.pumpAndSettle();
  }

  /// 문제 카드가 보이도록 목록을 내린 뒤, 한 화면 안에서 카드 위치를 잰다.
  Future<Map<int, Rect>> cardRects(WidgetTester t, int count) async {
    final list = find
        .descendant(
          of: find.byKey(const ValueKey('wrong-check-main-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    final first = find.byKey(const ValueKey('wrong-check-problem-sample|0'));
    await t.scrollUntilVisible(first, 80, scrollable: list);
    await t.pumpAndSettle();
    Rect? rectOf(int i) {
      final f = find.byKey(ValueKey('wrong-check-problem-sample|$i'));
      return f.evaluate().isEmpty ? null : t.getRect(f);
    }

    // 첫 카드가 화면 위쪽에 오도록 조금 더 내려, 뒤 카드까지 함께 보이게 한다.
    for (var tries = 0; tries < 8; tries++) {
      final r = rectOf(0);
      if (r == null || r.top <= 70) break;
      await t.drag(list, const Offset(0, -60));
      await t.pumpAndSettle();
    }
    return {
      for (var i = 0; i < count; i++)
        if (rectOf(i) != null) i: rectOf(i)!,
    };
  }

  for (final teacher in [true, false]) {
    final who = teacher ? 'teacher' : 'parent';
    testWidgets('$who landscape lays wrong problems in two columns',
        (t) async {
      await pumpCheck(
        t,
        teacherMode: teacher,
        size: const Size(915, 412),
        count: 5,
      );
      final rects = await cardRects(t, 5);
      expect(rects.length, 5, reason: '다섯 카드가 한 화면 측정 범위에 있어야 한다');
      // 화면 표시 순서(위→아래, 왼→오른쪽)로 정렬한다. 목록은 유형 이름으로 정렬된다.
      final ordered = rects.values.toList()
        ..sort((a, b) {
          final row = a.top.compareTo(b.top);
          return row != 0 ? row : a.left.compareTo(b.left);
        });
      final r0 = ordered[0];
      final r1 = ordered[1];
      final r2 = ordered[2];
      final r4 = ordered[4];
      // 왼쪽 → 오른쪽 순서.
      expect(r1.left, greaterThan(r0.right));
      expect((r1.top - r0.top).abs(), lessThan(1));
      // 다음 줄.
      expect(r2.top, greaterThanOrEqualTo(r0.bottom));
      expect((r2.left - r0.left).abs(), lessThan(1));
      // 홀수 마지막 카드는 한 칸 너비.
      expect((r4.width - r0.width).abs(), lessThan(1));
      expect((r4.left - r0.left).abs(), lessThan(1));
      // 긴 문제 카드는 내용만큼 높이가 늘어난다.
      final tall = t.getRect(
        find.byKey(const ValueKey('wrong-check-problem-sample|2')),
      );
      final short = t.getRect(
        find.byKey(const ValueKey('wrong-check-problem-sample|1')),
      );
      expect(tall.height, greaterThan(short.height));
      // 스크린샷은 '틀린 문제' 제목부터 카드가 보이게 맞춘다.
      final list = find
          .descendant(
            of: find.byKey(const ValueKey('wrong-check-main-list')),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.drag(list, const Offset(0, 600));
      await t.pumpAndSettle();
      final header = find.text('틀린 문제 5개');
      for (var i = 0; i < 12; i++) {
        if (header.evaluate().isNotEmpty && t.getRect(header).top < 80) break;
        await t.drag(list, const Offset(0, -40));
        await t.pumpAndSettle();
      }
      if (header.evaluate().isNotEmpty) {
        final top = t.getRect(header).top;
        if (top < 50) {
          await t.drag(list, Offset(0, 56 - top));
          await t.pumpAndSettle();
        }
      }
      expect(t.takeException(), isNull);
      await _shot(t, '${who}_two_columns_landscape');
    });

    testWidgets('$who portrait keeps one column', (t) async {
      await pumpCheck(
        t,
        teacherMode: teacher,
        size: const Size(412, 915),
        count: 5,
      );
      final rects = await cardRects(t, 5);
      expect(rects.length, 5);
      final ordered = rects.values.toList()
        ..sort((a, b) => a.top.compareTo(b.top));
      final r0 = ordered[0];
      final r1 = ordered[1];
      expect((r1.left - r0.left).abs(), lessThan(1));
      expect(r1.top, greaterThanOrEqualTo(r0.bottom));
      // 세로 화면 위쪽 학년·자녀 선택 칸에서 넘침이 없어야 한다.
      expect(t.takeException(), isNull);
      await t.drag(
        find
            .descendant(
              of: find.byKey(const ValueKey('wrong-check-main-list')),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, 600),
      );
      await t.pumpAndSettle();
      await _shot(t, '${who}_one_column_portrait');
    });
  }

  testWidgets('tablet landscape teacher two columns', (t) async {
    await pumpCheck(
      t,
      teacherMode: true,
      size: const Size(1280, 800),
      count: 5,
    );
    final rects = await cardRects(t, 5);
    final ordered = rects.values.toList()
      ..sort((a, b) {
        final row = a.top.compareTo(b.top);
        return row != 0 ? row : a.left.compareTo(b.left);
      });
    expect(ordered[1].left, greaterThan(ordered[0].right));
    expect((ordered[1].top - ordered[0].top).abs(), lessThan(1));
    await _shot(t, 'teacher_two_columns_tablet');
  });

  for (final teacher in [true, false]) {
    final who = teacher ? 'teacher' : 'parent';
    testWidgets('$who portrait side selector shows full label without overflow',
        (t) async {
      await pumpCheck(
        t,
        teacherMode: teacher,
        size: const Size(412, 915),
        count: 5,
      );
      expect(t.takeException(), isNull);
      final side = find.byKey(
        ValueKey(teacher ? 'wrong-check-side-중1' : 'wrong-check-side-c1'),
      );
      expect(side, findsOneWidget);
      final tile = t.getRect(side);
      // 선택 칸 안의 두 줄 글자가 칸 안에 모두 들어간다.
      final texts = find.descendant(of: side, matching: find.byType(Text));
      expect(texts, findsNWidgets(2));
      for (final e in texts.evaluate()) {
        final r = t.getRect(find.byWidget(e.widget));
        expect(r.top, greaterThanOrEqualTo(tile.top - 0.5));
        expect(r.bottom, lessThanOrEqualTo(tile.bottom + 0.5));
        expect(r.bottom, lessThanOrEqualTo(915));
      }
      // 선택 칸 자체도 위쪽 띠 안에 들어간다.
      expect(tile.top, greaterThanOrEqualTo(46));
      await _shot(t, '${who}_portrait_side_selector');
    });
  }
}
