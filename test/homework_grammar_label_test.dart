import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

GrammarLevel _lv(
  String id,
  GrammarNodeKind kind,
  String title,
  String subtitle,
) => GrammarLevel(
  id: id,
  unitIndex: 0,
  kind: kind,
  titleKo: title,
  subtitleKo: subtitle,
  goalKo: '',
);

void main() {
  test('문법 단원 라벨에 주제가 붙고 ID는 그대로다', () {
    final levels = [
      _lv('X-T', GrammarNodeKind.theory, '14 시제 · 현재', '현재의 사실 · 습관'),
      _lv('X-P', GrammarNodeKind.practice, '14 연습문제', '현재의 사실 · 습관'),
    ];
    final roots = HomeworkCurriculumTrees.grammarTreeFor(levels);
    expect(roots, hasLength(1));
    expect(roots.single.id, 'grammar:14');
    expect(roots.single.titleKo, '14단원 · 시제 · 현재');
    expect(roots.single.detailKo, '현재의 사실 · 습관');
    expect(roots.single.leafIds, ['X-T', 'X-P']);
    expect(roots.single.children.map((c) => c.titleKo), [
      '14 시제 · 현재',
      '14 연습문제 · 시제 · 현재',
    ]);
  });

  test('한 단원에 이론이 여러 개면 합쳐 말줄임한다', () {
    final levels = [
      _lv('A-T', GrammarNodeKind.theory, '05 be동사', 'a'),
      _lv('B-T', GrammarNodeKind.theory, '05 일반동사의 현재형과 과거형', 'b'),
      _lv('C-T', GrammarNodeKind.theory, '05 조동사와 의문문 만들기 연습', 'c'),
    ];
    final label = HomeworkCurriculumTrees.grammarUnitLabel('05', levels);
    expect(label.startsWith('05단원 · be동사, 일반동사'), isTrue);
    expect(label.endsWith('…'), isTrue);
    expect(label.length, lessThanOrEqualTo('05단원 · '.length + 30));
  });

  test('07B 같은 보충 번호도 주제만 남긴다', () {
    final levels = [
      _lv('P-T', GrammarNodeKind.theory, '07 전치사구', 'a'),
      _lv('Q-T', GrammarNodeKind.theory, '07B 수량표현', 'b'),
      _lv('Q-P', GrammarNodeKind.practice, '07B 연습문제', ''),
    ];
    expect(
      HomeworkCurriculumTrees.grammarUnitLabel('07', levels),
      '07단원 · 전치사구, 수량표현',
    );
    expect(
      HomeworkCurriculumTrees.grammarLessonLabel(levels[2], levels),
      '07B 연습문제 · 수량표현',
    );
  });
  test('주제를 알 수 없으면 기존 라벨 그대로', () {
    expect(
      HomeworkCurriculumTrees.grammarUnitLabel('07', [
        _lv('Z-P', GrammarNodeKind.practice, '07 연습문제', ''),
      ]),
      '07단원',
    );
  });

  test('실제 문법 데이터: 모든 단원에 주제가 붙고 리프 ID는 보존된다', () {
    final roots = HomeworkCurriculumTrees.grammarTree();
    final leafIds = roots.expand((r) => r.leafIds).toList();
    expect(leafIds.length, grammarBasicUnit1Levels.length);

    expect(leafIds.toSet(), grammarBasicUnit1Levels.map((l) => l.id).toSet());
    for (final r in roots) {
      expect(r.titleKo, contains(' · '), reason: r.titleKo);
      expect(r.titleKo.length, lessThanOrEqualTo(45), reason: r.titleKo);
    }
    final byId = {for (final r in roots) r.id: r.titleKo};
    expect(byId['grammar:01'], '01단원 · 문장의 핵심');
    expect(byId['grammar:08'], '08단원 · 1형식');
    expect(byId['grammar:14'], '14단원 · 시제 · 현재');
  });

  testWidgets('좁은 화면에서도 긴 단원 라벨이 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final roots = HomeworkCurriculumTrees.grammarTreeFor([
      _lv(
        'L-T',
        GrammarNodeKind.theory,
        '05 아주아주 긴 문법 주제 이름이 계속 이어지는 경우',
        '아주 긴 부제가 한 줄을 넘어가도 잘려서 보이는지 확인하는 문장입니다 그리고 더 길게',
      ),
      _lv('L-P', GrammarNodeKind.practice, '05 연습문제', ''),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeworkStageTreePicker(
            roots: roots,
            selectedIds: const {},
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.textContaining('05단원 · 아주아주'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('05단원 · 아주아주'));
    await tester.pumpAndSettle();
    expect(find.textContaining('05 연습문제 · '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}